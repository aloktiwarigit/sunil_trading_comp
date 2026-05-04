OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5b5-d32d-7b70-a886-93f11a8e58d0
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 6bc87edc82c483a44c724d344b5e6a67cf761fb5 --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 388ms:
 .github/workflows/ci-cross-tenant-test.yml         |  33 ++--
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
 11 files changed, 279 insertions(+), 28 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 6bc87edc82c483a44c724d344b5e6a67cf761fb5 -- .github/workflows/ci-cross-tenant-test.yml functions/src/lib/hmac_join_token.ts functions/src/provision_new_shop.ts functions/test/hmac_join_token.test.ts functions/test/join_decision_circle.test.ts storage.rules tools/jest.config.js tools/src/cross_tenant_storage.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 363ms:
diff --git a/.github/workflows/ci-cross-tenant-test.yml b/.github/workflows/ci-cross-tenant-test.yml
index 557bf6a..e8e0524 100644
--- a/.github/workflows/ci-cross-tenant-test.yml
+++ b/.github/workflows/ci-cross-tenant-test.yml
@@ -71,30 +71,39 @@ jobs:
         working-directory: tools
         run: npm run build
 
-      - name: Start Firestore emulator
+      - name: Start Firebase emulators (firestore + storage)
         run: |
           firebase emulators:start \
-            --only firestore \
+            --only firestore,storage \
             --project yugma-dukaan-rules-test &
-          # Wait for Firestore emulator to become ready (up to 120s).
-          # First run downloads the emulator JAR (~30s), so we need more time.
+          # Wait for BOTH emulators to become ready (up to 180s).
+          # First run downloads each emulator JAR (~30s each), so we need
+          # more time than a single-emulator boot. cross_tenant_storage.test.ts
+          # (Phase 1) needs Storage at 9199 in addition to Firestore at 8080.
           # The @firebase/rules-unit-testing library handles auth simulation
           # internally — no separate auth emulator required.
-          ready=0
-          for i in $(seq 1 120); do
-            if curl -sf http://127.0.0.1:8080 > /dev/null 2>&1; then
+          firestore_ready=0
+          storage_ready=0
+          for i in $(seq 1 180); do
+            if [ "$firestore_ready" -ne 1 ] && curl -sf http://127.0.0.1:8080 > /dev/null 2>&1; then
               echo "Firestore emulator ready (after ${i}s)"
-              ready=1
+              firestore_ready=1
+            fi
+            if [ "$storage_ready" -ne 1 ] && curl -sf http://127.0.0.1:9199 > /dev/null 2>&1; then
+              echo "Storage emulator ready (after ${i}s)"
+              storage_ready=1
+            fi
+            if [ "$firestore_ready" -eq 1 ] && [ "$storage_ready" -eq 1 ]; then
               break
             fi
-            echo "Waiting for Firestore emulator... ($i)"
+            echo "Waiting for emulators... firestore=$firestore_ready storage=$storage_ready ($i)"
             sleep 1
           done
-          if [ "$ready" -ne 1 ]; then
-            echo "::error::Firestore emulator failed to start within 120s"
+          if [ "$firestore_ready" -ne 1 ] || [ "$storage_ready" -ne 1 ]; then
+            echo "::error::Emulators failed to start within 180s (firestore=$firestore_ready storage=$storage_ready)"
             exit 1
           fi
-          echo "Firestore emulator is up"
+          echo "Both Firestore and Storage emulators are up"
 
       - name: Run TS rules test
         working-directory: tools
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 6bc87edc82c483a44c724d344b5e6a67cf761fb5 -- apps/dukaan_customer_app/lib/features/chat/shopkeeper_chat_screen.dart .remember/remember.md' in C:\Alok\Business Projects\Almira-Project
 succeeded in 343ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 6bc87edc82c483a44c724d344b5e6a67cf761fb5 --name-only' in C:\Alok\Business Projects\Almira-Project
 succeeded in 379ms:
.github/workflows/ci-cross-tenant-test.yml
.remember/remember.md
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
functions/src/lib/hmac_join_token.ts
functions/src/provision_new_shop.ts
functions/test/hmac_join_token.test.ts
functions/test/join_decision_circle.test.ts
snap_now2.png
storage.rules
tools/jest.config.js
tools/src/cross_tenant_storage.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 6bc87edc82c483a44c724d344b5e6a67cf761fb5 -- apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 351ms:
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Raw storage.rules; Write-Output '--- firestore rules excerpt ---'; Get-Content -Raw firestore.rules | Select-String -Pattern 'match /shops|allow read|shopLifecycle|isShop' -Context 3,3" in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
rules_version = '2';

// =============================================================================
// Yugma Dukaan â€” Cloud Storage Rules
// Per-shop scoping â€” every path must start with /shops/{shopId}/
// =============================================================================

