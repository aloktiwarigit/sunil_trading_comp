OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5be-3a7f-7412-b61e-a326f7945c87
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 6bc87edc82c483a44c724d344b5e6a67cf761fb5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:
diff --git a/.github/workflows/ci-cross-tenant-test.yml b/.github/workflows/ci-cross-tenant-test.yml
index 557bf6a..9d36dab 100644
--- a/.github/workflows/ci-cross-tenant-test.yml
+++ b/.github/workflows/ci-cross-tenant-test.yml
@@ -71,38 +71,22 @@ jobs:
         working-directory: tools
         run: npm run build
 
-      - name: Start Firestore emulator
-        run: |
-          firebase emulators:start \
-            --only firestore \
-            --project yugma-dukaan-rules-test &
-          # Wait for Firestore emulator to become ready (up to 120s).
-          # First run downloads the emulator JAR (~30s), so we need more time.
-          # The @firebase/rules-unit-testing library handles auth simulation
-          # internally — no separate auth emulator required.
-          ready=0
-          for i in $(seq 1 120); do
-            if curl -sf http://127.0.0.1:8080 > /dev/null 2>&1; then
-              echo "Firestore emulator ready (after ${i}s)"
-              ready=1
-              break
-            fi
-            echo "Waiting for Firestore emulator... ($i)"
-            sleep 1
-          done
-          if [ "$ready" -ne 1 ]; then
-            echo "::error::Firestore emulator failed to start within 120s"
-            exit 1
-          fi
-          echo "Firestore emulator is up"
-
-      - name: Run TS rules test
+      - name: Run TS rules test (firestore + storage emulators)
         working-directory: tools
         env:
-          FIRESTORE_EMULATOR_HOST: 127.0.0.1:8080
-          FIREBASE_AUTH_EMULATOR_HOST: 127.0.0.1:9099
           GCLOUD_PROJECT: yugma-dukaan-rules-test
-        run: npm run test:rules
+        run: |
+          # Use `firebase emulators:exec` so the CLI owns the lifecycle
+          # (start, wait-for-ready, run wrapped command, tear down). This
+          # matches the documented local invocation in
+          # tools/src/cross_tenant_storage.test.ts:18-20 and avoids
+          # endpoint-specific readiness probes — Storage's "/" route does
+          # not return 2xx, so curl-based polling is unreliable (see
+          # codex review of PR #3 r2).
+          firebase emulators:exec \
+            --only firestore,storage \
+            --project yugma-dukaan-rules-test \
+            "npm run test:rules"
 
   # ---------------------------------------------------------------------------
   # Job 2 -- Dart shape test
diff --git a/.remember/remember.md b/.remember/remember.md
index 2358bf5..68f5fb1 100644
--- a/.remember/remember.md
+++ b/.remember/remember.md
@@ -1,3 +1,17 @@
+# .remember Index
+
+## Compact memory layer (created 2026-04-29)
+
+| File | What it contains |
+|---|---|
+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, CI workflows, Cloud Functions |
+| [product-journeys.md](product-journeys.md) | Journey matrix for customer app, shopkeeper app, marketing site; remaining 5 stories |
+| [ui-quality-bar.md](ui-quality-bar.md) | Typography lock, color rules, screen-state requirements, anti-patterns |
+| [recovery-status.md](recovery-status.md) | Build/test/visual health, integration risks, priority fixes before prod |
+| [ai-workflow.md](ai-workflow.md) | Session protocol, vertical-slice-first, story execution, Codex gate, skill-creation criteria |
+
+---
+
 # Handoff
 
 ## State
diff --git a/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart b/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
index 4a9c5d7..7fc8e68 100644
--- a/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
+++ b/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
@@ -256,6 +256,10 @@ class _ProposePriceBar extends ConsumerWidget {
             });
 
             // B1.7 AC #6: update Project lastMessagePreview.
+            // Phase 3 migration target: these are system-owned fields written
+            // client-side pending a Cloud Function that triggers on new messages.
+            // lastMessagePreview/lastMessageAt are in the operator firestore.rules
+            // allowlist transitionally until the CF migration lands.
             await FirebaseFirestore.instance
                 .collection('shops')
                 .doc(shopId)
diff --git a/functions/src/lib/hmac_join_token.ts b/functions/src/lib/hmac_join_token.ts
index 20bf483..4b28a51 100644
--- a/functions/src/lib/hmac_join_token.ts
+++ b/functions/src/lib/hmac_join_token.ts
@@ -153,15 +153,7 @@ export function verifyJoinToken(
     return { ok: false, error: 'malformed' };
   }
 
-  let secret: string;
-  try {
-    secret = readSecret();
-  } catch (err) {
-    // Re-raise — a missing secret is an operational failure, not a token
-    // verification failure. Don't swallow it as `bad_signature` (that
-    // would mask the real cause).
-    throw err;
-  }
+  const secret = readSecret();
 
   const expected = signPayload(payloadBase64, secret);
   let signaturesMatch = false;
