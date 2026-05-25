// =============================================================================
// seed_prod_catalog.ts
//
// Copies the shop document and catalog collections from a source Firebase
// project (dev/staging) to a destination project (staging/prod) for a specific
// shopId. Used to bring production up to a populated catalog state before pilot
// launch (A6 gate).
//
// Documents/collections copied (catalog-only; never PII collections):
//   - /shops/{shopId}   (shop identity/lifecycle doc)
//   - inventory          (SKU records)
//   - curatedShortlists  (occasion-keyed picks per ADR-010 enum)
//   - theme              (per-shop branding doc)
//   - golden_hour_photos (METADATA only — cloudinaryPublicId; no binary)
//
// SAFETY GATES:
//   1. Defaults to DRY-RUN. Without --commit, writes go to /sandbox/{shopId}/
//      not /shops/{shopId}/. Inspect the sandbox doc tree before promoting.
//   2. PII scrubbing: any source doc with customerPhone/customerName/
//      customerUid (non-system) or any field whose name matches /phone|email/
//      or /uid/ with a non-system-shaped value is SKIPPED entirely (not
//      surgically scrubbed — fail loud, not soft).
//   3. On --commit, a synchronous audit row is written to
//      /system/catalog_seed_log/runs/{seedId}. Read rules already cover
//      /system/{docId}/{subcollection=**} (firestore.rules SEC006).
//   4. Catalog doc IDs are preserved; createdAt/updatedAt-class timestamps are
//      reset to FieldValue.serverTimestamp() so timing reflects when prod
//      received the row. Shop document lifecycle and live operational state are
//      destination-owned in commit mode.
//
// Auth:
//   - GOOGLE_APPLICATION_CREDENTIALS_SRC  : path to source-project SA JSON
//   - GOOGLE_APPLICATION_CREDENTIALS_DEST : path to dest-project SA JSON
//
//   Two service-account keys are required (one per Firebase project) — a
//   single SA cannot read dev and write prod unless granted IAM in both
//   projects, which we deliberately do NOT do (blast-radius isolation per
//   SAD §1 Truth #1).
//
// Project ID resolution from --src-env / --dest-env:
//   dev      → yugma-dukaan-dev
//   staging  → yugma-dukaan-staging
//   prod     → yugma-dukaan-prod
//
// Usage (dry-run, default):
//   GOOGLE_APPLICATION_CREDENTIALS_SRC=/tmp/sa-dev.json \
//   GOOGLE_APPLICATION_CREDENTIALS_DEST=/tmp/sa-prod.json \
//   npm run seed-prod-catalog -- \
//     --src-env dev --dest-env prod --shop-id aarav-living-furniture
//
// Usage (commit — only via .github/workflows/seed-prod-catalog.yml):
//   ... npm run seed-prod-catalog -- ... --commit
// =============================================================================

import { App, cert, initializeApp as initializeAdminApp } from 'firebase-admin/app';
import { FieldValue, Firestore, Timestamp, getFirestore } from 'firebase-admin/firestore';

// -----------------------------------------------------------------------------
// CLI args
// -----------------------------------------------------------------------------

type SrcEnv = 'dev' | 'staging';
type DestEnv = 'prod' | 'staging';

interface Args {
  srcEnv: SrcEnv;
  destEnv: DestEnv;
  shopId: string;
  commit: boolean;
}

function parseArgs(argv: readonly string[]): Args {
  let srcEnv: string | undefined;
  let destEnv: string | undefined;
  let shopId: string | undefined;
  let commit = false;

  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    const next = argv[i + 1];
    switch (a) {
      case '--src-env':
        srcEnv = next;
        i++;
        break;
      case '--dest-env':
        destEnv = next;
        i++;
        break;
      case '--shop-id':
        shopId = next;
        i++;
        break;
      case '--dry-run':
        commit = false;
        break;
      case '--commit':
        commit = true;
        break;
      default:
        if (a.startsWith('--')) {
          throw new Error(`Unknown argument: ${a}`);
        }
    }
  }

  if (srcEnv !== 'dev' && srcEnv !== 'staging') {
    throw new Error(`--src-env must be 'dev' or 'staging' (got: ${srcEnv ?? '<missing>'})`);
  }
  if (destEnv !== 'prod' && destEnv !== 'staging') {
    throw new Error(`--dest-env must be 'prod' or 'staging' (got: ${destEnv ?? '<missing>'})`);
  }
  if (!shopId) {
    throw new Error('--shop-id is required');
  }
  return { srcEnv, destEnv, shopId, commit };
}