service firebase.storage {
  match /b/{bucket}/o {

    // ---------- Helper functions ----------

    function isSignedIn() {
      return request.auth != null;
    }

    function isShopMember(shopId) {
      return isSignedIn()
        && request.auth.token.shopId == shopId;
    }

    function isShopOperator(shopId) {
      return isShopMember(shopId)
        && request.auth.token.keys().hasAny(['role'])
        && (request.auth.token.role == 'bhaiya'
            || request.auth.token.role == 'beta'
            || request.auth.token.role == 'munshi');
    }

    function isReasonableSize() {
      return request.resource.size < 10 * 1024 * 1024; // 10 MB
    }

    function isImage() {
      return request.resource.contentType.matches('image/.*');
    }

    function isAudio() {
      return request.resource.contentType.matches('audio/.*');
    }

    // Mirrors the Firestore helper â€” freezes Storage writes when the shop is
    // not active (deactivating / purge_scheduled / purged).
    function shopIsWritable(shopId) {
      return firestore.get(/databases/(default)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
    }

    // ---------- Catch-all default deny ----------

    match /{allPaths=**} {
      allow read, write: if false;
    }

    // ---------- Voice notes (per SAD Â§11 ADR-006) ----------
    // Path: /shops/{shopId}/voice_notes/{noteId}.aac

    match /shops/{shopId}/voice_notes/{noteId} {
      allow read: if isShopMember(shopId);
      allow write: if isShopOperator(shopId)
                   && isReasonableSize()
                   && isAudio()
                   && shopIsWritable(shopId);
    }

    // ---------- Shop branding (logo, shopkeeper face, hero image) ----------
    // Path: /shops/{shopId}/branding/{filename}

    match /shops/{shopId}/branding/{filename} {
      allow read: if true; // public â€” used by marketing site at build time
      allow write: if isShopOperator(shopId)
                   && isReasonableSize()
                   && isImage()
                   && shopIsWritable(shopId);
    }

    // Catalog images go to Cloudinary, NOT Firebase Storage â€” see ADR-006
  }
}

--- firestore rules excerpt ---

> rules_version = '2';

// =============================================================================
// Yugma Dukaan â€” Firestore Security Rules
// Per-shop scoping enforced on every read and write.
// Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
// against this file on every PR â€” see ADR-012, R9.
//
// Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
// Per-collection rules expand as Sprints 2â€“6 ship the corresponding stories.
// =============================================================================

service cloud.firestore {
  match /databases/{database}/documents {

    // -------------------------------------------------------------------------
    // Helper functions
    // -------------------------------------------------------------------------

    function isSignedIn() {
      return request.auth != null;
    }

    function isAnonymous() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
    }

    function isPhoneVerified() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
    }

    function isGoogleSignedIn() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
    }

    function callerShopId() {
      return request.auth.token.shopId;
    }

    function callerRole() {
      return request.auth.token.role;
    }

    // True when the caller either has no shopId claim (anonymous pre-OTP) or
    // their claim matches the target shopId. Prevents authenticated users from
    // a different shop writing into this shop's namespace.
    function callerShopMatchesOrUnset(shopId) {
      return callerShopId() == null || callerShopId() == shopId;
    }

    function isShopMember(shopId) {
      return isSignedIn() && callerShopId() == shopId;
    }

    function isShopOperator(shopId) {
      return isShopMember(shopId) && isGoogleSignedIn() &&
        (callerRole() == 'bhaiya'
         || callerRole() == 'beta'
         || callerRole() == 'munshi');
    }

    // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
    // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
    // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
    // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
    // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
    // with the same canonical names.

    function hasShopId(data) {
      return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
    }

    function shopIdMatches(shopId) {
      return hasShopId(request.resource.data)
          && request.resource.data.shopId == shopId;
    }

    // App Check enforcement: callable Cloud Functions enforce it via
    // `enforceAppCheck: true` in their onCall options (functions/src/
    // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
    // Storage, App Check enforcement must be toggled on in the Firebase
    // Console (Project Settings â†’ App Check); the rule layer additionally
    // gates writes via the shopId token claim issued through auth flows.

    // -------------------------------------------------------------------------
    // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
    // -------------------------------------------------------------------------
    // Freezes ALL client writes as soon as shopLifecycle leaves "active".
    // Reads continue so customers/operators can access their data during the
    // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
    // mutations while the shop is not active, including scoped deletion at
    // retention expiry. Every allow create/update/delete below AND-gates on
    // this helper per the non-optional I6.4 acceptance criterion.

    function shopIsWritable(shopId) {
      return exists(/databases/$(database)/documents/shops/$(shopId))
          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
    }

    // -------------------------------------------------------------------------
    // Role helpers (Phase 6 addition â€” aligned with SAD Â§6 naming)
    // -------------------------------------------------------------------------

    function isOperatorOf(shopId) {
      return isShopOperator(shopId);
    }

    function isCustomerOf(shopId) {
      return isShopMember(shopId)
          && (isAnonymous() || isPhoneVerified());
    }

    // Yugma Labs platform admin â€” issued only via Admin SDK to Yugma engineers.
    // Never issued to shop-level operators (bhaiya/beta/munshi).
    // Required for cross-shop audit reads at /system/*.
    function isYugmaAdmin() {
      return isSignedIn() && request.auth.token.yugmaAdmin == true;
    }

    // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule
    // actually needs to distinguish bhaiya from other operator roles
    // (currently isShopOperator covers all 3 roles uniformly). Add in
    // Sprint 3+ when S4.19 shop deactivation introduces bhaiya-only access.

    // -------------------------------------------------------------------------
    // Forbidden vocabulary on Udhaar Ledger (ADR-010, RBI-defensive)
    // -------------------------------------------------------------------------

    function hasForbiddenUdhaarFields(data) {
      return data.keys().hasAny([
        'interest',
        'interestRate',
        'overdueFee',
        'dueDate',
        'lendingTerms',
        'borrowerObligation',
        'defaultStatus',
        'collectionAttempt'
      ]);
    }

    // -------------------------------------------------------------------------
    // Catch-all default deny (REQUIRED â€” every collection must be explicit)
    // -------------------------------------------------------------------------

    match /{document=**} {
      allow read, write: if false;
    }

    // -------------------------------------------------------------------------
    // /shops/{shopId} â€” Shop document
    // Read: any signed-in user (including anonymous customers).
    // Anonymous users don't have shopId custom claims, but they need read
    // access for onboarding (B1.1) and browsing (B1.4/B1.5).
    // -------------------------------------------------------------------------

    match /shops/{shopId} {
      allow read: if isSignedIn();
      allow create: if false; // shops are created server-side via admin SDK
      allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
      allow delete: if false;

      // ---------------------------------------------------------------------
      // /shops/{shopId}/theme/{docId} â€” ShopThemeTokens current doc
      // Read by customer app at onboarding, written by shopkeeper settings.
      // ---------------------------------------------------------------------

      match /theme/{themeDocId} {
        allow read: if isSignedIn();
        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/featureFlags/{flagId} â€” Remote Config mirror
      // ---------------------------------------------------------------------

      match /featureFlags/{flagId} {
        allow read: if isSignedIn();
        allow write: if false; // managed via Remote Config console only
      }

      // ---------------------------------------------------------------------
      // Sub-collections expand in Sprints 2â€“6 as stories ship:
      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
      //
      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
      // shared models repos target these four sub-collections:
      //   inventory/, operators/, voiceNotes/, curatedShortlists/
      // Each needs an explicit match clause â€” otherwise they fall through
      // to the catch-all `allow read, write: if false` at line 122-124 and
      // every repo call fails with permission-denied at runtime. Baseline
      // rules below honor the documented access model; per-story stories
      // (B1.4, B1.5, B1.6, B1.12, S4.1, S4.3, S4.4, S4.5) may refine.
      // ---------------------------------------------------------------------

      // ---------------------------------------------------------------------
      // /shops/{shopId}/operators/{uid} â€” per PRD S4.1 + S4.2.
      // Phase 1.9 add.
      // ---------------------------------------------------------------------
      // Read: any signed-in operator of the shop (they may need to see
      //       other operators' roles for the S4.12 Settings list).
      // Create/update/delete: bhaiya-only (PRD S4.2 AC + SAD Â§5 permissions).
      // The `signupNewOperator` Cloud Function bypasses rules via admin SDK
      // for the very first operator (PRD PQ-C locked answer).

      match /operators/{operatorUid} {
        allow read: if isShopOperator(shopId);
        allow create, update: if isShopOperator(shopId)
                              && callerRole() == 'bhaiya'
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);
        // Self-delete forbidden â€” enforces the "can't remove yourself as
        // bhaiya" posture in SAD Â§6 rule table. Bhaiya can delete OTHER
        // operators but not their own doc.
        allow delete: if isShopOperator(shopId)
                      && callerRole() == 'bhaiya'
                      && request.auth.uid != operatorUid
                      && shopIsWritable(shopId);
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/inventory/{skuId} â€” per PRD B1.4/B1.5/S4.3/S4.4/S4.5.
      // Phase 1.9 add.
      // ---------------------------------------------------------------------
      // Read: public to any shop member (customer + operator) â€” SKUs are
      //       the catalog and must be visible to the customer app without
      //       extra auth gates.
      // Write: operator-only. B1.5 AC #7 notes `negotiableDownTo` is
      //       operator-only â€” the rule permits the field (the model has
      //       it) but customer reads never surface it in UI because the
      //       customer_app layer filters at render time.

      match /inventory/{skuId} {
        allow read: if isSignedIn();
        allow create, update: if isShopOperator(shopId)
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);
        // Soft-delete only per PRD PQ-D â€” `isActive: false` via update.
        // Hard-delete forbidden in v1.
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/voiceNotes/{voiceNoteId} â€” per PRD B1.6/B1.7/B1.8/B1.10.
      // Phase 1.9 add.
      // ---------------------------------------------------------------------
      // Read: public to any shop member â€” customers hear voice notes
      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
      //       B1.10 away banner. The audio file itself is in Cloud Storage
      //       and is governed by storage.rules (Sprint 3+ delta).
      // Write: operator-only. Only bhaiya + beta record voice notes per
      //       VoiceNoteAuthorRole enum. Munshi cannot.

      match /voiceNotes/{voiceNoteId} {
        allow read: if isSignedIn();
        allow create, update: if isShopOperator(shopId)
                              && callerRole() != 'munshi'
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);
        // Voice notes are append-only per SAD Â§5 â€” no delete path.
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
      // Phase 1.9 add.
      // ---------------------------------------------------------------------
      // Read: public to any shop member â€” customers browse shortlists on
      //       B1.4.
      // Write: operator-only (bhaiya + beta can curate; munshi cannot).
      //       Finite cap of 6 per UX Spec Â§4.3 is enforced in the Dart
      //       CuratedShortlistRepo, not here â€” the rule layer doesn't know
      //       about the SKU count invariant (would require a list-length
      //       check on `request.resource.data.skuIdsInOrder` which is
      //       possible but adds rule complexity). Defense-in-depth via
      //       repo + security rule would require a future `hasAtMost(6)`
      //       helper; queued as Phase 2+ refinement.

      match /curatedShortlists/{shortlistId} {
        allow read: if isSignedIn();
        allow create, update: if isShopOperator(shopId)
                              && callerRole() != 'munshi'
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);
        // Soft-delete via `isActive: false` update â€” hard delete forbidden.
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/cost_attribution/{month} â€” WS6.3 MediaSpendTile source
      // Written daily by aggregateCostAttribution Cloud Function (admin SDK).
      // Read: operator only â€” cost data is internal to the shop.
      // Write: Cloud Function only (admin SDK bypasses rules).
      // ---------------------------------------------------------------------

      match /cost_attribution/{month} {
        allow read: if isShopOperator(shopId);
        allow write: if false;
      }

      // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
      // can assert the forbidden-field guard works from day one. Writes
      // freeze automatically when shopLifecycle != 'active' per ADR-013.
      match /udhaarLedger/{ledgerId} {
        // Read: operator sees all; customer sees only own ledgers.
        allow read: if isSignedIn()
                    && (isShopOperator(shopId)
                        || resource.data.customerId == request.auth.uid);
        allow create: if isShopOperator(shopId)
                      && shopIdMatches(shopId)
                      && !hasForbiddenUdhaarFields(request.resource.data)
                      && shopIsWritable(shopId);
        // Update: operator only + forbidden vocabulary + RBI reminder caps.
        // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
        // reminderCadenceDays must be 7â€“30 per PRD S4.10 AC #9.
        // DI005 fix: guard checks with field existence to avoid null comparison
        // failures on ledgers created without these optional fields.
        allow update: if isShopOperator(shopId)
                      && shopIdMatches(shopId)
                      && !hasForbiddenUdhaarFields(request.resource.data)
                      && shopIsWritable(shopId)
                      && (!('reminderCountLifetime' in request.resource.data)
                          || request.resource.data.reminderCountLifetime <= 3)
                      && (!('reminderCadenceDays' in request.resource.data)
                          || (request.resource.data.reminderCadenceDays >= 7
                              && request.resource.data.reminderCadenceDays <= 30));
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // v1.0.4 patch â€” feedback sub-collection (SAD Â§6 + S4.17 NPS + burnout)
      // ---------------------------------------------------------------------
      // Customers create their own customer_nps / customer_csat documents.
      // Operators create their own shopkeeper_burnout_self_report /
      // shopkeeper_usage_sample documents. All feedback is immutable after
      // create â€” no update, no delete. Reads: operators see everything in
      // their shop; customers see only their own submissions.

      match /feedback/{feedbackId} {
        allow read: if isSignedIn()
                    && (isShopOperator(shopId)
                        || (resource.data.authorUid == request.auth.uid
                            && resource.data.authorRole == 'customer'));
        // Uses shopIdMatches() helper for consistency with udhaarLedger
        // rule. Sprint 2.3 cleanup per code review finding Agent A ðŸŸ¡ #1.
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && request.resource.data.authorUid == request.auth.uid
                      && shopIsWritable(shopId)
                      && (
                           (request.resource.data.type in ['customer_nps', 'customer_csat']
                            && isCustomerOf(shopId))
                           ||
                           (request.resource.data.type in ['shopkeeper_burnout_self_report', 'shopkeeper_usage_sample']
                            && isOperatorOf(shopId))
                         );
        allow update, delete: if false;
      }

      // =====================================================================
      // Sprint A â€” 5 missing collection rules (per deep architecture review)
      // Without these, all Project, Chat, Customer, Memory, and Decision
      // Circle writes fall through to the catch-all deny and fail with
      // permission-denied at runtime.
      // =====================================================================

      // ---------------------------------------------------------------------
      // State-machine helper for Project transitions (SAD Â§9 + PRD C3.x)
      // ---------------------------------------------------------------------

      function isValidProjectStateTransition(fromState, toState) {
        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled', 
'draft'])
            || (fromState == 'paid' && toState in ['delivering', 'closed'])
            || (fromState == 'delivering' && toState in ['closed'])
            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/projects/{projectId} â€” per PRD C3.1â€“C3.12, SAD Â§9
      // Core commerce collection: project lifecycle from draft to closed.
      // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
      // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
      // classes + CI import audit. At the rule layer we enforce:
      //   1. Identity: who is writing (customer vs operator)
      //   2. State machine: which transitions are valid for each role
      //   3. shopId scoping + lifecycle freeze
      // ---------------------------------------------------------------------

      match /projects/{projectId} {
        // Read: customer sees only own projects; operator sees all.
        // BE002 fix: restrict customer reads to their own projects to
        // prevent PII leakage (phone, VPA, name) of other customers.
        allow read: if isSignedIn()
                    && (resource.data.customerUid == request.auth.uid
                        || isShopOperator(shopId));

        // Create: customer creates draft. Anonymous or phone-verified.
        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
        // authenticated users from another shop are blocked.
        // shopIsWritable intentionally omitted to avoid an extra read that
        // can fail for anonymous users who lack the shopId claim.
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && callerShopMatchesOrUnset(shopId)
                      && request.resource.data.customerUid == request.auth.uid
                      && request.resource.data.state == 'draft';

        // Update: partitioned by identity + state machine + field restriction.
        // SEC004 fix: customer updates are now field-restricted via
        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
        // typed-patch classes. Without this, a malicious client could set
        // totalAmount: 0 via the Firebase REST API.
        //
        // Â§15.1.B Triple Zero invariant â€” the close-state predicate.
        // Whenever a project transitions into (or remains in) `closed`,
        // amountReceivedByShop MUST equal totalAmount. The Dart typed
        // patches enforce this client-side; this rule blocks REST clients
        // that bypass them. Earlier states (draft, negotiating) are
        // allowed to have the values diverge transiently.
        // Â§15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
        // Whenever a project transitions into (or remains in) `paid` or
        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
        // typed patches enforce this client-side; this rule blocks REST
        // clients that bypass them. Earlier states (draft, negotiating,
        // committed, awaiting_verification) are allowed to have the values
        // diverge transiently.
        allow update: if isSignedIn()
                      && shopIsWritable(shopId)
                      && (
                        !(request.resource.data.state in ['paid', 'closed'])
                        || request.resource.data.amountReceivedByShop
                             == request.resource.data.totalAmount
                      )
                      && (
                        // --- Customer updates ---
                        // Customer can update ONLY customer-partition fields.
                        // Field allowlist enforces the partition discipline at
                        // the security-rule layer, not just the Dart layer.
                        (resource.data.customerUid == request.auth.uid
                         && (
                           // Customer same-state writes â€” three sub-branches.
                           (request.resource.data.state == resource.data.state
                            && (
                              // (a) General metadata: allowed in any state.
                              //     customerVpa is NOT here â€” it travels with
                              //     the awaiting_verification UPI claim only.
                              request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                'occasion', 'unreadCountForCustomer',
                                'updatedAt', 'customerDisplayName',
                                'customerPhone'
                              ])
                              ||
                              // (b) Draft-only commerce fields: lineItems + totalAmount.
                              (resource.data.state == 'draft'
                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                    'lineItems', 'totalAmount', 'updatedAt'
                                  ]))
                              ||
                              // (c) Phase 3 COD same-state branch: customer
                              //     self-tags COD on a committed project.
                              //     Stays in committed; only paymentMethod
                              //     flips, and only to 'cod'. Mirrors the
                              //     Dart applyCustomerCodPatch surface.
                              (resource.data.state == 'committed'
                               && request.resource.data.paymentMethod == 'cod'
                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                    'paymentMethod', 'updatedAt'
                                  ]))
                            ))
                           ||
                           // State transitions: each target gets its own branch
                           // with a narrow hasOnly allowlist mirroring the
                           // corresponding Dart typed patch. Phase 3: customer
                           // can NEVER write paid, delivering, or closed.

                           // (1) Price acceptance â€” draft|negotiating â†’
                           //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
                           //     which writes state='negotiating' from EITHER
                           //     draft OR negotiating (subsequent re-propose).
                           //     Uses an explicit source-state check rather
                           //     than the global state-machine helper, because
                           //     the helper intentionally does not include
                           //     negotiating â†’ negotiating.
                           (request.resource.data.state == 'negotiating'
                            && resource.data.state in ['draft', 'negotiating']
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'lineItems', 'totalAmount', 'updatedAt'
                               ]))
                           ||
                           // (2) Commit â€” draft|negotiating â†’ committed.
                           //     Mirrors applyCustomerCommitPatch (computes
                           //     totalAmount from server-side line items).
                           //     Excludes lineItems (server-authoritative),
                           //     paymentMethod, customerVpa,
                           //     amountReceivedByShop, paidAt.
                           (request.resource.data.state == 'committed'
                            && isValidProjectStateTransition(
                                 resource.data.state,
                                 request.resource.data.state
                               )
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'totalAmount',
                                 'customerPhone', 'committedAt',
                                 'customerDisplayName', 'updatedAt'
                               ]))
                           ||
                           // (3) UPI / bank-transfer claim â€” committed â†’
                           //     awaiting_verification. Mirrors
                           //     applyCustomerPaymentPatch (UPI) +
                           //     applyCustomerBankTransferPatch.
                           //     paymentMethod must be in {upi,bank_transfer};
                           //     cod has its own same-state branch above.
                           (request.resource.data.state == 'awaiting_verification'
                            && isValidProjectStateTransition(
                                 resource.data.state,
                                 request.resource.data.state
                               )
                            && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'paymentMethod', 'customerVpa', 'updatedAt'
                               ]))
                           ||
                           // (4) Cancel â€” anything reachable â†’ cancelled.
                           //     Mirrors applyCustomerCancelPatch.
                           //     Dart writes only {state: 'cancelled'} + repo
                           //     adds updatedAt. No audit fields today.
                           (request.resource.data.state == 'cancelled'
                            && isValidProjectStateTransition(
                                 resource.data.state,
                                 request.resource.data.state
                               )
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'updatedAt'
                               ]))
                         ))
                        ||
                        // --- Operator updates ---
                        // Allowed fields: ProjectOperatorPatch + revert fields +
                        // transitional last-message-preview fields (Phase 3 CF target).
                        // Identity fields (projectId, customerId, shopId, customerUid) frozen.
                        //
                        // lastMessagePreview / lastMessageAt: written client-side by
                        // shopkeeper_chat_screen.dart after voice-note send until Phase 3
                        // routes this to a Cloud Function.
                        //
                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
                        // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
                        (isShopOperator(shopId)
                         && request.resource.data.shopId == resource.data.shopId
                         && request.resource.data.customerUid == resource.data.customerUid
                         && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
                         && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
                         && (
                           request.resource.data.state == resource.data.state
                           || isValidProjectStateTransition(
                                resource.data.state,
                                request.resource.data.state
                              )
                         )
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              // ProjectOperatorPatch fields
                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
                              'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
                              'customerDisplayName', 'customerPhone', 'customerVpa',
                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
                              'unreadCountForShopkeeper',
                              // ProjectOperatorRevertPatch audit fields
                              'revertedByUid', 'revertReason',
                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
                              'updatedAt',
                              // Phase 3 migration targets: voice-note preview written client-side
                              'lastMessagePreview', 'lastMessageAt'
                            ]))
                      );

        // Customers can delete their own DRAFT projects (removing last item).
        // Non-draft projects are never deleted (audit trail requirement).
        allow delete: if isSignedIn()
                      && resource.data.customerUid == request.auth.uid
                      && resource.data.state == 'draft';
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
      // 1:1 chat per project (threadId == projectId).
      // Metadata doc: participantUids, unread counts, last message preview.
      // ---------------------------------------------------------------------

      match /chatThreads/{threadId} {
        // Read: customer reads their own thread via customerUid match (works for
        // anonymous users who have no shopId claim); operators read all threads
        // in their shop via isShopOperator (which checks the shopId token claim).
        // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
        // able to read shop A's threads before this fix.
        allow read: if isSignedIn()
                    && (resource.data.customerUid == request.auth.uid
                        || isShopOperator(shopId));

        // Create: thread owner must be the caller; cross-shop callers blocked.
        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && shopIsWritable(shopId)
                      && request.resource.data.customerUid == request.auth.uid
                      && callerShopMatchesOrUnset(shopId);

        // Update: participants may update metadata fields only.
        // shopId/customerUid/threadId are ownership fields â€” not in allowlist.
        allow update: if isSignedIn()
                      && shopIsWritable(shopId)
                      && (resource.data.customerUid == request.auth.uid
                          || isShopOperator(shopId))
                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                           'unreadCountForCustomer', 'unreadCountForOperator',
                           'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                         ]);

        allow delete: if false;

        // -----------------------------------------------------------------
        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
        // Messages are immutable after create â€” only readByUids can update.
        // -----------------------------------------------------------------

        match /messages/{messageId} {
          // Read: look up the parent thread's customerUid to allow the thread
          // owner (including anonymous users who have no shopId claim) and
          // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
          allow read: if isSignedIn()
                      && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                          || isShopOperator(shopId));

          // Create: only the thread's customerUid or a shop operator may post.
          // authorUid must match the caller. shopIsWritable prevents writes
          // into deactivated shops. The get() on the parent thread verifies
          // membership without a separate collection lookup.
          allow create: if isSignedIn()
                        && shopIsWritable(shopId)
                        && request.resource.data.authorUid == request.auth.uid
                        && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId));

          // Update: ONLY readByUids (read-tracking). Caller must be the thread
          // owner or a shop operator â€” same membership check as create.
          allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId))
                        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);

          // Messages are immutable â€” never delete.
          allow delete: if false;
        }
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
      // Customer profile doc created during anonymous auth, upgraded on
      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
      // ---------------------------------------------------------------------

      match /customers/{customerId} {
        // Read: self (customer reads own doc) OR operator (for customer info
        // display in project detail, memory, etc.).
        allow read: if isSignedIn()
                    && (request.auth.uid == customerId
                        || isShopOperator(shopId));

        // Create: customer creates own doc during onboarding.
        // CustomerRepo.createAnonymous() is idempotent via transaction.
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && request.resource.data.customerId == request.auth.uid
                      && shopIsWritable(shopId);

        // Update: partitioned into customer-self and operator branches.
        // shopId and customerId are ownership fields â€” immutable after create.
        // isPhoneVerified and previousProjectIds are CF-only fields: they must
        // never be set by clients (Admin SDK from Cloud Functions is the only
        // authorised writer for those fields).
        allow update: if isSignedIn()
                      && shopIsWritable(shopId)
                      && request.resource.data.shopId == resource.data.shopId
                      && request.resource.data.customerId == resource.data.customerId
                      && (
                        // Customer self-update: safe profile fields only
                        (request.auth.uid == customerId
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              'displayName', 'updatedAt'
                            ]))
                        ||
                        // Operator update: display name + timestamp
                        (isShopOperator(shopId)
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              'displayName', 'updatedAt'
                            ]))
                      );

        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/customer_memory/{uid} â€” per PRD B1.11, S4.9
      // Private shopkeeper notes about each customer. NEVER readable by
      // the customer â€” this is the shopkeeper's private relationship context.
      // ---------------------------------------------------------------------

      match /customer_memory/{uid} {
        // Read: operator ONLY. Customer must never see these notes.
        allow read: if isShopOperator(shopId);

        // Write: operator only (bhaiya + beta can write; munshi can read
        // via isShopOperator but the UI role-gates write to bhaiya/beta).
        allow create, update: if isShopOperator(shopId)
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);

        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
      // Optional (feature-flagged). Auto-created on first draft if enabled.
      // Removable without affecting Project (PRD P2.1 design note).
      // ---------------------------------------------------------------------

      match /decision_circles/{dcId} {
        // Read: any member of this shop (shopId token claim must match).
        // DCs are a post-OTP feature; anonymous users (no shopId claim) do
        // not need DC reads. isShopMember covers both phone-verified customers
        // and operators, while blocking cross-tenant reads.
        // WS5.2: replaced bare isSignedIn() â€” any signed-in user of shop B
        // was able to read shop A's decision circles before this fix.
        allow read: if isShopMember(shopId);

        // Create: authenticated users whose shopId claim matches (or is unset
        // for anonymous pre-OTP customers who haven't received a claim yet).
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && shopIsWritable(shopId)
                      && callerShopMatchesOrUnset(shopId);

        // Update: post-OTP shop members only (isShopMember checks claim).
        // shopId/creatorUid/dcId are ownership fields â€” not in allowlist.
        allow update: if isSignedIn()
                      && shopIdMatches(shopId)
                      && shopIsWritable(shopId)
                      && isShopMember(shopId)
                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                           'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
                         ]);

        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
      // Metadata for Golden Hour photo captures. Actual files in Cloudinary.
      // ---------------------------------------------------------------------

      match /golden_hour_photos/{photoId} {
        allow read: if isSignedIn();
        allow create, update: if isShopOperator(shopId)
                              && shopIdMatches(shopId)
                              && shopIsWritable(shopId);
        allow delete: if false;
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/telemetry/{docId} â€” per PRD S4.16
      // Media spend counters, usage metrics. Written by adapter + Cloud Fn.
      // ---------------------------------------------------------------------

      match /telemetry/{docId} {
        allow read: if isShopOperator(shopId);
        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/today_tasks/{taskId} â€” per PRD S4.13
      // Per-operator daily task completion tracking.
      // ---------------------------------------------------------------------

      match /today_tasks/{taskId} {
        allow read: if isShopOperator(shopId);
        allow create, update: if isShopOperator(shopId)
                              && shopIsWritable(shopId);
        allow delete: if false;
      }
    }

    // -------------------------------------------------------------------------
    // /system/{docId} â€” Audit trail and system state (SEC006 fix)
    // Written exclusively by Cloud Functions via Admin SDK.
    // Readable by bhaiya for operational visibility (admin dashboard).
    // -------------------------------------------------------------------------

    match /system/{docId} {
      allow read: if isYugmaAdmin();
      allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).

      match /{subcollection=**} {
        allow read: if isYugmaAdmin();
        allow write: if false;
      }
    }

    // -------------------------------------------------------------------------
    // /operators/{uid} â€” Shopkeeper / son / munshi mapping
    // Created by signupNewOperator Cloud Function only.
    // -------------------------------------------------------------------------

    match /operators/{uid} {
      allow read: if isSignedIn() && request.auth.uid == uid;
      allow write: if false;
    }
  }
}




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Raw tools/package.json; Write-Output '--- lock grep rules-unit-testing ---'; Select-String -Path tools/package-lock.json -Pattern 'rules-unit-testing|firebase\"' -Context 0,2 | Select-Object -First 50" in C:\Alok\Business Projects\Almira-Project
 succeeded in 426ms:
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

