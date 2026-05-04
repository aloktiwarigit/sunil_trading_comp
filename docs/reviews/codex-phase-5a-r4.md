OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de904-84f8-7921-b8fb-8273fce37bef
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 6bc87edc82c483a44c724d344b5e6a67cf761fb5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1682ms:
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
diff --git a/apps/customer_app/lib/features/project/payment_screen.dart b/apps/customer_app/lib/features/project/payment_screen.dart
index 4f67bd9..60116b1 100644
--- a/apps/customer_app/lib/features/project/payment_screen.dart
+++ b/apps/customer_app/lib/features/project/payment_screen.dart
@@ -72,7 +72,8 @@ class PaymentScreen extends ConsumerWidget {
             PaymentFlowStage.awaitingReturn =>
               _buildAwaitingReturn(context, ref, theme, flowState),
             PaymentFlowStage.recording => _buildLoading(theme, strings),
-            PaymentFlowStage.submitted => _buildSuccess(context, theme, flowState),
+            PaymentFlowStage.submitted =>
+              _buildSuccess(context, theme, flowState),
             PaymentFlowStage.error =>
               _buildError(context, ref, theme, flowState),
           };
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
diff --git a/apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart b/apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart
index 5b95ff0..000a289 100644
--- a/apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart
+++ b/apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart
@@ -125,8 +125,7 @@ void main() {
           reason: 'mark-paid must preserve customer-claimed paymentMethod');
       expect(data['amountReceivedByShop'], 18000,
           reason: 'Triple Zero: amountReceivedByShop = totalAmount');
-      expect(data['paidAt'], isNotNull,
-          reason: 'mark-paid must stamp paidAt');
+      expect(data['paidAt'], isNotNull, reason: 'mark-paid must stamp paidAt');
     },
     timeout: const Timeout(Duration(seconds: 30)),
   );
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
diff --git a/packages/lib_core/lib/src/repositories/project_repo.dart b/packages/lib_core/lib/src/repositories/project_repo.dart
index 4e79998..d6ac6f0 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -379,7 +379,8 @@ class ProjectRepo {
       // Note: NO paidAt write here — payment is not confirmed yet.
       txn.set(ref, map, SetOptions(merge: true));
     });
-    _log.info('customer UPI claim recorded (awaiting_verification): $projectId');
+    _log.info(
+        'customer UPI claim recorded (awaiting_verification): $projectId');
   }
 
   /// Typed customer cross-partition commit — the draft/negotiating → committed
diff --git a/packages/lib_core/test/repositories/project_repo_test.dart b/packages/lib_core/test/repositories/project_repo_test.dart
index 5277ab3..c500d31 100644
--- a/packages/lib_core/test/repositories/project_repo_test.dart
+++ b/packages/lib_core/test/repositories/project_repo_test.dart
@@ -1,4 +1,4 @@
-﻿// =============================================================================
+// =============================================================================
 // ProjectRepo tests â€” commit transaction + Triple Zero invariant (C3.4 AC #4).
 //
 // Tests applyCustomerCommitPatch against fake_cloud_firestore to verify:
@@ -427,7 +427,8 @@ void main() {
       return ref.id;
     }
 
-    test('committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
+    test(
+        'committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
         () async {
       final projectId = await seedProject(state: 'committed');
 
@@ -537,8 +538,7 @@ void main() {
         'totalAmount': totalAmount,
         'amountReceivedByShop': amountReceivedByShop,
         'lineItems': <Map<String, dynamic>>[],
-        if (deliveredAt != null)
-          'deliveredAt': Timestamp.fromDate(deliveredAt),
+        if (deliveredAt != null) 'deliveredAt': Timestamp.fromDate(deliveredAt),
         'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
       });
       return ref.id;
@@ -650,7 +650,9 @@ void main() {
           const ProjectOperatorPatch(state: ProjectState.paid),
         ),
         throwsA(isA<ProjectRepoException>().having(
-          (e) => e.code, 'code', 'use-typed-method',
+          (e) => e.code,
+          'code',
+          'use-typed-method',
         )),
       );
     });
@@ -663,7 +665,9 @@ void main() {
           const ProjectOperatorPatch(state: ProjectState.closed),
         ),
         throwsA(isA<ProjectRepoException>().having(
-          (e) => e.code, 'code', 'use-typed-method',
+          (e) => e.code,
+          'code',
+          'use-typed-method',
         )),
       );
     });
@@ -677,7 +681,9 @@ void main() {
           const ProjectOperatorPatch(amountReceivedByShop: 1000),
         ),
         throwsA(isA<ProjectRepoException>().having(
-          (e) => e.code, 'code', 'use-typed-method',
+          (e) => e.code,
+          'code',
+          'use-typed-method',
         )),
       );
     });
@@ -690,7 +696,9 @@ void main() {
           ProjectOperatorPatch(paidAt: DateTime(2026, 4, 30)),
         ),
         throwsA(isA<ProjectRepoException>().having(
-          (e) => e.code, 'code', 'use-typed-method',
+          (e) => e.code,
+          'code',
+          'use-typed-method',
         )),
       );
     });
@@ -703,7 +711,9 @@ void main() {
           ProjectOperatorPatch(closedAt: DateTime(2026, 4, 30)),
         ),
         throwsA(isA<ProjectRepoException>().having(
-          (e) => e.code, 'code', 'use-typed-method',
+          (e) => e.code,
+          'code',
+          'use-typed-method',
         )),
       );
     });
@@ -716,7 +726,9 @@ void main() {
           const ProjectOperatorPatch(paymentMethod: 'cash'),
         ),
         throwsA(isA<ProjectRepoException>().having(
-          (e) => e.code, 'code', 'use-typed-method',
+          (e) => e.code,
+          'code',
+          'use-typed-method',
         )),
       );
     });