function projectIdFor(env: SrcEnv | DestEnv): string {
  switch (env) {
    case 'dev':
      return 'yugma-dukaan-dev';
    case 'staging':
      return 'yugma-dukaan-staging';
    case 'prod':
      return 'yugma-dukaan-prod';
  }
}

// -----------------------------------------------------------------------------
// PII filter — fail-loud skip; do NOT surgically scrub
// -----------------------------------------------------------------------------

const FORBIDDEN_FIELD_NAMES = new Set([
  'customerPhone',
  'customerName',
  'customerUid',
  'customerEmail',
  'customerId',
]);

// System-prefixed values we treat as non-PII (synthetic seed artifacts, SKU
// IDs, operator UIDs, message/thread IDs, etc.)
const SYSTEM_VALUE_PREFIXES = [
  'op-shop-',
  'system_',
  'sku-',
  'gh-',
  'thread-',
  'msg-',
  'vn-',
  'cust-1',
  'cust-0',
  'proj-',
  'li-',
  'fb-seed-',
  'mem-',
  'shop_',
  'udh-',
];

const SYSTEM_EMAIL_DOMAIN_SUFFIXES = [
  '@yugma-dukaan-test.local',
  '@yugma-dukaan-dev.local',
  '@yugmalabs.ai',
];

function isSystemValue(v: string): boolean {
  if (!v || v === '') return true;
  if (SYSTEM_EMAIL_DOMAIN_SUFFIXES.some((s) => v.endsWith(s))) return true;
  if (SYSTEM_VALUE_PREFIXES.some((p) => v.startsWith(p))) return true;
  return false;
}

interface SkipDecision {
  skip: boolean;
  reason: string;
}

// Fields that reference voice-note documents excluded from seeding.
// When these appear in an inventory/theme doc, the referenced /voiceNotes/{id}
// docs are not seeded (voiceNotes excluded from CATALOG_COLLECTIONS), so the
// references would dangle. Strip them from copied docs instead of skipping.
// Replaced by the more granular VOICE_NOTE_REF_FIELDS_NULLABLE /
// VOICE_NOTE_REF_FIELDS_REQUIRED_STRING split below (r10 fix).

function checkValueForPii(k: string, v: unknown, path: string): SkipDecision {
  // Key-name checks FIRST — before any recursion. A PII-named field is
  // suspicious regardless of whether its value is a string, number, map, or
  // array. If the key is PII-suspicious and the value is non-system, skip
  // the entire doc immediately without descending into the value's children.
  const keyLower = k.toLowerCase();

  if (FORBIDDEN_FIELD_NAMES.has(k)) {
    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
    // Non-string values under forbidden keys are always flagged.
    if (typeof v !== 'string') return { skip: true, reason: `forbidden field '${path}' is non-string` };
    return { skip: true, reason: `forbidden field '${path}' carries non-system value` };
  }

  // Phone key: skip if value is any non-system non-empty value (string/number/object).
  if (/phone/.test(keyLower)) {
    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
    if (typeof v === 'string') {
      const digits = v.replace(/[\s\-\.\(\)]/g, '');
      if (/^\+?\d{6,}$/.test(digits)) {
        return { skip: true, reason: `phone-shaped value in field '${path}'` };
      }
    }
    if (typeof v === 'number') {
      return { skip: true, reason: `numeric phone value in field '${path}'` };
    }
    if (typeof v === 'object' && v !== null) {
      return { skip: true, reason: `phone field '${path}' has object value — skipping conservatively` };
    }
  }

  // Email key: skip conservatively for non-string compound values too.
  if (/email/.test(keyLower)) {
    if (typeof v === 'string' && isSystemValue(v)) return { skip: false, reason: '' };
    if (typeof v === 'string' && v.includes('@')) {
      return { skip: true, reason: `email-shaped value in field '${path}'` };
    }
    if (typeof v === 'object' && v !== null) {
      return { skip: true, reason: `email field '${path}' has object value — skipping conservatively` };
    }
  }

  // After key checks, recurse into nested maps.
  if (v !== null && typeof v === 'object' && !Array.isArray(v)) {
    for (const [nk, nv] of Object.entries(v as Record<string, unknown>)) {
      const result = checkValueForPii(nk, nv, `${path}.${nk}`);
      if (result.skip) return result;
    }
    return { skip: false, reason: '' };
  }
  // Recurse into arrays — pass the PARENT key (k), not the indexed key
  // (`${k}[${i}]`), so SAFE_UID_LOOKING_FIELDS still matches. Without this,
  // `skuIdsInOrder[0]` doesn't match the safe-fields set and a 20-char
  // Firestore auto ID is treated as a Firebase Auth UID, skipping the doc.
  if (Array.isArray(v)) {
    for (let i = 0; i < v.length; i++) {
      const result = checkValueForPii(k, v[i], `${path}[${i}]`);
      if (result.skip) return result;
    }
    return { skip: false, reason: '' };
  }

  // Below this point v is a string (primitives only — maps/arrays returned above).
  if (typeof v !== 'string') return { skip: false, reason: '' };

  // 'uid' substring check — but exclude catalog/SKU field names that contain
  // 'uid' as a non-UID substring (e.g. 'skuId', 'skuIds', 'skuIdsInOrder').
  // The regex 'uid' matches 'sk*uid*' because lowercase('skuId') = 'skuid'.
  const SAFE_UID_LOOKING_FIELDS = new Set([
    'skuId', 'skuIds', 'skuIdsInOrder', 'defaultSkuId', 'primarySkuId',
  ]);
  if (/uid/.test(keyLower) && k !== 'shopId' && !SAFE_UID_LOOKING_FIELDS.has(k)) {
    if (isSystemValue(v)) return { skip: false, reason: '' };
    if (v.length >= 20) {
      return { skip: true, reason: `firebase-auth-shaped uid in field '${path}'` };
    }
  }

  return { skip: false, reason: '' };
}