--- lock grep rules-unit-testing ---

> tools\package-lock.json:14:        "@firebase/rules-unit-testing": "^4.0.1",
  tools\package-lock.json:15:        "@types/jest": "^29.5.13",
  tools\package-lock.json:16:        "@types/node": "^22.7.4",
> tools\package-lock.json:17:        "firebase": "^11.0.0",
  tools\package-lock.json:18:        "jest": "^29.7.0",
  tools\package-lock.json:19:        "ts-jest": "^29.2.5",
> tools\package-lock.json:1900:    "node_modules/@firebase/rules-unit-testing": {
  tools\package-lock.json:1901:      "version": "4.0.1",
> tools\package-lock.json:1902:      "resolved": 
"https://registry.npmjs.org/@firebase/rules-unit-testing/-/rules-unit-testing-4.0.1.tgz",
  tools\package-lock.json:1903:      "integrity": 
"sha512-Vu8iMLP+dO9hCAqUCitWZQdORyM6CxucilRZtleeTZd5bejZmyOiaBPwYm3NOYG6025ac99CEeA+ETmJRxa9zg==",
  tools\package-lock.json:1904:      "dev": true,
> tools\package-lock.json:1910:        "firebase": "^11.0.0"
  tools\package-lock.json:1911:      }
  tools\package-lock.json:1912:    },