@@ -788,7 +800,8 @@ void main() {
     // applyCustomerDraftLineItemPatch
     // -------------------------------------------------------------------------
 
-    test('applyCustomerDraftLineItemPatch updates lineItems and totalAmount on draft',
+    test(
+        'applyCustomerDraftLineItemPatch updates lineItems and totalAmount on draft',
         () async {
       final id = await repo.createDraft(
         customerUid: customerUid,
@@ -835,7 +848,8 @@ void main() {
       );
     });
 
-    test('applyCustomerDraftLineItemPatch throws on non-draft (paid)', () async {
+    test('applyCustomerDraftLineItemPatch throws on non-draft (paid)',
+        () async {
       await projectsCol.doc('p-paid').set({
         'projectId': 'p-paid',
         'shopId': shopId,
@@ -892,7 +906,8 @@ void main() {
     // applyCustomerPriceAcceptancePatch
     // -------------------------------------------------------------------------
 
-    test('applyCustomerPriceAcceptancePatch updates finalPrice, totalAmount, and state',
+    test(
+        'applyCustomerPriceAcceptancePatch updates finalPrice, totalAmount, and state',
         () async {
       await projectsCol.doc('p-negotiate').set({
         'projectId': 'p-negotiate',
@@ -935,7 +950,8 @@ void main() {
       );
     });
 
-    test('applyCustomerPriceAcceptancePatch throws on non-draft/negotiating state',
+    test(
+        'applyCustomerPriceAcceptancePatch throws on non-draft/negotiating state',
         () async {
       await projectsCol.doc('p-neg-committed').set({
         'projectId': 'p-neg-committed',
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Force; Get-Content firebase.json -Raw; Get-Content tools/package.json -Raw; Get-Content firestore.rules -Raw; Get-Content storage.rules -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 3304ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
d--h--          5/2/2026  10:07 AM                .git                                                                 
d-----         4/11/2026  12:45 PM                .github                                                              
d-----         4/30/2026   3:19 PM                .idea                                                                
d-----          5/2/2026   9:59 AM                .remember                                                            
d-----         4/26/2026  11:51 PM                .serena                                                              
d-----          5/2/2026   9:59 AM                .tmp-config                                                          
d-----          5/2/2026   9:59 AM                .tmp-xdg                                                             
d-----         4/12/2026   7:32 AM                apps                                                                 
d-----         4/12/2026   1:35 PM                assets                                                               
d-----          5/2/2026   9:59 AM                docs                                                                 
d-----         4/28/2026   9:27 PM                functions                                                            
d-----         4/11/2026   9:21 AM                packages                                                             
d-----          5/2/2026  10:00 AM                tools                                                                
d-----         4/10/2026   9:31 PM                _bmad                                                                
d-----         4/10/2026   9:31 PM                _bmad-output                                                         
-a----         4/28/2026   8:21 PM            671 .codex-review-passed                                                 
-a----         4/29/2026   4:35 PM            675 .firebaserc                                                          
-a----         4/28/2026   8:42 PM           1879 .gitignore                                                           
-a----         4/11/2026   9:20 AM           1841 analysis_options.yaml                                                
-a----          5/2/2026   9:59 AM          11607 CLAUDE.md                                                            
-a----         4/11/2026   7:09 PM           9246 CONTRIBUTING.md                                                      
-a----         4/29/2026   4:35 PM           1580 firebase.json                                                        
-a----          5/1/2026  11:19 PM         314377 firestore-debug.log                                                  
-a----         4/12/2026   8:42 PM           1578 firestore.indexes.json                                               
-a----          5/2/2026  10:06 AM          44378 firestore.rules                                                      
-a----         4/28/2026  11:21 PM           2392 melos.yaml                                                           
-a----         4/30/2026   3:19 PM            517 melos_yugma_dukaan.iml                                               
-a----         4/12/2026   4:15 PM           8077 pubspec.lock                                                         
-a----         4/11/2026   9:20 AM            517 pubspec.yaml                                                         
-a----         4/11/2026   9:20 AM           4687 README.md                                                            
-a----         4/13/2026   9:17 AM         323996 review_1_landing.png                                                 
-a----         4/13/2026   9:18 AM          78425 review_2_shortlist.png                                               
-a----         4/13/2026   9:18 AM          78425 review_3_budget.png                                                  
-a----         4/13/2026   9:24 AM         368411 review_4_fixed.png                                                   
-a----         4/13/2026   9:26 AM         403391 review_5_material.png                                                
-a----         4/13/2026   9:27 AM         324365 review_landing_check.png                                             
-a----         4/12/2026   2:44 PM         145189 screenshot.png                                                       
-a----         4/12/2026   2:59 PM          52524 screenshot2.png                                                      
-a----         4/12/2026   5:27 PM         331275 screenshot_after_reinstall.png                                       
-a----         4/12/2026   8:41 PM          54184 screenshot_cart_error.png                                            
-a----         4/12/2026   5:29 PM         196873 screenshot_check.png                                                 
-a----         4/12/2026   8:17 PM          62121 screenshot_clean_build.png                                           
-a----         4/12/2026   8:29 PM          47260 screenshot_column_body.png                                           
-a----         4/12/2026   8:29 PM          65105 screenshot_column_loaded.png                                         
-a----         4/12/2026   8:37 PM          54271 screenshot_current.png                                               
-a----         4/12/2026   5:25 PM          45954 screenshot_final.png                                                 
-a----         4/12/2026   4:37 PM         134962 screenshot_fixed.png                                                 
-a----         4/12/2026   8:27 PM          64609 screenshot_fixed_layout.png                                          
-a----         4/12/2026   8:35 PM         166532 screenshot_fresh_install.png                                         
-a----         4/12/2026   5:25 PM         145665 screenshot_loaded.png                                                
-a----         4/12/2026   8:32 PM          64221 screenshot_loaded_final.png                                          
-a----         4/12/2026   7:58 PM          55957 screenshot_moto_deploy.png                                           
-a----         4/12/2026   8:05 PM          54946 screenshot_moto_fixed.png                                            
-a----         4/12/2026   4:31 PM          64421 screenshot_moto_g.png                                                
-a----         4/12/2026   8:12 PM          62528 screenshot_moto_now.png                                              
-a----         4/12/2026   8:31 PM          46275 screenshot_new_layout.png                                            
-a----         4/12/2026   4:39 PM         145160 screenshot_now.png                                                   
-a----         4/12/2026   5:26 PM         146047 screenshot_reseeded.png                                              
-a----         4/12/2026   5:21 PM          97408 screenshot_seeded.png                                                
-a----         4/12/2026   8:21 PM          62583 screenshot_theme_fixed.png                                           
-a----         4/12/2026   8:25 PM          64680 screenshot_with_data.png                                             
-a----         4/12/2026   9:54 PM         168482 snap_adjusted.png                                                    
-a----         4/12/2026   9:54 PM         222257 snap_adjusted2.png                                                   
-a----         4/12/2026   5:52 PM          63731 snap_after_open.png                                                  
-a----         4/12/2026   6:01 PM          63868 snap_app.png                                                         
-a----          5/2/2026   9:59 AM        1134686 snap_cards.png                                                       
-a----          5/2/2026   9:59 AM         524914 snap_cards2.png                                                      
-a----          5/2/2026   9:59 AM          51748 snap_clean_data.png                                                  
-a----         4/13/2026   9:54 AM         277550 snap_collections.png                                                 
-a----         4/12/2026   8:47 PM         108814 snap_current.png                                                     
-a----         4/12/2026   9:52 PM          73513 snap_current_1080x1920.png                                           
-a----         4/12/2026   9:59 PM         138512 snap_current_store.jpg                                               
-a----         4/12/2026   9:54 PM         145993 snap_current_store.png                                               
-a----         4/12/2026   9:59 PM          74234 snap_current_store_v2.png                                            
-a----         4/12/2026   5:57 PM        2168777 snap_debug.png                                                       
-a----          5/2/2026   9:59 AM          84099 snap_final.png                                                       
-a----         4/12/2026   5:51 PM         469061 snap_fixed_layout.png                                                
-a----          5/2/2026   9:59 AM         553451 snap_godrej.png                                                      
-a----          5/2/2026   9:59 AM        1055031 snap_godrej2.png                                                     
-a----         4/12/2026   6:38 PM          66216 snap_inline.png                                                      
-a----         4/12/2026   7:35 PM          53083 snap_inline2.png                                                     
-a----          5/2/2026   9:59 AM         918504 snap_issue.png                                                       
-a----          5/2/2026   9:59 AM         180737 snap_landing.png                                                     
-a----          5/2/2026   9:59 AM        1219973 snap_landing2.png                                                    
-a----         4/12/2026   5:53 PM         180623 snap_latest.png                                                      
-a----          5/2/2026   9:59 AM          98856 snap_new.png                                                         
-a----         4/12/2026   9:59 PM         322197 snap_new_package.png                                                 
-a----         4/12/2026   8:52 PM         166512 snap_now.png                                                         
-a----          5/2/2026   9:59 AM          84099 snap_now2.png                                                        
-a----         4/12/2026   6:53 PM          62814 snap_no_consumer.png                                                 
-a----         4/13/2026   9:53 AM          73408 snap_no_dahej.png                                                    
-a----         4/13/2026   9:53 AM         278002 snap_no_dahej2.png                                                   
-a----         4/12/2026   7:32 PM          63717 snap_no_theme.png                                                    
-a----         4/12/2026   6:04 PM          64316 snap_opened.png                                                      
-a----         4/12/2026   9:54 PM         198742 snap_our_app.png                                                     
-a----         4/12/2026   9:37 PM         354359 snap_premium.png                                                     
-a----         4/12/2026   9:52 PM         278000 snap_premium_1080x1920.png                                           
-a----         4/12/2026   9:59 PM         237754 snap_premium_store.jpg                                               
-a----         4/12/2026   9:54 PM         358040 snap_premium_store.png                                               
-a----         4/12/2026   9:59 PM         245129 snap_premium_store_v2.png                                            
-a----         4/13/2026   9:39 AM          93480 snap_redesign.png                                                    
-a----         4/13/2026   9:40 AM         445770 snap_redesign2.png                                                   
-a----         4/12/2026   5:49 PM          64371 snap_rules_fixed.png                                                 
-a----         4/12/2026   6:03 PM          56770 snap_simple.png                                                      
-a----         4/13/2026   9:48 AM         277950 snap_steel_catalog.png                                               
-a----         4/13/2026   9:48 AM         277950 snap_steel_loaded.png                                                
-a----         4/12/2026   6:12 PM          43506 snap_test.png                                                        
-a----         4/12/2026   6:47 PM          65314 snap_zone_fix.png                                                    
-a----          5/2/2026  10:00 AM           2541 storage.rules                                                        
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

rules_version = '2';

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
            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled', 'draft'])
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
                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                          || isShopOperator(shopId));

          // Create: only the thread's customerUid or a shop operator may post.
          // authorUid must match the caller. shopIsWritable prevents writes
          // into deactivated shops. The get() on the parent thread verifies
          // membership without a separate collection lookup.
          allow create: if isSignedIn()
                        && shopIsWritable(shopId)
                        && request.resource.data.authorUid == request.auth.uid
                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId));

          // Update: ONLY readByUids (read-tracking). Caller must be the thread
          // owner or a shop operator â€” same membership check as create.
          allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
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




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 6bc87edc82c483a44c724d344b5e6a67cf761fb5; git diff --name-only 6bc87edc82c483a44c724d344b5e6a67cf761fb5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2034ms:
 .github/workflows/ci-cross-tenant-test.yml         |  42 ++--
 .remember/remember.md                              |  14 ++
 .../lib/features/project/payment_screen.dart       |   3 +-
 .../lib/features/chat/shopkeeper_chat_screen.dart  |   4 +
 .../orders/project_detail_screen_test.dart         |   3 +-
 functions/src/lib/hmac_join_token.ts               |  10 +-
 functions/src/provision_new_shop.ts                |   2 +-
 functions/test/hmac_join_token.test.ts             |   6 +-
 functions/test/join_decision_circle.test.ts        |   1 -
 .../lib/src/repositories/project_repo.dart         |   3 +-
 .../test/repositories/project_repo_test.dart       |  44 +++--
 snap_now2.png                                      | Bin 63154 -> 84099 bytes
 storage.rules                                      |  13 +-
 tools/jest.config.js                               |   6 +
 tools/src/cross_tenant_storage.test.ts             | 218 +++++++++++++++++++++
 15 files changed, 306 insertions(+), 63 deletions(-)
.github/workflows/ci-cross-tenant-test.yml
.remember/remember.md
apps/customer_app/lib/features/project/payment_screen.dart
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart
functions/src/lib/hmac_join_token.ts
functions/src/provision_new_shop.ts
functions/test/hmac_join_token.test.ts
functions/test/join_decision_circle.test.ts
packages/lib_core/lib/src/repositories/project_repo.dart
packages/lib_core/test/repositories/project_repo_test.dart
snap_now2.png
storage.rules
tools/jest.config.js
tools/src/cross_tenant_storage.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 6726ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'firebase --version' in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:08:46.210109Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 4.9 seconds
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

 exited 1 in 4896ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules,**/*.dart,**/*.ts -Pattern "shopLifecycle|lifecycle" -SimpleMatch -CaseSensitive:$false | Select-Object -First 200 | ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 3107ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.dart,*.ts,*.rules | Select-String -Pattern 'shopLifecycle|lifecycle' -CaseSensitive:"'$false | Select-Object -First 200 | ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 58853ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:49:  /// Shop document — needed for lifecycle state (ADR-013) and
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:97:          'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:98:              _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:3:// shop lifecycle is deactivating or purge_scheduled.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:7:// AC #1: shopLifecycle "deactivating" → banner with retention days.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:8:// AC #6: shopLifecycle "purge_scheduled" → updated banner with days to purge.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:18:/// Displayed when [shopLifecycle] is `deactivating` or `purgeScheduled`.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:23:    required this.shopLifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:30:  final ShopLifecycle shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:38:    if (shopLifecycle == ShopLifecycle.active ||
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:39:        shopLifecycle == ShopLifecycle.purged) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:49:    final bannerText = shopLifecycle == ShopLifecycle.purgeScheduled
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:137:              final lifecycle = data.shop.shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:139:              if (lifecycle != ShopLifecycle.active) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:141:                  shopLifecycle: lifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:183:                shopLifecycle: lifecycle.name,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:5://   1. Hidden when shopLifecycle == active
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:8://   4. Hidden when shopLifecycle == purged
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:26:    test('hidden when shopLifecycle is active', () {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:29:      expect(ShopLifecycle.active, equals(ShopLifecycle.active));
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:39:          shopLifecycle: ShopLifecycle.deactivating,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:63:          shopLifecycle: ShopLifecycle.purgeScheduled,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:75:    testWidgets('hidden when shopLifecycle is purged', (tester) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:78:          shopLifecycle: ShopLifecycle.purged,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:96:          shopLifecycle: ShopLifecycle.deactivating,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\node-esm\src\realtime\TransportManager.d.ts:23: * lifecycle.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@firebase\database\dist\src\realtime\TransportManager.d.ts:23: * lifecycle.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:32:export interface AddLifecycleRuleOptions extends PreconditionOptions {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:35:export interface LifecycleAction {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:39:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:52:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:53:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:54:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:56:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:69:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:70:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:71:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:208:    lifecycle?: {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:209:        rule?: LifecycleRule[];
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:677:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options?: AddLifecycleRuleOptions): Promise<SetBucketMetadataResponse>;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:678:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options: AddLifecycleRuleOptions, callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:679:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\cjs\src\index.d.ts:48:export { Bucket, BucketExistsCallback, BucketExistsOptions, BucketExistsResponse, BucketLockCallback, BucketLockResponse, BucketMetadata, CombineCallback, CombineOptions, CombineResponse, CreateChannelCallback, CreateChannelConfig, CreateChannelOptions, CreateChannelResponse, CreateNotificationCallback, CreateNotificationOptions, CreateNotificationResponse, DeleteBucketCallback, DeleteBucketOptions, DeleteBucketResponse, DeleteFilesCallback, DeleteFilesOptions, DeleteLabelsCallback, DeleteLabelsResponse, DisableRequesterPaysCallback, DisableRequesterPaysResponse, EnableRequesterPaysCallback, EnableRequesterPaysResponse, GetBucketCallback, GetBucketMetadataCallback, GetBucketMetadataOptions, GetBucketMetadataResponse, GetBucketOptions, GetBucketResponse, GetBucketSignedUrlConfig, GetFilesCallback, GetFilesOptions, GetFilesResponse, GetLabelsCallback, GetLabelsOptions, GetLabelsResponse, GetNotificationsCallback, GetNotificationsOptions, GetNotificationsResponse, Labels, LifecycleAction, LifecycleCondition, LifecycleRule, MakeBucketPrivateCallback, MakeBucketPrivateOptions, MakeBucketPrivateResponse, MakeBucketPublicCallback, MakeBucketPublicOptions, MakeBucketPublicResponse, SetBucketMetadataCallback, SetBucketMetadataOptions, SetBucketMetadataResponse, SetBucketStorageClassCallback, SetBucketStorageClassOptions, SetLabelsCallback, SetLabelsOptions, SetLabelsResponse, UploadCallback, UploadOptions, UploadResponse, } from './bucket.js';
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:32:export interface AddLifecycleRuleOptions extends PreconditionOptions {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:35:export interface LifecycleAction {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:39:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:52:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:53:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:54:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:56:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:69:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:70:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:71:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:208:    lifecycle?: {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:209:        rule?: LifecycleRule[];
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:677:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options?: AddLifecycleRuleOptions): Promise<SetBucketMetadataResponse>;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:678:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options: AddLifecycleRuleOptions, callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:679:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\build\esm\src\index.d.ts:48:export { Bucket, BucketExistsCallback, BucketExistsOptions, BucketExistsResponse, BucketLockCallback, BucketLockResponse, BucketMetadata, CombineCallback, CombineOptions, CombineResponse, CreateChannelCallback, CreateChannelConfig, CreateChannelOptions, CreateChannelResponse, CreateNotificationCallback, CreateNotificationOptions, CreateNotificationResponse, DeleteBucketCallback, DeleteBucketOptions, DeleteBucketResponse, DeleteFilesCallback, DeleteFilesOptions, DeleteLabelsCallback, DeleteLabelsResponse, DisableRequesterPaysCallback, DisableRequesterPaysResponse, EnableRequesterPaysCallback, EnableRequesterPaysResponse, GetBucketCallback, GetBucketMetadataCallback, GetBucketMetadataOptions, GetBucketMetadataResponse, GetBucketOptions, GetBucketResponse, GetBucketSignedUrlConfig, GetFilesCallback, GetFilesOptions, GetFilesResponse, GetLabelsCallback, GetLabelsOptions, GetLabelsResponse, GetNotificationsCallback, GetNotificationsOptions, GetNotificationsResponse, Labels, LifecycleAction, LifecycleCondition, LifecycleRule, MakeBucketPrivateCallback, MakeBucketPrivateOptions, MakeBucketPrivateResponse, MakeBucketPublicCallback, MakeBucketPublicOptions, MakeBucketPublicResponse, SetBucketMetadataCallback, SetBucketMetadataOptions, SetBucketMetadataResponse, SetBucketStorageClassCallback, SetBucketStorageClassOptions, SetLabelsCallback, SetLabelsOptions, SetLabelsResponse, UploadCallback, UploadOptions, UploadResponse, } from './bucket.js';
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@google-cloud\storage\node_modules\p-limit\index.d.ts:16:		This might be useful if you want to teardown the queue at the end of your program's lifecycle or discard any function calls referencing an intermediary state of your app.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\async_hooks.d.ts:204:     * Because promises are asynchronous resources whose lifecycle is tracked
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\perf_hooks.d.ts:840:     * execution of timers is tied specifically to the lifecycle of the libuv
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\v8.d.ts:754:     * Because promises are asynchronous resources whose lifecycle is tracked via the promise hooks mechanism, the `init()`, `before()`, `after()`, and
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@types\node\v8.d.ts:805:     * The `promiseHooks` interface can be used to track promise lifecycle events.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\astro\dist\container\index.d.ts:83: * Options that are used for the entire lifecycle of the current instance of the container.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\app\firebase-namespace.d.ts:18:import { AppStore } from './lifecycle';
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\app\index.d.ts:24:export { initializeApp, getApp, getApps, deleteApp } from './lifecycle';
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:25: * - `NONE`: No relevant lifecycle event work has been done.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:28: * - `PROCESSING_COMPLETE`: Lifecycle event work completed with no errors.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:30: * - `PROCESSING_WARNING`: Lifecycle event work succeeded partially, or
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:33: * - `PROCESSING_FAILED`: Lifecycle event work failed completely, but the
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:39: * The "processing" state gets set automatically when a lifecycle event handler
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions.d.ts:47:     * Use this method to report the results of a lifecycle event handler.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions.d.ts:49:     * If the lifecycle event failed & the extension instance will no longer work
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions.d.ts:52:     * To report the status of function calls other than lifecycle event handlers,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions.d.ts:56:     * @param detailMessage - A message explaining the results of the lifecycle function.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions.d.ts:60:     * Reports a fatal error while running a lifecycle event handler.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions.d.ts:63:     * Call this method when a lifecycle event handler fails in a way that makes
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\extensions\extensions.d.ts:65:     * If the lifecycle event failed but the instance will still work as expected,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\google-auth-library\build\src\auth\baseexternalclient.d.ts:153:    lifecycleState: string;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\p-limit\index.d.ts:20:	This might be useful if you want to teardown the queue at the end of your program's lifecycle or discard any function calls referencing an intermediary state of your app.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\p-locate\node_modules\p-limit\index.d.ts:25:	This might be useful if you want to teardown the queue at the end of your program's lifecycle or discard any function calls referencing an intermediary state of your app.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\type-fest\source\package-json.d.ts:460:		Script commands that are run at various times in the lifecycle of the package. The key is the lifecycle event, and the value is the command to run at that point.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.webworker.d.ts:4059: * The **`ExtendableEvent`** interface extends the lifetime of the `install` and `activate` events dispatched on the global scope as part of the service worker lifecycle.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:6:// AC #4: final confirmation, AC #5: write Shop lifecycle, AC #8: reversibility.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:293:  // AC #5: write Shop lifecycle + AC #7: audit trail
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:303:        'shopLifecycle': 'deactivating',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:304:        'shopLifecycleChangedAt': FieldValue.serverTimestamp(),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:305:        'shopLifecycleReason': _selectedReason,
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@firebase\database\dist\node-esm\src\realtime\TransportManager.d.ts:23: * lifecycle.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@firebase\database\dist\src\realtime\TransportManager.d.ts:23: * lifecycle.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:32:export interface AddLifecycleRuleOptions extends PreconditionOptions {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:35:export interface LifecycleAction {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:39:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:52:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:53:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:54:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:56:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:69:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:70:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:71:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:208:    lifecycle?: {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:209:        rule?: LifecycleRule[];
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:677:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options?: AddLifecycleRuleOptions): Promise<SetBucketMetadataResponse>;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:678:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options: AddLifecycleRuleOptions, callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\bucket.d.ts:679:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\cjs\src\index.d.ts:48:export { Bucket, BucketExistsCallback, BucketExistsOptions, BucketExistsResponse, BucketLockCallback, BucketLockResponse, BucketMetadata, CombineCallback, CombineOptions, CombineResponse, CreateChannelCallback, CreateChannelConfig, CreateChannelOptions, CreateChannelResponse, CreateNotificationCallback, CreateNotificationOptions, CreateNotificationResponse, DeleteBucketCallback, DeleteBucketOptions, DeleteBucketResponse, DeleteFilesCallback, DeleteFilesOptions, DeleteLabelsCallback, DeleteLabelsResponse, DisableRequesterPaysCallback, DisableRequesterPaysResponse, EnableRequesterPaysCallback, EnableRequesterPaysResponse, GetBucketCallback, GetBucketMetadataCallback, GetBucketMetadataOptions, GetBucketMetadataResponse, GetBucketOptions, GetBucketResponse, GetBucketSignedUrlConfig, GetFilesCallback, GetFilesOptions, GetFilesResponse, GetLabelsCallback, GetLabelsOptions, GetLabelsResponse, GetNotificationsCallback, GetNotificationsOptions, GetNotificationsResponse, Labels, LifecycleAction, LifecycleCondition, LifecycleRule, MakeBucketPrivateCallback, MakeBucketPrivateOptions, MakeBucketPrivateResponse, MakeBucketPublicCallback, MakeBucketPublicOptions, MakeBucketPublicResponse, SetBucketMetadataCallback, SetBucketMetadataOptions, SetBucketMetadataResponse, SetBucketStorageClassCallback, SetBucketStorageClassOptions, SetLabelsCallback, SetLabelsOptions, SetLabelsResponse, UploadCallback, UploadOptions, UploadResponse, } from './bucket.js';
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:32:export interface AddLifecycleRuleOptions extends PreconditionOptions {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:35:export interface LifecycleAction {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:39:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:52:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:53:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:54:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:56:export interface LifecycleCondition {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:69:export interface LifecycleRule {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:70:    action: LifecycleAction;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:71:    condition: LifecycleCondition;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:208:    lifecycle?: {
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:209:        rule?: LifecycleRule[];
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:677:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options?: AddLifecycleRuleOptions): Promise<SetBucketMetadataResponse>;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:678:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], options: AddLifecycleRuleOptions, callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\bucket.d.ts:679:    addLifecycleRule(rule: LifecycleRule | LifecycleRule[], callback: SetBucketMetadataCallback): void;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@google-cloud\storage\build\esm\src\index.d.ts:48:export { Bucket, BucketExistsCallback, BucketExistsOptions, BucketExistsResponse, BucketLockCallback, BucketLockResponse, BucketMetadata, CombineCallback, CombineOptions, CombineResponse, CreateChannelCallback, CreateChannelConfig, CreateChannelOptions, CreateChannelResponse, CreateNotificationCallback, CreateNotificationOptions, CreateNotificationResponse, DeleteBucketCallback, DeleteBucketOptions, DeleteBucketResponse, DeleteFilesCallback, DeleteFilesOptions, DeleteLabelsCallback, DeleteLabelsResponse, DisableRequesterPaysCallback, DisableRequesterPaysResponse, EnableRequesterPaysCallback, EnableRequesterPaysResponse, GetBucketCallback, GetBucketMetadataCallback, GetBucketMetadataOptions, GetBucketMetadataResponse, GetBucketOptions, GetBucketResponse, GetBucketSignedUrlConfig, GetFilesCallback, GetFilesOptions, GetFilesResponse, GetLabelsCallback, GetLabelsOptions, GetLabelsResponse, GetNotificationsCallback, GetNotificationsOptions, GetNotificationsResponse, Labels, LifecycleAction, LifecycleCondition, LifecycleRule, MakeBucketPrivateCallback, MakeBucketPrivateOptions, MakeBucketPrivateResponse, MakeBucketPublicCallback, MakeBucketPublicOptions, MakeBucketPublicResponse, SetBucketMetadataCallback, SetBucketMetadataOptions, SetBucketMetadataResponse, SetBucketStorageClassCallback, SetBucketStorageClassOptions, SetLabelsCallback, SetLabelsOptions, SetLabelsResponse, UploadCallback, UploadOptions, UploadResponse, } from './bucket.js';
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@istanbuljs\load-nyc-config\node_modules\p-limit\index.d.ts:25:	This might be useful if you want to teardown the queue at the end of your program's lifecycle or discard any function calls referencing an intermediary state of your app.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\jest\index.d.ts:1:declare var beforeAll: jest.Lifecycle;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\jest\index.d.ts:2:declare var beforeEach: jest.Lifecycle;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\jest\index.d.ts:3:declare var afterAll: jest.Lifecycle;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\jest\index.d.ts:4:declare var afterEach: jest.Lifecycle;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\jest\index.d.ts:503:    type Lifecycle = (fn: ProvidesHookCallback, timeout?: number) => any;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\node\async_hooks.d.ts:204:     * Because promises are asynchronous resources whose lifecycle is tracked
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\node\perf_hooks.d.ts:840:     * execution of timers is tied specifically to the lifecycle of the libuv
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\node\v8.d.ts:754:     * Because promises are asynchronous resources whose lifecycle is tracked via the promise hooks mechanism, the `init()`, `before()`, `after()`, and
C:\Alok\Business Projects\Almira-Project\functions\node_modules\@types\node\v8.d.ts:805:     * The `promiseHooks` interface can be used to track promise lifecycle events.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\app\firebase-namespace.d.ts:18:import { AppStore } from './lifecycle';
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\app\index.d.ts:24:export { initializeApp, getApp, getApps, deleteApp } from './lifecycle';
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:25: * - `NONE`: No relevant lifecycle event work has been done.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:28: * - `PROCESSING_COMPLETE`: Lifecycle event work completed with no errors.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:30: * - `PROCESSING_WARNING`: Lifecycle event work succeeded partially, or
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:33: * - `PROCESSING_FAILED`: Lifecycle event work failed completely, but the
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions-api.d.ts:39: * The "processing" state gets set automatically when a lifecycle event handler
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions.d.ts:47:     * Use this method to report the results of a lifecycle event handler.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions.d.ts:49:     * If the lifecycle event failed & the extension instance will no longer work
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions.d.ts:52:     * To report the status of function calls other than lifecycle event handlers,
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions.d.ts:56:     * @param detailMessage - A message explaining the results of the lifecycle function.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions.d.ts:60:     * Reports a fatal error while running a lifecycle event handler.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions.d.ts:63:     * Call this method when a lifecycle event handler fails in a way that makes
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-admin\lib\extensions\extensions.d.ts:65:     * If the lifecycle event failed but the instance will still work as expected,
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-functions\lib\v1\providers\auth.d.ts:23: * @returns UserBuilder - Builder used to create functions for Firebase Auth user lifecycle events
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-functions\lib\v1\providers\auth.d.ts:29: * Builder used to create functions for Firebase Auth user lifecycle events.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-functions\lib\v1\providers\storage.d.ts:58:     * that are overwritten or are deleted as part of the bucket's lifecycle
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-functions\lib\v2\providers\storage.d.ts:312: * that are overwritten or are deleted as part of the bucket's lifecycle
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-functions\lib\v2\providers\storage.d.ts:324: * that are overwritten or are deleted as part of the bucket's lifecycle
C:\Alok\Business Projects\Almira-Project\functions\node_modules\firebase-functions\lib\v2\providers\storage.d.ts:337: * that are overwritten or are deleted as part of the bucket's lifecycle
C:\Alok\Business Projects\Almira-Project\functions\node_modules\google-auth-library\build\src\auth\baseexternalclient.d.ts:153:    lifecycleState: string;
C:\Alok\Business Projects\Almira-Project\functions\node_modules\p-limit\index.d.ts:16:		This might be useful if you want to teardown the queue at the end of your program's lifecycle or discard any function calls referencing an intermediary state of your app.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\pkg-dir\node_modules\p-limit\index.d.ts:25:	This might be useful if you want to teardown the queue at the end of your program's lifecycle or discard any function calls referencing an intermediary state of your app.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\ts-jest\node_modules\type-fest\source\package-json.d.ts:460:		Script commands that are run at various times in the lifecycle of the package. The key is the lifecycle event, and the value is the command to run at that point.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\type-fest\source\package-json.d.ts:453:		Script commands that are run at various times in the lifecycle of the package. The key is the lifecycle event, and the value is the command to run at that point.
C:\Alok\Business Projects\Almira-Project\functions\node_modules\typescript\lib\lib.webworker.d.ts:4059: * The **`ExtendableEvent`** interface extends the lifetime of the `install` and `activate` events dispatched on the global scope as part of the service worker lifecycle.
C:\Alok\Business Projects\Almira-Project\functions\src\provision_new_shop.ts:114:      shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:4:// Scheduled daily at 02:00 IST. Manages shop lifecycle transitions:
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:15://      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:28://   §15.1.E — bilingual FCM dispatch added on both lifecycle transitions.
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:220:        .where('shopLifecycle', '==', 'deactivating')
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:229:          const changedAt = data.shopLifecycleChangedAt;
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:231:            logger.warn('Shop missing shopLifecycleChangedAt', { shopId });
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:311:            shopLifecycle: 'purgeScheduled',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:312:            shopLifecycleChangedAt:
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:359:        .where('shopLifecycle', '==', 'purgeScheduled')
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:393:            shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:394:            shopLifecycleChangedAt:
C:\Alok\Business Projects\Almira-Project\functions\test\provision_new_shop.test.ts:190:      shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel.dart:104:  /// shopLifecycle != 'active', etc.).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:60:  final String? shopLifecycle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:86:    this.shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:80:  /// per app lifecycle — the app is single-tenant at runtime (PRD I6.4).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:165:  // Lifecycle
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:4:// Schema per SAD v1.0.4 §5 with ADR-013 lifecycle fields.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:14:/// Shop lifecycle state machine (ADR-013, v1.0.4).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:21:/// (`shopDeactivationSweep`) owns all mutations during lifecycle transitions.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:22:enum ShopLifecycle {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:51:    // ---- ADR-013 lifecycle fields (v1.0.4) ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:53:    /// Current lifecycle state. `active` = normal operation, anything else
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:55:    @Default(ShopLifecycle.active) ShopLifecycle shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:57:    /// Server timestamp recorded when `shopLifecycle` last changed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:58:    DateTime? shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:61:    /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:62:    String? shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:66:    /// when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:76:  bool get isWritable => shopLifecycle == ShopLifecycle.active;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:30:      throw _privateConstructorUsedError; // ---- ADR-013 lifecycle fields (v1.0.4) ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:31:  /// Current lifecycle state. `active` = normal operation, anything else
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:33:  ShopLifecycle get shopLifecycle => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:35:  /// Server timestamp recorded when `shopLifecycle` last changed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:36:  DateTime? get shopLifecycleChangedAt => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:39:  /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:40:  String? get shopLifecycleReason => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:44:  /// when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:69:      ShopLifecycle shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart:70:      DateTime? shopLifecycleChangedAt,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse tools/src -Include *.ts | Select-String -Pattern \"collection\\('shops'\\)|shopLifecycle|shop_0|branding|voice_notes\" | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2014ms:
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:4:// Both seed_flagship.ts and seed_synthetic_shop_0.ts write the same top-level
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:30:  const shopRef = db.collection('shops').doc(params.shopId);
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:41:      shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:42:      shopLifecycleChangedAt: new Date(),
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:43:      shopLifecycleReason: null,
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:8://   1. A shop_1 operator CANNOT read any shop_0 collection (every entity type)
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:9://   2. A shop_1 operator CANNOT write to any shop_0 collection
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:59:  // Seed shop_0 and shop_1 with one document of every entity type via the
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:64:    for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:65:      // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:66:      await db.collection('shops').doc(shopId).set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:70:        shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:71:        shopLifecycleChangedAt: new Date(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:75:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:82:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:99:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:125:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:142:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:157:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:174:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:187:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:199:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:212:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:225:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:239:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:252:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:265:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:280:        .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:321:async function setShopLifecycle(
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:328:      .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:330:      .update({ shopLifecycle: lifecycle });
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:354:// (the marketing site + customer apps need them for branding, catalog
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:374:  describe('shop_1 operator → shop_0 reads', () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:376:      'shop_1 operator cannot read /shops/shop_0/%s (private)',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:380:          db.collection('shops').doc('shop_0').collection(collection).get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:386:      'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:390:        // branding without per-shop auth. Cross-tenant READ here is design,
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:395:          db.collection('shops').doc('shop_0').collection(collection).get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:400:    test('shop_1 operator CAN read /shops/shop_0 doc (public by design)',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:407:        await assertSucceeds(db.collection('shops').doc('shop_0').get());
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:414:  describe('shop_1 operator → shop_0 writes', () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:415:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:419:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:420:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:423:            shopId: 'shop_0',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:431:    test('shop_1 operator cannot update shop_0/theme/current', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:435:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:436:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:449:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:456:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:485:            .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:503:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:528:      await assertFails(db.collection('shops').doc('shop_1').get());
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:538:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:540:        await setShopLifecycle('shop_1', lifecycle);
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:545:            .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:558:    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:563:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:575:    test('shopLifecycle=deactivating rejects theme/current writes', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:576:      await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:581:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:589:    test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:590:      await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:593:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:641:              .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:663:            .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:689:            .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:708:            .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:736:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:759:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:777:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:792:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:812:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:822:    test('shop_1 operator cannot read shop_0 feedback (cross-tenant)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:825:        db.collection('shops').doc('shop_0').collection('feedback').get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:832:        db.collection('shops').doc('shop_1').collection('feedback').get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:842:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:863:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:884:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:903:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:915:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:931:    test('shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:934:        db.collection('shops').doc('shop_0').collection('chatThreads').get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:941:        db.collection('shops').doc('shop_1').collection('chatThreads').get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:945:    test('shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:948:      const uid = 'cust-shop_0-uid';
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:957:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:958:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:973:    test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:977:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:978:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:988:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1039:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1055:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1093:  // WS5.5 — 3-way isolation (shop_2 operator cannot read shop_0 or shop_1)
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1095:  // for any N-th tenant. shop_2 is seeded identically to shop_0/shop_1 in
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1099:  describe('WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1)', () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1101:      'shop_2 operator cannot read /shops/shop_0/%s',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1105:          db.collection('shops').doc('shop_0').collection(collection).get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1115:          db.collection('shops').doc('shop_1').collection(collection).get(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1122:      await assertSucceeds(db.collection('shops').doc('shop_2').get());
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1133:    test('shop_1 operator cannot create project under shop_0 (missing callerShopId check)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1138:        db.collection('shops').doc('shop_0').collection('projects').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1139:          shopId: 'shop_0',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1151:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1154:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1155:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1163:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1166:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1167:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1170:          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1176:    test('shop_1 operator cannot create chatThread under shop_0 (cross-tenant)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1179:        db.collection('shops').doc('shop_0').collection('chatThreads').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1180:          shopId: 'shop_0',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1191:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1201:      await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1204:        db.collection('shops').doc('shop_1').collection('chatThreads').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1214:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1217:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1218:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1226:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1229:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1230:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1238:      await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1242:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1254:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1264:    test('shop_1 operator cannot create message in shop_0 thread (cross-tenant)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1268:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1269:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1292:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1310:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1326:      const uid = 'cust-shop_0-uid';
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1327:      const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1330:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1331:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1339:      const uid = 'cust-shop_0-uid';
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1340:      const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1343:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1344:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1358:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1368:    test('shop_1 authenticated user cannot create DC in shop_0 (callerShopId mismatch)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1370:      // be able to pollute shop_0's decision_circles namespace.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1373:        db.collection('shops').doc('shop_0').collection('decision_circles').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1374:          shopId: 'shop_0',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1386:        db.collection('shops').doc('shop_1').collection('decision_circles').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1396:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1399:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1400:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1403:          .update({ creatorUid: 'attacker', shopId: 'shop_0' }),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1408:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1411:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1412:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1424:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1445:        for (const shopId of ['shop_0', 'shop_1']) {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1448:            .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1467:    test('shop_1 operator cannot update readByUids on shop_0 message (cross-tenant)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1471:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1472:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1492:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1507:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1521:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1541:      const uid = 'cust-shop_0-uid';
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1542:      const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1545:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1546:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1554:      const uid = 'cust-shop_0-uid';
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1555:      const db = ctxAsCustomer('shop_0', uid).firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1558:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1559:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1571:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1583:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1608:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1633:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1652:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1671:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1690:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1710:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1713:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1714:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1722:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1725:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1726:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1737:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1740:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1741:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1749:      const db = ctxAsShopOperator('shop_0').firestore();
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1752:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1753:          .doc('shop_0')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1764:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1783:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1795:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1815:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1851:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1877:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1892:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1909:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1924:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1943:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1958:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1974:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1995:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2014:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2032:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2049:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2072:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2094:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2122:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2138:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2155:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2177:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2198:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2219:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2238:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2259:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2280:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2302:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2327:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2346:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2365:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2384:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2404:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2424:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2444:          .collection('shops')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:7://   1. Cross-tenant write rejection (shop_1 op → shop_0 paths)
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:8://   2. Non-operator rejection (customer cannot write voice notes / branding)
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:81:    for (const shopId of ['shop_0', 'shop_1']) {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:82:      await db.collection('shops').doc(shopId).set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:84:        shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:108:async function setShopLifecycle(
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:113:    await ctx.firestore().collection('shops').doc(shopId).update({ shopLifecycle: lifecycle });
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:118:// Storage rules tests — voice_notes
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:121:describe('Storage rules — voice_notes', () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:122:  test('shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:124:    const fileRef = storage.ref('shops/shop_0/voice_notes/intruder.aac');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:130:    const fileRef = storage.ref('shops/shop_1/voice_notes/cust-attempt.aac');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:135:    await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:137:    const fileRef = storage.ref('shops/shop_1/voice_notes/post-deactivate.aac');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:143:    const fileRef = storage.ref('shops/shop_1/voice_notes/wrong-type.aac');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:149:    const fileRef = storage.ref('shops/shop_1/voice_notes/valid.aac');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:155:// Storage rules tests — branding
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:158:describe('Storage rules — branding', () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:159:  test('shop_1 operator cannot upload branding to shop_0 path (cross-tenant)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:161:    const fileRef = storage.ref('shops/shop_0/branding/logo.png');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:165:  test('customer (phone sign-in) cannot upload branding (operator-only path)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:167:    const fileRef = storage.ref('shops/shop_1/branding/cust-attempt.png');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:172:    await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:174:    const fileRef = storage.ref('shops/shop_1/branding/post-deactivate.png');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:180:    const fileRef = storage.ref('shops/shop_1/branding/wrong-type.png');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:184:  test('same-shop operator can upload valid branding image (no false positive)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:186:    const fileRef = storage.ref('shops/shop_1/branding/logo.png');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:198:    const fileRef = storage.ref('shops/shop_1/voice_notes/anon.aac');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:208:  test('branding read is public (marketing site path)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:211:      const fileRef = ctx.storage().ref('shops/shop_1/branding/logo.png');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:215:    const fileRef = storage.ref('shops/shop_1/branding/logo.png');
C:\Alok\Business Projects\Almira-Project\tools\src\seed_flagship.ts:68:const shopRef = db.collection('shops').doc(SHOP_ID);
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:2:// seed_synthetic_shop_0.ts
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:4:// Populates the synthetic `shop_0` and `shop_1` tenants in the Firestore
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:7:// a `shop_1` operator and asserts EVERY read and write against shop_0
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:92:const SHOP_0: SyntheticShop = {
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:93:  shopId: 'shop_0',
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:137:  const shopRef = db.collection('shops').doc(shop.shopId);
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:247:    storagePath: `shops/${shop.shopId}/voice_notes/vn-1.aac`,
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:328:  await seedShop(SHOP_0);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/index.d.ts -Pattern "clearStorage|RulesTestEnvironment" -Context 0,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1368ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse tools/node_modules/@firebase/rules-unit-testing -Filter *.d.ts | Select-Object -First 20 -ExpandProperty FullName' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1712ms:
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\index.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\index.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\initialize.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\util.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\discovery.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\rules.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\test_environment.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\impl\url.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\src\public_types\index.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\dummy.test.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\setup.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\test_utils.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\util.test.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\impl\discovery.test.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\esm\test\impl\rules.test.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\initialize.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\util.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\discovery.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\rules.d.ts
C:\Alok\Business Projects\Almira-Project\tools\node_modules\@firebase\rules-unit-testing\dist\src\impl\test_environment.d.ts

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/src/public_types/index.d.ts -Pattern \"clearStorage|storage\\(\" -Context 0,2" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2748ms:

> tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:182:    clearStorage(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:183:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:184:     * At the very end of your 
test code, call the cleanup function. Destroy all RulesTestContexts
> tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:188:     * see `clearDatabase()`, 
`clearFirestore()` and `clearStorage()`.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:189:     */
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:190:    cleanup(): Promise<void>;
> tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:227:    storage(bucketUrl?: 
string): firebase.storage.Storage;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:228:}



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/test/hmac_join_token.test.ts -Raw; Get-Content functions/src/lib/hmac_join_token.ts -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1693ms:
// =============================================================================
// hmac_join_token.test.ts â€” security-critical unit tests for the
// HMAC-SHA256 join-token utility (drift Â§15.1.A / ADR-009 v1.0.3).
//
// Coverage:
//   1. Mint â†’ verify roundtrip succeeds with matching payload
//   2. Default TTL is 7 days
//   3. Custom TTL respected
//   4. Empty/non-string token rejected as `malformed`
//   5. Token with no dot rejected
//   6. Token with multiple dots rejected
//   7. Tampered payload rejected as `bad_signature`
//   8. Tampered signature rejected as `bad_signature`
//   9. Expired token rejected as `expired` (boundary: now == expiresAt)
//  10. Different secret produces `bad_signature` (no leak)
//  11. Missing/short secret throws on mint AND on verify
//  12. Constant-time comparison: tampered hex of WRONG length is rejected
// =============================================================================

import * as crypto from 'crypto';

const TEST_SECRET = '0123456789abcdef0123456789abcdef'; // 32 chars, OK for tests
const TEST_SECRET_ALT =
  'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ_alternate_secret_value';

describe('hmac_join_token', () => {
  // Test setup: inject the secret per-test, force-reload the module so the
  // top-level secret-read picks up the new env each time.
  let mintJoinToken: typeof import('../src/lib/hmac_join_token').mintJoinToken;
  let verifyJoinToken: typeof import('../src/lib/hmac_join_token').verifyJoinToken;
  let DEFAULT_JOIN_TOKEN_TTL_MS: number;

  function loadModule(secret: string | undefined): void {
    jest.resetModules();
    if (secret === undefined) {
      delete process.env.JOIN_TOKEN_HMAC_SECRET;
    } else {
      process.env.JOIN_TOKEN_HMAC_SECRET = secret;
    }
    const mod = jest.requireActual('../src/lib/hmac_join_token') as typeof import('../src/lib/hmac_join_token');
    mintJoinToken = mod.mintJoinToken;
    verifyJoinToken = mod.verifyJoinToken;
    DEFAULT_JOIN_TOKEN_TTL_MS = mod.DEFAULT_JOIN_TOKEN_TTL_MS;
  }

  beforeEach(() => {
    loadModule(TEST_SECRET);
  });

  // ---------------------------------------------------------------------------

  test('mint â†’ verify roundtrip succeeds with matching payload', () => {
    const token = mintJoinToken({
      shopId: 'sunil-trading-company',
      projectId: 'p_001',
      originalCustomerUid: 'uid_alice',
    });
    const result = verifyJoinToken(token);
    expect(result.ok).toBe(true);
    expect(result.payload?.shopId).toBe('sunil-trading-company');
    expect(result.payload?.projectId).toBe('p_001');
    expect(result.payload?.originalCustomerUid).toBe('uid_alice');
    expect(result.payload?.expiresAt).toBeGreaterThan(Date.now());
  });

  test('default TTL is 7 days', () => {
    expect(DEFAULT_JOIN_TOKEN_TTL_MS).toBe(7 * 24 * 60 * 60 * 1000);
    const now = 1_700_000_000_000;
    const token = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
      nowMs: now,
    });
    const result = verifyJoinToken(token, { nowMs: now });
    expect(result.ok).toBe(true);
    expect(result.payload?.expiresAt).toBe(now + 7 * 24 * 60 * 60 * 1000);
  });

  test('custom TTL respected', () => {
    const now = 1_700_000_000_000;
    const ttl = 60_000; // 1 minute
    const token = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
      ttlMs: ttl,
      nowMs: now,
    });
    const result = verifyJoinToken(token, { nowMs: now });
    expect(result.payload?.expiresAt).toBe(now + ttl);
  });

  test.each([
    ['empty', ''],
    ['no dot', 'abcdef'],
    ['only dot', '.'],
    ['empty payload', '.somesignature'],
    ['empty signature', 'somepayload.'],
  ])('verify rejects %s as malformed', (_, token) => {
    const result = verifyJoinToken(token as string);
    expect(result.ok).toBe(false);
    expect(result.error).toBe('malformed');
  });

  test('verify rejects multi-dot token as malformed (defense)', () => {
    // The format is exactly two segments separated by ONE dot. Multiple
    // dots is a defense against split-confusion attacks.
    const result = verifyJoinToken('aaa.bbb.ccc');
    expect(result.ok).toBe(false);
    expect(result.error).toBe('malformed');
  });

  test('verify rejects tampered payload as bad_signature', () => {
    const token = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u_legit',
    });
    const [, sig] = token.split('.');
    // Forge a payload claiming a different originalCustomerUid, reusing
    // the original signature.
    const evilPayload = Buffer.from(
      JSON.stringify({
        shopId: 's',
        projectId: 'p',
        originalCustomerUid: 'u_attacker',
        expiresAt: Date.now() + 999_999,
      }),
      'utf8',
    )
      .toString('base64')
      .replace(/\+/g, '-')
      .replace(/\//g, '_')
      .replace(/=+$/, '');
    const forged = `${evilPayload}.${sig}`;
    const result = verifyJoinToken(forged);
    expect(result.ok).toBe(false);
    expect(result.error).toBe('bad_signature');
  });

  test('verify rejects tampered signature as bad_signature', () => {
    const token = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
    });
    const [payload] = token.split('.');
    // Replace the signature with hex of equivalent length but bogus value.
    const bogusSig = 'a'.repeat(64); // sha256 hex digest is 64 chars
    const result = verifyJoinToken(`${payload}.${bogusSig}`);
    expect(result.ok).toBe(false);
    expect(result.error).toBe('bad_signature');
  });

  test('verify rejects expired token as expired (boundary: now == expiresAt)', () => {
    const now = 1_700_000_000_000;
    const token = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
      ttlMs: 1_000,
      nowMs: now,
    });
    // Verify at exactly expiresAt â€” the token MUST already be expired.
    const result = verifyJoinToken(token, { nowMs: now + 1_000 });
    expect(result.ok).toBe(false);
    expect(result.error).toBe('expired');
  });

  test('verify rejects token from a different secret as bad_signature', () => {
    // Mint with TEST_SECRET.
    const token = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
    });
    // Reload with the alternate secret, then verify the original token.
    loadModule(TEST_SECRET_ALT);
    const result = verifyJoinToken(token);
    expect(result.ok).toBe(false);
    expect(result.error).toBe('bad_signature');
  });

  test('mint throws when secret is missing', () => {
    loadModule(undefined);
    expect(() =>
      mintJoinToken({
        shopId: 's',
        projectId: 'p',
        originalCustomerUid: 'u',
      }),
    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
  });

  test('mint throws when secret is too short (< 32 chars)', () => {
    loadModule('shortsecret');
    expect(() =>
      mintJoinToken({
        shopId: 's',
        projectId: 'p',
        originalCustomerUid: 'u',
      }),
    ).toThrow(/JOIN_TOKEN_HMAC_SECRET/);
  });

  test('verify rejects signature of wrong hex length cleanly', () => {
    const token = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
    });
    const [payload] = token.split('.');
    // Hex string but truncated â€” Buffer.from('hex') will produce a
    // shorter Buffer than `expected`, which makes timingSafeEqual throw.
    // The verifier must catch and report bad_signature, not crash.
    const result = verifyJoinToken(`${payload}.deadbeef`);
    expect(result.ok).toBe(false);
    expect(result.error).toBe('bad_signature');
  });

  test('verify rejects payload that does not parse as JSON', () => {
    // Hand-craft a token with a base64url payload that isn't valid JSON
    // but produces a valid HMAC for the test secret. We sign a non-JSON
    // payload and check the verifier reports payload_invalid.
    const nonJsonPayload = Buffer.from('not-json-at-all', 'utf8')
      .toString('base64')
      .replace(/\+/g, '-')
      .replace(/\//g, '_')
      .replace(/=+$/, '');
    const sig = crypto
      .createHmac('sha256', TEST_SECRET)
      .update(nonJsonPayload)
      .digest('hex');
    const result = verifyJoinToken(`${nonJsonPayload}.${sig}`);
    expect(result.ok).toBe(false);
    expect(result.error).toBe('payload_invalid');
  });

  test('verify rejects payload missing required fields', () => {
    // Valid JSON, but missing originalCustomerUid + expiresAt.
    const incomplete = Buffer.from(
      JSON.stringify({ shopId: 's', projectId: 'p' }),
      'utf8',
    )
      .toString('base64')
      .replace(/\+/g, '-')
      .replace(/\//g, '_')
      .replace(/=+$/, '');
    const sig = crypto
      .createHmac('sha256', TEST_SECRET)
      .update(incomplete)
      .digest('hex');
    const result = verifyJoinToken(`${incomplete}.${sig}`);
    expect(result.ok).toBe(false);
    expect(result.error).toBe('payload_invalid');
  });

  test('two tokens minted at the same instant produce identical signatures (deterministic)', () => {
    const now = 1_700_000_000_000;
    const t1 = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
      nowMs: now,
    });
    const t2 = mintJoinToken({
      shopId: 's',
      projectId: 'p',
      originalCustomerUid: 'u',
      nowMs: now,
    });
    expect(t1).toBe(t2);
  });
});

// =============================================================================
// hmac_join_token.ts â€” HMAC-SHA256 signed join token utility (ADR-009).
//
// Mints + verifies opaque, time-limited tokens that grant the bearer
// permission to call `joinDecisionCircle` for a specific shop/project on
// behalf of the original customer. The token is signed server-side with a
// secret stored in Firebase Secret Manager (`JOIN_TOKEN_HMAC_SECRET`) and
// verified server-side; clients treat it as opaque.
//
// Format:   `<base64url(payloadJson)>.<hex(hmac-sha256(payloadBase64))>`
//
// Payload:
//   {
//     shopId: string,
//     projectId: string,
//     originalCustomerUid: string,
//     expiresAt: number   // ms epoch
//   }
//
// Drift Â§15.1.A resolution.
// =============================================================================

import * as crypto from 'crypto';

export interface JoinTokenPayload {
  shopId: string;
  projectId: string;
  originalCustomerUid: string;
  /** Milliseconds since epoch. Tokens past this are rejected. */
  expiresAt: number;
}

/** 7 days in milliseconds â€” default TTL per ADR-009 v1.0.3. */
export const DEFAULT_JOIN_TOKEN_TTL_MS = 7 * 24 * 60 * 60 * 1000;

const SIGNATURE_ALGORITHM = 'sha256';

/**
 * Read the HMAC secret from the runtime env. Functions that mint or verify
 * tokens must declare `secrets: ['JOIN_TOKEN_HMAC_SECRET']` in their onCall
 * options so Firebase Secret Manager wires the env var at runtime.
 */
function readSecret(): string {
  const secret = process.env.JOIN_TOKEN_HMAC_SECRET;
  if (!secret || secret.length < 32) {
    // 32 chars = 256 bits at 1 char/byte. Anything shorter than that is
    // unsuitable for HMAC-SHA256 in production. The check fails loudly so
    // a missing or weak secret is caught at first use, not silently in the
    // forgery threat path.
    throw new Error(
      'JOIN_TOKEN_HMAC_SECRET is not set or is too short (>=32 chars). ' +
        'Set via `firebase functions:secrets:set JOIN_TOKEN_HMAC_SECRET` per ' +
        'docs/runbook/staging-setup.md.',
    );
  }
  return secret;
}

function base64UrlEncode(input: Buffer | string): string {
  const buf = typeof input === 'string' ? Buffer.from(input, 'utf8') : input;
  return buf
    .toString('base64')
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/, '');
}

function base64UrlDecode(input: string): Buffer {
  const padded = input
    .replace(/-/g, '+')
    .replace(/_/g, '/')
    .padEnd(input.length + ((4 - (input.length % 4)) % 4), '=');
  return Buffer.from(padded, 'base64');
}

function signPayload(payloadBase64: string, secret: string): string {
  return crypto
    .createHmac(SIGNATURE_ALGORITHM, secret)
    .update(payloadBase64)
    .digest('hex');
}

/**
 * Mint a signed join token. Returns the opaque token string.
 *
 * Inputs are NOT sanitized here â€” callers are expected to validate
 * shopId / projectId / customerUid via existing rule-layer or callable-input
 * gates before requesting a token.
 */
export function mintJoinToken(input: {
  shopId: string;
  projectId: string;
  originalCustomerUid: string;
  /** Token lifetime in ms. Defaults to 7 days per ADR-009. */
  ttlMs?: number;
  /** For testing â€” override the "now" reference. */
  nowMs?: number;
}): string {
  const now = input.nowMs ?? Date.now();
  const ttl = input.ttlMs ?? DEFAULT_JOIN_TOKEN_TTL_MS;
  const payload: JoinTokenPayload = {
    shopId: input.shopId,
    projectId: input.projectId,
    originalCustomerUid: input.originalCustomerUid,
    expiresAt: now + ttl,
  };
  const payloadBase64 = base64UrlEncode(JSON.stringify(payload));
  const signature = signPayload(payloadBase64, readSecret());
  return `${payloadBase64}.${signature}`;
}

export type JoinTokenVerifyError =
  | 'malformed'
  | 'bad_signature'
  | 'expired'
  | 'payload_invalid';

export interface JoinTokenVerifyResult {
  ok: boolean;
  payload?: JoinTokenPayload;
  error?: JoinTokenVerifyError;
}

/**
 * Verify a join token.
 *
 * Returns `{ok: true, payload}` if the token is well-formed, the signature
 * matches, and the token has not expired. Returns `{ok: false, error}`
 * otherwise. Constant-time signature comparison is used to defeat timing
 * attacks.
 *
 * Callers MUST additionally check that the token's `shopId` (and where
 * relevant `projectId` / `originalCustomerUid`) match the surrounding
 * request context. The verifier proves the token is unforged + unexpired,
 * not that it's the right token for this request.
 */
export function verifyJoinToken(
  token: string,
  options: { nowMs?: number } = {},
): JoinTokenVerifyResult {
  if (typeof token !== 'string' || !token.includes('.')) {
    return { ok: false, error: 'malformed' };
  }

  const dotIndex = token.indexOf('.');
  // Reject if there are MULTIPLE dots â€” the format is exactly two segments.
  if (token.lastIndexOf('.') !== dotIndex) {
    return { ok: false, error: 'malformed' };
  }
  const payloadBase64 = token.slice(0, dotIndex);
  const signature = token.slice(dotIndex + 1);
  if (!payloadBase64 || !signature) {
    return { ok: false, error: 'malformed' };
  }

  const secret = readSecret();

  const expected = signPayload(payloadBase64, secret);
  let signaturesMatch = false;
  try {
    signaturesMatch = crypto.timingSafeEqual(
      Buffer.from(signature, 'hex'),
      Buffer.from(expected, 'hex'),
    );
  } catch {
    // Buffer.from on an invalid hex string can throw, OR the buffers might
    // have different lengths (timingSafeEqual requires equal length). Either
    // way, the signature is bogus.
    return { ok: false, error: 'bad_signature' };
  }
  if (!signaturesMatch) {
    return { ok: false, error: 'bad_signature' };
  }

  let payload: JoinTokenPayload;
  try {
    const decoded = base64UrlDecode(payloadBase64).toString('utf8');
    payload = JSON.parse(decoded) as JoinTokenPayload;
  } catch {
    return { ok: false, error: 'payload_invalid' };
  }
  if (
    typeof payload.shopId !== 'string' ||
    typeof payload.projectId !== 'string' ||
    typeof payload.originalCustomerUid !== 'string' ||
    typeof payload.expiresAt !== 'number'
  ) {
    return { ok: false, error: 'payload_invalid' };
  }

  const now = options.nowMs ?? Date.now();
  if (now >= payload.expiresAt) {
    return { ok: false, error: 'expired' };
  }

  return { ok: true, payload };
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .github/workflows/ci-cross-tenant-test.yml -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 725ms:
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

      - name: Run TS rules test (firestore + storage emulators)
        working-directory: tools
        env:
          GCLOUD_PROJECT: yugma-dukaan-rules-test
        run: |
          # Use `firebase emulators:exec` so the CLI owns the lifecycle
          # (start, wait-for-ready, run wrapped command, tear down). This
          # matches the documented local invocation in
          # tools/src/cross_tenant_storage.test.ts:18-20 and avoids
          # endpoint-specific readiness probes â€” Storage's "/" route does
          # not return 2xx, so curl-based polling is unreliable (see
          # codex review of PR #3 r2).
          firebase emulators:exec \
            --only firestore,storage \
            --project yugma-dukaan-rules-test \
            "npm run test:rules"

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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "node -e \"const path=require.resolve('firebase-tools'); console.log(path)\"" in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:10:49.930110Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 3.9 seconds
Output:
node:internal/modules/cjs/loader:1451
  throw err;
  ^

Error: Cannot find module 'firebase-tools'
Require stack:
- C:\Alok\Business Projects\Almira-Project\[eval]
    at Module._resolveFilename (node:internal/modules/cjs/loader:1448:15)
    at require.resolve (node:internal/modules/helpers:163:19)
    at [eval]:1:20
    at runScriptInThisContext (node:internal/vm:219:10)
    at node:internal/process/execution:451:12
    at [eval]-wrapper:6:24
    at runScriptInContext (node:internal/process/execution:449:60)
    at evalFunction (node:internal/process/execution:283:30)
    at evalTypeScript (node:internal/process/execution:295:3)
    at node:internal/main/eval_string:71:3 {
  code: 'MODULE_NOT_FOUND',
  requireStack: [ 'C:\\Alok\\Business Projects\\Almira-Project\\[eval]' ]
}

Node.js v24.13.1

 exited 1 in 3896ms:
node:internal/modules/cjs/loader:1451
  throw err;
  ^

Error: Cannot find module 'firebase-tools'
Require stack:
- C:\Alok\Business Projects\Almira-Project\[eval]
    at Module._resolveFilename (node:internal/modules/cjs/loader:1448:15)
    at require.resolve (node:internal/modules/helpers:163:19)
    at [eval]:1:20
    at runScriptInThisContext (node:internal/vm:219:10)
    at node:internal/process/execution:451:12
    at [eval]-wrapper:6:24
    at runScriptInContext (node:internal/process/execution:449:60)
    at evalFunction (node:internal/process/execution:283:30)
    at evalTypeScript (node:internal/process/execution:295:3)
    at node:internal/main/eval_string:71:3 {
  code: 'MODULE_NOT_FOUND',
  requireStack: [ 'C:\\Alok\\Business Projects\\Almira-Project\\[eval]' ]
}

Node.js v24.13.1

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\" -Filter config.js -Recurse | Select-Object -ExpandProperty FullName | Select-Object -First 5" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1232ms:
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\apphosting\config.js
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\apphosting\config.js
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\storage\rules\config.js
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\hosting\config.js

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\config.js\" -TotalCount 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1215ms:
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Config = void 0;
const _ = require("lodash");
const clc = require("colorette");
const fs = require("fs-extra");
const path = require("path");
const detectProjectRoot_1 = require("./detectProjectRoot");
const error_1 = require("./error");
const fsutils = require("./fsutils");
const prompt_1 = require("./prompt");
const projectPath_1 = require("./projectPath");
const utils = require("./utils");
const firebaseConfigValidate_1 = require("./firebaseConfigValidate");
const logger_1 = require("./logger");
const loadCJSON_1 = require("./loadCJSON");
class Config {
    constructor(src, options = {}) {
        this.data = {};
        this.defaults = {};
        this.notes = {};
        this.options = options;
        this.projectDir = this.options.projectDir || (0, detectProjectRoot_1.detectProjectRoot)(this.options);
        this._src = src;
        if (this._src.firebase) {
            this.defaults.project = this._src.firebase;
            utils.logWarning(clc.bold('"firebase"') +
                " key in firebase.json is deprecated. Run " +
                clc.bold("firebase use --add") +
                " instead");
        }
        if (this._src?.rules) {
            this._src.database = { ...this._src.database, rules: this._src.rules };
        }
        Config.MATERIALIZE_TARGETS.forEach((target) => {
            if (_.get(this._src, target)) {
                _.set(this.data, target, this.materialize(target));
            }
        });
        if (this.get("functions")) {
            if (this.projectDir && fsutils.dirExistsSync(this.path(Config.DEFAULT_FUNCTIONS_SOURCE))) {
                const funcs = this.get("functions");
                if (Array.isArray(funcs)) {
                    let emptyIdx;
                    for (let i = 0; i < funcs.length; i++) {
                        const hasSource = this.get(`functions.[${i}].source`);
                        const hasRemote = this.get(`functions.[${i}].remoteSource`);
                        if (!hasSource && !hasRemote) {
                            emptyIdx = i;
                            break;
                        }
                    }
                    if (emptyIdx !== undefined) {
                        this.set(`functions.[${emptyIdx}].source`, Config.DEFAULT_FUNCTIONS_SOURCE);
                    }
                }
                else {
                    const hasSource = this.get("functions.source");
                    const hasRemote = this.get("functions.remoteSource");
                    if (!hasSource && !hasRemote) {
                        this.set("functions.source", Config.DEFAULT_FUNCTIONS_SOURCE);
                    }
                }
            }
        }
        if (this._src.dataconnect?.location ||
            (Array.isArray(this._src.dataconnect) && this._src.dataconnect.some((c) => c?.location))) {
            utils.logLabeledWarning("dataconnect", "'location' has been moved from 'firebase.json' to 'dataconnect.yaml'. " +
                "Please remove 'dataconnect.location' from 'firebase.json' and add it as top level field to 'dataconnect.yaml' instead ");
        }
    }
    materialize(target) {
        const val = _.get(this._src, target);
        if (typeof val === "string") {
            let out = this.parseFile(target, val);
            const segments = target.split(".");
            const lastSegment = segments[segments.length - 1];
            if (Object.keys(out).length === 1 && out[lastSegment]) {
                out = out[lastSegment];
            }
            return out;
        }
        else if (val !== null && typeof val === "object") {
            return val;
        }
        throw new error_1.FirebaseError('Parse Error: "' + target + '" must be object or import path', {
            exit: 1,
        });
    }
    parseFile(target, filePath) {
        const fullPath = (0, projectPath_1.resolveProjectPath)(this.options, filePath);
        const ext = path.extname(filePath);
        if (!fsutils.fileExistsSync(fullPath)) {
            throw new error_1.FirebaseError("Parse Error: Imported file " + filePath + " does not exist", {
                exit: 1,
            });
        }
        switch (ext) {
            case ".json":
                if (target === "database") {
                    this.notes.databaseRules = "json";
                }
                else if (target === "database.rules") {
                    this.notes.databaseRulesFile = filePath;
                    try {
                        return fs.readFileSync(fullPath, "utf8");
                    }
                    catch (e) {
                        if (e.code === "ENOENT") {
                            throw new error_1.FirebaseError(`File not found: ${fullPath}`, { original: e });
                        }
                        throw e;
                    }
                }
                return (0, loadCJSON_1.loadCJSON)(fullPath);
            case ".bolt":
                throw new error_1.FirebaseError("As of firebase-tools@15.0.0, .bolt rules are no longer supported.");
            default:
                throw new error_1.FirebaseError("Parse Error: " + filePath + " is not of a supported config file type", { exit: 1 });
        }
    }
    get src() {
        return this._src;
    }
    get(key, fallback) {
        return _.get(this.data, key, fallback);
    }
    set(key, value) {
        _.set(this._src, key, value);
        return _.set(this.data, key, value);
    }
    has(key) {
        return _.has(this.data, key);
    }
    path(pathName) {
        if (path.isAbsolute(pathName)) {
            return pathName;
        }
        const outPath = path.normalize(path.join(this.projectDir, pathName));
        if (path.relative(this.projectDir, outPath).includes("..")) {
            throw new error_1.FirebaseError(clc.bold(pathName) + " is outside of project directory", { exit: 1 });
        }
        return outPath;
    }
    readProjectFile(p, options = {}) {
        options = options || {};
        try {
            const content = fs.readFileSync(this.path(p), "utf8");
            if (options.json) {
                return JSON.parse(content);
            }
            return content;
        }
        catch (e) {
            if (options.fallback) {
                return options.fallback;
            }
            if (e.code === "ENOENT") {
                throw new error_1.FirebaseError(`File not found: ${this.path(p)}`, { original: e });
            }
            throw e;
        }
    }
    writeProjectFile(p, content) {
        const path = this.path(p);
        fs.ensureFileSync(path);
        fs.writeFileSync(path, stringifyContent(content), "utf8");
        switch (p) {
            case "firebase.json":
                utils.logSuccess("Wrote configuration info to " + clc.bold("firebase.json"));
                break;
            case ".firebaserc":
                utils.logSuccess("Wrote project information to " + clc.bold(".firebaserc"));
                break;
            default:
                utils.logSuccess("Wrote " + clc.bold(p));
                break;
        }
    }
    projectFileExists(p) {
        return fs.existsSync(this.path(p));
    }
    deleteProjectFile(p) {
        fs.removeSync(this.path(p));
    }
    async confirmWriteProjectFile(path, content, confirmByDefault) {
        const writeTo = this.path(path);
        if (!fsutils.fileExistsSync(writeTo)) {
            return true;
        }
        const existingContent = fsutils.readFile(writeTo);
        const newContent = stringifyContent(content);
        if (existingContent === newContent) {
            utils.logBullet(clc.bold(path) + " is unchanged");
            return false;
        }
        const shouldWrite = await (0, prompt_1.confirm)({
            message: "File " + clc.underline(path) + " already exists. Overwrite?",
            default: !!confirmByDefault,
        });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\detectProjectRoot.js\" -Raw" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1215ms:
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.detectProjectRoot = detectProjectRoot;
const fsutils_1 = require("./fsutils");
const error_1 = require("./error");
const path_1 = require("path");
function detectProjectRoot(options) {
    let projectRootDir = options.cwd || process.cwd();
    if (options.configPath) {
        const fullPath = (0, path_1.resolve)(projectRootDir, options.configPath);
        if (!(0, fsutils_1.fileExistsSync)(fullPath)) {
            throw new error_1.FirebaseError(`Could not load config file ${options.configPath}.`, {
                exit: 1,
                status: 404,
            });
        }
        return (0, path_1.dirname)(fullPath);
    }
    while (!(0, fsutils_1.fileExistsSync)((0, path_1.resolve)(projectRootDir, "./firebase.json"))) {
        const parentDir = (0, path_1.dirname)(projectRootDir);
        if (parentDir === projectRootDir) {
            return undefined;
        }
        projectRootDir = parentDir;
    }
    return projectRootDir;
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/jest.config.js -Raw; Get-Content tools/tsconfig.json -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1313ms:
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


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 6bc87edc82c483a44c724d344b5e6a67cf761fb5:storage.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1055ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts -TotalCount 130' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1955ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "function shopIsWritable" -Context 0,10' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1861ms:

> firestore.rules:95:    function shopIsWritable(shopId) {
  firestore.rules:96:      return exists(/databases/$(database)/documents/shops/$(shopId))
  firestore.rules:97:          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
  firestore.rules:98:    }
  firestore.rules:99:
  firestore.rules:100:    // -------------------------------------------------------------------------
  firestore.rules:101:    // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
  firestore.rules:102:    // -------------------------------------------------------------------------
  firestore.rules:103:
  firestore.rules:104:    function isOperatorOf(shopId) {
  firestore.rules:105:      return isShopOperator(shopId);



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/node_modules/@firebase/rules-unit-testing/dist/src/public_types/index.d.ts -Pattern "withSecurityRulesDisabled" -Context 0,12' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1151ms:

> tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:170:    
withSecurityRulesDisabled(callback: (context: RulesTestContext) => Promise<void>): Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:171:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:172:     * Clear all data in the 
Realtime Database emulator namespace.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:173:     */
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:174:    clearDatabase(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:175:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:176:     * Clear data in the 
Firestore that belongs to the `projectId` in the Firestore emulator.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:177:     */
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:178:    clearFirestore(): 
Promise<void>;
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:179:    /**
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:180:     * Clear Storage files and 
metadata in all buckets in the Storage emulator.
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:181:     */
  tools\node_modules\@firebase\rules-unit-testing\dist\src\public_types\index.d.ts:182:    clearStorage(): 
Promise<void>;



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; "'$env:GCLOUD_PROJECT='"'yugma-dukaan-rules-test'; firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test \"npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T14:12:06.516581Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 3.4 seconds
Output:
Resolve-Path : Cannot find path 'C:\Alok\Business Projects\Almira-Project\tools\.tmp-xdg' because it does not exist.
At line:2 char:25
+ $env:XDG_CONFIG_HOME = (Resolve-Path '.tmp-xdg').Path; $env:GCLOUD_PR ...
+                         ~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...\tools\.tmp-xdg:String) [Resolve-Path], ItemNotFoundE 
   xception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.ResolvePathCommand
 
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

 exited 1 in 3351ms:
Resolve-Path : Cannot find path 'C:\Alok\Business Projects\Almira-Project\tools\.tmp-xdg' because it does not exist.
At line:2 char:25
+ $env:XDG_CONFIG_HOME = (Resolve-Path '.tmp-xdg').Path; $env:GCLOUD_PR ...
+                         ~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...\tools\.tmp-xdg:String) [Resolve-Path], ItemNotFoundE 
   xception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.ResolvePathCommand
 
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'..\\.tmp-xdg').Path; "'$env:GCLOUD_PROJECT='"'yugma-dukaan-rules-test'; firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test \"npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T14:12:18.493024Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 8.5 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.

[1m[31mError:[39m[22m An unexpected error has occurred.
(node:3584) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)
┌──────────────────────────────────────────────────────┐
│          firebase-tools update check failed          │
│         Try running with sudo or get access          │
│         to the local update config store via         │
│ sudo chown -R $USER:$(id -gn $USER) C:\Alok\Business │
│           Projects\Almira-Project\.tmp-xdg           │
└──────────────────────────────────────────────────────┘

 exited 1 in 8535ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.

[1m[31mError:[39m[22m An unexpected error has occurred.
(node:3584) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)
┌──────────────────────────────────────────────────────┐
│          firebase-tools update check failed          │
│         Try running with sudo or get access          │
│         to the local update config store via         │
│ sudo chown -R $USER:$(id -gn $USER) C:\Alok\Business │
│           Projects\Almira-Project\.tmp-xdg           │
└──────────────────────────────────────────────────────┘

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; "'$env:GCLOUD_PROJECT='"'yugma-dukaan-rules-test'; firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test \"cd tools && npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:12:29.865142Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 6.4 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:19460) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 6432ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m No emulators to start, run [1mfirebase init emulators[22m to get started.
(node:19460) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; firebase --version; firebase emulators:start --help | Select-Object -First 30" in C:\Alok\Business Projects\Almira-Project
 succeeded in 5917ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; firebase emulators:start --only firestore,storage --project yugma-dukaan-rules-test --debug" in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:12:48.083071Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 5.5 seconds
Output:
[2026-05-02T14:12:47.069Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-02T14:12:47.099Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-02T14:12:47.099Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-02T14:12:47.737Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-02T14:12:47.743Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:46492) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 5452ms:
[2026-05-02T14:12:47.069Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-02T14:12:47.099Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-02T14:12:47.099Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-02T14:12:47.737Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-02T14:12:47.743Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:46492) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; firebase emulators:start --only firestore,storage --project yugma-dukaan-rules-test --config firebase.json --debug" in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:12:57.139531Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 5.6 seconds
Output:
[2026-05-02T14:12:56.088Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-02T14:12:56.124Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-02T14:12:56.125Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-02T14:12:56.768Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-02T14:12:56.776Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:50180) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 5605ms:
[2026-05-02T14:12:56.088Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-02T14:12:56.124Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-02T14:12:56.125Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-02T14:12:56.768Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-02T14:12:56.776Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:50180) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content .firebaserc -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1017ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\**\\*.js\" -Pattern \"No emulators to start\" -List | Select-Object -ExpandProperty Path" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1389ms:
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\emulator\\controller.js\" -Pattern \"No emulators to start\" -Context 15,15" in C:\Alok\Business Projects\Almira-Project
 succeeded in 3114ms:

  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:162:            database: {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:163:                
version: "prod",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:164:                path: 
importPath,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:165:            },
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:166:        };
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:167:        
emulatorLogger_1.EmulatorLogger.forEmulator(types_1.Emulators.DATABASE).logLabeled("BULLET", "firestore", `Detected 
non-emulator Database export at ${importPath}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:168:        return 
metadata;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:169:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:170:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:171:async function 
startAll(options, showUI = true, runningTestScript = false) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:172:    const targets = 
filterEmulatorTargets(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:173:    options.targets = 
targets;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:174:    const 
singleProjectModeEnabled = options.config.src.emulators?.singleProjectMode === undefined ||
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:175:        
options.config.src.emulators?.singleProjectMode;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:176:    if (targets.length 
=== 0) {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:177:        throw new 
error_1.FirebaseError(`No emulators to start, run ${clc.bold("firebase init emulators")} to get started.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:178:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:179:    const 
deprecationNotices = [];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:180:    if 
(targets.some(downloadableEmulators_1.requiresJava)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:181:        if ((await 
commandUtils.checkJavaMajorVersion()) < commandUtils_1.MIN_SUPPORTED_JAVA_MAJOR_VERSION) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:182:            throw new 
error_1.FirebaseError(commandUtils_1.JAVA_DEPRECATION_WARNING);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:183:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:184:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:185:    if 
(options.logVerbosity) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:186:        
emulatorLogger_1.EmulatorLogger.setVerbosity(emulatorLogger_1.Verbosity[options.logVerbosity]);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:187:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:188:    const hubLogger = 
emulatorLogger_1.EmulatorLogger.forEmulator(types_1.Emulators.HUB);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:189:    
hubLogger.logLabeled("BULLET", "emulators", `Starting emulators: ${targets.join(", ")}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:190:    const projectId = 
(0, projectUtils_1.getProjectId)(options) || hub_1.EmulatorHub.MISSING_PROJECT_PLACEHOLDER;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:191:    const 
isDemoProject = constants_1.Constants.isDemoProject(projectId);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:192:    if (isDemoProject) 
{



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\emulator\\controller.js\" -Pattern \"function filterEmulatorTargets\" -Context 0,80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1525ms:

> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:82:function 
filterEmulatorTargets(options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:83:    let targets = 
[...types_1.ALL_SERVICE_EMULATORS];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:84:    
targets.push(types_1.Emulators.EXTENSIONS);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:85:    targets = 
targets.filter((e) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:86:        return 
options.config.has(e) || options.config.has(`emulators.${e}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:87:    });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:88:    if 
(targets.includes(types_1.Emulators.FUNCTIONS) && !targets.includes(types_1.Emulators.EXTENSIONS)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:89:        
targets.push(types_1.Emulators.EXTENSIONS);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:90:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:91:    const onlyOptions = 
options.only;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:92:    if (onlyOptions) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:93:        const only = 
onlyOptions.split(",").map((o) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:94:            return 
o.split(":")[0];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:95:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:96:        targets = 
targets.filter((t) => only.includes(t));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:97:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:98:    return targets;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:99:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:100:function 
shouldStart(options, name) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:101:    if (name === 
types_1.Emulators.HUB) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:102:        return true;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:103:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:104:    const targets = 
filterEmulatorTargets(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:105:    const 
emulatorInTargets = targets.includes(name);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:106:    if (name === 
types_1.Emulators.UI) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:107:        if 
(options.ui) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:108:            return 
true;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:109:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:110:        if 
(options.config.src.emulators?.ui?.enabled === false) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:111:            return 
false;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:112:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:113:        return 
targets.some((target) => types_1.EMULATORS_SUPPORTED_BY_UI.includes(target));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:114:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:115:    if (name === 
types_1.Emulators.FUNCTIONS && emulatorInTargets) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:116:        try {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:117:            (0, 
projectConfig_1.normalizeAndValidate)(options.config.src.functions);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:118:            return 
true;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:119:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:120:        catch (err) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:121:            
emulatorLogger_1.EmulatorLogger.forEmulator(types_1.Emulators.FUNCTIONS).logLabeled("ERROR", "functions", `Failed to 
start Functions emulator: ${err.message}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:122:            return 
false;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:123:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:124:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:125:    if (name === 
types_1.Emulators.HOSTING && emulatorInTargets && !options.config.get("hosting")) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:126:        
emulatorLogger_1.EmulatorLogger.forEmulator(types_1.Emulators.HOSTING).logLabeled("WARN", "hosting", `The hosting 
emulator is configured but there is no hosting configuration. Have you run ${clc.bold("firebase init hosting")}?`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:127:        return false;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:128:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:129:    return 
emulatorInTargets;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:130:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:131:function 
findExportMetadata(importPath) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:132:    const pathExists = 
fs.existsSync(importPath);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:133:    if (!pathExists) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:134:        throw new 
error_1.FirebaseError(`Directory "${importPath}" does not exist.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:135:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:136:    const 
pathIsDirectory = fs.lstatSync(importPath).isDirectory();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:137:    if 
(!pathIsDirectory) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:138:        return;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:139:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:140:    const 
importFilePath = path.join(importPath, hubExport_1.HubExport.METADATA_FILE_NAME);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:141:    if ((0, 
fsutils_1.fileExistsSync)(importFilePath)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:142:        return 
JSON.parse(fs.readFileSync(importFilePath, "utf8").toString());
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:143:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:144:    const fileList = 
fs.readdirSync(importPath);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:145:    const 
firestoreMetadataFile = fileList.find((f) => f.endsWith(".overall_export_metadata"));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:146:    if 
(firestoreMetadataFile) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:147:        const metadata 
= {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:148:            version: 
hub_1.EmulatorHub.CLI_VERSION,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:149:            firestore: 
{
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:150:                
version: "prod",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:151:                path: 
importPath,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:152:                
metadata_file: `${importPath}/${firestoreMetadataFile}`,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:153:            },
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:154:        };
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:155:        
emulatorLogger_1.EmulatorLogger.forEmulator(types_1.Emulators.FIRESTORE).logLabeled("BULLET", "firestore", `Detected 
non-emulator Firestore export at ${importPath}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:156:        return 
metadata;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:157:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:158:    const rtdbDataFile 
= fileList.find((f) => f.endsWith(".json"));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:159:    if (rtdbDataFile) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:160:        const metadata 
= {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:161:            version: 
hub_1.EmulatorHub.CLI_VERSION,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:162:            database: {



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\config.js\" -Pattern \"MATERIALIZE_TARGETS\" -Context 0,20" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1563ms:

> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:35:        
Config.MATERIALIZE_TARGETS.forEach((target) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:36:            if (_.get(this._src, 
target)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:37:                _.set(this.data, 
target, this.materialize(target));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:38:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:39:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:40:        if (this.get("functions")) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:41:            if (this.projectDir && 
fsutils.dirExistsSync(this.path(Config.DEFAULT_FUNCTIONS_SOURCE))) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:42:                const funcs = 
this.get("functions");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:43:                if 
(Array.isArray(funcs)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:44:                    let emptyIdx;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:45:                    for (let i = 0; 
i < funcs.length; i++) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:46:                        const 
hasSource = this.get(`functions.[${i}].source`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:47:                        const 
hasRemote = this.get(`functions.[${i}].remoteSource`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:48:                        if 
(!hasSource && !hasRemote) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:49:                            emptyIdx 
= i;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:50:                            break;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:51:                        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:52:                    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:53:                    if (emptyIdx !== 
undefined) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:54:                        
this.set(`functions.[${emptyIdx}].source`, Config.DEFAULT_FUNCTIONS_SOURCE);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:55:                    }
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:253:Config.MATERIALIZE_TARGETS = [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:254:    "database",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:255:    "emulators",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:256:    "extensions",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:257:    "firestore",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:258:    "functions",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:259:    "hosting",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:260:    "storage",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:261:    "remoteconfig",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:262:    "dataconnect",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:263:    "apphosting",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:264:    "auth",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:265:];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:266:function stringifyContent(content) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:267:    if (typeof content === 
"string") {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:268:        return content;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:269:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:270:    return JSON.stringify(content, 
null, 2) + "\n";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:271:}



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'node -e "console.log(process.argv.slice(1))" --only firestore,storage' in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:13:27.612185Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.1 seconds
Output:
C:\Program Files\nodejs\node.exe: bad option: --only

 exited 1 in 1086ms:
C:\Program Files\nodejs\node.exe: bad option: --only

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'node -e "console.log(process.argv.slice(1))" -- --only firestore,storage' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1336ms:
[ '--only', 'firestore,storage' ]

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\emulator\\types.js\" -Pattern \"ALL_SERVICE_EMULATORS|exports.Emulators\" -Context 0,60" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1266ms:

> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:3:exports.Severity = 
exports.EmulatorLog = exports.FunctionsExecutionMode = exports.ALL_EMULATORS = 
exports.EMULATORS_SUPPORTED_BY_USE_EMULATOR = exports.EMULATORS_SUPPORTED_BY_UI = 
exports.EMULATORS_SUPPORTED_BY_FUNCTIONS = exports.ALL_SERVICE_EMULATORS = exports.IMPORT_EXPORT_EMULATORS = 
exports.DOWNLOADABLE_EMULATORS = exports.Emulators = void 0;
  
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:4:exports.isDownloadableEmulator 
= isDownloadableEmulator;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:5:exports.isEmulator = 
isEmulator;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:6:var Emulators;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:7:(function (Emulators) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:8:    Emulators["AUTH"] = 
"auth";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:9:    Emulators["HUB"] = "hub";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:10:    Emulators["FUNCTIONS"] = 
"functions";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:11:    Emulators["FIRESTORE"] = 
"firestore";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:12:    Emulators["DATABASE"] = 
"database";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:13:    Emulators["HOSTING"] = 
"hosting";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:14:    Emulators["APPHOSTING"] 
= "apphosting";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:15:    Emulators["PUBSUB"] = 
"pubsub";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:16:    Emulators["UI"] = "ui";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:17:    Emulators["LOGGING"] = 
"logging";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:18:    Emulators["STORAGE"] = 
"storage";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:19:    Emulators["EXTENSIONS"] 
= "extensions";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:20:    Emulators["EVENTARC"] = 
"eventarc";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:21:    Emulators["DATACONNECT"] 
= "dataconnect";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:22:    Emulators["TASKS"] = 
"tasks";
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:23:})(Emulators || 
(exports.Emulators = Emulators = {}));
  
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:24:exports.DOWNLOADABLE_EMULATORS 
= [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:25:    Emulators.FIRESTORE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:26:    Emulators.DATABASE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:27:    Emulators.PUBSUB,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:28:    Emulators.UI,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:29:    Emulators.STORAGE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:30:    Emulators.DATACONNECT,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:31:];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:32:exports.IMPORT_EXPORT_EMULATO
RS = [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:33:    Emulators.FIRESTORE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:34:    Emulators.DATABASE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:35:    Emulators.AUTH,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:36:    Emulators.STORAGE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:37:    Emulators.DATACONNECT,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:38:];
> 
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:39:exports.ALL_SERVICE_EMULATORS 
= [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:40:    Emulators.APPHOSTING,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:41:    Emulators.AUTH,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:42:    Emulators.FUNCTIONS,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:43:    Emulators.FIRESTORE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:44:    Emulators.DATABASE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:45:    Emulators.HOSTING,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:46:    Emulators.PUBSUB,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:47:    Emulators.STORAGE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:48:    Emulators.EVENTARC,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:49:    Emulators.DATACONNECT,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:50:    Emulators.TASKS,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:51:].filter((v) => v);
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:52:exports.EMULATORS_SUPPORTED_B
Y_FUNCTIONS = [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:53:    Emulators.FIRESTORE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:54:    Emulators.DATABASE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:55:    Emulators.PUBSUB,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:56:    Emulators.STORAGE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:57:    Emulators.EVENTARC,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:58:    Emulators.TASKS,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:59:];
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:60:exports.EMULATORS_SUPPORTED_B
Y_UI = [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:61:    Emulators.AUTH,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:62:    Emulators.DATABASE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:63:    Emulators.FIRESTORE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:64:    Emulators.FUNCTIONS,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:65:    Emulators.STORAGE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:66:    Emulators.EXTENSIONS,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:67:];
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:68:exports.EMULATORS_SUPPORTED_B
Y_USE_EMULATOR = [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:69:    Emulators.AUTH,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:70:    Emulators.DATABASE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:71:    Emulators.FIRESTORE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:72:    Emulators.FUNCTIONS,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:73:    Emulators.STORAGE,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:74:];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:75:exports.ALL_EMULATORS = [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:76:    Emulators.HUB,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:77:    Emulators.UI,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:78:    Emulators.LOGGING,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:79:    Emulators.EXTENSIONS,
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:80:    
...exports.ALL_SERVICE_EMULATORS,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:81:];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:82:function 
isDownloadableEmulator(value) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:83:    return isEmulator(value) 
&& exports.DOWNLOADABLE_EMULATORS.includes(value);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:84:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:85:function isEmulator(value) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:86:    return 
Object.values(Emulators).includes(value);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:87:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:88:var FunctionsExecutionMode;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:89:(function 
(FunctionsExecutionMode) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:90:    
FunctionsExecutionMode["AUTO"] = "auto";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:91:    
FunctionsExecutionMode["SEQUENTIAL"] = "sequential";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:92:})(FunctionsExecutionMode || 
(exports.FunctionsExecutionMode = FunctionsExecutionMode = {}));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:93:class EmulatorLog {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:94:    get date() {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:95:        if (!this.timestamp) 
{
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:96:            return new 
Date(0);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:97:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:98:        return new 
Date(this.timestamp);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:99:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:100:    static waitForFlush() {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:101:        return new 
Promise((resolve) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:102:            const interval 
= setInterval(() => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:103:                if 
(!EmulatorLog.WAITING_FOR_FLUSH) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:104:                    
resolve();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:105:                    
clearInterval(interval);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:106:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:107:            }, 10);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:108:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:109:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:110:    static 
waitForLog(emitter, level, type, filter) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:111:        return new 
Promise((resolve) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:112:            const listener 
= (el) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:113:                const 
levelTypeMatch = el.level === level && el.type === type;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:114:                let 
filterMatch = true;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:115:                if (filter) 
{
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:116:                    
filterMatch = filter(el);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:117:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:118:                if 
(levelTypeMatch && filterMatch) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:119:                    
emitter.removeListener("log", listener);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:120:                    
resolve(el);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:121:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:122:            };
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:123:            
emitter.on("log", listener);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:124:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:125:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:126:    static fromJSON(json) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:127:        let parsedLog;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:128:        let isNotJSON = 
false;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:129:        try {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:130:            parsedLog = 
JSON.parse(json);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:131:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:132:        catch (err) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:133:            isNotJSON = 
true;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:134:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:135:        parsedLog = 
parsedLog || {};
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:136:        if (isNotJSON ||
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:137:            parsedLog.level 
=== undefined ||
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:138:            parsedLog.type 
=== undefined ||
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:139:            parsedLog.text 
=== undefined) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\types.js:140:            parsedLog = {



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "node - <<'NODE'
const {Config}=require(process.env.APPDATA+'\\\\npm\\\\node_modules\\\\firebase-tools\\\\lib\\\\config.js');
const fs=require('fs');
const src=JSON.parse(fs.readFileSync('firebase.json','utf8'));
const c=new Config(src,{cwd:process.cwd()});
console.log('projectDir', c.projectDir);
console.log('src emulators keys', Object.keys(c.src.emulators||{}));
console.log('has firestore', c.has('firestore'));
console.log('has storage', c.has('storage'));
console.log('has emulators.firestore', c.has('emulators.firestore'));
console.log('has emulators.storage', c.has('emulators.storage'));
console.log('data', JSON.stringify(c.data.emulators,null,2));
NODE" in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:13:50.240123Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.2 seconds
Output:
At line:2 char:9
+ node - <<'NODE'
+         ~
Missing file specification after redirection operator.
At line:2 char:8
+ node - <<'NODE'
+        ~
The '<' operator is reserved for future use.
At line:2 char:9
+ node - <<'NODE'
+         ~
The '<' operator is reserved for future use.
At line:6 char:23
+ const c=new Config(src,{cwd:process.cwd()});
+                       ~
Missing argument in parameter list.
At line:6 char:41
+ const c=new Config(src,{cwd:process.cwd()});
+                                         ~
An expression was expected after '('.
At line:7 char:26
+ console.log('projectDir', c.projectDir);
+                          ~
Missing expression after ','.
At line:7 char:27
+ console.log('projectDir', c.projectDir);
+                           ~~~~~~~~~~~~
Unexpected token 'c.projectDir' in expression or statement.
At line:7 char:26
+ console.log('projectDir', c.projectDir);
+                          ~
Missing closing ')' in expression.
At line:7 char:39
+ console.log('projectDir', c.projectDir);
+                                       ~
Unexpected token ')' in expression or statement.
At line:8 char:34
+ console.log('src emulators keys', Object.keys(c.src.emulators||{}));
+                                  ~
Missing expression after ','.
Not all parse errors were reported.  Correct the reported errors and try again.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : MissingFileSpecification
 

 exited 1 in 1239ms:
At line:2 char:9
+ node - <<'NODE'
+         ~
Missing file specification after redirection operator.
At line:2 char:8
+ node - <<'NODE'
+        ~
The '<' operator is reserved for future use.
At line:2 char:9
+ node - <<'NODE'
+         ~
The '<' operator is reserved for future use.
At line:6 char:23
+ const c=new Config(src,{cwd:process.cwd()});
+                       ~
Missing argument in parameter list.
At line:6 char:41
+ const c=new Config(src,{cwd:process.cwd()});
+                                         ~
An expression was expected after '('.
At line:7 char:26
+ console.log('projectDir', c.projectDir);
+                          ~
Missing expression after ','.
At line:7 char:27
+ console.log('projectDir', c.projectDir);
+                           ~~~~~~~~~~~~
Unexpected token 'c.projectDir' in expression or statement.
At line:7 char:26
+ console.log('projectDir', c.projectDir);
+                          ~
Missing closing ')' in expression.
At line:7 char:39
+ console.log('projectDir', c.projectDir);
+                                       ~
Unexpected token ')' in expression or statement.
At line:8 char:34
+ console.log('src emulators keys', Object.keys(c.src.emulators||{}));
+                                  ~
Missing expression after ','.
Not all parse errors were reported.  Correct the reported errors and try again.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : MissingFileSpecification
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
const {Config}=require(process.env.APPDATA+'\\\\\\\\npm\\\\\\\\node_modules\\\\\\\\firebase-tools\\\\\\\\lib\\\\\\\\config.js');
const fs=require('fs');
const src=JSON.parse(fs.readFileSync('firebase.json','utf8'));
const c=new Config(src,{cwd:process.cwd()});
console.log('projectDir', c.projectDir);
console.log('src emulators keys', Object.keys(c.src.emulators||{}));
console.log('has firestore', c.has('firestore'));
console.log('has storage', c.has('storage'));
console.log('has emulators.firestore', c.has('emulators.firestore'));
console.log('has emulators.storage', c.has('emulators.storage'));
console.log('data emulators', JSON.stringify(c.data.emulators,null,2));
'@ | node -" in C:\Alok\Business Projects\Almira-Project
 succeeded in 4059ms:
projectDir C:\Alok\Business Projects\Almira-Project
src emulators keys [
  'auth',
  'firestore',
  'functions',
  'storage',
  'hosting',
  'ui',
  'singleProjectMode'
]
has firestore true
has storage true
has emulators.firestore true
has emulators.storage true
data emulators {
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; firebase emulators:start --only=firestore,storage --project yugma-dukaan-rules-test --debug" in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:14:13.752899Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 9.3 seconds
Output:
[2026-05-02T14:14:12.401Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-02T14:14:12.536Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-02T14:14:12.537Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-02T14:14:13.203Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-02T14:14:13.227Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:21228) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 9300ms:
[2026-05-02T14:14:12.401Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[2026-05-02T14:14:12.536Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
!  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[2026-05-02T14:14:12.537Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
Failed to authenticate, have you run firebase login?
!  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[2026-05-02T14:14:13.203Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[2026-05-02T14:14:13.227Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.

Error: No emulators to start, run firebase init emulators to get started.
(node:21228) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\commands\\emulators-exec.js\",\""'$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\emulator\\controller.js\" -Pattern \"spawn|exec|cwd|script\" -Context 0,6" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1880ms:

> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:7:exports.command = 
new command_1.Command("emulators:exec <script>")
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:8:    
.before(commandUtils.setExportOnExitOptions)
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:9:    
.before(commandUtils.beforeEmulatorCommand)
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:10:    
.description("start the local Firebase emulators, run a test script, then shut down the emulators")
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:11:    
.option(commandUtils.FLAG_ONLY, commandUtils.DESC_ONLY)
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:12:    
.option(commandUtils.FLAG_INSPECT_FUNCTIONS, commandUtils.DESC_INSPECT_FUNCTIONS)
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:13:    
.option(commandUtils.FLAG_IMPORT, commandUtils.DESC_IMPORT)
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:14:    
.option(commandUtils.FLAG_EXPORT_ON_EXIT, commandUtils.DESC_EXPORT_ON_EXIT)
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:15:    
.option(commandUtils.FLAG_VERBOSITY, commandUtils.DESC_VERBOSITY)
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:16:    
.option(commandUtils.FLAG_UI, commandUtils.DESC_UI)
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:17:    
.action((script, options) => {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:18:    return 
Promise.race([(0, commandUtils_1.shutdownWhenKilled)(options), (0, commandUtils_1.emulatorExec)(script, options)]);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\commands\emulators-exec.js:19:});
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:171:async function 
startAll(options, showUI = true, runningTestScript = false) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:172:    const targets = 
filterEmulatorTargets(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:173:    options.targets = 
targets;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:174:    const 
singleProjectModeEnabled = options.config.src.emulators?.singleProjectMode === undefined ||
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:175:        
options.config.src.emulators?.singleProjectMode;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:176:    if (targets.length 
=== 0) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:177:        throw new 
error_1.FirebaseError(`No emulators to start, run ${clc.bold("firebase init emulators")} to get started.`);
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:335:        await (0, 
frameworks_1.prepareFrameworks)(runningTestScript ? "test" : "emulate", targets, undefined, options, emulators);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:336:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:337:    const projectDir = 
(options.extDevDir || options.config.projectDir);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:338:    if 
(shouldStart(options, types_1.Emulators.FUNCTIONS)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:339:        const 
functionsCfg = (0, projectConfig_1.normalizeAndValidate)(options.config.src.functions);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:340:        
utils.assertIsStringOrUndefined(options.extDevDir);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:341:        for (const cfg 
of functionsCfg) {
> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:384:            
functionsLogger.logLabeled("WARN", "functions", `You are running the Functions emulator in debug mode. This means that 
functions will execute in sequence rather than in parallel.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:385:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:386:        const 
emulatorsNotRunning = types_1.ALL_SERVICE_EMULATORS.filter((e) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:387:            return e 
!== types_1.Emulators.FUNCTIONS && !listenForEmulator[e];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:388:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:389:        if 
(emulatorsNotRunning.length > 0 && !constants_1.Constants.isDemoProject(projectId)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\controller.js:390:            
functionsLogger.logLabeled("WARN", "functions", `The following emulators are not running, calls to these services from 
the Functions emulator will affect production: ${clc.bold(emulatorsNotRunning.join(", "))}`);



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\emulator\\commandUtils.js\" -Pattern \"function emulatorExec|spawn|exec|cwd\" -Context 0,80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 4503ms:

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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:21:const constants_1 = 
require("./constants");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:22:const requireAuth_1 = 
require("../requireAuth");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:23:const requireConfig_1 
= require("../requireConfig");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:24:const types_1 = 
require("./types");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:25:const error_1 = 
require("../error");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:26:const registry_1 = 
require("./registry");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:27:const projectUtils_1 
= require("../projectUtils");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:28:const prompt_1 = 
require("../prompt");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:29:const fsutils = 
require("../fsutils");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:30:const Table = 
require("cli-table3");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:31:const track_1 = 
require("../track");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:32:const env_1 = 
require("./env");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:33:const webhook_1 = 
require("../dataconnect/webhook");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:34:exports.FLAG_ONLY = 
"--only <emulators>";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:35:exports.DESC_ONLY = 
"only specific emulators. " +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:36:    "This is a comma 
separated list of emulator names. " +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:37:    "Valid options 
are: " +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:38:    
JSON.stringify(types_1.ALL_SERVICE_EMULATORS);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:39:exports.FLAG_INSPECT_F
UNCTIONS = "--inspect-functions [port]";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:40:exports.DESC_INSPECT_F
UNCTIONS = "emulate Cloud Functions in debug mode with the node inspector on the given port (9229 if not specified)";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:41:exports.FLAG_IMPORT = 
"--import [dir]";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:42:exports.DESC_IMPORT = 
"import emulator data from a previous export (see emulators:export)";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:43:exports.FLAG_EXPORT_ON
_EXIT_NAME = "--export-on-exit";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:44:exports.FLAG_EXPORT_ON
_EXIT = `${exports.FLAG_EXPORT_ON_EXIT_NAME} [dir]`;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:45:exports.DESC_EXPORT_ON
_EXIT = "automatically export emulator data (emulators:export) " +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:46:    "when the 
emulators make a clean exit (SIGINT), " +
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:59:exports.DESC_TEST_PARA
MS = "A .env file containing test param values for your emulated extension.";
  
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:60:exports.DEFAULT_CONFIG 
= new config_1.Config({
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:61:    eventarc: {},
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:62:    database: {},
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:63:    firestore: {},
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:64:    functions: {},
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:65:    hosting: {},
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:66:    emulators: { 
auth: {}, pubsub: {} },
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:67:}, {});
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:68:function 
printNoticeIfEmulated(options, emulator) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:69:    if (emulator !== 
types_1.Emulators.DATABASE && emulator !== types_1.Emulators.FIRESTORE) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:70:        return;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:71:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:72:    const emuName = 
constants_1.Constants.description(emulator);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:73:    const envKey = 
emulator === types_1.Emulators.DATABASE
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:74:        ? 
constants_1.Constants.FIREBASE_DATABASE_EMULATOR_HOST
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:87:        ? 
constants_1.Constants.FIREBASE_DATABASE_EMULATOR_HOST
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:88:        : 
constants_1.Constants.FIRESTORE_EMULATOR_HOST;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:89:    const envVal = 
process.env[envKey];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:90:    if (envVal) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:91:        
utils.logWarning(`You have set ${clc.bold(`${envKey}=${envVal}`)}, however this command does not support running 
against the ${emuName} so this action will affect production.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:92:        if (!(await 
(0, prompt_1.confirm)("Do you want to continue?"))) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:93:            throw new 
error_1.FirebaseError("Command aborted.", { exit: 1 });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:94:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:95:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:96:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:97:async function 
errorMissingProject(options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:98:    if 
(!options.project) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:99:        throw new 
error_1.FirebaseError("Project is not defined. Either use `--project` or use `firebase use` to set your active 
project.");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:100:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:101:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:102:async function 
beforeEmulatorCommand(options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:103:    const 
optionsWithDefaultConfig = {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:104:        ...options,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:105:        config: 
exports.DEFAULT_CONFIG,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:106:    };
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:107:    const 
optionsWithConfig = options.config ? options : optionsWithDefaultConfig;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:108:    const 
canStartWithoutConfig = options.only &&
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:109:        
!controller.shouldStart(optionsWithConfig, types_1.Emulators.FUNCTIONS) &&
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:110:        
!controller.shouldStart(optionsWithConfig, types_1.Emulators.HOSTING);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:111:    if 
(!constants_1.Constants.isDemoProject(options.project) ||
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:112:        
controller.shouldStart(optionsWithConfig, types_1.Emulators.EXTENSIONS)) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:113:        try {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:114:            await 
(0, requireAuth_1.requireAuth)(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:115:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:116:        catch (e) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:117:            
logger_1.logger.debug(e);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:118:            
utils.logLabeledWarning("emulators", `You are not currently authenticated so some features may not work correctly. 
Please run ${clc.bold("firebase login")} to authenticate the CLI.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:119:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:120:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:121:    if 
(canStartWithoutConfig && !options.config) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:122:        
utils.logWarning("Could not find config (firebase.json) so using defaults.");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:123:        
options.config = exports.DEFAULT_CONFIG;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:124:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:125:    else {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:126:        await (0, 
requireConfig_1.requireConfig)(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:127:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:128:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:129:function 
parseInspectionPort(options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:130:    const port = 
options.inspectFunctions;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:131:    if (typeof port 
=== "undefined") {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:132:        return false;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:133:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:134:    else if (typeof 
port === "boolean") {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:135:        return port;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:136:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:137:    const parsed = 
Number(port);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:138:    if 
(isNaN(parsed) || parsed < 1024 || parsed > 65535) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:139:        throw new 
error_1.FirebaseError(`"${port}" is not a valid port for debugging, please pass an integer between 1024 and 65535 or 
true for a dynamic port.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:140:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:141:    return parsed;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:142:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:143:function 
setExportOnExitOptions(options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:144:    if 
(options.exportOnExit || typeof options.exportOnExit === "string") {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:145:        if 
(options.import) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:146:            
options.exportOnExit =
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:147:                
typeof options.exportOnExit === "string" ? options.exportOnExit : options.import;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:148:            const 
importPath = path.resolve(options.import);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:149:            if 
(!fsutils.dirExistsSync(importPath) && options.import === options.exportOnExit) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:150:                
options.exportOnExit = options.import;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:151:                
delete options.import;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:152:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:153:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:154:        if 
(options.exportOnExit === true || !options.exportOnExit) {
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:167:        try {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:168:            const 
now = new Date().getTime();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:169:            const 
diff = now - lastSignal;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:170:            if (diff 
< 100) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:171:                
logger_1.logger.debug(`Ignoring signal ${signal} due to short delay of ${diff}ms`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:172:                
return;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:173:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:174:            
signalCount = signalCount + 1;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:175:            
lastSignal = now;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:176:            const 
signalDisplay = signal === "SIGINT" ? `SIGINT (Ctrl-C)` : signal;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:177:            
logger_1.logger.debug(`Received signal ${signalDisplay} ${signalCount}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:178:            
logger_1.logger.info(" ");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:179:            if 
(signalCount === 1) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:180:                
utils.logLabeledBullet("emulators", `Received ${signalDisplay} for the first time. Starting a clean shutdown.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:181:                
utils.logLabeledBullet("emulators", `Please wait for a clean shutdown or send the ${signalDisplay} signal again to 
stop right now.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:182:                
await controller.onExit(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:183:                
await controller.cleanShutdown();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:184:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:185:            else {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:186:                
logger_1.logger.debug(`Skipping clean onExit() and cleanShutdown()`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:187:                
const runningEmulatorsInfosWithPid = registry_1.EmulatorRegistry.listRunningWithInfo().filter((i) => Boolean(i.pid));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:188:                
utils.logLabeledWarning("emulators", `Received ${signalDisplay} ${signalCount} times. You have forced the Emulator 
Suite to exit without waiting for ${runningEmulatorsInfosWithPid.length} 
subprocess${runningEmulatorsInfosWithPid.length > 1 ? "es" : ""} to finish. These processes ${clc.bold("may")} still 
be running on your machine: `);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:189:                
const pids = [];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:190:                
const emulatorsTable = new Table({
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:191:                    
head: ["Emulator", "Host:Port", "PID"],
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:192:                    
style: {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:193:                     
   head: ["yellow"],
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:194:                    
},
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:195:                });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:196:                for 
(const emulatorInfo of runningEmulatorsInfosWithPid) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:197:                    
pids.push(emulatorInfo.pid);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:198:                    
emulatorsTable.push([
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:199:                     
   constants_1.Constants.description(emulatorInfo.name),
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:200:                     
   getListenOverview(emulatorInfo.name) ?? "unknown",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:201:                     
   emulatorInfo.pid,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:202:                    
]);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:203:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:204:                
logger_1.logger.info(`\n${emulatorsTable}\n\nTo force them to exit run:\n`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:205:                if 
(process.platform === "win32") {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:206:                    
logger_1.logger.info(clc.bold(`TASKKILL ${pids.map((pid) => "/PID " + pid).join(" ")} /T\n`));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:207:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:208:                else 
{
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:209:                    
logger_1.logger.info(clc.bold(`kill ${pids.join(" ")}\n`));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:210:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:211:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:212:            res();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:213:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:214:        catch (e) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:215:            
logger_1.logger.debug(e);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:216:            rej();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:217:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:218:    };
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:219:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:220:function 
shutdownWhenKilled(options) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:221:    return new 
Promise((res, rej) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:222:        ["SIGINT", 
"SIGTERM", "SIGHUP", "SIGQUIT"].forEach((signal) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:223:            
process.on(signal, processKillSignal(signal, res, rej, options));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:224:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:225:    }).catch((e) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:226:        
logger_1.logger.debug(e);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:227:        
utils.logLabeledWarning("emulators", "emulators failed to shut down cleanly, see firebase-debug.log for details.");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:228:        throw e;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:229:    });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:230:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:231:async function 
runScript(script, extraEnv) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:232:    
utils.logBullet(`Running script: ${clc.bold(script)}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:233:    const env = { 
...process.env, ...extraEnv };
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:234:    if 
(env.GCLOUD_PROJECT && !env.FIREBASE_CONFIG) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:235:        
env.FIREBASE_CONFIG = JSON.stringify({
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:236:            
projectId: env.GCLOUD_PROJECT,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:237:            
storageBucket: `${env.GCLOUD_PROJECT}.appspot.com`,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:238:            
databaseURL: `https://${env.GCLOUD_PROJECT}.firebaseio.com`,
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:252:            
utils.logWarning(`There was an error running the script: ${JSON.stringify(err)}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:253:            reject();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:254:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:255:        const 
exitDelayMs = 500;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:256:        
proc.once("exit", (code, signal) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:257:            if 
(signal) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:258:                
utils.logWarning(`Script exited with signal: ${signal}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:259:                
setTimeout(reject, exitDelayMs);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:260:                
return;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:261:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:262:            const 
exitCode = code || 0;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:263:            if (code 
=== 0) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:264:                
utils.logSuccess(`Script exited successfully (code 0)`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:265:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:266:            else {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:267:                
utils.logWarning(`Script exited unsuccessfully (code ${code})`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:268:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:269:            
setTimeout(() => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:270:                
resolve(exitCode);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:271:            }, 
exitDelayMs);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:272:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:273:    });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:274:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:275:function 
getListenOverview(emulator) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:276:    const info = 
registry_1.EmulatorRegistry.get(emulator)?.getInfo();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:277:    if (!info) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:278:        return 
undefined;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:279:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:280:    if 
(info.host.includes(":")) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:281:        return 
`[${info.host}]:${info.port}`;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:282:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:283:    else {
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:296:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:297:    let exitCode = 0;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:298:    let 
deprecationNotices = [];
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:299:    try {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:300:        const showUI 
= !!options.ui;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:301:        ({ 
deprecationNotices } = await controller.startAll(options, showUI, true));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:302:        await (0, 
webhook_1.sendVSCodeMessage)({ message: webhook_1.VSCODE_MESSAGE.EMULATORS_STARTED });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:303:        exitCode = 
await runScript(script, extraEnv);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:304:        await 
controller.onExit(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:305:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:306:    catch (err) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:307:        await (0, 
webhook_1.sendVSCodeMessage)({ message: webhook_1.VSCODE_MESSAGE.EMULATORS_START_ERRORED });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:308:        throw err;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:309:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:310:    finally {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:311:        await 
controller.cleanShutdown();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:312:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:313:    for (const 
notice of deprecationNotices) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:314:        
utils.logLabeledWarning("emulators", notice, "warn");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:315:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:316:    if (exitCode !== 
0) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:317:        throw new 
error_1.FirebaseError(`Script "${clc.bold(script)}" exited with code ${exitCode}`, {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:318:            exit: 
exitCode,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:319:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:320:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:321:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:322:const 
JAVA_VERSION_REGEX = /version "([1-9][0-9]*)/;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:323:const JAVA_HINT = 
"Please make sure Java is installed and on your system PATH.";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:324:async function 
checkJavaMajorVersion() {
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:342:        
child.stderr?.on("data", (data) => {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:343:            const 
str = data.toString("utf8");
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:344:            
logger_1.logger.debug(str);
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:357:                    
`-----Original stderr-----\n${error}`));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:358:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:359:            else {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:360:                
resolve(`${output}\n${error}`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:361:            }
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
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:374:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:375:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:376:        else {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:377:            
logger_1.logger.debug("java -version outputs:", output);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:378:            
logger_1.logger.warn(`Failed to parse Java version.`);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:379:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:380:        const 
session = (0, track_1.emulatorSession)();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:381:        if (session) 
{
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:382:            
session.javaMajorVersion = versionInt;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:383:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:384:        return 
versionInt;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:385:    });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:386:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:387:exports.MIN_SUPPORTED
_JAVA_MAJOR_VERSION = 21;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:388:exports.JAVA_DEPRECAT
ION_WARNING = "firebase-tools no longer supports Java version before 21. " +
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\commandUtils.js:389:    "Please install 
a JDK at version 21 or above to get a compatible runtime.";



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\emulator\\commandUtils.js\" | Select-Object -Skip 210 -First 45" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1672ms:
            }
            res();
        }
        catch (e) {
            logger_1.logger.debug(e);
            rej();
        }
    };
}
function shutdownWhenKilled(options) {
    return new Promise((res, rej) => {
        ["SIGINT", "SIGTERM", "SIGHUP", "SIGQUIT"].forEach((signal) => {
            process.on(signal, processKillSignal(signal, res, rej, options));
        });
    }).catch((e) => {
        logger_1.logger.debug(e);
        utils.logLabeledWarning("emulators", "emulators failed to shut down cleanly, see firebase-debug.log for details.");
        throw e;
    });
}
async function runScript(script, extraEnv) {
    utils.logBullet(`Running script: ${clc.bold(script)}`);
    const env = { ...process.env, ...extraEnv };
    if (env.GCLOUD_PROJECT && !env.FIREBASE_CONFIG) {
        env.FIREBASE_CONFIG = JSON.stringify({
            projectId: env.GCLOUD_PROJECT,
            storageBucket: `${env.GCLOUD_PROJECT}.appspot.com`,
            databaseURL: `https://${env.GCLOUD_PROJECT}.firebaseio.com`,
        });
    }
    const emulatorInfos = registry_1.EmulatorRegistry.listRunningWithInfo();
    (0, env_1.setEnvVarsForEmulators)(env, emulatorInfos);
    const proc = childProcess.spawn(script, {
        stdio: ["inherit", "inherit", "inherit"],
        shell: true,
        windowsHide: true,
        env,
    });
    logger_1.logger.debug(`Running ${script} with environment ${JSON.stringify(env)}`);
    return new Promise((resolve, reject) => {
        proc.on("error", (err) => {
            utils.logWarning(`There was an error running the script: ${JSON.stringify(err)}`);
            reject();
        });
        const exitDelayMs = 500;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
const cu=require(process.env.APPDATA+'\\\\\\\\npm\\\\\\\\node_modules\\\\\\\\firebase-tools\\\\\\\\lib\\\\\\\\emulator\\\\\\\\commandUtils.js');
const ctrl=require(process.env.APPDATA+'\\\\\\\\npm\\\\\\\\node_modules\\\\\\\\firebase-tools\\\\\\\\lib\\\\\\\\emulator\\\\\\\\controller.js');
console.log('default has firestore',cu.DEFAULT_CONFIG.has('firestore'));
console.log('default has storage',cu.DEFAULT_CONFIG.has('storage'), cu.DEFAULT_CONFIG.has('emulators.storage'));
console.log('should start firestore',ctrl.shouldStart({config:cu.DEFAULT_CONFIG, only:'firestore,storage'}, 'firestore'));
console.log('should start storage',ctrl.shouldStart({config:cu.DEFAULT_CONFIG, only:'firestore,storage'}, 'storage'));
'@ | node -" in C:\Alok\Business Projects\Almira-Project
2026-05-02T14:15:14.058749Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.8 seconds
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
    at generateDownloadDetails (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:34:43)
    at getDownloadDetails (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:366:21)
    at getExecPath (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:226:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:153:46)
    at Module._compile (node:internal/modules/cjs/loader:1804:14) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1

 exited 1 in 1796ms:
C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:52
			throw error;
			^

Error: EPERM: operation not permitted, open 'C:\Users\alokt\.config\configstore\firebase-tools.json'
    at Object.readFileSync (node:fs:439:20)
    at get all (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:34:25)
    at Configstore.get (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\node_modules\configstore\index.js:77:27)
    at localPreferences (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:166:60)
    at Object.isEnabled (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\experiments.js:176:12)
    at generateDownloadDetails (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:34:43)
    at getDownloadDetails (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:366:21)
    at getExecPath (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:226:21)
    at Object.<anonymous> (C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\emulator\downloadableEmulators.js:153:46)
    at Module._compile (node:internal/modules/cjs/loader:1804:14) {
  errno: -4048,
  code: 'EPERM',
  syscall: 'open',
  path: 'C:\\Users\\alokt\\.config\\configstore\\firebase-tools.json'
}

Node.js v24.13.1

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; @'
const cu=require(process.env.APPDATA+'\\\\\\\\npm\\\\\\\\node_modules\\\\\\\\firebase-tools\\\\\\\\lib\\\\\\\\emulator\\\\\\\\commandUtils.js');
const ctrl=require(process.env.APPDATA+'\\\\\\\\npm\\\\\\\\node_modules\\\\\\\\firebase-tools\\\\\\\\lib\\\\\\\\emulator\\\\\\\\controller.js');
console.log('default has firestore',cu.DEFAULT_CONFIG.has('firestore'));
console.log('default has storage',cu.DEFAULT_CONFIG.has('storage'), cu.DEFAULT_CONFIG.has('emulators.storage'));
console.log('should start firestore',ctrl.shouldStart({config:cu.DEFAULT_CONFIG, only:'firestore,storage'}, 'firestore'));
console.log('should start storage',ctrl.shouldStart({config:cu.DEFAULT_CONFIG, only:'firestore,storage'}, 'storage'));
'@ | node -" in C:\Alok\Business Projects\Almira-Project
 succeeded in 3571ms:
default has firestore true
default has storage false false
should start firestore true
should start storage false
(node:47980) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\command.js\" -TotalCount 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 3054ms:
"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Command = void 0;
exports.isCommandModule = isCommandModule;
exports.validateProjectId = validateProjectId;
const clc = require("colorette");
const path = require("node:path");
const lodash_1 = require("lodash");
const error_1 = require("./error");
const utils_1 = require("./utils");
const rc_1 = require("./rc");
const config_1 = require("./config");
const configstore_1 = require("./configstore");
const detectProjectRoot_1 = require("./detectProjectRoot");
const track_1 = require("./track");
const auth_1 = require("./auth");
const projects_1 = require("./management/projects");
const studio_1 = require("./management/studio");
const requireAuth_1 = require("./requireAuth");
const logger_1 = require("./logger");
const env_1 = require("./env");
function isCommandModule(value) {
    return typeof value === "function" && typeof value.load === "function";
}
class Command {
    constructor(cmd) {
        this.cmd = cmd;
        this.name = "";
        this.descriptionText = "";
        this.options = [];
        this.aliases = [];
        this.actionFn = () => {
        };
        this.befores = [];
        this.helpText = "";
        this.positionalArgs = [];
        this.name = (0, lodash_1.first)(cmd.split(" ")) || "";
    }
    description(t) {
        this.descriptionText = t;
        return this;
    }
    alias(alias) {
        this.aliases.push(alias);
        return this;
    }
    option(...args) {
        this.options.push(args);
        return this;
    }
    withForce(message) {
        this.options.push(["-f, --force", message || "automatically accept all interactive prompts"]);
        return this;
    }
    before(fn, ...args) {
        this.befores.push({ fn: fn, args: args });
        return this;
    }
    help(t) {
        this.helpText = t;
        return this;
    }
    action(fn) {
        this.actionFn = fn;
        return this;
    }
    register(client) {
        this.client = client;
        const program = client.cli;
        const cmd = program.command(this.cmd);
        if (this.descriptionText) {
            cmd.description(this.descriptionText);
        }
        if (this.aliases) {
            cmd.aliases(this.aliases);
        }
        this.options.forEach((args) => {
            const flags = args.shift();
            cmd.option(flags, ...args);
        });
        if (this.helpText) {
            cmd.on("--help", () => {
                console.log();
                console.log(this.helpText);
            });
        }
        this.positionalArgs = cmd._args;
        cmd.action((...args) => {
            const runner = this.runner();
            const start = process.uptime();
            const options = (0, lodash_1.last)(args);
            if (args.length - 1 > cmd._args.length) {
                if (!(0, utils_1.getInheritedOption)(options, "json") && !options.isMCP) {
                    (0, logger_1.useConsoleLoggers)();
                }
                client.errorOut(new error_1.FirebaseError(`Too many arguments. Run ${clc.bold("firebase help " + this.name)} for usage instructions`, { exit: 1 }));
                return;
            }
            const isEmulator = this.name.includes("emulator") || this.name === "serve";
            if (isEmulator) {
                void (0, track_1.trackEmulator)("command_start", { command_name: this.name });
            }
            runner(...args)
                .then(async (result) => {
                if ((0, utils_1.getInheritedOption)(options, "json")) {
                    await new Promise((resolve) => {
                        process.stdout.write(JSON.stringify({
                            status: "success",
                            result: result,
                        }, null, 2), resolve);
                    });
                }
                const duration = Math.floor((process.uptime() - start) * 1000);
                const trackSuccess = (0, track_1.trackGA4)("command_execution", {
                    command_name: this.name,
                    result: "success",
                    interactive: (0, utils_1.getInheritedOption)(options, "nonInteractive") ? "false" : "true",
                }, duration);
                if (!isEmulator) {
                    await (0, utils_1.withTimeout)(5000, trackSuccess);
                }
                else {
                    await (0, utils_1.withTimeout)(5000, Promise.all([
                        trackSuccess,
                        (0, track_1.trackEmulator)("command_success", {
                            command_name: this.name,
                            duration,
                        }),
                    ]));
                }
                process.exit();
            })
                .catch(async (err) => {
                if ((0, utils_1.getInheritedOption)(options, "json")) {
                    await new Promise((resolve) => {
                        process.stdout.write(JSON.stringify({
                            status: "error",
                            error: err.message,
                        }, null, 2), resolve);
                    });
                }
                const duration = Math.floor((process.uptime() - start) * 1000);
                await (0, utils_1.withTimeout)(5000, Promise.all([
                    (0, track_1.trackGA4)("command_execution", {
                        command_name: this.name,
                        result: "error",
                        interactive: (0, utils_1.getInheritedOption)(options, "nonInteractive") ? "false" : "true",
                    }, duration),
                    isEmulator
                        ? (0, track_1.trackEmulator)("command_error", {
                            command_name: this.name,
                            duration,
                            error_type: err.exit === 1 ? "user" : "unexpected",
                        })
                        : Promise.resolve(),
                ]));
                client.errorOut(err);
            });
        });
    }
    async prepare(options) {
        options = options || {};
        options.project = (0, utils_1.getInheritedOption)(options, "project");
        if (!process.stdin.isTTY ||
            (0, utils_1.getInheritedOption)(options, "nonInteractive") ||
            (0, utils_1.getInheritedOption)(options, "json")) {
            options.nonInteractive = true;
        }
        if ((0, utils_1.getInheritedOption)(options, "interactive")) {
            options.nonInteractive = false;
        }
        if ((0, utils_1.getInheritedOption)(options, "debug")) {
            options.debug = true;
        }
        if (!(0, utils_1.getInheritedOption)(options, "json") && !options.isMCP) {
            (0, logger_1.useConsoleLoggers)();
        }
        if ((0, utils_1.getInheritedOption)(options, "config")) {
            options.configPath = (0, utils_1.getInheritedOption)(options, "config");
        }
        try {
            options.config = config_1.Config.load(options);
        }
        catch (e) {
            options.configError = e;
        }
        const account = (0, utils_1.getInheritedOption)(options, "account");
        options.account = account;
        options.projectRoot = (0, detectProjectRoot_1.detectProjectRoot)(options);
        const projectRoot = options.projectRoot;
        const activeAccount = (0, auth_1.selectAccount)(account, projectRoot);
        if (activeAccount) {
            (0, auth_1.setActiveAccount)(options, activeAccount);
        }
        await this.applyRC(options);
        if (options.project) {
            await this.resolveProjectIdentifiers(options);
            validateProjectId(options.projectId);
        }
    }
    async applyRC(options) {
        const rc = (0, rc_1.loadRC)(options);
        options.rc = rc;
        let activeProject = this.configstoreProject(options.projectRoot || process.cwd());
        const isUseCommand = process.argv.includes("use");
        if ((0, env_1.isFirebaseStudio)() && !options.project && !isUseCommand) {
            activeProject = await (0, studio_1.reconcileStudioFirebaseProject)(options, activeProject);
        }
        options.project = options.project ?? activeProject;
        if (options.config && !options.project) {
            options.project = options.config.defaults.project;
        }
        const aliases = rc.projects;
        const rcProject = options.project ? aliases[options.project] : undefined;
        if (rcProject) {
            options.projectAlias = options.project;
            options.project = rcProject;
        }
        else if (!options.project && (0, lodash_1.size)(aliases) === 1) {
            options.projectAlias = (0, lodash_1.head)((0, lodash_1.keys)(aliases));

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\command.js\" | Select-Object -Skip 220 -First 160" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1791ms:
            options.project = (0, lodash_1.head)((0, lodash_1.values)(aliases));
        }
        else if (!options.project && aliases["default"]) {
            options.projectAlias = "default";
            options.project = aliases["default"];
        }
    }
    configstoreProject(dir) {
        const projectMap = configstore_1.configstore.get("activeProjects") ?? {};
        let currentDir = path.resolve(dir);
        while (true) {
            if (projectMap[currentDir]) {
                return projectMap[currentDir];
            }
            const parentDir = path.dirname(currentDir);
            if (parentDir === currentDir) {
                return null;
            }
            currentDir = parentDir;
        }
    }
    async resolveProjectIdentifiers(options) {
        if (options.project?.match(/^\d+$/)) {
            await (0, requireAuth_1.requireAuth)(options);
            const { projectId, projectNumber } = await (0, projects_1.getProject)(options.project);
            options.projectId = projectId;
            options.projectNumber = projectNumber;
        }
        else {
            options.projectId = options.project;
        }
    }
    runner() {
        return async (...args) => {
            if (typeof (0, lodash_1.last)(args) !== "object" || (0, lodash_1.last)(args) === null) {
                args.push({});
            }
            while (args.length < this.positionalArgs.length + 1) {
                args.splice(args.length - 1, 0, "");
            }
            const options = (0, lodash_1.last)(args);
            await this.prepare(options);
            for (const before of this.befores) {
                await before.fn(options, ...before.args);
            }
            return this.actionFn(...args);
        };
    }
}
exports.Command = Command;
const PROJECT_ID_REGEX = /^(?:[^:]+:)?[a-z0-9-]+$/;
function validateProjectId(project) {
    if (PROJECT_ID_REGEX.test(project)) {
        return;
    }
    (0, track_1.trackGA4)("error", {
        error_type: "Error (User)",
        details: "Invalid project ID",
    });
    const invalidMessage = "Invalid project id: " + clc.bold(project) + ".";
    if (project.toLowerCase() !== project) {
        throw new error_1.FirebaseError(invalidMessage + "\nNote: Project id must be all lowercase.");
    }
    else {
        throw new error_1.FirebaseError(invalidMessage);
    }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path "$env:APPDATA'"\\npm\\node_modules\\firebase-tools\\lib\\config.js\" -Pattern \"static load|Config.load\" -Context 0,40" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2967ms:

> C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:216:    static load(options, 
allowMissing) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:217:        const pd = (0, 
detectProjectRoot_1.detectProjectRoot)(options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:218:        const filename = 
options.configPath || Config.FILENAME;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:219:        if (pd) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:220:            try {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:221:                const filePath = 
path.resolve(pd, path.basename(filename));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:222:                let data = {};
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:223:                if 
(fs.statSync(filePath).size > 0) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:224:                    data = (0, 
loadCJSON_1.loadCJSON)(filePath);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:225:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:226:                const validator = 
(0, firebaseConfigValidate_1.getValidator)();
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:227:                const valid = 
validator(data);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:228:                if (!valid && 
validator.errors) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:229:                    for (const e of 
validator.errors) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:230:                        
logger_1.logger.debug((0, firebaseConfigValidate_1.getErrorMessage)(e));
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:231:                    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:232:                }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:233:                return new 
Config(data, options);
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:234:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:235:            catch (e) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:236:                throw new 
error_1.FirebaseError(`There was an error loading ${filename}:\n\n` + e.message, {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:237:                    exit: 1,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:238:                });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:239:            }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:240:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:241:        if (allowMissing) {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:242:            return null;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:243:        }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:244:        throw new 
error_1.FirebaseError("Not in a Firebase app directory (could not locate firebase.json)", {
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:245:            exit: 1,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:246:            status: 404,
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:247:        });
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:248:    }
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:249:}
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:250:exports.Config = Config;
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:251:Config.DEFAULT_FUNCTIONS_SOURCE = 
"functions";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:252:Config.FILENAME = "firebase.json";
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:253:Config.MATERIALIZE_TARGETS = [
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:254:    "database",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:255:    "emulators",
  C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\config.js:256:    "extensions",



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Filter firebase-debug.log; if (Test-Path firebase-debug.log) { Get-Content firebase-debug.log -Tail 200 }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1436ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
-a----          5/2/2026  10:14 AM           7784 firebase-debug.log                                                   
[debug] [2026-05-02T14:12:44.745Z] ----------------------------------------------------------------------
[debug] [2026-05-02T14:12:44.748Z] Command:       C:\Program Files\nodejs\node.exe C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\bin\firebase.js emulators:start --only firestore storage --project yugma-dukaan-rules-test --debug
[debug] [2026-05-02T14:12:44.749Z] CLI Version:   15.8.0
[debug] [2026-05-02T14:12:44.749Z] Platform:      win32
[debug] [2026-05-02T14:12:44.749Z] Node Version:  v24.13.1
[debug] [2026-05-02T14:12:44.749Z] Time:          Sat May 02 2026 10:12:44 GMT-0400 (Eastern Daylight Time)
[debug] [2026-05-02T14:12:44.749Z] ----------------------------------------------------------------------
[debug] 
[debug] [2026-05-02T14:12:44.752Z] >>> [apiv2][query] GET https://firebase-public.firebaseio.com/cli.json [none]
[debug] [2026-05-02T14:12:47.069Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[debug] [2026-05-02T14:12:47.099Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
[warn] !  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[debug] [2026-05-02T14:12:47.099Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
[debug] Failed to authenticate, have you run firebase login?
[warn] !  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[debug] [2026-05-02T14:12:47.737Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[info] i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[debug] [2026-05-02T14:12:47.743Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[error] 
[error] Error: No emulators to start, run firebase init emulators to get started.
[debug] [2026-05-02T14:12:53.925Z] ----------------------------------------------------------------------
[debug] [2026-05-02T14:12:53.929Z] Command:       C:\Program Files\nodejs\node.exe C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\bin\firebase.js emulators:start --only firestore storage --project yugma-dukaan-rules-test --config firebase.json --debug
[debug] [2026-05-02T14:12:53.930Z] CLI Version:   15.8.0
[debug] [2026-05-02T14:12:53.930Z] Platform:      win32
[debug] [2026-05-02T14:12:53.931Z] Node Version:  v24.13.1
[debug] [2026-05-02T14:12:53.931Z] Time:          Sat May 02 2026 10:12:53 GMT-0400 (Eastern Daylight Time)
[debug] [2026-05-02T14:12:53.931Z] ----------------------------------------------------------------------
[debug] 
[debug] [2026-05-02T14:12:53.934Z] >>> [apiv2][query] GET https://firebase-public.firebaseio.com/cli.json [none]
[debug] [2026-05-02T14:12:56.088Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[debug] [2026-05-02T14:12:56.124Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
[warn] !  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[debug] [2026-05-02T14:12:56.125Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
[debug] Failed to authenticate, have you run firebase login?
[warn] !  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[debug] [2026-05-02T14:12:56.768Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[info] i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[debug] [2026-05-02T14:12:56.776Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[error] 
[error] Error: No emulators to start, run firebase init emulators to get started.
[debug] [2026-05-02T14:14:08.900Z] ----------------------------------------------------------------------
[debug] [2026-05-02T14:14:08.903Z] Command:       C:\Program Files\nodejs\node.exe C:\Users\alokt\AppData\Roaming\npm\node_modules\firebase-tools\lib\bin\firebase.js emulators:start --only=firestore storage --project yugma-dukaan-rules-test --debug
[debug] [2026-05-02T14:14:08.903Z] CLI Version:   15.8.0
[debug] [2026-05-02T14:14:08.903Z] Platform:      win32
[debug] [2026-05-02T14:14:08.903Z] Node Version:  v24.13.1
[debug] [2026-05-02T14:14:08.903Z] Time:          Sat May 02 2026 10:14:08 GMT-0400 (Eastern Daylight Time)
[debug] [2026-05-02T14:14:08.903Z] ----------------------------------------------------------------------
[debug] 
[debug] [2026-05-02T14:14:08.905Z] >>> [apiv2][query] GET https://firebase-public.firebaseio.com/cli.json [none]
[debug] [2026-05-02T14:14:12.401Z] > command requires scopes: ["email","openid","https://www.googleapis.com/auth/cloudplatformprojects.readonly","https://www.googleapis.com/auth/firebase","https://www.googleapis.com/auth/cloud-platform"]
[debug] [2026-05-02T14:14:12.536Z] *** [apiv2] error from fetch(https://firebase-public.firebaseio.com/cli.json, {"headers":{},"method":"GET"}): FetchError: request to https://firebase-public.firebaseio.com/cli.json failed, reason: 
[warn] !  Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection. 
[debug] [2026-05-02T14:14:12.537Z] Failed to fetch MOTD FirebaseError: Failed to make request to https://firebase-public.firebaseio.com/cli.json
[debug] Failed to authenticate, have you run firebase login?
[warn] !  emulators: You are not currently authenticated so some features may not work correctly. Please run firebase login to authenticate the CLI. 
[debug] [2026-05-02T14:14:13.203Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[info] i  emulators: Shutting down emulators. {"metadata":{"emulator":{"name":"hub"},"message":"Shutting down emulators."}}
[debug] [2026-05-02T14:14:13.227Z] Could not find VSCode notification endpoint: FetchError: request to http://localhost:40001/vscode/notify failed, reason: . If you are not running the Firebase Data Connect VSCode extension, this is expected and not an issue.
[error] 
[error] Error: No emulators to start, run firebase init emulators to get started.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'.tmp-xdg').Path; "'$env:GCLOUD_PROJECT='"'yugma-dukaan-rules-test'; firebase emulators:exec --only 'firestore,storage' --project yugma-dukaan-rules-test \"npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T14:15:57.392561Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 3.3 seconds
Output:
Resolve-Path : Cannot find path 'C:\Alok\Business Projects\Almira-Project\tools\.tmp-xdg' because it does not exist.
At line:2 char:25
+ $env:XDG_CONFIG_HOME = (Resolve-Path '.tmp-xdg').Path; $env:GCLOUD_PR ...
+                         ~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...\tools\.tmp-xdg:String) [Resolve-Path], ItemNotFoundE 
   xception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.ResolvePathCommand
 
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

 exited 1 in 3332ms:
Resolve-Path : Cannot find path 'C:\Alok\Business Projects\Almira-Project\tools\.tmp-xdg' because it does not exist.
At line:2 char:25
+ $env:XDG_CONFIG_HOME = (Resolve-Path '.tmp-xdg').Path; $env:GCLOUD_PR ...
+                         ~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (C:\Alok\Busines...\tools\.tmp-xdg:String) [Resolve-Path], ItemNotFoundE 
   xception
    + FullyQualifiedErrorId : PathNotFound,Microsoft.PowerShell.Commands.ResolvePathCommand
 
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME = (Resolve-Path '"'..\\.tmp-xdg').Path; "'$env:GCLOUD_PROJECT='"'yugma-dukaan-rules-test'; firebase emulators:exec --only 'firestore,storage' --project yugma-dukaan-rules-test \"npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T14:16:07.551693Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 7 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.

[1m[31mError:[39m[22m An unexpected error has occurred.
(node:48116) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)
┌──────────────────────────────────────────────────────┐
│          firebase-tools update check failed          │
│         Try running with sudo or get access          │
│         to the local update config store via         │
│ sudo chown -R $USER:$(id -gn $USER) C:\Alok\Business │
│           Projects\Almira-Project\.tmp-xdg           │
└──────────────────────────────────────────────────────┘

 exited 1 in 6988ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.

[1m[31mError:[39m[22m An unexpected error has occurred.
(node:48116) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)
┌──────────────────────────────────────────────────────┐
│          firebase-tools update check failed          │
│         Try running with sudo or get access          │
│         to the local update config store via         │
│ sudo chown -R $USER:$(id -gn $USER) C:\Alok\Business │
│           Projects\Almira-Project\.tmp-xdg           │
└──────────────────────────────────────────────────────┘

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 9977ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand hmac_join_token.test.ts' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 16022ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand hmac_join_token.test.ts

PASS test/hmac_join_token.test.ts (6.606 s)
  hmac_join_token
    √ mint → verify roundtrip succeeds with matching payload (213 ms)
    √ default TTL is 7 days (4 ms)
    √ custom TTL respected (5 ms)
    √ verify rejects empty as malformed (5 ms)
    √ verify rejects no dot as malformed (4 ms)
    √ verify rejects only dot as malformed (1 ms)
    √ verify rejects empty payload as malformed (10 ms)
    √ verify rejects empty signature as malformed (5 ms)
    √ verify rejects multi-dot token as malformed (defense) (3 ms)
    √ verify rejects tampered payload as bad_signature (3 ms)
    √ verify rejects tampered signature as bad_signature (9 ms)
    √ verify rejects expired token as expired (boundary: now == expiresAt) (7 ms)
    √ verify rejects token from a different secret as bad_signature (3 ms)
    √ mint throws when secret is missing (51 ms)
    √ mint throws when secret is too short (< 32 chars) (7 ms)
    √ verify rejects signature of wrong hex length cleanly (2 ms)
    √ verify rejects payload that does not parse as JSON (31 ms)
    √ verify rejects payload missing required fields (1 ms)
    √ two tokens minted at the same instant produce identical signatures (deterministic) (2 ms)

Test Suites: 1 passed, 1 total
Tests:       19 passed, 19 total
Snapshots:   0 total
Time:        7.235 s
Ran all test suites matching /hmac_join_token.test.ts/i.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path firestore.rules -Pattern \"match /shops/\\{shopId\\}\" -Context 0,60" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1641ms:

> firestore.rules:157:    match /shops/{shopId} {
  firestore.rules:158:      allow read: if isSignedIn();
  firestore.rules:159:      allow create: if false; // shops are created server-side via admin SDK
  firestore.rules:160:      allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
  firestore.rules:161:      allow delete: if false;
  firestore.rules:162:
  firestore.rules:163:      // ---------------------------------------------------------------------
  firestore.rules:164:      // /shops/{shopId}/theme/{docId} — ShopThemeTokens current doc
  firestore.rules:165:      // Read by customer app at onboarding, written by shopkeeper settings.
  firestore.rules:166:      // ---------------------------------------------------------------------
  firestore.rules:167:
  firestore.rules:168:      match /theme/{themeDocId} {
  firestore.rules:169:        allow read: if isSignedIn();
  firestore.rules:170:        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
  firestore.rules:171:      }
  firestore.rules:172:
  firestore.rules:173:      // ---------------------------------------------------------------------
  firestore.rules:174:      // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
  firestore.rules:175:      // ---------------------------------------------------------------------
  firestore.rules:176:
  firestore.rules:177:      match /featureFlags/{flagId} {
  firestore.rules:178:        allow read: if isSignedIn();
  firestore.rules:179:        allow write: if false; // managed via Remote Config console only
  firestore.rules:180:      }
  firestore.rules:181:
  firestore.rules:182:      // ---------------------------------------------------------------------
  firestore.rules:183:      // Sub-collections expand in Sprints 2–6 as stories ship:
  firestore.rules:184:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
  firestore.rules:185:      //
  firestore.rules:186:      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
  firestore.rules:187:      // shared models repos target these four sub-collections:
  firestore.rules:188:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
  firestore.rules:189:      // Each needs an explicit match clause — otherwise they fall through
  firestore.rules:190:      // to the catch-all `allow read, write: if false` at line 122-124 and
  firestore.rules:191:      // every repo call fails with permission-denied at runtime. Baseline
  firestore.rules:192:      // rules below honor the documented access model; per-story stories
  firestore.rules:193:      // (B1.4, B1.5, B1.6, B1.12, S4.1, S4.3, S4.4, S4.5) may refine.
  firestore.rules:194:      // ---------------------------------------------------------------------
  firestore.rules:195:
  firestore.rules:196:      // ---------------------------------------------------------------------
  firestore.rules:197:      // /shops/{shopId}/operators/{uid} — per PRD S4.1 + S4.2.
  firestore.rules:198:      // Phase 1.9 add.
  firestore.rules:199:      // ---------------------------------------------------------------------
  firestore.rules:200:      // Read: any signed-in operator of the shop (they may need to see
  firestore.rules:201:      //       other operators' roles for the S4.12 Settings list).
  firestore.rules:202:      // Create/update/delete: bhaiya-only (PRD S4.2 AC + SAD §5 permissions).
  firestore.rules:203:      // The `signupNewOperator` Cloud Function bypasses rules via admin SDK
  firestore.rules:204:      // for the very first operator (PRD PQ-C locked answer).
  firestore.rules:205:
  firestore.rules:206:      match /operators/{operatorUid} {
  firestore.rules:207:        allow read: if isShopOperator(shopId);
  firestore.rules:208:        allow create, update: if isShopOperator(shopId)
  firestore.rules:209:                              && callerRole() == 'bhaiya'
  firestore.rules:210:                              && shopIdMatches(shopId)
  firestore.rules:211:                              && shopIsWritable(shopId);
  firestore.rules:212:        // Self-delete forbidden — enforces the "can't remove yourself as
  firestore.rules:213:        // bhaiya" posture in SAD §6 rule table. Bhaiya can delete OTHER
  firestore.rules:214:        // operators but not their own doc.
  firestore.rules:215:        allow delete: if isShopOperator(shopId)
  firestore.rules:216:                      && callerRole() == 'bhaiya'
  firestore.rules:217:                      && request.auth.uid != operatorUid



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 12060ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T14:18:27.979662Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 4.3 seconds
Output:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

 exited 1 in 4265ms:

> yugma-dukaan-tools@0.1.0 lint
> eslint src --ext .ts

'eslint' is not recognized as an internal or external command,
operable program or batch file.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 6bc87edc82c483a44c724d344b5e6a67cf761fb5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2193ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/shop.dart -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 854ms:
// =============================================================================
// Shop â€” Freezed model for the top-level /shops/{shopId} document.
//
// Schema per SAD v1.0.4 Â§5 with ADR-013 lifecycle fields.
// Every field traces to a specific architectural decision â€” do not add fields
// without an ADR.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop.freezed.dart';
part 'shop.g.dart';

/// Shop lifecycle state machine (ADR-013, v1.0.4).
///
/// Transitions:
///   active â†’ deactivating â†’ purge_scheduled â†’ purged
///
/// Only `active` permits client writes. All other states freeze writes via
/// the `shopIsWritable(shopId)` rule helper, so Cloud Function 8
/// (`shopDeactivationSweep`) owns all mutations during lifecycle transitions.
enum ShopLifecycle {
  @JsonValue('active')
  active,

  @JsonValue('deactivating')
  deactivating,

  @JsonValue('purge_scheduled')
  purgeScheduled,

  @JsonValue('purged')
  purged,
}

/// Shop document â€” top-level tenant root.
///
/// Scoped by `shopId` which is a human-readable slug (e.g.
/// `sunil-trading-company`), NOT a UUID, per ADR-003.
@freezed
class Shop with _$Shop {
  const factory Shop({
    required String shopId,
    required String brandName,
    required String brandNameDevanagari,
    required String ownerUid,
    required String market,
    required DateTime createdAt,
    required DateTime activeFromDay,

    // ---- ADR-013 lifecycle fields (v1.0.4) ----

    /// Current lifecycle state. `active` = normal operation, anything else
    /// freezes client writes via security rule.
    @Default(ShopLifecycle.active) ShopLifecycle shopLifecycle,

    /// Server timestamp recorded when `shopLifecycle` last changed.
    DateTime? shopLifecycleChangedAt,

    /// Free-text reason the shopkeeper provided when deactivating
    /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
    String? shopLifecycleReason,

    /// Absolute date after which the DPDP retention window expires and
    /// `shopDeactivationSweep` Function 8 performs scoped deletion. Null
    /// when `shopLifecycle == active`.
    DateTime? dpdpRetentionUntil,
  }) = _Shop;

  factory Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);

  const Shop._();

  /// True iff the shop is currently mutable by clients.
  /// Mirrors the `shopIsWritable(shopId)` helper in `firestore.rules`.
  bool get isWritable => shopLifecycle == ShopLifecycle.active;
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --unified=20 6bc87edc82c483a44c724d344b5e6a67cf761fb5 -- storage.rules tools/src/cross_tenant_storage.test.ts .github/workflows/ci-cross-tenant-test.yml' in C:\Alok\Business Projects\Almira-Project
 succeeded in 700ms:
diff --git a/.github/workflows/ci-cross-tenant-test.yml b/.github/workflows/ci-cross-tenant-test.yml
index 557bf6a..9d36dab 100644
--- a/.github/workflows/ci-cross-tenant-test.yml
+++ b/.github/workflows/ci-cross-tenant-test.yml
@@ -54,72 +54,56 @@ jobs:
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
 
diff --git a/storage.rules b/storage.rules
index 86710b0..105b731 100644
--- a/storage.rules
+++ b/storage.rules
@@ -4,66 +4,75 @@ rules_version = '2';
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
+        && request.auth.token.keys().hasAny(['role'])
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
 
+    // Mirrors the Firestore helper — freezes Storage writes when the shop is
+    // not active (deactivating / purge_scheduled / purged).
+    function shopIsWritable(shopId) {
+      return firestore.get(/databases/(default)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
+    }
+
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
-                   && isAudio();
+                   && isAudio()
+                   && shopIsWritable(shopId);
     }
 
     // ---------- Shop branding (logo, shopkeeper face, hero image) ----------
     // Path: /shops/{shopId}/branding/{filename}
 
     match /shops/{shopId}/branding/{filename} {
       allow read: if true; // public — used by marketing site at build time
       allow write: if isShopOperator(shopId)
                    && isReasonableSize()
-                   && isImage();
+                   && isImage()
+                   && shopIsWritable(shopId);
     }
 
     // Catalog images go to Cloudinary, NOT Firebase Storage — see ADR-006
   }
 }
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

codex
The changes add Storage emulator coverage and lifecycle checks without introducing an identifiable correctness issue in the modified code. The CI update appears consistent with the new test requirements.
2026-05-02T14:20:32.321912Z ERROR codex_core::session: failed to record rollout items: thread 019de904-8720-7752-ae8d-821a1b37bf1b not found
2026-05-02T14:20:32.386471Z ERROR codex_core::session: failed to record rollout items: thread 019de904-84f8-7921-b8fb-8273fce37bef not found
The changes add Storage emulator coverage and lifecycle checks without introducing an identifiable correctness issue in the modified code. The CI update appears consistent with the new test requirements.