function shouldSkipDoc(data: Record<string, unknown>): SkipDecision {
  for (const [k, v] of Object.entries(data)) {
    const result = checkValueForPii(k, v, k);
    if (result.skip) return result;
  }
  return { skip: false, reason: '' };
}

// Fields that are voice-note refs but are REQUIRED by the Dart model with a
// non-null type. Deleting them causes fromJson() to throw; replace with ''
// (the "no voice note" sentinel) instead of omitting.
const VOICE_NOTE_REF_FIELDS_NULLABLE = new Set([
  'voiceNoteIds',      // List<String> — replace with []
  'greetingVoiceNote', // String? — safe to omit
]);
const VOICE_NOTE_REF_FIELDS_REQUIRED_STRING = new Set([
  'greetingVoiceNoteId', // String required in ShopThemeTokens.fromJson
]);

// Strip voice-note reference fields from a doc before writing to prod.
// The referenced /voiceNotes docs are not seeded, so the IDs would dangle.
// Required-String fields are replaced with '' instead of deleted so that
// fromJson() doesn't throw on the seeded doc.
function stripVoiceNoteRefs(data: Record<string, unknown>): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(data)) {
    if (VOICE_NOTE_REF_FIELDS_NULLABLE.has(k)) continue; // omit
    if (VOICE_NOTE_REF_FIELDS_REQUIRED_STRING.has(k)) {
      out[k] = ''; // keep key, clear value — satisfies required String field
    } else {
      out[k] = v;
    }
  }
  return out;
}

// -----------------------------------------------------------------------------
// Timestamp normalization — destination tracks when *prod* received the row.
// -----------------------------------------------------------------------------

const TIMESTAMP_FIELDS_TO_NORMALIZE = new Set([
  'createdAt',
  'updatedAt',
  'lastMessageAt',
  'capturedAt',
  'acknowledgedAt',
  'committedAt',
  'paidAt',
]);

function normalizeTimestamps(data: Record<string, unknown>): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(data)) {
    if (TIMESTAMP_FIELDS_TO_NORMALIZE.has(k)) {
      out[k] = FieldValue.serverTimestamp();
    } else if (v instanceof Timestamp) {
      out[k] = FieldValue.serverTimestamp();
    } else {
      out[k] = v;
    }
  }
  return out;
}

// -----------------------------------------------------------------------------
// Catalog collections (deliberately a closed list — adding a collection here
// is a deliberate change that should be code-reviewed against the PII filter).
// -----------------------------------------------------------------------------

