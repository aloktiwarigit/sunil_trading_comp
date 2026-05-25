// =============================================================================
// provision_aarav_prod.ts — One-shot Admin SDK equivalent of provisionNewShop
// for the aarav-living-furniture demo shop in yugma-dukaan-prod.
//
// provisionNewShop CF enforces App Check and cannot be called from GitHub
// Actions service accounts. This script performs the identical Firestore +
// Auth writes directly via Admin SDK (bypasses App Check; requires prod SA key).
//
// Idempotent: safe to re-run. Merges claims — never replaces the full claims
// map (mirrors provision_new_shop.ts r8 fix).
//
// Auth: GOOGLE_APPLICATION_CREDENTIALS must point to yugma-dukaan-prod SA JSON.
//
// Usage (via workflow, see .github/workflows/provision-aarav-prod.yml):
//   GOOGLE_APPLICATION_CREDENTIALS=/tmp/sa-prod.json \
//   node dist/provision_aarav_prod.js
// =============================================================================

import {
  applicationDefault,
  cert,
  initializeApp as initializeAdminApp,
  getApps,
} from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { getAuth } from 'firebase-admin/auth';

const SHOP_ID = 'aarav-living-furniture';
const OWNER_EMAIL = 'aloktiwari49@gmail.com';
const BRAND_NAME = 'Aarav Living Furniture';
const BRAND_NAME_DEVANAGARI = 'आरव लिविंग फर्नीचर';
const PROJECT_ID = 'yugma-dukaan-prod';

async function main(): Promise<void> {
  const credPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;

  if (getApps().length === 0) {
    if (credPath) {
      // GitHub Actions: explicit SA JSON file
      initializeAdminApp({ credential: cert(credPath), projectId: PROJECT_ID });
      console.log('[provision-aarav] Using SA credentials from', credPath);
    } else {
      // Local: Application Default Credentials (firebase login / gcloud auth)
      initializeAdminApp({ credential: applicationDefault(), projectId: PROJECT_ID });
      console.log('[provision-aarav] Using Application Default Credentials (local run)');
    }
  }

  const db = getFirestore();
  const auth = getAuth();

  console.log('[provision-aarav] Starting provisioning for', SHOP_ID, 'in', PROJECT_ID);
  console.log('[provision-aarav] Owner email:', OWNER_EMAIL);

  // ─── Step 1: Resolve Firebase Auth user ───────────────────────────────────
  let ownerUid: string;
  try {
    const existing = await auth.getUserByEmail(OWNER_EMAIL);
    ownerUid = existing.uid;
    console.log('[provision-aarav] Found existing auth user uid:', ownerUid);
  } catch (e: unknown) {
    const err = e as { code?: string };
    if (err.code === 'auth/user-not-found') {
      // Admin SDK creates a placeholder record — real Google SSO will link to it
      // on first sign-in (same-email linking is Firebase's default behaviour).
      const created = await auth.createUser({
        email: OWNER_EMAIL,
        emailVerified: false,
        displayName: 'Alok Tiwari (Yugma Labs)',
      });
      ownerUid = created.uid;
      console.log('[provision-aarav] Created new auth user uid:', ownerUid);
    } else {
      throw e;
    }
  }

  // ─── Step 2: Create shop doc (idempotent) ─────────────────────────────────
  const shopRef = db.collection('shops').doc(SHOP_ID);
  const shopSnap = await shopRef.get();

  if (!shopSnap.exists) {
    await shopRef.set({
      shopId: SHOP_ID,
      brandName: BRAND_NAME,
      brandNameDevanagari: BRAND_NAME_DEVANAGARI,
      ownerUid,
      ownerEmail: OWNER_EMAIL,
      shopLifecycle: 'active',
      market: 'Vaishali Nagar, Jaipur',
      activeFromDay: new Date('2016-01-01'),
      createdAt: FieldValue.serverTimestamp(),
      shopLifecycleChangedAt: FieldValue.serverTimestamp(),
      shopLifecycleReason: null,
      dpdpRetentionUntil: null,
    });
    console.log('[provision-aarav] Shop doc created: /shops/' + SHOP_ID);

    // Default theme (seed_prod_catalog will overwrite with full staging theme).
    await shopRef.collection('theme').doc('current').set({
      shopId: SHOP_ID,
      brandName: BRAND_NAME_DEVANAGARI,
      brandNameEnglish: BRAND_NAME,
      primaryColor: '#355E56',
      greetingVoiceNoteId: '',
      version: 1,
    });
    console.log('[provision-aarav] Default theme/current written');
  } else {
    const data = shopSnap.data() ?? {};
    const existingOwnerUid = data.ownerUid as string | undefined;
    if (!existingOwnerUid || existingOwnerUid === '') {
      await shopRef.update({ ownerUid, ownerEmail: OWNER_EMAIL });
      console.log('[provision-aarav] Backfilled ownerUid on existing shop doc');
    } else if (existingOwnerUid !== ownerUid) {
      console.warn(
        '[provision-aarav] WARNING: shop doc already has ownerUid',
        existingOwnerUid,
        '— not overwriting. Verify this is intentional.',
      );
    } else {
      console.log('[provision-aarav] Shop doc already exists with correct ownerUid — skipping');
    }
  }

  // ─── Step 3: Create operators doc (idempotent) ────────────────────────────
  const operatorRef = shopRef.collection('operators').doc(ownerUid);
  await operatorRef.set(
    {
      uid: ownerUid,
      shopId: SHOP_ID,
      role: 'bhaiya',
      displayName: 'Alok Tiwari (Yugma Labs)',
      email: OWNER_EMAIL,
      joinedAt: FieldValue.serverTimestamp(),
      status: 'active',
    },
    { merge: true },
  );
  console.log('[provision-aarav] Operators doc upserted: /shops/' + SHOP_ID + '/operators/' + ownerUid);

  // ─── Step 4: Set custom claims (merge — never replace) ────────────────────
  const freshRecord = await auth.getUser(ownerUid);
  const existing = (freshRecord.customClaims as Record<string, unknown> | undefined) ?? {};
  await auth.setCustomUserClaims(ownerUid, {
    ...existing,
    yugmaAdmin: true,
    shopId: SHOP_ID,
    role: 'bhaiya',
  });
  console.log('[provision-aarav] Custom claims set: yugmaAdmin=true, shopId=' + SHOP_ID + ', role=bhaiya');

  // ─── Step 5: Audit log ────────────────────────────────────────────────────
  await db
    .collection('system')
    .doc('shop_provisioning_log')
    .collection(SHOP_ID)
    .add({
      provisionedAt: FieldValue.serverTimestamp(),
      slug: SHOP_ID,
      ownerUid,
      ownerEmail: OWNER_EMAIL,
      brandName: BRAND_NAME,
      callerUid: 'system_provision_aarav_prod',
      method: 'admin-sdk-github-actions',
    });
  console.log('[provision-aarav] Audit log written to /system/shop_provisioning_log/' + SHOP_ID + '/{auto-id}');

  console.log('');
  console.log('[provision-aarav] DONE.');
  console.log('  shop:     /shops/' + SHOP_ID + ' (shopLifecycle=active)');
  console.log('  operator: /shops/' + SHOP_ID + '/operators/' + ownerUid);
  console.log('  claims:   yugmaAdmin=true shopId=' + SHOP_ID + ' role=bhaiya');
}

main().catch((err: unknown) => {
  console.error('[provision-aarav] FAILED:', err);
  process.exit(1);
});