> tools\package-lock.json:3846:    "node_modules/firebase": {
  tools\package-lock.json:3847:      "version": "11.10.0",
  tools\package-lock.json:3848:      "resolved": "https://registry.npmjs.org/firebase/-/firebase-11.10.0.tgz",



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/index.d.ts -Pattern 'clearStorage|interface RulesTestEnvironment|storage' -Context 2,3 | Select-Object -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path tools/node_modules; Get-ChildItem tools/node_modules/@firebase/rules-unit-testing -Force | Select-Object -First 20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
True


    Directory: C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/30/2026   3:30 PM                dist                                                                 
-a----         4/30/2026   3:30 PM           1865 package.json                                                         
-a----         4/30/2026   3:30 PM            406 README.md                                                            



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem tools/node_modules/@firebase/rules-unit-testing/dist -Force; Get-Content tools/node_modules/@firebase/rules-unit-testing/dist/index.d.ts -TotalCount 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 404ms:


    Directory: C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/30/2026   3:30 PM                esm                                                                  
d-----         4/30/2026   3:30 PM                src                                                                  
d-----         4/30/2026   3:30 PM                test                                                                 
-a----         4/30/2026   3:30 PM          23877 index.cjs.js                                                         
-a----         4/30/2026   3:30 PM          42273 index.cjs.js.map                                                     
-a----         4/30/2026   3:30 PM            703 index.d.ts                                                           
-a----         4/30/2026   3:30 PM            328 tsdoc-metadata.json                                                  
/**
 * @license
 * Copyright 2021 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
export * from './src/public_types';
export * from './src/initialize';
export * from './src/util';



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/src/public_types.d.ts -Pattern 'clearStorage|RulesTestEnvironment|storage' -Context 0,5" in C:\Alok\Business Projects\Almira-Project
2026-05-01T22:44:02.118044Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
Select-String : Cannot find path 'C:\Alok\Business 
Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types.d.ts' because it does 
not exist.
At line:2 char:1
+ Select-String -Path tools/node_modules/@firebase/rules-unit-testing/d ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...blic_types.d.ts:String) [Select-String], ItemNotFound 
   Exception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 439ms:
Select-String : Cannot find path 'C:\Alok\Business 
Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types.d.ts' because it does 
not exist.
At line:2 char:1
+ Select-String -Path tools/node_modules/@firebase/rules-unit-testing/d ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...blic_types.d.ts:String) [Select-String], ItemNotFound 
   Exception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem tools/node_modules/@firebase/rules-unit-testing/dist/src -Recurse -Filter *.d.ts | Select-Object FullName; Get-ChildItem tools/node_modules/@firebase/rules-unit-testing/dist/esm/src -Filter *.d.ts | Select-Object Name' in C:\Alok\Business Projects\Almira-Project
 succeeded in 416ms:

FullName                                                                                                               
--------                                                                                                               
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts      
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\util.d.ts            
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\discovery.d.ts  
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\rules.d.ts      
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environm...
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\url.d.ts        
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index...
                                                                                                                       
                                                                                                                       



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/node_modules/@firebase/rules-unit-testing/dist/src/public_types/index.d.ts -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 364ms:
/**
 * @license
 * Copyright 2021 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
import { FirebaseSignInProvider } from '@firebase/util';
import firebase from 'firebase/compat/app';
import 'firebase/compat/database';
import 'firebase/compat/firestore';
import 'firebase/compat/storage';
/**
 * More options for the mock user token to be used for testing, including developer-specified custom
 * claims or optional overrides for Firebase Auth token payloads.
 * @public
 */
export type TokenOptions = {
    /** The token issue time, in seconds since epoch */
    iat?: number;
    /** The token expiry time, normally 'iat' + 3600 */
    exp?: number;
    /** The time the user authenticated, normally 'iat' */
    auth_time?: number;
    /** The sign in provider, only set when the provider is 'anonymous' */
    provider_id?: 'anonymous';
    /** The user's primary email */
    email?: string;
    /** The user's email verification status */
    email_verified?: boolean;
    /** The user's primary phone number */
    phone_number?: string;
    /** The user's display name */
    name?: string;
    /** The user's profile photo URL */
    picture?: string;
    /** Information on all identities linked to this user */
    firebase?: {
        /** The primary sign-in provider */
        sign_in_provider: FirebaseSignInProvider;
        /** A map of providers to the user's list of unique identifiers from each provider */
        identities?: {
            [provider in FirebaseSignInProvider]?: string[];
        };
    };
    /** Set to PROJECT_ID by default. In rare cases, you may want to specify an override. */
    aud?: string;
    /** Set to https://securetoken.google.com/PROJECT_ID by default. In rare cases, you may want to specify an override. */
    iss?: string;
    /** Custom claims set by the developer */
    [claim: string]: unknown;
    /** DO NOT USE. The user ID MUST be specified as the first param in authenticatedContext(uid, options) instead. */
    uid?: never;
    /** DO NOT USE. The user ID MUST be specified as the first param in authenticatedContext(uid, options) instead. */
    sub?: never;
    /** DO NOT USE. The user ID MUST be specified as the first param in authenticatedContext(uid, options) instead. */
    user_id?: never;
};
/**
 * Configuration of the unit testing environment, including emulators.
 * @public
 */
export interface TestEnvironmentConfig {
    /**
     * The project ID of the test environment. Can also be specified via the environment variable GCLOUD_PROJECT.
     *
     * A "demo-*" project ID is strongly recommended, especially for unit testing.
     * See: https://firebase.google.com/docs/emulator-suite/connect_firestore#choose_a_firebase_project
     */
    projectId?: string;
    /**
     * The Firebase Emulator hub. Can also be specified via the environment variable FIREBASE_EMULATOR_HUB.
     * If specified either way, other running emulators can be automatically discovered, and thus do
     * not to be explicity specified.
     */
    hub?: HostAndPort;
    /**
     * The Database emulator. Its host and port can also be discovered automatically through the hub
     * (see field "hub") or specified via the environment variable FIREBASE_DATABASE_EMULATOR_HOST.
     */
    database?: EmulatorConfig;
    /**
     * The Firestore emulator. Its host and port can also be discovered automatically through the hub
     * (see field "hub") or specified via the environment variable FIRESTORE_EMULATOR_HOST.
     */
    firestore?: EmulatorConfig;
    /**
     * The Storage emulator. Its host and port can also be discovered automatically through the hub
     * (see field "hub") or specified via the environment variable FIREBASE_STORAGE_EMULATOR_HOST.
     */
    storage?: EmulatorConfig;
}
/**
 * An object containing the hostname and port number of an emulator.
 * @public
 */
export interface HostAndPort {
    /**
     * The host of the emulator. Can be omitted if discovered automatically through the hub or
     * specified via environment variables. See `TestEnvironmentConfig` for details.
     */
    host: string;
    /**
     * The port of the emulator. Can be omitted if discovered automatically through the hub or
     * specified via environment variables. See `TestEnvironmentConfig` for details.
     */
    port: number;
}
/**
 * Configuration for a given emulator.
 * @public
 */
export type EmulatorConfig = {
    /** The security rules source code under test for this emulator. Strongly recommended. */
    rules?: string;
} & (HostAndPort | {});
/**
 * An object used to control the rules unit test environment. Can be used to create RulesTestContext
 * for different authentication situations.
 * @public
 */
export interface RulesTestEnvironment {
    /** The project ID specified or discovered at test environment creation. */
    readonly projectId: string;
    /**
     * A readonly copy of the emulator config specified or discovered at test environment creation.
     */
    readonly emulators: {
        database?: HostAndPort;
        firestore?: HostAndPort;
        storage?: HostAndPort;
    };
    /**
     * Create a `RulesTestContext` which behaves like an authenticated Firebase Auth user.
     *
     * Requests created via the returned context will have a mock Firebase Auth token attached.
     *
     * @param user_id - the User ID of the user. Specifies the value of "user_id" and "sub" on the token
     * @param tokenOptions - custom claims or overrides for Firebase Auth token payloads
     *
     * @example
     * ```javascript
     * const alice = testEnv.authenticatedContext('alice');
     * await assertSucceeds(get(doc(alice.firestore(), '/doc/readable/by/alice'), { ... });
     * ```
     */
    authenticatedContext(user_id: string, tokenOptions?: TokenOptions): RulesTestContext;
    /**
     * Create a `RulesTestContext` which behaves like client that is NOT logged in via Firebase
     * Auth.
     *
     * Requests created via the returned context will not have Firebase Auth tokens attached.
     *
     * @example
     * ```javascript
     * const unauthed = testEnv.unauthenticatedContext();
     * await assertFails(get(doc(unauthed.firestore(), '/private/doc'), { ... });
     * ```
     */
    unauthenticatedContext(): RulesTestContext;
    withSecurityRulesDisabled(callback: (context: RulesTestContext) => Promise<void>): Promise<void>;
    /**
     * Clear all data in the Realtime Database emulator namespace.
     */
    clearDatabase(): Promise<void>;
    /**
     * Clear data in the Firestore that belongs to the `projectId` in the Firestore emulator.
     */
    clearFirestore(): Promise<void>;
    /**
     * Clear Storage files and metadata in all buckets in the Storage emulator.
     */
    clearStorage(): Promise<void>;
    /**
     * At the very end of your test code, call the cleanup function. Destroy all RulesTestContexts
     * created in test environment and clean up the underlying resources, allowing a clean exit.
     *
     * This method does not change the state in emulators in any way. To reset data between tests,
     * see `clearDatabase()`, `clearFirestore()` and `clearStorage()`.
     */
    cleanup(): Promise<void>;
}
/**
 * A test context that represents a client. Can be used to access emulators for rules unit testing.
 * @public
 */
export interface RulesTestContext {
    /**
     * Get a {@link @firebase/firestore#Firestore} instance for this test context. The returned Firebase JS Client SDK instance
     * can be used with the client SDK APIs (v9 modular or v9 compat).
     *
     * See: {@link @firebase/firestore#Firestore}
     * @param settings - a settings object to configure the {@link @firebase/firestore#Firestore} instance
     * @returns a `Firestore` instance configured to connect to the emulator
     * @public
     */
    firestore(settings?: firebase.firestore.Settings): firebase.firestore.Firestore;
    /**
     * Get a {@link @firebase/database#Database} instance for this test context. The returned Firebase JS Client SDK instance
     * can be used with the client SDK APIs (v9 modular or v9 compat).
     *
     * See: {@link @firebase/database#Database}
     * @param databaseURL - the URL of the Realtime Database instance. If specified, returns an instance
     *                    for an emulated version of the namespace with parameters extracted from URL
     * @returns a `Database` instance configured to connect to the emulator. It never connects to
     *          production even if a production `databaseURL` is specified
     */
    database(databaseURL?: string): firebase.database.Database;
    /**
     * Get a {@link @firebase/storage#FirebaseStorage} instance for this test context. The returned Firebase JS Client SDK instance
     * can be used with the client SDK APIs (v9 modular or v9 compat).
     *
     * See: {@link @firebase/storage#FirebaseStorage}
     * @param settings - the gs:// url to the Firebase Storage Bucket for testing. If specified,
     *                 returns a `Storage` instance for an emulated version of the bucket name
     * @returns a `Storage` instance configured to connect to the emulator
     */
    storage(bucketUrl?: string): firebase.storage.Storage;
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Raw firebase.json; Write-Output '--- tools existing test start ---'; Get-Content tools/src/cross_tenant_integrity.test.ts -TotalCount 260" in C:\Alok\Business Projects\Almira-Project
 succeeded in 387ms:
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

--- tools existing test start ---
// =============================================================================
// cross_tenant_integrity.test.ts
//
// THE non-negotiable CI gate (PRD I6.4 + ADR-012 + R9 mitigation).
//
// Runs the actual `firestore.rules` file against the Firebase emulator and
// asserts that:
//   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
//   2. A shop_1 operator CANNOT write to any shop_0 collection
//   3. A shop_1 operator CAN read its own shop_1 collections (no false positives)
//   4. The udhaar ledger rejects forbidden lending vocabulary at the rule layer
//      (interest, dueDate, overdueFee, etc. â€” ADR-010)
//   5. Anonymous users are scoped correctly
//
// NOTE on the Dart counterpart (packages/lib_core/test/cross_tenant_integrity_test.dart):
//   The SAD Â§6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
//   FakeFirebaseFirestore does NOT actually enforce security rules â€” it
//   simulates the data layer only. This TS test is therefore the actual rules
//   enforcement test (uses @firebase/rules-unit-testing against a live
//   emulator). The Dart-side counterpart instead validates SHAPE invariants
//   (every model has a shopId field) â€” complementary, not duplicate.
//
// Run: cd tools && npm run test:rules
// CI:  .github/workflows/ci-cross-tenant-test.yml
// =============================================================================

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'fs';
import { resolve } from 'path';

const PROJECT_ID = 'yugma-dukaan-rules-test';
const RULES_PATH = resolve(__dirname, '../../firestore.rules');

let testEnv: RulesTestEnvironment;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync(RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();

  // Seed shop_0 and shop_1 with one document of every entity type via the
  // privileged "withSecurityRulesDisabled" context.
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();

    for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
      // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
      await db.collection('shops').doc(shopId).set({
        shopId,
        brandName: `Synthetic Shop ${shopId}`,
        ownerUid: `op-${shopId}-owner`,
        shopLifecycle: 'active',
        shopLifecycleChangedAt: new Date(),
      });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('theme')
        .doc('current')
        .set({ shopId, primaryColor: '#000', version: 1 });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('udhaarLedger')
        .doc('udh-1')
        .set({
          shopId,
          customerId: 'cust-1',
          recordedAmount: 10000,
          runningBalance: 10000,
          // SAD v1.0.4 RBI guardrail fields
          reminderOptInByBhaiya: false,
          reminderCountLifetime: 0,
          reminderCadenceDays: 14,
        });

      // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout).
      await db
        .collection('shops')
        .doc(shopId)
        .collection('feedback')
        .doc('fb-seed-nps')
        .set({
          feedbackId: 'fb-seed-nps',
          shopId,
          type: 'customer_nps',
          authorUid: `cust-${shopId}-uid`,
          authorRole: 'customer',
          score: 9,
          createdAt: new Date(),
        });

      await db.collection('operators').doc(`op-${shopId}-owner`).set({
        uid: `op-${shopId}-owner`,
        shopId,
        // Canonical role per Dart enum (bhaiya/beta/munshi). The
        // firestore.rules `isShopOperator` helper expects these names â€”
        // earlier 'shopkeeper' value was stale (drift Â§15.2.C resolved
        // on the rule side; the test seed lagged).
        role: 'bhaiya',
      });

      // WS5.1 seed â€” chatThread for cross-tenant isolation tests.
      await db
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc('thread-p1')
        .set({
          shopId,
          threadId: 'thread-p1',
          customerUid: `cust-${shopId}-uid`,
          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
          unreadCountForCustomer: 0,
          unreadCountForOperator: 1,
          lastMessagePreview: 'à¤¨à¤®à¤¸à¥à¤¤à¥‡',
          createdAt: new Date(),
        });

      // WS5.2 seed â€” decision_circle for cross-tenant isolation tests.
      await db
        .collection('shops')
        .doc(shopId)
        .collection('decision_circles')
        .doc('dc-p1')
        .set({
          shopId,
          dcId: 'dc-p1',
          creatorUid: `cust-${shopId}-uid`,
          personas: [],
          createdAt: new Date(),
        });

      // WS5.5 seeds â€” additional subcollections for expanded cross-tenant coverage.

      await db
        .collection('shops')
        .doc(shopId)
        .collection('projects')
        .doc('proj-seed')
        .set({
          shopId,
          projectId: 'proj-seed',
          customerId: `cust-${shopId}-uid`,
          customerUid: `cust-${shopId}-uid`,
          state: 'draft',
          totalAmount: 25000,
          amountReceivedByShop: 0,
          lineItems: [],
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('customers')
        .doc(`cust-${shopId}-uid`)
        .set({
          shopId,
          customerId: `cust-${shopId}-uid`,
          isPhoneVerified: false,
          previousProjectIds: [],
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('customer_memory')
        .doc(`cust-${shopId}-uid`)
        .set({
          shopId,
          uid: `cust-${shopId}-uid`,
          notes: 'Test note',
          updatedAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('inventory')
        .doc('sku-seed')
        .set({
          shopId,
          skuId: 'sku-seed',
          nameHindi: 'à¤…à¤²à¤®à¤¾à¤°à¥€',
          isActive: true,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('voiceNotes')
        .doc('vn-seed')
        .set({
          shopId,
          voiceNoteId: 'vn-seed',
          authorUid: `op-${shopId}-owner`,
          storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('curatedShortlists')
        .doc('cs-seed')
        .set({
          shopId,
          shortlistId: 'cs-seed',
          occasion: 'shaadi',
          skuIdsInOrder: [],
          isActive: true,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('golden_hour_photos')
        .doc('gh-seed')
        .set({
          shopId,
          photoId: 'gh-seed',
          operatorUid: `op-${shopId}-owner`,
          cloudinaryUrl: `https://res.cloudinary.com/placeholder/${shopId}/gh-seed.jpg`,
          createdAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('telemetry')
        .doc('media-seed')
        .set({
          shopId,
          period: '2026-04',
          voiceNoteMinutes: 0,
          imageCount: 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts -Tail 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 367ms:
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-min')
          .update({
            state: 'awaiting_verification',
            paymentMethod: 'upi',
            customerVpa: 'sunita@okicici',
            updatedAt: new Date(),
          }),
      );
    });

    test('committed â†’ awaiting_verification REJECTED if paymentMethod is cod',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-av-cod', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-cod')
          .update({
            state: 'awaiting_verification',
            paymentMethod: 'cod',
            updatedAt: new Date(),
          }),
      );
    });

    test('draft â†’ committed cannot mutate paymentMethod', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-pm', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-pm')
          .update({
            state: 'committed',
            totalAmount: 15000,
            customerPhone: '+919876543210',
            paymentMethod: 'upi', // smuggled â€” not in commit branch allowlist
            updatedAt: new Date(),
          }),
      );
    });

    test('draft â†’ committed cannot mutate customerVpa', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-vpa', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-vpa')
          .update({
            state: 'committed',
            totalAmount: 15000,
            customerVpa: 'sunita@okicici', // smuggled
            updatedAt: new Date(),
          }),
      );
    });

    test('draft â†’ committed cannot mutate lineItems (server-authoritative on commit)',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-li', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-li')
          .update({
            state: 'committed',
            lineItems: [{ lineItemId: 'l1', skuId: 's1', quantity: 1, unitPriceInr: 1 }],
            totalAmount: 1,
            customerPhone: '+919876543210',
            updatedAt: new Date(),
          }),
      );
    });

    test('draft â†’ committed SUCCEEDS with the commit-branch allowlist exactly',
        async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-c-ok', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-c-ok')
          .update({
            state: 'committed',
            totalAmount: 15000,
            customerPhone: '+919876543210',
            customerDisplayName: 'Sunita',
            committedAt: new Date(),
            updatedAt: new Date(),
          }),
      );
    });

    test('committed â†’ cancelled cannot mutate lineItems', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      // Seed a non-empty lineItems so the smuggled update is a real diff.
      await seedCustomerProject(shopId, 'p3-x-li', 'committed', {
        lineItems: [{ lineItemId: 'l0', skuId: 's0', quantity: 1, unitPriceInr: 1000 }],
      });
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-li')
          .update({
            state: 'cancelled',
            lineItems: [], // smuggled â€” not in cancel branch allowlist
            updatedAt: new Date(),
          }),
      );
    });

    test('committed â†’ cancelled cannot mutate totalAmount', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-x-total', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-total')
          .update({
            state: 'cancelled',
            totalAmount: 0, // smuggled
            updatedAt: new Date(),
          }),
      );
    });

    test('committed â†’ cancelled cannot mutate paymentMethod', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-x-pm', 'committed');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-pm')
          .update({
            state: 'cancelled',
            paymentMethod: 'upi', // smuggled
            updatedAt: new Date(),
          }),
      );
    });

    test('draft â†’ cancelled SUCCEEDS with state-only write', async () => {
      const shopId = 'shop_1';
      const uid = `cust-${shopId}-uid`;
      await seedCustomerProject(shopId, 'p3-x-ok', 'draft');
      const db = ctxAsCustomer(shopId, uid).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-x-ok')
          .update({
            state: 'cancelled',
            updatedAt: new Date(),
          }),
      );
    });

    // ----- Operator paid path Triple Zero gating -----

    test('operator mark-paid REJECTED if amountReceivedByShop != totalAmount',
        async () => {
      const shopId = 'shop_1';
      await seedCustomerProject(shopId, 'p3-op-paid-bad', 'committed');
      const db = ctxAsShopOperator(shopId).firestore();
      await assertFails(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-op-paid-bad')
          .update({
            state: 'paid',
            amountReceivedByShop: 14000, // != totalAmount 15000
            paidAt: new Date(),
            paymentMethod: 'cash',
            updatedAt: new Date(),
          }),
      );
    });

    test('operator mark-paid SUCCEEDS with matched Triple Zero', async () => {
      const shopId = 'shop_1';
      await seedCustomerProject(shopId, 'p3-op-paid-ok', 'committed');
      const db = ctxAsShopOperator(shopId).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-op-paid-ok')
          .update({
            state: 'paid',
            amountReceivedByShop: 15000,
            paidAt: new Date(),
            paymentMethod: 'cash',
            updatedAt: new Date(),
          }),
      );
    });

    test('operator mark-paid from awaiting_verification succeeds', async () => {
      const shopId = 'shop_1';
      await seedCustomerProject(shopId, 'p3-av-confirm', 'awaiting_verification');
      const db = ctxAsShopOperator(shopId).firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc('p3-av-confirm')
          .update({
            state: 'paid',
            amountReceivedByShop: 15000,
            paidAt: new Date(),
            paymentMethod: 'upi',
            updatedAt: new Date(),
          }),
      );
    });
  });
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 6bc87edc82c483a44c724d344b5e6a67cf761fb5:storage.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 357ms:
rules_version = '2';

// =============================================================================
// Yugma Dukaan — Cloud Storage Rules
// Per-shop scoping — every path must start with /shops/{shopId}/
// =============================================================================