// voiceNotes excluded: docs carry attachmentType 'project'|'customer',
// attachmentRefId, and optional transcripts — not catalog-safe for prod seeding.
const CATALOG_COLLECTIONS: readonly string[] = [
  'inventory',
  'curatedShortlists',
  'theme',
  'golden_hour_photos',
];

// -----------------------------------------------------------------------------
// Main
// -----------------------------------------------------------------------------

interface SeedSummary {
  totalSeeded: number;
  totalSkipped: number;
  perCollection: Record<string, { seeded: number; skipped: number }>;
}

const SHOP_DOC_COPY_FIELDS = new Set([
  'shopId',
  'brandName',
  'brandNameDevanagari',
  'market',
  'activeFromDay',
]);

function sanitizeShopDocument(
  data: Record<string, unknown>,
): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  for (const [k, v] of Object.entries(data)) {
    if (!SHOP_DOC_COPY_FIELDS.has(k)) continue;
    out[k] = v;
  }
  out.market ??= '';
  out.activeFromDay ??= data.createdAt;
  out.shopLifecycle ??= 'active';
  return out;
}

function validateShopDocument(
  data: Record<string, unknown>,
  shopId: string,
): void {
  if (data.shopId !== shopId) {
    throw new Error(
      `[shop] ABORT: sanitized shop doc has invalid shopId '${String(data.shopId)}'.`,
    );
  }
  for (const field of ['brandName', 'brandNameDevanagari']) {
    if (typeof data[field] !== 'string' || data[field] === '') {
      throw new Error(`[shop] ABORT: sanitized shop doc is missing '${field}'.`);
    }
  }
  if (typeof data.market !== 'string') {
    throw new Error("[shop] ABORT: sanitized shop doc has invalid 'market'.");
  }
  if (!data.activeFromDay) {
    throw new Error(
      "[shop] ABORT: sanitized shop doc is missing 'activeFromDay' and source 'createdAt'.",
    );
  }
  const lifecycle = data.shopLifecycle;
  if (
    lifecycle !== 'active' &&
    lifecycle !== 'deactivating' &&
    lifecycle !== 'purge_scheduled' &&
    lifecycle !== 'purged'
  ) {
    throw new Error(
      `[shop] ABORT: sanitized shop doc has invalid shopLifecycle '${String(lifecycle)}'.`,
    );
  }
}

async function readShopDocument(
  srcDb: Firestore,
  shopId: string,
): Promise<Record<string, unknown>> {
  const srcSnap = await srcDb.collection('shops').doc(shopId).get();
  if (!srcSnap.exists) {
    throw new Error(
      `[shop] ABORT: source shop doc /shops/${shopId} does not exist. ` +
        'Seed or provision the source shop before copying to production.',
    );
  }

  const data = srcSnap.data();
  if (!data) {
    throw new Error(`[shop] ABORT: source shop doc /shops/${shopId} is empty.`);
  }

  const sanitized = sanitizeShopDocument(data);
  validateShopDocument(sanitized, shopId);
  const decision = shouldSkipDoc(sanitized);
  if (decision.skip) {
    throw new Error(
      `[shop] ABORT: source shop doc failed PII check - ${decision.reason}`,
    );
  }

  return stripVoiceNoteRefs(sanitized);
}

interface DestinationShopState {
  ownerUid: string;
  createdAt: unknown;
  commit: boolean;
}

async function readDestinationShopState(
  destDb: Firestore,
  destBasePath: string,
  commit: boolean,
): Promise<DestinationShopState> {
  const destRef = destDb.doc(destBasePath);
  const destSnap = await destRef.get();
  const destData = destSnap.data() ?? {};
  const ownerUid = destData.ownerUid;

  if (commit) {
    if (!destSnap.exists) {
      throw new Error(
        `[shop] ABORT: destination /${destBasePath} does not exist. ` +
          'Provision the prod shop and owner operator before running commit mode.',
      );
    }
    if (typeof ownerUid !== 'string' || ownerUid === '') {
      throw new Error(
        `[shop] ABORT: destination /${destBasePath} is missing a non-empty ownerUid. ` +
          'Provision the prod shop before running commit mode.',
      );
    }
    if (destData.shopLifecycle !== 'active') {
      throw new Error(
        `[shop] ABORT: destination /${destBasePath} has shopLifecycle ` +
          `'${String(destData.shopLifecycle)}'. Commit mode only seeds active shops.`,
      );
    }
    const operatorSnap = await destRef.collection('operators').doc(ownerUid).get();
    if (!operatorSnap.exists) {
      throw new Error(
        `[shop] ABORT: destination /${destBasePath}/operators/${ownerUid} does not exist. ` +
          'Provision the prod owner operator before running commit mode.',
      );
    }
    return {
      ownerUid,
      createdAt: destData.createdAt,
      commit,
    };
  }

  return {
    ownerUid: typeof ownerUid === 'string' ? ownerUid : '',
    createdAt: destData.createdAt,
    commit,
  };
}