diff --git a/functions/src/provision_new_shop.ts b/functions/src/provision_new_shop.ts
index c7769a3..e97bc0f 100644
--- a/functions/src/provision_new_shop.ts
+++ b/functions/src/provision_new_shop.ts
@@ -64,7 +64,7 @@ export const provisionNewShop = onCall(
     if (!SLUG_REGEX.test(data.slug)) {
       throw new HttpsError(
         'invalid-argument',
-        `slug must match /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/.`,
+        'slug must match /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/.',
       );
     }
     if (!data.brandName || typeof data.brandName !== 'string') {
diff --git a/functions/test/hmac_join_token.test.ts b/functions/test/hmac_join_token.test.ts
index daf3ace..ab5263d 100644
--- a/functions/test/hmac_join_token.test.ts
+++ b/functions/test/hmac_join_token.test.ts
@@ -17,6 +17,8 @@
 //  12. Constant-time comparison: tampered hex of WRONG length is rejected
 // =============================================================================
 
+import * as crypto from 'crypto';
+
 const TEST_SECRET = '0123456789abcdef0123456789abcdef'; // 32 chars, OK for tests
 const TEST_SECRET_ALT =
   'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ_alternate_secret_value';
@@ -35,7 +37,7 @@ describe('hmac_join_token', () => {
     } else {
       process.env.JOIN_TOKEN_HMAC_SECRET = secret;
     }
-    const mod = require('../src/lib/hmac_join_token');
+    const mod = jest.requireActual('../src/lib/hmac_join_token') as typeof import('../src/lib/hmac_join_token');
     mintJoinToken = mod.mintJoinToken;
     verifyJoinToken = mod.verifyJoinToken;
     DEFAULT_JOIN_TOKEN_TTL_MS = mod.DEFAULT_JOIN_TOKEN_TTL_MS;
@@ -221,7 +223,6 @@ describe('hmac_join_token', () => {
     // Hand-craft a token with a base64url payload that isn't valid JSON
     // but produces a valid HMAC for the test secret. We sign a non-JSON
     // payload and check the verifier reports payload_invalid.
-    const crypto = require('crypto');
     const nonJsonPayload = Buffer.from('not-json-at-all', 'utf8')
       .toString('base64')
       .replace(/\+/g, '-')
@@ -237,7 +238,6 @@ describe('hmac_join_token', () => {
   });
 
   test('verify rejects payload missing required fields', () => {
-    const crypto = require('crypto');
     // Valid JSON, but missing originalCustomerUid + expiresAt.
     const incomplete = Buffer.from(
       JSON.stringify({ shopId: 's', projectId: 'p' }),
diff --git a/functions/test/join_decision_circle.test.ts b/functions/test/join_decision_circle.test.ts
index dce77bd..dd5c073 100644
--- a/functions/test/join_decision_circle.test.ts
+++ b/functions/test/join_decision_circle.test.ts
@@ -79,7 +79,6 @@ const mockShopRef: any = {
       // Support both the legacy where().get() path and the token path
       // doc(id).get() (Codex P1-2 — direct fetch avoids composite index).
       const emptySnap = { empty: true, docs: [], size: 0 };
-      const emptyDocSnap = { exists: false };
       const q: any = { where: () => q, get: async () => emptySnap };
       return {
         where: () => q,
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/storage.rules b/storage.rules
index 86710b0..105b731 100644
--- a/storage.rules
+++ b/storage.rules
@@ -21,6 +21,7 @@ service firebase.storage {
 
     function isShopOperator(shopId) {
       return isShopMember(shopId)
+        && request.auth.token.keys().hasAny(['role'])
         && (request.auth.token.role == 'bhaiya'
             || request.auth.token.role == 'beta'
             || request.auth.token.role == 'munshi');
@@ -38,6 +39,12 @@ service firebase.storage {
       return request.resource.contentType.matches('audio/.*');
     }
 
+    // Mirrors the Firestore helper — freezes Storage writes when the shop is
+    // not active (deactivating / purge_scheduled / purged).
+    function shopIsWritable(shopId) {
+      return firestore.get(/databases/(default)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
+    }
+
     // ---------- Catch-all default deny ----------
 
     match /{allPaths=**} {
@@ -51,7 +58,8 @@ service firebase.storage {
       allow read: if isShopMember(shopId);
       allow write: if isShopOperator(shopId)
                    && isReasonableSize()
-                   && isAudio();
+                   && isAudio()
+                   && shopIsWritable(shopId);
     }
 
     // ---------- Shop branding (logo, shopkeeper face, hero image) ----------
@@ -61,7 +69,8 @@ service firebase.storage {
       allow read: if true; // public — used by marketing site at build time
       allow write: if isShopOperator(shopId)
                    && isReasonableSize()
-                   && isImage();
+                   && isImage()
+                   && shopIsWritable(shopId);
     }
 
     // Catalog images go to Cloudinary, NOT Firebase Storage — see ADR-006
diff --git a/tools/jest.config.js b/tools/jest.config.js
index 024ec2f..f784ca9 100644
--- a/tools/jest.config.js
+++ b/tools/jest.config.js
@@ -6,4 +6,10 @@ module.exports = {
   testMatch: ['**/*.test.ts', '**/*.spec.ts'],
   testTimeout: 30000,
   verbose: true,
+  // Run test files sequentially so both can share the single Firestore
+  // emulator without clearFirestore() in one file racing against seeding
+  // in another. Both cross_tenant_integrity.test.ts (Firestore) and
+  // cross_tenant_storage.test.ts (Storage, also seeds Firestore for
+  // shopIsWritable lookups) call clearFirestore() in beforeEach.
+  maxWorkers: 1,
 };
diff --git a/tools/src/cross_tenant_storage.test.ts b/tools/src/cross_tenant_storage.test.ts
new file mode 100644
index 0000000..b5536d6
--- /dev/null
+++ b/tools/src/cross_tenant_storage.test.ts
@@ -0,0 +1,218 @@
+// =============================================================================
+// cross_tenant_storage.test.ts
+//
+// Storage security rules test (Phase 1 hardening).
+//
+// Tests storage.rules for:
+//   1. Cross-tenant write rejection (shop_1 op → shop_0 paths)
+//   2. Non-operator rejection (customer cannot write voice notes / branding)
+//   3. Lifecycle freeze — deactivated shop blocks uploads
+//   4. Valid same-shop operator upload succeeds (green path)
+//
+// NOTE: storage.rules uses firestore.get() inside shopIsWritable(), which
+// requires both the Firestore and Storage emulators to be running and the
+// shop documents to be seeded. The auth context from the storage request is
+// forwarded to the Firestore lookup, so `allow read: if isSignedIn()` on the
+// /shops/{shopId} doc is satisfied for all authenticated callers here.
+//
+// Run: firebase emulators:exec --only firestore,storage \
+//        --project yugma-dukaan-rules-test \
+//        "cd tools && npm run test:rules"
+// =============================================================================
+
+import {
+  assertFails,
+  assertSucceeds,
+  initializeTestEnvironment,
+  RulesTestEnvironment,
+} from '@firebase/rules-unit-testing';
+import firebase from 'firebase/compat/app';
+import 'firebase/compat/storage';
+import { readFileSync } from 'fs';
+import { resolve } from 'path';
+
+const PROJECT_ID = 'yugma-dukaan-rules-test';
+const FIRESTORE_RULES_PATH = resolve(__dirname, '../../firestore.rules');
+const STORAGE_RULES_PATH = resolve(__dirname, '../../storage.rules');
+
+// Small buffers — the rules only check contentType metadata, not file content.
+const AUDIO_BYTES = new Uint8Array([0xFF, 0xF1, 0x50, 0x80, 0x00, 0x1F, 0x00, 0x00]);
+const IMAGE_BYTES = new Uint8Array([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
+
+// The compat Storage SDK's put() returns an UploadTask (not a plain Promise).
+// assertFails/assertSucceeds require a Promise, so we wrap with .then().
+function upload(
+  ref: firebase.storage.Reference,
+  bytes: Uint8Array,
+  meta: { contentType: string },
+): Promise<void> {
+  return ref.put(bytes, meta).then(() => undefined);
+}
+
+let testEnv: RulesTestEnvironment;
+
+beforeAll(async () => {
+  testEnv = await initializeTestEnvironment({
+    projectId: PROJECT_ID,
+    firestore: {
+      rules: readFileSync(FIRESTORE_RULES_PATH, 'utf8'),
+      host: '127.0.0.1',
+      port: 8080,
+    },
+    storage: {
+      rules: readFileSync(STORAGE_RULES_PATH, 'utf8'),
+      host: '127.0.0.1',
+      port: 9199,
+    },
+  });
+});
+
+afterAll(async () => {
+  await testEnv.cleanup();
+});
+
+beforeEach(async () => {
+  await testEnv.clearFirestore();
+  await testEnv.clearStorage();
+
+  // Seed shop docs so shopIsWritable() lookups in storage rules succeed.
+  await testEnv.withSecurityRulesDisabled(async (ctx) => {
+    const db = ctx.firestore();
+    for (const shopId of ['shop_0', 'shop_1']) {
+      await db.collection('shops').doc(shopId).set({
+        shopId,
+        shopLifecycle: 'active',
+        brandName: `Synthetic Shop ${shopId}`,
+      });
+    }
+  });
+});
+
+// Helper: authenticated operator context
+function ctxAsOperator(shopId: string) {
+  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
+    shopId,
+    role: 'bhaiya',
+    firebase: { sign_in_provider: 'google.com' },
+  });
+}
+
+// Helper: authenticated customer context (phone sign-in — NOT an operator)
+function ctxAsCustomer(shopId: string) {
+  return testEnv.authenticatedContext(`cust-${shopId}-uid`, {
+    shopId,
+    firebase: { sign_in_provider: 'phone' },
+  });
+}
+
+async function setShopLifecycle(
+  shopId: string,
+  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
+): Promise<void> {
+  await testEnv.withSecurityRulesDisabled(async (ctx) => {
+    await ctx.firestore().collection('shops').doc(shopId).update({ shopLifecycle: lifecycle });
+  });
+}
+
+// =============================================================================
+// Storage rules tests — voice_notes
+// =============================================================================
+
+describe('Storage rules — voice_notes', () => {
+  test('shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)', async () => {
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_0/voice_notes/intruder.aac');
+    await assertFails(upload(fileRef, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('customer (phone sign-in) cannot upload voice note (operator-only path)', async () => {
+    const storage = ctxAsCustomer('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/voice_notes/cust-attempt.aac');
+    await assertFails(upload(fileRef, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('upload to deactivated shop is rejected (lifecycle freeze)', async () => {
+    await setShopLifecycle('shop_1', 'deactivating');
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/voice_notes/post-deactivate.aac');
+    await assertFails(upload(fileRef, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('upload with wrong content type is rejected (must be audio/*)', async () => {
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/voice_notes/wrong-type.aac');
+    await assertFails(upload(fileRef, IMAGE_BYTES, { contentType: 'image/png' }));
+  });
+
+  test('same-shop operator can upload valid voice note (no false positive)', async () => {
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/voice_notes/valid.aac');
+    await assertSucceeds(upload(fileRef, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+});
+
+// =============================================================================
+// Storage rules tests — branding
+// =============================================================================
+
+describe('Storage rules — branding', () => {
+  test('shop_1 operator cannot upload branding to shop_0 path (cross-tenant)', async () => {
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_0/branding/logo.png');
+    await assertFails(upload(fileRef, IMAGE_BYTES, { contentType: 'image/png' }));
+  });
+
+  test('customer (phone sign-in) cannot upload branding (operator-only path)', async () => {
+    const storage = ctxAsCustomer('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/branding/cust-attempt.png');
+    await assertFails(upload(fileRef, IMAGE_BYTES, { contentType: 'image/png' }));
+  });
+
+  test('upload to deactivated shop is rejected (lifecycle freeze)', async () => {
+    await setShopLifecycle('shop_1', 'deactivating');
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/branding/post-deactivate.png');
+    await assertFails(upload(fileRef, IMAGE_BYTES, { contentType: 'image/png' }));
+  });
+
+  test('upload with wrong content type is rejected (must be image/*)', async () => {
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/branding/wrong-type.png');
+    await assertFails(upload(fileRef, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('same-shop operator can upload valid branding image (no false positive)', async () => {
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('shops/shop_1/branding/logo.png');
+    await assertSucceeds(upload(fileRef, IMAGE_BYTES, { contentType: 'image/png' }));
+  });
+});
+
+// =============================================================================
+// Storage rules tests — unauthenticated and catch-all
+// =============================================================================
+
+describe('Storage rules — unauthenticated and catch-all', () => {
+  test('unauthenticated upload is rejected', async () => {
+    const storage = testEnv.unauthenticatedContext().storage();
+    const fileRef = storage.ref('shops/shop_1/voice_notes/anon.aac');
+    await assertFails(upload(fileRef, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('path outside /shops/* is denied', async () => {
+    const storage = ctxAsOperator('shop_1').storage();
+    const fileRef = storage.ref('random/path/file.aac');
+    await assertFails(upload(fileRef, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('branding read is public (marketing site path)', async () => {
+    // First upload via rules-disabled context, then read as unauthenticated.
+    await testEnv.withSecurityRulesDisabled(async (ctx) => {
+      const fileRef = ctx.storage().ref('shops/shop_1/branding/logo.png');
+      await fileRef.put(IMAGE_BYTES, { contentType: 'image/png' });
+    });
+    const storage = testEnv.unauthenticatedContext().storage();
+    const fileRef = storage.ref('shops/shop_1/branding/logo.png');
+    await assertSucceeds(fileRef.getDownloadURL());
+  });
+});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path storage.rules | Select-Object -First 140 | ForEach-Object { $global:i=($global:i+1); "{0,4}: {1}" -f $global:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
   1: rules_version = '2';
   2: 
   3: // =============================================================================
   4: // Yugma Dukaan â€” Cloud Storage Rules
   5: // Per-shop scoping â€” every path must start with /shops/{shopId}/
   6: // =============================================================================
   7: 
   8: service firebase.storage {
   9:   match /b/{bucket}/o {
  10: 
  11:     // ---------- Helper functions ----------
  12: 
  13:     function isSignedIn() {
  14:       return request.auth != null;
  15:     }
  16: 
  17:     function isShopMember(shopId) {
  18:       return isSignedIn()
  19:         && request.auth.token.shopId == shopId;
  20:     }
  21: 
  22:     function isShopOperator(shopId) {
  23:       return isShopMember(shopId)
  24:         && request.auth.token.keys().hasAny(['role'])
  25:         && (request.auth.token.role == 'bhaiya'
  26:             || request.auth.token.role == 'beta'
  27:             || request.auth.token.role == 'munshi');
  28:     }
  29: 
  30:     function isReasonableSize() {
  31:       return request.resource.size < 10 * 1024 * 1024; // 10 MB
  32:     }
  33: 
  34:     function isImage() {
  35:       return request.resource.contentType.matches('image/.*');
  36:     }
  37: 
  38:     function isAudio() {
  39:       return request.resource.contentType.matches('audio/.*');
  40:     }
  41: 
  42:     // Mirrors the Firestore helper â€” freezes Storage writes when the shop is
  43:     // not active (deactivating / purge_scheduled / purged).
  44:     function shopIsWritable(shopId) {
  45:       return firestore.get(/databases/(default)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
  46:     }
  47: 
  48:     // ---------- Catch-all default deny ----------
  49: 
  50:     match /{allPaths=**} {
  51:       allow read, write: if false;
  52:     }
  53: 
  54:     // ---------- Voice notes (per SAD Â§11 ADR-006) ----------
  55:     // Path: /shops/{shopId}/voice_notes/{noteId}.aac
  56: 
  57:     match /shops/{shopId}/voice_notes/{noteId} {
  58:       allow read: if isShopMember(shopId);
  59:       allow write: if isShopOperator(shopId)
  60:                    && isReasonableSize()
  61:                    && isAudio()
  62:                    && shopIsWritable(shopId);
  63:     }
  64: 
  65:     // ---------- Shop branding (logo, shopkeeper face, hero image) ----------
  66:     // Path: /shops/{shopId}/branding/{filename}
  67: 
  68:     match /shops/{shopId}/branding/{filename} {
  69:       allow read: if true; // public â€” used by marketing site at build time
  70:       allow write: if isShopOperator(shopId)
  71:                    && isReasonableSize()
  72:                    && isImage()
  73:                    && shopIsWritable(shopId);
  74:     }
  75: 
  76:     // Catalog images go to Cloudinary, NOT Firebase Storage â€” see ADR-006
  77:   }
  78: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path .github/workflows/ci-cross-tenant-test.yml | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 458ms:
   1: # =============================================================================
   2: # ci-cross-tenant-test.yml â€” THE non-negotiable CI gate per ADR-012 + R9.
   3: #
   4: # Runs on every PR to main, regardless of path filter. Runs three gates:
   5: #
   6: #   1. TS rules test (`tools/src/cross_tenant_integrity.test.ts`)
   7: #      against the Firebase emulator with the real firestore.rules loaded.
   8: #      This is the actual security rule enforcement test.
   9: #
  10: #   2. Dart shape test (`packages/lib_core/test/cross_tenant_integrity_test.dart`)
  11: #      using fake_cloud_firestore. Verifies model + repository shape
  12: #      invariants that can't be expressed in rules (every model has shopId,
  13: #      partition patches emit only owned fields, etc.).
  14: #
  15: #   3. project_patch import audit (`tools/audit_project_patch_imports.sh`).
  16: #      Verifies customer_app and shopkeeper_app respect the partition
  17: #      discipline per PRD I6.12 AC #3 + Standing Rule 11.
  18: #
  19: # If ANY of the three fails, the PR is blocked.
  20: # =============================================================================
  21: 
  22: name: Cross-tenant integrity
  23: 
  24: on:
  25:   pull_request:
  26:     branches: [main]
  27:   push:
  28:     branches: [main]
  29: 
  30: jobs:
  31:   # ---------------------------------------------------------------------------
  32:   # Job 1 -- TS rules test against Firebase emulator
  33:   # ---------------------------------------------------------------------------
  34: 
  35:   ts-rules-test:
  36:     name: TS rules test (emulator)
  37:     runs-on: ubuntu-latest
  38:     timeout-minutes: 15
  39: 
  40:     steps:
  41:       - name: Checkout
  42:         uses: actions/checkout@v4
  43: 
  44:       - name: Setup Node 22 LTS
  45:         uses: actions/setup-node@v4
  46:         with:
  47:           node-version: '22'
  48:           cache: 'npm'
  49:           cache-dependency-path: tools/package-lock.json
  50: 
  51:       - name: Setup Java (required for Firebase emulator)
  52:         uses: actions/setup-java@v4
  53:         with:
  54:           distribution: 'temurin'
  55:           java-version: '21'
  56: 
  57:       - name: Cache Firebase emulators
  58:         uses: actions/cache@v4
  59:         with:
  60:           path: ~/.cache/firebase/emulators
  61:           key: firebase-emulators-${{ runner.os }}-v1
  62: 
  63:       - name: Install Firebase CLI
  64:         run: npm install -g firebase-tools@latest
  65: 
  66:       - name: Install tools dependencies
  67:         working-directory: tools
  68:         run: npm ci
  69: 
  70:       - name: Build TS
  71:         working-directory: tools
  72:         run: npm run build
  73: 
  74:       - name: Run TS rules test (firestore + storage emulators)
  75:         working-directory: tools
  76:         env:
  77:           GCLOUD_PROJECT: yugma-dukaan-rules-test
  78:         run: |
  79:           # Use `firebase emulators:exec` so the CLI owns the lifecycle
  80:           # (start, wait-for-ready, run wrapped command, tear down). This
  81:           # matches the documented local invocation in
  82:           # tools/src/cross_tenant_storage.test.ts:18-20 and avoids
  83:           # endpoint-specific readiness probes â€” Storage's "/" route does
  84:           # not return 2xx, so curl-based polling is unreliable (see
  85:           # codex review of PR #3 r2).
  86:           firebase emulators:exec \
  87:             --only firestore,storage \
  88:             --project yugma-dukaan-rules-test \
  89:             "npm run test:rules"
  90: 
  91:   # ---------------------------------------------------------------------------
  92:   # Job 2 -- Dart shape test
  93:   # ---------------------------------------------------------------------------
  94: 
  95:   dart-shape-test:
  96:     name: Dart shape test
  97:     runs-on: ubuntu-latest
  98:     timeout-minutes: 10
  99: 
 100:     steps:
 101:       - name: Checkout
 102:         uses: actions/checkout@v4
 103: 
 104:       - name: Setup Flutter
 105:         uses: subosito/flutter-action@v2
 106:         with:
 107:           channel: stable
 108:           cache: true
 109: 
 110:       - name: Install melos
 111:         run: dart pub global activate melos
 112: 
 113:       - name: Bootstrap workspace
 114:         run: melos bootstrap
 115: 
 116:       - name: Run build_runner (Freezed + json_serializable codegen)
 117:         run: melos run build_runner
 118: 
 119:       - name: Run Dart cross-tenant shape test
 120:         run: melos run test:cross-tenant
 121: 
 122:   # ---------------------------------------------------------------------------
 123:   # Job 3 -- project_patch import audit
 124:   # ---------------------------------------------------------------------------
 125: 
 126:   import-audit:
 127:     name: project_patch import audit
 128:     runs-on: ubuntu-latest
 129:     timeout-minutes: 5
 130: 
 131:     steps:
 132:       - name: Checkout
 133:         uses: actions/checkout@v4
 134: 
 135:       - name: Run import audit
 136:         run: bash tools/audit_project_patch_imports.sh
 137: 
 138:       - name: Phase 3 doc-drift audit
 139:         run: bash tools/audit_phase3_doc_drift.sh

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content tools/package.json; Write-Output '---'; Get-Content tools/tsconfig.json; Write-Output '---'; Get-Content tools/jest.config.js" in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
{
  "name": "yugma-dukaan-tools",
  "version": "0.1.0",
  "private": true,
  "description": "Yugma Dukaan dev tooling: synthetic shop_0 seeder, font subsetter, cost forecaster",
  "main": "dist/index.js",
  "scripts": {
    "build": "tsc",
    "seed:synthetic": "tsc && node dist/seed_synthetic_shop_0.js",
    "seed:flagship": "tsc && node dist/seed_flagship.js",
    "test:rules": "tsc && jest --config jest.config.js",
    "lint": "eslint src --ext .ts"
  },
  "dependencies": {
    "firebase-admin": "^12.5.0"
  },
  "devDependencies": {
    "@firebase/rules-unit-testing": "^4.0.1",
    "@types/jest": "^29.5.13",
    "@types/node": "^22.7.4",
    "firebase": "^11.0.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.2.5",
    "typescript": "^5.6.2"
  }
}
---
{
  "compilerOptions": {
    "target": "es2022",
    "module": "commonjs",
    "lib": ["es2022"],
    "outDir": "dist",
    "rootDir": "src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": false,
    "sourceMap": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}
---
/** @type {import('jest').Config} */
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  rootDir: 'src',
  testMatch: ['**/*.test.ts', '**/*.spec.ts'],
  testTimeout: 30000,
  verbose: true,
  // Run test files sequentially so both can share the single Firestore
  // emulator without clearFirestore() in one file racing against seeding
  // in another. Both cross_tenant_integrity.test.ts (Firestore) and
  // cross_tenant_storage.test.ts (Storage, also seeds Firestore for
  // shopIsWritable lookups) call clearFirestore() in beforeEach.
  maxWorkers: 1,
};

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "if (Test-Path tools/node_modules/@firebase/rules-unit-testing/dist/index.d.ts) { Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/index.d.ts -Pattern \"clearStorage|interface RulesTestEnvironment|class RulesTestEnvironment\" -Context 2,3 } else { Write-Output 'no node_modules' }" in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem tools/node_modules/@firebase/rules-unit-testing -ErrorAction SilentlyContinue | Select-Object -First 20 | Format-List' in C:\Alok\Business Projects\Almira-Project
 succeeded in 476ms:


    Directory: C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing



Name           : dist
CreationTime   : 4/30/2026 3:30:07 PM
LastWriteTime  : 4/30/2026 3:30:12 PM
LastAccessTime : 5/1/2026 6:36:32 PM
Mode           : d-----
LinkType       : 
Target         : {}

Name           : package.json
Length         : 1865
CreationTime   : 4/30/2026 3:30:09 PM
LastWriteTime  : 4/30/2026 3:30:09 PM
LastAccessTime : 5/1/2026 5:58:28 PM
Mode           : -a----
LinkType       : 
Target         : {}
VersionInfo    : File:             C:\Alok\Business 
                 Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\package.json
                 InternalName:     
                 OriginalFilename: 
                 FileVersion:      
                 FileDescription:  
                 Product:          
                 ProductVersion:   
                 Debug:            False
                 Patched:          False
                 PreRelease:       False
                 PrivateBuild:     False
                 SpecialBuild:     False
                 Language:         
                 

Name           : README.md
Length         : 406
CreationTime   : 4/30/2026 3:30:10 PM
LastWriteTime  : 4/30/2026 3:30:10 PM
LastAccessTime : 5/1/2026 6:36:32 PM
Mode           : -a----
LinkType       : 
Target         : {}
VersionInfo    : File:             C:\Alok\Business 
                 Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\README.md
                 InternalName:     
                 OriginalFilename: 
                 FileVersion:      
                 FileDescription:  
                 Product:          
                 ProductVersion:   
                 Debug:            False
                 Patched:          False
                 PreRelease:       False
                 PrivateBuild:     False
                 SpecialBuild:     False
                 Language:         
                 




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse tools/node_modules/@firebase/rules-unit-testing/dist -Filter *.d.ts | Select-Object FullName | Format-List; Select-String -Path (Get-ChildItem -Recurse tools/node_modules/@firebase/rules-unit-testing/dist -Filter *.d.ts | Select-Object -ExpandProperty FullName) -Pattern "clearStorage|RulesTestEnvironment" -Context 1,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 469ms:


FullName : C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\index.d.ts

FullName : C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\index.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\util.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\discovery.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\rules.d.ts

FullName : C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\t
           est_environment.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\url.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\dummy.test.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\setup.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\test_utils.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\util.test.d.ts

FullName : C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\impl\
           discovery.test.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\impl\rules.test.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts

FullName : C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\util.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\discovery.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\rules.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\url.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\test\dummy.test.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\test\setup.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\test\test_utils.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\test\util.test.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\test\impl\discovery.test.d.ts

FullName : C:\Alok\Business 
           Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\test\impl\rules.test.d.ts




  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:16: */
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:17:import { RulesTestEnvironment, 
TestEnvironmentConfig } from './public_types';
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:18:/**
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:19: * Initializes a test environment 
for rules unit testing. Call this function first for test setup.
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:20: *
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:21: * Requires emulators to be running. 
This function tries to discover those emulators via environment
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:38: */
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts:39:export declare function 
initializeTestEnvironment(config: TestEnvironmentConfig): Promise<RulesTestEnvironment>;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:19:import 
'firebase/compat/storage';
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:20:import { HostAndPort, 
RulesTestContext, RulesTestEnvironment, TokenOptions } from '../public_types';
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:21:import { 
DiscoveredEmulators } from './discovery';
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:22:/**
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:23: * An implementation of 
{@code RulesTestEnvironment}. This is private to hide the constructor,
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:24: * which should never be 
directly called by the developer.
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:25: * @private
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:26: */
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:27:export declare class 
RulesTestEnvironmentImpl implements RulesTestEnvironment {
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:28:    readonly projectId: 
string;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:29:    readonly emulators: 
DiscoveredEmulators;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:30:    private contexts;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:31:    private destroyed;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:38:    clearFirestore(): 
Promise<void>;
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:39:    clearStorage(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:40:    cleanup(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:41:    private 
checkNotDestroyed;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:42:}
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts:43:export declare function 
assertEmulatorRunning<E extends keyof DiscoveredEmulators>(emulators: DiscoveredEmulators, emulator: E): asserts 
emulators is Record<E, HostAndPort>;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:130: */
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:131:export interface 
RulesTestEnvironment {
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:132:    /** The project ID 
specified or discovered at test environment creation. */
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:133:    readonly projectId: 
string;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:134:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:135:     * A readonly copy of 
the emulator config specified or discovered at test environment creation.
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:181:     */
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:182:    clearStorage(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:183:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:184:     * At the very end of 
your test code, call the cleanup function. Destroy all RulesTestContexts
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:185:     * created in test 
environment and clean up the underlying resources, allowing a clean exit.
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:186:     *
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:187:     * This method does not 
change the state in emulators in any way. To reset data between tests,
> tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:188:     * see 
`clearDatabase()`, `clearFirestore()` and `clearStorage()`.
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:189:     */
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:190:    cleanup(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:191:}
  tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts:192:/**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:16: */
> tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:17:import { RulesTestEnvironment, 
TestEnvironmentConfig } from './public_types';
  tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:18:/**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:19: * Initializes a test environment for 
rules unit testing. Call this function first for test setup.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:20: *
  tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:21: * Requires emulators to be running. 
This function tries to discover those emulators via environment
  tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:38: */
> tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts:39:export declare function 
initializeTestEnvironment(config: TestEnvironmentConfig): Promise<RulesTestEnvironment>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:19:import 
'firebase/compat/storage';
> tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:20:import { HostAndPort, 
RulesTestContext, RulesTestEnvironment, TokenOptions } from '../public_types';
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:21:import { DiscoveredEmulators 
} from './discovery';
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:22:/**
> tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:23: * An implementation of 
{@code RulesTestEnvironment}. This is private to hide the constructor,
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:24: * which should never be 
directly called by the developer.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:25: * @private
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:26: */
> tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:27:export declare class 
RulesTestEnvironmentImpl implements RulesTestEnvironment {
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:28:    readonly projectId: 
string;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:29:    readonly emulators: 
DiscoveredEmulators;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:30:    private contexts;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:31:    private destroyed;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:38:    clearFirestore(): 
Promise<void>;
> tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:39:    clearStorage(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:40:    cleanup(): Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:41:    private checkNotDestroyed;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:42:}
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:43:export declare function 
assertEmulatorRunning<E extends keyof DiscoveredEmulators>(emulators: DiscoveredEmulators, emulator: E): asserts 
emulators is Record<E, HostAndPort>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:130: */
> tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:131:export interface 
RulesTestEnvironment {
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:132:    /** The project ID 
specified or discovered at test environment creation. */
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:133:    readonly projectId: string;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:134:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:135:     * A readonly copy of the 
emulator config specified or discovered at test environment creation.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:181:     */
> tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:182:    clearStorage(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:183:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:184:     * At the very end of your 
test code, call the cleanup function. Destroy all RulesTestContexts
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:185:     * created in test 
environment and clean up the underlying resources, allowing a clean exit.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:186:     *
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:187:     * This method does not 
change the state in emulators in any way. To reset data between tests,
> tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:188:     * see `clearDatabase()`, 
`clearFirestore()` and `clearStorage()`.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:189:     */
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:190:    cleanup(): Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:191:}
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:192:/**



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1578ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firebase.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 392ms:
{
  "firestore": {
    "rules": "firestore.rules",
    "indexes": "firestore.indexes.json"
  },
  "storage": {
    "rules": "storage.rules"
  },
  "functions": [
    {
      "source": "functions",
      "codebase": "default",
      "runtime": "nodejs22",
      "ignore": [
        "node_modules",
        ".git",
        "firebase-debug.log",
        "firebase-debug.*.log",
        "*.local"
      ],
      "predeploy": [
        "npm --prefix \"$RESOURCE_DIR\" run lint",
        "npm --prefix \"$RESOURCE_DIR\" run build"
      ]
    }
  ],
  "hosting": [
    {
      "target": "marketing-sunil-trading-company",
      "public": "apps/marketing_site/dist",
      "ignore": [
        "firebase.json",
        "**/.*",
        "**/node_modules/**"
      ],
      "headers": [
        {
          "source": "**/*.@(woff2|woff)",
          "headers": [
            {
              "key": "Cache-Control",
              "value": "public,max-age=31536000,immutable"
            }
          ]
        },
        {
          "source": "**/*.@(jpg|jpeg|png|gif|webp|avif|svg)",
          "headers": [
            {
              "key": "Cache-Control",
              "value": "public,max-age=2592000"
            }
          ]
        }
      ]
    }
  ],
  "emulators": {
    "auth": {
      "port": 9099
    },
    "firestore": {
      "port": 8080
    },
    "functions": {
      "port": 5001
    },
    "storage": {
      "port": 9199
    },
    "hosting": {
      "port": 5000
    },
    "ui": {
      "enabled": true,
      "port": 4000
    },
    "singleProjectMode": true
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'firebase --version' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T22:53:10.648081Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.8 seconds
Output:
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:52
			throw error;
			^

Error: EPERM: operation not permitted, open 'C:\Users\alokt\.config\configstore\firebase-tools.json'
    at Object.readFileSync (node:fs:439:20)
    at get all (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:34:25)
    at Configstore.get (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:77:27)
    at localPreferences (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:166:60)
    at Object.isEnabled (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:176:12)
    at Object.load (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\index.js:64:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\index.js:51:23)
    at Module._compile (node:internal/modules/cjs/loader:1804:14)
    at Object..js (node:internal/modules/cjs/loader:1936:10)
    at Module.load (node:internal/modules/cjs/loader:1525:32) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1

 exited 1 in 797ms:
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:52
			throw error;
			^

Error: EPERM: operation not permitted, open 'C:\Users\alokt\.config\configstore\firebase-tools.json'
    at Object.readFileSync (node:fs:439:20)
    at get all (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:34:25)
    at Configstore.get (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:77:27)
    at localPreferences (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:166:60)
    at Object.isEnabled (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:176:12)
    at Object.load (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\index.js:64:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\index.js:51:23)
    at Module._compile (node:internal/modules/cjs/loader:1804:14)
    at Object..js (node:internal/modules/cjs/loader:1936:10)
    at Module.load (node:internal/modules/cjs/loader:1525:32) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 6bc87edc82c483a44c724d344b5e6a67cf761fb5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 372ms:
 .github/workflows/ci-cross-tenant-test.yml         |  42 ++--
 .remember/remember.md                              |  14 ++
 .../lib/features/chat/shopkeeper_chat_screen.dart  |   4 +
 functions/src/lib/hmac_join_token.ts               |  10 +-
 functions/src/provision_new_shop.ts                |   2 +-
 functions/test/hmac_join_token.test.ts             |   6 +-
 functions/test/join_decision_circle.test.ts        |   1 -
 snap_now2.png                                      | Bin 63154 -> 84099 bytes
 storage.rules                                      |  13 +-
 tools/jest.config.js                               |   6 +
 tools/src/cross_tenant_storage.test.ts             | 218 +++++++++++++++++++++
 11 files changed, 271 insertions(+), 45 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "shopIsWritable|shopLifecycle|lifecycle" -Context 3,4; Select-String -Path (Get-ChildItem -Recurse -File | Where-Object { $_.FullName -notmatch '"'\\.git\\|node_modules|build|dist' } | Select-Object -ExpandProperty FullName) -Pattern \"shopLifecycle\" -CaseSensitive -ErrorAction SilentlyContinue | Select-Object -First 100 | ForEach-Object { \""'$($_.Path):$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 7801ms:

  firestore.rules:83:    // gates writes via the shopId token claim issued through auth flows.
  firestore.rules:84:
  firestore.rules:85:    // -------------------------------------------------------------------------
> firestore.rules:86:    // Shop lifecycle write-freeze helper (SAD §6 v1.0.4 + ADR-013 + R16/DPDP)
  firestore.rules:87:    // -------------------------------------------------------------------------
> firestore.rules:88:    // Freezes ALL client writes as soon as shopLifecycle leaves "active".
  firestore.rules:89:    // Reads continue so customers/operators can access their data during the
  firestore.rules:90:    // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
  firestore.rules:91:    // mutations while the shop is not active, including scoped deletion at
  firestore.rules:92:    // retention expiry. Every allow create/update/delete below AND-gates on
  firestore.rules:93:    // this helper per the non-optional I6.4 acceptance criterion.
  firestore.rules:94:
> firestore.rules:95:    function shopIsWritable(shopId) {
  firestore.rules:96:      return exists(/databases/$(database)/documents/shops/$(shopId))
> firestore.rules:97:          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
  firestore.rules:98:    }
  firestore.rules:99:
  firestore.rules:100:    // -------------------------------------------------------------------------
  firestore.rules:101:    // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
  firestore.rules:157:    match /shops/{shopId} {
  firestore.rules:158:      allow read: if isSignedIn();
  firestore.rules:159:      allow create: if false; // shops are created server-side via admin SDK
> firestore.rules:160:      allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
  firestore.rules:161:      allow delete: if false;
  firestore.rules:162:
  firestore.rules:163:      // ---------------------------------------------------------------------
  firestore.rules:164:      // /shops/{shopId}/theme/{docId} — ShopThemeTokens current doc
  firestore.rules:167:
  firestore.rules:168:      match /theme/{themeDocId} {
  firestore.rules:169:        allow read: if isSignedIn();
> firestore.rules:170:        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
  firestore.rules:171:      }
  firestore.rules:172:
  firestore.rules:173:      // ---------------------------------------------------------------------
  firestore.rules:174:      // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
  firestore.rules:208:        allow create, update: if isShopOperator(shopId)
  firestore.rules:209:                              && callerRole() == 'bhaiya'
  firestore.rules:210:                              && shopIdMatches(shopId)
> firestore.rules:211:                              && shopIsWritable(shopId);
  firestore.rules:212:        // Self-delete forbidden — enforces the "can't remove yourself as
  firestore.rules:213:        // bhaiya" posture in SAD §6 rule table. Bhaiya can delete OTHER
  firestore.rules:214:        // operators but not their own doc.
  firestore.rules:215:        allow delete: if isShopOperator(shopId)
  firestore.rules:216:                      && callerRole() == 'bhaiya'
  firestore.rules:217:                      && request.auth.uid != operatorUid
> firestore.rules:218:                      && shopIsWritable(shopId);
  firestore.rules:219:      }
  firestore.rules:220:
  firestore.rules:221:      // ---------------------------------------------------------------------
  firestore.rules:222:      // /shops/{shopId}/inventory/{skuId} — per PRD B1.4/B1.5/S4.3/S4.4/S4.5.
  firestore.rules:234:        allow read: if isSignedIn();
  firestore.rules:235:        allow create, update: if isShopOperator(shopId)
  firestore.rules:236:                              && shopIdMatches(shopId)
> firestore.rules:237:                              && shopIsWritable(shopId);
  firestore.rules:238:        // Soft-delete only per PRD PQ-D — `isActive: false` via update.
  firestore.rules:239:        // Hard-delete forbidden in v1.
  firestore.rules:240:        allow delete: if false;
  firestore.rules:241:      }
  firestore.rules:256:        allow create, update: if isShopOperator(shopId)
  firestore.rules:257:                              && callerRole() != 'munshi'
  firestore.rules:258:                              && shopIdMatches(shopId)
> firestore.rules:259:                              && shopIsWritable(shopId);
  firestore.rules:260:        // Voice notes are append-only per SAD §5 — no delete path.
  firestore.rules:261:        allow delete: if false;
  firestore.rules:262:      }
  firestore.rules:263:
  firestore.rules:281:        allow create, update: if isShopOperator(shopId)
  firestore.rules:282:                              && callerRole() != 'munshi'
  firestore.rules:283:                              && shopIdMatches(shopId)
> firestore.rules:284:                              && shopIsWritable(shopId);
  firestore.rules:285:        // Soft-delete via `isActive: false` update — hard delete forbidden.
  firestore.rules:286:        allow delete: if false;
  firestore.rules:287:      }
  firestore.rules:288:
  firestore.rules:300:
  firestore.rules:301:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
  firestore.rules:302:      // can assert the forbidden-field guard works from day one. Writes
> firestore.rules:303:      // freeze automatically when shopLifecycle != 'active' per ADR-013.
  firestore.rules:304:      match /udhaarLedger/{ledgerId} {
  firestore.rules:305:        // Read: operator sees all; customer sees only own ledgers.
  firestore.rules:306:        allow read: if isSignedIn()
  firestore.rules:307:                    && (isShopOperator(shopId)
  firestore.rules:309:        allow create: if isShopOperator(shopId)
  firestore.rules:310:                      && shopIdMatches(shopId)
  firestore.rules:311:                      && !hasForbiddenUdhaarFields(request.resource.data)
> firestore.rules:312:                      && shopIsWritable(shopId);
  firestore.rules:313:        // Update: operator only + forbidden vocabulary + RBI reminder caps.
  firestore.rules:314:        // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
  firestore.rules:315:        // reminderCadenceDays must be 7–30 per PRD S4.10 AC #9.
  firestore.rules:316:        // DI005 fix: guard checks with field existence to avoid null comparison
  firestore.rules:318:        allow update: if isShopOperator(shopId)
  firestore.rules:319:                      && shopIdMatches(shopId)
  firestore.rules:320:                      && !hasForbiddenUdhaarFields(request.resource.data)
> firestore.rules:321:                      && shopIsWritable(shopId)
  firestore.rules:322:                      && (!('reminderCountLifetime' in request.resource.data)
  firestore.rules:323:                          || request.resource.data.reminderCountLifetime <= 3)
  firestore.rules:324:                      && (!('reminderCadenceDays' in request.resource.data)
  firestore.rules:325:                          || (request.resource.data.reminderCadenceDays >= 7
  firestore.rules:346:        allow create: if isSignedIn()
  firestore.rules:347:                      && shopIdMatches(shopId)
  firestore.rules:348:                      && request.resource.data.authorUid == request.auth.uid
> firestore.rules:349:                      && shopIsWritable(shopId)
  firestore.rules:350:                      && (
  firestore.rules:351:                           (request.resource.data.type in ['customer_nps', 'customer_csat']
  firestore.rules:352:                            && isCustomerOf(shopId))
  firestore.rules:353:                           ||
  firestore.rules:379:
  firestore.rules:380:      // ---------------------------------------------------------------------
  firestore.rules:381:      // /shops/{shopId}/projects/{projectId} — per PRD C3.1–C3.12, SAD §9
> firestore.rules:382:      // Core commerce collection: project lifecycle from draft to closed.
  firestore.rules:383:      // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
  firestore.rules:384:      // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
  firestore.rules:385:      // classes + CI import audit. At the rule layer we enforce:
  firestore.rules:386:      //   1. Identity: who is writing (customer vs operator)
  firestore.rules:387:      //   2. State machine: which transitions are valid for each role
> firestore.rules:388:      //   3. shopId scoping + lifecycle freeze
  firestore.rules:389:      // ---------------------------------------------------------------------
  firestore.rules:390:
  firestore.rules:391:      match /projects/{projectId} {
  firestore.rules:392:        // Read: customer sees only own projects; operator sees all.
  firestore.rules:399:        // Create: customer creates draft. Anonymous or phone-verified.
  firestore.rules:400:        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
  firestore.rules:401:        // authenticated users from another shop are blocked.
> firestore.rules:402:        // shopIsWritable intentionally omitted to avoid an extra read that
  firestore.rules:403:        // can fail for anonymous users who lack the shopId claim.
  firestore.rules:404:        allow create: if isSignedIn()
  firestore.rules:405:                      && shopIdMatches(shopId)
  firestore.rules:406:                      && callerShopMatchesOrUnset(shopId)
  firestore.rules:427:        // committed, awaiting_verification) are allowed to have the values
  firestore.rules:428:        // diverge transiently.
  firestore.rules:429:        allow update: if isSignedIn()
> firestore.rules:430:                      && shopIsWritable(shopId)
  firestore.rules:431:                      && (
  firestore.rules:432:                        !(request.resource.data.state in ['paid', 'closed'])
  firestore.rules:433:                        || request.resource.data.amountReceivedByShop
  firestore.rules:434:                             == request.resource.data.totalAmount
  firestore.rules:602:        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
  firestore.rules:603:        allow create: if isSignedIn()
  firestore.rules:604:                      && shopIdMatches(shopId)
> firestore.rules:605:                      && shopIsWritable(shopId)
  firestore.rules:606:                      && request.resource.data.customerUid == request.auth.uid
  firestore.rules:607:                      && callerShopMatchesOrUnset(shopId);
  firestore.rules:608:
  firestore.rules:609:        // Update: participants may update metadata fields only.
  firestore.rules:610:        // shopId/customerUid/threadId are ownership fields — not in allowlist.
  firestore.rules:611:        allow update: if isSignedIn()
> firestore.rules:612:                      && shopIsWritable(shopId)
  firestore.rules:613:                      && (resource.data.customerUid == request.auth.uid
  firestore.rules:614:                          || isShopOperator(shopId))
  firestore.rules:615:                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  firestore.rules:616:                           'unreadCountForCustomer', 'unreadCountForOperator',
  firestore.rules:634:                          || isShopOperator(shopId));
  firestore.rules:635:
  firestore.rules:636:          // Create: only the thread's customerUid or a shop operator may post.
> firestore.rules:637:          // authorUid must match the caller. shopIsWritable prevents writes
  firestore.rules:638:          // into deactivated shops. The get() on the parent thread verifies
  firestore.rules:639:          // membership without a separate collection lookup.
  firestore.rules:640:          allow create: if isSignedIn()
> firestore.rules:641:                        && shopIsWritable(shopId)
  firestore.rules:642:                        && request.resource.data.authorUid == request.auth.uid
  firestore.rules:643:                        && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  firestore.rules:644:                            || isShopOperator(shopId));
  firestore.rules:645:
  firestore.rules:646:          // Update: ONLY readByUids (read-tracking). Caller must be the thread
  firestore.rules:647:          // owner or a shop operator — same membership check as create.
  firestore.rules:648:          allow update: if isSignedIn()
> firestore.rules:649:                        && shopIsWritable(shopId)
  firestore.rules:650:                        && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  firestore.rules:651:                            || isShopOperator(shopId))
  firestore.rules:652:                        && 
request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
  firestore.rules:653:
  firestore.rules:674:        allow create: if isSignedIn()
  firestore.rules:675:                      && shopIdMatches(shopId)
  firestore.rules:676:                      && request.resource.data.customerId == request.auth.uid
> firestore.rules:677:                      && shopIsWritable(shopId);
  firestore.rules:678:
  firestore.rules:679:        // Update: partitioned into customer-self and operator branches.
  firestore.rules:680:        // shopId and customerId are ownership fields — immutable after create.
  firestore.rules:681:        // isPhoneVerified and previousProjectIds are CF-only fields: they must
  firestore.rules:682:        // never be set by clients (Admin SDK from Cloud Functions is the only
  firestore.rules:683:        // authorised writer for those fields).
  firestore.rules:684:        allow update: if isSignedIn()
> firestore.rules:685:                      && shopIsWritable(shopId)
  firestore.rules:686:                      && request.resource.data.shopId == resource.data.shopId
  firestore.rules:687:                      && request.resource.data.customerId == resource.data.customerId
  firestore.rules:688:                      && (
  firestore.rules:689:                        // Customer self-update: safe profile fields only
  firestore.rules:716:        // via isShopOperator but the UI role-gates write to bhaiya/beta).
  firestore.rules:717:        allow create, update: if isShopOperator(shopId)
  firestore.rules:718:                              && shopIdMatches(shopId)
> firestore.rules:719:                              && shopIsWritable(shopId);
  firestore.rules:720:
  firestore.rules:721:        allow delete: if false;
  firestore.rules:722:      }
  firestore.rules:723:
  firestore.rules:740:        // for anonymous pre-OTP customers who haven't received a claim yet).
  firestore.rules:741:        allow create: if isSignedIn()
  firestore.rules:742:                      && shopIdMatches(shopId)
> firestore.rules:743:                      && shopIsWritable(shopId)
  firestore.rules:744:                      && callerShopMatchesOrUnset(shopId);
  firestore.rules:745:
  firestore.rules:746:        // Update: post-OTP shop members only (isShopMember checks claim).
  firestore.rules:747:        // shopId/creatorUid/dcId are ownership fields — not in allowlist.
  firestore.rules:748:        allow update: if isSignedIn()
  firestore.rules:749:                      && shopIdMatches(shopId)
> firestore.rules:750:                      && shopIsWritable(shopId)
  firestore.rules:751:                      && isShopMember(shopId)
  firestore.rules:752:                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  firestore.rules:753:                           'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
  firestore.rules:754:                         ]);
  firestore.rules:765:        allow read: if isSignedIn();
  firestore.rules:766:        allow create, update: if isShopOperator(shopId)
  firestore.rules:767:                              && shopIdMatches(shopId)
> firestore.rules:768:                              && shopIsWritable(shopId);
  firestore.rules:769:        allow delete: if false;
  firestore.rules:770:      }
  firestore.rules:771:
  firestore.rules:772:      // ---------------------------------------------------------------------
  firestore.rules:776:
  firestore.rules:777:      match /telemetry/{docId} {
  firestore.rules:778:        allow read: if isShopOperator(shopId);
> firestore.rules:779:        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
  firestore.rules:780:      }
  firestore.rules:781:
  firestore.rules:782:      // ---------------------------------------------------------------------
  firestore.rules:783:      // /shops/{shopId}/today_tasks/{taskId} — per PRD S4.13
  firestore.rules:787:      match /today_tasks/{taskId} {
  firestore.rules:788:        allow read: if isShopOperator(shopId);
  firestore.rules:789:        allow create, update: if isShopOperator(shopId)
> firestore.rules:790:                              && shopIsWritable(shopId);
  firestore.rules:791:        allow delete: if false;
  firestore.rules:792:      }
  firestore.rules:793:    }
  firestore.rules:794:
C:\Alok\Business Projects\Almira-Project\firestore.rules:88:     // Freezes ALL client writes as soon as shopLifecycle leaves "active".
C:\Alok\Business Projects\Almira-Project\firestore.rules:97:           && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
C:\Alok\Business Projects\Almira-Project\firestore.rules:303:       // freeze automatically when shopLifecycle != 'active' per ADR-013.
C:\Alok\Business Projects\Almira-Project\storage.rules:45:       return firestore.get(/databases/(default)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:974:         ],��      ),��    );��  }�h?�5  // AC #5: write Shop lifecycle + AC #7: audit trail��-  Future<void> _executeDeactivation() async {��'    setState(() => _processing = true);��;    final shopId = ref.read(shopIdProviderProvider).shopId;�h?�	    try {��&      await FirebaseFirestore.instance��          .collection('shops')��          .doc(shopId)��!          .set(<String, dynamic>{��(        'shopLifecycle': 'deactivating',��?        'shopLifecycleChangedAt': FieldValue.serverTimestamp(),��/        'shopLifecycleReason': _selectedReason,��1        'dpdpRetentionUntil': Timestamp.fromDate(��8          DateTime.now().add(const Duration(days: 180)),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1162: jTa  KujUa  }�(jSa  KjTa  Kuuh"}�(h$�wfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/onboarding/onboarding_controller.dart�h&jPa  h'�mC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart�h)�Dapps\customer_app\lib\features\onboarding\onboarding_controller.dart�uh*h,)��}�(h/]�(�D// OnboardingController — orchestrates the first-launch bootstrap.��//��1// Sequence (B1.1 AC #3: all silent, no UI step):��J//   1. Anonymous auth (if not already signed in from a persisted session)��B//   2. Shop + theme fetch from Firestore (with fallback on error)��;//   3. Locale resolution (Remote Config + user preference)��E//   4. Signal ready → router transitions splash → BharosaLanding��//��E// This is a Riverpod AsyncNotifier so the router can watch its state��// and transition when ready.�h?�import 'dart:async';�h?�)import 'package:flutter/foundation.dart';��6import 'package:cloud_firestore/cloud_firestore.dart';��Dimport 'package:firebase_remote_config/firebase_remote_config.dart';��8import 'package:flutter_riverpod/flutter_riverpod.dart';��(import 'package:lib_core/lib_core.dart';��&import 'package:logging/logging.dart';��<import 'package:shared_preferences/shared_preferences.dart';�h?�import '../../main.dart';�h?�,final _log = Logger('OnboardingController');�h?�I/// The resolved onboarding state. Contains everything the landing screen��2/// needs to render without additional async work.��class OnboardingState {��  const OnboardingState({��    required this.themeTokens,��    required this.strings,��    required this.localeCode,��    required this.user,��    required this.shop,��  });�h?�3  /// Loaded ShopThemeTokens for the flagship shop.��$  final ShopThemeTokens themeTokens;�h?�  /// Resolved locale strings.��  final AppStrings strings;�h?�)  /// Current locale code ('hi' or 'en').��  final String localeCode;�h?�;  /// The authenticated user (anonymous or phone-verified).��  final AppUser user;�h?�@  /// Shop document — needed for lifecycle state (ADR-013) and��,  /// dpdpRetentionUntil (C3.12 FAQ screen).��  final Shop shop;�hNh?�4/// Riverpod provider for the onboarding controller.��$final onboardingControllerProvider =��A    AsyncNotifierProvider<OnboardingController, OnboardingState>(��  OnboardingController.new,��);�h?�&/// Locale preference persistence key.��/const _localePrefsKey = 'user_locale_override';�h?�Cclass OnboardingController extends AsyncNotifier<OnboardingState> {��  @override��)  Future<OnboardingState> build() async {��/    debugPrint('[ONBOARDING] build() ENTERED');��@    final authProvider = ref.read(authProviderInstanceProvider);��/    debugPrint('[ONBOARDING] authProvider OK');��;    final shopId = ref.read(shopIdProviderProvider).shopId;��.    debugPrint('[ONBOARDING] shopId=$shopId');�h?�P    // Step 1: Ensure anonymous auth (B1.1 AC #3 — silent, before splash ends)��    AppUser user;��.    final existing = authProvider.currentUser;��F    debugPrint('[ONBOARDING] currentUser=${existing?.uid ?? "null"}');��    if (existing != null) {��      user = existing;��    } else {��2      user = await authProvider.signInAnonymous();��    }�h?�A    // Step 2: Fetch Shop document from Firestore (with fallback)��1    final firestore = FirebaseFirestore.instance;�h?�    Shop shop;��	    try {��'      _log.info('Reading shop doc...');��L      // CA005 fix: removed Source.server force — default reads from cache��K      // when offline, preventing a timeout on cold launch with no network.��%      final shopDoc = await firestore��          .collection('shops')��          .doc(shopId)��          .get();��5      if (shopDoc.exists && shopDoc.data() != null) {��$        final raw = shopDoc.data()!;��/        shop = Shop.fromJson(<String, dynamic>{��          ...raw,��=          'createdAt': _normalizeTimestamp(raw['createdAt']),��E          'activeFromDay': _normalizeTimestamp(raw['activeFromDay']),��#          'shopLifecycleChangedAt':��A              _normalizeTimestamp(raw['shopLifecycleChangedAt']),��          'dpdpRetentionUntil':��=              _normalizeTimestamp(raw['dpdpRetentionUntil']),��        });��      } else {��%        shop = _fallbackShop(shopId);��      }��    } catch (e) {��/      _log.warning('Shop doc read failed: $e');��#      shop = _fallbackShop(shopId);��    }�h?�,    // Fetch ShopThemeTokens (with fallback)��     ShopThemeTokens themeTokens;��	    try {��(      _log.info('Reading theme doc...');��&      final themeDoc = await firestore��          .collection('shops')��          .doc(shopId)��          .collection('theme')��          .doc('current')��          .get();��7      if (themeDoc.exists && themeDoc.data() != null) {��%        final raw = themeDoc.data()!;��F        // Normalize Timestamp fields — Firestore stores DateTime as��A        // Timestamp objects but Freezed expects ISO8601 strings.��A        themeTokens = ShopThemeTokens.fromJson(<String, dynamic>{��          ...raw,��=          'updatedAt': _normalizeTimestamp(raw['updatedAt']),��=          'createdAt': _normalizeTimestamp(raw['createdAt']),��        });��      } else {��C        themeTokens = ShopThemeTokens.sunilTradingCompanyDefault();��      }��    } catch (e) {��0      _log.warning('Theme doc read failed: $e');��A      themeTokens = ShopThemeTokens.sunilTradingCompanyDefault();��    }�h?�    // Step 3: Resolve locale��D    _log.info('Firestore reads done, getting SharedPreferences...');��8    final prefs = await SharedPreferences.getInstance();��?    _log.info('SharedPreferences loaded, resolving locale...');��7    final remoteConfig = FirebaseRemoteConfig.instance;��@    final userOverride = prefs.getString(_localePrefsKey) ?? '';�h?�+    final strings = LocaleResolver.resolve(��!      remoteConfig: remoteConfig,��!      userOverride: userOverride,��    );��*    final localeCode = strings.localeCode;�h?�Q    _log.info('Onboarding complete — locale=$localeCode, shop=${shop.shopId}');�h?�    return OnboardingState(��      themeTokens: themeTokens,��      strings: strings,��      localeCode: localeCode,��      user: user,��      shop: shop,��    );��  }�h?�A  /// Toggle locale between hi/en. Persists to SharedPreferences.��  /// B1.2 AC #7.��%  Future<void> toggleLocale() async {��&    final current = state.valueOrNull;��     if (current == null) return;�h?�=    final newCode = current.localeCode == 'hi' ? 'en' : 'hi';��7    final newStrings = LocaleResolver.forCode(newCode);�h?�8    final prefs = await SharedPreferences.getInstance();��4    await prefs.setString(_localePrefsKey, newCode);�h?�&    state = AsyncData(OnboardingState(��'      themeTokens: current.themeTokens,��      strings: newStrings,��      localeCode: newCode,��      user: current.user,��      shop: current.shop,��    ));��  }�h?�;  /// Refresh shop theme tokens from Firestore. B1.2 AC #6.��%  Future<void> refreshTheme() async {��&    final current = state.valueOrNull;��     if (current == null) return;�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��1    final firestore = FirebaseFirestore.instance;��$    final themeDoc = await firestore��        .collection('shops')��        .doc(shopId)��        .collection('theme')��        .doc('current')��        .get();�h?�     ShopThemeTokens themeTokens;��5    if (themeDoc.exists && themeDoc.data() != null) {��?      themeTokens = ShopThemeTokens.fromJson(themeDoc.data()!);��    } else {��A      themeTokens = ShopThemeTokens.sunilTradingCompanyDefault();��    }�h?�&    state = AsyncData(OnboardingState(��      themeTokens: themeTokens,��      strings: current.strings,��%      localeCode: current.localeCode,��      user: current.user,��      shop: current.shop,��    ));��  }�h?�K  /// Fallback Shop for when Firestore is unavailable or permission denied.��3  static Shop _fallbackShop(String shopId) => Shop(��        shopId: shopId,��+        brandName: 'Sunil Trading Company',��X        brandNameDevanagari: 'सुनील ट्रेडिंग कंपनी',��        ownerUid: '',��!        market: 'Harringtonganj',��"        createdAt: DateTime.now(),��&        activeFromDay: DateTime.now(),��      );�h?�L  /// Normalize Firestore Timestamp → ISO8601 for Freezed JSON round-trip.��5  static Object? _normalizeTimestamp(Object? value) {��#    if (value == null) return null;��D    if (value is Timestamp) return value.toDate().toIso8601String();��:    if (value is DateTime) return value.toIso8601String();��    return value;��  }�hNh?ehtKhuKhvKhwK+ubhxj@a  hy]�u}�(�children�]�(}�(jKa  ��detail��v({required this.themeTokens, required this.strings, required this.localeCode, required this.user, required this.shop})�jLa  K	jMa  �OnboardingState�jOa  }�(jQa  }�(jSa  KjTa  K"ujUa  }�(jSa  KjTa  KuujWa  }�(jQa  }�(jSa  KjTa  KujUa  }�(jSa  KjTa  Kuuh"}�(h$�wfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/onboarding/onboarding_controller.dart�h&j2b  h'�mC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart�h)j^a  uh*h,)��}�(h/jaa  htKhuKhvK"hwKubhxj+b  hy]�u}�(jKa  �jLa  KjMa  �themeTokens�jOa  }�(jQa  }�(jSa  K#jTa  K%ujUa  }�(jSa  KjTa  K%uujWa  }�(jQa  }�(jSa  K#jTa  K%ujUa  }�(jSa  KjTa  K%uuh"}�(h$�wfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/onboarding/onboarding_controller.dart�h&j@b  h'�mC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart�h)j^a  uh*h,)��}�(h/jaa  htK%huKhvK%hwK#ubhxj+b  hy]�u}�(jKa  �jLa  KjMa  �strings�jOa  }�(jQa  }�(jSa  KjTa  K(ujUa  }�(jSa  KjTa  K(uujWa  }�(jQa  }�(jSa  KjTa  K(ujUa  }�(jSa  KjTa  K(uuh"}�(h$�wfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/onboarding/onboarding_controller.dart�h&jNb  h'�mC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart�h)j^a  uh*h,)��}�(h/jaa  htK(huKhvK(hwKubhxj+b  hy]�u}�(jKa  �jLa  KjMa  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1348: deprecated���detail���({super.key, required this.shopLifecycle, required this.dpdpRetentionUntil, required this.strings, this.onFaqTap, this.onExportTap})��kind�K	�name��DeactivationBanner��range�}�(�end�}�(�	character�K�line�Ku�start�}�(jր  Kj׀  Kuu�selectionRange�}�(jԀ  }�(jր  Kj׀  Kuj؀  }�(jր  Kj׀  Kuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&jӀ  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)�<apps\customer_app\lib\features\shop\deactivation_banner.dart�uh*h,)��}�(h/]�(�P// =============================================================================��M// DeactivationBanner — C3.12 AC #1 + #6: persistent Devanagari banner when��5// shop lifecycle is deactivating or purge_scheduled.��//��?// Renders above all other content. Text comes from AppStrings.��//��F// AC #1: shopLifecycle "deactivating" → banner with retention days.��P// AC #6: shopLifecycle "purge_scheduled" → updated banner with days to purge.��Y// AC #7: "डेटा export कीजिए" button links to B1.13 receipt generation.��0// AC #5: FAQ screen accessible from the banner.��P// =============================================================================�h?�'import 'package:flutter/material.dart';��(import 'package:lib_core/lib_core.dart';�h?�'/// C3.12 — Shop deactivation banner.��///��I/// Displayed when [shopLifecycle] is `deactivating` or `purgeScheduled`.��%/// Hidden when `active` or `purged`.��2class DeactivationBanner extends StatelessWidget {��  const DeactivationBanner({��    super.key,��     required this.shopLifecycle,��%    required this.dpdpRetentionUntil,��    required this.strings,��    this.onFaqTap,��    this.onExportTap,��  });�h?�$  final ShopLifecycle shopLifecycle;��%  final DateTime? dpdpRetentionUntil;��  final AppStrings strings;��  final VoidCallback? onFaqTap;��"  final VoidCallback? onExportTap;�h?�  @override��&  Widget build(BuildContext context) {��0    if (shopLifecycle == ShopLifecycle.active ||��0        shopLifecycle == ShopLifecycle.purged) {��%      return const SizedBox.shrink();��    }�h?�%    final theme = context.yugmaTheme;��    final now = DateTime.now();��4    final retentionDays = dpdpRetentionUntil != null��B        ? dpdpRetentionUntil!.difference(now).inDays.clamp(0, 999)��        : 180;�h?�D    final bannerText = shopLifecycle == ShopLifecycle.purgeScheduled��9        ? strings.shopPurgeScheduledBanner(retentionDays)��8        : strings.shopDeactivatingBanner(retentionDays);�h?�    return Container(��      width: double.infinity,��*      padding: const EdgeInsets.symmetric(��$        horizontal: YugmaSpacing.s4,��"        vertical: YugmaSpacing.s3,��      ),��       decoration: BoxDecoration(��8        color: theme.shopCommit.withValues(alpha: 0.12),��        border: Border(��          bottom: BorderSide(��;            color: theme.shopCommit.withValues(alpha: 0.3),��            width: 1,��          ),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1354: shopLifecycle�jҀ  }�(jԀ  }�(jր  K#j׀  Kuj؀  }�(jր  Kj׀  Kuujڀ  }�(jԀ  }�(jր  K#j׀  Kuj؀  }�(jր  Kj׀  Kuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&j  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htKhuKhvKhwK#ubhxjȀ  hy]�u}�(j̀  �jπ  KjЀ  �dpdpRetentionUntil�jҀ  }�(jԀ  }�(jր  K$j׀  Kuj؀  }�(jր  Kj׀  Kuujڀ  }�(jԀ  }�(jր  K$j׀  Kuj؀  }�(jր  Kj׀  Kuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&jЁ  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htKhuKhvKhwK$ubhxjȀ  hy]�u}�(j̀  �jπ  KjЀ  �strings�jҀ  }�(jԀ  }�(jր  Kj׀  Kuj؀  }�(jր  Kj׀  Kuujڀ  }�(jԀ  }�(jր  Kj׀  Kuj؀  }�(jր  Kj׀  Kuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&jށ  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htKhuKhvKhwKubhxjȀ  hy]�u}�(j̀  �jπ  KjЀ  �onFaqTap�jҀ  }�(jԀ  }�(jր  Kj׀  K uj؀  }�(jր  Kj׀  K uujڀ  }�(jԀ  }�(jր  Kj׀  K uj؀  }�(jր  Kj׀  K uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&j�  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htK huKhvK hwKubhxjȀ  hy]�u}�(j̀  �jπ  KjЀ  �onExportTap�jҀ  }�(jԀ  }�(jր  K!j׀  K!uj؀  }�(jր  Kj׀  K!uujڀ  }�(jԀ  }�(jր  K!j׀  K!uj؀  }�(jր  Kj׀  K!uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&j��  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htK!huKhvK!hwK!ubhxjȀ  hy]�u}�(j̀  �j̀  �(BuildContext context)�jπ  KjЀ  �build�jҀ  }�(jԀ  }�(jր  Kj׀  Ksuj؀  }�(jր  Kj׀  K$uujڀ  }�(jԀ  }�(jր  Kj׀  K$uj؀  }�(jր  K	j׀  K$uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&j	�  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htK$huKhvKshwKubhxjȀ  hy]�uej̀  �jπ  KjЀ  �DeactivationBanner�jҀ  }�(jԀ  }�(jր  Kj׀  Ktuj؀  }�(jր  K j׀  Kuujڀ  }�(jԀ  }�(jր  Kj׀  Kuj؀  }�(jր  Kj׀  Kuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&j�  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htKhuK hvKthwKubhxj��  u}�(jɀ  ]�(}�(j̀  �j̀  �S({super.key, required this.strings, required this.retentionDays, this.onExportTap})�jπ  K	jЀ  �DeactivationFaqScreen�jҀ  }�(jԀ  }�(jր  Kj׀  Kuj؀  }�(jր  Kj׀  Kzuujڀ  }�(jԀ  }�(jր  Kj׀  Kzuj؀  }�(jր  Kj׀  Kzuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&j&�  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htKzhuKhvKhwKubhxj!�  hy]�u}�(j̀  �jπ  KjЀ  �strings�jҀ  }�(jԀ  }�(jր  Kj׀  K�uj؀  }�(jր  Kj׀  K�uujڀ  }�(jԀ  }�(jր  Kj׀  K�uj؀  }�(jր  Kj׀  K�uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dart�h&j4�  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart�h)j�  uh*h,)��}�(h/j�  htK�huKhvK�hwKubhxj!�  hy]�u}�(j̀  �jπ  KjЀ  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1388:         ),��      );��    },��+    transitionDuration: YugmaMotion.normal,��  );�hNh?�1final routerProvider = Provider<GoRouter>((ref) {��=  final onboarding = ref.watch(onboardingControllerProvider);�h?�  return GoRouter(��    initialLocation: '/',��     redirect: (context, state) {��-      final isLoading = onboarding.isLoading;��+      final hasError = onboarding.hasError;��E      final isReady = !isLoading && !hasError && onboarding.hasValue;��6      final isOnSplash = state.matchedLocation == '/';��>      final isOnLanding = state.matchedLocation == '/landing';�h?�A      // Guard: block navigation to /landing before data is ready��>      // (code review blocker #2 — prevents deeplink bypass)��.      if (!isReady && isOnLanding) return '/';�h?�/      // While loading or error, stay on splash��.      if (!isReady && isOnSplash) return null;�h?�1      // Once loaded, redirect splash → landing��3      if (isReady && isOnSplash) return '/landing';�h?�      return null;��    },��    routes: <RouteBase>[��      GoRoute(��        path: '/',��:        builder: (context, state) => const SplashScreen(),��      ),��      GoRoute(��        path: '/landing',��#        builder: (context, state) {��.          final data = onboarding.valueOrNull;��          if (data == null) {��?            // Should not happen due to redirect, but defensive��(            return const SplashScreen();��          }�h?�          return Consumer(��)            builder: (ctx, innerRef, _) {��'              final previews = innerRef��:                  .watch(curatedShortlistsPreviewProvider)��+                  .valueOrNull ?? const [];�h?�7              // Featured products for carousel + grid.��/              final featuredProducts = innerRef��/                  .watch(allActiveSkusProvider)��+                  .valueOrNull ?? const [];�h?�H              // C3.12: Build deactivation banner if shop is not active.��8              final lifecycle = data.shop.shopLifecycle;��)              Widget? deactivationBanner;��6              if (lifecycle != ShopLifecycle.active) {��8                deactivationBanner = DeactivationBanner(��+                  shopLifecycle: lifecycle,��C                  dpdpRetentionUntil: data.shop.dpdpRetentionUntil,��(                  strings: data.strings,��D                  onFaqTap: () => context.push('/deactivation-faq'),��                );��              }�h?�J              // B1.9: Presence banner (defaults to available — hidden).��4              final presenceBanner = PresenceBanner(��,                presenceStatus: 'available',��$                presenceMessage: '',��&                strings: data.strings,��              );�h?�$              return BharosaLanding(��/                onShortlistTap: (occasionTag) {��:                  context.push('/shortlist/$occasionTag');��                },��&                onGreetingPlay: () {},��(                autoPlayGreeting: false,��+                onPresenceVoiceNote: () {},��,                previewShortlists: previews,��&                strings: data.strings,��%                hasGreetingVoiceNote:��D                    data.themeTokens.greetingVoiceNoteId.isNotEmpty,��+                greetingDurationSeconds: 0,��3                currentLocaleCode: data.localeCode,��$                onLocaleToggle: () {��Q                  ref.read(onboardingControllerProvider.notifier).toggleLocale();��                },��%                onRefresh: () async {��C                  ref.invalidate(curatedShortlistsPreviewProvider);��8                  ref.invalidate(allActiveSkusProvider);��                  await ref��B                      .read(onboardingControllerProvider.notifier)��&                      .refreshTheme();��                },��:                onMyListTap: () => context.push('/draft'),��;                onOrdersTap: () => context.push('/orders'),��;                onUdhaarTap: () => context.push('/udhaar'),��.                shopLifecycle: lifecycle.name,��A                dpdpRetentionUntil: data.shop.dpdpRetentionUntil,��N                onDeactivationFaqTap: () => context.push('/deactivation-faq'),��,                presenceStatus: 'available',��$                presenceMessage: '',��7                deactivationBanner: deactivationBanner,��/                presenceBanner: presenceBanner,��3                featuredProducts: featuredProducts,��E                onProductTap: (skuId) => context.push('/sku/$skuId'),��              );��            },��          );��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1425: j`�  Kuja�  }�(j_�  K	j`�  Kuuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j\�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)�Bapps\customer_app\test\features\shop\deactivation_banner_test.dart�uh*h,)��}�(h/]�(�P// =============================================================================��-// DeactivationBanner — C3.12 widget tests.��//��	// Tests:��+//   1. Hidden when shopLifecycle == active��5//   2. Shows deactivating banner with retention days��7//   3. Shows purge_scheduled banner with days to purge��+//   4. Hidden when shopLifecycle == purged��>//   5. FAQ and export buttons visible when callbacks provided��P// =============================================================================�h?�'import 'package:flutter/material.dart';��0import 'package:flutter_test/flutter_test.dart';��(import 'package:lib_core/lib_core.dart';�h?�Eimport 'package:customer_app/features/shop/deactivation_banner.dart';�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1426: void main() {��!  const strings = AppStringsHi();�h?�H  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));�h?�"  group('DeactivationBanner', () {��4    test('hidden when shopLifecycle is active', () {��(      final widget = DeactivationBanner(��,        shopLifecycle: ShopLifecycle.active,��!        dpdpRetentionUntil: null,��        strings: strings,��      );�h?�=      // The build method returns SizedBox.shrink for active.��8      // We verify by checking the build logic directly.��A      expect(ShopLifecycle.active, equals(ShopLifecycle.active));��    });�h?�=    testWidgets('shows deactivating banner', (tester) async {��J      final retentionDate = DateTime.now().add(const Duration(days: 150));�h?�#      await tester.pumpWidget(wrap(��        DeactivationBanner(��4          shopLifecycle: ShopLifecycle.deactivating,��,          dpdpRetentionUntil: retentionDate,��          strings: strings,��          onFaqTap: () {},��          onExportTap: () {},��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1427:         ),��	      ));�h?�/      // Banner text should contain key phrases��W      expect(find.textContaining('बंद हो रही है'), findsOneWidget);��      // FAQ link��J      expect(find.text(strings.shopDeactivationFaqTitle), findsOneWidget);��      // Export CTA��?      expect(find.text(strings.dataExportCta), findsOneWidget);��    });�h?�@    testWidgets('shows purge_scheduled banner', (tester) async {��I      final retentionDate = DateTime.now().add(const Duration(days: 30));�h?�#      await tester.pumpWidget(wrap(��        DeactivationBanner(��6          shopLifecycle: ShopLifecycle.purgeScheduled,��,          dpdpRetentionUntil: retentionDate,��          strings: strings,��          onFaqTap: () {},��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1428:         ),��	      ));�h?�      // Purge banner text��\      expect(find.textContaining('हटा दिया जाएगा'), findsOneWidget);��    });�h?�G    testWidgets('hidden when shopLifecycle is purged', (tester) async {��#      await tester.pumpWidget(wrap(��        DeactivationBanner(��.          shopLifecycle: ShopLifecycle.purged,��#          dpdpRetentionUntil: null,��          strings: strings,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1429:         ),��	      ));�h?�:      // Should render SizedBox.shrink — no text visible��=      expect(find.textContaining('बंद'), findsNothing);��=      expect(find.textContaining('हटा'), findsNothing);��    });�h?�S    testWidgets('FAQ and export buttons hidden when no callbacks', (tester) async {��J      final retentionDate = DateTime.now().add(const Duration(days: 100));�h?�#      await tester.pumpWidget(wrap(��        DeactivationBanner(��4          shopLifecycle: ShopLifecycle.deactivating,��,          dpdpRetentionUntil: retentionDate,��          strings: strings,��          // No callbacks��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1431:         ),��	      ));�h?�J      expect(find.text(strings.shopDeactivationFaqTitle), findsOneWidget);��_      expect(find.textContaining('दुकान क्यों बंद'), findsOneWidget);��O      expect(find.textContaining('मेरे पैसे'), findsOneWidget);��J      expect(find.textContaining('150 दिन तक'), findsOneWidget);��    });��  });�hNh?ehtKhuKhvKhwKHubhxjQ�  hy]�u}�(jR�  ]�(}�(jU�  �jX�  KjY�  �+test("hidden when shopLifecycle is active")�j[�  }�(j]�  }�(j_�  Kj`�  K!uja�  }�(j_�  Kj`�  Kuujc�  }�(j]�  }�(j_�  Kj`�  Kuja�  }�(j_�  Kj`�  Kuuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j֌  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htKhuKhvK!hwKubhxjҌ  hy]�u}�(jU�  �jX�  KjY�  �(testWidgets("shows deactivating banner")�j[�  }�(j]�  }�(j_�  Kj`�  K6uja�  }�(j_�  Kj`�  K#uujc�  }�(j]�  }�(j_�  Kj`�  K#uja�  }�(j_�  Kj`�  K#uuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htK#huKhvK6hwKubhxjҌ  hy]�u}�(jU�  �jX�  KjY�  �+testWidgets("shows purge_scheduled banner")�j[�  }�(j]�  }�(j_�  Kj`�  KFuja�  }�(j_�  Kj`�  K8uujc�  }�(j]�  }�(j_�  Kj`�  K8uja�  }�(j_�  Kj`�  K8uuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htK8huKhvKFhwKubhxjҌ  hy]�u}�(jU�  �jX�  KjY�  �2testWidgets("hidden when shopLifecycle is purged")�j[�  }�(j]�  }�(j_�  Kj`�  KTuja�  }�(j_�  Kj`�  KHuujc�  }�(j]�  }�(j_�  Kj`�  KHuja�  }�(j_�  Kj`�  KHuuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j �  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htKHhuKhvKThwKubhxjҌ  hy]�u}�(jU�  �jX�  KjY�  �>testWidgets("FAQ and export buttons hidden when no callbacks")�j[�  }�(j]�  }�(j_�  Kj`�  Kduja�  }�(j_�  Kj`�  KVuujc�  }�(j]�  }�(j_�  Kj`�  KVuja�  }�(j_�  Kj`�  KVuuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htKVhuKhvKdhwKubhxjҌ  hy]�uejU�  �jX�  KjY�  �group("DeactivationBanner")�j[�  }�(j]�  }�(j_�  Kj`�  Keuja�  }�(j_�  Kj`�  Kuujc�  }�(j]�  }�(j_�  Kj`�  Kuja�  }�(j_�  Kj`�  Kuuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htKhuKhvKehwKubhxjQ�  u}�(jR�  ]�}�(jU�  �jX�  KjY�  � testWidgets("renders FAQ items")�j[�  }�(j]�  }�(j_�  Kj`�  Ktuja�  }�(j_�  Kj`�  Khuujc�  }�(j]�  }�(j_�  Kj`�  Khuja�  }�(j_�  Kj`�  Khuuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j*�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htKhhuKhvKthwKubhxj&�  hy]�uajU�  �jX�  KjY�  �group("DeactivationFaqScreen")�j[�  }�(j]�  }�(j_�  Kj`�  Kuuja�  }�(j_�  Kj`�  Kguujc�  }�(j]�  }�(j_�  Kj`�  Kguja�  }�(j_�  Kj`�  Kguuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&j7�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htKghuKhvKuhwKubhxjQ�  uejU�  �jV�  �()�jX�  KjY�  �main�j[�  }�(j]�  }�(j_�  Kj`�  Kvuja�  }�(j_�  K j`�  Kuujc�  }�(j]�  }�(j_�  K	j`�  Kuja�  }�(j_�  Kj`�  Kuuh"}�(h$�ufile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/features/shop/deactivation_banner_test.dart�h&jD�  h'�kC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart�h)jj�  uh*h,)��}�(h/jm�  htKhuK hvKvhwKubhxjG�  uahxj=�  uahxjψ  uehxjň  u}�(j5  �widget_test�j7  j<  h&}�(j>  }�(j@  K jA  K ujB  }�(j@  KjA  K uujD  jQ�  h"}�(h$�Zfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/test/widget_test.dart�h&jQ�  h'�PC:\Alok\Business Projects\Almira-Project\apps\customer_app\test\widget_test.dart�h)�'apps\customer_app\test\widget_test.dart�uhy]�}�(�children�]�}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1521:   network,�h?�L  /// Firestore rule rejected the write (App Check failure, shopId mismatch,��'  /// shopLifecycle != 'active', etc.).��  unauthorized,�h?�N  /// The `firestore_writes_blocked` kill-switch flag is active. Caller should��g  /// surface a friendly "भेज नहीं पा रहे" message and NOT retry automatically.��  killSwitchActive,�h?�H  /// Method was called on a backend that doesn't support it. In v1 this��H  /// means `sendText` / `sendVoiceNote` / `observeMessages` were called��H  /// after `openConversation` returned an [ExternalConversationHandle].��F  /// Indicates a caller bug (UI forgot to switch on the handle type).��  notSupported,�h?�K  /// Underlying provider rejected the request for a reason we don't model.��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1739: deprecated���kind�K�name��occasionTag��range�}�(�end�}�(�	character�K�line�K!u�start�}�(j��  Kj��  K!uu�selectionRange�}�(j��  }�(j��  Kj��  K!uj��  }�(j��  Kj��  K!uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j��  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)�Ipackages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�uh*h,)��}�(h/]�(��// ═══════════════════════════════════════════════════════════════════════════��:// BharosaLanding — "Editorial Showroom" landing screen.��//��G// Aesthetic: Myntra's aspirational banners + Flipkart's clean category��H// circles + Amazon's image-dominant product grid + Meesho's streamlined��D// simplicity. The shopkeeper's voice greeting is the ONE feature no��G// Flipkart/Amazon/Myntra has — it gets the warmest visual treatment.��//��L// Layout rhythm (intentional pacing — dense→breathe→dense→breathe):��2//   1. Header bar (dense — compact, functional)��<//   2. Hero carousel (BREATHE — full-bleed, aspirational)��;//   3. Category circles (dense — quick scan, functional)��;//   4. Voice greeting (BREATHE — warm, personal, unique)��8//   5. Product grid (dense — shopping mode, browsing)��6//   6. Trust footer (BREATHE — confidence, closure)��//��B// ALL strings from AppStrings. ALL theme from context.yugmaTheme.���// ═══════════════════════════════════════════════════════════════════════════�h?�import 'dart:async';��'import 'package:flutter/material.dart';��'import 'package:flutter/services.dart';�h?�(import '../../locale/strings_base.dart';��)import '../../models/inventory_sku.dart';��!import '../../theme/tokens.dart';��0import '../../theme/yugma_theme_extension.dart';��+import '../yugma_connectivity_banner.dart';��$import 'shopkeeper_face_frame.dart';��'import 'shopkeeper_presence_dock.dart';�h?�7/// Data class for the curated shortlist preview tiles.��class CuratedShortlistPreview {��  final String occasionTag;��  final String occasionLabel;��  final int skuCount;�h?�!  const CuratedShortlistPreview({��    required this.occasionTag,��     required this.occasionLabel,��    required this.skuCount,��  });�hNh?�D/// The Bharosa landing screen — first screen every customer sees.��-class BharosaLanding extends StatefulWidget {��9  final void Function(String occasionTag) onShortlistTap;��$  final VoidCallback onGreetingPlay;��  final bool autoPlayGreeting;��)  final VoidCallback onPresenceVoiceNote;��8  final List<CuratedShortlistPreview> previewShortlists;��  final AppStrings strings;��"  final bool hasGreetingVoiceNote;��$  final int greetingDurationSeconds;��%  final VoidCallback? onLocaleToggle;��!  final String currentLocaleCode;��+  final Future<void> Function()? onRefresh;��"  final VoidCallback? onMyListTap;��"  final VoidCallback? onOrdersTap;��"  final VoidCallback? onUdhaarTap;��  final String? shopLifecycle;��%  final DateTime? dpdpRetentionUntil;��+  final VoidCallback? onDeactivationFaqTap;��  final String presenceStatus;��  final String presenceMessage;��#  final Widget? deactivationBanner;��  final Widget? presenceBanner;��,  final List<InventorySku> featuredProducts;��2  final void Function(String skuId)? onProductTap;�h?�  const BharosaLanding({��    super.key,��!    required this.onShortlistTap,��!    required this.onGreetingPlay,��#    required this.autoPlayGreeting,��&    required this.onPresenceVoiceNote,��$    required this.previewShortlists,��    required this.strings,��&    this.hasGreetingVoiceNote = false,��%    this.greetingDurationSeconds = 0,��    this.onLocaleToggle,��"    this.currentLocaleCode = 'hi',��    this.onRefresh,��    this.onMyListTap,��    this.onOrdersTap,��    this.onUdhaarTap,��    this.shopLifecycle,��    this.dpdpRetentionUntil,��    this.onDeactivationFaqTap,��&    this.presenceStatus = 'available',��    this.presenceMessage = '',��    this.deactivationBanner,��    this.presenceBanner,��%    this.featuredProducts = const [],��    this.onProductTap,��  });�h?�  @override��@  State<BharosaLanding> createState() => _BharosaLandingState();�hNh?�8class _BharosaLandingState extends State<BharosaLanding>��)    with SingleTickerProviderStateMixin {��  bool _isMuted = false;��5  late final AnimationController _entranceController;��.  late final PageController _bannerController;��  Timer? _bannerTimer;��  int _currentBannerPage = 0;�h?�  @override��  void initState() {��    super.initState();��.    _entranceController = AnimationController(��      vsync: this,��2      duration: const Duration(milliseconds: 800),��    );��?    _bannerController = PageController(viewportFraction: 0.92);��6    WidgetsBinding.instance.addPostFrameCallback((_) {��$      _entranceController.forward();��$      if (widget.autoPlayGreeting &&��(          widget.hasGreetingVoiceNote &&��          !_isMuted) {��        Future.delayed(��,          const Duration(milliseconds: 800),��           widget.onGreetingPlay,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1762: shopLifecycle�j��  }�(j��  }�(j��  Kj��  K<uj��  }�(j��  Kj��  K<uuj��  }�(j��  }�(j��  Kj��  K<uj��  }�(j��  Kj��  K<uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK<huKhvK<hwKubhxj�  hy]�u}�(j��  �j��  Kj��  �dpdpRetentionUntil�j��  }�(j��  }�(j��  K$j��  K=uj��  }�(j��  Kj��  K=uuj��  }�(j��  }�(j��  K$j��  K=uj��  }�(j��  Kj��  K=uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK=huKhvK=hwK$ubhxj�  hy]�u}�(j��  �j��  Kj��  �onDeactivationFaqTap�j��  }�(j��  }�(j��  K*j��  K>uj��  }�(j��  Kj��  K>uuj��  }�(j��  }�(j��  K*j��  K>uj��  }�(j��  Kj��  K>uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j��  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK>huKhvK>hwK*ubhxj�  hy]�u}�(j��  �j��  Kj��  �presenceStatus�j��  }�(j��  }�(j��  Kj��  K?uj��  }�(j��  Kj��  K?uuj��  }�(j��  }�(j��  Kj��  K?uj��  }�(j��  Kj��  K?uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK?huKhvK?hwKubhxj�  hy]�u}�(j��  �j��  Kj��  �presenceMessage�j��  }�(j��  }�(j��  Kj��  K@uj��  }�(j��  Kj��  K@uuj��  }�(j��  }�(j��  Kj��  K@uj��  }�(j��  Kj��  K@uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK@huKhvK@hwKubhxj�  hy]�u}�(j��  �j��  Kj��  �deactivationBanner�j��  }�(j��  }�(j��  K"j��  KAuj��  }�(j��  Kj��  KAuuj��  }�(j��  }�(j��  K"j��  KAuj��  }�(j��  Kj��  KAuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j(�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKAhuKhvKAhwK"ubhxj�  hy]�u}�(j��  �j��  Kj��  �presenceBanner�j��  }�(j��  }�(j��  Kj��  KBuj��  }�(j��  Kj��  KBuuj��  }�(j��  }�(j��  Kj��  KBuj��  }�(j��  Kj��  KBuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j6�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKBhuKhvKBhwKubhxj�  hy]�u}�(j��  �j��  Kj��  �featuredProducts�j��  }�(j��  }�(j��  K+j��  KCuj��  }�(j��  Kj��  KCuuj��  }�(j��  }�(j��  K+j��  KCuj��  }�(j��  Kj��  KCuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&jD�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKChuKhvKChwK+ubhxj�  hy]�u}�(j��  �j��  Kj��  �onProductTap�j��  }�(j��  }�(j��  K1j��  KDuj��  }�(j��  K%j��  KDuuj��  }�(j��  }�(j��  K1j��  KDuj��  }�(j��  K%j��  KDuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&jR�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKDhuK%hvKDhwK1ubhxj�  hy]�u}�(j��  �j��  Xl  ({super.key, required this.onShortlistTap, required this.onGreetingPlay, required this.autoPlayGreeting, required this.onPresenceVoiceNote, required this.previewShortlists, required this.strings, this.hasGreetingVoiceNote = false, this.greetingDurationSeconds = 0, this.onLocaleToggle, this.currentLocaleCode = 'hi', this.onRefresh, this.onMyListTap, this.onOrdersTap, this.onUdhaarTap, this.shopLifecycle, this.dpdpRetentionUntil, this.onDeactivationFaqTap, this.presenceStatus = 'available', this.presenceMessage = '', this.deactivationBanner, this.presenceBanner, this.featuredProducts = const [], this.onProductTap})�j��  K	j��  �BharosaLanding�j��  }�(j��  }�(j��  Kj��  K_uj��  }�(j��  Kj��  KFuuj��  }�(j��  }�(j��  Kj��  KFuj��  }�(j��  Kj��  KFuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&ja�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKFhuKhvK_hwKubhxj�  hy]�u}�(j��  �j��  �()�j��  Kj��  �createState�j��  }�(j��  }�(j��  K@j��  Kbuj��  }�(j��  Kj��  Kbuuj��  }�(j��  }�(j��  K#j��  Kbuj��  }�(j��  Kj��  Kbuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&jp�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKbhuKhvKbhwK@ubhxj�  hy]�uej��  �j��  Kj��  �BharosaLanding�j��  }�(j��  }�(j��  Kj��  Kcuj��  }�(j��  K j��  K-uuj��  }�(j��  }�(j��  Kj��  K-uj��  }�(j��  Kj��  K-uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j}�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK-huK hvKchwKubhxj��  u}�(j��  ]�(}�(j��  �j��  Kj��  �_isMuted�j��  }�(j��  }�(j��  Kj��  Kguj��  }�(j��  Kj��  Kguuj��  }�(j��  }�(j��  Kj��  Kguj��  }�(j��  Kj��  Kguuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j��  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKghuKhvKghwKubhxj��  hy]�u}�(j��  �j��  Kj��  �_entranceController�j��  }�(j��  }�(j��  K4j��  Khuj��  }�(j��  K!j��  Khuuj��  }�(j��  }�(j��  K4j��  Khuj��  }�(j��  K!j��  Khuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j��  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKhhuK!hvKhhwK4ubhxj��  hy]�u}�(j��  �j��  Kj��  �_bannerController�j��  }�(j��  }�(j��  K-j��  Kiuj��  }�(j��  Kj��  Kiuuj��  }�(j��  }�(j��  K-j��  Kiuj��  }�(j��  Kj��  Kiuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j��  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKihuKhvKihwK-ubhxj��  hy]�u}�(j��  �j��  Kj��  �_bannerTimer�j��  }�(j��  }�(j��  Kj��  Kjuj��  }�(j��  K	j��  Kjuuj��  }�(j��  }�(j��  Kj��  Kjuj��  }�(j��  K	j��  Kjuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j��  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKjhuK	hvKjhwKubhxj��  hy]�u}�(j��  �j��  Kj��  �_currentBannerPage�j��  }�(j��  }�(j��  Kj��  Kkuj��  }�(j��  Kj��  Kkuuj��  }�(j��  }�(j��  Kj��  Kkuj��  }�(j��  Kj��  Kkuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&jĭ  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKkhuKhvKkhwKubhxj��  hy]�u}�(j��  �j��  �()�j��  Kj��  �	initState�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  Knuuj��  }�(j��  }�(j��  Kj��  Knuj��  }�(j��  Kj��  Knuuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&jӭ  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htKnhuKhvK�hwKubhxj��  hy]�u}�(j��  �j��  �()�j��  Kj��  �_startBannerAutoScroll�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK�huKhvK�hwKubhxj��  hy]�u}�(j��  �j��  �()�j��  Kj��  �dispose�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuh"}�(h$�|file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart�h&j�  h'�rC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart�h)j��  uh*h,)��}�(h/j��  htK�huKhvK�hwKubhxj��  hy]�u}�(j��  �j��  �(String tag)�j��  Kj��  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4931: �name��active��range�}�(�end�}�(�	character�K�line�Ku�start�}�(j� Kj� Kuu�selectionRange�}�(j� }�(j� Kj� Kuj  }�(j� Kj� Kuuh"}�(h$�]file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/shop.dart�h&j� h'�SC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart�h)�*packages\lib_core\lib\src\models\shop.dart�uh*h,)��}�(h/]�(�P// =============================================================================��E// Shop — Freezed model for the top-level /shops/{shopId} document.��//��;// Schema per SAD v1.0.4 §5 with ADR-013 lifecycle fields.��P// Every field traces to a specific architectural decision — do not add fields��// without an ADR.��P// =============================================================================�h?�<import 'package:freezed_annotation/freezed_annotation.dart';�h?�part 'shop.freezed.dart';��part 'shop.g.dart';�h?�3/// Shop lifecycle state machine (ADR-013, v1.0.4).��///��/// Transitions:��<///   active → deactivating → purge_scheduled → purged��///��K/// Only `active` permits client writes. All other states freeze writes via��A/// the `shopIsWritable(shopId)` rule helper, so Cloud Function 8��N/// (`shopDeactivationSweep`) owns all mutations during lifecycle transitions.��enum ShopLifecycle {��  @JsonValue('active')��	  active,�h?�  @JsonValue('deactivating')��  deactivating,�h?�  @JsonValue('purge_scheduled')��  purgeScheduled,�h?�  @JsonValue('purged')��	  purged,�hNh?�,/// Shop document — top-level tenant root.��///��;/// Scoped by `shopId` which is a human-readable slug (e.g.��6/// `sunil-trading-company`), NOT a UUID, per ADR-003.��@freezed��class Shop with _$Shop {��  const factory Shop({��    required String shopId,��    required String brandName,��(    required String brandNameDevanagari,��    required String ownerUid,��    required String market,��     required DateTime createdAt,��$    required DateTime activeFromDay,�h?�2    // ---- ADR-013 lifecycle fields (v1.0.4) ----�h?�K    /// Current lifecycle state. `active` = normal operation, anything else��0    /// freezes client writes via security rule.��?    @Default(ShopLifecycle.active) ShopLifecycle shopLifecycle,�h?�D    /// Server timestamp recorded when `shopLifecycle` last changed.��%    DateTime? shopLifecycleChangedAt,�h?�B    /// Free-text reason the shopkeeper provided when deactivating��H    /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.��     String? shopLifecycleReason,�h?�G    /// Absolute date after which the DPDP retention window expires and��I    /// `shopDeactivationSweep` Function 8 performs scoped deletion. Null��'    /// when `shopLifecycle == active`.��!    DateTime? dpdpRetentionUntil,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4932:   }) = _Shop;�h?�K  factory Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);�h?�  const Shop._();�h?�8  /// True iff the shop is currently mutable by clients.��G  /// Mirrors the `shopIsWritable(shopId)` helper in `firestore.rules`.��?  bool get isWritable => shopLifecycle == ShopLifecycle.active;��      hNh?ehtKhuKhvKhwKubhxj� hy]�u}�(j� �j� K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4937: ShopLifecycle�j� }�(j� }�(j� Kj� K!uj  }�(j� K j� Kuuj }�(j� }�(j� Kj� Kuj  }�(j� Kj� Kuuh"}�(h$�]file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/shop.dart�h&ju h'�SC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart�h)j	 uh*h,)��}�(h/j htKhuK hvK!hwKubhxj� u}�(j� ]�(}�(j� ��detail�Xc  ({required String shopId, required String brandName, required String brandNameDevanagari, required String ownerUid, required String market, required DateTime createdAt, required DateTime activeFromDay, @Default(ShopLifecycle.active) ShopLifecycle shopLifecycle, DateTime? shopLifecycleChangedAt, String? shopLifecycleReason, DateTime? dpdpRetentionUntil})�j� K	j� �Shop�j� }�(j� }�(j� K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5022:   // Reads��P  // ---------------------------------------------------------------------------�h?�"  /// Read a single shop document.��.  Future<Shop?> getShop(String shopId) async {��	    try {��9      final snap = await _collection().doc(shopId).get();��$      if (!snap.exists) return null;��      final raw = snap.data()!;��-      return Shop.fromJson(<String, dynamic>{��        ...raw,��        'shopId': shopId,��;        'createdAt': _normalizeTimestamp(raw['createdAt']),��C        'activeFromDay': _normalizeTimestamp(raw['activeFromDay']),��!        'shopLifecycleChangedAt':��?            _normalizeTimestamp(raw['shopLifecycleChangedAt']),��M        'dpdpRetentionUntil': _normalizeTimestamp(raw['dpdpRetentionUntil']),��	      });��&    } on FirebaseException catch (e) {��      throw ShopRepoException(��        e.code,��>        'Failed to read shop $shopId: ${e.message ?? e.code}',��      );��    }��  }�h?�)  /// Watch a shop document in real-time.��9  Stream<Shop?> watchShop(String shopId) => _collection()��      .doc(shopId)��      .snapshots()��      .map((snap) {��&        if (!snap.exists) return null;��!        final raw = snap.data()!;��/        return Shop.fromJson(<String, dynamic>{��          ...raw,��          'shopId': shopId,��=          'createdAt': _normalizeTimestamp(raw['createdAt']),��E          'activeFromDay': _normalizeTimestamp(raw['activeFromDay']),��#          'shopLifecycleChangedAt':��A              _normalizeTimestamp(raw['shopLifecycleChangedAt']),��          'dpdpRetentionUntil':��=              _normalizeTimestamp(raw['dpdpRetentionUntil']),��        });��      })��      .handleError(��        (Object e) {��,          final fe = e as FirebaseException;��"          throw ShopRepoException(��            fe.code,��E            'Failed to watch shop $shopId: ${fe.message ?? fe.code}',��          );��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5222: void main() {��$  group('CommsChannelWhatsApp', () {��)    late FakeFirebaseFirestore firestore;��&    late CommsChannelWhatsApp adapter;�h?�+    const shopId = 'sunil-trading-company';��$    const projectId = 'proj_abc123';�h?�    setUp(() {��*      firestore = FakeFirebaseFirestore();��;      adapter = CommsChannelWhatsApp(firestore: firestore);��    });�h?�    Future<void> seedShop({��0      String whatsappNumber = '+91 98765 43210',��V      String displayName = 'सुनील ट्रेडिंग कंपनी',��    }) async {��A      await firestore.doc('shops/$shopId').set(<String, dynamic>{��        'shopId': shopId,��#        'displayName': displayName,��6        'displayNameEnglish': 'Sunil Trading Company',��)        'whatsappNumber': whatsappNumber,��"        'shopLifecycle': 'active',��	      });��    }�h?�    Future<void> seedProject({��      int totalAmount = 22000,��      int lineItemsCount = 2,��    }) async {��C      await firestore.doc('shops/$shopId/projects/$projectId').set(��        <String, dynamic>{��!          'projectId': projectId,��          'shopId': shopId,��%          'totalAmount': totalAmount,��+          'lineItemsCount': lineItemsCount,��          'state': 'draft',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5434: // Helpers��P// -----------------------------------------------------------------------------�h?�EShop _minimalShop({ShopLifecycle lifecycle = ShopLifecycle.active}) {��  final now = DateTime.now();��  return Shop(��$    shopId: 'sunil-trading-company',��'    brandName: 'Sunil Trading Company',��T    brandNameDevanagari: 'सुनील ट्रेडिंग कंपनी',��    ownerUid: 'op-1',��&    market: 'Harringtonganj, Ayodhya',��    createdAt: now,��    activeFromDay: now,��    shopLifecycle: lifecycle,��  );�hNh?�%Project _minimalProject() => Project(��      projectId: 'p1',��&      shopId: 'sunil-trading-company',��      customerId: 'c1',��      customerUid: 'uid-1',��$      lineItems: const <LineItem>[],��       createdAt: DateTime.now(),��    );�h?ehtK,huKhvK8hwKubhxjb hy]�u}�(j
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5814:         ),��      ),��    );��  }�hNh?��// ═════════════════════════════════════════════════════════════════��0// 14. SHOP DEACTIVATION BANNER (C3.12) — v1.1���// ═════════════════════════════════════════════════════════════════��//��F// A single reserved slot at the top of the customer-app screen stack,��H// below the system status bar and above any in-app dock. Persistent —��B// visible on every customer-facing screen during a shop lifecycle��*// transition. Taps expand the FAQ screen.��//��*// UX Spec §4.12, §6.7 states #42–#44.��2// Strings from §5.5 #37–#40. No invented copy.��//��// Constraint 10 compliance:��`//   - No legal jargon. No DPDP Act citations. No मंदिर / धर्म / मंगल.��1// Dark-pattern discipline (UX §10 handoff #15):��F//   - Amber only, never red. Never blinking. Never ticking animation.��I//   - "data will be deleted in N days" is descriptive, never imperative.��//�� // Partition discipline (I6.12):��>//   - This widget is read-only. No customer-side writes touch��J//     Shop.shopLifecycle — that field is operator-owned + system-owned.�h?�Henum ShopLifecycleState { active, deactivating, purgeScheduled, purged }�h?�6class ShopDeactivationBanner extends StatelessWidget {��%  final ShopLifecycleState lifecycle;�h?�H  /// Days until final purge (for `deactivating` and `purge_scheduled`).��#  final int retentionDaysRemaining;�h?�G  /// Short-copy elder-tier variant is forced when `true` — keeps the��H  /// banner on a single wrapped line on 5.5" cheap Android displays per��1  /// AE F14 patch (elder-tier what-if scenario).��  final bool useElderShortCopy;�h?�  final VoidCallback onTapFaq;�h?�H  /// Only shown in `purge_scheduled` — primary action promoted out of��7  /// the FAQ and into the banner itself per state #43.��#  final VoidCallback? onExportData;�h?�   const ShopDeactivationBanner({��    super.key,��    required this.lifecycle,��)    required this.retentionDaysRemaining,��$    required this.useElderShortCopy,��    required this.onTapFaq,��    this.onExportData,��  });�h?�  @override��&  Widget build(BuildContext context) {��1    if (lifecycle == ShopLifecycleState.active) {��%      return const SizedBox.shrink();��    }��%    final theme = context.yugmaTheme;�h?�H    // Amber warning token for `deactivating`; one step warmer amber for��F    // `purge_scheduled`. Red is NEVER used (dark-pattern discipline).��@    final bgColor = lifecycle == ShopLifecycleState.deactivating��$        ? theme.shopBackgroundWarmer��N        : const Color(0xFFF4D9A3); // slightly warmer amber — within palette�h?�    return Material(��      color: bgColor,��      child: InkWell(��        onTap: onTapFaq,��        child: Container(��!          width: double.infinity,��5          // 48dp default / 64dp elder per UX §4.12.��&          constraints: BoxConstraints(��3            minHeight: theme.isElderTier ? 64 : 48,��          ),��.          padding: const EdgeInsets.symmetric(��(            horizontal: YugmaSpacing.s4,��&            vertical: YugmaSpacing.s2,��          ),��          child: Row(��:            crossAxisAlignment: CrossAxisAlignment.center,��            children: [��              Icon(��#                Icons.info_outline,��(                color: theme.shopAccent,��                size: 20,��              ),��5              const SizedBox(width: YugmaSpacing.s2),��              Expanded(��                child: Text(��%                  _bannerCopy(theme),��#                  style: TextStyle(��?                    fontFamily: theme.fontFamilyDevanagariBody,��:                    fontSize: theme.isElderTier ? 14 : 12,��1                    color: theme.shopTextPrimary,��2                    height: YugmaLineHeights.snug,��                  ),��                ),��              ),��C              if (lifecycle == ShopLifecycleState.purgeScheduled &&��,                  onExportData != null) ...[��7                const SizedBox(width: YugmaSpacing.s2),��                Material(��*                  color: theme.shopAccent,��F                  borderRadius: BorderRadius.circular(YugmaRadius.md),��!                  child: InkWell(��H                    borderRadius: BorderRadius.circular(YugmaRadius.md),��(                    onTap: onExportData,��#                    child: Padding(��:                      padding: const EdgeInsets.symmetric(��4                        horizontal: YugmaSpacing.s3,��2                        vertical: YugmaSpacing.s2,��                      ),��"                      child: Text(��4                        // UX Spec §5.5 string #40.��>                        'डेटा export कीजिए',��)                        style: TextStyle(��E                          fontFamily: theme.fontFamilyDevanagariBody,��'                          fontSize: 11,��6                          fontWeight: FontWeight.w600,��7                          color: theme.shopPrimaryDeep,��                        ),��                      ),��                    ),��                  ),��                ),��              ],��            ],��          ),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5823:         );��	      }),��    );��  }�hNh?��// ═════════════════════════════════════════════════════════════════��8// 16. SHOP DEACTIVATION OPS 3-TAP FLOW (S4.19) — v1.1���// ═════════════════════════════════════════════════════════════════��//��L// Bhaiya-role-only. Munshi and son roles MUST NOT see this — the Settings��G// section is hidden, not disabled. The host screen enforces role-based��J// visibility BEFORE routing to this widget; this widget trusts that gate.��//��1// Three taps, never two, never four (UX §4.14):��3//   - Tap 1: informational full-screen explanation��1//   - Tap 2: reason dropdown (4 SAD enum values)��F//   - Tap 3: confirmation dialog with inverted-language reversibility��G//            footer PRINTED ON THE LIVE DIALOG (not in a help tooltip)��//��6// Copy bindings come from UX §5.5 strings #44–#45.��>// No invented strings. No mythic vocabulary. No legal jargon.�h?�enum ShopDeactivationReason {��<  retiring, // रिटायर हो रहा हूँ��@  closingShop, // शॉप बंद कर रहा हूँ��5  illness, // बीमारी / मेडिकल��  other, // अन्य�hNh?�>String shopDeactivationReasonLabel(ShopDeactivationReason r) {��M  // UX Spec §5.5 #44 notes these map 1:1 to SAD v1.0.4 shopLifecycleReason.��  return switch (r) {��W    ShopDeactivationReason.retiring => 'रिटायर हो रहा हूँ',��[    ShopDeactivationReason.closingShop => 'शॉप बंद कर रहा हूँ',��P    ShopDeactivationReason.illness => 'बीमारी / मेडिकल',��3    ShopDeactivationReason.other => 'अन्य',��  };�hNh?��// ─── Tap 1 — informational page ────────────────────────────────────────��8class ShopDeactivationTap1Page extends StatelessWidget {��   final VoidCallback onContinue;��  final VoidCallback onStop;�h?�G  /// The five body paragraphs from strings_hi.dart — one per section��K  /// (customers / orders / udhaar / retention / data purge). UX §6.9 #55.��#  final List<String> sectionBodies;�h?�"  const ShopDeactivationTap1Page({��    super.key,��    required this.onContinue,��    required this.onStop,��     required this.sectionBodies,��)  }) : assert(sectionBodies.length == 5);�h?�  @override��&  Widget build(BuildContext context) {��%    final theme = context.yugmaTheme;��M    // UX Spec §6.9 #55 AE F10 patch — Awadhi-inflected when-clause order.��r    const title = 'जब आप दुकान बंद करेंगे, तो क्या होगा?';��    const sectionTitles = [��      'ग्राहक',��      'ऑर्डर',��      'खाता',��      'डेटा',��      'रसीदें',��    ];�h?�    return Scaffold(��,      backgroundColor: theme.shopBackground,��      appBar: AppBar(��+        backgroundColor: theme.shopSurface,��        elevation: 0,��        title: Text(��          title,��          style: TextStyle(��:            fontFamily: theme.fontFamilyDevanagariDisplay,��2            fontSize: theme.isElderTier ? 20 : 17,��%            color: theme.shopPrimary,��          ),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:1295: deprecated���detail���({super.key, required this.shopLifecycle, required this.dpdpRetentionUntil, required this.strings, this.onFaqTap, this.onExportTap})��kind�K	�name��DeactivationBanner��range�}�(�end�}�(�	character�K�line�Ku�start�}�(j(  Kj)  Kuu�selectionRange�}�(j&  }�(j(  Kj)  Kuj*  }�(j(  Kj)  Kuuu}�(j  �      �j!  Kj"  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:1296: shopLifecycle�j$  }�(j&  }�(j(  K#j)  Kuj*  }�(j(  Kj)  Kuuj,  }�(j&  }�(j(  K#j)  Kuj*  }�(j(  Kj)  Kuuu}�(j  �j!  Kj"  �dpdpRetentionUntil�j$  }�(j&  }�(j(  K$j)  Kuj*  }�(j(  Kj)  Kuuj,  }�(j&  }�(j(  K$j)  Kuj*  }�(j(  Kj)  Kuuu}�(j  �j!  Kj"  �strings�j$  }�(j&  }�(j(  Kj)  Kuj*  }�(j(  Kj)  Kuuj,  }�(j&  }�(j(  Kj)  Kuj*  }�(j(  Kj)  Kuuu}�(j  �j!  Kj"  �onFaqTap�j$  }�(j&  }�(j(  Kj)  K uj*  }�(j(  Kj)  K uuj,  }�(j&  }�(j(  Kj)  K uj*  }�(j(  Kj)  K uuu}�(j  �j!  Kj"  �onExportTap�j$  }�(j&  }�(j(  K!j)  K!uj*  }�(j(  Kj)  K!uuj,  }�(j&  }�(j(  K!j)  K!uj*  }�(j(  Kj)  K!uuu}�(j  �j  �(BuildContext context)�j!  Kj"  �build�j$  }�(j&  }�(j(  Kj)  Ksuj*  }�(j(  Kj)  K$uuj,  }�(j&  }�(j(  Kj)  K$uj*  }�(j(  K	j)  K$uuuej  �j!  Kj"  �DeactivationBanner�j$  }�(j&  }�(j(  Kj)  Ktuj*  }�(j(  K j)  Kuuj,  }�(j&  }�(j(  Kj)  Kuj*  }�(j(  Kj)  Kuuu}�(j  ]�(}�(j  �j  �S({super.key, required this.strings, required this.retentionDays, this.onExportTap})�j!  K	j"  �DeactivationFaqScreen�j$  }�(j&  }�(j(  Kj)  Kuj*  }�(j(  Kj)  Kzuuj,  }�(j&  }�(j(  Kj)  Kzuj*  }�(j(  Kj)  Kzuuu}�(j  �j!  Kj"  �strings�j$  }�(j&  }�(j(  Kj)  K�uj*  }�(j(  Kj)  K�uuj,  }�(j&  }�(j(  Kj)  K�uj*  }�(j(  Kj)  K�uuu}�(j  �j!  Kj"  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:1329: j  Kuj  }�(j  K	j  Kuuu}�(j  ]�(}�(j  �j  Kj  �+test("hidden when shopLifecycle is active")�j  }�(j  }�(j  Kj  K!uj  }�(j  Kj  Kuuj!  }�(j  }�(j  Kj  Kuj  }�(j  Kj  Kuuu}�(j  �j  Kj  �(testWidgets("shows deactivating banner")�j  }�(j  }�(j  Kj  K6uj  }�(j  Kj  K#uuj!  }�(j  }�(j  Kj  K#uj  }�(j  Kj  K#uuu}�(j  �j  Kj  �+testWidgets("shows purge_scheduled banner")�j  }�(j  }�(j  Kj  KFuj  }�(j  Kj  K8uuj!  }�(j  }�(j  Kj  K8uj  }�(j  Kj  K8uuu}�(j  �j  Kj  �2testWidgets("hidden when shopLifecycle is purged")�j  }�(j  }�(j  Kj  KTuj  }�(j  Kj  KHuuj!  }�(j  }�(j  Kj  KHuj  }�(j  Kj  KHuuu}�(j  �j  Kj  �>testWidgets("FAQ and export buttons hidden when no callbacks")�j  }�(j  }�(j  Kj  Kduj  }�(j  Kj  KVuuj!  }�(j  }�(j  Kj  KVuj  }�(j  Kj  KVuuuej  �j  Kj  �group("DeactivationBanner")�j  }�(j  }�(j  Kj  Keuj  }�(j  Kj  Kuuj!  }�(j  }�(j  Kj  Kuj  }�(j  Kj  Kuuu}�(j  ]�}�(j  �j  Kj  � testWidgets("renders FAQ items")�j  }�(j  }�(j  Kj  Ktuj  }�(j  Kj  Khuuj!  }�(j  }�(j  Kj  Khuj  }�(j  Kj  Khuuuaj  �j  Kj  �group("DeactivationFaqScreen")�j  }�(j  }�(j  Kj  Kuuj  }�(j  Kj  Kguuj!  }�(j  }�(j  Kj  Kguj  }�(j  Kj  Kguuuej  �j  �()�j  Kj  �main�j  }�(j  }�(j  Kj  Kvuj  }�(j  K j  Kuuj!  }�(j  }�(j  K	j  Kuj  }�(j  Kj  Kuuua���'apps\customer_app\test\widget_test.dart�� 83bcba5e95ebd011adc8aeda048aba66�]�}�(�children�]�}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:1779: shopLifecycle�j�1  }�(j�1  }�(j�1  Kj�1  K<uj�1  }�(j�1  Kj�1  K<uuj�1  }�(j�1  }�(j�1  Kj�1  K<uj�1  }�(j�1  Kj�1  K<uuu}�(j�1  �j�1  Kj�1  �dpdpRetentionUntil�j�1  }�(j�1  }�(j�1  K$j�1  K=uj�1  }�(j�1  Kj�1  K=uuj�1  }�(j�1  }�(j�1  K$j�1  K=uj�1  }�(j�1  Kj�1  K=uuu}�(j�1  �j�1  Kj�1  �onDeactivationFaqTap�j�1  }�(j�1  }�(j�1  K*j�1  K>uj�1  }�(j�1  Kj�1  K>uuj�1  }�(j�1  }�(j�1  K*j�1  K>uj�1  }�(j�1  Kj�1  K>uuu}�(j�1  �j�1  Kj�1  �presenceStatus�j�1  }�(j�1  }�(j�1  Kj�1  K?uj�1  }�(j�1  Kj�1  K?uuj�1  }�(j�1  }�(j�1  Kj�1  K?uj�1  }�(j�1  Kj�1  K?uuu}�(j�1  �j�1  Kj�1  �presenceMessage�j�1  }�(j�1  }�(j�1  Kj�1  K@uj�1  }�(j�1  Kj�1  K@uuj�1  }�(j�1  }�(j�1  Kj�1  K@uj�1  }�(j�1  Kj�1  K@uuu}�(j�1  �j�1  Kj�1  �deactivationBanner�j�1  }�(j�1  }�(j�1  K"j�1  KAuj�1  }�(j�1  Kj�1  KAuuj�1  }�(j�1  }�(j�1  K"j�1  KAuj�1  }�(j�1  Kj�1  KAuuu}�(j�1  �j�1  Kj�1  �presenceBanner�j�1  }�(j�1  }�(j�1  Kj�1  KBuj�1  }�(j�1  Kj�1  KBuuj�1  }�(j�1  }�(j�1  Kj�1  KBuj�1  }�(j�1  Kj�1  KBuuu}�(j�1  �j�1  Kj�1  �featuredProducts�j�1  }�(j�1  }�(j�1  K+j�1  KCuj�1  }�(j�1  Kj�1  KCuuj�1  }�(j�1  }�(j�1  K+j�1  KCuj�1  }�(j�1  Kj�1  KCuuu}�(j�1  �j�1  Kj�1  �onProductTap�j�1  }�(j�1  }�(j�1  K1j�1  KDuj�1  }�(j�1  K%j�1  KDuuj�1  }�(j�1  }�(j�1  K1j�1  KDuj�1  }�(j�1  K%j�1  KDuuu}�(j�1  �j�1  Xl  ({super.key, required this.onShortlistTap, required this.onGreetingPlay, required this.autoPlayGreeting, required this.onPresenceVoiceNote, required this.previewShortlists, required this.strings, this.hasGreetingVoiceNote = false, this.greetingDurationSeconds = 0, this.onLocaleToggle, this.currentLocaleCode = 'hi', this.onRefresh, this.onMyListTap, this.onOrdersTap, this.onUdhaarTap, this.shopLifecycle, this.dpdpRetentionUntil, this.onDeactivationFaqTap, this.presenceStatus = 'available', this.presenceMessage = '', this.deactivationBanner, this.presenceBanner, this.featuredProducts = const [], this.onProductTap})�j�1  K	j�1  �BharosaLanding�j�1  }�(j�1  }�(j�1  Kj�1  K_uj�1  }�(j�1  Kj�1  KFuuj�1  }�(j�1  }�(j�1  Kj�1  KFuj�1  }�(j�1  Kj�1  KFuuu}�(j�1  �j�1  �()�j�1  Kj�1  �createState�j�1  }�(j�1  }�(j�1  K@j�1  Kbuj�1  }�(j�1  Kj�1  Kbuuj�1  }�(j�1  }�(j�1  K#j�1  Kbuj�1  }�(j�1  Kj�1  Kbuuuej�1  �j�1  Kj�1  �BharosaLanding�j�1  }�(j�1  }�(j�1  Kj�1  Kcuj�1  }�(j�1  K j�1  K-uuj�1  }�(j�1  }�(j�1  Kj�1  K-uj�1  }�(j�1  Kj�1  K-uuu}�(j�1  ]�(}�(j�1  �j�1  Kj�1  �_isMuted�j�1  }�(j�1  }�(j�1  Kj�1  Kguj�1  }�(j�1  Kj�1  Kguuj�1  }�(j�1  }�(j�1  Kj�1  Kguj�1  }�(j�1  Kj�1  Kguuu}�(j�1  �j�1  Kj�1  �_entranceController�j�1  }�(j�1  }�(j�1  K4j�1  Khuj�1  }�(j�1  K!j�1  Khuuj�1  }�(j�1  }�(j�1  K4j�1  Khuj�1  }�(j�1  K!j�1  Khuuu}�(j�1  �j�1  Kj�1  �_bannerController�j�1  }�(j�1  }�(j�1  K-j�1  Kiuj�1  }�(j�1  Kj�1  Kiuuj�1  }�(j�1  }�(j�1  K-j�1  Kiuj�1  }�(j�1  Kj�1  Kiuuu}�(j�1  �j�1  Kj�1  �_bannerTimer�j�1  }�(j�1  }�(j�1  Kj�1  Kjuj�1  }�(j�1  K	j�1  Kjuuj�1  }�(j�1  }�(j�1  Kj�1  Kjuj�1  }�(j�1  K	j�1  Kjuuu}�(j�1  �j�1  Kj�1  �_currentBannerPage�j�1  }�(j�1  }�(j�1  Kj�1  Kkuj�1  }�(j�1  Kj�1  Kkuuj�1  }�(j�1  }�(j�1  Kj�1  Kkuj�1  }�(j�1  Kj�1  Kkuuu}�(j�1  �j�1  �()�j�1  Kj�1  �	initState�j�1  }�(j�1  }�(j�1  Kj�1  K�uj�1  }�(j�1  Kj�1  Knuuj�1  }�(j�1  }�(j�1  Kj�1  Knuj�1  }�(j�1  Kj�1  Knuuu}�(j�1  �j�1  �()�j�1  Kj�1  �_startBannerAutoScroll�j�1  }�(j�1  }�(j�1  Kj�1  K�uj�1  }�(j�1  Kj�1  K�uuj�1  }�(j�1  }�(j�1  Kj�1  K�uj�1  }�(j�1  Kj�1  K�uuu}�(j�1  �j�1  �()�j�1  Kj�1  �dispose�j�1  }�(j�1  }�(j�1  Kj�1  K�uj�1  }�(j�1  Kj�1  K�uuj�1  }�(j�1  }�(j�1  Kj�1  K�uj�1  }�(j�1  Kj�1  K�uuu}�(j�1  �j�1  �(String tag)�j�1  Kj�1  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3053: ShopLifecycle�jcc  }�(jec  }�(jgc  Kjhc  K!ujic  }�(jgc  K jhc  Kuujkc  }�(jec  }�(jgc  Kjhc  Kujic  }�(jgc  Kjhc  Kuuu}�(j\c  ]�(}�(j_c  ��detail�Xc  ({required String shopId, required String brandName, required String brandNameDevanagari, required String ownerUid, required String market, required DateTime createdAt, required DateTime activeFromDay, @Default(ShopLifecycle.active) ShopLifecycle shopLifecycle, DateTime? shopLifecycleChangedAt, String? shopLifecycleReason, DateTime? dpdpRetentionUntil})�j`c  K	jac  �Shop�jcc  }�(jec  }�(jgc  K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:97:           'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:98:               _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:7: // AC #1: shopLifecycle "deactivating" → banner with retention days.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:8: // AC #6: shopLifecycle "purge_scheduled" → updated banner with days to purge.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:18: /// Displayed when [shopLifecycle] is `deactivating` or `purgeScheduled`.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:23:     required this.shopLifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:30:   final ShopLifecycle shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:38:     if (shopLifecycle == ShopLifecycle.active ||
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:39:         shopLifecycle == ShopLifecycle.purged) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:49:     final bannerText = shopLifecycle == ShopLifecycle.purgeScheduled
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:137:               final lifecycle = data.shop.shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:141:                   shopLifecycle: lifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:183:                 shopLifecycle: lifecycle.name,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:5: //   1. Hidden when shopLifecycle == active
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:8: //   4. Hidden when shopLifecycle == purged
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:26:     test('hidden when shopLifecycle is active', () {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:39:           shopLifecycle: ShopLifecycle.deactivating,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:63:           shopLifecycle: ShopLifecycle.purgeScheduled,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:75:     testWidgets('hidden when shopLifecycle is purged', (tester) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:78:           shopLifecycle: ShopLifecycle.purged,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:96:           shopLifecycle: ShopLifecycle.deactivating,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:303:         'shopLifecycle': 'deactivating',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:304:         'shopLifecycleChangedAt': FieldValue.serverTimestamp(),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:305:         'shopLifecycleReason': _selectedReason,
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:498:         enum shopLifecycle "active|deactivating|deactivated|retained_for_dpdp|purge_scheduled"
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:668:       && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:914:     SApp->>FS: write /shops/{shopId} shopLifecycle='deactivating'
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:918:     Sweep->>FS: query shops where shopLifecycle='deactivating'
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:919:     Sweep->>FS: update shopLifecycle='purgeScheduled', purgeScheduledAt=now
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:922:     Sweep->>FS: query shops where shopLifecycle='purgeScheduled' AND now > purgeScheduledAt+180d
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:924:     Sweep->>FS: shopLifecycle='purged'
C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md:1377: | ADR-013 | Shop lifecycle state machine + DPDP scoped deletion | Accepted (v1.0.4 patch) | `shopLifecycle` enum, `shopIsWritable` rule helper, 180-day retention, sweep CF |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:764: +        enum shopLifecycle "active|deactivating|deactivated|retained_for_dpdp|purge_scheduled"
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:934: +      && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1180: +    SApp->>FS: write /shops/{shopId} shopLifecycle='deactivating'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1184: +    Sweep->>FS: query shops where shopLifecycle='deactivating'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1185: +    Sweep->>FS: update shopLifecycle='purgeScheduled', purgeScheduledAt=now
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1188: +    Sweep->>FS: query shops where shopLifecycle='purgeScheduled' AND now > purgeScheduledAt+180d
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1190: +    Sweep->>FS: shopLifecycle='purged'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1641: +| ADR-013 | Shop lifecycle state machine + DPDP scoped deletion | Accepted (v1.0.4 patch) | `shopLifecycle` enum, `shopIsWritable` rule helper, 180-day retention, sweep CF |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2977:  //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3196:              shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4829:  //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5048:              shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5491:     // Freezes ALL client writes as soon as shopLifecycle leaves "active".
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5500:           && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5696:       // freeze automatically when shopLifecycle != 'active' per ADR-013.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:764: +        enum shopLifecycle "active|deactivating|deactivated|retained_for_dpdp|purge_scheduled"
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:934: +      && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1180: +    SApp->>FS: write /shops/{shopId} shopLifecycle='deactivating'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1184: +    Sweep->>FS: query shops where shopLifecycle='deactivating'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1185: +    Sweep->>FS: update shopLifecycle='purgeScheduled', purgeScheduledAt=now
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1188: +    Sweep->>FS: query shops where shopLifecycle='purgeScheduled' AND now > purgeScheduledAt+180d
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1190: +    Sweep->>FS: shopLifecycle='purged'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1641: +| ADR-013 | Shop lifecycle state machine + DPDP scoped deletion | Accepted (v1.0.4 patch) | `shopLifecycle` enum, `shopIsWritable` rule helper, 180-day retention, sweep CF |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:3045:  //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:3264:              shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:4966:  //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:5185:              shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:6913: //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7108:         .where('shopLifecycle', '==', 'deactivating')
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7117:           const changedAt = data.shopLifecycleChangedAt;
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7119:             logger.warn('Shop missing shopLifecycleChangedAt', { shopId });
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7190:             shopLifecycle: 'purgeScheduled',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7191:             shopLifecycleChangedAt:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7243:         .where('shopLifecycle', '==', 'purgeScheduled')
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7277:             shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7278:             shopLifecycleChangedAt:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:7998:       shopLifecycle: 'active',



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/provision_new_shop.ts | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ } | Select-Object -First 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
   1: // =============================================================================
   2: // provisionNewShop â€” Admin callable to create a new tenant from scratch.
   3: //
   4: // HTTPS Callable (onCall). Idempotent: if /shops/{slug} already exists,
   5: // returns { exists: true, shopId: slug } without writing.
   6: //
   7: // Auth: caller must have request.auth.token.yugmaAdmin == true.
   8: //       This claim is issued manually by the Yugma Labs team only.
   9: //
  10: // Input: { slug, brandName, brandNameDevanagari, ownerUid, ownerEmail,
  11: //          whatsappNumberE164?, upiVpa? }
  12: //
  13: // Steps (on success):
  14: //   (a) /shops/{slug}
  15: //   (b) /shops/{slug}/theme/current
  16: //   (c) /shops/{slug}/operators/{ownerUid}
  17: //   (d) Custom claims: { shopId: slug, role: 'bhaiya' } on ownerUid
  18: //   (e) Audit: /system/shop_provisioning_log/{slug}/{auto-id}
  19: //
  20: // Returns: { success: true, shopId: slug }
  21: // =============================================================================
  22: 
  23: import * as admin from 'firebase-admin';
  24: import { onCall, HttpsError } from 'firebase-functions/v2/https';
  25: import { logger } from 'firebase-functions/v2';
  26: 
  27: const SLUG_REGEX = /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/;
  28: 
  29: interface ProvisionNewShopRequest {
  30:   slug: string;
  31:   brandName: string;
  32:   brandNameDevanagari: string;
  33:   ownerUid: string;
  34:   ownerEmail: string;
  35:   whatsappNumberE164?: string;
  36:   upiVpa?: string;
  37: }
  38: 
  39: export const provisionNewShop = onCall(
  40:   {
  41:     region: 'asia-south1',
  42:     memory: '256MiB',
  43:     timeoutSeconds: 60,
  44:     enforceAppCheck: true,
  45:     secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  46:   },
  47:   async (request) => {
  48:     if (!request.auth) {
  49:       throw new HttpsError('unauthenticated', 'Authentication required.');
  50:     }
  51: 
  52:     if (!request.auth.token?.yugmaAdmin) {
  53:       throw new HttpsError(
  54:         'permission-denied',
  55:         'Only Yugma admins may provision new shops.',
  56:       );
  57:     }
  58: 
  59:     const data = request.data as ProvisionNewShopRequest;
  60: 
  61:     if (!data.slug || typeof data.slug !== 'string') {
  62:       throw new HttpsError('invalid-argument', 'slug is required.');
  63:     }
  64:     if (!SLUG_REGEX.test(data.slug)) {
  65:       throw new HttpsError(
  66:         'invalid-argument',
  67:         'slug must match /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/.',
  68:       );
  69:     }
  70:     if (!data.brandName || typeof data.brandName !== 'string') {
  71:       throw new HttpsError('invalid-argument', 'brandName is required.');
  72:     }
  73:     if (!data.brandNameDevanagari || typeof data.brandNameDevanagari !== 'string') {
  74:       throw new HttpsError('invalid-argument', 'brandNameDevanagari is required.');
  75:     }
  76:     if (!data.ownerUid || typeof data.ownerUid !== 'string') {
  77:       throw new HttpsError('invalid-argument', 'ownerUid is required.');
  78:     }
  79:     if (!data.ownerEmail || typeof data.ownerEmail !== 'string') {
  80:       throw new HttpsError('invalid-argument', 'ownerEmail is required.');
  81:     }
  82: 
  83:     const { slug, brandName, brandNameDevanagari, ownerUid, ownerEmail } = data;
  84:     const whatsappNumberE164 = data.whatsappNumberE164 ?? null;
  85:     const upiVpa = data.upiVpa ?? null;
  86: 
  87:     const db = admin.firestore();
  88:     const shopRef = db.collection('shops').doc(slug);
  89: 
  90:     const existingSnap = await shopRef.get();
  91:     if (existingSnap.exists) {
  92:       logger.info('provisionNewShop: idempotent return â€” shop already exists', {
  93:         slug,
  94:         callerUid: request.auth.uid,
  95:       });
  96:       return { exists: true, shopId: slug };
  97:     }
  98: 
  99:     logger.info('provisionNewShop: provisioning new shop', {
 100:       slug,
 101:       ownerUid,
 102:       callerUid: request.auth.uid,
 103:     });
 104: 
 105:     const batch = db.batch();
 106: 
 107:     // (a) /shops/{slug}
 108:     batch.set(shopRef, {
 109:       shopId: slug,
 110:       brandName,
 111:       brandNameDevanagari,
 112:       ownerUid,
 113:       ownerEmail,
 114:       shopLifecycle: 'active',
 115:       createdAt: admin.firestore.FieldValue.serverTimestamp(),
 116:     });
 117: 
 118:     // (b) /shops/{slug}/theme/current
 119:     batch.set(shopRef.collection('theme').doc('current'), {
 120:       primaryColor: '#6B3410',
 121:       accentColor: '#A0522D',
 122:       whatsappNumberE164,
 123:       upiVpa,
 124:       brandName,
 125:       brandNameDevanagari,
 126:       version: 1,
 127:     });
 128: 
 129:     // (c) /shops/{slug}/operators/{ownerUid}
 130:     batch.set(shopRef.collection('operators').doc(ownerUid), {
 131:       uid: ownerUid,
 132:       shopId: slug,
 133:       role: 'bhaiya',
 134:       displayName: brandName,
 135:       email: ownerEmail,
 136:       joinedAt: admin.firestore.FieldValue.serverTimestamp(),
 137:     });
 138: 
 139:     await batch.commit();
 140: 
 141:     // (d) Custom claims
 142:     await admin.auth().setCustomUserClaims(ownerUid, {
 143:       shopId: slug,
 144:       role: 'bhaiya',
 145:     });
 146: 
 147:     // (e) Audit trail â€” best-effort, never blocks the success return.
 148:     try {
 149:       await db
 150:         .collection('system')
 151:         .doc('shop_provisioning_log')
 152:         .collection(slug)
 153:         .add({
 154:           provisionedAt: admin.firestore.FieldValue.serverTimestamp(),
 155:           slug,
 156:           ownerUid,
 157:           ownerEmail,
 158:           brandName,
 159:           callerUid: request.auth.uid,
 160:         });
 161:     } catch (err) {
 162:       logger.error('provisionNewShop: audit log write failed (non-fatal)', {
 163:         slug,
 164:         error: err instanceof Error ? err.message : String(err),
 165:       });
 166:     }
 167: 
 168:     logger.info('provisionNewShop: done', { slug, ownerUid });
 169: 
 170:     return { success: true, shopId: slug };
 171:   },
 172: );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules | Select-Object -First 140 | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 396ms:
   1: rules_version = '2';
   2: 
   3: // =============================================================================
   4: // Yugma Dukaan â€” Firestore Security Rules
   5: // Per-shop scoping enforced on every read and write.
   6: // Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
   7: // against this file on every PR â€” see ADR-012, R9.
   8: //
   9: // Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
  10: // Per-collection rules expand as Sprints 2â€“6 ship the corresponding stories.
  11: // =============================================================================
  12: 
  13: service cloud.firestore {
  14:   match /databases/{database}/documents {
  15: 
  16:     // -------------------------------------------------------------------------
  17:     // Helper functions
  18:     // -------------------------------------------------------------------------
  19: 
  20:     function isSignedIn() {
  21:       return request.auth != null;
  22:     }
  23: 
  24:     function isAnonymous() {
  25:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
  26:     }
  27: 
  28:     function isPhoneVerified() {
  29:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
  30:     }
  31: 
  32:     function isGoogleSignedIn() {
  33:       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
  34:     }
  35: 
  36:     function callerShopId() {
  37:       return request.auth.token.shopId;
  38:     }
  39: 
  40:     function callerRole() {
  41:       return request.auth.token.role;
  42:     }
  43: 
  44:     // True when the caller either has no shopId claim (anonymous pre-OTP) or
  45:     // their claim matches the target shopId. Prevents authenticated users from
  46:     // a different shop writing into this shop's namespace.
  47:     function callerShopMatchesOrUnset(shopId) {
  48:       return callerShopId() == null || callerShopId() == shopId;
  49:     }
  50: 
  51:     function isShopMember(shopId) {
  52:       return isSignedIn() && callerShopId() == shopId;
  53:     }
  54: 
  55:     function isShopOperator(shopId) {
  56:       return isShopMember(shopId) && isGoogleSignedIn() &&
  57:         (callerRole() == 'bhaiya'
  58:          || callerRole() == 'beta'
  59:          || callerRole() == 'munshi');
  60:     }
  61: 
  62:     // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
  63:     // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
  64:     // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
  65:     // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
  66:     // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
  67:     // with the same canonical names.
  68: 
  69:     function hasShopId(data) {
  70:       return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
  71:     }
  72: 
  73:     function shopIdMatches(shopId) {
  74:       return hasShopId(request.resource.data)
  75:           && request.resource.data.shopId == shopId;
  76:     }
  77: 
  78:     // App Check enforcement: callable Cloud Functions enforce it via
  79:     // `enforceAppCheck: true` in their onCall options (functions/src/
  80:     // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
  81:     // Storage, App Check enforcement must be toggled on in the Firebase
  82:     // Console (Project Settings â†’ App Check); the rule layer additionally
  83:     // gates writes via the shopId token claim issued through auth flows.
  84: 
  85:     // -------------------------------------------------------------------------
  86:     // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
  87:     // -------------------------------------------------------------------------
  88:     // Freezes ALL client writes as soon as shopLifecycle leaves "active".
  89:     // Reads continue so customers/operators can access their data during the
  90:     // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
  91:     // mutations while the shop is not active, including scoped deletion at
  92:     // retention expiry. Every allow create/update/delete below AND-gates on
  93:     // this helper per the non-optional I6.4 acceptance criterion.
  94: 
  95:     function shopIsWritable(shopId) {
  96:       return exists(/databases/$(database)/documents/shops/$(shopId))
  97:           && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
  98:     }
  99: 
 100:     // -------------------------------------------------------------------------
 101:     // Role helpers (Phase 6 addition â€” aligned with SAD Â§6 naming)
 102:     // -------------------------------------------------------------------------
 103: 
 104:     function isOperatorOf(shopId) {
 105:       return isShopOperator(shopId);
 106:     }
 107: 
 108:     function isCustomerOf(shopId) {
 109:       return isShopMember(shopId)
 110:           && (isAnonymous() || isPhoneVerified());
 111:     }
 112: 
 113:     // Yugma Labs platform admin â€” issued only via Admin SDK to Yugma engineers.
 114:     // Never issued to shop-level operators (bhaiya/beta/munshi).
 115:     // Required for cross-shop audit reads at /system/*.
 116:     function isYugmaAdmin() {
 117:       return isSignedIn() && request.auth.token.yugmaAdmin == true;
 118:     }
 119: 
 120:     // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule
 121:     // actually needs to distinguish bhaiya from other operator roles
 122:     // (currently isShopOperator covers all 3 roles uniformly). Add in
 123:     // Sprint 3+ when S4.19 shop deactivation introduces bhaiya-only access.
 124: 
 125:     // -------------------------------------------------------------------------
 126:     // Forbidden vocabulary on Udhaar Ledger (ADR-010, RBI-defensive)
 127:     // -------------------------------------------------------------------------
 128: 
 129:     function hasForbiddenUdhaarFields(data) {
 130:       return data.keys().hasAny([
 131:         'interest',
 132:         'interestRate',
 133:         'overdueFee',
 134:         'dueDate',
 135:         'lendingTerms',
 136:         'borrowerObligation',
 137:         'defaultStatus',
 138:         'collectionAttempt'
 139:       ]);
 140:     }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 6bc87edc82c483a44c724d344b5e6a67cf761fb5:storage.rules | Select-Object -First 90 | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 436ms:
   1: rules_version = '2';
   2: 
   3: // =============================================================================
   4: // Yugma Dukaan — Cloud Storage Rules
   5: // Per-shop scoping — every path must start with /shops/{shopId}/
   6: // =============================================================================
   7: 
   8: service firebase.storage {
   9:   match /b/{bucket}/o {
  10: 
  11:     // ---------- Helper functions ----------
  12: 
  13:     function isSignedIn() {
  14:       return request.auth != null;
  15:     }
  16: 
  17:     function isShopMember(shopId) {
  18:       return isSignedIn()
  19:         && request.auth.token.shopId == shopId;
  20:     }
  21: 
  22:     function isShopOperator(shopId) {
  23:       return isShopMember(shopId)
  24:         && (request.auth.token.role == 'bhaiya'
  25:             || request.auth.token.role == 'beta'
  26:             || request.auth.token.role == 'munshi');
  27:     }
  28: 
  29:     function isReasonableSize() {
  30:       return request.resource.size < 10 * 1024 * 1024; // 10 MB
  31:     }
  32: 
  33:     function isImage() {
  34:       return request.resource.contentType.matches('image/.*');
  35:     }
  36: 
  37:     function isAudio() {
  38:       return request.resource.contentType.matches('audio/.*');
  39:     }
  40: 
  41:     // ---------- Catch-all default deny ----------
  42: 
  43:     match /{allPaths=**} {
  44:       allow read, write: if false;
  45:     }
  46: 
  47:     // ---------- Voice notes (per SAD §11 ADR-006) ----------
  48:     // Path: /shops/{shopId}/voice_notes/{noteId}.aac
  49: 
  50:     match /shops/{shopId}/voice_notes/{noteId} {
  51:       allow read: if isShopMember(shopId);
  52:       allow write: if isShopOperator(shopId)
  53:                    && isReasonableSize()
  54:                    && isAudio();
  55:     }
  56: 
  57:     // ---------- Shop branding (logo, shopkeeper face, hero image) ----------
  58:     // Path: /shops/{shopId}/branding/{filename}
  59: 
  60:     match /shops/{shopId}/branding/{filename} {
  61:       allow read: if true; // public — used by marketing site at build time
  62:       allow write: if isShopOperator(shopId)
  63:                    && isReasonableSize()
  64:                    && isImage();
  65:     }
  66: 
  67:     // Catalog images go to Cloudinary, NOT Firebase Storage — see ADR-006
  68:   }
  69: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts | Select-Object -First 240 | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 418ms:
   1: // =============================================================================
   2: // cross_tenant_integrity.test.ts
   3: //
   4: // THE non-negotiable CI gate (PRD I6.4 + ADR-012 + R9 mitigation).
   5: //
   6: // Runs the actual `firestore.rules` file against the Firebase emulator and
   7: // asserts that:
   8: //   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
   9: //   2. A shop_1 operator CANNOT write to any shop_0 collection
  10: //   3. A shop_1 operator CAN read its own shop_1 collections (no false positives)
  11: //   4. The udhaar ledger rejects forbidden lending vocabulary at the rule layer
  12: //      (interest, dueDate, overdueFee, etc. â€” ADR-010)
  13: //   5. Anonymous users are scoped correctly
  14: //
  15: // NOTE on the Dart counterpart (packages/lib_core/test/cross_tenant_integrity_test.dart):
  16: //   The SAD Â§6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
  17: //   FakeFirebaseFirestore does NOT actually enforce security rules â€” it
  18: //   simulates the data layer only. This TS test is therefore the actual rules
  19: //   enforcement test (uses @firebase/rules-unit-testing against a live
  20: //   emulator). The Dart-side counterpart instead validates SHAPE invariants
  21: //   (every model has a shopId field) â€” complementary, not duplicate.
  22: //
  23: // Run: cd tools && npm run test:rules
  24: // CI:  .github/workflows/ci-cross-tenant-test.yml
  25: // =============================================================================
  26: 
  27: import {
  28:   assertFails,
  29:   assertSucceeds,
  30:   initializeTestEnvironment,
  31:   RulesTestEnvironment,
  32: } from '@firebase/rules-unit-testing';
  33: import { readFileSync } from 'fs';
  34: import { resolve } from 'path';
  35: 
  36: const PROJECT_ID = 'yugma-dukaan-rules-test';
  37: const RULES_PATH = resolve(__dirname, '../../firestore.rules');
  38: 
  39: let testEnv: RulesTestEnvironment;
  40: 
  41: beforeAll(async () => {
  42:   testEnv = await initializeTestEnvironment({
  43:     projectId: PROJECT_ID,
  44:     firestore: {
  45:       rules: readFileSync(RULES_PATH, 'utf8'),
  46:       host: '127.0.0.1',
  47:       port: 8080,
  48:     },
  49:   });
  50: });
  51: 
  52: afterAll(async () => {
  53:   await testEnv.cleanup();
  54: });
  55: 
  56: beforeEach(async () => {
  57:   await testEnv.clearFirestore();
  58: 
  59:   // Seed shop_0 and shop_1 with one document of every entity type via the
  60:   // privileged "withSecurityRulesDisabled" context.
  61:   await testEnv.withSecurityRulesDisabled(async (ctx) => {
  62:     const db = ctx.firestore();
  63: 
  64:     for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
  65:       // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
  66:       await db.collection('shops').doc(shopId).set({
  67:         shopId,
  68:         brandName: `Synthetic Shop ${shopId}`,
  69:         ownerUid: `op-${shopId}-owner`,
  70:         shopLifecycle: 'active',
  71:         shopLifecycleChangedAt: new Date(),
  72:       });
  73: 
  74:       await db
  75:         .collection('shops')
  76:         .doc(shopId)
  77:         .collection('theme')
  78:         .doc('current')
  79:         .set({ shopId, primaryColor: '#000', version: 1 });
  80: 
  81:       await db
  82:         .collection('shops')
  83:         .doc(shopId)
  84:         .collection('udhaarLedger')
  85:         .doc('udh-1')
  86:         .set({
  87:           shopId,
  88:           customerId: 'cust-1',
  89:           recordedAmount: 10000,
  90:           runningBalance: 10000,
  91:           // SAD v1.0.4 RBI guardrail fields
  92:           reminderOptInByBhaiya: false,
  93:           reminderCountLifetime: 0,
  94:           reminderCadenceDays: 14,
  95:         });
  96: 
  97:       // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout).
  98:       await db
  99:         .collection('shops')
 100:         .doc(shopId)
 101:         .collection('feedback')
 102:         .doc('fb-seed-nps')
 103:         .set({
 104:           feedbackId: 'fb-seed-nps',
 105:           shopId,
 106:           type: 'customer_nps',
 107:           authorUid: `cust-${shopId}-uid`,
 108:           authorRole: 'customer',
 109:           score: 9,
 110:           createdAt: new Date(),
 111:         });
 112: 
 113:       await db.collection('operators').doc(`op-${shopId}-owner`).set({
 114:         uid: `op-${shopId}-owner`,
 115:         shopId,
 116:         // Canonical role per Dart enum (bhaiya/beta/munshi). The
 117:         // firestore.rules `isShopOperator` helper expects these names â€”
 118:         // earlier 'shopkeeper' value was stale (drift Â§15.2.C resolved
 119:         // on the rule side; the test seed lagged).
 120:         role: 'bhaiya',
 121:       });
 122: 
 123:       // WS5.1 seed â€” chatThread for cross-tenant isolation tests.
 124:       await db
 125:         .collection('shops')
 126:         .doc(shopId)
 127:         .collection('chatThreads')
 128:         .doc('thread-p1')
 129:         .set({
 130:           shopId,
 131:           threadId: 'thread-p1',
 132:           customerUid: `cust-${shopId}-uid`,
 133:           participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
 134:           unreadCountForCustomer: 0,
 135:           unreadCountForOperator: 1,
 136:           lastMessagePreview: 'à¤¨à¤®à¤¸à¥à¤¤à¥‡',
 137:           createdAt: new Date(),
 138:         });
 139: 
 140:       // WS5.2 seed â€” decision_circle for cross-tenant isolation tests.
 141:       await db
 142:         .collection('shops')
 143:         .doc(shopId)
 144:         .collection('decision_circles')
 145:         .doc('dc-p1')
 146:         .set({
 147:           shopId,
 148:           dcId: 'dc-p1',
 149:           creatorUid: `cust-${shopId}-uid`,
 150:           personas: [],
 151:           createdAt: new Date(),
 152:         });
 153: 
 154:       // WS5.5 seeds â€” additional subcollections for expanded cross-tenant coverage.
 155: 
 156:       await db
 157:         .collection('shops')
 158:         .doc(shopId)
 159:         .collection('projects')
 160:         .doc('proj-seed')
 161:         .set({
 162:           shopId,
 163:           projectId: 'proj-seed',
 164:           customerId: `cust-${shopId}-uid`,
 165:           customerUid: `cust-${shopId}-uid`,
 166:           state: 'draft',
 167:           totalAmount: 25000,
 168:           amountReceivedByShop: 0,
 169:           lineItems: [],
 170:           createdAt: new Date(),
 171:         });
 172: 
 173:       await db
 174:         .collection('shops')
 175:         .doc(shopId)
 176:         .collection('customers')
 177:         .doc(`cust-${shopId}-uid`)
 178:         .set({
 179:           shopId,
 180:           customerId: `cust-${shopId}-uid`,
 181:           isPhoneVerified: false,
 182:           previousProjectIds: [],
 183:           createdAt: new Date(),
 184:         });
 185: 
 186:       await db
 187:         .collection('shops')
 188:         .doc(shopId)
 189:         .collection('customer_memory')
 190:         .doc(`cust-${shopId}-uid`)
 191:         .set({
 192:           shopId,
 193:           uid: `cust-${shopId}-uid`,
 194:           notes: 'Test note',
 195:           updatedAt: new Date(),
 196:         });
 197: 
 198:       await db
 199:         .collection('shops')
 200:         .doc(shopId)
 201:         .collection('inventory')
 202:         .doc('sku-seed')
 203:         .set({
 204:           shopId,
 205:           skuId: 'sku-seed',
 206:           nameHindi: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
 207:           isActive: true,
 208:           createdAt: new Date(),
 209:         });
 210: 
 211:       await db
 212:         .collection('shops')
 213:         .doc(shopId)
 214:         .collection('voiceNotes')
 215:         .doc('vn-seed')
 216:         .set({
 217:           shopId,
 218:           voiceNoteId: 'vn-seed',
 219:           authorUid: `op-${shopId}-owner`,
 220:           storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,
 221:           createdAt: new Date(),
 222:         });
 223: 
 224:       await db
 225:         .collection('shops')
 226:         .doc(shopId)
 227:         .collection('curatedShortlists')
 228:         .doc('cs-seed')
 229:         .set({
 230:           shopId,
 231:           shortlistId: 'cs-seed',
 232:           occasion: 'shaadi',
 233:           skuIdsInOrder: [],
 234:           isActive: true,
 235:           createdAt: new Date(),
 236:         });
 237: 
 238:       await db
 239:         .collection('shops')
 240:         .doc(shopId)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/hmac_join_token.test.ts | Select-Object -First 320 | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 462ms:
   1: // =============================================================================
   2: // hmac_join_token.test.ts â€” security-critical unit tests for the
   3: // HMAC-SHA256 join-token utility (drift Â§15.1.A / ADR-009 v1.0.3).
   4: //
   5: // Coverage:
   6: //   1. Mint â†’ verify roundtrip succeeds with matching payload
   7: //   2. Default TTL is 7 days
   8: //   3. Custom TTL respected
   9: //   4. Empty/non-string token rejected as `malformed`
  10: //   5. Token with no dot rejected
  11: //   6. Token with multiple dots rejected
  12: //   7. Tampered payload rejected as `bad_signature`
  13: //   8. Tampered signature rejected as `bad_signature`
  14: //   9. Expired token rejected as `expired` (boundary: now == expiresAt)
  15: //  10. Different secret produces `bad_signature` (no leak)
  16: //  11. Missing/short secret throws on mint AND on verify
  17: //  12. Constant-time comparison: tampered hex of WRONG length is rejected
  18: // =============================================================================
  19: 
  20: import * as crypto from 'crypto';
  21: 
  22: const TEST_SECRET = '0123456789abcdef0123456789abcdef'; // 32 chars, OK for tests
  23: const TEST_SECRET_ALT =
  24:   'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ_alternate_secret_value';
  25: 
  26: describe('hmac_join_token', () => {
  27:   // Test setup: inject the secret per-test, force-reload the module so the
  28:   // top-level secret-read picks up the new env each time.
  29:   let mintJoinToken: typeof import('../src/lib/hmac_join_token').mintJoinToken;
  30:   let verifyJoinToken: typeof import('../src/lib/hmac_join_token').verifyJoinToken;
  31:   let DEFAULT_JOIN_TOKEN_TTL_MS: number;
  32: 
  33:   function loadModule(secret: string | undefined): void {
  34:     jest.resetModules();
  35:     if (secret === undefined) {
  36:       delete process.env.JOIN_TOKEN_HMAC_SECRET;
  37:     } else {
  38:       process.env.JOIN_TOKEN_HMAC_SECRET = secret;
  39:     }
  40:     const mod = jest.requireActual('../src/lib/hmac_join_token') as typeof import('../src/lib/hmac_join_token');
  41:     mintJoinToken = mod.mintJoinToken;
  42:     verifyJoinToken = mod.verifyJoinToken;
  43:     DEFAULT_JOIN_TOKEN_TTL_MS = mod.DEFAULT_JOIN_TOKEN_TTL_MS;
  44:   }
  45: 
  46:   beforeEach(() => {
  47:     loadModule(TEST_SECRET);
  48:   });
  49: 
  50:   // ---------------------------------------------------------------------------
  51: 
  52:   test('mint â†’ verify roundtrip succeeds with matching payload', () => {
  53:     const token = mintJoinToken({
  54:       shopId: 'sunil-trading-company',
  55:       projectId: 'p_001',
  56:       originalCustomerUid: 'uid_alice',
  57:     });
  58:     const result = verifyJoinToken(token);
  59:     expect(result.ok).toBe(true);
  60:     expect(result.payload?.shopId).toBe('sunil-trading-company');
  61:     expect(result.payload?.projectId).toBe('p_001');
  62:     expect(result.payload?.originalCustomerUid).toBe('uid_alice');
  63:     expect(result.payload?.expiresAt).toBeGreaterThan(Date.now());
  64:   });
  65: 
  66:   test('default TTL is 7 days', () => {
  67:     expect(DEFAULT_JOIN_TOKEN_TTL_MS).toBe(7 * 24 * 60 * 60 * 1000);
  68:     const now = 1_700_000_000_000;
  69:     const token = mintJoinToken({
  70:       shopId: 's',
  71:       projectId: 'p',
  72:       originalCustomerUid: 'u',
  73:       nowMs: now,
  74:     });
  75:     const result = verifyJoinToken(token, { nowMs: now });
  76:     expect(result.ok).toBe(true);
  77:     expect(result.payload?.expiresAt).toBe(now + 7 * 24 * 60 * 60 * 1000);
  78:   });
  79: 
  80:   test('custom TTL respected', () => {
  81:     const now = 1_700_000_000_000;
  82:     const ttl = 60_000; // 1 minute
  83:     const token = mintJoinToken({
  84:       shopId: 's',
  85:       projectId: 'p',
  86:       originalCustomerUid: 'u',
  87:       ttlMs: ttl,
  88:       nowMs: now,
  89:     });
  90:     const result = verifyJoinToken(token, { nowMs: now });
  91:     expect(result.payload?.expiresAt).toBe(now + ttl);
  92:   });
  93: 
  94:   test.each([
  95:     ['empty', ''],
  96:     ['no dot', 'abcdef'],
  97:     ['only dot', '.'],
  98:     ['empty payload', '.somesignature'],
  99:     ['empty signature', 'somepayload.'],
 100:   ])('verify rejects %s as malformed', (_, token) => {
 101:     const result = verifyJoinToken(token as string);
 102:     expect(result.ok).toBe(false);
 103:     expect(result.error).toBe('malformed');
 104:   });
 105: 
 106:   test('verify rejects multi-dot token as malformed (defense)', () => {
 107:     // The format is exactly two segments separated by ONE dot. Multiple
 108:     // dots is a defense against split-confusion attacks.
 109:     const result = verifyJoinToken('aaa.bbb.ccc');
 110:     expect(result.ok).toBe(false);
 111:     expect(result.error).toBe('malformed');
 112:   });
 113: 
 114:   test('verify rejects tampered payload as bad_signature', () => {
 115:     const token = mintJoinToken({
 116:       shopId: 's',
 117:       projectId: 'p',
 118:       originalCustomerUid: 'u_legit',
 119:     });
 120:     const [, sig] = token.split('.');
 121:     // Forge a payload claiming a different originalCustomerUid, reusing
 122:     // the original signature.
 123:     const evilPayload = Buffer.from(
 124:       JSON.stringify({
 125:         shopId: 's',
 126:         projectId: 'p',
 127:         originalCustomerUid: 'u_attacker',
 128:         expiresAt: Date.now() + 999_999,
 129:       }),
 130:       'utf8',
 131:     )
 132:       .toString('base64')
 133:       .replace(/\+/g, '-')
 134:       .replace(/\//g, '_')
 135:       .replace(/=+$/, '');
 136:     const forged = `${evilPayload}.${sig}`;
 137:     const result = verifyJoinToken(forged);
 138:     expect(result.ok).toBe(false);
 139:     expect(result.error).toBe('bad_signature');
 140:   });
 141: 
 142:   test('verify rejects tampered signature as bad_signature', () => {
 143:     const token = mintJoinToken({
 144:       shopId: 's',
 145:       projectId: 'p',
 146:       originalCustomerUid: 'u',
 147:     });
 148:     const [payload] = token.split('.');
 149:     // Replace the signature with hex of equivalent length but bogus value.
 150:     const bogusSig = 'a'.repeat(64); // sha256 hex digest is 64 chars
 151:     const result = verifyJoinToken(`${payload}.${bogusSig}`);
 152:     expect(result.ok).toBe(false);
 153:     expect(result.error).toBe('bad_signature');
 154:   });
 155: 
 156:   test('verify rejects expired token as expired (boundary: now == expiresAt)', () => {
 157:     const now = 1_700_000_000_000;
 158:     const token = mintJoinToken({
 159:       shopId: 's',
 160:       projectId: 'p',
 161:       originalCustomerUid: 'u',
 162:       ttlMs: 1_000,
 163:       nowMs: now,
 164:     });
 165:     // Verify at exactly expiresAt â€” the token MUST already be expired.
 166:     const result = verifyJoinToken(token, { nowMs: now + 1_000 });
 167:     expect(result.ok).toBe(false);
 168:     expect(result.error).toBe('expired');
 169:   });
 170: 
 171:   test('verify rejects token from a different secret as bad_signature', () => {
 172:     // Mint with TEST_SECRET.
 173:     const token = mintJoinToken({
 174:       shopId: 's',
 175:       projectId: 'p',
 176:       originalCustomerUid: 'u',
 177:     });
 178:     // Reload with the alternate secret, then verify the original token.
 179:     loadModule(TEST_SECRET_ALT);
 180:     const result = verifyJoinToken(token);
 181:     expect(result.ok).toBe(false);
 182:     expect(result.error).toBe('bad_signature');
 183:   });
 184: 
 185:   test('mint throws when secret is missing', () => {
 186:     loadModule(undefined);
 187:     expect(() =>
 188:       mintJoinToken({
 189:         shopId: 's',
 190:         projectId: 'p',
 191:         originalCustomerUid: 'u',
 192:       }),
 193:     ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
 194:   });
 195: 
 196:   test('mint throws when secret is too short (< 32 chars)', () => {
 197:     loadModule('shortsecret');
 198:     expect(() =>
 199:       mintJoinToken({
 200:         shopId: 's',
 201:         projectId: 'p',
 202:         originalCustomerUid: 'u',
 203:       }),
 204:     ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
 205:   });
 206: 
 207:   test('verify rejects signature of wrong hex length cleanly', () => {
 208:     const token = mintJoinToken({
 209:       shopId: 's',
 210:       projectId: 'p',
 211:       originalCustomerUid: 'u',
 212:     });
 213:     const [payload] = token.split('.');
 214:     // Hex string but truncated â€” Buffer.from('hex') will produce a
 215:     // shorter Buffer than `expected`, which makes timingSafeEqual throw.
 216:     // The verifier must catch and report bad_signature, not crash.
 217:     const result = verifyJoinToken(`${payload}.deadbeef`);
 218:     expect(result.ok).toBe(false);
 219:     expect(result.error).toBe('bad_signature');
 220:   });
 221: 
 222:   test('verify rejects payload that does not parse as JSON', () => {
 223:     // Hand-craft a token with a base64url payload that isn't valid JSON
 224:     // but produces a valid HMAC for the test secret. We sign a non-JSON
 225:     // payload and check the verifier reports payload_invalid.
 226:     const nonJsonPayload = Buffer.from('not-json-at-all', 'utf8')
 227:       .toString('base64')
 228:       .replace(/\+/g, '-')
 229:       .replace(/\//g, '_')
 230:       .replace(/=+$/, '');
 231:     const sig = crypto
 232:       .createHmac('sha256', TEST_SECRET)
 233:       .update(nonJsonPayload)
 234:       .digest('hex');
 235:     const result = verifyJoinToken(`${nonJsonPayload}.${sig}`);
 236:     expect(result.ok).toBe(false);
 237:     expect(result.error).toBe('payload_invalid');
 238:   });
 239: 
 240:   test('verify rejects payload missing required fields', () => {
 241:     // Valid JSON, but missing originalCustomerUid + expiresAt.
 242:     const incomplete = Buffer.from(
 243:       JSON.stringify({ shopId: 's', projectId: 'p' }),
 244:       'utf8',
 245:     )
 246:       .toString('base64')
 247:       .replace(/\+/g, '-')
 248:       .replace(/\//g, '_')
 249:       .replace(/=+$/, '');
 250:     const sig = crypto
 251:       .createHmac('sha256', TEST_SECRET)
 252:       .update(incomplete)
 253:       .digest('hex');
 254:     const result = verifyJoinToken(`${incomplete}.${sig}`);
 255:     expect(result.ok).toBe(false);
 256:     expect(result.error).toBe('payload_invalid');
 257:   });
 258: 
 259:   test('two tokens minted at the same instant produce identical signatures (deterministic)', () => {
 260:     const now = 1_700_000_000_000;
 261:     const t1 = mintJoinToken({
 262:       shopId: 's',
 263:       projectId: 'p',
 264:       originalCustomerUid: 'u',
 265:       nowMs: now,
 266:     });
 267:     const t2 = mintJoinToken({
 268:       shopId: 's',
 269:       projectId: 'p',
 270:       originalCustomerUid: 'u',
 271:       nowMs: now,
 272:     });
 273:     expect(t1).toBe(t2);
 274:   });
 275: });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/lib/hmac_join_token.ts | Select-Object -First 260 | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 443ms:
   1: // =============================================================================
   2: // hmac_join_token.ts â€” HMAC-SHA256 signed join token utility (ADR-009).
   3: //
   4: // Mints + verifies opaque, time-limited tokens that grant the bearer
   5: // permission to call `joinDecisionCircle` for a specific shop/project on
   6: // behalf of the original customer. The token is signed server-side with a
   7: // secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
   8: // verified server-side; clients treat it as opaque.
   9: //
  10: // Format:   `<base64url(payloadJson)>.<hex(hmac-sha256(payloadBase64))>`
  11: //
  12: // Payload:
  13: //   {
  14: //     shopId: string,
  15: //     projectId: string,
  16: //     originalCustomerUid: string,
  17: //     expiresAt: number   // ms epoch
  18: //   }
  19: //
  20: // Drift Â§15.1.A resolution.
  21: // =============================================================================
  22: 
  23: import * as crypto from 'crypto';
  24: 
  25: export interface JoinTokenPayload {
  26:   shopId: string;
  27:   projectId: string;
  28:   originalCustomerUid: string;
  29:   /** Milliseconds since epoch. Tokens past this are rejected. */
  30:   expiresAt: number;
  31: }
  32: 
  33: /** 7 days in milliseconds â€” default TTL per ADR-009 v1.0.3. */
  34: export const DEFAULT_JOIN_TOKEN_TTL_MS = 7 * 24 * 60 * 60 * 1000;
  35: 
  36: const SIGNATURE_ALGORITHM = 'sha256';
  37: 
  38: /**
  39:  * Read the HMAC secret from the runtime env. Functions that mint or verify
  40:  * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
  41:  * options so Firebase Secret Manager wires the env var at runtime.
  42:  */
  43: function readSecret(): string {
  44:   const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
  45:   if (!secret || secret.length < 32) {
  46:     // 32 chars = 256 bits at 1 char/byte. Anything shorter than that is
  47:     // unsuitable for HMAC-SHA256 in production. The check fails loudly so
  48:     // a missing or weak secret is caught at first use, not silently in the
  49:     // forgery threat path.
  50:     throw new Error(
  51:       'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
  52:         'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
  53:         'docs/runbook/staging-setup.md.',
  54:     );
  55:   }
  56:   return secret;
  57: }
  58: 
  59: function base64UrlEncode(input: Buffer | string): string {
  60:   const buf = typeof input === 'string' ? Buffer.from(input, 'utf8') : input;
  61:   return buf
  62:     .toString('base64')
  63:     .replace(/\+/g, '-')
  64:     .replace(/\//g, '_')
  65:     .replace(/=+$/, '');
  66: }
  67: 
  68: function base64UrlDecode(input: string): Buffer {
  69:   const padded = input
  70:     .replace(/-/g, '+')
  71:     .replace(/_/g, '/')
  72:     .padEnd(input.length + ((4 - (input.length % 4)) % 4), '=');
  73:   return Buffer.from(padded, 'base64');
  74: }
  75: 
  76: function signPayload(payloadBase64: string, secret: string): string {
  77:   return crypto
  78:     .createHmac(SIGNATURE_ALGORITHM, secret)
  79:     .update(payloadBase64)
  80:     .digest('hex');
  81: }
  82: 
  83: /**
  84:  * Mint a signed join token. Returns the opaque token string.
  85:  *
  86:  * Inputs are NOT sanitized here â€” callers are expected to validate
  87:  * shopId / projectId / customerUid via existing rule-layer or callable-input
  88:  * gates before requesting a token.
  89:  */
  90: export function mintJoinToken(input: {
  91:   shopId: string;
  92:   projectId: string;
  93:   originalCustomerUid: string;
  94:   /** Token lifetime in ms. Defaults to 7 days per ADR-009. */
  95:   ttlMs?: number;
  96:   /** For testing â€” override the "now" reference. */
  97:   nowMs?: number;
  98: }): string {
  99:   const now = input.nowMs ?? Date.now();
 100:   const ttl = input.ttlMs ?? DEFAULT_JOIN_TOKEN_TTL_MS;
 101:   const payload: JoinTokenPayload = {
 102:     shopId: input.shopId,
 103:     projectId: input.projectId,
 104:     originalCustomerUid: input.originalCustomerUid,
 105:     expiresAt: now + ttl,
 106:   };
 107:   const payloadBase64 = base64UrlEncode(JSON.stringify(payload));
 108:   const signature = signPayload(payloadBase64, readSecret());
 109:   return `${payloadBase64}.${signature}`;
 110: }
 111: 
 112: export type JoinTokenVerifyError =
 113:   | 'malformed'
 114:   | 'bad_signature'
 115:   | 'expired'
 116:   | 'payload_invalid';
 117: 
 118: export interface JoinTokenVerifyResult {
 119:   ok: boolean;
 120:   payload?: JoinTokenPayload;
 121:   error?: JoinTokenVerifyError;
 122: }
 123: 
 124: /**
 125:  * Verify a join token.
 126:  *
 127:  * Returns `{ok: true, payload}` if the token is well-formed, the signature
 128:  * matches, and the token has not expired. Returns `{ok: false, error}`
 129:  * otherwise. Constant-time signature comparison is used to defeat timing
 130:  * attacks.
 131:  *
 132:  * Callers MUST additionally check that the token's `shopId` (and where
 133:  * relevant `projectId` / `originalCustomerUid`) match the surrounding
 134:  * request context. The verifier proves the token is unforged + unexpired,
 135:  * not that it's the right token for this request.
 136:  */
 137: export function verifyJoinToken(
 138:   token: string,
 139:   options: { nowMs?: number } = {},
 140: ): JoinTokenVerifyResult {
 141:   if (typeof token !== 'string' || !token.includes('.')) {
 142:     return { ok: false, error: 'malformed' };
 143:   }
 144: 
 145:   const dotIndex = token.indexOf('.');
 146:   // Reject if there are MULTIPLE dots â€” the format is exactly two segments.
 147:   if (token.lastIndexOf('.') !== dotIndex) {
 148:     return { ok: false, error: 'malformed' };
 149:   }
 150:   const payloadBase64 = token.slice(0, dotIndex);
 151:   const signature = token.slice(dotIndex + 1);
 152:   if (!payloadBase64 || !signature) {
 153:     return { ok: false, error: 'malformed' };
 154:   }
 155: 
 156:   const secret = readSecret();
 157: 
 158:   const expected = signPayload(payloadBase64, secret);
 159:   let signaturesMatch = false;
 160:   try {
 161:     signaturesMatch = crypto.timingSafeEqual(
 162:       Buffer.from(signature, 'hex'),
 163:       Buffer.from(expected, 'hex'),
 164:     );
 165:   } catch {
 166:     // Buffer.from on an invalid hex string can throw, OR the buffers might
 167:     // have different lengths (timingSafeEqual requires equal length). Either
 168:     // way, the signature is bogus.
 169:     return { ok: false, error: 'bad_signature' };
 170:   }
 171:   if (!signaturesMatch) {
 172:     return { ok: false, error: 'bad_signature' };
 173:   }
 174: 
 175:   let payload: JoinTokenPayload;
 176:   try {
 177:     const decoded = base64UrlDecode(payloadBase64).toString('utf8');
 178:     payload = JSON.parse(decoded) as JoinTokenPayload;
 179:   } catch {
 180:     return { ok: false, error: 'payload_invalid' };
 181:   }
 182:   if (
 183:     typeof payload.shopId !== 'string' ||
 184:     typeof payload.projectId !== 'string' ||
 185:     typeof payload.originalCustomerUid !== 'string' ||
 186:     typeof payload.expiresAt !== 'number'
 187:   ) {
 188:     return { ok: false, error: 'payload_invalid' };
 189:   }
 190: 
 191:   const now = options.nowMs ?? Date.now();
 192:   if (now >= payload.expiresAt) {
 193:     return { ok: false, error: 'expired' };
 194:   }
 195: 
 196:   return { ok: true, payload };
 197: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path ..).Path + '"'\\.tmp-config'; New-Item -ItemType Directory -Force -Path "'$env:XDG_CONFIG_HOME | Out-Null; firebase --version' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T22:54:15.716182Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.2 seconds
Output:
15.8.0
New-Item : Access to the path '.tmp-config' is denied.
At line:2 char:63
+ ... mp-config'; New-Item -ItemType Directory -Force -Path $env:XDG_CONFIG ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : PermissionDenied: (C:\Alok\Busines...ect\.tmp-config:String) [New-Item], UnauthorizedAcc 
   essException
    + FullyQualifiedErrorId : CreateDirectoryUnauthorizedAccessError,Microsoft.PowerShell.Commands.NewItemCommand
 
┌──────────────────────────────────────────────────────┐
│          firebase-tools update check failed          │
│         Try running with sudo or get access          │
│         to the local update config store via         │
│ sudo chown -R $USER:$(id -gn $USER) C:\Alok\Business │
│         Projects\Almira-Project\.tmp-config          │
└──────────────────────────────────────────────────────┘
(node:26108) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 1198ms:
15.8.0
New-Item : Access to the path '.tmp-config' is denied.
At line:2 char:63
+ ... mp-config'; New-Item -ItemType Directory -Force -Path $env:XDG_CONFIG ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : PermissionDenied: (C:\Alok\Busines...ect\.tmp-config:String) [New-Item], UnauthorizedAcc 
   essException
    + FullyQualifiedErrorId : CreateDirectoryUnauthorizedAccessError,Microsoft.PowerShell.Commands.NewItemCommand
 
┌──────────────────────────────────────────────────────┐
│          firebase-tools update check failed          │
│         Try running with sudo or get access          │
│         to the local update config store via         │
│ sudo chown -R $USER:$(id -gn $USER) C:\Alok\Business │
│         Projects\Almira-Project\.tmp-config          │
└──────────────────────────────────────────────────────┘
(node:26108) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path .).Path + '"'\\.tmp-config'; New-Item -ItemType Directory -Force -Path "'$env:XDG_CONFIG_HOME | Out-Null; firebase --version' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 896ms:
15.8.0

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path .).Path + '"'\\.tmp-config'; firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test \"npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T22:54:28.221945Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.4 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:39612) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2391ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:39612) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path tools).Path + '"'\\.tmp-config'; firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test \"cd tools && npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project
2026-05-01T22:54:47.963225Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.4 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:18268) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2434ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:18268) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Force -Name | Sort-Object | Select-Object -First 100' in C:\Alok\Business Projects\Almira-Project
 succeeded in 564ms:
.claude
.codex-review-passed
.dart_tool
.firebase
.firebaserc
.git
.github
.gitignore
.idea
.remember
.serena
.tmp-xdg
_bmad
_bmad-output
analysis_options.yaml
apps
assets
CLAUDE.md
CONTRIBUTING.md
docs
firebase.json
firestore.indexes.json
firestore.rules
firestore-debug.log
functions
melos.yaml
melos_yugma_dukaan.iml
packages
pubspec.lock
pubspec.yaml
README.md
review_1_landing.png
review_2_shortlist.png
review_3_budget.png
review_4_fixed.png
review_5_material.png
review_landing_check.png
screenshot.png
screenshot_after_reinstall.png
screenshot_cart_error.png
screenshot_check.png
screenshot_clean_build.png
screenshot_column_body.png
screenshot_column_loaded.png
screenshot_current.png
screenshot_final.png
screenshot_fixed.png
screenshot_fixed_layout.png
screenshot_fresh_install.png
screenshot_loaded.png
screenshot_loaded_final.png
screenshot_moto_deploy.png
screenshot_moto_fixed.png
screenshot_moto_g.png
screenshot_moto_now.png
screenshot_new_layout.png
screenshot_now.png
screenshot_reseeded.png
screenshot_seeded.png
screenshot_theme_fixed.png
screenshot_with_data.png
screenshot2.png
snap_adjusted.png
snap_adjusted2.png
snap_after_open.png
snap_app.png
snap_cards.png
snap_cards2.png
snap_clean_data.png
snap_collections.png
snap_current.png
snap_current_1080x1920.png
snap_current_store.jpg
snap_current_store.png
snap_current_store_v2.png
snap_debug.png
snap_final.png
snap_fixed_layout.png
snap_godrej.png
snap_godrej2.png
snap_inline.png
snap_inline2.png
snap_issue.png
snap_landing.png
snap_landing2.png
snap_latest.png
snap_new.png
snap_new_package.png
snap_no_consumer.png
snap_no_dahej.png
snap_no_dahej2.png
snap_no_theme.png
snap_now.png
snap_now2.png
snap_opened.png
snap_our_app.png
snap_premium.png
snap_premium_1080x1920.png
snap_premium_store.jpg
snap_premium_store.png

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path .).Path + '"'\\.tmp-config'; firebase emulators:exec --config ..\\firebase.json --only firestore,storage --project yugma-dukaan-rules-test \"npm run test:rules\" --debug" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T22:55:00.091971Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.5 seconds
Output:
[2026-05-01T22:54:59.133Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:54:59.147Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:54:59.147Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:54:59.784Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:54:59.785Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:41132) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2549ms:
[2026-05-01T22:54:59.133Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:54:59.147Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:54:59.147Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:54:59.784Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:54:59.785Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:41132) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path .).Path + '"'\\.tmp-config'; firebase emulators:exec --config ..\\firebase.json --only \"firestore,storage\" --project yugma-dukaan-rules-test \"npm run test:rules\" --debug" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T22:55:08.511538Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.4 seconds
Output:
[2026-05-01T22:55:07.568Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:55:07.581Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:55:07.581Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:55:08.207Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:55:08.208Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[2026-05-01T22:55:08.209Z] Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at Promise.then.versionInt (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:328:34)
    at new Promise (<anonymous>)
    at Object.checkJavaMajorVersion (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:325:12)
    at Object.startAll (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:181:33)
    at emulatorExec (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:301:52)
    at Command.actionFn (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:18:107)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\command.js:266:25
    at process.processTicksAndRejections (node:internal/process/task_queues:103:5)

Error: Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:14348) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2370ms:
[2026-05-01T22:55:07.568Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:55:07.581Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:55:07.581Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:55:08.207Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:55:08.208Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[2026-05-01T22:55:08.209Z] Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at Promise.then.versionInt (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:328:34)
    at new Promise (<anonymous>)
    at Object.checkJavaMajorVersion (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:325:12)
    at Object.startAll (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:181:33)
    at emulatorExec (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:301:52)
    at Command.actionFn (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:18:107)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\command.js:266:25
    at process.processTicksAndRejections (node:internal/process/task_queues:103:5)

Error: Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:14348) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path .).Path + '"'\\.tmp-config'; firebase emulators:exec --only \"firestore,storage\" --project yugma-dukaan-rules-test \"npm run test:rules\" --debug" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T22:55:14.961167Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.4 seconds
Output:
[2026-05-01T22:55:14.003Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:55:14.017Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:55:14.018Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:55:14.638Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:55:14.640Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[2026-05-01T22:55:14.640Z] Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at Promise.then.versionInt (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:328:34)
    at new Promise (<anonymous>)
    at Object.checkJavaMajorVersion (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:325:12)
    at Object.startAll (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:181:33)
    at emulatorExec (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:301:52)
    at Command.actionFn (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:18:107)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\command.js:266:25
    at process.processTicksAndRejections (node:internal/process/task_queues:103:5)

Error: Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:13196) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2425ms:
[2026-05-01T22:55:14.003Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:55:14.017Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:55:14.018Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:55:14.638Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:55:14.640Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[2026-05-01T22:55:14.640Z] Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at Promise.then.versionInt (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:328:34)
    at new Promise (<anonymous>)
    at Object.checkJavaMajorVersion (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:325:12)
    at Object.startAll (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:181:33)
    at emulatorExec (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:301:52)
    at Command.actionFn (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:18:107)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\command.js:266:25
    at process.processTicksAndRejections (node:internal/process/task_queues:103:5)

Error: Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:13196) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/src/*.ts -Pattern \"firebase/compat|storage\\(|firestore\\(\" | ForEach-Object { \""'$($_.Path):$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:57:   await testEnv.clearFirestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:62:     const db = ctx.firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:327:       .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:378:         const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:393:         const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:406:         const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:416:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:432:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:448:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:453:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:482:         const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:500:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:522:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:527:       const db = testEnv.unauthenticatedContext().firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:541:         const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:560:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:577:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:591:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:621:         const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:660:         const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:686:         const db = ctxAsCustomer('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:705:         const db = ctxAsCustomer('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:735:           .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:756:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:769:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:787:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:809:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:823:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:830:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:838:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:859:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:880:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:900:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:912:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:932:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:939:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:954:         .firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:974:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:985:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1006:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1018:         .firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1038:           .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1054:           .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1103:         const db = ctxAsShopOperator('shop_2').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1113:         const db = ctxAsShopOperator('shop_2').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1121:       const db = ctxAsShopOperator('shop_2').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1136:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1151:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1163:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1177:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1189:       const db = ctxAsCustomer('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1202:       const db = ctxAsCustomer('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1214:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1226:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1239:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1251:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1265:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1289:         .firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1307:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1327:       const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1340:       const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1355:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1371:       const db = ctxAsCustomer('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1384:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1396:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1408:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1421:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1447:             .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1468:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1489:         .firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1504:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1518:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1542:       const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1555:       const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1568:       const db = ctxAsCustomer('shop_1', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1580:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1607:           .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1630:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1649:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1668:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1687:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1710:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1722:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1737:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1749:       const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1763:           .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1780:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1794:           .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1812:       const db = ctxAsShopOperator('shop_1').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1850:           .firestore()
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1874:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1889:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1906:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1921:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1940:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1955:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1971:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1992:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2011:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2029:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2046:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2069:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2091:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2119:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2135:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2152:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2174:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2195:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2216:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2235:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2256:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2277:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2299:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2324:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2343:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2362:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2381:       const db = ctxAsCustomer(shopId, uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2401:       const db = ctxAsShopOperator(shopId).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2421:       const db = ctxAsShopOperator(shopId).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2441:       const db = ctxAsShopOperator(shopId).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:29: import firebase from 'firebase/compat/app';
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:30: import 'firebase/compat/storage';
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:75:   await testEnv.clearFirestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:76:   await testEnv.clearStorage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:80:     const db = ctx.firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:113:     await ctx.firestore().collection('shops').doc(shopId).update({ shopLifecycle: lifecycle });
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:123:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:129:     const storage = ctxAsCustomer('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:136:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:142:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:148:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:160:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:166:     const storage = ctxAsCustomer('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:173:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:179:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:185:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:197:     const storage = testEnv.unauthenticatedContext().storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:203:     const storage = ctxAsOperator('shop_1').storage();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:211:       const fileRef = ctx.storage().ref('shops/shop_1/branding/logo.png');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:214:     const storage = testEnv.unauthenticatedContext().storage();
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:61: const db = getFirestore();
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:76: const db = getFirestore();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/src/cross_tenant_integrity.test.ts -Pattern "auth|FIREBASE_AUTH|authenticatedContext|unauthenticatedContext" | Select-Object -First 80 | ForEach-Object { "$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
107:           authorUid: `cust-${shopId}-uid`,
108:           authorRole: 'customer',
219:           authorUid: `op-${shopId}-owner`,
306:   return testEnv.authenticatedContext(`op-${shopId}-owner`, {
315:   return testEnv.authenticatedContext(uid, {
390:         // branding without per-shop auth. Cross-tenant READ here is design,
526:     test('unauthenticated user cannot read any shop', async () => {
527:       const db = testEnv.unauthenticatedContext().firestore();
619:         'authenticated operator (PRD I6.12 AC #6 + ADR-010)',
849:             authorUid: uid,
850:             authorRole: 'customer',
870:             authorUid: uid,
871:             authorRole: 'customer',
878:     test('customer cannot spoof authorUid as another user', async () => {
891:             authorUid: 'someone-else',
892:             authorRole: 'customer',
950:         .authenticatedContext(uid, {
1014:         .authenticatedContext('anon-cust-1', {
1274:             authorUid: 'op-shop_1-owner',
1285:         .authenticatedContext('stranger-uid', {
1298:             authorUid: 'stranger-uid',
1316:             authorUid: uid,
1368:     test('shop_1 authenticated user cannot create DC in shop_0 (callerShopId mismatch)', async () => {
1458:               authorUid: `cust-${shopId}-uid`,
1485:         .authenticatedContext('stranger-uid', {
2272:     test('draft → committed cannot mutate lineItems (server-authoritative on commit)',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/node_modules/@firebase/rules-unit-testing/dist/src/public_types/index.d.ts | Select-Object -First 130 | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 496ms:
   1: /**
   2:  * @license
   3:  * Copyright 2021 Google LLC
   4:  *
   5:  * Licensed under the Apache License, Version 2.0 (the "License");
   6:  * you may not use this file except in compliance with the License.
   7:  * You may obtain a copy of the License at
   8:  *
   9:  *   http://www.apache.org/licenses/LICENSE-2.0
  10:  *
  11:  * Unless required by applicable law or agreed to in writing, software
  12:  * distributed under the License is distributed on an "AS IS" BASIS,
  13:  * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  14:  * See the License for the specific language governing permissions and
  15:  * limitations under the License.
  16:  */
  17: import { FirebaseSignInProvider } from '@firebase/util';
  18: import firebase from 'firebase/compat/app';
  19: import 'firebase/compat/database';
  20: import 'firebase/compat/firestore';
  21: import 'firebase/compat/storage';
  22: /**
  23:  * More options for the mock user token to be used for testing, including developer-specified custom
  24:  * claims or optional overrides for Firebase Auth token payloads.
  25:  * @public
  26:  */
  27: export type TokenOptions = {
  28:     /** The token issue time, in seconds since epoch */
  29:     iat?: number;
  30:     /** The token expiry time, normally 'iat' + 3600 */
  31:     exp?: number;
  32:     /** The time the user authenticated, normally 'iat' */
  33:     auth_time?: number;
  34:     /** The sign in provider, only set when the provider is 'anonymous' */
  35:     provider_id?: 'anonymous';
  36:     /** The user's primary email */
  37:     email?: string;
  38:     /** The user's email verification status */
  39:     email_verified?: boolean;
  40:     /** The user's primary phone number */
  41:     phone_number?: string;
  42:     /** The user's display name */
  43:     name?: string;
  44:     /** The user's profile photo URL */
  45:     picture?: string;
  46:     /** Information on all identities linked to this user */
  47:     firebase?: {
  48:         /** The primary sign-in provider */
  49:         sign_in_provider: FirebaseSignInProvider;
  50:         /** A map of providers to the user's list of unique identifiers from each provider */
  51:         identities?: {
  52:             [provider in FirebaseSignInProvider]?: string[];
  53:         };
  54:     };
  55:     /** Set to PROJECT_ID by default. In rare cases, you may want to specify an override. */
  56:     aud?: string;
  57:     /** Set to https://securetoken.google.com/PROJECT_ID by default. In rare cases, you may want to specify an override. */
  58:     iss?: string;
  59:     /** Custom claims set by the developer */
  60:     [claim: string]: unknown;
  61:     /** DO NOT USE. The user ID MUST be specified as the first param in authenticatedContext(uid, options) instead. */
  62:     uid?: never;
  63:     /** DO NOT USE. The user ID MUST be specified as the first param in authenticatedContext(uid, options) instead. */
  64:     sub?: never;
  65:     /** DO NOT USE. The user ID MUST be specified as the first param in authenticatedContext(uid, options) instead. */
  66:     user_id?: never;
  67: };
  68: /**
  69:  * Configuration of the unit testing environment, including emulators.
  70:  * @public
  71:  */
  72: export interface TestEnvironmentConfig {
  73:     /**
  74:      * The project ID of the test environment. Can also be specified via the environment variable GCLOUD_PROJECT.
  75:      *
  76:      * A "demo-*" project ID is strongly recommended, especially for unit testing.
  77:      * See: https://firebase.google.com/docs/emulator-suite/connect_firestore#choose_a_firebase_project
  78:      */
  79:     projectId?: string;
  80:     /**
  81:      * The Firebase Emulator hub. Can also be specified via the environment variable FIREBASE_EMULATOR_HUB.
  82:      * If specified either way, other running emulators can be automatically discovered, and thus do
  83:      * not to be explicity specified.
  84:      */
  85:     hub?: HostAndPort;
  86:     /**
  87:      * The Database emulator. Its host and port can also be discovered automatically through the hub
  88:      * (see field "hub") or specified via the environment variable FIREBASE_DATABASE_EMULATOR_HOST.
  89:      */
  90:     database?: EmulatorConfig;
  91:     /**
  92:      * The Firestore emulator. Its host and port can also be discovered automatically through the hub
  93:      * (see field "hub") or specified via the environment variable FIRESTORE_EMULATOR_HOST.
  94:      */
  95:     firestore?: EmulatorConfig;
  96:     /**
  97:      * The Storage emulator. Its host and port can also be discovered automatically through the hub
  98:      * (see field "hub") or specified via the environment variable FIREBASE_STORAGE_EMULATOR_HOST.
  99:      */
 100:     storage?: EmulatorConfig;
 101: }
 102: /**
 103:  * An object containing the hostname and port number of an emulator.
 104:  * @public
 105:  */
 106: export interface HostAndPort {
 107:     /**
 108:      * The host of the emulator. Can be omitted if discovered automatically through the hub or
 109:      * specified via environment variables. See `TestEnvironmentConfig` for details.
 110:      */
 111:     host: string;
 112:     /**
 113:      * The port of the emulator. Can be omitted if discovered automatically through the hub or
 114:      * specified via environment variables. See `TestEnvironmentConfig` for details.
 115:      */
 116:     port: number;
 117: }
 118: /**
 119:  * Configuration for a given emulator.
 120:  * @public
 121:  */
 122: export type EmulatorConfig = {
 123:     /** The security rules source code under test for this emulator. Strongly recommended. */
 124:     rules?: string;
 125: } & (HostAndPort | {});
 126: /**
 127:  * An object used to control the rules unit test environment. Can be used to create RulesTestContext
 128:  * for different authentication situations.
 129:  * @public
 130:  */

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/node_modules/@firebase/rules-unit-testing/dist/src/public_types/index.d.ts | Select-Object -Skip 190 -First 80 | ForEach-Object { $script:i=190+($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 481ms:
 191: }
 382: /**
 573:  * A test context that represents a client. Can be used to access emulators for rules unit testing.
 764:  * @public
 955:  */
1146: export interface RulesTestContext {
1337:     /**
1528:      * Get a {@link @firebase/firestore#Firestore} instance for this test context. The returned Firebase JS Client SDK instance
1719:      * can be used with the client SDK APIs (v9 modular or v9 compat).
1910:      *
2101:      * See: {@link @firebase/firestore#Firestore}
2292:      * @param settings - a settings object to configure the {@link @firebase/firestore#Firestore} instance
2483:      * @returns a `Firestore` instance configured to connect to the emulator
2674:      * @public
2865:      */
3056:     firestore(settings?: firebase.firestore.Settings): firebase.firestore.Firestore;
3247:     /**
3438:      * Get a {@link @firebase/database#Database} instance for this test context. The returned Firebase JS Client SDK instance
3629:      * can be used with the client SDK APIs (v9 modular or v9 compat).
3820:      *
4011:      * See: {@link @firebase/database#Database}
4202:      * @param databaseURL - the URL of the Realtime Database instance. If specified, returns an instance
4393:      *                    for an emulated version of the namespace with parameters extracted from URL
4584:      * @returns a `Database` instance configured to connect to the emulator. It never connects to
4775:      *          production even if a production `databaseURL` is specified
4966:      */
5157:     database(databaseURL?: string): firebase.database.Database;
5348:     /**
5539:      * Get a {@link @firebase/storage#FirebaseStorage} instance for this test context. The returned Firebase JS Client SDK instance
5730:      * can be used with the client SDK APIs (v9 modular or v9 compat).
5921:      *
6112:      * See: {@link @firebase/storage#FirebaseStorage}
6303:      * @param settings - the gs:// url to the Firebase Storage Bucket for testing. If specified,
6494:      *                 returns a `Storage` instance for an emulated version of the bucket name
6685:      * @returns a `Storage` instance configured to connect to the emulator
6876:      */
7067:     storage(bucketUrl?: string): firebase.storage.Storage;
7258: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/src/impl/test_environment.js -Pattern \"storage\\(\" -Context 0,30" in C:\Alok\Business Projects\Almira-Project
2026-05-01T22:55:51.390348Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
Select-String : Cannot find path 'C:\Alok\Business 
Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.js' because it 
does not exist.
At line:2 char:1
+ Select-String -Path tools/node_modules/@firebase/rules-unit-testing/d ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines..._environment.js:String) [Select-String], ItemNotFound 
   Exception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 413ms:
Select-String : Cannot find path 'C:\Alok\Business 
Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.js' because it 
does not exist.
At line:2 char:1
+ Select-String -Path tools/node_modules/@firebase/rules-unit-testing/d ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines..._environment.js:String) [Select-String], ItemNotFound 
   Exception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem tools/node_modules/@firebase/rules-unit-testing/dist -Recurse -Filter test_environment.* | Select-Object FullName' in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:

FullName                                                                                                               
--------                                                                                                               
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_envi...
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environm...



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem tools/node_modules/@firebase/rules-unit-testing/dist/src/impl | Format-Table Name,Length' in C:\Alok\Business Projects\Almira-Project
 succeeded in 403ms:

Name                  Length
----                  ------
discovery.d.ts          1457
rules.d.ts              1050
test_environment.d.ts   1918
url.d.ts                1316



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem tools/node_modules/@firebase/rules-unit-testing/dist | Format-Table Name,Length,Mode' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:

Name                Length Mode  
----                ------ ----  
esm                        d-----
src                        d-----
test                       d-----
index.cjs.js        23877  -a----
index.cjs.js.map    42273  -a----
index.d.ts          703    -a----
tsdoc-metadata.json 328    -a----



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/index.cjs.js -Pattern \"storage\\(\" -Context 2,30 | Select-Object -First 5" in C:\Alok\Business Projects\Almira-Project
 succeeded in 401ms:

  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:259:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:260:    }
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:261:    clearStorage() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:262:        this.checkNotDestroyed();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:263:        return 
this.withSecurityRulesDisabled(async (context) => {
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:264:            const { items } = await 
context.storage().ref().listAll();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:265:            await Promise.all(items.map((item) 
=> {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:266:                return item.delete();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:267:            }));
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:268:        });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:269:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:270:    async cleanup() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:271:        this.destroyed = true;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:272:        this.contexts.forEach(context => {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:273:            context.envDestroyed = true;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:274:            context.cleanup();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:275:        });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:276:        this.contexts.clear();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:277:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:278:    checkNotDestroyed() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:279:        if (this.destroyed) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:280:            throw new Error('This 
RulesTestEnvironment has already been cleaned up. ' +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:281:                '(This may indicate a leak or 
missing `await` in your test cases. If you do intend to ' +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:282:                'perform more tests, please 
call cleanup() later or create another RulesTestEnvironment.)');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:283:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:284:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:285:}
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:286:/**
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:287: * An implementation of {@code 
RulesTestContext}. This is private to hide the constructor,
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:288: * which should never be directly called by 
the developer.
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:289: * @private
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:290: */
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:291:class RulesTestContextImpl {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:292:    constructor(projectId, emulators, 
authToken) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:293:        this.projectId = projectId;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:294:        this.emulators = emulators;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:326:        return database;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:327:    }
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:328:    storage(bucketUrl = 
`gs://${this.projectId}`) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:329:        assertEmulatorRunning(this.emulators, 
'storage');
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:330:        const storage = 
this.getApp().storage(bucketUrl);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:331:        
storage.useEmulator(this.emulators.storage.host, this.emulators.storage.port, { mockUserToken: this.authToken });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:332:        return storage;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:333:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:334:    getApp() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:335:        if (this.envDestroyed) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:336:            throw new Error('This 
RulesTestContext is no longer valid because its RulesTestEnvironment has been ' +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:337:                'cleaned up. (This may 
indicate a leak or missing `await` in your test cases.)');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:338:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:339:        if (this.destroyed) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:340:            throw new Error('This 
RulesTestContext is no longer valid. When using withSecurityRulesDisabled, ' +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:341:                'make sure to perform all 
operations on the context within the callback function and ' +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:342:                'return a Promise that 
resolves when the operations are done.');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:343:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:344:        if (!this.app) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:345:            this.app = 
firebase__default["default"].initializeApp({ projectId: this.projectId }, 
`_Firebase_RulesUnitTesting_${Date.now()}_${Math.random()}`);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:346:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:347:        return this.app;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:348:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:349:}
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:350:function assertEmulatorRunning(emulators, 
emulator) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:351:    if (!emulators[emulator]) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:352:        if (emulators.hub) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:353:            throw new Error(`The ${emulator} 
emulator is not running (according to Emulator hub). To force ` +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:354:                'connecting anyway, please 
specify its host and port in initializeTestEnvironment({...}).');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:355:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:356:        else {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:357:            throw new Error(`The host and port 
of the ${emulator} emulator must be specified. (You may wrap the test ` +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:358:                "script with `firebase 
emulators:exec './your-test-script'` to enable automatic " +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:359:                `discovery, or specify 
manually via initializeTestEnvironment({${emulator}: {host, port}}).`);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:360:        }



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/src/seed_*.ts -Pattern \"shopLifecycle|collection\\('shops'\\)|doc\\(\" -Context 2,3 | Select-Object -First 120 | ForEach-Object { \""'$($_.Path):$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 426ms:
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:68: const shopRef = db.collection('shops').doc(SHOP_ID);
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:88:   seedShopDoc(batch, db, {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:100:     shopRef.collection('theme').doc('current'),
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:243:       shopRef.collection('inventory').doc(sku.skuId),
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:332:       shopRef.collection('curatedShortlists').doc(sl.id),
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:137:   const shopRef = db.collection('shops').doc(shop.shopId);
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:141:   seedShopDoc(batch, db, {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:151:   batch.set(shopRef.collection('theme').doc('current'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:164:   batch.set(db.collection('operators').doc(shop.ownerUid), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:175:   batch.set(shopRef.collection('customers').doc('cust-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:187:   batch.set(shopRef.collection('projects').doc('proj-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:202:   batch.set(shopRef.collection('inventory').doc('sku-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:212:   batch.set(shopRef.collection('curatedShortlists').doc('shaadi'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:223:   batch.set(shopRef.collection('chatThreads').doc('thread-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:233:     shopRef.collection('chatThreads').doc('thread-1').collection('messages').doc('msg-1'),
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:245:   batch.set(shopRef.collection('voiceNotes').doc('vn-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:257:   batch.set(shopRef.collection('udhaarLedger').doc('udh-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:271:   batch.set(shopRef.collection('customer_memory').doc('mem-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:280:   batch.set(shopRef.collection('golden_hour_photos').doc('gh-1'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:289:   batch.set(shopRef.collection('featureFlags').doc('active'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:302:   batch.set(shopRef.collection('feedback').doc('fb-seed-customer-nps'), {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:312:   batch.set(shopRef.collection('feedback').doc('fb-seed-shopkeeper-burnout'), {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/src/*.ts,functions/src/*.ts,packages/**/*.dart,apps/**/*.dart -Pattern "seedShopDoc|shopLifecycle" -ErrorAction SilentlyContinue | Select-Object -First 200 | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 403ms:
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:65:       // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:70:         shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:71:         shopLifecycleChangedAt: new Date(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:321: async function setShopLifecycle(
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:330:       .update({ shopLifecycle: lifecycle });
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:538:       'shopLifecycle=%s rejects operator writes to udhaarLedger',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:540:         await setShopLifecycle('shop_1', lifecycle);
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:558:     test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:575:     test('shopLifecycle=deactivating rejects theme/current writes', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:576:       await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:589:     test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:590:       await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1201:       await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1238:       await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:84:         shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:108: async function setShopLifecycle(
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:113:     await ctx.firestore().collection('shops').doc(shopId).update({ shopLifecycle: lifecycle });
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:135:     await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:172:     await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:29: import { seedShopDoc } from './lib/seed_shop_doc';
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:88:   seedShopDoc(batch, db, {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:44: import { seedShopDoc } from './lib/seed_shop_doc';
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:141:   seedShopDoc(batch, db, {
C:\Alok\Business Projects\Almira-Project\functions\src\provision_new_shop.ts:114:       shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:15: //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:220:         .where('shopLifecycle', '==', 'deactivating')
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:229:           const changedAt = data.shopLifecycleChangedAt;
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:231:             logger.warn('Shop missing shopLifecycleChangedAt', { shopId });
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:311:             shopLifecycle: 'purgeScheduled',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:312:             shopLifecycleChangedAt:
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:359:         .where('shopLifecycle', '==', 'purgeScheduled')
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:393:             shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:394:             shopLifecycleChangedAt:

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/lib/seed_shop_doc.ts | ForEach-Object { $script:i=($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 363ms:
   1: // =============================================================================
   2: // seed_shop_doc.ts â€” Shared helper for writing a /shops/{shopId} document.
   3: //
   4: // Both seed_flagship.ts and seed_synthetic_shop_0.ts write the same top-level
   5: // shop document shape. This helper owns that canonical shape so changes to the
   6: // SAD Â§5 Shop schema only need to be made in one place.
   7: //
   8: // Usage:
   9: //   seedShopDoc(batch, db, { shopId, brandName, brandNameDevanagari,
  10: //                            ownerUid, market, activeFromDay });
  11: //   // then call batch.commit() after your own additional writes
  12: // =============================================================================
  13: 
  14: import type { Firestore, WriteBatch } from 'firebase-admin/firestore';
  15: 
  16: export interface ShopDocParams {
  17:   shopId: string;
  18:   brandName: string;
  19:   brandNameDevanagari: string;
  20:   ownerUid: string;
  21:   market: string;
  22:   activeFromDay: Date;
  23: }
  24: 
  25: export function seedShopDoc(
  26:   batch: WriteBatch,
  27:   db: Firestore,
  28:   params: ShopDocParams,
  29: ): void {
  30:   const shopRef = db.collection('shops').doc(params.shopId);
  31:   batch.set(
  32:     shopRef,
  33:     {
  34:       shopId: params.shopId,
  35:       brandName: params.brandName,
  36:       brandNameDevanagari: params.brandNameDevanagari,
  37:       ownerUid: params.ownerUid,
  38:       market: params.market,
  39:       createdAt: new Date(),
  40:       activeFromDay: params.activeFromDay,
  41:       shopLifecycle: 'active',
  42:       shopLifecycleChangedAt: new Date(),
  43:       shopLifecycleReason: null,
  44:       dpdpRetentionUntil: null,
  45:     },
  46:     { merge: true },
  47:   );
  48: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 6bc87edc82c483a44c724d344b5e6a67cf761fb5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 365ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/**/*.dart,apps/**/*.dart -Pattern "enum ShopLifecycle|shopLifecycle" -ErrorAction SilentlyContinue | Select-Object -First 120 | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File packages,apps -Include *.dart | Select-String -Pattern "enum ShopLifecycle|shopLifecycle" | Select-Object -First 120 | ForEach-Object { "$($_.Path):$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2463ms:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel.dart:104:   /// shopLifecycle != 'active', etc.).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:60:   final String? shopLifecycle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:86:     this.shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:22: enum ShopLifecycle {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:55:     @Default(ShopLifecycle.active) ShopLifecycle shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:57:     /// Server timestamp recorded when `shopLifecycle` last changed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:58:     DateTime? shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:61:     /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:62:     String? shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:66:     /// when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:76:   bool get isWritable => shopLifecycle == ShopLifecycle.active;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:33:   ShopLifecycle get shopLifecycle => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:35:   /// Server timestamp recorded when `shopLifecycle` last changed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:36:   DateTime? get shopLifecycleChangedAt => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:39:   /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:40:   String? get shopLifecycleReason => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:44:   /// when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:69:       ShopLifecycle shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:70:       DateTime? shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:71:       String? shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:97:     Object? shopLifecycle = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:98:     Object? shopLifecycleChangedAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:99:     Object? shopLifecycleReason = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:131:       shopLifecycle: null == shopLifecycle
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:132:           ? _value.shopLifecycle
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:133:           : shopLifecycle // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:134:               as ShopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:135:       shopLifecycleChangedAt: freezed == shopLifecycleChangedAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:136:           ? _value.shopLifecycleChangedAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:137:           : shopLifecycleChangedAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:139:       shopLifecycleReason: freezed == shopLifecycleReason
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:140:           ? _value.shopLifecycleReason
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:141:           : shopLifecycleReason // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:166:       ShopLifecycle shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:167:       DateTime? shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:168:       String? shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:191:     Object? shopLifecycle = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:192:     Object? shopLifecycleChangedAt = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:193:     Object? shopLifecycleReason = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:225:       shopLifecycle: null == shopLifecycle
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:226:           ? _value.shopLifecycle
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:227:           : shopLifecycle // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:228:               as ShopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:229:       shopLifecycleChangedAt: freezed == shopLifecycleChangedAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:230:           ? _value.shopLifecycleChangedAt
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:231:           : shopLifecycleChangedAt // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:233:       shopLifecycleReason: freezed == shopLifecycleReason
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:234:           ? _value.shopLifecycleReason
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:235:           : shopLifecycleReason // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:256:       this.shopLifecycle = ShopLifecycle.active,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:257:       this.shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:258:       this.shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:284:   final ShopLifecycle shopLifecycle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:286:   /// Server timestamp recorded when `shopLifecycle` last changed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:288:   final DateTime? shopLifecycleChangedAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:291:   /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:293:   final String? shopLifecycleReason;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:297:   /// when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:303:     return 'Shop(shopId: $shopId, brandName: $brandName, brandNameDevanagari: $brandNameDevanagari, ownerUid: $ownerUid, market: $market, createdAt: $createdAt, activeFromDay: $activeFromDay, shopLifecycle: $shopLifecycle, shopLifecycleChangedAt: $shopLifecycleChangedAt, shopLifecycleReason: $shopLifecycleReason, dpdpRetentionUntil: $dpdpRetentionUntil)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:323:             (identical(other.shopLifecycle, shopLifecycle) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:324:                 other.shopLifecycle == shopLifecycle) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:325:             (identical(other.shopLifecycleChangedAt, shopLifecycleChangedAt) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:326:                 other.shopLifecycleChangedAt == shopLifecycleChangedAt) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:327:             (identical(other.shopLifecycleReason, shopLifecycleReason) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:328:                 other.shopLifecycleReason == shopLifecycleReason) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:344:       shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:345:       shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:346:       shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:374:       final ShopLifecycle shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:375:       final DateTime? shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:376:       final String? shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:399:   ShopLifecycle get shopLifecycle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:401:   /// Server timestamp recorded when `shopLifecycle` last changed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:403:   DateTime? get shopLifecycleChangedAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:406:   /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:408:   String? get shopLifecycleReason;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:412:   /// when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:17:       shopLifecycle:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:18:           $enumDecodeNullable(_$ShopLifecycleEnumMap, json['shopLifecycle']) ??
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:19:               ShopLifecycle.active,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:20:       shopLifecycleChangedAt: json['shopLifecycleChangedAt'] == null
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:22:           : DateTime.parse(json['shopLifecycleChangedAt'] as String),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:23:       shopLifecycleReason: json['shopLifecycleReason'] as String?,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:38:       'shopLifecycle': _$ShopLifecycleEnumMap[instance.shopLifecycle]!,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:39:       'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:40:           instance.shopLifecycleChangedAt?.toIso8601String(),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:41:       'shopLifecycleReason': instance.shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:45: const _$ShopLifecycleEnumMap = {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:46:   ShopLifecycle.active: 'active',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:47:   ShopLifecycle.deactivating: 'deactivating',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:48:   ShopLifecycle.purgeScheduled: 'purge_scheduled',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart:49:   ShopLifecycle.purged: 'purged',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:53:         'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:54:             _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:75:           'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:76:               _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:43:         'shopLifecycle': 'active',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:120:         final shop = _minimalShop(lifecycle: ShopLifecycle.active);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:125:         final shop = _minimalShop(lifecycle: ShopLifecycle.deactivating);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:130:         final shop = _minimalShop(lifecycle: ShopLifecycle.purgeScheduled);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:135:         final shop = _minimalShop(lifecycle: ShopLifecycle.purged);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:339: Shop _minimalShop({ShopLifecycle lifecycle = ShopLifecycle.active}) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:349:     shopLifecycle: lifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:97:           'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:98:               _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:7: // AC #1: shopLifecycle "deactivating" → banner with retention days.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:8: // AC #6: shopLifecycle "purge_scheduled" → updated banner with days to purge.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:18: /// Displayed when [shopLifecycle] is `deactivating` or `purgeScheduled`.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:23:     required this.shopLifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:30:   final ShopLifecycle shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:38:     if (shopLifecycle == ShopLifecycle.active ||
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:39:         shopLifecycle == ShopLifecycle.purged) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:49:     final bannerText = shopLifecycle == ShopLifecycle.purgeScheduled
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:137:               final lifecycle = data.shop.shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:139:               if (lifecycle != ShopLifecycle.active) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:141:                   shopLifecycle: lifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:183:                 shopLifecycle: lifecycle.name,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:5: //   1. Hidden when shopLifecycle == active
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:8: //   4. Hidden when shopLifecycle == purged
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:26:     test('hidden when shopLifecycle is active', () {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
{
  "name": "yugma-dukaan-functions",
  "version": "0.1.0",
  "description": "Yugma Dukaan Cloud Functions â€” TypeScript on Node 22 LTS. Per SAD v1.0.4 Â§7 inventory (8 functions total).",
  "private": true,
  "main": "lib/index.js",
  "engines": {
    "node": "22"
  },
  "scripts": {
    "lint": "eslint --ext .ts src test",
    "build": "tsc",
    "build:watch": "tsc --watch",
    "serve": "npm run build && firebase emulators:start --only functions",
    "shell": "npm run build && firebase functions:shell",
    "start": "npm run shell",
    "deploy": "firebase deploy --only functions",
    "logs": "firebase functions:log",
    "test": "jest"
  },
  "dependencies": {
    "firebase-admin": "^12.6.0",
    "firebase-functions": "^6.1.0"
  },
  "devDependencies": {
    "@eslint/js": "^9.39.4",
    "@types/jest": "^29.5.12",
    "@types/node": "^22.7.4",
    "@typescript-eslint/eslint-plugin": "^8.8.0",
    "@typescript-eslint/parser": "^8.8.0",
    "eslint": "^9.11.1",
    "eslint-plugin-import": "^2.30.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.2.5",
    "typescript": "^5.6.2"
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1647ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2792ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand

PASS test/join_decision_circle.test.ts
PASS test/kill_switch.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/aggregate_cost_attribution.test.ts
PASS test/provision_new_shop.test.ts
PASS test/phone_auth_quota_monitor.test.ts
PASS test/hmac_join_token.test.ts

Test Suites: 7 passed, 7 total
Tests:       64 passed, 64 total
Snapshots:   0 total
Time:        1.414 s, estimated 12 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File apps,packages -Include *.dart | Select-String -Pattern \"FirebaseStorage|voice_notes|voiceNotes|branding|storage\\.ref|ref\\(\" | Select-Object -First 200 | ForEach-Object { \""'$($_.Path):$($_.LineNumber): $($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 4515ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\voice_playback_controller.dart:59:   /// "shops/{shopId}/voice_notes/{noteId}.aac").
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\voice_playback_controller.dart:95:       final ref = FirebaseStorage.instance.ref(audioStorageRef);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:212:   /// Uses ShopThemeTokens.fallbackForShopId so branding matches the active
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\splash_screen.dart:14: /// Boot splash with Devanagari branding. Shown for <2 seconds while
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\splash_screen.dart:83:                   // branding once OnboardingController completes.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\firebase_options.dart:57:     storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\firebase_options.dart:65:     storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:235:               audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:393:               audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:263:         absenceVoiceStorageRef = 'shops/$shopId/voice_notes/$voiceNoteId.m4a';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:4: // AC #1: 4 sections — shop profile, branding, feature flags, operators
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:133:         // ---- Section 2: Branding ----
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:134:         _sectionHeader(strings.settingsBranding),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:484:         FirebaseStorage.instance.ref('shops/$shopId/branding/face.jpg');
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:305:               audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:410:           .collection('voice_notes')
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\firebase_options.dart:57:     storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\firebase_options.dart:65:     storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:113:     firebaseStorage: FirebaseStorage.instance,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart:48:   /// Generic shop branding asset (banner, promotional image). Rarely used
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart:50:   branding,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart:166: ///      `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart:210:   ///   `gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart:213:   /// document under `shops/{shopId}/voice_notes/{voiceNoteId}` per SAD §5.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:37:   /// [firebaseStorage] is the active Firebase Storage instance — use the
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:44:     required FirebaseStorage firebaseStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:47:   })  : _firebaseStorage = firebaseStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:52:   final FirebaseStorage _firebaseStorage;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:98:       final ref = _firebaseStorage.ref().child(path);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:158:     final ref = _voiceNoteRef(shopId, voiceNoteId);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:177:         _mapFirebaseStorageError(e.code),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:199:     final ref = _voiceNoteRef(shopId, voiceNoteId);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:217:         _mapFirebaseStorageError(e.code),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:231:   ///   `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:234:   /// by the `FirebaseStorage` instance the caller passed to the constructor —
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:237:   Reference _voiceNoteRef(String shopId, String voiceNoteId) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:238:     return _firebaseStorage.ref('shops/$shopId/voice_notes/$voiceNoteId.m4a');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart:274:   static MediaStoreErrorCode _mapFirebaseStorageError(String code) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart:67:     required FirebaseStorage firebaseStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart:81:           firebaseStorage: firebaseStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart:105:           firebaseStorage: firebaseStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:662:                           widget.strings.greetingVoiceNoteSublabel(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:41: ///   firebaseStorage: FirebaseStorage.instance,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:81:   String greetingVoiceNoteSublabel(String ownerName, int seconds);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:422:   String get voiceNoteSendFailed;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:953:   /// "Branding" section header.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:954:   String get settingsBranding;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:55:   String greetingVoiceNoteSublabel(String ownerName, int seconds) =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:373:   String get voiceNoteSendFailed =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:872:   String get settingsBranding => 'Branding';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:61:   String greetingVoiceNoteSublabel(String ownerName, int seconds) =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:377:   String get voiceNoteSendFailed =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:875:   String get settingsBranding => 'ब्रांडिंग';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.dart:130:     /// Voice note IDs (refs into the `voiceNotes` collection). Ordered —
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.freezed.dart:253:   /// Voice note IDs (refs into the `voiceNotes` collection). Ordered —
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.freezed.dart:696:   /// Voice note IDs (refs into the `voiceNotes` collection). Ordered —
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.freezed.dart:700:   /// Voice note IDs (refs into the `voiceNotes` collection). Ordered —
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.freezed.dart:911:   /// Voice note IDs (refs into the `voiceNotes` collection). Ordered —
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.dart:23:   /// Storage at the path `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.dart:109:     /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.freezed.dart:36:   /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.freezed.dart:355:   /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.freezed.dart:514:   /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.dart:2: // VoiceNote — Freezed model for /shops/{shopId}/voiceNotes/{voiceNoteId}.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.dart:10: //   gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.dart:83:     ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.freezed.dart:39:   ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.freezed.dart:302:   ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.freezed.dart:433:   ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\voice_note_repo.dart:2: // VoiceNoteRepo — /shops/{shopId}/voiceNotes/{voiceNoteId}.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\voice_note_repo.dart:63:       .collection('voiceNotes');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.dart:128:     /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.dart:247:   /// generic Yugma Dukaan branding for any unknown shopId.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.freezed.dart:99:   /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.freezed.dart:756:   /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.freezed.dart:1080:   /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in MediaStore.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:20: class _MockFirebaseStorage extends Mock implements FirebaseStorage {}
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:36:     late _MockFirebaseStorage mockStorage;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:41:       mockStorage = _MockFirebaseStorage();
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:43:       when(() => mockStorage.ref(any())).thenReturn(mockRef);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:46:         firebaseStorage: mockStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:122:             firebaseStorage: mockStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:152:             firebaseStorage: mockStorage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:207:             () => mockStorage.ref(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:208:               'shops/sunil-trading-company/voice_notes/vn_01HXYZ.m4a',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:382:           (_) async => 'https://firebasestorage.googleapis.com/abc/voice.m4a',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:391:             equals('https://firebasestorage.googleapis.com/abc/voice.m4a'));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:393:           () => mockStorage.ref(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart:394:             'shops/sunil-trading-company/voice_notes/vn_01HXYZ.m4a',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:22: class _MockFirebaseStorage extends Mock implements FirebaseStorage {}
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:35:     late _MockFirebaseStorage storage;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:40:       storage = _MockFirebaseStorage();
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:49:         firebaseStorage: storage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:62:         firebaseStorage: storage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:75:         firebaseStorage: storage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:95:         firebaseStorage: storage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart:117:         firebaseStorage: storage,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\bharosa_landing_test.dart:358:     test('greetingVoiceNoteSublabel Hindi', () {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\bharosa_landing_test.dart:360:         hi.greetingVoiceNoteSublabel('सुनील भैया', 23),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\bharosa_landing_test.dart:365:     test('greetingVoiceNoteSublabel English', () {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\components\bharosa_landing_test.dart:367:         en.greetingVoiceNoteSublabel('Sunil-bhaiya', 23),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:30:     DocumentReference<Map<String, dynamic>> runtimeDocRef() {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:75:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:98:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:110:         await runtimeDocRef().update(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:146:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:192:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:202:         await runtimeDocRef().update(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:217:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:243:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:254:         await runtimeDocRef().update(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:259:         await runtimeDocRef().update(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:275:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:290:         await runtimeDocRef().update(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:310:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:341:         await runtimeDocRef().set(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:355:         await runtimeDocRef().update(<String, dynamic>{
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\locale\strings_test.dart:40:     'greetingVoiceNoteSublabel': s.greetingVoiceNoteSublabel('Test', 23),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\locale\strings_test.dart:119:     'voiceNoteSendFailed': s.voiceNoteSendFailed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\models\sprint3_models_test.dart:309:           audioStorageRef: 'shops/sunil-trading-company/voice_notes/vn_01.m4a',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\sprint3_repos_test.dart:444:           audioStorageRef: 'shops/$shopId/voice_notes/$id.m4a',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart | Select-Object -Skip 220 -First 70 | ForEach-Object { $script:i=220+($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 444ms:
 221: 
 442:             // Step 2: Create VoiceNote metadata doc.
 663:             final vnRepo = VoiceNoteRepo(
 884:               firestore: FirebaseFirestore.instance,
1105:               shopIdProvider: ShopIdProvider(shopId),
1326:             );
1547:             await vnRepo.create(VoiceNote(
1768:               voiceNoteId: voiceNoteId,
1989:               shopId: shopId,
2210:               authorUid: op.uid,
2431:               authorRole: op.isBhaiya
2652:                   ? VoiceNoteAuthorRole.bhaiya
2873:                   : VoiceNoteAuthorRole.beta,
3094:               durationSeconds: result.durationSeconds,
3315:               audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
3536:               audioSizeBytes: result.bytes.length,
3757:               attachmentType: VoiceNoteAttachment.project,
3978:               attachmentRefId: projectId,
4199:               recordedAt: DateTime.now(),
4420:             ));
4641: 
4862:             // Step 3: Create chat Message with type voiceNote.
5083:             // B1.7 AC #4: message doc in chat thread.
5304:             await FirebaseFirestore.instance
5525:                 .collection('shops')
5746:                 .doc(shopId)
5967:                 .collection('chatThreads')
6188:                 .doc(projectId)
6409:                 .collection('messages')
6630:                 .add(<String, dynamic>{
6851:               'type': 'voice_note',
7072:               'voiceNoteId': voiceNoteId,
7293:               'authorUid': op.uid,
7514:               'authorRole': 'bhaiya',
7735:               'sentAt': FieldValue.serverTimestamp(),
7956:             });
8177: 
8398:             // B1.7 AC #6: update Project lastMessagePreview.
8619:             // Phase 3 migration target: these are system-owned fields written
8840:             // client-side pending a Cloud Function that triggers on new messages.
9061:             // lastMessagePreview/lastMessageAt are in the operator firestore.rules
9282:             // allowlist transitionally until the CF migration lands.
9503:             await FirebaseFirestore.instance
9724:                 .collection('shops')
9945:                 .doc(shopId)
10166:                 .collection('projects')
10387:                 .doc(projectId)
10608:                 .set(<String, dynamic>{
10829:               'lastMessagePreview': 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ',
11050:               'lastMessageAt': FieldValue.serverTimestamp(),
11271:               'updatedAt': FieldValue.serverTimestamp(),
11492:             }, SetOptions(merge: true));
11713: 
11934:             if (context.mounted) {
12155:               ScaffoldMessenger.of(context).showSnackBar(
12376:                 SnackBar(content: Text('à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ à¤­à¥‡à¤œà¤¾ à¤—à¤¯à¤¾')),
12597:               );
12818:             }
13039:           } catch (e) {
13260:             if (context.mounted) {
13481:               ScaffoldMessenger.of(context).showSnackBar(
13702:                 SnackBar(content: Text(e.toString())),
13923:               );
14144:             }
14365:           }
14586:         },
14807:       ),
15028:     );
15249:   }
15470: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T23:00:07.887784Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.7 seconds
Output:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

 exited 1 in 734ms:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$path='"'C:\\Users\\alokt\\AppData\\Roaming\\npm\\node_modules\\firebase-tools\\lib\\emulator\\commandUtils.js'; if (Test-Path "'$path) { Select-String -Path $path -Pattern "emulatorExec|exec|cwd|spawn" -Context 3,8 | Select-Object -First 80 } else { Write-Output '"'not found' }" in C:\Alok\Business Projects\Almira-Project
 succeeded in 485ms:

  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:1:"use strict";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:2:Object.defineProperty(e
xports, "__esModule", { value: true });
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:3:exports.JAVA_DEPRECATIO
N_WARNING = exports.MIN_SUPPORTED_JAVA_MAJOR_VERSION = exports.DEFAULT_CONFIG = exports.DESC_TEST_PARAMS = 
exports.FLAG_TEST_PARAMS = exports.DESC_TEST_CONFIG = exports.FLAG_TEST_CONFIG = exports.DESC_UI = exports.FLAG_UI = 
exports.DESC_VERBOSITY = exports.FLAG_VERBOSITY = exports.FLAG_VERBOSITY_NAME = exports.EXPORT_ON_EXIT_CWD_DANGER = 
exports.EXPORT_ON_EXIT_USAGE_ERROR = exports.DESC_EXPORT_ON_EXIT = exports.FLAG_EXPORT_ON_EXIT = 
exports.FLAG_EXPORT_ON_EXIT_NAME = exports.DESC_IMPORT = exports.FLAG_IMPORT = exports.DESC_INSPECT_FUNCTIONS = 
exports.FLAG_INSPECT_FUNCTIONS = exports.DESC_ONLY = exports.FLAG_ONLY = void 0;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:4:exports.printNoticeIfEm
ulated = printNoticeIfEmulated;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:5:exports.warnEmulatorNot
Supported = warnEmulatorNotSupported;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:6:exports.errorMissingPro
ject = errorMissingProject;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:7:exports.beforeEmulatorC
ommand = beforeEmulatorCommand;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:8:exports.parseInspection
Port = parseInspectionPort;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:9:exports.setExportOnExit
Options = setExportOnExitOptions;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:10:exports.shutdownWhenKi
lled = shutdownWhenKilled;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:11:exports.getListenOverv
iew = getListenOverview;
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:12:exports.emulatorExec 
= emulatorExec;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:13:exports.checkJavaMajor
Version = checkJavaMajorVersion;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:14:const clc = 
require("colorette");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:15:const childProcess = 
require("child_process");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:16:const controller = 
require("../emulator/controller");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:17:const config_1 = 
require("../config");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:18:const utils = 
require("../utils");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:19:const logger_1 = 
require("../logger");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:20:const path = 
require("path");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:47:    `when no dir is 
provided the location of ${exports.FLAG_IMPORT} is used`;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:48:exports.EXPORT_ON_EXIT
_USAGE_ERROR = `"${exports.FLAG_EXPORT_ON_EXIT_NAME}" must be used with "${exports.FLAG_IMPORT}"` +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:49:    ` or provide a 
dir directly to "${exports.FLAG_EXPORT_ON_EXIT}"`;
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:50:exports.EXPORT_ON_EXIT
_CWD_DANGER = `"${exports.FLAG_EXPORT_ON_EXIT_NAME}" must not point to the current directory or parents. Please choose 
a new/dedicated directory for exports.`;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:51:exports.FLAG_VERBOSITY
_NAME = "--log-verbosity";
  
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:52:exports.FLAG_VERBOSITY 
= `${exports.FLAG_VERBOSITY_NAME} <verbosity>`;
  
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:53:exports.DESC_VERBOSITY 
= "One of: DEBUG, INFO, QUIET, SILENT. ";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:54:exports.FLAG_UI = 
"--ui";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:55:exports.DESC_UI = 
"run the Emulator UI";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:56:exports.FLAG_TEST_CONF
IG = "--test-config <firebase.json file>";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:57:exports.DESC_TEST_CONF
IG = "A firebase.json style file. Used to configure the Firestore and Realtime Database emulators.";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:58:exports.FLAG_TEST_PARA
MS = "--test-params <params.env file>";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:75:        : 
constants_1.Constants.FIRESTORE_EMULATOR_HOST;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:76:    const envVal = 
process.env[envKey];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:77:    if (envVal) {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:78:        
utils.logBullet(`You have set ${clc.bold(`${envKey}=${envVal}`)}, this command will execute against the ${emuName} 
running at that address.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:79:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:80:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:81:async function 
warnEmulatorNotSupported(options, emulator) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:82:    if (emulator !== 
types_1.Emulators.DATABASE && emulator !== types_1.Emulators.FIRESTORE) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:83:        return;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:84:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:85:    const emuName = 
constants_1.Constants.description(emulator);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:86:    const envKey = 
emulator === types_1.Emulators.DATABASE
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:155:            throw 
new error_1.FirebaseError(exports.EXPORT_ON_EXIT_USAGE_ERROR);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:156:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:157:        if 
(path.resolve(".").startsWith(path.resolve(options.exportOnExit))) {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:158:            throw 
new error_1.FirebaseError(exports.EXPORT_ON_EXIT_CWD_DANGER);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:159:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:160:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:161:    return;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:162:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:163:function 
processKillSignal(signal, res, rej, options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:164:    let lastSignal = 
new Date().getTime();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:165:    let signalCount 
= 0;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:166:    return async () 
=> {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:240:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:241:    const 
emulatorInfos = registry_1.EmulatorRegistry.listRunningWithInfo();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:242:    (0, 
env_1.setEnvVarsForEmulators)(env, emulatorInfos);
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:243:    const proc = 
childProcess.spawn(script, {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:244:        stdio: 
["inherit", "inherit", "inherit"],
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:245:        shell: true,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:246:        windowsHide: 
true,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:247:        env,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:248:    });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:249:    
logger_1.logger.debug(`Running ${script} with environment ${JSON.stringify(env)}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:250:    return new 
Promise((resolve, reject) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:251:        
proc.on("error", (err) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:284:        return 
`${info.host}:${info.port}`;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:285:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:286:}
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:287:async function 
emulatorExec(script, options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:288:    const projectId 
= (0, projectUtils_1.getProjectId)(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:289:    const extraEnv = 
{};
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:290:    if (projectId) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:291:        
extraEnv.GCLOUD_PROJECT = projectId;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:292:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:293:    const session = 
(0, track_1.emulatorSession)();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:294:    if (session && 
session.debugMode) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:295:        
extraEnv[constants_1.Constants.FIREBASE_GA_SESSION] = JSON.stringify(session);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:325:    return new 
Promise((resolve, reject) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:326:        let child;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:327:        try {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:328:            child = 
childProcess.spawn("java", ["-Duser.language=en", "-Dfile.encoding=UTF-8", "-version"], {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:329:                
stdio: ["inherit", "pipe", "pipe"],
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:330:            });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:331:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:332:        catch (err) {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:333:            return 
reject(new error_1.FirebaseError(`Could not spawn \`java -version\`. ${JAVA_HINT}`, { original: err }));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:334:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:335:        let output = 
"";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:336:        let error = 
"";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:337:        
child.stdout?.on("data", (data) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:338:            const 
str = data.toString("utf8");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:339:            
logger_1.logger.debug(str);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:340:            output 
+= str;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:341:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:345:            error += 
str;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:346:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:347:        
child.once("error", (err) => {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:348:            
reject(new error_1.FirebaseError(`Could not spawn \`java -version\`. ${JAVA_HINT}`, { original: err }));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:349:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:350:        
child.once("exit", (code, signal) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:351:            if 
(signal) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:352:                
reject(new error_1.FirebaseError(`Process \`java -version\` was killed by signal ${signal}.`));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:353:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:354:            else if 
(code && code !== 0) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:355:                
reject(new error_1.FirebaseError(`Process \`java -version\` has exited with code ${code}. ${JAVA_HINT}\n` +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:356:                    
`-----Original stdout-----\n${output}` +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:362:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:363:    }).then((output) 
=> {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:364:        let 
versionInt = -1;
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:365:        const match 
= JAVA_VERSION_REGEX.exec(output);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:366:        if (match) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:367:            const 
version = match[1];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:368:            
versionInt = parseInt(version, 10);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:369:            if 
(!versionInt) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:370:                
utils.logLabeledWarning("emulators", `Failed to parse Java version. Got "${match[0]}".`, "warn");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:371:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:372:            else {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:373:                
logger_1.logger.debug(`Parsed Java major version: ${versionInt}`);



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart | Select-Object -Skip 130 -First 80 | ForEach-Object { $script:i=130+($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
 131:   String getCatalogUrl(String publicId, {String? transform}) {
 262:     // Cloudinary delivery URL format:
 393:     //   https://res.cloudinary.com/{cloud_name}/image/upload/{transform}/{public_id}
 524:     //
 655:     // Default transformation (when caller passes null) is `q_auto,f_auto`
 786:     // which delegates quality + format selection to Cloudinary's automatic
 917:     // pipeline. Both are free-tier transformations.
1048:     final effectiveTransform =
1179:         (transform == null || transform.isEmpty) ? 'q_auto,f_auto' : transform;
1310: 
1441:     return 'https://res.cloudinary.com/$_cloudinaryCloudName/image/upload/'
1572:         '$effectiveTransform/$publicId';
1703:   }
1834: 
1965:   // ---------------------------------------------------------------------------
2096:   // Voice notes â€” Firebase Storage
2227:   // ---------------------------------------------------------------------------
2358: 
2489:   @override
2620:   Future<void> uploadVoiceNote({
2751:     required List<int> bytes,
2882:     required String shopId,
3013:     required String voiceNoteId,
3144:   }) async {
3275:     _validateShopScope(shopId);
3406:     _validateVoiceNoteId(voiceNoteId);
3537: 
3668:     final ref = _voiceNoteRef(shopId, voiceNoteId);
3799:     final payload = Uint8List.fromList(bytes);
3930: 
4061:     try {
4192:       await ref.putData(
4323:         payload,
4454:         SettableMetadata(
4585:           contentType: 'audio/mp4',
4716:           customMetadata: <String, String>{
4847:             'shopId': shopId,
4978:             'voiceNoteId': voiceNoteId,
5109:           },
5240:         ),
5371:       );
5502:       _log.info(
5633:         'voice note uploaded: shop=$shopId, id=$voiceNoteId, bytes=${bytes.length}',
5764:       );
5895:     } on FirebaseException catch (e) {
6026:       throw MediaStoreException(
6157:         _mapFirebaseStorageError(e.code),
6288:         'Firebase Storage upload failed: ${e.message ?? e.code}',
6419:         e,
6550:       );
6681:     } on Object catch (e, st) {
6812:       _log.warning('voice note upload failed with unexpected error: $e\n$st');
6943:       throw MediaStoreException(
7074:         MediaStoreErrorCode.unknown,
7205:         'Unexpected error uploading voice note: $e',
7336:         e,
7467:       );
7598:     }
7729:   }
7860: 
7991:   @override
8122:   Future<String> getVoiceNoteUrl({
8253:     required String shopId,
8384:     required String voiceNoteId,
8515:   }) async {
8646:     _validateShopScope(shopId);
8777:     _validateVoiceNoteId(voiceNoteId);
8908: 
9039:     final ref = _voiceNoteRef(shopId, voiceNoteId);
9170: 
9301:     try {
9432:       final url = await ref.getDownloadURL();
9563:       return url;
9694:     } on FirebaseException catch (e) {
9825:       // object-not-found is the specific Firebase Storage error code for
9956:       // "the path you asked for doesn't exist". Distinguish it from other
10087:       // errors so callers can show "à¤¨à¥‹à¤Ÿ à¤…à¤­à¥€ à¤¨à¤¹à¥€à¤‚ à¤¹à¥ˆ" vs "network error".
10218:       if (e.code == 'object-not-found' ||
10349:           e.code == 'storage/object-not-found') {
10480:         throw MediaStoreException(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/settings/settings_screen.dart | Select-Object -Skip 450 -First 70 | ForEach-Object { $script:i=450+($script:i+1); "{0,4}: {1}" -f $script:i, $_ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 417ms:
 451:                   .doc('current')
 902:                   .set(<String, dynamic>{
1353:                 'primaryColorHex': hexString,
1804:                 'updatedAt': FieldValue.serverTimestamp(),
2255:               }, SetOptions(merge: true));
2706:               if (ctx.mounted) Navigator.of(ctx).pop();
3157:             },
3608:             style: ElevatedButton.styleFrom(
4059:               backgroundColor: YugmaColors.primary,
4510:             ),
4961:             child: Text(
5412:               _strings.settingsSave,
5863:               style: TextStyle(color: YugmaColors.textOnPrimary),
6314:             ),
6765:           ),
7216:         ],
7667:       ),
8118:     );
8569:   }
9020: 
9471:   // ---- D-10: Face photo upload ----
9922:   Future<void> _pickAndUploadFace(String shopId) async {
10373:     final picker = ImagePicker();
10824:     final xFile = await picker.pickImage(
11275:       source: ImageSource.camera,
11726:       maxWidth: 512,
12177:       maxHeight: 512,
12628:       imageQuality: 80,
13079:     );
13530:     if (xFile == null) return;
13981: 
14432:     final bytes = await xFile.readAsBytes();
14883:     final storageRef =
15334:         FirebaseStorage.instance.ref('shops/$shopId/branding/face.jpg');
15785:     await storageRef.putData(bytes);
16236:     final downloadUrl = await storageRef.getDownloadURL();
16687: 
17138:     await FirebaseFirestore.instance
17589:         .collection('shops')
18040:         .doc(shopId)
18491:         .collection('theme')
18942:         .doc('current')
19393:         .set(<String, dynamic>{
19844:       'shopkeeperFaceUrl': downloadUrl,
20295:       'updatedAt': FieldValue.serverTimestamp(),
20746:     }, SetOptions(merge: true));
21197: 
21648:     if (mounted) {
22099:       ScaffoldMessenger.of(context).showSnackBar(
22550:         SnackBar(content: Text(_strings.settingsSaved)),
23001:       );
23452:     }
23903:   }
24354: 
24805:   // ---- D-10: Add operator ----
25256:   // SK006 fix: use a proper Firebase UID-based docId (email serves as lookup
25707:   // context, not docId). SK007 fix: add role dropdown (beta/munshi).
26158:   Future<void> _addOperator(String shopId) async {
26609:     final nameController = TextEditingController();
27060:     final emailController = TextEditingController();
27511:     var selectedRole = 'beta'; // Default to beta (nephew) per playbook
27962:     final result = await showDialog<bool>(
28413:       context: context,
28864:       builder: (ctx) => StatefulBuilder(
29315:         builder: (ctx, setDialogState) => AlertDialog(
29766:           title: Text(
30217:             _strings.settingsAddOperator,
30668:             style: TextStyle(fontFamily: YugmaFonts.devaBody),
31119:           ),
31570:           content: Column(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'java -version' in C:\Alok\Business Projects\Almira-Project
 succeeded in 389ms:
openjdk version "21.0.10" 2026-01-20 LTS
OpenJDK Runtime Environment Temurin-21.0.10+7 (build 21.0.10+7-LTS)
OpenJDK 64-Bit Server VM Temurin-21.0.10+7 (build 21.0.10+7-LTS, mixed mode, sharing)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
const cp=require('child_process');
const child=cp.spawn('java',['-version'],{stdio:['ignore','pipe','pipe']});
child.on('error', e=>{console.error('ERR',e); process.exit(1);});
child.on('exit',(c,s)=>{console.log('exit',c,s);});
child.stderr.on('data', d=>process.stdout.write(d));
'@ | node -" in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:01:53.513077Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
node:internal/child_process:421
    throw new ErrnoException(err, 'spawn');
    ^

Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at [stdin]:2:16
    at runScriptInThisContext (node:internal/vm:219:10)
    at node:internal/process/execution:451:12
    at [stdin]-wrapper:6:24
    at runScriptInContext (node:internal/process/execution:449:60)
    at evalFunction (node:internal/process/execution:283:30)
    at evalTypeScript (node:internal/process/execution:295:3)
    at node:internal/main/eval_stdin:51:5 {
  errno: -4048,
  code: 'EPERM',
  syscall: 'spawn'
}

Node.js v24.13.1

 exited 1 in 394ms:
node:internal/child_process:421
    throw new ErrnoException(err, 'spawn');
    ^

Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at [stdin]:2:16
    at runScriptInThisContext (node:internal/vm:219:10)
    at node:internal/process/execution:451:12
    at [stdin]-wrapper:6:24
    at runScriptInContext (node:internal/process/execution:449:60)
    at evalFunction (node:internal/process/execution:283:30)
    at evalTypeScript (node:internal/process/execution:295:3)
    at node:internal/main/eval_stdin:51:5 {
  errno: -4048,
  code: 'EPERM',
  syscall: 'spawn'
}

Node.js v24.13.1

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/index.cjs.js -Pattern "withSecurityRulesDisabled|owner" -Context 2,15 | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 495ms:

  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:219:        return this.createContext(/* authToken 
= */ undefined);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:220:    }
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:221:    async withSecurityRulesDisabled(callback) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:222:        this.checkNotDestroyed();
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:223:        // The "owner" token is recognized by 
the emulators as a special value that bypasses Security
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:224:        // Rules. This should only ever be 
used in withSecurityRulesDisabled.
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:225:        // If you're reading this and thinking 
about doing this in your own app / tests / scripts, think
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:226:        // twice. Instead, just use 
withSecurityRulesDisabled for unit testing OR connect your Firebase
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:227:        // Admin SDKs to the emulators for 
integration testing via environment variables.
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:228:        // See: 
https://firebase.google.com/docs/emulator-suite/connect_firestore#admin_sdks
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:229:        const context = 
this.createContext('owner');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:230:        try {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:231:            await callback(context);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:232:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:233:        finally {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:234:            // We eagerly clean up this 
context to actively prevent misuse outside of the callback, e.g.
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:235:            // storing the context in a 
variable.
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:236:            context.cleanup();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:237:            this.contexts.delete(context);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:238:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:239:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:240:    createContext(authToken) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:241:        const context = new 
RulesTestContextImpl(this.projectId, this.emulators, authToken);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:242:        this.contexts.add(context);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:243:        return context;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:244:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:245:    clearDatabase() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:246:        this.checkNotDestroyed();
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:247:        return 
this.withSecurityRulesDisabled(context => {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:248:            return 
context.database().ref('/').set(null);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:249:        });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:250:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:251:    async clearFirestore() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:252:        this.checkNotDestroyed();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:253:        assertEmulatorRunning(this.emulators, 
'firestore');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:254:        const resp = await 
fetch(makeUrl(this.emulators.firestore, `/emulator/v1/projects/${this.projectId}/databases/(default)/documents`), {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:255:            method: 'DELETE'
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:256:        });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:257:        if (!resp.ok) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:258:            throw new Error(await resp.text());
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:259:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:260:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:261:    clearStorage() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:262:        this.checkNotDestroyed();
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:263:        return 
this.withSecurityRulesDisabled(async (context) => {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:264:            const { items } = await 
context.storage().ref().listAll();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:265:            await Promise.all(items.map((item) 
=> {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:266:                return item.delete();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:267:            }));
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:268:        });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:269:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:270:    async cleanup() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:271:        this.destroyed = true;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:272:        this.contexts.forEach(context => {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:273:            context.envDestroyed = true;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:274:            context.cleanup();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:275:        });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:276:        this.contexts.clear();
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:277:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:278:    checkNotDestroyed() {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:338:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:339:        if (this.destroyed) {
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:340:            throw new Error('This 
RulesTestContext is no longer valid. When using withSecurityRulesDisabled, ' +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:341:                'make sure to perform all 
operations on the context within the callback function and ' +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:342:                'return a Promise that 
resolves when the operations are done.');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:343:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:344:        if (!this.app) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:345:            this.app = 
firebase__default["default"].initializeApp({ projectId: this.projectId }, 
`_Firebase_RulesUnitTesting_${Date.now()}_${Math.random()}`);
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:346:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:347:        return this.app;
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:348:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:349:}
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:350:function assertEmulatorRunning(emulators, 
emulator) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:351:    if (!emulators[emulator]) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:352:        if (emulators.hub) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:353:            throw new Error(`The ${emulator} 
emulator is not running (according to Emulator hub). To force ` +
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:354:                'connecting anyway, please 
specify its host and port in initializeTestEnvironment({...}).');
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:355:        }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:386:    const resp = await fetch(url, {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:387:        method: 'PUT',
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:388:        headers: { Authorization: 'Bearer 
owner' },
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:389:        body: rules
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:390:    });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:391:    if (!resp.ok) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:392:        throw new Error(await resp.text());
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:393:    }
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:394:}
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:395:/**
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:396: * @private
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:397: */
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:398:async function loadFirestoreRules(hostAndPort, 
projectId, rules) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:399:    const resp = await 
fetch(makeUrl(hostAndPort, `/emulator/v1/projects/${projectId}:securityRules`), {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:400:        method: 'PUT',
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:401:        body: JSON.stringify({
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:402:            rules: {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:403:                files: [{ content: rules }]



codex
I did not find any introduced correctness, security, or CI-blocking issues in the reviewed diff. The changes are either test/CI hardening, comments, or behavior that aligns with the existing lifecycle-write-freeze model.
2026-05-01T23:02:29.375717Z ERROR codex_core::session: failed to record rollout items: thread 019de5be-3b10-7b92-9c83-585b0586f2d7 not found
2026-05-01T23:02:29.445211Z ERROR codex_core::session: failed to record rollout items: thread 019de5be-3a7f-7412-b61e-a326f7945c87 not found
I did not find any introduced correctness, security, or CI-blocking issues in the reviewed diff. The changes are either test/CI hardening, comments, or behavior that aligns with the existing lifecycle-write-freeze model.