service firebase.storage {
  match /b/{bucket}/o {

    // ---------- Helper functions ----------

    function isSignedIn() {
      return request.auth != null;
    }

    function isShopMember(shopId) {
      return isSignedIn()
        && request.auth.token.shopId == shopId;
    }

    function isShopOperator(shopId) {
      return isShopMember(shopId)
        && (request.auth.token.role == 'bhaiya'
            || request.auth.token.role == 'beta'
            || request.auth.token.role == 'munshi');
    }

    function isReasonableSize() {
      return request.resource.size < 10 * 1024 * 1024; // 10 MB
    }

    function isImage() {
      return request.resource.contentType.matches('image/.*');
    }

    function isAudio() {
      return request.resource.contentType.matches('audio/.*');
    }

    // ---------- Catch-all default deny ----------

    match /{allPaths=**} {
      allow read, write: if false;
    }

    // ---------- Voice notes (per SAD §11 ADR-006) ----------
    // Path: /shops/{shopId}/voice_notes/{noteId}.aac

    match /shops/{shopId}/voice_notes/{noteId} {
      allow read: if isShopMember(shopId);
      allow write: if isShopOperator(shopId)
                   && isReasonableSize()
                   && isAudio();
    }

    // ---------- Shop branding (logo, shopkeeper face, hero image) ----------
    // Path: /shops/{shopId}/branding/{filename}

    match /shops/{shopId}/branding/{filename} {
      allow read: if true; // public — used by marketing site at build time
      allow write: if isShopOperator(shopId)
                   && isReasonableSize()
                   && isImage();
    }

    // Catalog images go to Cloudinary, NOT Firebase Storage — see ADR-006
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1554ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/src/impl/test_environment.d.ts -Pattern 'withSecurityRulesDisabled|storage' -Context 3,4; Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/index.cjs.js -Pattern 'withSecurityRulesDisabled|owner' -Context 2,5 | Select-Object -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 437ms:

  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:16: */
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:17:import 
'firebase/compat/firestore';
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:18:import 
'firebase/compat/database';
> tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:19:import 
'firebase/compat/storage';
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:20:import { HostAndPort, 
RulesTestContext, RulesTestEnvironment, TokenOptions } from '../public_types';
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:21:import { DiscoveredEmulators 
} from './discovery';
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:22:/**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:23: * An implementation of 
{@code RulesTestEnvironment}. This is private to hide the constructor,
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:32:    constructor(projectId: 
string, emulators: DiscoveredEmulators);
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:33:    
authenticatedContext(user_id: string, tokenOptions?: TokenOptions): RulesTestContext;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:34:    unauthenticatedContext(): 
RulesTestContext;
> tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:35:    
withSecurityRulesDisabled(callback: (context: RulesTestContext) => Promise<void>): Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:36:    private createContext;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts:37:    clearDatabase(): 
Promise<void>;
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
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:386:    const resp = await fetch(url, {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:387:        method: 'PUT',
> tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:388:        headers: { Authorization: 'Bearer 
owner' },
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:389:        body: rules
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:390:    });
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:391:    if (!resp.ok) {
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:392:        throw new Error(await resp.text());
  tools\node_modules\@firebase\rules-unit-testing\dist\index.cjs.js:393:    }



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions/src/provision_new_shop.ts -TotalCount 220; Select-String -Path functions/src/**/*.ts -Pattern 'shopLifecycle' -CaseSensitive -Context 1,3" in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
// =============================================================================
// provisionNewShop â€” Admin callable to create a new tenant from scratch.
//
// HTTPS Callable (onCall). Idempotent: if /shops/{slug} already exists,
// returns { exists: true, shopId: slug } without writing.
//
// Auth: caller must have request.auth.token.yugmaAdmin == true.
//       This claim is issued manually by the Yugma Labs team only.
//
// Input: { slug, brandName, brandNameDevanagari, ownerUid, ownerEmail,
//          whatsappNumberE164?, upiVpa? }
//
// Steps (on success):
//   (a) /shops/{slug}
//   (b) /shops/{slug}/theme/current
//   (c) /shops/{slug}/operators/{ownerUid}
//   (d) Custom claims: { shopId: slug, role: 'bhaiya' } on ownerUid
//   (e) Audit: /system/shop_provisioning_log/{slug}/{auto-id}
//
// Returns: { success: true, shopId: slug }
// =============================================================================

import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions/v2';

const SLUG_REGEX = /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/;

interface ProvisionNewShopRequest {
  slug: string;
  brandName: string;
  brandNameDevanagari: string;
  ownerUid: string;
  ownerEmail: string;
  whatsappNumberE164?: string;
  upiVpa?: string;
}

export const provisionNewShop = onCall(
  {
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 60,
    enforceAppCheck: true,
    secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Authentication required.');
    }

    if (!request.auth.token?.yugmaAdmin) {
      throw new HttpsError(
        'permission-denied',
        'Only Yugma admins may provision new shops.',
      );
    }

    const data = request.data as ProvisionNewShopRequest;

    if (!data.slug || typeof data.slug !== 'string') {
      throw new HttpsError('invalid-argument', 'slug is required.');
    }
    if (!SLUG_REGEX.test(data.slug)) {
      throw new HttpsError(
        'invalid-argument',
        'slug must match /^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$/.',
      );
    }
    if (!data.brandName || typeof data.brandName !== 'string') {
      throw new HttpsError('invalid-argument', 'brandName is required.');
    }
    if (!data.brandNameDevanagari || typeof data.brandNameDevanagari !== 'string') {
      throw new HttpsError('invalid-argument', 'brandNameDevanagari is required.');
    }
    if (!data.ownerUid || typeof data.ownerUid !== 'string') {
      throw new HttpsError('invalid-argument', 'ownerUid is required.');
    }
    if (!data.ownerEmail || typeof data.ownerEmail !== 'string') {
      throw new HttpsError('invalid-argument', 'ownerEmail is required.');
    }

    const { slug, brandName, brandNameDevanagari, ownerUid, ownerEmail } = data;
    const whatsappNumberE164 = data.whatsappNumberE164 ?? null;
    const upiVpa = data.upiVpa ?? null;

    const db = admin.firestore();
    const shopRef = db.collection('shops').doc(slug);

    const existingSnap = await shopRef.get();
    if (existingSnap.exists) {
      logger.info('provisionNewShop: idempotent return â€” shop already exists', {
        slug,
        callerUid: request.auth.uid,
      });
      return { exists: true, shopId: slug };
    }

    logger.info('provisionNewShop: provisioning new shop', {
      slug,
      ownerUid,
      callerUid: request.auth.uid,
    });

    const batch = db.batch();

    // (a) /shops/{slug}
    batch.set(shopRef, {
      shopId: slug,
      brandName,
      brandNameDevanagari,
      ownerUid,
      ownerEmail,
      shopLifecycle: 'active',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // (b) /shops/{slug}/theme/current
    batch.set(shopRef.collection('theme').doc('current'), {
      primaryColor: '#6B3410',
      accentColor: '#A0522D',
      whatsappNumberE164,
      upiVpa,
      brandName,
      brandNameDevanagari,
      version: 1,
    });

    // (c) /shops/{slug}/operators/{ownerUid}
    batch.set(shopRef.collection('operators').doc(ownerUid), {
      uid: ownerUid,
      shopId: slug,
      role: 'bhaiya',
      displayName: brandName,
      email: ownerEmail,
      joinedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    await batch.commit();

    // (d) Custom claims
    await admin.auth().setCustomUserClaims(ownerUid, {
      shopId: slug,
      role: 'bhaiya',
    });

    // (e) Audit trail â€” best-effort, never blocks the success return.
    try {
      await db
        .collection('system')
        .doc('shop_provisioning_log')
        .collection(slug)
        .add({
          provisionedAt: admin.firestore.FieldValue.serverTimestamp(),
          slug,
          ownerUid,
          ownerEmail,
          brandName,
          callerUid: request.auth.uid,
        });
    } catch (err) {
      logger.error('provisionNewShop: audit log write failed (non-fatal)', {
        slug,
        error: err instanceof Error ? err.message : String(err),
      });
    }

    logger.info('provisionNewShop: done', { slug, ownerUid });

    return { success: true, shopId: slug };
  },
);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'firebase --version' in C:\Alok\Business Projects\Almira-Project
2026-05-01T22:45:01.925329Z ERROR codex_core::tools::router: error=Exit code: 1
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

 exited 1 in 822ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw .github/workflows/ci-cross-tenant-test.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 384ms:
# =============================================================================
# ci-cross-tenant-test.yml â€” THE non-negotiable CI gate per ADR-012 + R9.
#
# Runs on every PR to main, regardless of path filter. Runs three gates:
#
#   1. TS rules test (`tools/src/cross_tenant_integrity.test.ts`)
#      against the Firebase emulator with the real firestore.rules loaded.
#      This is the actual security rule enforcement test.
#
#   2. Dart shape test (`packages/lib_core/test/cross_tenant_integrity_test.dart`)
#      using fake_cloud_firestore. Verifies model + repository shape
#      invariants that can't be expressed in rules (every model has shopId,
#      partition patches emit only owned fields, etc.).
#
#   3. project_patch import audit (`tools/audit_project_patch_imports.sh`).
#      Verifies customer_app and shopkeeper_app respect the partition
#      discipline per PRD I6.12 AC #3 + Standing Rule 11.
#
# If ANY of the three fails, the PR is blocked.
# =============================================================================

name: Cross-tenant integrity

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

jobs:
  # ---------------------------------------------------------------------------
  # Job 1 -- TS rules test against Firebase emulator
  # ---------------------------------------------------------------------------

  ts-rules-test:
    name: TS rules test (emulator)
    runs-on: ubuntu-latest
    timeout-minutes: 15

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node 22 LTS
        uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
          cache-dependency-path: tools/package-lock.json

      - name: Setup Java (required for Firebase emulator)
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '21'

      - name: Cache Firebase emulators
        uses: actions/cache@v4
        with:
          path: ~/.cache/firebase/emulators
          key: firebase-emulators-${{ runner.os }}-v1

      - name: Install Firebase CLI
        run: npm install -g firebase-tools@latest

      - name: Install tools dependencies
        working-directory: tools
        run: npm ci

      - name: Build TS
        working-directory: tools
        run: npm run build

      - name: Start Firebase emulators (firestore + storage)
        run: |
          firebase emulators:start \
            --only firestore,storage \
            --project yugma-dukaan-rules-test &
          # Wait for BOTH emulators to become ready (up to 180s).
          # First run downloads each emulator JAR (~30s each), so we need
          # more time than a single-emulator boot. cross_tenant_storage.test.ts
          # (Phase 1) needs Storage at 9199 in addition to Firestore at 8080.
          # The @firebase/rules-unit-testing library handles auth simulation
          # internally â€” no separate auth emulator required.
          firestore_ready=0
          storage_ready=0
          for i in $(seq 1 180); do
            if [ "$firestore_ready" -ne 1 ] && curl -sf http://127.0.0.1:8080 > /dev/null 2>&1; then
              echo "Firestore emulator ready (after ${i}s)"
              firestore_ready=1
            fi
            if [ "$storage_ready" -ne 1 ] && curl -sf http://127.0.0.1:9199 > /dev/null 2>&1; then
              echo "Storage emulator ready (after ${i}s)"
              storage_ready=1
            fi
            if [ "$firestore_ready" -eq 1 ] && [ "$storage_ready" -eq 1 ]; then
              break
            fi
            echo "Waiting for emulators... firestore=$firestore_ready storage=$storage_ready ($i)"
            sleep 1
          done
          if [ "$firestore_ready" -ne 1 ] || [ "$storage_ready" -ne 1 ]; then
            echo "::error::Emulators failed to start within 180s (firestore=$firestore_ready storage=$storage_ready)"
            exit 1
          fi
          echo "Both Firestore and Storage emulators are up"

      - name: Run TS rules test
        working-directory: tools
        env:
          FIRESTORE_EMULATOR_HOST: 127.0.0.1:8080
          FIREBASE_AUTH_EMULATOR_HOST: 127.0.0.1:9099
          GCLOUD_PROJECT: yugma-dukaan-rules-test
        run: npm run test:rules

  # ---------------------------------------------------------------------------
  # Job 2 -- Dart shape test
  # ---------------------------------------------------------------------------

  dart-shape-test:
    name: Dart shape test
    runs-on: ubuntu-latest
    timeout-minutes: 10

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Install melos
        run: dart pub global activate melos

      - name: Bootstrap workspace
        run: melos bootstrap

      - name: Run build_runner (Freezed + json_serializable codegen)
        run: melos run build_runner

      - name: Run Dart cross-tenant shape test
        run: melos run test:cross-tenant

  # ---------------------------------------------------------------------------
  # Job 3 -- project_patch import audit
  # ---------------------------------------------------------------------------

  import-audit:
    name: project_patch import audit
    runs-on: ubuntu-latest
    timeout-minutes: 5

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Run import audit
        run: bash tools/audit_project_patch_imports.sh

      - name: Phase 3 doc-drift audit
        run: bash tools/audit_phase3_doc_drift.sh


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/node_modules/@firebase/rules-unit-testing/dist/index.cjs.js -TotalCount 380 | Select-Object -Last 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 428ms:
    clearStorage() {
        this.checkNotDestroyed();
        return this.withSecurityRulesDisabled(async (context) => {
            const { items } = await context.storage().ref().listAll();
            await Promise.all(items.map((item) => {
                return item.delete();
            }));
        });
    }
    async cleanup() {
        this.destroyed = true;
        this.contexts.forEach(context => {
            context.envDestroyed = true;
            context.cleanup();
        });
        this.contexts.clear();
    }
    checkNotDestroyed() {
        if (this.destroyed) {
            throw new Error('This RulesTestEnvironment has already been cleaned up. ' +
                '(This may indicate a leak or missing `await` in your test cases. If you do intend to ' +
                'perform more tests, please call cleanup() later or create another RulesTestEnvironment.)');
        }
    }
}
/**
 * An implementation of {@code RulesTestContext}. This is private to hide the constructor,
 * which should never be directly called by the developer.
 * @private
 */
class RulesTestContextImpl {
    constructor(projectId, emulators, authToken) {
        this.projectId = projectId;
        this.emulators = emulators;
        this.authToken = authToken;
        this.destroyed = false;
        this.envDestroyed = false;
    }
    cleanup() {
        var _a;
        this.destroyed = true;
        (_a = this.app) === null || _a === void 0 ? void 0 : _a.delete();
        this.app = undefined;
    }
    firestore(settings) {
        assertEmulatorRunning(this.emulators, 'firestore');
        const firestore = this.getApp().firestore();
        if (settings) {
            firestore.settings(settings);
        }
        firestore.useEmulator(this.emulators.firestore.host, this.emulators.firestore.port, { mockUserToken: this.authToken });
        return firestore;
    }
    database(databaseURL) {
        assertEmulatorRunning(this.emulators, 'database');
        if (!databaseURL) {
            const url = makeUrl(this.emulators.database, '');
            // Make sure to set the namespace equal to projectId -- otherwise the RTDB SDK will by default
            // use `${projectId}-default-rtdb`, which is treated as a different DB by the RTDB emulator
            // (and thus WON'T apply any rules set for the `projectId` DB during initialization).
            url.searchParams.append('ns', this.projectId);
            databaseURL = url.toString();
        }
        const database = this.getApp().database(databaseURL);
        database.useEmulator(this.emulators.database.host, this.emulators.database.port, { mockUserToken: this.authToken });
        return database;
    }
    storage(bucketUrl = `gs://${this.projectId}`) {
        assertEmulatorRunning(this.emulators, 'storage');
        const storage = this.getApp().storage(bucketUrl);
        storage.useEmulator(this.emulators.storage.host, this.emulators.storage.port, { mockUserToken: this.authToken });
        return storage;
    }
    getApp() {
        if (this.envDestroyed) {
            throw new Error('This RulesTestContext is no longer valid because its RulesTestEnvironment has been ' +
                'cleaned up. (This may indicate a leak or missing `await` in your test cases.)');
        }
        if (this.destroyed) {
            throw new Error('This RulesTestContext is no longer valid. When using withSecurityRulesDisabled, ' +
                'make sure to perform all operations on the context within the callback function and ' +
                'return a Promise that resolves when the operations are done.');
        }
        if (!this.app) {
            this.app = firebase__default["default"].initializeApp({ projectId: this.projectId }, `_Firebase_RulesUnitTesting_${Date.now()}_${Math.random()}`);
        }
        return this.app;
    }
}
function assertEmulatorRunning(emulators, emulator) {
    if (!emulators[emulator]) {
        if (emulators.hub) {
            throw new Error(`The ${emulator} emulator is not running (according to Emulator hub). To force ` +
                'connecting anyway, please specify its host and port in initializeTestEnvironment({...}).');
        }
        else {
            throw new Error(`The host and port of the ${emulator} emulator must be specified. (You may wrap the test ` +
                "script with `firebase emulators:exec './your-test-script'` to enable automatic " +
                `discovery, or specify manually via initializeTestEnvironment({${emulator}: {host, port}}).`);
        }
    }
}

/**
 * @license
 * Copyright 2021 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
/**

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File | Select-String -Pattern 'voice_notes|branding|FirebaseStorage|firebase_storage|putData|putFile|ref\\(' -CaseSensitive:"'$false | Select-Object -First 200 Path,LineNumber,Line' in C:\Alok\Business Projects\Almira-Project
 succeeded in 3311ms:

Path                                                                                                                   
----                                                                                                                   
C:\Alok\Business Projects\Almira-Project\storage.rules                                                                 
C:\Alok\Business Projects\Almira-Project\storage.rules                                                                 
C:\Alok\Business Projects\Almira-Project\storage.rules                                                                 
C:\Alok\Business Projects\Almira-Project\storage.rules                                                                 
C:\Alok\Business Projects\Almira-Project\storage.rules                                                                 
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\references\quality-analysis.md              
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\references\script-opportunities-reference.md
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\scripts\generate-html-report.py             
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-01-document-d...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-01-document-d...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-01-document-d...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-02-prd-analys...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-02-prd-analys...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-03-epic-cover...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-03-epic-cover...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-04-ux-alignme...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-04-ux-alignme...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-05-epic-quali...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-05-epic-quali...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-06-final-asse...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-06-final-asse...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-06-final-asse...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-check-implementation-readiness\steps\step-06-final-asse...
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\workflow.md                                    
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-01-init.md                        
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-01-init.md                        
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-01-init.md                        
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-01b-continue.md                   
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-02-discovery.md                   
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-02-discovery.md                   
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-02b-vision.md                     
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-02c-executive-summary.md          
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-03-success.md                     
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-04-journeys.md                    
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-05-domain.md                      
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-05-domain.md                      
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-06-innovation.md                  
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-07-project-type.md                
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-08-scoping.md                     
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-09-functional.md                  
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-10-nonfunctional.md               
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-11-polish.md                      
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-11-polish.md                      
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-create-prd\steps-c\step-12-complete.md                    
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-module-builder\scripts\tests\test-validate-module.py      
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot                            
C:\Alok\Business Projects\Almira-Project\.github\workflows\marketing-ci.yml                                            
C:\Alok\Business Projects\Almira-Project\.remember\ui-quality-bar.md                                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl                                       
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl                                   
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.flutter-plugins-dependencies                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.lock                                                
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.lock                                                
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.lock                                                
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.lock                                                
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.lock                                                
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.lock                                                
C:\Alok\Business Projects\Almira-Project\apps\customer_app\pubspec.yaml                                                
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config.json                              
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config.json                              
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config.json                              
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config.json                              
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config.json                              
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config.json                              
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_config_subset                            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\package_graph.json                               
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\entrypoint\build.dart.dill                 
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build\fcd1995bc647fb959e82ea360c6c2c9a\asset_g...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\build_resolvers\sdk.sum                          
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86...



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem apps,packages -Recurse -File -Include *.dart,*.ts,*.js | Select-String -Pattern 'voice_notes|branding|FirebaseStorage|firebase_storage|putData|putFile|ref\\(' -CaseSensitive:"'$false | Select-Object Path,LineNumber,Line | Format-Table -AutoSize' in C:\Alok\Business Projects\Almira-Project
 succeeded in 7165ms:

Path                                                                                                                   
----                                                                                                                   
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\voice_playback_controller.dart            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\voice_playback_controller.dart            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\voice_playback_controller.dart            
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart          
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\splash_screen.dart                  
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\splash_screen.dart                  
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\firebase_options.dart                                   
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\firebase_options.dart                                   
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\helpers\lib\helpers\temporalRef.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\helpers\lib\helpers-generated.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\src\api\R...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\src\api\R...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\src\api\R...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\src\core\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\test\help...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\index.nod...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\index.nod...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\index.nod...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\index.nod...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\index.nod...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\index.nod...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\index.nod...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\src\api\Reference....
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\src\api\Reference_...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\src\api\Reference_...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\src\core\WriteTree...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\test\helpers\util....
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.cjs.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.cjs.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.cjs.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.cjs.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.cjs.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.cjs.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.cjs.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm2017.js     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm2017.js     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm2017.js     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm2017.js     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm2017.js     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm2017.js     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm2017.js     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm5.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm5.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm5.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm5.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm5.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.esm5.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.node.cjs.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.node.cjs.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.node.cjs.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.node.cjs.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.node.cjs.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.node.cjs.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.standalone.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.standalone.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.standalone.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.standalone.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.standalone.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\index.standalone.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\internal.d.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\internal.d.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\internal.d.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\private.d.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\private.d.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\public.d.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\public.d.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\database-co...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\database-co...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\database-co...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\database-co...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\database-co...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\database-co...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\da...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\da...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\da...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\da...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\da...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\in...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\in...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\in...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\in...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\in...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\node-esm\in...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm20...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm20...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm20...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm20...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm20...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm20...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm5.js 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.esm5.js 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.stand...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.stand...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.stand...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.stand...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.stand...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.stand...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-compat\dist\index.stand...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-types\index.d.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database-types\index.d.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\firestore\build\src\document...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\firestore\build\src\document.js
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\firestore\build\src\recursiv...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\firestore\build\src\recursiv...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\backoff-timeout.d.ts 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\backoff-timeout.d.ts 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\backoff-timeout.js   
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\backoff-timeout.js   
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel-credential...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel-credential...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel-credential...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel-credential...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel.d.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel.d.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel.js           
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channel.js           
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channelz.d.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\channelz.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.d.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.d.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.d.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\internal-channel.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-outl...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-outl...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-outl...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-outl...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancer-pick...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\load-balancing-cal...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\resolver-dns.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\resolver.d.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\resolving-load-bal...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\resolving-load-bal...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\server.d.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\server.d.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\server.js            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\server.js            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\server.js            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\single-subchannel-...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\single-subchannel-...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\single-subchannel-...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\single-subchannel-...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-interfa...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-pool.js   
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel-pool.js   
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.d.ts      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.d.ts      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.d.ts      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.d.ts      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\subchannel.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\transport.d.ts       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\transport.d.ts       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\transport.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\transport.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\transport.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\build\src\transport.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\backoff-timeout.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\backoff-timeout.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channel-credentials.ts     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channel-credentials.ts     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channel-credentials.ts     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channel-credentials.ts     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channel.ts                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channel.ts                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channel.ts                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\channelz.ts                
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\internal-channel.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-outlier-de...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-outlier-de...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-outlier-de...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-outlier-de...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancer-pick-first.ts
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\load-balancing-call.ts     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\resolver-dns.ts            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\resolver.ts                
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\resolving-load-balancer.ts 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\resolving-load-balancer.ts 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\server.ts                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\single-subchannel-channe...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\single-subchannel-channe...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\single-subchannel-channe...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\single-subchannel-channe...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-interface.ts    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-pool.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel-pool.ts         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\subchannel.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\transport.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\transport.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\transport.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\transport.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\transport.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@grpc\grpc-js\src\transport.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\child_process.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\dgram.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\fs.d.ts                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\globals.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\globals.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\http.d.ts                        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\http.d.ts                        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\http.d.ts                        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\http2.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\http2.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\http2.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\http2.d.ts                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\net.d.ts                         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\process.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\process.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\process.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\process.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\process.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\process.d.ts                     
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\readline.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\stream.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\stream.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\stream.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\timers.d.ts                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\worker_threads.d.ts              
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\acorn\dist\bin.js                            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\acorn\dist\bin.js                            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\acorn\dist\bin.js                            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\acorn\dist\bin.js                            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\acorn\dist\bin.js                            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\acorn\dist\bin.js                            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\services\vendor\squoosh\...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\vite-plugin-assets.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\assets\vite-plugin-assets.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\content\utils.d.ts                
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\content\utils.d.ts                
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\content\utils.d.ts                
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\build\generate.js            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\build\generate.js            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\client-directive\build.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\client-directive\build.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\client-directive\build.js    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\util.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\util.js                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\core\util.js                      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.d.ts                        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.d.ts                        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\esbuild\lib\main.js                          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\farmhash-modern\bin\bundler\farmhash_moder...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\fast-xml-parser\src\cli\cli.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\fast-xml-parser\src\cli\cli.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\fast-xml-parser\src\cli\cli.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\fast-xml-parser\src\cli\cli.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\fast-xml-parser\src\cli\man.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\fast-xml-parser\src\cli\man.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\security-rules\security...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\security-rules\security...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\security-rules\security...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\security-rules\security...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\index.d.ts        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\index.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\index.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\storage.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\storage.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\storage.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\storage.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\storage\storage.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\pluggab...
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\http-proxy-agent\dist\agent.d.ts             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\http-proxy-agent\dist\agent.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\http-proxy-agent\dist\agent.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\http-proxy-agent\dist\agent.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\http-proxy-agent\dist\agent.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\postcss\lib\map-generator.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\postcss\lib\map-generator.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\postcss\lib\map-generator.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\postcss\lib\map-generator.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\postcss\lib\map-generator.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\prismjs\components\prism-applescript.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\prismjs\components\prism-applescript.min.js  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\prismjs\components\prism-nsis.js             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\prismjs\components\prism-nsis.min.js         
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\retry\lib\retry_operation.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\retry\lib\retry_operation.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\node-entry.js          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\watch.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\watch.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\watch.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\es\shared\watch.js               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\rollup.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\watch.js                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\watch.js                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\watch.js                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\rollup\dist\shared\watch.js                  
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\type-fest\source\is-literal.d.ts             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\type-fest\source\tagged.d.ts                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\type-fest\source\tagged.d.ts                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.es2021.weakref.d.ts       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.d.ts               
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\typescript.js                 
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\_tsc.js                       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-BK3b2jBa.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\chunks\dep-Dnp7gl8U.js        
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\index.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\index.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\index.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\index.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\index.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\index.d.ts                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\runtime.js                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\vite\dist\node\runtime.js                    
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\whatwg-url\lib\URL-impl.js                   
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\whatwg-url\lib\URL-impl.js                   
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v3\tests\branded.test.ts             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v3\tests\branded.test.ts             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v3\tests\branded.test.ts             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\classic\tests\brand.test.ts       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\classic\tests\brand.test.ts       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\classic\tests\brand.test.ts       
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\core\to-json-schema.ts            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\core\to-json-schema.ts            
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\mini\tests\brand.test.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\mini\tests\brand.test.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\src\v4\mini\tests\brand.test.ts          
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\v4\core\to-json-schema.js                
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod\v4\core\to-json-schema.js                
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod-to-json-schema\dist\cjs\parseDef.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\zod-to-json-schema\dist\esm\parseDef.js      
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts                             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts                             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts                             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts                             
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts                             
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart             
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart               
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart         
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart                
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart                
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart                
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart                
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart                
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart                
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart        
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart        
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\firebase_options.dart                                 
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\firebase_options.dart                                 
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart                                             
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart                                             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart                            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart                            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.dart                                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.dart                                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.freezed.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.freezed.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.freezed.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.freezed.dart                      
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.freezed.dart                      
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.freezed.dart                      
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.freezed.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.freezed.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.freezed.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_default_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\media_store_factory_test.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\feature_flags\kill_switch_listener_test.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\models\sprint3_models_test.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\sprint3_repos_test.dart                   



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart -TotalCount 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 366ms:
// =============================================================================
// MediaStoreCloudinaryFirebase â€” default MediaStore implementation.
//
// Pairing rationale (SAD ADR-006):
//   - Cloudinary Free (25 credits/month) for catalog images â€” transformation
//     pipeline, CDN delivery, and per-image cost visibility outweigh
//     Firebase Storage's simpler model for the catalog use case
//   - Firebase Storage for voice notes â€” 5 GB free tier is sufficient for
//     ~500 Ã— 2 MB voice notes per shop, and the client SDK integrates
//     cleanly with the existing firebase_auth + firebase_app_check setup
//
// Phase 1 scope (Sprint 2 prep):
//   - Voice note upload + URL retrieval via Firebase Storage â€” WORKING
//   - Catalog URL builder (Cloudinary transformation syntax) â€” WORKING
//   - Catalog upload â€” throws MediaStoreErrorCode.notYetWired until the
//     `generateCloudinarySignature` Cloud Function deploys in Sprint 2
//     (the signed-upload preset requires a server-side secret)
//
// B1.2 (BharosaLanding) does NOT need catalog upload because the D4
// fallback (Devanagari-initial circle) is a pure Flutter widget. B1.3
// (greeting voice note) uses the Firebase Storage voice note path which
// IS working from Phase 1.
// =============================================================================

import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:logging/logging.dart';

import 'media_store.dart';

/// Default [MediaStore] â€” Cloudinary catalog + Firebase Storage voice notes.
class MediaStoreCloudinaryFirebase implements MediaStore {
  /// Create the default MediaStore implementation.
  ///
  /// [firebaseStorage] is the active Firebase Storage instance â€” use the
  /// default (current Firebase project) bucket. [cloudinaryCloudName] is the
  /// Cloudinary cloud_name used to build delivery URLs.
  /// [isUploadKillSwitchActive] is an optional probe that short-circuits
  /// catalog uploads when the `cloudinary_uploads_blocked` kill-switch flag
  /// is active â€” supplied by the Phase 1.3 KillSwitchListener in production.
  MediaStoreCloudinaryFirebase({
    required FirebaseStorage firebaseStorage,
    required String cloudinaryCloudName,
    FutureOr<bool> Function()? isUploadKillSwitchActive,
  })  : _firebaseStorage = firebaseStorage,
        _cloudinaryCloudName = cloudinaryCloudName,
        _isUploadKillSwitchActive =
            isUploadKillSwitchActive ?? _defaultKillSwitchProbe;

  final FirebaseStorage _firebaseStorage;
  final String _cloudinaryCloudName;
  final FutureOr<bool> Function() _isUploadKillSwitchActive;

  static final Logger _log = Logger('MediaStoreCloudinaryFirebase');

  /// Default kill-switch probe â€” returns false. Real kill-switch comes from
  /// the Phase 1.3 `KillSwitchListener` which watches
  /// `/shops/{shopId}/feature_flags/runtime` via Firestore onSnapshot.
  /// Callers inject their own probe via the constructor in production.
  static bool _defaultKillSwitchProbe() => false;

  // ---------------------------------------------------------------------------
  // Catalog images â€” Cloudinary
  // ---------------------------------------------------------------------------

  @override
  Future<CatalogUploadResult> uploadCatalogImage({
    required List<int> bytes,
    required String shopId,
    required CatalogMediaType type,
    Map<String, String>? metadata,
  }) async {
    // Check kill-switch FIRST per PRD I6.7 AC #7 â€” no network call if the
    // `cloudinary_uploads_blocked` flag is active.
    final killed = await _isUploadKillSwitchActive();
    if (killed) {
      _log.warning(
        'uploadCatalogImage blocked: kill-switch active (shop=$shopId)',
      );
      throw const MediaStoreException(
        MediaStoreErrorCode.killSwitchActive,
        'Cloudinary uploads are currently blocked by the kill-switch flag. '
        'This is a cost-protection circuit breaker â€” check the ops dashboard.',
      );
    }

    // F006 fix: use Firebase Storage as interim catalog upload path.
    // Cloudinary signed-upload Cloud Function is not yet deployed, so we
    // store images in Firebase Storage under /shops/{shopId}/catalog/{type}_{ts}
    // and return the download URL. The marketing site and customer app can
    // read these via the public download URL.
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ext = 'jpg';
      final path = 'shops/$shopId/catalog/${type.name}_$timestamp.$ext';
      final ref = _firebaseStorage.ref().child(path);

      final uploadTask = await ref.putData(
        Uint8List.fromList(bytes),
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'shopId': shopId,
            'type': type.name,
            if (metadata != null) ...metadata,
          },
        ),
      );

      final downloadUrl = await uploadTask.ref.getDownloadURL();
      _log.info('uploadCatalogImage: stored in Firebase Storage ($path)');

      return CatalogUploadResult(
        publicId: path,
        url: downloadUrl,
        width: 0, // Not available without image decoding
        height: 0,
      );
    } catch (e) {
      _log.severe('uploadCatalogImage failed: $e');
      throw MediaStoreException(
        MediaStoreErrorCode.uploadFailed,
        'Catalog image upload failed: $e',
      );
    }
  }

  @override
  String getCatalogUrl(String publicId, {String? transform}) {
    // Cloudinary delivery URL format:
    //   https://res.cloudinary.com/{cloud_name}/image/upload/{transform}/{public_id}
    //
    // Default transformation (when caller passes null) is `q_auto,f_auto`
    // which delegates quality + format selection to Cloudinary's automatic
    // pipeline. Both are free-tier transformations.
    final effectiveTransform =
        (transform == null || transform.isEmpty) ? 'q_auto,f_auto' : transform;

    return 'https://res.cloudinary.com/$_cloudinaryCloudName/image/upload/'
        '$effectiveTransform/$publicId';
  }

  // ---------------------------------------------------------------------------
  // Voice notes â€” Firebase Storage
  // ---------------------------------------------------------------------------

  @override
  Future<void> uploadVoiceNote({
    required List<int> bytes,
    required String shopId,
    required String voiceNoteId,
  }) async {
    _validateShopScope(shopId);
    _validateVoiceNoteId(voiceNoteId);

    final ref = _voiceNoteRef(shopId, voiceNoteId);
    final payload = Uint8List.fromList(bytes);

    try {
      await ref.putData(
        payload,
        SettableMetadata(
          contentType: 'audio/mp4',
          customMetadata: <String, String>{
            'shopId': shopId,
            'voiceNoteId': voiceNoteId,
          },
        ),
      );
      _log.info(
        'voice note uploaded: shop=$shopId, id=$voiceNoteId, bytes=${bytes.length}',
      );
    } on FirebaseException catch (e) {
      throw MediaStoreException(
        _mapFirebaseStorageError(e.code),
        'Firebase Storage upload failed: ${e.message ?? e.code}',
        e,
      );
    } on Object catch (e, st) {
      _log.warning('voice note upload failed with unexpected error: $e\n$st');
      throw MediaStoreException(
        MediaStoreErrorCode.unknown,
        'Unexpected error uploading voice note: $e',
        e,
      );
    }
  }

  @override
  Future<String> getVoiceNoteUrl({
    required String shopId,
    required String voiceNoteId,
  }) async {
    _validateShopScope(shopId);
    _validateVoiceNoteId(voiceNoteId);

    final ref = _voiceNoteRef(shopId, voiceNoteId);

    try {
      final url = await ref.getDownloadURL();
      return url;
    } on FirebaseException catch (e) {
      // object-not-found is the specific Firebase Storage error code for
      // "the path you asked for doesn't exist". Distinguish it from other
      // errors so callers can show "à¤¨à¥‹à¤Ÿ à¤…à¤­à¥€ à¤¨à¤¹à¥€à¤‚ à¤¹à¥ˆ" vs "network error".
      if (e.code == 'object-not-found' ||
          e.code == 'storage/object-not-found') {
        throw MediaStoreException(
          MediaStoreErrorCode.notFound,
          'Voice note $voiceNoteId not found in shop $shopId',
          e,
        );
      }
      throw MediaStoreException(
        _mapFirebaseStorageError(e.code),
        'Firebase Storage getDownloadURL failed: ${e.message ?? e.code}',
        e,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  /// Build the voice note Storage reference using the canonical shop-scoped path.
  ///
  /// Path contract per PRD I6.6 AC #6:
  ///   `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
  ///
  /// The bucket prefix (`gs://yugma-dukaan-{env}.appspot.com/`) is supplied
  /// by the `FirebaseStorage` instance the caller passed to the constructor â€”
  /// which is the current Firebase project's default bucket. Dev tests write
  /// to `yugma-dukaan-dev`, staging to staging, prod to prod.
  Reference _voiceNoteRef(String shopId, String voiceNoteId) {
    return _firebaseStorage.ref('shops/$shopId/voice_notes/$voiceNoteId.m4a');
  }

  /// Reject empty strings and path traversal attempts.
  void _validateShopScope(String shopId) {
    if (shopId.isEmpty) {
      throw const MediaStoreException(
        MediaStoreErrorCode.unauthorized,
        'shopId must not be empty',
      );
    }
    if (shopId.contains('/') || shopId.contains('..')) {
      throw MediaStoreException(
        MediaStoreErrorCode.unauthorized,
        'shopId contains illegal characters: $shopId',
      );
    }
  }

  void _validateVoiceNoteId(String voiceNoteId) {
    if (voiceNoteId.isEmpty) {
      throw const MediaStoreException(
        MediaStoreErrorCode.uploadFailed,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/shopkeeper_app/lib/features/settings/settings_screen.dart,apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart,apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart -Pattern 'FirebaseStorage|storage|branding|voice_notes|putData|putFile|contentType|shopLifecycle' -Context 2,3" in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:

  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:2:// SettingsScreen — S4.12: shop settings (bhaiya 
only).
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:3://
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:4:// AC #1: 4 sections — shop profile, branding, 
feature flags, operators
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:5:// AC #2: saving updates Firestore + bumps version
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:6:// AC #3: customer app sees changes via real-time 
listener
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:7:// AC #4: bhaiya role check (UI hidden for 
beta/munshi)
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:10:
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:11:import 
'package:cloud_firestore/cloud_firestore.dart';
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:12:import 
'package:firebase_storage/firebase_storage.dart';
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:13:import 'package:flutter/material.dart';
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:14:import 
'package:flutter_colorpicker/flutter_colorpicker.dart';
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:15:import 
'package:flutter_riverpod/flutter_riverpod.dart';
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:131:        const SizedBox(height: YugmaSpacing.s4),
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:132:
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:133:        // ---- Section 2: Branding ----
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:134:        _sectionHeader(strings.settingsBranding),
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:135:        const SizedBox(height: YugmaSpacing.s2),
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:136:        // Greeting voice note — link to B1.8
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:137:        _actionTile(
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:481:
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:482:    final bytes = await xFile.readAsBytes();
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:483:    final storageRef =
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:484:        
FirebaseStorage.instance.ref('shops/$shopId/branding/face.jpg');
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:485:    await storageRef.putData(bytes);
> apps\shopkeeper_app\lib\features\settings\settings_screen.dart:486:    final downloadUrl = await 
storageRef.getDownloadURL();
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:487:
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:488:    await FirebaseFirestore.instance
  apps\shopkeeper_app\lib\features\settings\settings_screen.dart:489:        .collection('shops')
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:303:              authorRole: 
VoiceNoteAuthorRole.bhaiya,
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:304:              durationSeconds: 
result.durationSeconds,
> apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:305:              audioStorageRef: 
'shops/$shopId/voice_notes/$voiceNoteId.m4a',
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:306:              audioSizeBytes: 
result.bytes.length,
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:307:              attachmentType: 
VoiceNoteAttachment.shopLanding,
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:308:              attachmentRefId: shopId,
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:343:// 
=============================================================================
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:344:// B-11: playback card for the current 
greeting voice note.
> apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:345:// Uses VoiceNotePlayerWidget from 
lib_core with Firebase Storage download URL.
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:346:// 
=============================================================================
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:347:
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:348:class _GreetingPlaybackCard extends 
StatefulWidget {
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:408:          .collection('shops')
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:409:          .doc(widget.shopId)
> apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:410:          .collection('voice_notes')
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:411:          .doc(widget.voiceNoteId)
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:412:          .get();
  apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:413:
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:233:                  : VoiceNoteAuthorRole.beta,
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:234:              durationSeconds: 
result.durationSeconds,
> apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:235:              audioStorageRef: 
'shops/$shopId/voice_notes/$voiceNoteId.m4a',
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:236:              audioSizeBytes: 
result.bytes.length,
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:237:              attachmentType: 
VoiceNoteAttachment.project,
  apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:238:              attachmentRefId: projectId,



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Join-Path (Get-Location) '"'.tmp-xdg'); "'$env:CONFIGSTORE_DIR=(Join-Path (Get-Location) '"'.tmp-configstore'); firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test \"cd tools && npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project
2026-05-01T22:46:04.338931Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 3 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:26316) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2982ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:26316) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Join-Path (Get-Location) '"'.tmp-xdg'); "'$env:CONFIGSTORE_DIR=(Join-Path (Get-Location) '"'.tmp-configstore'); firebase emulators:start --only firestore,storage --project yugma-dukaan-rules-test --config firebase.json --debug" in C:\Alok\Business Projects\Almira-Project
2026-05-01T22:46:14.495783Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.4 seconds
Output:
[2026-05-01T22:46:13.546Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:46:13.561Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:46:13.561Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:46:14.177Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:46:14.179Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:40796) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2385ms:
[2026-05-01T22:46:13.546Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:46:13.561Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:46:13.561Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:46:14.177Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:46:14.179Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:40796) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Join-Path (Get-Location) '"'.tmp-xdg'); "'$env:CONFIGSTORE_DIR=(Join-Path (Get-Location) '"'.tmp-configstore'); firebase --version; firebase emulators:start --help | Select-Object -First 60" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1844ms:
15.8.0
Usage: firebase emulators:start [options]

start the local Firebase emulators

Options:
  --only <emulators>           only specific emulators. This is a comma
                               separated list of emulator names. Valid options
                               are:
                               ["apphosting","auth","functions","firestore","database","hosting","pubsub","storage","eventarc","dataconnect","tasks"]
  --inspect-functions [port]   emulate Cloud Functions in debug mode with the
                               node inspector on the given port (9229 if not
                               specified)
  --import [dir]               import emulator data from a previous export (see
                               emulators:export)
  --export-on-exit [dir]       automatically export emulator data
                               (emulators:export) when the emulators make a
                               clean exit (SIGINT), when no dir is provided the
                               location of --import [dir] is used
  --log-verbosity <verbosity>  One of: DEBUG, INFO, QUIET, SILENT.
  -h, --help                   display help for command

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path .firebaserc; if (Test-Path .firebaserc) { Get-Content .firebaserc -Raw }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 366ms:
True
{
  "projects": {
    "default": "yugma-dukaan-dev",
    "dev": "yugma-dukaan-dev",
    "staging": "yugma-dukaan-staging",
    "prod": "yugma-dukaan-prod",
    "production": "yugma-dukaan-prod"
  },
  "targets": {
    "yugma-dukaan-dev": {
      "hosting": {
        "marketing-sunil-trading-company": [
          "yugma-dukaan-dev"
        ]
      }
    },
    "yugma-dukaan-staging": {
      "hosting": {
        "marketing-sunil-trading-company": [
          "yugma-dukaan-staging"
        ]
      }
    },
    "yugma-dukaan-prod": {
      "hosting": {
        "marketing-sunil-trading-company": [
          "yugma-dukaan-prod"
        ]
      }
    }
  },
  "etags": {}
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Raw functions/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 369ms:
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
 succeeded in 1682ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npx jest test/hmac_join_token.test.ts --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2341ms:
PASS test/hmac_join_token.test.ts
  hmac_join_token
    √ mint → verify roundtrip succeeds with matching payload (5 ms)
    √ default TTL is 7 days
    √ custom TTL respected (1 ms)
    √ verify rejects empty as malformed
    √ verify rejects no dot as malformed
    √ verify rejects only dot as malformed
    √ verify rejects empty payload as malformed
    √ verify rejects empty signature as malformed
    √ verify rejects multi-dot token as malformed (defense) (1 ms)
    √ verify rejects tampered payload as bad_signature
    √ verify rejects tampered signature as bad_signature
    √ verify rejects expired token as expired (boundary: now == expiresAt)
    √ verify rejects token from a different secret as bad_signature
    √ mint throws when secret is missing (8 ms)
    √ mint throws when secret is too short (< 32 chars) (1 ms)
    √ verify rejects signature of wrong hex length cleanly (1 ms)
    √ verify rejects payload that does not parse as JSON
    √ verify rejects payload missing required fields (1 ms)
    √ two tokens minted at the same instant produce identical signatures (deterministic)

Test Suites: 1 passed, 1 total
Tests:       19 passed, 19 total
Snapshots:   0 total
Time:        1.079 s, estimated 2 s
Ran all test suites matching /test\\hmac_join_token.test.ts/i.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Join-Path (Get-Location) '"'.tmp-xdg'); "'$env:CONFIGSTORE_DIR=(Join-Path (Get-Location) '"'.tmp-configstore'); firebase emulators:start --only \"firestore,storage\" --project yugma-dukaan-rules-test --config firebase.json --debug" in C:\Alok\Business Projects\Almira-Project
2026-05-01T22:47:14.237701Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.6 seconds
Output:
[2026-05-01T22:47:13.032Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:47:13.048Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:47:13.048Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:47:13.922Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:47:13.924Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[2026-05-01T22:47:13.925Z] Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at Promise.then.versionInt (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:328:34)
    at new Promise (<anonymous>)
    at Object.checkJavaMajorVersion (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:325:12)
    at Object.startAll (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:181:33)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-start.js:34:60
    at Command.actionFn (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-start.js:47:11)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\command.js:266:25
    at process.processTicksAndRejections (node:internal/process/task_queues:103:5)

Error: Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:26572) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2627ms:
[2026-05-01T22:47:13.032Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-01T22:47:13.048Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-01T22:47:13.048Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-01T22:47:13.922Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-01T22:47:13.924Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[2026-05-01T22:47:13.925Z] Error: spawn EPERM
    at ChildProcess.spawn (node:internal/child_process:421:11)
    at Object.spawn (node:child_process:796:9)
    at Promise.then.versionInt (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:328:34)
    at new Promise (<anonymous>)
    at Object.checkJavaMajorVersion (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:325:12)
    at Object.startAll (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:181:33)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-start.js:34:60
    at Command.actionFn (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-start.js:47:11)
    at C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\command.js:266:25
    at process.processTicksAndRejections (node:internal/process/task_queues:103:5)

Error: Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:26572) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$base='"'C:\\Users\\alokt\\AppData\\Roaming\\npm\\node_modules\\firebase-tools\\lib\\emulator'; Get-ChildItem "'$base -Recurse -File | Select-String -Pattern '"'storage.*emulator|9199|/v0/b|app.get\\(\"/\"|cloud-storage' -CaseSensitive:"'$false | Select-Object -First 80 Path,LineNumber,Line' in C:\Alok\Business Projects\Almira-Project
 succeeded in 478ms:

Path                                                                                                      LineNumber Li
                                                                                                                     ne
----                                                                                                      ---------- --
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\constants.js                          16   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\constants.js                          49   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\constants.js                         109 Co
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\constants.js                         110 Co
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js                        605   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js                        606   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js                        612   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js                        617   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json          7   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         15   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         23   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         24   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         32   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         41   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         51   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         61   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         69   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         77   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulatorInfo.json         85   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js              72   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\env.js                                22   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\env.js                                23   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\functionsEmulatorRuntime.js          373   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\functionsEmulatorRuntime.js          376   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\hub.js                                56   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\auth\server.js                        96   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\index.js                       3 ex
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\index.js                      17 cl
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\index.js                      98 ex
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\server.js                     13   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\server.js                     15   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\firebase.js              17   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\firebase.js              18   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\firebase.js              65   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\firebase.js             208   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js                16   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js                17   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js               188   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js               366   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\rules\config.js               16   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\rules\config.js               22   
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\rules\config.js               26   



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content 'C:\\Users\\alokt\\AppData\\Roaming\\npm\\node_modules\\firebase-tools\\lib\\emulator\\storage\\server.js' -TotalCount 220; Write-Output '--- firebase api routes ---'; Get-Content 'C:\\Users\\alokt\\AppData\\Roaming\\npm\\node_modules\\firebase-tools\\lib\\emulator\\storage\\apis\\firebase.js' -TotalCount 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1748ms:
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.createApp = createApp;
const cors = require("cors");
const express = require("express");
const emulatorLogger_1 = require("../emulatorLogger");
const types_1 = require("../types");
const bodyParser = require("body-parser");
const gcloud_1 = require("./apis/gcloud");
const firebase_1 = require("./apis/firebase");
const errors_1 = require("../auth/errors");
function createApp(defaultProjectId, emulator) {
    const { storageLayer } = emulator;
    const app = express();
    emulatorLogger_1.EmulatorLogger.forEmulator(types_1.Emulators.STORAGE).log("DEBUG", `Temp file directory for storage emulator: ${storageLayer.dirPath}`);
    app.use("/", (req, res, next) => {
        if (req.headers["access-control-request-private-network"]) {
            res.setHeader("access-control-allow-private-network", "true");
        }
        next();
    });
    app.use(cors({
        origin: true,
        exposedHeaders: [
            "content-type",
            "x-firebase-storage-version",
            "X-Goog-Upload-Size-Received",
            "x-goog-upload-url",
            "x-goog-upload-command",
            "x-gupload-uploadid",
            "x-goog-upload-header-content-length",
            "x-goog-upload-header-content-type",
            "x-goog-upload-protocol",
            "x-goog-upload-status",
            "x-goog-upload-chunk-granularity",
            "x-goog-upload-control-url",
        ],
    }));
    app.use(bodyParser.raw({ limit: "130mb", type: "application/x-www-form-urlencoded" }));
    app.use(bodyParser.raw({ limit: "130mb", type: "multipart/related" }));
    app.use(express.json({
        type: ["application/json"],
    }));
    app.post("/internal/export", async (req, res) => {
        const initiatedBy = req.body.initiatedBy || "unknown";
        const path = req.body.path;
        if (!path) {
            res.status(400).send("Export request body must include 'path'.");
            return;
        }
        await storageLayer.export(path, { initiatedBy });
        res.sendStatus(200);
    });
    app.put("/internal/setRules", async (req, res) => {
        const rulesRaw = req.body.rules;
        if (!(rulesRaw && Array.isArray(rulesRaw.files) && rulesRaw.files.length > 0)) {
            res.status(400).json({
                message: "Request body must include 'rules.files' array",
            });
            return;
        }
        const { files } = rulesRaw;
        function parseRulesFromFiles(files) {
            if (files.length === 1) {
                const file = files[0];
                if (!isRulesFile(file)) {
                    throw new errors_1.InvalidArgumentError("Each member of 'rules.files' array must contain 'name' and 'content'");
                }
                return { name: file.name, content: file.content };
            }
            const rules = [];
            for (const file of files) {
                if (!isRulesFile(file) || !file.resource) {
                    throw new errors_1.InvalidArgumentError("Each member of 'rules.files' array must contain 'name', 'content', and 'resource'");
                }
                rules.push({ resource: file.resource, rules: { name: file.name, content: file.content } });
            }
            return rules;
        }
        let rules;
        try {
            rules = parseRulesFromFiles(files);
        }
        catch (err) {
            if (err instanceof errors_1.InvalidArgumentError) {
                res.status(400).json({ message: err.message });
                return;
            }
            throw err;
        }
        const issues = await emulator.replaceRules(rules);
        if (issues.errors.length > 0) {
            res.status(400).json({
                message: "There was an error updating rules, see logs for more details",
            });
            return;
        }
        res.status(200).json({
            message: "Rules updated successfully",
        });
    });
    app.post("/internal/reset", (req, res) => {
        emulator.reset();
        res.sendStatus(200);
    });
    app.use("/v0", (0, firebase_1.createFirebaseEndpoints)(emulator));
    app.use("/", (0, gcloud_1.createCloudEndpoints)(emulator));
    return Promise.resolve(app);
}
function isRulesFile(file) {
    return (typeof file.name === "string" && typeof file.content === "string");
}
--- firebase api routes ---
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.createFirebaseEndpoints = createFirebaseEndpoints;
const emulatorLogger_1 = require("../../emulatorLogger");
const types_1 = require("../../types");
const uuid = require("uuid");
const metadata_1 = require("../metadata");
const express_1 = require("express");
const shared_1 = require("./shared");
const registry_1 = require("../../registry");
const multipart_1 = require("../multipart");
const errors_1 = require("../errors");
const upload_1 = require("../upload");
const request_1 = require("../../shared/request");
function createFirebaseEndpoints(emulator) {
    const firebaseStorageAPI = (0, express_1.Router)();
    const { storageLayer, uploadService } = emulator;
    if (process.env.STORAGE_EMULATOR_DEBUG) {
        firebaseStorageAPI.use((req, res, next) => {
            console.log("--------------INCOMING FIREBASE REQUEST--------------");
            console.log(`${req.method.toUpperCase()} ${req.path}`);
            console.log("-- query:");
            console.log(JSON.stringify(req.query, undefined, 2));
            console.log("-- headers:");
            console.log(JSON.stringify(req.headers, undefined, 2));
            console.log("-- body:");
            if (req.body instanceof Buffer) {
                console.log(`Buffer of ${req.body.length}`);
            }
            else if (req.body) {
                console.log(req.body);
            }
            else {
                console.log("Empty body (could be stream)");
            }
            const resJson = res.json.bind(res);
            res.json = (...args) => {
                console.log("-- response:");
                args.forEach((data) => console.log(JSON.stringify(data, undefined, 2)));
                return resJson.call(res, ...args);
            };
            const resSendStatus = res.sendStatus.bind(res);
            res.sendStatus = (status) => {
                console.log("-- response status:");
                console.log(status);
                return resSendStatus.call(res, status);
            };
            const resStatus = res.status.bind(res);
            res.status = (status) => {
                console.log("-- response status:");
                console.log(status);
                return resStatus.call(res, status);
            };
            next();
        });
    }
    firebaseStorageAPI.use(/.*\/b\/(.+?)\/.*/, (req, res, next) => {
        const bucketId = req.params[0];
        storageLayer.createBucket(bucketId);
        if (!emulator.rulesManager.getRuleset(bucketId)) {
            emulatorLogger_1.EmulatorLogger.forEmulator(types_1.Emulators.STORAGE).log("WARN", "Permission denied because no Storage ruleset is currently loaded, check your rules for syntax errors.");
            return res.status(403).json({
                error: {
                    code: 403,
                    message: "Permission denied. Storage Emulator has no loaded ruleset.",
                },
            });
        }
        next();
    });
    firebaseStorageAPI.get("/b/:bucketId/o/:objectId", async (req, res) => {
        let metadata;
        let data;
        try {
            ({ metadata, data } = await storageLayer.getObject({
                bucketId: req.params.bucketId,
                decodedObjectId: decodeURIComponent(req.params.objectId),
                authorization: req.header("authorization"),
                downloadToken: req.query.token?.toString(),
            }));
        }
        catch (err) {
            if (err instanceof errors_1.NotFoundError) {
                return res.sendStatus(404);
            }
            else if (err instanceof errors_1.ForbiddenError) {
                return res.status(403).json({
                    error: {
                        code: 403,
                        message: `Permission denied. No READ permission.`,
                    },
                });
            }
            throw err;
        }
        if (metadata.downloadTokens.length === 0) {
            metadata.addDownloadToken(true);
        }
        if (req.query.alt === "media") {
            return (0, shared_1.sendFileBytes)(metadata, data, req, res);
        }
        return res.json(new metadata_1.OutgoingFirebaseMetadata(metadata));
    });
    firebaseStorageAPI.get("/b/:bucketId/o", async (req, res) => {
        const maxResults = req.query.maxResults?.toString();
        let listResponse;
        let prefix = "";
        if (req.query.prefix) {
            prefix = req.query.prefix.toString();
            if (prefix.charAt(prefix.length - 1) !== "/") {
                return res.status(400).json({
                    error: {
                        code: 400,
                        message: "The prefix parameter is required to be empty or ends with a single / character.",
                    },
                });
            }
        }
        try {
            listResponse = await storageLayer.listObjects({

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path 'C:\\Users\\alokt\\AppData\\Roaming\\npm\\node_modules\\firebase-tools\\lib\\emulator\\storage\\apis\\gcloud.js' -Pattern 'get\\(\"/\"|get\\(\"/b|createCloudEndpoints|sendStatus\\(200' -Context 2,3 | Select-Object -First 100" in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:

  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:1:"use strict";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:2:Object.definePro
perty(exports, "__esModule", { value: true });
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:3:exports.createCl
oudEndpoints = createCloudEndpoints;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:4:const express_1 
= require("express");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:5:const types_1 = 
require("../../types");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:6:const 
metadata_1 = require("../metadata");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:12:const errors_1 
= require("../errors");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:13:const 
request_1 = require("../../shared/request");
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:14:function 
createCloudEndpoints(emulator) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:15:    const 
gcloudStorageAPI = (0, express_1.Router)();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:16:    const { 
adminStorageLayer, uploadService } = emulator;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:17:    if 
(process.env.STORAGE_EMULATOR_DEBUG) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:58:        next();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:59:    });
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:60:    
gcloudStorageAPI.get("/b", async (req, res) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:61:        
res.json({
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:62:            
kind: "storage#buckets",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:63:            
items: await adminStorageLayer.listBuckets(),
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:239:            
uploadUrl.searchParams.set("uploadType", "resumable");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:240:            
uploadUrl.searchParams.set("upload_id", upload.id);
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:241:            
return res.header("location", uploadUrl.toString()).sendStatus(200);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:242:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:243:        async 
function finalizeOneShotUpload(upload) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\apis\gcloud.js:244:            
let metadata;



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content .github/workflows/ci-cross-tenant-test.yml | ForEach-Object { $i++; if ($i -ge 83 -and $i -le 96) { '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 403ms:
  83:           # The @firebase/rules-unit-testing library handles auth simulation
  84:           # internally â€” no separate auth emulator required.
  85:           firestore_ready=0
  86:           storage_ready=0
  87:           for i in $(seq 1 180); do
  88:             if [ "$firestore_ready" -ne 1 ] && curl -sf http://127.0.0.1:8080 > /dev/null 2>&1; then
  89:               echo "Firestore emulator ready (after ${i}s)"
  90:               firestore_ready=1
  91:             fi
  92:             if [ "$storage_ready" -ne 1 ] && curl -sf http://127.0.0.1:9199 > /dev/null 2>&1; then
  93:               echo "Storage emulator ready (after ${i}s)"
  94:               storage_ready=1
  95:             fi
  96:             if [ "$firestore_ready" -eq 1 ] && [ "$storage_ready" -eq 1 ]; then

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem 'C:\\Users\\alokt\\AppData\\Roaming\\npm\\node_modules\\firebase-tools' -Recurse -File | Select-String -Pattern 'firestore.get\\(' -CaseSensitive:"'$false | Select-Object -First 50 Path,LineNumber,Line' in C:\Alok\Business Projects\Almira-Project
 succeeded in 7429ms:

Path                                                                                                LineNumber Line    
----                                                                                                ---------- ----    
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\templates\init\storage\storage.rules          4 // al...



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content 'C:\\Users\\alokt\\AppData\\Roaming\\npm\\node_modules\\firebase-tools\\templates\\init\\storage\\storage.rules'" in C:\Alok\Business Projects\Almira-Project
 succeeded in 360ms:
rules_version = '2';

// Craft rules based on data in your Firestore database
// allow write: if firestore.get(
//    /databases/(default)/documents/users/$(request.auth.uid)).data.isAdmin;
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if false;
    }
  }
}

codex
The new CI readiness check for the Storage emulator uses an endpoint that does not report healthy with a 2xx response, so the workflow will fail before running the added tests.

Review comment:

- [P1] Poll a valid Storage emulator endpoint — C:/Alok/Business Projects/Almira-Project/.github/workflows/ci-cross-tenant-test.yml:92-92
  When the Storage emulator is healthy it does not return a 2xx response from `/` (its routes are under endpoints such as `/b` and `/v0/...`), so `curl -f http://127.0.0.1:9199` keeps failing and `storage_ready` never becomes `1`. This makes the TS rules CI job time out before the tests run whenever Storage is enabled; poll a real 2xx health/list endpoint or the emulator hub instead.
2026-05-01T22:49:38.988169Z ERROR codex_core::session: failed to record rollout items: thread 019de5b5-d3ae-71b1-9ad3-43a3e95154b8 not found
2026-05-01T22:49:39.035670Z ERROR codex_core::session: failed to record rollout items: thread 019de5b5-d32d-7b70-a886-93f11a8e58d0 not found
The new CI readiness check for the Storage emulator uses an endpoint that does not report healthy with a 2xx response, so the workflow will fail before running the added tests.

Review comment:

- [P1] Poll a valid Storage emulator endpoint — C:/Alok/Business Projects/Almira-Project/.github/workflows/ci-cross-tenant-test.yml:92-92
  When the Storage emulator is healthy it does not return a 2xx response from `/` (its routes are under endpoints such as `/b` and `/v0/...`), so `curl -f http://127.0.0.1:9199` keeps failing and `storage_ready` never becomes `1`. This makes the TS rules CI job time out before the tests run whenever Storage is enabled; poll a real 2xx health/list endpoint or the emulator hub instead.