async function writeShopDocument(
  destDb: Firestore,
  destBasePath: string,
  data: Record<string, unknown>,
  destState: DestinationShopState,
): Promise<{ seeded: number; skipped: number }> {
  const destRef = destDb.doc(destBasePath);
  const payload: Record<string, unknown> = {
    ...data,
    ownerUid: destState.ownerUid,
    createdAt: destState.createdAt ?? FieldValue.serverTimestamp(),
  };
  if (destState.commit) {
    // Keep destination-owned lifecycle/operational fields, but remove the
    // provisioner email from the publicly readable shop document.
    // shopLifecycle is destination-owned in commit mode — omit so a deactivated
    // shop cannot be silently flipped back to 'active' by a seed race.
    delete payload.shopLifecycle;
    payload.ownerEmail = FieldValue.delete();
    await destRef.set(payload, { merge: true });
  } else {
    await destRef.set(payload);
  }
  console.log('[shop] seeded=1 skipped=0');
  return { seeded: 1, skipped: 0 };
}

async function copyCollection(
  srcDb: Firestore,
  destDb: Firestore,
  shopId: string,
  collectionName: string,
  destBasePath: string,
): Promise<{ seeded: number; skipped: number }> {
  const srcSnap = await srcDb
    .collection('shops')
    .doc(shopId)
    .collection(collectionName)
    .get();

  console.log(`[${collectionName}] source has ${srcSnap.size} doc(s)`);

  let seeded = 0;
  let skipped = 0;
  // Firestore batch limit is 500 writes — chunk if needed.
  let batch = destDb.batch();
  let pendingInBatch = 0;
  const BATCH_LIMIT = 400;

  for (const doc of srcSnap.docs) {
    const data = doc.data();
    const decision = shouldSkipDoc(data);
    if (decision.skip) {
      console.log(`  [SKIP] ${collectionName}/${doc.id} — ${decision.reason}`);
      skipped++;
      continue;
    }
    // Strip voice-note reference fields before normalizing — the referenced
    // /voiceNotes docs are not seeded, so copying their IDs would produce
    // dangling references that break catalog/landing voice-note lookups.
    const stripped = stripVoiceNoteRefs(data);
    const normalized = normalizeTimestamps(stripped);
    // destBasePath is either /sandbox/{shopId} or /shops/{shopId}.
    const destRef = destDb
      .doc(destBasePath)
      .collection(collectionName)
      .doc(doc.id);
    batch.set(destRef, normalized);
    seeded++;
    pendingInBatch++;
    if (pendingInBatch >= BATCH_LIMIT) {
      await batch.commit();
      batch = destDb.batch();
      pendingInBatch = 0;
    }
  }

  if (pendingInBatch > 0) {
    await batch.commit();
  }
  console.log(`[${collectionName}] seeded=${seeded} skipped=${skipped}`);
  return { seeded, skipped };
}

async function main(): Promise<void> {
  const args = parseArgs(process.argv.slice(2));

  console.log('[seed-prod-catalog] Configuration:');
  console.log(`  src-env  : ${args.srcEnv} (${projectIdFor(args.srcEnv)})`);
  console.log(`  dest-env : ${args.destEnv} (${projectIdFor(args.destEnv)})`);
  console.log(`  shop-id  : ${args.shopId}`);
  console.log(`  mode     : ${args.commit ? 'COMMIT (writes /shops/)' : 'DRY-RUN (writes /sandbox/)'}`);
  console.log('');

  if (args.commit && args.destEnv === 'prod' && process.env.YUGMA_ALLOW_PROD_COMMIT !== '1') {
    // Belt-and-braces: require an explicit env-var ack on top of --commit when
    // dest is prod. The workflow sets YUGMA_ALLOW_PROD_COMMIT=1; locally it
    // forces a deliberate two-flag ack.
    throw new Error(
      'Refusing to commit to prod without YUGMA_ALLOW_PROD_COMMIT=1. ' +
        'This script is intended to be invoked via .github/workflows/seed-prod-catalog.yml.',
    );
  }

  const srcCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_SRC;
  const destCredPath = process.env.GOOGLE_APPLICATION_CREDENTIALS_DEST;
  if (!srcCredPath) {
    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_SRC env var is required (path to source SA JSON)');
  }
  if (!destCredPath) {
    throw new Error('GOOGLE_APPLICATION_CREDENTIALS_DEST env var is required (path to dest SA JSON)');
  }

  const srcApp: App = initializeAdminApp(
    {
      credential: cert(srcCredPath),
      projectId: projectIdFor(args.srcEnv),
    },
    'src',
  );
  const destApp: App = initializeAdminApp(
    {
      credential: cert(destCredPath),
      projectId: projectIdFor(args.destEnv),
    },
    'dest',
  );

  const srcDb: Firestore = getFirestore(srcApp);
  const destDb: Firestore = getFirestore(destApp);

  const destBasePath = args.commit
    ? `shops/${args.shopId}`
    : `sandbox/${args.shopId}`;
  console.log(`[seed-prod-catalog] destination base path: /${destBasePath}`);
  console.log('');

  const summary: SeedSummary = {
    totalSeeded: 0,
    totalSkipped: 0,
    perCollection: {},
  };

  const shopDocument = await readShopDocument(srcDb, args.shopId);
  const destShopState = await readDestinationShopState(
    destDb,
    destBasePath,
    args.commit,
  );

  let catalogSeeded = 0;
  for (const coll of CATALOG_COLLECTIONS) {
    const result = await copyCollection(srcDb, destDb, args.shopId, coll, destBasePath);
    summary.perCollection[coll] = result;
    summary.totalSeeded += result.seeded;
    summary.totalSkipped += result.skipped;
    catalogSeeded += result.seeded;
  }

  // Guard: refuse to write the shop doc or audit row if no catalog was seeded.
  // A zero-doc result most likely means the source shop ID is wrong or the
  // source catalog is empty — fail loudly before the commit step so the
  // workflow surface is red, not a silent green no-op.
  if (catalogSeeded === 0) {
    throw new Error(
      `[seed-prod-catalog] ABORT: 0 catalog docs seeded from source shop '${args.shopId}' ` +
        `on ${args.srcEnv}. Source catalog may be empty or the shop ID may be ` +
        `incorrect. Run in dry-run mode first to verify the source data exists.`,
    );
  }

  const shopResult = await writeShopDocument(
    destDb,
    destBasePath,
    shopDocument,
    destShopState,
  );
  summary.perCollection.shop = shopResult;
  summary.totalSeeded += shopResult.seeded;
  summary.totalSkipped += shopResult.skipped;

  console.log('');
  console.log('[seed-prod-catalog] Summary:');
  for (const [coll, counts] of Object.entries(summary.perCollection)) {
    console.log(`  ${coll}: seeded=${counts.seeded} skipped=${counts.skipped}`);
  }
  console.log(`  TOTAL: seeded=${summary.totalSeeded} skipped=${summary.totalSkipped}`);
  console.log('');

  if (args.commit) {
    const seedId = `${Date.now()}_${args.shopId}`;
    await destDb
      .collection('system')
      .doc('catalog_seed_log')
      .collection('runs')
      .doc(seedId)
      .set({
        seedId,
        shopId: args.shopId,
        srcEnv: args.srcEnv,
        destEnv: args.destEnv,
        srcProjectId: projectIdFor(args.srcEnv),
        destProjectId: projectIdFor(args.destEnv),
        docsSeeded: summary.totalSeeded,
        docsSkipped: summary.totalSkipped,
        perCollection: summary.perCollection,
        seededByUid: 'system_catalog_seeder',
        seededAt: FieldValue.serverTimestamp(),
      });
    console.log(`[seed-prod-catalog] audit log: /system/catalog_seed_log/runs/${seedId}`);
  } else {
    console.log('[seed-prod-catalog] (dry-run — no audit log written; inspect /sandbox/ tree)');
  }

  console.log('[seed-prod-catalog] DONE');
}

main().catch((err: unknown) => {
  console.error('[seed-prod-catalog] FAILED:', err);
  process.exit(1);
});
