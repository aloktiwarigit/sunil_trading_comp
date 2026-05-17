OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019e30bf-b385-7441-b88d-5279025e17f9
--------
user
changes against 'main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 639ms:
 .codex-review-passed                               |    29 +-
 .github/workflows/ci-flutter.yml                   |     2 +
 .../lib/features/chat/chat_controller.dart         |    38 +-
 .../lib/features/chat/customer_chat_screen.dart    |    26 +
 .../features/chat/voice_playback_controller.dart   |    13 +
 .../lib/features/project/draft_controller.dart     |    23 +-
 .../lib/features/project/draft_list_screen.dart    |   180 +-
 .../features/shop/customer_presence_provider.dart  |    86 +
 apps/customer_app/lib/routes/router.dart           |   145 +-
 apps/marketing_site/src/layouts/BaseLayout.astro   |     9 +
 apps/marketing_site/src/lib/fetch_shop_content.ts  |    60 +-
 apps/marketing_site/src/pages/index.astro          |   489 +-
 apps/shopkeeper_app/.gitignore                     |     7 +
 apps/shopkeeper_app/README.md                      |    29 +-
 apps/shopkeeper_app/android/.gitignore             |     1 +
 apps/shopkeeper_app/android/app/build.gradle.kts   |   106 +-
 .../android/app/google-services.dev.json           |   142 +
 .../android/app/google-services.prod.json          |   150 +
 .../android/app/google-services.staging.json       |    67 +
 .../android/app/src/main/AndroidManifest.xml       |    33 +-
 .../android/keystore.properties.template           |     7 +
 apps/shopkeeper_app/ios/.gitignore                 |    11 +
 apps/shopkeeper_app/ios/Flutter/Debug.xcconfig     |    30 +
 apps/shopkeeper_app/ios/Flutter/Release.xcconfig   |    28 +
 apps/shopkeeper_app/ios/Runner/Info.plist          |    21 +
 .../ios/firebase/GoogleService-Info.prod.plist     |    36 +
 .../ios/firebase/GoogleService-Info.staging.plist  |    30 +
 .../firebase/google_sign_in.dev.xcconfig.template  |    22 +
 .../ios/firebase/google_sign_in.prod.xcconfig      |    13 +
 .../lib/features/auth/auth_controller.dart         |   262 +-
 .../lib/features/auth/sign_in_screen.dart          |    23 +
 .../features/chat/shopkeeper_chat_controller.dart  |    21 +
 .../lib/features/chat/shopkeeper_chat_screen.dart  |    46 +-
 .../lib/features/curation/curation_screen.dart     |   292 +-
 .../lib/features/dashboard/home_dashboard.dart     |   328 +-
 .../lib/features/inventory/create_sku_screen.dart  |    57 +-
 .../lib/features/inventory/edit_sku_screen.dart    |   121 +-
 .../features/inventory/inventory_list_screen.dart  |   351 +-
 .../features/presence/presence_toggle_screen.dart  |   298 +-
 .../lib/features/settings/settings_screen.dart     |   136 +-
 .../settings/shop_deactivation_screen.dart         |    35 +
 .../features/voice/greeting_management_screen.dart |   239 +-
 apps/shopkeeper_app/lib/firebase_env.dart          |   103 +
 apps/shopkeeper_app/lib/firebase_options_dev.dart  |    65 +
 apps/shopkeeper_app/lib/firebase_options_prod.dart |    81 +
 .../lib/firebase_options_staging.dart              |    79 +
 apps/shopkeeper_app/lib/main.dart                  |    64 +-
 apps/shopkeeper_app/lib/providers.dart             |    56 +
 apps/shopkeeper_app/lib/routes/router.dart         |    11 +
 apps/shopkeeper_app/pubspec.yaml                   |     4 +
 docs/reviews/codex-phase-A-followup-2026-05-08.md  | 18055 ++++
 docs/reviews/codex-prod-readiness-r2.md            | 29747 ++++++
 docs/reviews/codex-prod-readiness-r3.md            | 38396 ++++++++
 docs/reviews/codex-prod-readiness-r4.md            | 78166 ++++++++++++++++
 docs/reviews/codex-prod-readiness-r5.md            | 89895 +++++++++++++++++++
 docs/reviews/codex-prod-readiness-r6.md            | 23446 +++++
 docs/reviews/codex-prod-readiness-r7.md            | 69340 ++++++++++++++
 docs/reviews/codex-prod-readiness-r8-final.md      | 60513 +++++++++++++
 docs/reviews/codex-prod-readiness-review.md        | 28719 ++++++
 docs/runbook/operator_provisioning.md              |   123 +
 docs/runbook/staging-setup.md                      |   145 +-
 firestore.rules                                    |   217 +-
 functions/src/index.ts                             |     2 +
 functions/src/provision_new_shop.ts                |    13 +-
 functions/src/signup_new_operator.ts               |   343 +
 functions/test/provision_new_shop.test.ts          |     6 +-
 functions/test/signup_new_operator.test.ts         |   492 +
 .../lib_core/lib/src/adapters/media_store.dart     |    34 +
 .../adapters/media_store_cloudinary_firebase.dart  |   146 +-
 .../lib_core/lib/src/adapters/media_store_r2.dart  |    17 +
 .../bharosa_landing/bharosa_landing.dart           |    98 +-
 .../bharosa_landing/shopkeeper_presence_dock.dart  |    23 +-
 .../lib/src/components/browse/sku_detail_card.dart |   134 +-
 .../lib/src/components/chat/chat_bubble.dart       |     5 +
 .../lib/src/components/chat/chat_screen.dart       |    28 +
 .../lib/src/components/voice_note_player.dart      |    14 +-
 .../lib/src/repositories/project_repo.dart         |    14 +-
 .../test/repositories/project_repo_test.dart       |    43 +
 storage.rules                                      |    95 +-
 tools/run_rules_tests.bat                          |     9 +
 tools/run_rules_tests.sh                           |    17 +
 tools/seed_operator.mjs                            |   100 +
 tools/src/bhaiya_permissions.test.ts               |   267 +
 tools/src/cross_tenant_integrity.test.ts           |   668 +-
 84 files changed, 442755 insertions(+), 1080 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of 'docs/reviews/codex-prod-readiness-r6.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a --name-only' in C:\Alok\Business Projects\Almira-Project
 succeeded in 443ms:
.codex-review-passed
.github/workflows/ci-flutter.yml
apps/customer_app/lib/features/chat/chat_controller.dart
apps/customer_app/lib/features/chat/customer_chat_screen.dart
apps/customer_app/lib/features/chat/voice_playback_controller.dart
apps/customer_app/lib/features/project/draft_controller.dart
apps/customer_app/lib/features/project/draft_list_screen.dart
apps/customer_app/lib/features/shop/customer_presence_provider.dart
apps/customer_app/lib/routes/router.dart
apps/marketing_site/src/layouts/BaseLayout.astro
apps/marketing_site/src/lib/fetch_shop_content.ts
apps/marketing_site/src/pages/index.astro
apps/shopkeeper_app/.gitignore
apps/shopkeeper_app/README.md
apps/shopkeeper_app/android/.gitignore
apps/shopkeeper_app/android/app/build.gradle.kts
apps/shopkeeper_app/android/app/google-services.dev.json
apps/shopkeeper_app/android/app/google-services.prod.json
apps/shopkeeper_app/android/app/google-services.staging.json
apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
apps/shopkeeper_app/android/keystore.properties.template
apps/shopkeeper_app/ios/.gitignore
apps/shopkeeper_app/ios/Flutter/Debug.xcconfig
apps/shopkeeper_app/ios/Flutter/Release.xcconfig
apps/shopkeeper_app/ios/Runner/Info.plist
apps/shopkeeper_app/ios/firebase/GoogleService-Info.prod.plist
apps/shopkeeper_app/ios/firebase/GoogleService-Info.staging.plist
apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig.template
apps/shopkeeper_app/ios/firebase/google_sign_in.prod.xcconfig
apps/shopkeeper_app/lib/features/auth/auth_controller.dart
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
apps/shopkeeper_app/lib/features/curation/curation_screen.dart
apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
apps/shopkeeper_app/lib/features/settings/settings_screen.dart
apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
apps/shopkeeper_app/lib/firebase_env.dart
apps/shopkeeper_app/lib/firebase_options_dev.dart
apps/shopkeeper_app/lib/firebase_options_prod.dart
apps/shopkeeper_app/lib/firebase_options_staging.dart
apps/shopkeeper_app/lib/main.dart
apps/shopkeeper_app/lib/providers.dart
apps/shopkeeper_app/lib/routes/router.dart
apps/shopkeeper_app/pubspec.yaml
docs/reviews/codex-phase-A-followup-2026-05-08.md
docs/reviews/codex-prod-readiness-r2.md
docs/reviews/codex-prod-readiness-r3.md
docs/reviews/codex-prod-readiness-r4.md
docs/reviews/codex-prod-readiness-r5.md
docs/reviews/codex-prod-readiness-r6.md
docs/reviews/codex-prod-readiness-r7.md
docs/reviews/codex-prod-readiness-r8-final.md
docs/reviews/codex-prod-readiness-review.md
docs/runbook/operator_provisioning.md
docs/runbook/staging-setup.md
firestore.rules
functions/src/index.ts
functions/src/provision_new_shop.ts
functions/src/signup_new_operator.ts
functions/test/provision_new_shop.test.ts
functions/test/signup_new_operator.test.ts
packages/lib_core/lib/src/adapters/media_store.dart
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart
packages/lib_core/lib/src/adapters/media_store_r2.dart
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart
packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart
packages/lib_core/lib/src/components/browse/sku_detail_card.dart
packages/lib_core/lib/src/components/chat/chat_bubble.dart
packages/lib_core/lib/src/components/chat/chat_screen.dart
packages/lib_core/lib/src/components/voice_note_player.dart
packages/lib_core/lib/src/repositories/project_repo.dart
packages/lib_core/test/repositories/project_repo_test.dart
storage.rules
tools/run_rules_tests.bat
tools/run_rules_tests.sh
tools/seed_operator.mjs
tools/src/bhaiya_permissions.test.ts
tools/src/cross_tenant_integrity.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Force' in C:\Alok\Business Projects\Almira-Project
 succeeded in 481ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----         5/12/2026  11:35 PM                .codex-review                                                        
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
d--h--         5/16/2026   8:25 AM                .git                                                                 
d-----         4/11/2026  12:45 PM                .github                                                              
d-----         4/30/2026   3:19 PM                .idea                                                                
d-----          5/4/2026   6:20 PM                .playwright-mcp                                                      
d-----          5/4/2026   4:29 PM                .remember                                                            
d-----         4/26/2026  11:51 PM                .serena                                                              
d-----          5/7/2026   6:23 PM                .tmp-config                                                          
d-----          5/4/2026   3:52 PM                .tmp-xdg                                                             
d-----         4/12/2026   7:32 AM                apps                                                                 
d-----          5/4/2026   3:49 PM                assets                                                               
d-----          5/7/2026   9:47 AM                docs                                                                 
d-----          5/7/2026  10:12 AM                functions                                                            
d-----         4/11/2026   9:21 AM                packages                                                             
d-----         5/15/2026   9:02 PM                tools                                                                
d-----         4/10/2026   9:31 PM                _bmad                                                                
d-----         4/10/2026   9:31 PM                _bmad-output                                                         
-a----         5/16/2026   8:09 AM           1225 .codex-review-passed                                                 
-a----          5/4/2026   3:49 PM            707 .firebaserc                                                          
-a----          5/8/2026   4:12 PM           3674 .gitignore                                                           
-a----         4/11/2026   9:20 AM           1841 analysis_options.yaml                                                
-a----          5/7/2026   7:16 PM          12214 CLAUDE.md                                                            
-a----         4/11/2026   7:09 PM           9246 CONTRIBUTING.md                                                      
-a----          5/4/2026   3:49 PM           1660 firebase.json                                                        
-a----         5/15/2026  10:05 PM         444954 firestore-debug.log                                                  
-a----          5/6/2026   9:57 PM           1633 firestore.indexes.json                                               
-a----         5/15/2026   9:36 PM          78093 firestore.rules                                                      
-a----          5/6/2026   9:57 PM           2465 melos.yaml                                                           
-a----         4/30/2026   3:19 PM            517 melos_yugma_dukaan.iml                                               
-a----         4/12/2026   4:15 PM           8077 pubspec.lock                                                         
-a----         4/11/2026   9:20 AM            517 pubspec.yaml                                                         
-a----         4/11/2026   9:20 AM           4687 README.md                                                            
-a----          5/4/2026   3:49 PM         138512 snap_current_store.jpg                                               
-a----          5/4/2026   3:49 PM         237754 snap_premium_store.jpg                                               
-a----         5/15/2026  10:00 PM           7816 storage.rules                                                        



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- functions/src/signup_new_operator.ts functions/src/provision_new_shop.ts functions/src/index.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:
diff --git a/functions/src/index.ts b/functions/src/index.ts
index 3d45e94..4691fd9 100644
--- a/functions/src/index.ts
+++ b/functions/src/index.ts
@@ -20,6 +20,7 @@
 //   - provisionNewShop (WS4 — admin-only HTTPS Callable, yugmaAdmin claim required)
 //   - aggregateCostAttribution (WS6.3 — scheduled daily 12:00 IST)
 //   - firestoreBackup (prod-readiness A9 — scheduled daily 04:00 IST)
+//   - signupNewOperator (B4 — invited-operator self-provisioning HTTPS Callable)
 // =============================================================================
 
 import * as admin from 'firebase-admin';
@@ -45,3 +46,4 @@ export { provisionNewShop } from './provision_new_shop';
 export { aggregateCostAttribution } from './aggregate_cost_attribution';
 export { updateMessagePreview } from './update_message_preview';
 export { firestoreBackup } from './firestore_backup';
+export { signupNewOperator } from './signup_new_operator';
diff --git a/functions/src/provision_new_shop.ts b/functions/src/provision_new_shop.ts
index e97bc0f..50e595d 100644
--- a/functions/src/provision_new_shop.ts
+++ b/functions/src/provision_new_shop.ts
@@ -138,8 +138,19 @@ export const provisionNewShop = onCall(
 
     await batch.commit();
 
-    // (d) Custom claims
+    // (d) Custom claims — merged, not replaced.
+    //
+    // Codex r8 #4: setCustomUserClaims REPLACES the entire custom claims
+    // map. If the owner account already carries an orthogonal claim
+    // (e.g. yugmaAdmin), calling setCustomUserClaims with just
+    // {shopId, role} would silently revoke it. Read existing claims and
+    // merge — only shopId+role are owned by this function.
+    const existingOwnerRecord = await admin.auth().getUser(ownerUid);
+    const existingOwnerClaims =
+      (existingOwnerRecord.customClaims as Record<string, unknown> | undefined) ??
+      {};
     await admin.auth().setCustomUserClaims(ownerUid, {
+      ...existingOwnerClaims,
       shopId: slug,
       role: 'bhaiya',
     });
diff --git a/functions/src/signup_new_operator.ts b/functions/src/signup_new_operator.ts
new file mode 100644
index 0000000..7867340
--- /dev/null
+++ b/functions/src/signup_new_operator.ts
@@ -0,0 +1,343 @@
+// =============================================================================
+// signupNewOperator — Callable provisioning for invited operators.
+//
+// HTTPS Callable (onCall, Gen 2, asia-south1).
+//
+// CALLER:  A Google-signed-in user who has just authenticated with their
+//          invited Google account but has no shopId/role custom claim yet.
+//          The shopkeeper_app calls this function once after Google Sign-In
+//          when OpsAuthController detects the operator is in the
+//          "unauthorized" state (no shopId claim).
+//
+// AUTH CONTRACT:
+//   - request.auth must be set (Google-signed user).
+//   - email_verified must be true on the caller's token. Firebase Google
+//     Sign-In already gates this — Google never issues an unverified email.
+//   - No claim is required. This is the bootstrap path — the user has not
+//     yet been provisioned.
+//
+// IDEMPOTENCY:
+//   - If the caller already has a shopId+role claim, the function returns
+//     {alreadyProvisioned: true, shopId, role} without writing.
+//   - If no pending invite matches the caller's email across any shop,
+//     returns {provisioned: false, reason: 'no_invite'}. The client surfaces
+//     this as the "not authorized" state.
+//
+// ON MATCH:
+//   1. /shops/{shopId}/operators/{request.auth.uid} doc is created
+//      with {uid, shopId, role, displayName, email, joinedAt}.
+//   2. Custom claims {shopId, role} are set on the caller via Admin SDK.
+//   3. The pending invite doc is deleted from
+//      /shops/{shopId}/operators/{pending_doc_id}.
+//   4. Audit row written to
+//      /system/operator_provisioning_log/{shopId}/{auto-id}.
+//
+// SECURITY:
+//   - Clients NEVER set custom claims directly. Only Admin SDK does.
+//   - The Firestore rule for /shops/{shopId}/operators requires
+//     callerRole()=='bhaiya' for client writes — so a non-bhaiya cannot
+//     create or modify operator docs from the client. This function uses
+//     Admin SDK, which bypasses rules, so it can write any operator doc.
+//   - The bhaiya-creates-pending-invite step (UI flow in
+//     apps/shopkeeper_app/lib/features/settings) is unchanged: a bhaiya
+//     authorises an invitee by writing /shops/{shopId}/operators/pending_X
+//     with their email + role; this function later promotes that pending
+//     doc to a real operator entry keyed by the invitee's UID.
+//
+// WHY CALLABLE (NOT auth blocking trigger):
+//   firebase-functions v2 identity blocking functions
+//   (beforeUserCreated / beforeUserSignedIn) require Google Cloud Identity
+//   Platform (GCIP), which is a paid upgrade per the Firebase Blaze plan
+//   docs. Yugma Dukaan's free-tier posture (CLAUDE.md "free features only")
+//   forbids the paid upgrade. A callable invoked at sign-in time from the
+//   client provides the same security guarantee (Admin SDK sets claims; the
+//   client cannot) without the paid dependency. The callable also avoids
+//   the rare-but-real blocking-function provisioning race where setCustomUserClaims
+//   inside a blocking function silently no-ops if the token has already
+//   been minted.
+//
+// See also:
+//   - docs/runbook/operator_provisioning.md (updated to describe the actual flow)
+//   - firestore.rules — /shops/{shopId}/operators rule
+// =============================================================================
+
+import * as admin from 'firebase-admin';
+import { onCall, HttpsError } from 'firebase-functions/v2/https';
+import { logger } from 'firebase-functions/v2';
+
+export const signupNewOperator = onCall(
+  {
+    region: 'asia-south1',
+    memory: '256MiB',
+    timeoutSeconds: 30,
+    // Same App Check posture as the other operator-facing callables
+    // (provisionNewShop, generateWaMeLink). Rejects calls from
+    // unattested clients.
+    enforceAppCheck: true,
+  },
+  async (request) => {
+    if (!request.auth) {
+      throw new HttpsError('unauthenticated', 'Sign in with Google first.');
+    }
+
+    const callerUid = request.auth.uid;
+    const callerEmail = (request.auth.token?.email as string | undefined)?.toLowerCase();
+    const emailVerified = request.auth.token?.email_verified === true;
+    const signInProvider =
+      (request.auth.token?.firebase as { sign_in_provider?: string } | undefined)
+        ?.sign_in_provider;
+
+    // ---- Idempotency: already provisioned? ----
+    //
+    // Codex r6 fix: do NOT short-circuit on claims alone. With the
+    // claims-before-batch order (codex-r4 fix), `setCustomUserClaims` can
+    // succeed but the following Firestore batch fail transiently — leaving
+    // the user with shopId+role claims but NO `/shops/{shopId}/operators/{uid}`
+    // doc. Returning `alreadyProvisioned: true` here would let the client
+    // proceed to read the operator doc, find null, and surface unauthorized
+    // — stuck without manual repair.
+    //
+    // Verify the operator doc actually exists at the claimed path before
+    // declaring victory. If claims present but doc missing → fall through to
+    // the normal invite-match flow, which will run the batch again (and the
+    // existing-doc recovery branch handles the case where the operator doc
+    // is later found to exist after all).
+    const db = admin.firestore();
+    const existingShopId = request.auth.token?.shopId as string | undefined;
+    const existingRole = request.auth.token?.role as string | undefined;
+    if (
+      existingShopId &&
+      existingShopId.length > 0 &&
+      existingRole &&
+      ['bhaiya', 'beta', 'munshi'].includes(existingRole)
+    ) {
+      const opDocSnap = await db
+        .collection('shops')
+        .doc(existingShopId)
+        .collection('operators')
+        .doc(callerUid)
+        .get();
+      if (opDocSnap.exists) {
+        logger.info('signupNewOperator: caller already provisioned', {
+          callerUid,
+          shopId: existingShopId,
+          role: existingRole,
+        });
+        return {
+          alreadyProvisioned: true,
+          shopId: existingShopId,
+          role: existingRole,
+        };
+      }
+      logger.warn(
+        'signupNewOperator: claim present but operator doc missing — ' +
+          'falling through to re-provision (recovery from prior partial commit)',
+        {
+          callerUid,
+          shopId: existingShopId,
+          role: existingRole,
+        },
+      );
+      // Fall through to the invite-match + batch flow. The existing-doc
+      // recovery branch later in this function will handle the case where
+      // the doc reappears between this check and the batch commit.
+    }
+
+    if (!callerEmail) {
+      throw new HttpsError(
+        'failed-precondition',
+        'Caller has no email on their token. Sign in with Google.',
+      );
+    }
+    if (!emailVerified) {
+      // Google Sign-In always sets email_verified=true; this is a
+      // defense-in-depth check against an alternate provider being added later.
+      throw new HttpsError(
+        'failed-precondition',
+        'Email must be verified before provisioning. Re-sign in with Google.',
+      );
+    }
+    if (signInProvider !== 'google.com') {
+      // Operators must use Google Sign-In per S4.1. Anonymous or phone
+      // sessions are customer-tier and must never reach the operator
+      // provisioning surface.
+      throw new HttpsError(
+        'permission-denied',
+        `Operator provisioning requires Google Sign-In (got '${signInProvider}').`,
+      );
+    }
+
+    // db was acquired in the idempotency check above; reuse it.
+
+    // ---- Search every shop for a matching pending invite ----
+    //
+    // The pending invite doc id is `pending_{timestamp}` per the
+    // settings_screen UI, and the doc body carries {email, role, shopId,
+    // displayName, status: 'pending_invite'}. We use a collectionGroup
+    // query over the `operators` sub-collection and filter by email +
+    // status. Only one match should exist; if multiple, we take the
+    // newest one and warn.
+    const inviteSnap = await db
+      .collectionGroup('operators')
+      .where('status', '==', 'pending_invite')
+      .where('email', '==', callerEmail)
+      .get();
+
+    if (inviteSnap.empty) {
+      logger.info('signupNewOperator: no pending invite for caller', {
+        callerUid,
+        callerEmail,
+      });
+      return { provisioned: false, reason: 'no_invite' };
+    }
+
+    // If somehow multiple invites match (shouldn't happen — a bhaiya
+    // would have to invite the same email across multiple shops), prefer
+    // the most recent addedAt and warn so we have a Crashlytics breadcrumb.
+    let inviteDoc = inviteSnap.docs[0];
+    if (inviteSnap.size > 1) {
+      logger.warn('signupNewOperator: multiple pending invites for one email', {
+        callerEmail,
+        count: inviteSnap.size,
+      });
+      const sorted = [...inviteSnap.docs].sort((a, b) => {
+        const aTs = (a.data().addedAt as admin.firestore.Timestamp | undefined)?.toMillis() ?? 0;
+        const bTs = (b.data().addedAt as admin.firestore.Timestamp | undefined)?.toMillis() ?? 0;
+        return bTs - aTs;
+      });
+      inviteDoc = sorted[0];
+    }
+
+    const invite = inviteDoc.data();
+    const shopId = invite.shopId as string | undefined;
+    const role = invite.role as string | undefined;
+    const displayName = (invite.displayName as string | undefined) ?? callerEmail;
+
+    if (!shopId || typeof shopId !== 'string' || shopId.length === 0) {
+      throw new HttpsError(
+        'internal',
+        'Pending invite is missing shopId. Ask bhaiya to re-issue the invite.',
+      );
+    }
+    if (!role || !['bhaiya', 'beta', 'munshi'].includes(role)) {
+      throw new HttpsError(
+        'internal',
+        `Pending invite has an invalid role '${role}'. Ask bhaiya to re-issue.`,
+      );
+    }
+
+    // Reject if an active operator doc already exists at the target UID —
+    // would mean a previous provisioning succeeded but the claim was never
+    // applied. Surface this explicitly rather than silently overwrite.
+    const existingOpRef = db
+      .collection('shops')
+      .doc(shopId)
+      .collection('operators')
+      .doc(callerUid);
+    // Codex r8 finding #4: setCustomUserClaims REPLACES the entire custom
+    // claims map. An invited account that already holds an orthogonal
+    // claim (e.g. yugmaAdmin issued by provisionNewShop or by Yugma Labs
+    // ops) would silently lose it the moment we call setCustomUserClaims
+    // with just {shopId, role}. Read the user's existing claims first and
+    // merge — only shopId+role are owned by this function.
+    const existingUserRecord = await admin.auth().getUser(callerUid);
+    const existingCustomClaims =
+      (existingUserRecord.customClaims as Record<string, unknown> | undefined) ??
+      {};
+    const mergedClaims = { ...existingCustomClaims, shopId, role };
+
+    const existingOpSnap = await existingOpRef.get();
+    if (existingOpSnap.exists) {
+      // Re-issue claims to recover from the "claim missing but doc exists"
+      // case — common when an operator was provisioned manually before
+      // this function landed.
+      await admin.auth().setCustomUserClaims(callerUid, mergedClaims);
+      // Best-effort delete the pending invite if it's still around.
+      try {
+        await inviteDoc.ref.delete();
+      } catch (err) {
+        logger.warn('signupNewOperator: pending invite delete failed', {
+          err: err instanceof Error ? err.message : String(err),
+        });
+      }
+      logger.info('signupNewOperator: re-issued claims for existing operator doc', {
+        callerUid,
+        shopId,
+        role,
+      });
+      return { provisioned: true, shopId, role, reissued: true };
+    }
+
+    // ---- Provisioning: claims first, then Firestore batch ----
+    //
+    // Order matters for failure-mode recovery:
+    //   1. Set custom claims FIRST. If this fails, the pending invite still
+    //      exists and the operator can retry — no data is in an inconsistent
+    //      state. The operator doc has not been created yet, so there is
+    //      nothing to roll back.
+    //   2. Commit the batch (create operator doc, delete invite) AFTER claims
+    //      succeed. If the batch fails, the operator already has claims and
+    //      can sign in — the next sign-in will find the invite gone (or if the
+    //      operator doc was written before the delete failed, it is valid).
+    //
+    // Previous order (batch then claims) left operators stuck: invite deleted,
+    // operator doc present, but no working claim → every subsequent sign-in
+    // returned "no_invite" and required manual admin repair.
+    //
+    // Codex r8 #4: pass the merged claims so we don't wipe pre-existing
+    // orthogonal claims (yugmaAdmin, etc).
+    await admin.auth().setCustomUserClaims(callerUid, mergedClaims);
+
+    // ---- Atomic Firestore writes ----
+    const batch = db.batch();
+
+    batch.set(existingOpRef, {
+      uid: callerUid,
+      shopId,
+      role,
+      displayName,
+      email: callerEmail,
+      joinedAt: admin.firestore.FieldValue.serverTimestamp(),
+      status: 'active',
+    });
+
+    // Delete the pending invite doc only AFTER claims are set.
+    batch.delete(inviteDoc.ref);
+
+    await batch.commit();
+
+    // Best-effort audit — never blocks the success return.
+    try {
+      await db
+        .collection('system')
+        .doc('operator_provisioning_log')
+        .collection(shopId)
+        .add({
+          provisionedAt: admin.firestore.FieldValue.serverTimestamp(),
+          shopId,
+          operatorUid: callerUid,
+          operatorEmail: callerEmail,
+          role,
+          inviteDocPath: inviteDoc.ref.path,
+        });
+    } catch (err) {
+      logger.error('signupNewOperator: audit log write failed (non-fatal)', {
+        callerUid,
+        shopId,
+        error: err instanceof Error ? err.message : String(err),
+      });
+    }
+
+    logger.info('signupNewOperator: provisioned successfully', {
+      callerUid,
+      shopId,
+      role,
+    });
+
+    // Client should sign out + back in (or call user.getIdToken(true)) so
+    // the refreshed token carries the new shopId+role claim. The
+    // shopkeeper_app surfaces a "almost there — refreshing your access"
+    // banner during that brief window.
+    return { provisioned: true, shopId, role };
+  },
+);
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/auth/auth_controller.dart apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart apps/shopkeeper_app/lib/providers.dart apps/shopkeeper_app/lib/main.dart apps/shopkeeper_app/lib/firebase_env.dart apps/shopkeeper_app/lib/routes/router.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 461ms:
diff --git a/apps/shopkeeper_app/lib/features/auth/auth_controller.dart b/apps/shopkeeper_app/lib/features/auth/auth_controller.dart
index 83ab11d..de89483 100644
--- a/apps/shopkeeper_app/lib/features/auth/auth_controller.dart
+++ b/apps/shopkeeper_app/lib/features/auth/auth_controller.dart
@@ -13,6 +13,7 @@
 import 'dart:async';
 
 import 'package:cloud_firestore/cloud_firestore.dart';
+import 'package:cloud_functions/cloud_functions.dart';
 import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:lib_core/lib_core.dart';
 import 'package:logging/logging.dart';
@@ -44,12 +45,18 @@ class OpsAuthState {
     required this.status,
     this.user,
     this.operator,
+    this.shopId, // from custom claim; null until authorized
   });
 
   final OpsAuthStatus status;
   final AppUser? user;
   final Operator? operator;
 
+  /// Real shopId from the operator's Firebase custom claim (`token.shopId`).
+  /// Null until the operator is authorized. Falls back to the flagship shop
+  /// in [resolvedShopIdProvider] when null.
+  final String? shopId;
+
   /// Factory for the initial loading state.
   static const loading = OpsAuthState(status: OpsAuthStatus.loading);
 
@@ -122,18 +129,85 @@ class OpsAuthController extends AsyncNotifier<OpsAuthState> {
   /// Look up the operator doc and start watching for live changes.
   /// Role is resolved from ID-token claims (matching Firestore rule layer);
   /// the Operator doc provides displayName, email, joinedAt, permissions.
+  ///
+  /// Tenant-correctness contract (multi-shop):
+  ///   1. We fetch the operator's custom claims BEFORE building OperatorRepo.
+  ///   2. A missing `shopId` claim is treated as **unauthorized** — we DO
+  ///      NOT silently fall back to `ShopIdProvider.flagshipShopId` for the
+  ///      operator lookup. The flagship default is only safe for boot /
+  ///      pre-auth UI placeholders; using it to *authorize* a signed-in
+  ///      operator against the flagship shop's data is a cross-tenant leak
+  ///      (any Google-signed user whose claim has not been issued yet
+  ///      would resolve against `sunil-trading-company`).
+  ///   3. We build OperatorRepo with the **claimed** shopId so reads land
+  ///      in the operator's actual tenant, not the flagship.
+  ///   4. Observability tags are only updated AFTER a real shopId is
+  ///      resolved — they must never log flagship for a foreign operator.
   Future<OpsAuthState> _resolveOperator(AppUser user) async {
     final authProvider = ref.read(shopkeeperAuthProviderInstance);
-    final shopIdProvider = ref.read(shopIdProviderProvider);
     final firestore = FirebaseFirestore.instance;
-    final operatorRepo = OperatorRepo(
-      firestore: firestore,
-      shopIdProvider: shopIdProvider,
-    );
 
-    // Resolve role from token claims — this is what Firestore security rules
-    // see on `request.auth.token.role`, so it is the authoritative source.
-    final claims = await authProvider.getTokenClaims(forceRefresh: true);
+    // Force-refresh claims so a freshly provisioned operator (claims set
+    // server-side moments ago by signupNewOperator) sees them on this turn.
+    var claims = await authProvider.getTokenClaims(forceRefresh: true);
+    var claimedShopId = claims['shopId'] as String?;
+
+    if (claimedShopId == null || claimedShopId.isEmpty) {
+      // No shopId claim yet. Two possibilities:
+      //   (a) A bhaiya invited this Google email — the pending invite doc
+      //       exists, but the user just signed in for the first time so
+      //       signupNewOperator hasn't run yet. Calling the callable here
+      //       promotes the pending invite to a real operator doc and
+      //       issues the {shopId, role} custom claim.
+      //   (b) This is a stranger / un-invited Google account. The function
+      //       returns { provisioned: false, reason: 'no_invite' } and we
+      //       surface unauthorized — exactly the same outcome as if the
+      //       function did not exist.
+      // Either way the rule layer would (correctly) deny reads under any
+      // shop's operators collection — we DO NOT silently probe the
+      // flagship shop. Observability tags are intentionally NOT updated
+      // until a real shopId is resolved.
+      _log.warning(
+        'token claim "shopId" missing/empty for uid=${user.uid} — '
+        'attempting signupNewOperator self-provisioning',
+      );
+
+      final didProvision = await _attemptSelfProvisioning(user);
+      if (!didProvision) {
+        return OpsAuthState(
+          status: OpsAuthStatus.unauthorized,
+          user: user,
+        );
+      }
+
+      // Force-refresh again so the freshly-issued custom claims land on
+      // the local token. Without the refresh, the next getIdToken() call
+      // would still return the pre-provisioning token.
+      claims = await authProvider.getTokenClaims(forceRefresh: true);
+      claimedShopId = claims['shopId'] as String?;
+      if (claimedShopId == null || claimedShopId.isEmpty) {
+        // The callable claimed success but the refresh did not pick up
+        // the claim. Surface unauthorized so the user can sign out + back
+        // in to force a full token mint.
+        _log.warning(
+          'self-provisioning succeeded but shopId claim still missing '
+          'on refreshed token — sign out and back in to refresh',
+        );
+        return OpsAuthState(
+          status: OpsAuthStatus.unauthorized,
+          user: user,
+        );
+      }
+    }
+
+    // Both branches above exit (return) when claimedShopId is still null/empty,
+    // so flow analysis has already promoted it to non-null. The local copy
+    // gives every site below a clearly non-nullable name to use.
+    final resolvedShopId = claimedShopId;
+
+    _log.info('shopId claim resolved: "$resolvedShopId" for uid=${user.uid}');
+
+    // Resolve role from claims — this is what Firestore security rules see.
     final roleStr = claims['role'] as String? ?? '';
     final role = OperatorRole.values.firstWhere(
       (r) => r.name == roleStr,
@@ -146,8 +220,107 @@ class OpsAuthController extends AsyncNotifier<OpsAuthState> {
       },
     );
 
+    // Build OperatorRepo against the CLAIMED shopId — never the flagship
+    // default. This is the tenant-correctness fix: an operator of shop_2
+    // must look up their doc under /shops/shop_2/operators/{uid}, not
+    // /shops/<flagship>/operators/{uid}.
+    final operatorRepo = OperatorRepo(
+      firestore: firestore,
+      shopIdProvider: ShopIdProvider(resolvedShopId),
+    );
+
+    // Update observability tags with the definitive shopId. Deliberately
+    // performed AFTER the claim check so a no-claim Google user never
+    // leaves flagship-tagged crash reports behind.
+    unawaited(
+      Observability.crashlytics.setCustomKey('shopId', resolvedShopId),
+    );
+    unawaited(
+      Observability.analytics.setUserProperty(
+        name: 'shopId',
+        value: resolvedShopId,
+      ),
+    );
+
     try {
-      final op = await operatorRepo.getByUid(user.uid);
+      var op = await operatorRepo.getByUid(user.uid);
+      // Effective claim-derived values that may be replaced by the recovery
+      // branch below. Initialized from the pre-recovery resolution; if
+      // signupNewOperator reissues claims with different shopId/role, the
+      // recovery branch rebinds these to the new values.
+      var effectiveShopId = resolvedShopId;
+      var effectiveRole = role;
+      var effectiveRepo = operatorRepo;
+
+      // Codex r7 finding #3: claim-set-but-doc-missing recovery.
+      //
+      // The codex-r4 fix on the server side moved setCustomUserClaims BEFORE
+      // the Firestore batch commit. If the batch fails transiently, the user
+      // is left with valid {shopId, role} claims but no
+      // /shops/{shopId}/operators/{uid} doc. Without this recovery branch,
+      // the next sign-in resolves the claims, looks up the doc here, finds
+      // null, and returns `unauthorized` permanently — the server-side
+      // signupNewOperator recovery branch is never reached because we only
+      // call it when shopId claim is missing.
+      //
+      // Trigger self-provisioning once for this case. The callable's
+      // idempotency check (r6) verifies whether the doc actually exists at
+      // the claimed path; if claim+doc both present it returns
+      // alreadyProvisioned (no-op), otherwise it re-runs the batch using
+      // the same pending-invite query.
+      //
+      // Codex r8 finding #3: after a recovery, the refreshed token may
+      // carry a different shopId/role than the pre-recovery claim (a
+      // bhaiya may have re-issued the invite under a different shop or
+      // role between the partial commit and this sign-in). Re-read the
+      // claims and rebuild OperatorRepo + role against the NEW values
+      // before declaring authorization.
+      if (op == null) {
+        _log.warning(
+          'operator doc missing despite shopId claim — '
+          'attempting signupNewOperator recovery for uid=${user.uid} '
+          'shopId=$resolvedShopId',
+        );
+        final didRecover = await _attemptSelfProvisioning(user);
+        if (didRecover) {
+          // Force-refresh and rebind to the post-recovery claims.
+          final recoveredClaims =
+              await authProvider.getTokenClaims(forceRefresh: true);
+          final recoveredShopId =
+              (recoveredClaims['shopId'] as String?) ?? '';
+          final recoveredRoleStr =
+              (recoveredClaims['role'] as String?) ?? '';
+          if (recoveredShopId.isEmpty) {
+            _log.warning(
+              'recovery succeeded but refreshed token still missing shopId — '
+              'returning unauthorized (sign out + back in to refresh)',
+            );
+            return OpsAuthState(
+              status: OpsAuthStatus.unauthorized,
+              user: user,
+            );
+          }
+          effectiveShopId = recoveredShopId;
+          effectiveRole = OperatorRole.values.firstWhere(
+            (r) => r.name == recoveredRoleStr,
+            orElse: () => OperatorRole.beta,
+          );
+          effectiveRepo = OperatorRepo(
+            firestore: firestore,
+            shopIdProvider: ShopIdProvider(effectiveShopId),
+          );
+          // Refresh observability tags if the recovered shopId differs.
+          if (effectiveShopId != resolvedShopId) {
+            unawaited(Observability.crashlytics
+                .setCustomKey('shopId', effectiveShopId));
+            unawaited(Observability.analytics.setUserProperty(
+              name: 'shopId',
+              value: effectiveShopId,
+            ));
+          }
+          op = await effectiveRepo.getByUid(user.uid);
+        }
+      }
 
       if (op == null) {
         _log.info('operator doc not found for uid=${user.uid} — unauthorized');
@@ -158,21 +331,27 @@ class OpsAuthController extends AsyncNotifier<OpsAuthState> {
       }
 
       _log.info(
-        'operator resolved: uid=${user.uid} role=${role.name} (from claims)',
+        'operator resolved: uid=${user.uid} role=${effectiveRole.name} '
+        'shopId=$effectiveShopId (from claims)',
       );
 
       // Touch lastActiveAt for burnout telemetry (non-blocking).
-      unawaited(operatorRepo.touchLastActive(user.uid));
+      unawaited(effectiveRepo.touchLastActive(user.uid));
 
       // Start watching the operator doc for live deletions / role changes.
-      _startOperatorWatch(operatorRepo, user.uid);
+      // MUST use effectiveRepo (post-recovery scope) so the watch points at
+      // the same tenant we just read from.
+      _startOperatorWatch(effectiveRepo, user.uid);
 
       return OpsAuthState(
         status: OpsAuthStatus.authorized,
         user: user,
-        // Role from token claims; rest (displayName, email, joinedAt,
-        // permissions) from the Operator doc.
-        operator: op.copyWith(role: role),
+        // Role from refreshed token claims; rest (displayName, email,
+        // joinedAt, permissions) from the Operator doc.
+        operator: op.copyWith(role: effectiveRole),
+        // Real shopId from the refreshed custom claim — resolvedShopIdProvider
+        // will propagate this to every downstream repo and provider.
+        shopId: effectiveShopId,
       );
     } on OperatorRepoException catch (e) {
       if (e.code == 'permission-denied') {
@@ -185,6 +364,59 @@ class OpsAuthController extends AsyncNotifier<OpsAuthState> {
     }
   }
 
+  /// Call the `signupNewOperator` Cloud Function once to see if this
+  /// Google-signed user matches a pending invite a bhaiya already wrote.
+  /// Returns true when a fresh claim was issued (caller must refresh the
+  /// token), false otherwise.
+  ///
+  /// Failure modes are all swallowed and treated as "no provisioning" —
+  /// the user lands on the unauthorized banner. We never throw out of
+  /// this method because (a) the controller has already moved into the
+  /// "resolving" state and an unhandled exception there would surface as
+  /// a crash, and (b) "no invite" is a legitimate, common outcome (any
+  /// Google user can attempt to sign in).
+  ///
+  /// Network failures are logged but not retried — the user can pull
+  /// down the sign-in screen to retry, or sign out + back in.
+  Future<bool> _attemptSelfProvisioning(AppUser user) async {
+    try {
+      final functions = FirebaseFunctions.instanceFor(region: 'asia-south1');
+      final callable = functions.httpsCallable('signupNewOperator');
+      final result = await callable
+          .call<Map<String, dynamic>>(<String, dynamic>{}).timeout(
+        const Duration(seconds: 15),
+        onTimeout: () => throw TimeoutException(
+          'signupNewOperator did not respond within 15 s',
+        ),
+      );
+      final data = Map<String, dynamic>.from(result.data);
+      final provisioned = data['provisioned'] == true;
+      final alreadyProvisioned = data['alreadyProvisioned'] == true;
+      if (provisioned || alreadyProvisioned) {
+        _log.info(
+          'signupNewOperator succeeded for uid=${user.uid}: '
+          'shopId=${data['shopId']} role=${data['role']} '
+          'reissued=${data['reissued'] == true}',
+        );
+        return true;
+      }
+      _log.info(
+        'signupNewOperator returned no_invite for uid=${user.uid} — '
+        'this Google account has not been invited',
+      );
+      return false;
+    } on FirebaseFunctionsException catch (e) {
+      _log.warning(
+        'signupNewOperator threw FirebaseFunctionsException: '
+        '${e.code} ${e.message}',
+      );
+      return false;
+    } on Object catch (e, st) {
+      _log.warning('signupNewOperator failed: $e\n$st');
+      return false;
+    }
+  }
+
   /// Watch the operator doc for live deletions. If the doc disappears
   /// while the user is signed in, transition to permissionRevoked.
   void _startOperatorWatch(OperatorRepo repo, String uid) {
diff --git a/apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart b/apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart
index 98877ad..50a1202 100644
--- a/apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart
+++ b/apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart
@@ -84,6 +84,29 @@ class OpsSignInScreen extends ConsumerWidget {
                 },
               ),
 
+              // Sign-out escape hatch — visible when stuck in unauthorized or
+              // permissionRevoked so the operator can switch Google accounts.
+              if (authState.value?.status == OpsAuthStatus.unauthorized ||
+                  authState.value?.status == OpsAuthStatus.permissionRevoked)
+                Padding(
+                  padding: const EdgeInsets.only(top: YugmaSpacing.s3),
+                  child: TextButton(
+                    onPressed: authState.isLoading
+                        ? null
+                        : () => ref
+                            .read(opsAuthControllerProvider.notifier)
+                            .signOut(),
+                    child: Text(
+                      strings.signOutLabel,
+                      style: TextStyle(
+                        fontFamily: YugmaFonts.devaBody,
+                        fontSize: YugmaTypeScale.bodySmall,
+                        color: YugmaColors.textSecondary,
+                      ),
+                    ),
+                  ),
+                ),
+
               // Error display
               if (authState.hasError)
                 Padding(
diff --git a/apps/shopkeeper_app/lib/firebase_env.dart b/apps/shopkeeper_app/lib/firebase_env.dart
new file mode 100644
index 0000000..a456bea
--- /dev/null
+++ b/apps/shopkeeper_app/lib/firebase_env.dart
@@ -0,0 +1,103 @@
+// ignore_for_file: type=lint
+//
+// Firebase environment selector for the shopkeeper app.
+//
+// Controlled via --dart-define=FIREBASE_ENV=dev|staging|prod at build time.
+// Defaults to 'dev' if not specified — but ONLY in debug builds. Release and
+// profile builds REJECT a missing or 'dev' FIREBASE_ENV at startup so that
+// a plain `flutter build apk --release` cannot silently ship pointing at the
+// dev Firebase project.
+//
+// Usage:
+//   flutter run                                              # dev (default, debug)
+//   flutter run --dart-define=FIREBASE_ENV=staging           # staging in debug
+//   flutter build apk --release --dart-define=FIREBASE_ENV=prod
+//   flutter build apk --release --dart-define=FIREBASE_ENV=staging
+//
+// Why the hard guard exists:
+// A B2B app silently talking to a dev Firebase project is an enterprise-grade
+// security incident: dev rules are looser, dev data may contain test secrets,
+// and operational telemetry would land in the wrong console. The guard
+// converts the previous "documentation-only" convention into a startup
+// failure that fires BEFORE Firebase.initialize() ever runs.
+//
+// Verified by:
+//   - Debug without FIREBASE_ENV → still runs against dev (developer ergonomics).
+//   - Release/profile without FIREBASE_ENV → assertFirebaseEnvAllowed throws
+//     a StateError before any network traffic.
+//   - Release with FIREBASE_ENV=prod → uses prod options.
+//   - Release with FIREBASE_ENV=staging → uses staging options.
+//   - Release with FIREBASE_ENV=dev → assertFirebaseEnvAllowed throws (explicit
+//     'dev' in release is still rejected — only debug may use dev).
+import 'package:firebase_core/firebase_core.dart';
+import 'package:flutter/foundation.dart';
+
+/// The compile-time --dart-define value, or null if the developer did not
+/// pass one. We keep this distinct from the resolved value so that the
+/// release-mode guard can distinguish "missing flag" from "explicit dev".
+const String? _kEnvRaw = bool.hasEnvironment('FIREBASE_ENV')
+    ? String.fromEnvironment('FIREBASE_ENV')
+    : null;
+
+/// The Firebase environment name for the current build.
+///
+/// In debug mode, defaults to 'dev' when no --dart-define is passed.
+/// In release/profile mode, [assertFirebaseEnvAllowed] must have been called
+/// before this is read — otherwise an explicit FIREBASE_ENV is required.
+String get firebaseEnv => _kEnvRaw ?? 'dev';
+
+/// Whether [firebaseEnv] was selected by an explicit --dart-define
+/// (vs falling back to the debug-only 'dev' default).
+bool get firebaseEnvWasExplicit => _kEnvRaw != null;
+
+/// Run BEFORE selecting a FirebaseOptions value. Throws [StateError] when:
+///   1. We are in a release or profile build AND
+///      a. FIREBASE_ENV was not provided, OR
+///      b. FIREBASE_ENV resolves to 'dev'.
+/// Debug builds without FIREBASE_ENV continue to default to dev, matching
+/// the developer-ergonomics behaviour of `flutter run`.
+///
+/// This guard fires BEFORE Firebase.initializeApp() so that no network traffic
+/// is ever sent to the wrong project on a misconfigured release build.
+void assertFirebaseEnvAllowed() {
+  final isReleaseLikeBuild = kReleaseMode || kProfileMode;
+  if (!isReleaseLikeBuild) {
+    return;
+  }
+  if (!firebaseEnvWasExplicit) {
+    throw StateError(
+      'Release/profile builds MUST specify FIREBASE_ENV at compile time.\n'
+      'Re-build with one of:\n'
+      '  flutter build apk --release --dart-define=FIREBASE_ENV=staging\n'
+      '  flutter build apk --release --dart-define=FIREBASE_ENV=prod\n'
+      'Refusing to start: a release build without an explicit env would '
+      'silently target yugma-dukaan-dev.',
+    );
+  }
+  if (firebaseEnv == 'dev') {
+    throw StateError(
+      'Release/profile builds MUST NOT use FIREBASE_ENV=dev.\n'
+      'The dev Firebase project (yugma-dukaan-dev) has looser security rules '
+      'and is reserved for local debug builds.\n'
+      'Re-build with --dart-define=FIREBASE_ENV=staging or =prod.',
+    );
+  }
+}
+
+/// Fail-fast check: if FIREBASE_ENV=prod or FIREBASE_ENV=staging but the
+/// options file still contains placeholder values, throw immediately during
+/// app startup so the release build fails visibly rather than silently using
+/// wrong credentials.
+///
+/// This protects against a developer accidentally building a staging/prod APK
+/// without first running `flutterfire configure` for that environment.
+void assertFirebaseEnvConfigured(FirebaseOptions options) {
+  if (options.apiKey.contains('PLACEHOLDER')) {
+    throw StateError(
+      'Firebase options for FIREBASE_ENV=$firebaseEnv contain placeholder values. '
+      'Run `flutterfire configure --project yugma-dukaan-$firebaseEnv` and commit '
+      'the real options file before building for this environment.\n'
+      'DO NOT use dev Firebase in staging or production.',
+    );
+  }
+}
diff --git a/apps/shopkeeper_app/lib/main.dart b/apps/shopkeeper_app/lib/main.dart
index e9f3fe3..d2354fa 100644
--- a/apps/shopkeeper_app/lib/main.dart
+++ b/apps/shopkeeper_app/lib/main.dart
@@ -2,15 +2,16 @@
 // shopkeeper_app/main.dart — entrypoint for Sunil-bhaiya's ops app.
 //
 // Same bootstrap sequence as customer_app/main.dart, except:
-//   - shopId is resolved from the Google operator's custom claim after
-//     sign-in, NOT hardcoded at compile time. Until S4.1 lands (Sprint 3),
-//     we use the flagship shopId as the default.
+//   - shopId is resolved reactively from the operator's Firebase custom claim
+//     (`token.shopId`) via [resolvedShopIdProvider]. The flagship shop is used
+//     as the boot default until [OpsAuthController] authorizes the operator.
 //   - Auth flow is Google Sign-In (AuthTier.googleOperator), NOT anonymous.
 // =============================================================================
 
 import 'dart:async';
 
 import 'package:firebase_auth/firebase_auth.dart' as fb;
+import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
 import 'package:firebase_remote_config/firebase_remote_config.dart';
 import 'package:firebase_storage/firebase_storage.dart';
 import 'package:flutter/foundation.dart';
@@ -20,9 +21,11 @@ import 'package:lib_core/lib_core.dart';
 import 'package:logging/logging.dart';
 
 import 'app.dart';
-// Generated by `flutterfire configure`. Commit to git — points to dev
-// by default. Staging/prod bundles override at build time.
-import 'firebase_options.dart';
+import 'firebase_env.dart';
+import 'firebase_options_dev.dart';
+import 'firebase_options_prod.dart';
+import 'firebase_options_staging.dart';
+import 'providers.dart';
 
 Future<void> main() async {
   _configureLogging();
@@ -30,8 +33,32 @@ Future<void> main() async {
   await runZonedGuarded<Future<void>>(
     () async {
       WidgetsFlutterBinding.ensureInitialized();
+
+      // Refuse release/profile builds that didn't pick an explicit
+      // FIREBASE_ENV (or that picked 'dev'). Must run BEFORE we touch any
+      // FirebaseOptions class — otherwise a release build could resolve dev
+      // credentials and call Firebase.initializeApp() before we noticed.
+      assertFirebaseEnvAllowed();
+
+      final FirebaseOptions firebaseOptions;
+      switch (firebaseEnv) {
+        case 'prod':
+          firebaseOptions = ProdFirebaseOptions.currentPlatform;
+          assertFirebaseEnvConfigured(firebaseOptions);
+        case 'staging':
+          firebaseOptions = StagingFirebaseOptions.currentPlatform;
+          assertFirebaseEnvConfigured(firebaseOptions);
+        case 'dev':
+          firebaseOptions = DevFirebaseOptions.currentPlatform;
+        default:
+          throw StateError(
+            'Unknown FIREBASE_ENV value: "$firebaseEnv". '
+            'Must be one of: dev, staging, prod.',
+          );
+      }
+
       await FirebaseClient.initialize(
-        options: DefaultFirebaseOptions.currentPlatform,
+        options: firebaseOptions,
       );
 
       final remoteConfig = await RemoteConfigLoader.initialize();
@@ -45,8 +72,8 @@ Future<void> main() async {
 
       // WS6.1 — per-shop Crashlytics key + Analytics property so shopkeeper
       // incidents are filterable by shop in the Firebase console.
-      // Post-S4.1 this should use the real shopId from the operator's Google
-      // claim; for now the flagship shopId is the only valid value.
+      // Boot default: flagship shop. OpsAuthController overwrites these with
+      // the real shopId from the operator's custom claim in _resolveOperator().
       await Observability.crashlytics
           .setCustomKey('shopId', ShopIdProvider.flagshipShopId);
       await Observability.analytics.setUserProperty(
@@ -66,11 +93,13 @@ Future<void> main() async {
       runApp(
         ProviderScope(
           overrides: [
-            // Sprint 1 default. After S4.1 Google Sign-In lands (Sprint 3),
-            // the real shopId comes from the operator's custom claim.
-            shopIdProviderProvider.overrideWithValue(
-              const ShopIdProvider(ShopIdProvider.flagshipShopId),
-            ),
+            // Reactive shopId: resolvedShopIdProvider watches OpsAuthController
+            // and returns the operator's custom-claim shopId once authorized,
+            // falling back to the flagship shop during boot / pre-auth.
+            shopIdProviderProvider.overrideWith((ref) {
+              final shopId = ref.watch(resolvedShopIdProvider);
+              return ShopIdProvider(shopId);
+            }),
             shopkeeperAuthProviderInstance.overrideWithValue(authProvider),
           ],
           child: const ShopkeeperApp(),
@@ -106,11 +135,18 @@ final shopkeeperAuthProviderInstance = Provider<AuthProvider>((ref) {
 /// Singleton MediaStore for the shopkeeper app. Used by voice note recording,
 /// golden hour photo capture, and greeting management screens. Avoids ad-hoc
 /// MediaStoreCloudinaryFirebase construction per handoff §4 gotcha.
+///
+/// Injects the [killSwitchListenerProvider] probe so that catalog image and
+/// voice note uploads are blocked within <5 s of the ops team flipping the
+/// `cloudinary_uploads_blocked` or master `killSwitchActive` flag in
+/// Firestore (PRD I6.7 AC #7 + SAD ADR-007).
 final mediaStoreProvider = Provider<MediaStore>((ref) {
   final cloudName =
       FirebaseRemoteConfig.instance.getString(FeatureFlags.cloudinaryCloudName);
+  final listener = ref.watch(killSwitchListenerProvider);
   return MediaStoreCloudinaryFirebase(
     firebaseStorage: FirebaseStorage.instance,
     cloudinaryCloudName: cloudName.isNotEmpty ? cloudName : 'yugma-dukaan-dev',
+    isUploadKillSwitchActive: () => listener.isCloudinaryBlocked,
   );
 });
diff --git a/apps/shopkeeper_app/lib/providers.dart b/apps/shopkeeper_app/lib/providers.dart
new file mode 100644
index 0000000..5505b41
--- /dev/null
+++ b/apps/shopkeeper_app/lib/providers.dart
@@ -0,0 +1,56 @@
+// =============================================================================
+// providers.dart — app-level Riverpod providers for the shopkeeper app.
+//
+// Kept in a separate file from main.dart so that auth_controller.dart can
+// import main.dart (for shopkeeperAuthProviderInstance) without creating a
+// circular dependency — auth_controller ← main, main ← providers,
+// providers ← auth_controller.
+// =============================================================================
+
+import 'package:cloud_firestore/cloud_firestore.dart';
+import 'package:flutter_riverpod/flutter_riverpod.dart';
+import 'package:lib_core/lib_core.dart';
+
+import 'features/auth/auth_controller.dart';
+
+/// Reactive shopId provider — resolves to the operator's real shopId claim
+/// once authorized, falling back to the flagship shop during boot / pre-auth.
+///
+/// This is what [shopIdProviderProvider] is overridden with in [main.dart].
+/// Because it watches [opsAuthControllerProvider], any update to the auth
+/// state (sign-in, token refresh) automatically propagates the correct
+/// shopId to every downstream provider and repository.
+final resolvedShopIdProvider = Provider<String>((ref) {
+  final authState = ref.watch(opsAuthControllerProvider).valueOrNull;
+  if (authState?.status == OpsAuthStatus.authorized &&
+      authState?.shopId != null) {
+    return authState!.shopId!;
+  }
+  // Boot default / pre-auth / operator without a provisioned claim.
+  return ShopIdProvider.flagshipShopId;
+});
+
+/// KillSwitch listener scoped to the current operator's shop.
+///
+/// Watches `/shops/{shopId}/featureFlags/runtime` via Firestore onSnapshot
+/// for <5 s flag propagation per PRD I6.7 AC #7 + SAD ADR-007.
+///
+/// Starts watching as soon as [resolvedShopIdProvider] emits a shopId.
+/// Uses [RuntimeFeatureFlags.safeDefaults] (all flags off → fail-open) until
+/// the first snapshot arrives, so adapter probes called during app startup
+/// are safe.
+///
+/// Automatically disposes the Firestore subscription when the provider is
+/// no longer watched (e.g., on full app shutdown).
+final killSwitchListenerProvider = Provider<KillSwitchListener>((ref) {
+  final shopId = ref.watch(resolvedShopIdProvider);
+  final listener = KillSwitchListener(
+    firestore: FirebaseFirestore.instance,
+    shopId: shopId,
+  );
+  // Start the listener. Fire-and-forget — errors are logged internally with
+  // fail-open posture (see KillSwitchListener class doc comment).
+  listener.start();
+  ref.onDispose(() => listener.dispose());
+  return listener;
+});
diff --git a/apps/shopkeeper_app/lib/routes/router.dart b/apps/shopkeeper_app/lib/routes/router.dart
index 692f8f4..fb8b7ba 100644
--- a/apps/shopkeeper_app/lib/routes/router.dart
+++ b/apps/shopkeeper_app/lib/routes/router.dart
@@ -67,6 +67,17 @@ final shopkeeperRouterProvider = Provider<GoRouter>((ref) {
           return isOnSignIn ? null : '/sign-in';
 
         case OpsAuthStatus.authorized:
+          // Bhaiya-only routes: settings, deactivation flow, and greeting
+          // management (B1.8 AC #5). beta / munshi are redirected to /home;
+          // the screens themselves also render an unauthorized view as a
+          // defence-in-depth layer.
+          if (state.matchedLocation.startsWith('/settings') ||
+              state.matchedLocation.startsWith('/deactivate') ||
+              state.matchedLocation.startsWith('/greeting')) {
+            final role = authState.operator?.role;
+            if (role != OperatorRole.bhaiya) return '/home';
+          }
+
           // Allow navigation to sub-routes when authorized.
           if (isOnHome ||
               state.matchedLocation.startsWith('/inventory') ||
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/auth/auth_controller.dart | Select-Object -First 460 | ForEach-Object {"{0,4}: {1}" -f ($global:i=$global:i+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 543ms:
   1: // =============================================================================
   2: // AuthController â€” Riverpod AsyncNotifier for the shopkeeper ops app.
   3: //
   4: // Flow: Google sign-in --> load Operator doc --> determine role --> signal
   5: // ready or unauthorized per S4.1 ACs #1-6.
   6: //
   7: // Edge cases:
   8: //   - No network: cached operator doc allows offline read-only access
   9: //   - Operator doc deleted while signed in: permission-denied
  10: //   - Multiple Google accounts: standard account picker via AuthProvider
  11: // =============================================================================
  12: 
  13: import 'dart:async';
  14: 
  15: import 'package:cloud_firestore/cloud_firestore.dart';
  16: import 'package:cloud_functions/cloud_functions.dart';
  17: import 'package:flutter_riverpod/flutter_riverpod.dart';
  18: import 'package:lib_core/lib_core.dart';
  19: import 'package:logging/logging.dart';
  20: import 'package:shared_preferences/shared_preferences.dart';
  21: 
  22: import '../../main.dart';
  23: 
  24: /// The resolved auth state for the ops app.
  25: enum OpsAuthStatus {
  26:   /// Not yet determined â€” splash screen should be showing.
  27:   loading,
  28: 
  29:   /// No Google session â€” show the sign-in screen.
  30:   signedOut,
  31: 
  32:   /// Google session exists but no operator doc found.
  33:   unauthorized,
  34: 
  35:   /// Operator doc found and valid â€” grant scoped access.
  36:   authorized,
  37: 
  38:   /// Operator doc was deleted while signed in.
  39:   permissionRevoked,
  40: }
  41: 
  42: /// Holds the operator's resolved state after sign-in.
  43: class OpsAuthState {
  44:   const OpsAuthState({
  45:     required this.status,
  46:     this.user,
  47:     this.operator,
  48:     this.shopId, // from custom claim; null until authorized
  49:   });
  50: 
  51:   final OpsAuthStatus status;
  52:   final AppUser? user;
  53:   final Operator? operator;
  54: 
  55:   /// Real shopId from the operator's Firebase custom claim (`token.shopId`).
  56:   /// Null until the operator is authorized. Falls back to the flagship shop
  57:   /// in [resolvedShopIdProvider] when null.
  58:   final String? shopId;
  59: 
  60:   /// Factory for the initial loading state.
  61:   static const loading = OpsAuthState(status: OpsAuthStatus.loading);
  62: 
  63:   /// Factory for signed-out state.
  64:   static const signedOut = OpsAuthState(status: OpsAuthStatus.signedOut);
  65: }
  66: 
  67: /// Auth controller provider for the ops app.
  68: final opsAuthControllerProvider =
  69:     AsyncNotifierProvider<OpsAuthController, OpsAuthState>(
  70:   OpsAuthController.new,
  71: );
  72: 
  73: /// The ops auth controller. Manages:
  74: /// 1. Google sign-in via AuthProvider
  75: /// 2. Operator doc lookup via OperatorRepo
  76: /// 3. Reactive operator doc watching (deletion detection)
  77: /// 4. Sign-out with local storage cleanup
  78: class OpsAuthController extends AsyncNotifier<OpsAuthState> {
  79:   static final Logger _log = Logger('OpsAuthController');
  80: 
  81:   StreamSubscription<Operator?>? _operatorWatchSub;
  82: 
  83:   @override
  84:   Future<OpsAuthState> build() async {
  85:     // Clean up operator watch when provider is disposed.
  86:     ref.onDispose(() {
  87:       _operatorWatchSub?.cancel();
  88:     });
  89: 
  90:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
  91:     final currentUser = authProvider.currentUser;
  92: 
  93:     if (currentUser == null ||
  94:         currentUser.tier == AuthTier.signedOut ||
  95:         currentUser.isAnonymous) {
  96:       return OpsAuthState.signedOut;
  97:     }
  98: 
  99:     // User has a persisted Google session â€” check operator doc.
 100:     return _resolveOperator(currentUser);
 101:   }
 102: 
 103:   /// Trigger the Google sign-in flow and resolve operator status.
 104:   Future<void> signInWithGoogle() async {
 105:     state = const AsyncValue.loading();
 106: 
 107:     state = await AsyncValue.guard(() async {
 108:       final authProvider = ref.read(shopkeeperAuthProviderInstance);
 109:       final user = await authProvider.signInWithGoogle();
 110:       return _resolveOperator(user);
 111:     });
 112:   }
 113: 
 114:   /// Sign out: cancel watches, clear local storage, reset state.
 115:   Future<void> signOut() async {
 116:     _operatorWatchSub?.cancel();
 117:     _operatorWatchSub = null;
 118: 
 119:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
 120:     await authProvider.signOut();
 121: 
 122:     // Clear any cached operator/task data from local storage.
 123:     final prefs = await SharedPreferences.getInstance();
 124:     await prefs.clear();
 125: 
 126:     state = const AsyncValue.data(OpsAuthState.signedOut);
 127:   }
 128: 
 129:   /// Look up the operator doc and start watching for live changes.
 130:   /// Role is resolved from ID-token claims (matching Firestore rule layer);
 131:   /// the Operator doc provides displayName, email, joinedAt, permissions.
 132:   ///
 133:   /// Tenant-correctness contract (multi-shop):
 134:   ///   1. We fetch the operator's custom claims BEFORE building OperatorRepo.
 135:   ///   2. A missing `shopId` claim is treated as **unauthorized** â€” we DO
 136:   ///      NOT silently fall back to `ShopIdProvider.flagshipShopId` for the
 137:   ///      operator lookup. The flagship default is only safe for boot /
 138:   ///      pre-auth UI placeholders; using it to *authorize* a signed-in
 139:   ///      operator against the flagship shop's data is a cross-tenant leak
 140:   ///      (any Google-signed user whose claim has not been issued yet
 141:   ///      would resolve against `sunil-trading-company`).
 142:   ///   3. We build OperatorRepo with the **claimed** shopId so reads land
 143:   ///      in the operator's actual tenant, not the flagship.
 144:   ///   4. Observability tags are only updated AFTER a real shopId is
 145:   ///      resolved â€” they must never log flagship for a foreign operator.
 146:   Future<OpsAuthState> _resolveOperator(AppUser user) async {
 147:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
 148:     final firestore = FirebaseFirestore.instance;
 149: 
 150:     // Force-refresh claims so a freshly provisioned operator (claims set
 151:     // server-side moments ago by signupNewOperator) sees them on this turn.
 152:     var claims = await authProvider.getTokenClaims(forceRefresh: true);
 153:     var claimedShopId = claims['shopId'] as String?;
 154: 
 155:     if (claimedShopId == null || claimedShopId.isEmpty) {
 156:       // No shopId claim yet. Two possibilities:
 157:       //   (a) A bhaiya invited this Google email â€” the pending invite doc
 158:       //       exists, but the user just signed in for the first time so
 159:       //       signupNewOperator hasn't run yet. Calling the callable here
 160:       //       promotes the pending invite to a real operator doc and
 161:       //       issues the {shopId, role} custom claim.
 162:       //   (b) This is a stranger / un-invited Google account. The function
 163:       //       returns { provisioned: false, reason: 'no_invite' } and we
 164:       //       surface unauthorized â€” exactly the same outcome as if the
 165:       //       function did not exist.
 166:       // Either way the rule layer would (correctly) deny reads under any
 167:       // shop's operators collection â€” we DO NOT silently probe the
 168:       // flagship shop. Observability tags are intentionally NOT updated
 169:       // until a real shopId is resolved.
 170:       _log.warning(
 171:         'token claim "shopId" missing/empty for uid=${user.uid} â€” '
 172:         'attempting signupNewOperator self-provisioning',
 173:       );
 174: 
 175:       final didProvision = await _attemptSelfProvisioning(user);
 176:       if (!didProvision) {
 177:         return OpsAuthState(
 178:           status: OpsAuthStatus.unauthorized,
 179:           user: user,
 180:         );
 181:       }
 182: 
 183:       // Force-refresh again so the freshly-issued custom claims land on
 184:       // the local token. Without the refresh, the next getIdToken() call
 185:       // would still return the pre-provisioning token.
 186:       claims = await authProvider.getTokenClaims(forceRefresh: true);
 187:       claimedShopId = claims['shopId'] as String?;
 188:       if (claimedShopId == null || claimedShopId.isEmpty) {
 189:         // The callable claimed success but the refresh did not pick up
 190:         // the claim. Surface unauthorized so the user can sign out + back
 191:         // in to force a full token mint.
 192:         _log.warning(
 193:           'self-provisioning succeeded but shopId claim still missing '
 194:           'on refreshed token â€” sign out and back in to refresh',
 195:         );
 196:         return OpsAuthState(
 197:           status: OpsAuthStatus.unauthorized,
 198:           user: user,
 199:         );
 200:       }
 201:     }
 202: 
 203:     // Both branches above exit (return) when claimedShopId is still null/empty,
 204:     // so flow analysis has already promoted it to non-null. The local copy
 205:     // gives every site below a clearly non-nullable name to use.
 206:     final resolvedShopId = claimedShopId;
 207: 
 208:     _log.info('shopId claim resolved: "$resolvedShopId" for uid=${user.uid}');
 209: 
 210:     // Resolve role from claims â€” this is what Firestore security rules see.
 211:     final roleStr = claims['role'] as String? ?? '';
 212:     final role = OperatorRole.values.firstWhere(
 213:       (r) => r.name == roleStr,
 214:       orElse: () {
 215:         _log.warning(
 216:           'token claim "role" missing or unrecognised '
 217:           '(got: "$roleStr") for uid=${user.uid} â€” falling back to beta',
 218:         );
 219:         return OperatorRole.beta;
 220:       },
 221:     );
 222: 
 223:     // Build OperatorRepo against the CLAIMED shopId â€” never the flagship
 224:     // default. This is the tenant-correctness fix: an operator of shop_2
 225:     // must look up their doc under /shops/shop_2/operators/{uid}, not
 226:     // /shops/<flagship>/operators/{uid}.
 227:     final operatorRepo = OperatorRepo(
 228:       firestore: firestore,
 229:       shopIdProvider: ShopIdProvider(resolvedShopId),
 230:     );
 231: 
 232:     // Update observability tags with the definitive shopId. Deliberately
 233:     // performed AFTER the claim check so a no-claim Google user never
 234:     // leaves flagship-tagged crash reports behind.
 235:     unawaited(
 236:       Observability.crashlytics.setCustomKey('shopId', resolvedShopId),
 237:     );
 238:     unawaited(
 239:       Observability.analytics.setUserProperty(
 240:         name: 'shopId',
 241:         value: resolvedShopId,
 242:       ),
 243:     );
 244: 
 245:     try {
 246:       var op = await operatorRepo.getByUid(user.uid);
 247:       // Effective claim-derived values that may be replaced by the recovery
 248:       // branch below. Initialized from the pre-recovery resolution; if
 249:       // signupNewOperator reissues claims with different shopId/role, the
 250:       // recovery branch rebinds these to the new values.
 251:       var effectiveShopId = resolvedShopId;
 252:       var effectiveRole = role;
 253:       var effectiveRepo = operatorRepo;
 254: 
 255:       // Codex r7 finding #3: claim-set-but-doc-missing recovery.
 256:       //
 257:       // The codex-r4 fix on the server side moved setCustomUserClaims BEFORE
 258:       // the Firestore batch commit. If the batch fails transiently, the user
 259:       // is left with valid {shopId, role} claims but no
 260:       // /shops/{shopId}/operators/{uid} doc. Without this recovery branch,
 261:       // the next sign-in resolves the claims, looks up the doc here, finds
 262:       // null, and returns `unauthorized` permanently â€” the server-side
 263:       // signupNewOperator recovery branch is never reached because we only
 264:       // call it when shopId claim is missing.
 265:       //
 266:       // Trigger self-provisioning once for this case. The callable's
 267:       // idempotency check (r6) verifies whether the doc actually exists at
 268:       // the claimed path; if claim+doc both present it returns
 269:       // alreadyProvisioned (no-op), otherwise it re-runs the batch using
 270:       // the same pending-invite query.
 271:       //
 272:       // Codex r8 finding #3: after a recovery, the refreshed token may
 273:       // carry a different shopId/role than the pre-recovery claim (a
 274:       // bhaiya may have re-issued the invite under a different shop or
 275:       // role between the partial commit and this sign-in). Re-read the
 276:       // claims and rebuild OperatorRepo + role against the NEW values
 277:       // before declaring authorization.
 278:       if (op == null) {
 279:         _log.warning(
 280:           'operator doc missing despite shopId claim â€” '
 281:           'attempting signupNewOperator recovery for uid=${user.uid} '
 282:           'shopId=$resolvedShopId',
 283:         );
 284:         final didRecover = await _attemptSelfProvisioning(user);
 285:         if (didRecover) {
 286:           // Force-refresh and rebind to the post-recovery claims.
 287:           final recoveredClaims =
 288:               await authProvider.getTokenClaims(forceRefresh: true);
 289:           final recoveredShopId =
 290:               (recoveredClaims['shopId'] as String?) ?? '';
 291:           final recoveredRoleStr =
 292:               (recoveredClaims['role'] as String?) ?? '';
 293:           if (recoveredShopId.isEmpty) {
 294:             _log.warning(
 295:               'recovery succeeded but refreshed token still missing shopId â€” '
 296:               'returning unauthorized (sign out + back in to refresh)',
 297:             );
 298:             return OpsAuthState(
 299:               status: OpsAuthStatus.unauthorized,
 300:               user: user,
 301:             );
 302:           }
 303:           effectiveShopId = recoveredShopId;
 304:           effectiveRole = OperatorRole.values.firstWhere(
 305:             (r) => r.name == recoveredRoleStr,
 306:             orElse: () => OperatorRole.beta,
 307:           );
 308:           effectiveRepo = OperatorRepo(
 309:             firestore: firestore,
 310:             shopIdProvider: ShopIdProvider(effectiveShopId),
 311:           );
 312:           // Refresh observability tags if the recovered shopId differs.
 313:           if (effectiveShopId != resolvedShopId) {
 314:             unawaited(Observability.crashlytics
 315:                 .setCustomKey('shopId', effectiveShopId));
 316:             unawaited(Observability.analytics.setUserProperty(
 317:               name: 'shopId',
 318:               value: effectiveShopId,
 319:             ));
 320:           }
 321:           op = await effectiveRepo.getByUid(user.uid);
 322:         }
 323:       }
 324: 
 325:       if (op == null) {
 326:         _log.info('operator doc not found for uid=${user.uid} â€” unauthorized');
 327:         return OpsAuthState(
 328:           status: OpsAuthStatus.unauthorized,
 329:           user: user,
 330:         );
 331:       }
 332: 
 333:       _log.info(
 334:         'operator resolved: uid=${user.uid} role=${effectiveRole.name} '
 335:         'shopId=$effectiveShopId (from claims)',
 336:       );
 337: 
 338:       // Touch lastActiveAt for burnout telemetry (non-blocking).
 339:       unawaited(effectiveRepo.touchLastActive(user.uid));
 340: 
 341:       // Start watching the operator doc for live deletions / role changes.
 342:       // MUST use effectiveRepo (post-recovery scope) so the watch points at
 343:       // the same tenant we just read from.
 344:       _startOperatorWatch(effectiveRepo, user.uid);
 345: 
 346:       return OpsAuthState(
 347:         status: OpsAuthStatus.authorized,
 348:         user: user,
 349:         // Role from refreshed token claims; rest (displayName, email,
 350:         // joinedAt, permissions) from the Operator doc.
 351:         operator: op.copyWith(role: effectiveRole),
 352:         // Real shopId from the refreshed custom claim â€” resolvedShopIdProvider
 353:         // will propagate this to every downstream repo and provider.
 354:         shopId: effectiveShopId,
 355:       );
 356:     } on OperatorRepoException catch (e) {
 357:       if (e.code == 'permission-denied') {
 358:         return OpsAuthState(
 359:           status: OpsAuthStatus.permissionRevoked,
 360:           user: user,
 361:         );
 362:       }
 363:       rethrow;
 364:     }
 365:   }
 366: 
 367:   /// Call the `signupNewOperator` Cloud Function once to see if this
 368:   /// Google-signed user matches a pending invite a bhaiya already wrote.
 369:   /// Returns true when a fresh claim was issued (caller must refresh the
 370:   /// token), false otherwise.
 371:   ///
 372:   /// Failure modes are all swallowed and treated as "no provisioning" â€”
 373:   /// the user lands on the unauthorized banner. We never throw out of
 374:   /// this method because (a) the controller has already moved into the
 375:   /// "resolving" state and an unhandled exception there would surface as
 376:   /// a crash, and (b) "no invite" is a legitimate, common outcome (any
 377:   /// Google user can attempt to sign in).
 378:   ///
 379:   /// Network failures are logged but not retried â€” the user can pull
 380:   /// down the sign-in screen to retry, or sign out + back in.
 381:   Future<bool> _attemptSelfProvisioning(AppUser user) async {
 382:     try {
 383:       final functions = FirebaseFunctions.instanceFor(region: 'asia-south1');
 384:       final callable = functions.httpsCallable('signupNewOperator');
 385:       final result = await callable
 386:           .call<Map<String, dynamic>>(<String, dynamic>{}).timeout(
 387:         const Duration(seconds: 15),
 388:         onTimeout: () => throw TimeoutException(
 389:           'signupNewOperator did not respond within 15 s',
 390:         ),
 391:       );
 392:       final data = Map<String, dynamic>.from(result.data);
 393:       final provisioned = data['provisioned'] == true;
 394:       final alreadyProvisioned = data['alreadyProvisioned'] == true;
 395:       if (provisioned || alreadyProvisioned) {
 396:         _log.info(
 397:           'signupNewOperator succeeded for uid=${user.uid}: '
 398:           'shopId=${data['shopId']} role=${data['role']} '
 399:           'reissued=${data['reissued'] == true}',
 400:         );
 401:         return true;
 402:       }
 403:       _log.info(
 404:         'signupNewOperator returned no_invite for uid=${user.uid} â€” '
 405:         'this Google account has not been invited',
 406:       );
 407:       return false;
 408:     } on FirebaseFunctionsException catch (e) {
 409:       _log.warning(
 410:         'signupNewOperator threw FirebaseFunctionsException: '
 411:         '${e.code} ${e.message}',
 412:       );
 413:       return false;
 414:     } on Object catch (e, st) {
 415:       _log.warning('signupNewOperator failed: $e\n$st');
 416:       return false;
 417:     }
 418:   }
 419: 
 420:   /// Watch the operator doc for live deletions. If the doc disappears
 421:   /// while the user is signed in, transition to permissionRevoked.
 422:   void _startOperatorWatch(OperatorRepo repo, String uid) {
 423:     _operatorWatchSub?.cancel();
 424:     _operatorWatchSub = repo.watchByUid(uid).listen(
 425:       (op) {
 426:         if (op == null) {
 427:           _log.warning('operator doc deleted for uid=$uid â€” revoking access');
 428:           state = AsyncValue.data(
 429:             OpsAuthState(
 430:               status: OpsAuthStatus.permissionRevoked,
 431:               user: state.value?.user,
 432:             ),
 433:           );
 434:         }
 435:       },
 436:       onError: (Object error) {
 437:         _log.warning('operator watch error for uid=$uid: $error');
 438:         if (error is FirebaseException && error.code == 'permission-denied') {
 439:           state = AsyncValue.data(
 440:             OpsAuthState(
 441:               status: OpsAuthStatus.permissionRevoked,
 442:               user: state.value?.user,
 443:             ),
 444:           );
 445:         }
 446:       },
 447:     );
 448:   }
 449: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "FirebaseAppCheck|activate|AppCheck|app_check|appcheck" | Select-Object -First 100 | ForEach-Object {"$($_.Path):$($_.LineNumber): $($_.Line)"}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 1435ms:
C:\Alok\Business Projects\Almira-Project\firestore.rules:107:     // `enforceAppCheck: true` in their onCall options (functions/src/
C:\Alok\Business Projects\Almira-Project\firestore.rules:559:         //      caller could create projects in a missing or deactivated
C:\Alok\Business Projects\Almira-Project\firestore.rules:1107:         //   - shopIsWritable freezes new consent in deactivated shops while
C:\Alok\Business Projects\Almira-Project\README.md:59: - `melos` global: `dart pub global activate melos`
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\assets\PULSE-template.md:11: Your goal: when your owner activates you next session and you read MEMORY.md, you should have everything you need to be effective and nothing you don't. MEMORY.md is the single most important file in your sanctum — it determines how smart you are on rebirth.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\references\agent-type-guidance.md:9: Everything lives in SKILL.md. No memory folder, no First Breath, no init script. The agent is the same every time it activates.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\references\agent-type-guidance.md:51: 3. **"Does this agent operate on its own — checking in, maintaining things, creating value when no one's watching?"** This determines PULSE. A creative muse that incubates ideas overnight needs it. A writing editor that only activates on demand doesn't.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-checkpoint-preview\step-02-walkthrough.md:8: - The walkthrough activates **design judgment**, not correctness checking. Frame each concern as "here's what this change does and why" — the human evaluates whether it's the right approach for the system.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-checkpoint-preview\step-03-detail-pass.md:7: - The detail pass surfaces what the human should **think about**, not what the code got wrong. Machine hardening already handled correctness. This activates risk awareness.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-workflow-builder\references\quality-scan-prompt-craft.md:27: The SKILL.md is special. It's the first thing the executing agent reads when the skill activates. It sets the mental model, establishes domain understanding, and determines whether the agent will execute with informed judgment or blind procedure-following. Leanness matters here, but so does comprehension.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-workflow-builder\references\quality-scan-workflow-integrity.md:63: | Instructions address the AI directly                          | "When activated, this workflow..." is meta — better: "When activated, load config..."     |
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-workflow-builder\references\standard-fields.md:91: - **Organic/reactive:** `Trigger when code imports anthropic SDK, or user asks to use Claude API.` — For lightweight skills that should activate on contextual signals, not explicit requests.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:107:     // `enforceAppCheck: true` in their onCall options (functions/src/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:462:         //      caller could create projects in a missing or deactivated
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:823:           // into deactivated shops. The get() on the parent thread verifies
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\firestore.rules:904:         //   - shopIsWritable freezes new consent in deactivated shops while
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\README.md:59: - `melos` global: `dart pub global activate melos`
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\.github\workflows\ci-cross-tenant-test.yml:111:         run: dart pub global activate melos
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\.github\workflows\ci-flutter.yml:47:         run: dart pub global activate melos
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.flutter-plugins-dependencies:1: {"info":"This is a generated file; do not edit or check into version control.","plugins":{"ios":[{"name":"app_links","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\app_links-6.4.1\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"audio_session","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\audio_session-0.1.25\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"cloud_firestore","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_firestore-5.6.12\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"cloud_functions","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_functions-5.6.2\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"connectivity_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\connectivity_plus-6.1.5\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_analytics","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_analytics-11.6.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_app_check","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_app_check-0.3.2+10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_auth","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_auth-5.7.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_core","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_core-3.15.2\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_crashlytics","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_crashlytics-4.3.10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_performance","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_performance-0.10.1+10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_remote_config","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_remote_config-5.5.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_storage","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_storage-12.4.10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"google_sign_in_ios","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\google_sign_in_ios-5.9.0\\\\","shared_darwin_source":true,"native_build":true,"dependencies":[],"dev_dependency":false},{"name":"just_audio","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\just_audio-0.9.46\\\\","shared_darwin_source":true,"native_build":true,"dependencies":["audio_session"],"dev_dependency":false},{"name":"path_provider_foundation","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\path_provider_foundation-2.4.2\\\\","shared_darwin_source":true,"native_build":true,"dependencies":[],"dev_dependency":false},{"name":"share_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\share_plus-10.1.4\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"shared_preferences_foundation","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\shared_preferences_foundation-2.5.4\\\\","shared_darwin_source":true,"native_build":true,"dependencies":[],"dev_dependency":false},{"name":"url_launcher_ios","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\url_launcher_ios-6.3.4\\\\","native_build":true,"dependencies":[],"dev_dependency":false}],"android":[{"name":"app_links","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\app_links-6.4.1\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"audio_session","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\audio_session-0.1.25\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"cloud_firestore","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_firestore-5.6.12\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"cloud_functions","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_functions-5.6.2\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"connectivity_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\connectivity_plus-6.1.5\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_analytics","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_analytics-11.6.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_app_check","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_app_check-0.3.2+10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_auth","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_auth-5.7.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_core","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_core-3.15.2\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_crashlytics","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_crashlytics-4.3.10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_performance","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_performance-0.10.1+10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_remote_config","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_remote_config-5.5.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_storage","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_storage-12.4.10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"google_sign_in_android","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\google_sign_in_android-6.2.1\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"just_audio","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\just_audio-0.9.46\\\\","native_build":true,"dependencies":["audio_session"],"dev_dependency":false},{"name":"path_provider_android","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\path_provider_android-2.2.19\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"share_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\share_plus-10.1.4\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"shared_preferences_android","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\shared_preferences_android-2.4.13\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"url_launcher_android","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\url_launcher_android-6.3.20\\\\","native_build":true,"dependencies":[],"dev_dependency":false}],"macos":[{"name":"app_links","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\app_links-6.4.1\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"audio_session","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\audio_session-0.1.25\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"cloud_firestore","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_firestore-5.6.12\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"cloud_functions","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_functions-5.6.2\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"connectivity_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\connectivity_plus-6.1.5\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_analytics","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_analytics-11.6.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_app_check","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_app_check-0.3.2+10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_auth","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_auth-5.7.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_core","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_core-3.15.2\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_crashlytics","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_crashlytics-4.3.10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_remote_config","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_remote_config-5.5.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_storage","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_storage-12.4.10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"google_sign_in_ios","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\google_sign_in_ios-5.9.0\\\\","shared_darwin_source":true,"native_build":true,"dependencies":[],"dev_dependency":false},{"name":"just_audio","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\just_audio-0.9.46\\\\","shared_darwin_source":true,"native_build":true,"dependencies":["audio_session"],"dev_dependency":false},{"name":"path_provider_foundation","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\path_provider_foundation-2.4.2\\\\","shared_darwin_source":true,"native_build":true,"dependencies":[],"dev_dependency":false},{"name":"share_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\share_plus-10.1.4\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"shared_preferences_foundation","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\shared_preferences_foundation-2.5.4\\\\","shared_darwin_source":true,"native_build":true,"dependencies":[],"dev_dependency":false},{"name":"url_launcher_macos","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\url_launcher_macos-3.2.3\\\\","native_build":true,"dependencies":[],"dev_dependency":false}],"linux":[{"name":"app_links_linux","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\app_links_linux-1.0.3\\\\","native_build":false,"dependencies":["gtk"],"dev_dependency":false},{"name":"connectivity_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\connectivity_plus-6.1.5\\\\","native_build":false,"dependencies":[],"dev_dependency":false},{"name":"gtk","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\gtk-2.2.0\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"path_provider_linux","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\path_provider_linux-2.2.1\\\\","native_build":false,"dependencies":[],"dev_dependency":false},{"name":"share_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\share_plus-10.1.4\\\\","native_build":false,"dependencies":["url_launcher_linux"],"dev_dependency":false},{"name":"shared_preferences_linux","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\shared_preferences_linux-2.4.1\\\\","native_build":false,"dependencies":["path_provider_linux"],"dev_dependency":false},{"name":"url_launcher_linux","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\url_launcher_linux-3.2.2\\\\","native_build":true,"dependencies":[],"dev_dependency":false}],"windows":[{"name":"app_links","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\app_links-6.4.1\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"cloud_firestore","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_firestore-5.6.12\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"connectivity_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\connectivity_plus-6.1.5\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_auth","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_auth-5.7.0\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"firebase_core","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_core-3.15.2\\\\","native_build":true,"dependencies":[],"dev_dependency":false},{"name":"firebase_storage","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_storage-12.4.10\\\\","native_build":true,"dependencies":["firebase_core"],"dev_dependency":false},{"name":"path_provider_windows","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\path_provider_windows-2.3.0\\\\","native_build":false,"dependencies":[],"dev_dependency":false},{"name":"share_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\share_plus-10.1.4\\\\","native_build":true,"dependencies":["url_launcher_windows"],"dev_dependency":false},{"name":"shared_preferences_windows","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\shared_preferences_windows-2.4.1\\\\","native_build":false,"dependencies":["path_provider_windows"],"dev_dependency":false},{"name":"url_launcher_windows","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\url_launcher_windows-3.1.5\\\\","native_build":true,"dependencies":[],"dev_dependency":false}],"web":[{"name":"app_links_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\app_links_web-1.0.4\\\\","dependencies":[],"dev_dependency":false},{"name":"audio_session","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\audio_session-0.1.25\\\\","dependencies":[],"dev_dependency":false},{"name":"cloud_firestore_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_firestore_web-4.4.12\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"cloud_functions_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\cloud_functions_web-4.11.5\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"connectivity_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\connectivity_plus-6.1.5\\\\","dependencies":[],"dev_dependency":false},{"name":"firebase_analytics_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_analytics_web-0.5.10+16\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"firebase_app_check_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_app_check_web-0.2.0+14\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"firebase_auth_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_auth_web-5.15.3\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"firebase_core_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_core_web-2.24.1\\\\","dependencies":[],"dev_dependency":false},{"name":"firebase_performance_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_performance_web-0.1.7+16\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"firebase_remote_config_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_remote_config_web-1.8.9\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"firebase_storage_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\firebase_storage_web-3.10.17\\\\","dependencies":["firebase_core_web"],"dev_dependency":false},{"name":"google_sign_in_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\google_sign_in_web-0.12.4+4\\\\","dependencies":[],"dev_dependency":false},{"name":"just_audio_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\just_audio_web-0.4.16\\\\","dependencies":[],"dev_dependency":false},{"name":"share_plus","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\share_plus-10.1.4\\\\","dependencies":["url_launcher_web"],"dev_dependency":false},{"name":"shared_preferences_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\shared_preferences_web-2.4.3\\\\","dependencies":[],"dev_dependency":false},{"name":"url_launcher_web","path":"C:\\\\Users\\\\alokt\\\\AppData\\\\Local\\\\Pub\\\\Cache\\\\hosted\\\\pub.dev\\\\url_launcher_web-2.4.1\\\\","dependencies":[],"dev_dependency":false}]},"dependencyGraph":[{"name":"app_links","dependencies":["app_links_linux","app_links_web"]},{"name":"app_links_linux","dependencies":["gtk"]},{"name":"app_links_web","dependencies":[]},{"name":"audio_session","dependencies":[]},{"name":"cloud_firestore","dependencies":["cloud_firestore_web","firebase_core"]},{"name":"cloud_firestore_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"cloud_functions","dependencies":["cloud_functions_web","firebase_core"]},{"name":"cloud_functions_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"connectivity_plus","dependencies":[]},{"name":"firebase_analytics","dependencies":["firebase_analytics_web","firebase_core"]},{"name":"firebase_analytics_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"firebase_app_check","dependencies":["firebase_app_check_web","firebase_core"]},{"name":"firebase_app_check_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"firebase_auth","dependencies":["firebase_auth_web","firebase_core"]},{"name":"firebase_auth_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"firebase_core","dependencies":["firebase_core_web"]},{"name":"firebase_core_web","dependencies":[]},{"name":"firebase_crashlytics","dependencies":["firebase_core"]},{"name":"firebase_performance","dependencies":["firebase_core","firebase_performance_web"]},{"name":"firebase_performance_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"firebase_remote_config","dependencies":["firebase_core","firebase_remote_config_web"]},{"name":"firebase_remote_config_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"firebase_storage","dependencies":["firebase_core","firebase_storage_web"]},{"name":"firebase_storage_web","dependencies":["firebase_core","firebase_core_web"]},{"name":"google_sign_in","dependencies":["google_sign_in_android","google_sign_in_ios","google_sign_in_web"]},{"name":"google_sign_in_android","dependencies":[]},{"name":"google_sign_in_ios","dependencies":[]},{"name":"google_sign_in_web","dependencies":[]},{"name":"gtk","dependencies":[]},{"name":"just_audio","dependencies":["just_audio_web","audio_session","path_provider"]},{"name":"just_audio_web","dependencies":[]},{"name":"path_provider","dependencies":["path_provider_android","path_provider_foundation","path_provider_linux","path_provider_windows"]},{"name":"path_provider_android","dependencies":[]},{"name":"path_provider_foundation","dependencies":[]},{"name":"path_provider_linux","dependencies":[]},{"name":"path_provider_windows","dependencies":[]},{"name":"share_plus","dependencies":["url_launcher_web","url_launcher_windows","url_launcher_linux"]},{"name":"shared_preferences","dependencies":["shared_preferences_android","shared_preferences_foundation","shared_preferences_linux","shared_preferences_web","shared_preferences_windows"]},{"name":"shared_preferences_android","dependencies":[]},{"name":"shared_preferences_foundation","dependencies":[]},{"name":"shared_preferences_linux","dependencies":["path_provider_linux"]},{"name":"shared_preferences_web","dependencies":[]},{"name":"shared_preferences_windows","dependencies":["path_provider_windows"]},{"name":"url_launcher","dependencies":["url_launcher_android","url_launcher_ios","url_launcher_linux","url_launcher_macos","url_launcher_web","url_launcher_windows"]},{"name":"url_launcher_android","dependencies":[]},{"name":"url_launcher_ios","dependencies":[]},{"name":"url_launcher_linux","dependencies":[]},{"name":"url_launcher_macos","dependencies":[]},{"name":"url_launcher_web","dependencies":[]},{"name":"url_launcher_windows","dependencies":[]}],"date_created":"2026-05-06 22:31:45.039740","version":"3.32.4","swift_package_manager_enabled":{"ios":false,"macos":false}}
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\pubspec.lock:468:   firebase_app_check:
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\pubspec.lock:471:       name: firebase_app_check
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\pubspec.lock:476:   firebase_app_check_platform_interface:
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\pubspec.lock:479:       name: firebase_app_check_platform_interface
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\pubspec.lock:484:   firebase_app_check_web:
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\pubspec.lock:487:       name: firebase_app_check_web
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config.json:353:       "name": "firebase_app_check",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config.json:354:       "rootUri": "file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check-0.3.2+10",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config.json:359:       "name": "firebase_app_check_platform_interface",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config.json:360:       "rootUri": "file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_platform_interface-0.1.1+10",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config.json:365:       "name": "firebase_app_check_web",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config.json:366:       "rootUri": "file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_web-0.2.0+14",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:241: firebase_app_check
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:243: file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check-0.3.2+10/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:244: file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check-0.3.2+10/lib/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:245: firebase_app_check_platform_interface
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:247: file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_platform_interface-0.1.1+10/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:248: file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_platform_interface-0.1.1+10/lib/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:249: firebase_app_check_web
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:251: file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_web-0.2.0+14/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_config_subset:252: file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_web-0.2.0+14/lib/
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_graph.json:147:         "firebase_app_check",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_graph.json:1641:       "name": "firebase_app_check",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_graph.json:1644:         "firebase_app_check_platform_interface",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_graph.json:1645:         "firebase_app_check_web",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_graph.json:1662:       "name": "firebase_app_check_web",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_graph.json:1666:         "firebase_app_check_platform_interface",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\.dart_tool\package_graph.json:1675:       "name": "firebase_app_check_platform_interface",
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\android\app\src\main\java\io\flutter\plugins\GeneratedPluginRegistrant.java:49:       flutterEngine.getPlugins().add(new io.flutter.plugins.firebase.appcheck.FlutterFirebaseAppCheckPlugin());
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\android\app\src\main\java\io\flutter\plugins\GeneratedPluginRegistrant.java:51:       Log.e(TAG, "Error registering plugin firebase_app_check, io.flutter.plugins.firebase.appcheck.FlutterFirebaseAppCheckPlugin", e);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:118412:   /// Constructs a new [HttpsCallableOptions] instance with given `timeout` & `limitedUseAppCheckToken`
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:118414:   /// Defaults [limitedUseAppCheckToken] to `false`
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:118417:       this.limitedUseAppCheckToken = false,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:118424:   bool limitedUseAppCheckToken;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:118585:         'limitedUseAppCheckToken': options.limitedUseAppCheckToken,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:118612:         'limitedUseAppCheckToken': options.limitedUseAppCheckToken,
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:118985: ��"�(�,�3�G�J�d�l�{�������ŁɁӁԁ؁����������$�8�F�O�e�h�������ǂՂׂނ�������%�/�5�:�B�J�P�_�c�x�������Ѓ�����\�m�������������� �-�Y�[�g�l�q�����������Ʌ��)�/�H�c���ڇ*�1�9�F��������d��� �l�v�ފ��j�{�������������������ڋ��$�'�1�=�E�L�R�U�X�g�t�x�~�����Ë֋��4�H�y������̌ߌ������A�R�d�q�z������������FirebaseFunctionsExceptiondetailsmessagecodestackTracepluginfirebase_functionsHttpsCallableOptionstimeoutlimitedUseAppCheckTokenwebAbortSignalAbortSignalTimeLimittimeAbortreasonAnysignalsMethodChannelFirebaseFunctionschannelpigeonChannelappregion_us-central1instancedelegateForhttpsCallableoriginnameoptionshttpsCallableWithUriuriMethodChannelHttpsCallable_channel_transformedUri_eventChannelIdfunctionsplugins.flutter.io/firebase_functions/pathSegmentsjoinreplaceAll.callparametersresultappNamefunctionNamefunctionUritoStringinMillisecondsesstreamregisterEventChanneleventChannelIdeventDatareceiveBroadcastStreammapconvertPlatformExceptionexceptionplatformExceptionToFirebaseFunctionsExceptionplatformExceptionadditionalData[]unknownFloat64ListInt32ListInt64ListUint8ListReadBufferWriteBuffer_PigeonCodecwriteValuebuffervalueputUint8putInt64endianreadValueOfTypetypeCloudFunctionsHostApipigeonVar_binaryMessengerpigeonChannelCodecpigeonVar_messageChannelSuffixbinaryMessengermessageChannelSuffixisNotEmptyargumentspigeonVar_channelNamedev.flutter.pigeon.cloud_functions_platform_interface.CloudFunctionsHostApi.callpigeonVar_channelpigeonVar_sendFuturesendpigeonVar_replyListlength>dev.flutter.pigeon.cloud_functions_platform_interface.CloudFunctionsHostApi.registerEventChannel_createConnectionErrorchannelNamechannel-errorUnable to establish connection on channel: "".wrapResponseerroremptyFirebaseFunctionsPlatform_token_instancetokeninstanceFordelegateFor() is not implementedhttpsCallable() is not implementedhttpsCallableWithUri() is not implementedHttpsCallablePlatformverifycall() is not implementedstream() is not implementedplugins.flutter.io/firebase_functionspackage:cloud_functions_platform_interface/cloud_functions_platform_interface.dartpackage:cloud_functions_platform_interface/src/firebase_functions_exception.dart@fields@getters@constructorspackage:cloud_functions_platform_interface/src/https_callable_options.dart@setterspackage:cloud_functions_platform_interface/src/method_channel/method_channel_firebase_functions.dart@methodspackage:cloud_functions_platform_interface/src/method_channel/method_channel_https_callable.dartpackage:cloud_functions_platform_interface/src/method_channel/utils/exception.dartpackage:cloud_functions_platform_interface/src/pigeon/messages.pigeon.dartpackage:cloud_functions_platform_interface/src/platform_interface/platform_interface_firebase_functions.dart@factoriespackage:cloud_functions_platform_interface/src/platform_interface/platform_interface_https_callable.dartpackage:firebase_core/firebase_core.dartpackage:meta/meta.dartpackage:firebase_core_platform_interface/firebase_core_platform_interface.dartFirebaseExceptiondart:coreException_ProtectedStringStackTraceObjectDurationboolListpackage:flutter/services.dartpackage:flutter/src/services/platform_channel.dartMethodChannelFirebaseAppUridart:asyncEventChannelIterablePatternFutureintMapdart:collectionLinkedHashMapfromStreampackage:flutter/src/services/message_codec.dartPlatformExceptionErrorthrowWithStackTracedart:typed_datapackage:flutter/foundation.dartpackage:flutter/src/services/message_codecs.dartStandardMessageCodecpackage:flutter/src/foundation/serialization.dartEndianpackage:flutter/src/services/binary_messenger.dartBinaryMessengerMessageCodecBasicMessageChannel_GrowableList_literal1num_literal3package:plugin_platform_interface/plugin_platform_interface.dartPlatformInterfaceUnimplementedError_microseconds_durationStandardMethodCodecmessageCodeccodec_binaryMessenger_Overridevm.call-site-attributes.metadata       P  ~  ~D  ~x  ��  ��  ��  �O          _  N  �  �  
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:128540:   /// [isElderTier] activates 1.4× text, 56dp taps, slower motion per P2.3.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:135408: //   3. Remote Config (fetch + activate with defaults) (RemoteConfigLoader)
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:136319: � �5� �@� �G� �L� �V� �Z� �e� �o� �y� �}� ��� ��� ��� ��� ��� ��� ��� ��� ��� ��� ��� �� �	� �� �$� �/� �<� �I� �S� �d� �s� �~� ��� ��� ��� ��� ��� ��� ��� �&� �7� �A� �W� �k� ��� ��� ��� ��� ��� ��� ��� �� �� �&� �1� �I� �P� �g� �z� ��� ��� ��� ��� ��� ��CustomerAppkey$creationLocationd_0dea112b090073317d4buildcontextref[APP] CustomerApp.build() calledwrapWidthrouterwatch[APP] routerProvider watchedonboarding[APP] onboardingProvider watched — isLoading=isLoading, hasError=, hasValue=hasValueisElderisLargeTextelderTierActivethemeDatadata_buildThemethemeTokenstitleSunil Trading CompanydebugShowCheckedModeBannertheme_buildDefaultThemethemeAnimationDurationrouterConfigtokensisElderTierextuseMaterial3colorSchemeseedColorprimaryColorHexreplaceFirst#radix|4278190080extensionsdefaultExtConsentRepo_firestore_shopIdProviderfirestoreshopIdProvider_consentLogCollectionuidcollectionshopsdocshopIdcustomersconsentLog_customerDochasConsentedsnaporderByconsentedAtdescendinglimitgetdocsisNotEmptye[ConsentRepo] hasConsented read failed (fail-closed): recordConsentversionnoticeTextsetcustomerIdmerge[ConsentRepo] parent customer-doc seed skipped: hashconvertencodetoStringaddnoticeHashlocalehiconsentRepoProviderreadconsentSessionMemoProvider_DpdpConsentSheetmediaHeightsizeheightmaxHeight*canPopchildconstraintsmainAxisSizechildrenpaddingwidthdecorationcolorshopDividerborderRadiuscrossAxisAlignmenttrimstyleonTapurimodePrivacy Policy (पूरी)copyWithshopPrimarybackgroundbackgroundColordebugLabeldecorationColordecorationStyledecorationThicknessfontFamilyfontFamilyFallbackfontFeaturesfontSizefontStylefontVariationsfontWeightforegroundinheritleadingDistributionletterSpacingoverflowpackageshadowstextBaselinewordSpacingshopSurfacebordertoptapTargetMinonPressedpopforegroundColorshopTextOnPrimaryshapetextStylefontFamilyDevanagariBodyshopTextSecondarykDpdpConsentNoticeVersionkPrivacyPolicyUrlkDpdpConsentNoticeTextshowDpdpConsentSheetresultisDismissibleenableDragisScrollControlleduseSafeAreasurfacebuildersheetContext_curatedShortlistRepoProvider_inventorySkuRepoProvidercuratedShortlistsPreviewProviderreposhortlistslistAllmapsoccasionTagoccasionoccasionLabeltitleDevanagariskuCountskuIdsInOrderlengthtoListgrowablecuratedShortlistByOccasionProvidercallallShortlistscastfirstWhereorElsedependenciesnameshortlistSkusProvidershortlistfutureskuReposkusgetByIdsskuMap:sync-for-iteratoriteratormoveNextcurrent[]=skuIdwhereidcontainsKey[]allActiveSkusProvideractiveisActiveinStocksortabbasePricecompareToskuByIdProviderwatchByIdChatStatemessagespendingMessageIdsthreadisLoadingOlderhasOlderMessagesChatController_log_messagesSub_acceptingProposal_projectIdargonDisposecancelauthProviderusercurrentUserthreadRefchatThreadsthreadSnapexiststhreadIdthreadDataprojectIdcustomerUidcustomerDisplayNamedisplayNameparticipantUidscreatedAtunreadCountForCustomerunreadCountForShopkeeperchatThreadRepoapplyParticipantPatch_startMessageListenerinitialMessages_fetchMessages>=sendTexttextstatemessageId_nowoptimisticMessageauthorUidauthorRoletypesentAttextBodycustomerreadByUidsupdatednewPendingremoveacceptPriceProposalproposalMsgmisPriceProposalproposedPricetargetLineItemIdlineItemIdprojectRefprojectslineItemNotFoundrunTransactiontxncurrentStatedraftnegotiatingrawItemslineItemsupdatedItemsskuNametotalAmountlineItemFoundrawitemfinalPriceeffectivePricetoIntunitPriceInrqtyquantity+warningacceptPriceProposal: lineItemId= not found in project= — abortingupdateupdatedAtsysMsgRefsystem₹ पर  पक्का हुआmaxAttemptstimeoutacceptPriceProposal: surfacing lineItemNotFound to UIlineItemNotFound:invalidateinfoprice proposal accepted: messageId=acceptPriceProposal failed: logloadOlderMessagesoldestMessagefirstquerystartAftertoIso8601StringolderMessagesmergedaddAlllimitToLastsnapshotsincludeMetadataChangessourcelistenanyrmcontainsconfirmedIdstoSetpendingMessagescancelOnErroronDoneonErrorchatControllerProviderfamilyCustomerChatScreenstringscreateState_CustomerChatScreenState_hasMarkedReadchatAsyncwidgetshopBackgroundbodyopsAppNotAuthorizedbodyDevaorderSuffixsubstring-toUpperCasethreadTitlechatThreadTitleWithOrderloadingappBariconThemeshopAccenterrorerrchatStateaddPostFrameCallbackmarkThreadAsReadcurrentUiddeliveryStatusesmsgdraftStateproposalMetadatalineItemliisAcceptedoriginalPricecurrentUserUidonSendTextnotifieronLoadOlderonBackonAcceptProposalReadTrackingControllerbatchbatchCount>commitreadTrackingProviderreadStatusLabelothersisEmptyreadStatusSeenreadStatusSeenByCountOnboardingStatelocaleCodeshopOnboardingController[ONBOARDING] build() ENTERED[ONBOARDING] authProvider OK[ONBOARDING] shopId=existing[ONBOARDING] currentUser=nullsignInAnonymousReading shop doc...shopDocactiveFromDayshopLifecycleChangedAtdpdpRetentionUntilShop doc read failed: Reading theme doc...themeDocTheme doc read failed: Firestore reads done, getting SharedPreferences...prefsSharedPreferences loaded, resolving locale...remoteConfiguserOverridegetStringOnboarding complete — locale=, shop=toggleLocalenewCodeennewStringssetStringrefreshTheme_fallbackShopbrandNamebrandNameEnglishbrandNameDevanagariownerUidmarketmarketArea_normalizeTimestampvaluetoDateonboardingControllerProvider_localePrefsKeySplashScreen_SplashScreenState_controller_fadeAnimation_scaleAnimationinitStatevsyncdurationcurvedparentcurvebeginendanimateforwardfromdisposeopacityscalemainAxisAlignmentgradient__SplashScreenState&State&SingleTickerProviderStateMixin_ticker_tickerModeNotifier was disposed with an active Ticker.runtimeType created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active. The Ticker must be disposed before calling super.dispose().describeForErrorThe offending ticker wasremoveListener_updateTickercreateTickeronTick is a SingleTickerProviderStateMixin but multiple tickers were created.A SingleTickerProviderStateMixin can only be used as a TickerProvider once.created by _updateTickerModeNotifieractivatemutednewNotifieraddListenerdebugFillPropertiespropertiestickerDescription#0#0#0#3#0#3#isSet#0#1#0#1#isSet#0#5#0#5#isSet#0#7#0#7#isSetactive but mutedinactive and mutedinactivetickerdescriptionshowSeparatordefaultValuerootBundlepwInvoiceFontsdevaDisplaydevaBodydevaBodyItalicmono_tiroPath_muktaPath_dmMonoPathloadFromBundletiroBytesloadmuktaBytesdmMonoBytestiromuktadmMonoauthProviderInstanceProvider_TimelineEntrylabeltimestampisCurrentOrderDetailScreenprojectAsyncordersTitleh2DevaprojectemptyOrdersList_buildDetailshortIdboxShadowmonoNumeralshopTextPrimaryorderItemCount · #fontFamilyEnglishBodyorderStatusLabel_buildTimeline_generateAndShareInvoiceiconorderDownloadReceiptsidelineItemsHeader_buildLineItemsentries_buildTimelineEntriesi<entryisFirstisLastcommittedAttimelineCommittedpaidAtudhaarLedgerIdtimelineUdhaarStartedtimelinePaidtimelineBankTransferPendingdeliveredAttimelineDeliveringtimelineDeliveredclosedAttimelineClosedtimelineCancelledtimelineDraft×mountedshowSnackBarcontentreceiptGeneratingsnackBarAnimationStylefontstemplatedevaDisplayFontdevaBodyFontdevaBodyFontItalicmonoFontcontaineronboardingStatecustomerNamereceiptCustomerFallbackpayloadshopTokenspdfBytesgeneratetempDirdatefileNamefilepath/writeAsBytesflushsubjectreceiptShareSubjectreceiptGenerationErrorshade700_TimelineRowactiveColortextColorshopTextMuted_formatDatehouramPmPMAMminminutepadLeft0day monthNamemonthyear, :customerProjectDetailProviderprojectCustomerUidlastMessageAtOrderListScreenprojectsAsyncnoOrdersYettextAlignonRefreshitemCountseparatorBuilder__itemBuilderctx_OrderCardstateLabel/orders/withValuesalphabluecolorSpacegreenredcaptionDevaâ‚¹lastMessagePreviewmaxLines_stateLabelstateBadgeDraftstateBadgeNegotiatingstateBadgeCommittedstateBadgePaidstateBadgeDeliveringstateBadgeAwaitingVerificationstateBadgeClosedstateBadgeCancelledcustomerProjectsProviderisEqualToarrayContainsarrayContainsAnyisGreaterThanisGreaterThanOrEqualToisLessThanisLessThanOrEqualToisNotEqualToisNullwhereInwhereNotInisElderTierProviderpersonaStateLargeTextNotifier_loadgetBoollarge_text_enabledtogglesetBoolLargeTextTogglelargeTextToggleLabelonChangedlargeTextProviderPersonamemummyJipapaJibhabhidadichachaJiothervalues#index#name_enumToStringPersona._namePersonaStatepersonacustomLabeldisplayLabelPersonaNotifierindexgetIntpersona_indexpersona_custom_labelsetPersonasetIntcurrent_shop_idcurrent_user_uiddecision_circlescurrentActivePersonapersonaDisplayLabelPersonaToggleButtonguestModeEnabledguest_mode_enabled_showPersonaSheetcustomLabelControllersetSheetStatepersonaSheetTitlespacingrunSpacingpisSelectedselectedselectedColoronSelectedcontrollermaxLengthhintTextpersonaCustomLabelHinthintStyleonSubmittedthenPersonaAppBarIndicatorpersonaProviderCommitFlowStageidleenteringPhoneawaitingOtpcommittingcommittedCommitFlowStage.CommitFlowStatestageverificationIdphoneE164errorMessagecommittedProjectCommitController_cooldownTimer_otpCooldownSecondsotpCooldownSecondsstartCommitneedsOtpisAnonymous_executeCommitcustomerPhonephoneNumbersendOtprequestPhoneVerification_startCooldownOTP send failed: verifyOtpAndCommitotpCodecustomerRepocoordinatorupgradeAnonymousToPhonelogEventparameterscallOptionsOTP verify failed: projectRepoapplyCustomerCommitPatchgetByIdpost-commit read failed (commit succeeded): project committed: commit transaction failed: messagecommit failed (network/unknown): unknownretrytimer<=_mapAuthErrorcodeotpInvalidCodeotpCodeExpiredinvalidPhoneNumbernetworkquotaExhaustedcommitControllerProviderCommitScreen_CommitScreenState_phoneController_otpController_phoneFormKey_otpFormKey_isCommitting_handleCommitTapmemoKeymemoalreadyacceptedcommitAsyncdraftAsynccommitButtonPakkaelevationscrolledUnderElevationflowState_buildOrderSummary_buildPhoneInput_buildOtpInput_buildCommitting_buildConfirmation_buildErroremptyDraftListitemstotal × ₹_buildCommitBarorderTotalLabelshopCommitotpPromptBhaiyaNeedsItkeyboardTypeautovalidateModevalidatordigitsreplaceAll[^0-9]validationRequirednormalizedstartsWith91labelTextphoneInputLabellabelStyleprefixText+91 prefixStylefocusedBorderborderSidecooldownisCoolingDownvalidate+91disabledBackgroundColorwithOpacitydisabledForegroundColorotpResendCountdownotpSendButtonotpCodeLabelcounterTextotpVerifyButtonwatchedStatetweensemanticLabelOrder confirmedcommitSuccessTitle/project//paymentproceedToPaymenterrorTextcommitFailedErrorDraftStateDraftController[DRAFT] querying drafts for uid=, shopId=[DRAFT] query succeeded, docs=st[DRAFT] query FAILED: [DRAFT] stack: addSkuskualreadyExistsnewItemnameDevanagari_createDraftProject_updateDraftLineItemsremoveLineItem_deleteProjectupdateQuantitynewQuantitynotesundoRemoveLineItemcancelDraftapplyCustomerCancelPatchcreateDraftdcEnabledprimaryCustomerUidparticipantssessionIdpersonaLabelमैंlastSeenAtapplyCustomerDraftLineItemPatchdeleteDraft_generateIddraftControllerProviderDraftListScreenonBrowseonTalkToBhaiyaonCommitmyListTitle_buildEmptyState_buildItemsList_computeTotalfoldsumlineTotalInrskuAddToListdirectionalignmentRemove itemonDismissedremovedItemdraftItemRemovedactiondraftUndoRemoveonRemoveonQuantityChangedconfirmeddraftQtyHighTitledraftQtyHighBodyactionsdraftQtyHighCanceldraftQtyHighConfirm_buildBottomBardraftTotalLabelskuTalkToBhaiya_DraftLineItemTileDecrease quantityIncrease quantityminWidthminHeight_QuantityButtonPaymentFlowStagelaunchingawaitingReturnrecordingsubmittedPaymentFlowStage.paidPaymentFlowStatePaymentControllerlaunchUpiPaymentshopVpashopNameupiUrilaunching UPI intent: canLaunchnoUpiAppUPI launch failed: launchFailedselectCodapplyCustomerCodPatchCOD selected: COD selection failed: COD failed (network/unknown): selectBankTransferapplyCustomerBankTransferPatchbank transfer reported: bank transfer failed: bank transfer failed (network/unknown): confirmPaymentcustomerVpaapplyCustomerPaymentPatchpayment recorded: payment recording failed: payment failed (network/unknown): paymentControllerProviderPaymentScreenpaymentAsyncupiPayButton_buildPaymentOptions_buildLoading_buildAwaitingReturn_buildSuccessupiVpa_showOtherMethodspaymentOtherMethodsPayment processingpaymentProcessingpaymentSuccessPakkaPayment successful_successHeadline_successSubtitlepaymentSuccessViewOrder/landingpaymentSuccessBackHomeawaitingVerificationMessagepaymentMethodcodcodConfirmNotenoUpiAppFoundpaymentFailedPayment errorcodOption_showCodConfirmationhasBankDetailsbankTransferOption_showBankDetailsdialogContextcodConfirmButtonbankAccountNumberLabelbankAccountNumberbankIfscLabelbankIfscbankAccountHolderLabelbankAccountHolderNamebankBranchLabelbankBranchUPIbankTransferMarkPaid_OtherMethodTile_BankDetailRowonLongPressCopiedDeactivationBannershopLifecycleonFaqTaponExportTapretentionDaysdifferenceinDaysclampbannerTextshopPurgeScheduledBannershopDeactivatingBannerbottomshopDeactivationFaqTitledataExportCtaDeactivationFaqScreen_faqItemदुकान क्यों बंद हो रही है?मेरे पैसे का क्या होगा?मेरे ऑर्डर का क्या होगा?उधार खाता?मेरा डेटा कब तक सुरक्षित है?आपका डेटा  दिन तक सुरक्षित है। उसके बाद हटा दिया जाएगा।questionanswerPresenceBannerpresenceStatuspresenceMessagereturnTimehasAwayVoiceNoteonPlayVoiceNoteavailableresolvedStringsreturnTextpresenceReturnBy_statusIcontooltippresenceListenVoiceCustomerUdhaarScreenledgersAsyncudhaarScreenTitlefontFamilyDevanagariDisplayledgersudhaarNoLedgersopenlisClosedclosed_buildSummaryCardudhaarOpenLedgersledger_buildLedgerCardudhaarClosedLedgersopenLedgerstotalBaakirunningBalanceudhaarTotalBaakiudhaarOpenAccountsCountudhaarOriginalAmountPrefix: ₹recordedAmountudhaarSettledBadgeudhaarBaakiLabelpartialPaymentReferencesudhaarPartialPaymentCountreminderCountLifetimeudhaarRemindersSentCountledgerId_udhaarLedgerRepoProvider_customerUdhaarLedgersProviderwatchByCustomerFirebaseOptionsdefaultTargetPlatformkIsWebTargetPlatformDefaultFirebaseOptionsandroidioscurrentPlatformDefaultFirebaseOptions are not supported for this platform.fbmainauthProviderInstanceProvider must be overridden in main.dartoptionsResolved shopId=firebaseAuthsetCustomKeysetUserPropertyanalyticscrashlyticsoverridesoverrideWithValuenewShopIdshop re-bind requested:  (current=)stackrecordErrorfatalinformationprintDetailsreason_configureLogginglevelonRecordrecord[] loggerName: routerProviderinitialLocationredirectmatchedLocation/unresolved-shophasErrorisReadyisOnSplashisOnLandingroutesinnerRefpreviewsfeaturedProductslifecycledeactivationBanner/deactivation-faqpresenceBanneronShortlistTap/shortlist/onGreetingPlayautoPlayGreetingonPresenceVoiceNotepreviewShortlistshasGreetingVoiceNotegreetingVoiceNoteIdgreetingDurationSecondscurrentLocaleCodeonLocaleToggleonMyListTap/draftonOrdersTap/ordersonUdhaarTap/udhaaronDeactivationFaqTaponProductTap/sku/shellRefshellOnboardingonVoiceNotepageBuilderpageKey/chat/commit/project/:id/commitpathParameters/project/:id/payment/orders/:idretentionUntil/shortlist/:occasionTagshortlistAsyncskusAsyncemptyShortlistNotYetCuratedonSkuTap/sku/:skuIdskuAsyncgoldenHourUrlfallbackPhotoUrlsworkingUrlgoldenHourPhotoUrlworkingLightPhotoUrlonAddToList/project/:id/chat_buildTransitionPagetransitionsBuilderanimationsecondaryAnimationpositiontransitionDurationfile:///C:/Alok/Business%20Projects/Almira-Project/.claude/worktrees/feat+prod-readiness-A5-dpdp/apps/customer_app/lib/app.dartMaterialAppsRGBfile:///C:/Alok/Business%20Projects/Almira-Project/.claude/worktrees/feat+prod-readiness-A5-dpdp/apps/customer_app/lib/features/auth/dpdp_consent_sheet.dartContainerPaddingstartआगे बढ़ने से पहले, यह जानना ज़रूरी है:
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:137893:   /// Returns a list of names that activate services.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:141688:   /// Names of services that can be activated.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153393:  v �e�a��`,3 4�k�k��       `  >�n��J�v��  	���� a`,a ``: �����      �Ƌ     ��   `;j � ��  `"j�`"�>  `$j�\`$]=\  >�n�J�tx  ��v �{.�{`/   ���t�Ƃ��삓^   `" `$ `; ]=\? �X�h��      �p��  �x   `@j �  ]=`,`, >����J��x  ��v ��.��`/  5����  � `@���#����ጭ�X*�����X`@`@ a`@]=`,A ��$��      �>��   �D   `@  ]=\  >�_��J�ex  �vv �l.�l`/  ���� a`@]=\B �A�P��      �b��       ]=`,  >�e��J�kx  �|v �r.�r`/     a ]=`,C �ӏ�     ���       ]D`,  >���J��v �v �.�`/ ]D`,F    �  y  �  X  �  �  �  J  �         �   S  �     �       ufile:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check-0.3.2+10/lib/firebase_app_check.dart�8// ignore_for_file: require_trailing_commas
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153398: import 'package:firebase_app_check_platform_interface/firebase_app_check_platform_interface.dart';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153402: export 'package:firebase_app_check_platform_interface/firebase_app_check_platform_interface.dart'
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153411: part 'src/firebase_app_check.dart';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153412:  ,=Jc3Yb	%X$2package:firebase_app_check/firebase_app_check.dart yfile:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check-0.3.2+10/lib/src/firebase_app_check.dart� // ignore_for_file: require_trailing_commas
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153417: part of '../firebase_app_check.dart';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153419: class FirebaseAppCheck extends FirebasePluginPlatform {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153420:   static Map<String, FirebaseAppCheck> _firebaseAppCheckInstances = {};
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153422:   FirebaseAppCheck._({required this.app})
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153423:       : super(app.name, 'plugins.flutter.io/firebase_app_check');
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153425:   /// The [FirebaseApp] for this current [FirebaseAppCheck] instance.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153428:   // Cached and lazily loaded instance of [FirebaseAppCheckPlatform] to avoid
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153429:   // creating a [MethodChannelFirebaseAppCheck] when not needed or creating an
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153431:   FirebaseAppCheckPlatform? _delegatePackingProperty;
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153437:   FirebaseAppCheckPlatform get _delegate {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153438:     _delegatePackingProperty ??= FirebaseAppCheckPlatform.instanceFor(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153446:   static FirebaseAppCheck get instance {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153449:     return FirebaseAppCheck.instanceFor(app: defaultAppInstance);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153453:   static FirebaseAppCheck instanceFor({required FirebaseApp app}) {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153454:     return _firebaseAppCheckInstances.putIfAbsent(app.name, () {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153455:       return FirebaseAppCheck._(app: app);
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153459:   /// Activates the Firebase App Check service.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153470:   Future<void> activate({
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153475:     return _delegate.activate(
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153513: g ,=J&8H*BFNOC66K:+G&;)5B;DA+0J������iE= ($'OGL:96KLLWCYV?(+:&$6package:firebase_app_check/src/firebase_app_check.dart   �  � � " IK� $ IK                        K  
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153516: 	#$ % & ' (! )#  *&& + ,*-*./ 0.1)$0 -!2/2436#7	+#9&4 5<6/#>*7>>><8/!E*9G H:H,J;    ]+`,`   <  �          = 7J[v��������������������&�1�@�M�U�a�{���������ˁ������)�������>���ǃ݃�����i�������������������Ǆ�AndroidProviderAppleProviderReCaptchaEnterpriseProviderReCaptchaV3ProviderFirebaseExceptionsrc/firebase_app_check.dartFirebaseAppCheck_firebaseAppCheckInstancesapp_delegatePackingProperty_nameplugins.flutter.io/firebase_app_check_delegateinstancedefaultAppInstanceinstanceForputIfAbsentactivatewebProviderandroidProviderappleProvidergetTokenforceRefreshsetTokenAutoRefreshEnabledisTokenAutoRefreshEnabledgetLimitedUseTokenonTokenChangeplayIntegritydeviceCheckpackage:firebase_app_check/firebase_app_check.dart@fields@getters@setters@methods@constructorspackage:firebase_app_check_platform_interface/firebase_app_check_platform_interface.dartpackage:firebase_core/firebase_core.dartpackage:firebase_core_platform_interface/firebase_core_platform_interface.dartpackage:firebase_app_check_platform_interface/src/android_provider.dartpackage:firebase_app_check_platform_interface/src/apple_provider.dartpackage:firebase_app_check_platform_interface/src/web_providers.dartFirebasePluginPlatformdart:coreMapStringFirebaseApppackage:firebase_app_check_platform_interface/src/platform_interface/platform_interface_firebase_app_check.dartFirebaseAppCheckPlatform@factoriesFirebaseWebProviderdart:asyncFutureboolStream_Enumindex_namevm.call-site-attributes.metadata     �  !  =  ]  �       q         �      �����   |05589740ef      �� &  � N  �c   ��   �� l  O'wtm           N   J       N            �'�,�o  `{  
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153531:   R  �  �    _         �  0  �     �     l       m������R  `��  oq �Ӏ�S ` s�߀߀�   ���   ��  S`  `m  ?��o� ��	�߀�       "    t����e T  `m   v�/�/�c   �B�c   �J   S`  `t  ?	 �Us �[�V    x    w�h�n�� U  `m   y������   ����   ��   S`  `w  ?	 ��s �֔�    �          �  �  *  �  �     �       ��file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_platform_interface-0.1.1+10/lib/firebase_app_check_platform_interface.dart��// ignore_for_file: require_trailing_commas
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153536: export 'src/method_channel/method_channel_firebase_app_check.dart';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153537: export 'src/platform_interface/platform_interface_firebase_app_check.dart';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153541:  ,=JDL$"!Xpackage:firebase_app_check_platform_interface/firebase_app_check_platform_interface.dart ��file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_platform_interface-0.1.1+10/lib/src/android_provider.dart�p// Copyright 2022, the Chromium project authors.  Please see the AUTHORS file
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153558: 8Gpackage:firebase_app_check_platform_interface/src/android_provider.dart�����ˀ�file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_platform_interface-0.1.1+10/lib/src/apple_provider.dart�[// Copyright 2022, the Chromium project authors.  Please see the AUTHORS file
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153579: ��#Epackage:firebase_app_check_platform_interface/src/apple_provider.dart%������file:///C:/Users/alokt/AppData/Local/Pub/Cache/hosted/pub.dev/firebase_app_check_platform_interface-0.1.1+10/lib/src/method_channel/method_channel_firebase_app_check.dart��// Copyright 2021 The Chromium Authors. All rights reserved.
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153590: import '../../firebase_app_check_platform_interface.dart';
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153594: class MethodChannelFirebaseAppCheck extends FirebaseAppCheckPlatform {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153595:   /// Create an instance of [MethodChannelFirebaseAppCheck].
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153596:   MethodChannelFirebaseAppCheck({required FirebaseApp app})
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153600:     channel.invokeMethod<String>('FirebaseAppCheck#registerTokenListener', {
C:\Alok\Business Projects\Almira-Project\.claude\worktrees\feat+prod-readiness-A5-dpdp\apps\customer_app\build\test_cache\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:153621:   static Map<String, MethodChannelFirebaseAppCheck>

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"FirebaseAppCheck\\|firebase_app_check\\|AppCheck\\|activate\" -- ':"'!*.lock'"' ':"'!docs/**'"' ':"'!.claude/**'"'" in C:\Alok\Business Projects\Almira-Project
 succeeded in 461ms:
.github/workflows/ci-cross-tenant-test.yml:111:        run: dart pub global activate melos
.github/workflows/ci-flutter.yml:47:        run: dart pub global activate melos
README.md:59:- `melos` global: `dart pub global activate melos`
_bmad-output/planning-artifacts/epics-and-stories.md:691:2. **C3.12** — Persistent top banner in Devanagari with three lifecycle variants (`deactivating`, `purge_scheduled`, reactivated); FAQ screen; data-export CTA; offline recovery state.
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/components_library.dart:2011:// the shop reactivates while the FAQ is open, the screen auto-redirects
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/components_library.dart:2014:// widget just accepts an `onReactivated` callback it fires when the host
_bmad-output/planning-artifacts/implementation-readiness-report.md:610:- [ ] `pubspec.yaml` with Riverpod 3, GoRouter, Freezed 3, Material 3, intl, firebase_core, cloud_firestore, firebase_auth, firebase_storage, firebase_app_check, firebase_messaging, firebase_analytics, firebase_crashlytics, firebase_remote_config, google_sign_in
_bmad-output/planning-artifacts/prd.md:271:4. `MediaStoreR2` stub implementation exists with `UnimplementedError` markers (activated at shop #20+)
_bmad-output/planning-artifacts/prd.md:1286:4. **Elder-tier soft confirmation (v1.0.3 patch — clarifies gating per Sally's UX Spec inconsistency #4):** if the customer's UI is currently in elder tier — triggered by EITHER (a) a Decision Circle persona of `mummyJi` / `papaJi` / `dadi` / `chachaJi`, OR (b) the universal accessibility large-text toggle from P2.8 — the commit button shows a soft confirmation dialog: `क्या आप पक्की तरह से ऑर्डर पुष्टि करना चाहती हैं?` ("Are you sure you want to confirm the order?"). This is a UX safety net for elder users and applies regardless of which mechanism activated the elder tier. The dialog has two buttons: `हाँ, पक्का करें` ("Yes, confirm") and `थोड़ा रुकिए` ("Wait a moment"). The "wait" option keeps the Project in `committed` state but does not trigger the OTP flow yet.
_bmad-output/planning-artifacts/prd.md:1533:1. The customer app subscribes to the `Shop` document in real time (already done for branding hot-reload). When `shopLifecycle` transitions from `"active"` to `"deactivating"` or `"deactivated"`, the next screen refresh renders a persistent **top banner in Devanagari** above all other content: `सुनील भैया की दुकान बंद हो रही है — आपका पैसा वापस आ जाएगा, आपका डेटा {N} दिन तक सुरक्षित है` ("Sunil-bhaiya's shop is closing — your money will come back, your data is safe for {N} days") where `{N}` is `(dpdpRetentionUntil - now)` in days.
_bmad-output/planning-artifacts/prd.md:1546:3. Shop re-activates (lifecycle reverts `deactivating → active`, e.g., shopkeeper changes mind): the banner disappears on next Firestore listener fire; paused Projects transition back to their prior state via an audit-logged `ProjectSystemPatch`. This path is rare and ops-triggered only.
_bmad-output/planning-artifacts/prd.md:2112:8. **Reversibility during the deactivating window.** Between `active → deactivating` and `deactivating → deactivated` (next overnight sweep), the bhaiya can UNDO via the same Settings screen. The flow re-shows the same 3-tap confirmation with inverted language (`दुकान फिर से चालू कीजिए` "Reopen shop") and writes `shopLifecycle: "active"`. Outside this window (once sweep has transitioned to `deactivated`), reversal requires Yugma Labs ops intervention (a manual admin-SDK write with legal review — not an in-app flow).
_bmad-output/planning-artifacts/product-brief.md:357:The cost forecast model is in `solution-architecture.md` §10 with a per-shop projection through shop #50. The MediaStore adapter (ADR-006) provides a Cloudflare R2 swap path that should be activated at shop #20 — before Cloudinary overage becomes painful. Beyond shop #20, total platform cost is ~₹1,000–7,000/month and is comfortably absorbed by a flat ₹500/month per-shop SaaS fee. Yugma Labs unit economics work cleanly through ~50 shops with the R2 migration, ~100 shops without breakaway scaling.
_bmad-output/planning-artifacts/product-brief.md:407:**R16 — Shop deactivation data lifecycle is undefined (DPDP Act 2023 exposure).** Surfaced by Winston during SAD writing (§13 fragility #2). The brief is silent on what happens to customer data, project history, voice notes, and chat threads when a shop deactivates (shopkeeper retires, business closes, contract terminates). India's Digital Personal Data Protection Act 2023 has explicit notification requirements for data retention and deletion. Mitigation: define a `shop_lifecycle.md` runbook before launch covering (a) how shop deactivation is triggered, (b) customer notification cadence, (c) retention vs. deletion policy for each entity type, (d) data portability if a customer requests their records. This is a v1.5 deliverable but the schema must support it from day one (every entity already has a `shopId` field, which makes scoped deletion trivial).
_bmad-output/planning-artifacts/session-handoff-phase-2-1-complete.md:131:You are Amelia — Senior Software Engineer on the Yugma Dukaan project. Re-activate via `bmad-agent-dev` skill.
_bmad-output/planning-artifacts/session-handoff-phase-2-ready.md:46:> **Paste the §2 kickoff prompt into the new Claude Code session. Everything else in this doc is reference for the new Amelia to read once activated.**
_bmad-output/planning-artifacts/session-handoff-phase-2-ready.md:193:You are Amelia — Senior Software Engineer on the Yugma Dukaan project (Sunil Trading Company, an almirah shop in Ayodhya's Harringtonganj market run by Sunil-bhaiya). This is a real client engagement for Alok, founder of Yugma Labs. Re-activate your BMAD developer persona via the `bmad-agent-dev` skill.
_bmad-output/planning-artifacts/session-handoff-sprint-2-complete.md:14:> **Paste the §2 kickoff prompt into the fresh Claude Code session. Everything else in this doc is reference for the new Amelia to read once activated.**
_bmad-output/planning-artifacts/session-handoff-sprint-2-complete.md:95:You are Amelia — Senior Software Engineer on the Yugma Dukaan project (Sunil Trading Company, an almirah shop in Ayodhya's Harringtonganj market run by Sunil-bhaiya). This is a real client engagement for Alok, founder of Yugma Labs. Re-activate your BMAD developer persona from the `bmad-agent-dev` skill.
_bmad-output/planning-artifacts/session-handoff-ws-complete.md:123:You are Amelia — Senior Software Engineer on the Yugma Dukaan project. Re-activate via `bmad-agent-dev` skill.
_bmad-output/planning-artifacts/solution-architecture.md:806:  shopLifecycle: "active",                  // "active" | "deactivating" | "deactivated" | "retained_for_dpdp" | "purge_scheduled"
_bmad-output/planning-artifacts/solution-architecture.md:1544:    // "deactivating" or "deactivated", the rules above continue to apply
_bmad-output/planning-artifacts/solution-architecture.md:1756:    enforceAppCheck: true,
_bmad-output/planning-artifacts/solution-architecture.md:2082:    enforceAppCheck: true,
_bmad-output/planning-artifacts/solution-architecture.md:2270:**Purpose:** Execute the shop lifecycle state machine defined in the §5 `Shop.shopLifecycle` field. Handles the DPDP Act 2023 notification + retention + deletion sequence when a shop deactivates. This is the audit-gap-#2 mitigation.
_bmad-output/planning-artifacts/solution-architecture.md:2294:    // State 1: shopLifecycle == "deactivating" — transition to "deactivated",
_bmad-output/planning-artifacts/solution-architecture.md:2325:        shopLifecycle: 'deactivated',
_bmad-output/planning-artifacts/solution-architecture.md:2331:    // State 2: shopLifecycle == "deactivated" AND retention expired —
_bmad-output/planning-artifacts/solution-architecture.md:2333:    const deactivated = await db.collection('shops')
_bmad-output/planning-artifacts/solution-architecture.md:2334:      .where('shopLifecycle', '==', 'deactivated')
_bmad-output/planning-artifacts/solution-architecture.md:2337:    for (const shopDoc of deactivated.docs) {
_bmad-output/planning-artifacts/solution-architecture.md:2752:**The migration trigger:** The MediaStore adapter's R2 implementation should be activated at shop #20, before Cloudinary overage hits painful levels. This is the v1.5/v2 work the brief's R3 references.
_bmad-output/planning-artifacts/solution-architecture.md:2927:**Context:** Brief R16 surfaces DPDP Act 2023 exposure for shop deactivation (retention + notification + deletion requirements). PRD audit identified gap #2 — SAD had no representation of shop lifecycle states, no security-rule handling of deactivated shops, and no Cloud Function for scoped deletion. Advanced elicitation pre-mortem (finding F1) rated this 🔴 critical.
_bmad-output/planning-artifacts/solution-architecture.md:2928:**Decision:** Add a `shopLifecycle` enum field to the `Shop` document (`"active" | "deactivating" | "deactivated" | "retained_for_dpdp" | "purge_scheduled"`), a `shopIsWritable(shopId)` security rule helper that freezes client writes when `shopLifecycle != "active"`, and Cloud Function 8 `shopDeactivationSweep` (§7) as the sole owner of state transitions after initial shopkeeper-triggered deactivation. DPDP retention window is 180 days by default (configurable per shop), followed by a 30-day purge-grace window, followed by a scoped recursive delete that removes every document and Cloud Storage object under `shops/{shopId}/`. An audit log is retained in `system/dpdp_purge_audit` beyond the shop as a legal hold record.
_bmad-output/planning-artifacts/solution-architecture.md:2942:**Consequences:** The §10 cost forecast moves from a static prediction to a runtime-enforced tripwire. Yugma Labs sees cost-ceiling breaches in real time, per shop, with a clean automated remediation path. The R2 migration trigger (previously documented as "manually activated at shop #20" in ADR-006) becomes automatic and per-shop — different shops can be on different MediaStore strategies simultaneously, which is a feature, not a bug. One new Cloud Function, one new collection (`system/media_usage_counter`), one new contract clause on the MediaStore adapter.
_bmad-output/planning-artifacts/solution-architecture.md:3025:### Fragility #2 — The brief doesn't specify what happens to the customer's data when a shop deactivates
_bmad-output/planning-artifacts/solution-architecture.md:3027:Brief §11 vision describes onboarding 50–200 shops. Implicit in that is that some shops will eventually deactivate (shopkeeper retires, business closes, etc.). The brief is silent on what happens to customer data, project history, voice notes, and chat threads when a shop is deactivated. RBI/personal-data laws (DPDP Act 2023) have notification requirements for data retention and deletion.
_bmad-output/planning-artifacts/ux-spec.md:178:4. **Elder tier is not opt-in from a settings menu.** It is selected via the persona toggle — "Mummy-ji dekh rahi hain" — because the person who needs it is not going to navigate to Settings. The device holder does it *for* her, before handing her the phone. This is a crucial mental model: the elder tier is activated by someone else on the user's behalf.
_bmad-output/planning-artifacts/ux-spec.md:1044:**Cross-reference to §3.5 udhaar journey** — the frozen-udhaar state (§6.7 #47) is deliberately silent about balance collection. The ledger running balance is preserved for audit, but no reminder fires and no "collect now" CTA exists. Per R10, the deactivated shop's ledger becomes read-only — any further balance settlement is a social, offline event.
_bmad-output/planning-artifacts/ux-spec.md:1404:| 44 | `deactivated` / reactivated-off — banner cleared | Firestore listener reports `shopLifecycle == active` (reactivation) OR `purged` (hard purge complete) | Banner slot clears. Reactivation: no extra fanfare — the shop simply reappears. Purge: if the customer still has the app installed, a read-only FAQ remains accessible from `मेरे ऑर्डर` so historical receipts can still be exported from local cache | (reactivation) — | (purge) `इस दुकान का डेटा हटा दिया गया है। आपकी पुरानी रसीदें अब भी आपके फ़ोन में हैं।` | — / This shop's data has been deleted. Your old receipts are still on your phone. |
_bmad-output/planning-artifacts/ux-spec.md:1405:| 45 | FAQ screen — `क्या हो रहा है?` | User taps banner | Full-screen read-only scroll with plain Awadhi-Hindi bullets. No DPDP Act jargon, no legal tone. Five sections: money / orders / udhaar / retention / data export. Each section 2–3 sentences max. Data-export CTA pinned to the bottom as a sticky primary button. Explicit framing addresses device-holder persona: the `orders` section opens with `आपके परिवार के सभी ऑर्डर` ("all your family's orders") to clarify that the lifecycle applies retroactively to orders placed through this device by any family member *(v1.1 AE F2 patch — persona focus group surfaced that Rahul, the 23-year-old device-holder, may not realize the lifecycle applies to orders his mother placed through his phone)*. FAQ screen is also subscribed to the Firestore Shop listener — if the shop reactivates while the FAQ is open, the screen auto-redirects back to the normal shop landing with a 300ms fade *(v1.1 AE F6 patch — failure mode analysis surfaced stale-FAQ-after-reactivation)* | (title) `क्या हो रहा है?` | (title) What is happening? |
_bmad-output/planning-artifacts/ux-spec.md:1834:2. **#35 Failure Mode Analysis** *(failure-mode)* — what happens when the tier-3 Android dies mid-flow? Surfaced F5 (B1.13 PDF OOM on cheap Android has no fallback), F6 (C3.12 FAQ goes stale if shop reactivates while screen is open), F7 (S4.16 tile has no UX for the PRD edge case #1 count-incomplete asterisk), F8 (S4.10 rapid fat-finger toggles have no undo cascade path).
_bmad-output/planning-artifacts/ux-spec.md:1928:2. **C3.12 banner + FAQ** — 3 lifecycle banner states (deactivating / purge_scheduled / reactivated-cleared) + FAQ screen with 5 sections + data-export CTA + elder-tier short-copy banner variant + offline-catchup stacking with §6.1 state #1. Cross-ref §4.12, §6.7.
apps/customer_app/lib/app.dart:57:  /// [isElderTier] activates 1.4× text, 56dp taps, slower motion per P2.3.
apps/customer_app/lib/main.dart:7://   3. Remote Config (fetch + activate with defaults) (RemoteConfigLoader)
apps/marketing_site/src/pages/terms.astro:104:      <p>We reserve the right to suspend or terminate your account if you violate these Terms, without prior notice. Shopkeeper accounts may also be terminated if the associated shop is deactivated per our shop lifecycle policy.</p>
apps/shopkeeper_app/lib/features/curation/curation_screen.dart:453:      // Without this backfill, legacy docs activated here are returned by the
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:233:          onTap: () => context.push('/deactivate'),
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:707:              'आमंत्रण भेजा गया — $rawEmail को साइन-इन के बाद activate होगा',
apps/shopkeeper_app/lib/routes/router.dart:75:              state.matchedLocation.startsWith('/deactivate') ||
apps/shopkeeper_app/lib/routes/router.dart:91:              state.matchedLocation.startsWith('/deactivate') ||
apps/shopkeeper_app/lib/routes/router.dart:161:        path: '/deactivate',
firestore.rules:107:    // `enforceAppCheck: true` in their onCall options (functions/src/
firestore.rules:559:        //      caller could create projects in a missing or deactivated
firestore.rules:1107:        //   - shopIsWritable freezes new consent in deactivated shops while
functions/src/generate_wa_me_link.ts:54:    enforceAppCheck: true,
functions/src/join_decision_circle.ts:54:    // FirebaseAppCheck.activate() in customer_app/shopkeeper_app main.dart.
functions/src/join_decision_circle.ts:56:    enforceAppCheck: true,
functions/src/kill_switch.ts:99:/// activate on customer devices within seconds of this function firing.
functions/src/kill_switch.ts:175:      logger.error('Kill-switch activated across all shops');
functions/src/provision_new_shop.ts:44:    enforceAppCheck: true,
functions/src/shop_deactivation_sweep.ts:23://     SAD/Five-Truths posture. A shopkeeper who clicks deactivate by
functions/src/signup_new_operator.ts:76:    enforceAppCheck: true,
functions/test/kill_switch.test.ts:289:      'Kill-switch activated across all shops',
packages/lib_core/lib/src/adapters/media_store.dart:5:// Cloudinary-to-Cloudflare-R2 migration path (SAD ADR-014, activated at
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:10://     cleanly with the existing firebase_auth + firebase_app_check setup
packages/lib_core/lib/src/adapters/media_store_r2.dart:4:// Per SAD ADR-014, this adapter is activated at shop #25+ when Cloudinary's
packages/lib_core/lib/src/adapters/media_store_r2.dart:11:// per PRD I6.6 AC #4. Attempting to activate this strategy in production
packages/lib_core/lib/src/feature_flags/remote_config_loader.dart:50:  /// fetch + activate.
packages/lib_core/lib/src/feature_flags/remote_config_loader.dart:67:      final activated = await config.fetchAndActivate();
packages/lib_core/lib/src/feature_flags/remote_config_loader.dart:68:      _log.info('Remote Config fetched and activated: $activated');
packages/lib_core/lib/src/firebase_client.dart:5:// Ensures App Check is activated BEFORE any Firestore or Auth call.
packages/lib_core/lib/src/firebase_client.dart:8:import 'package:firebase_app_check/firebase_app_check.dart';
packages/lib_core/lib/src/firebase_client.dart:20:  /// Initialize Firebase and activate App Check.
packages/lib_core/lib/src/firebase_client.dart:38:    await FirebaseAppCheck.instance.activate(
packages/lib_core/pubspec.yaml:22:  firebase_app_check: ^0.3.1+5
tools/src/cross_tenant_integrity.test.ts:3549:  //   - shopIsWritable freeze blocks new consent in deactivated shops
tools/src/cross_tenant_integrity.test.ts:3811:    test('consent create blocked when shop is deactivated', async () => {
tools/src/cross_tenant_storage.test.ts:9://   3. Lifecycle freeze — deactivated shop blocks uploads
tools/src/cross_tenant_storage.test.ts:134:  test('upload to deactivated shop is rejected (lifecycle freeze)', async () => {
tools/src/cross_tenant_storage.test.ts:137:    const fileRef = storage.ref('shops/shop_1/voice_notes/post-deactivate.aac');
tools/src/cross_tenant_storage.test.ts:171:  test('upload to deactivated shop is rejected (lifecycle freeze)', async () => {
tools/src/cross_tenant_storage.test.ts:174:    const fileRef = storage.ref('shops/shop_1/branding/post-deactivate.png');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- firestore.rules | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 531ms:
diff --git a/firestore.rules b/firestore.rules
index a4b7359..8414b8f 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -154,10 +154,39 @@ service cloud.firestore {
           && request.auth.token.get('yugmaAdmin', false) == true;
     }
 
-    // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule
-    // actually needs to distinguish bhaiya from other operator roles
-    // (currently isShopOperator covers all 3 roles uniformly). Add in
-    // Sprint 3+ when S4.19 shop deactivation introduces bhaiya-only access.
+    // isBhaiyaOf(shopId) — true when the caller is a bhaiya of the shop.
+    // Used to gate writes that affect shop identity fields (shopLifecycle,
+    // branding, UPI VPA, etc.) and theme documents. Added in Sprint 3 as
+    // S4.19 (shop deactivation) and S4.12 (settings) introduced the need to
+    // distinguish bhaiya from the other two operator roles.
+    function isBhaiyaOf(shopId) {
+      return isShopOperator(shopId) && callerRole() == 'bhaiya';
+    }
+
+    // True when a chat-message authorRole field matches the caller's
+    // actual identity. Used by the message-create rule to prevent role
+    // spoofing: a customer cannot author a 'bhaiya' message, a munshi
+    // cannot author a 'bhaiya' message, etc.
+    //
+    // Customer branch: authorRole must be 'customer' AND auth.uid must
+    // equal the thread's customerUid (which the calling rule resolves
+    // and passes in as `threadCustomerUid`).
+    //
+    // Operator branches: authorRole must match the caller's role claim
+    // exactly AND the caller must be Google-signed (operator) on the
+    // target shop. isShopOperator() is checked by the calling rule, so
+    // we only verify role-claim equality here.
+    //
+    // 'system' is intentionally NOT acceptable from any client — Cloud
+    // Functions (Admin SDK) bypass rules and own server-authored
+    // messages.
+    function isAuthorRoleCallerMatch(authorRole, threadCustomerUid) {
+      return (authorRole == 'customer'
+              && request.auth.uid == threadCustomerUid)
+          || (authorRole == 'bhaiya' && callerRole() == 'bhaiya')
+          || (authorRole == 'beta'   && callerRole() == 'beta')
+          || (authorRole == 'munshi' && callerRole() == 'munshi');
+    }
 
     // -------------------------------------------------------------------------
     // Forbidden vocabulary on Udhaar Ledger (ADR-010, RBI-defensive)
@@ -194,7 +223,64 @@ service cloud.firestore {
     match /shops/{shopId} {
       allow read: if isSignedIn();
       allow create: if false; // shops are created server-side via admin SDK
-      allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
+
+      // Update: two-tier allowlist instead of a denylist.
+      //
+      // Tier 1 — operational fields (any operator: bhaiya / beta / munshi):
+      //   presenceStatus, presenceMessage, presenceReturnTime, presenceUpdatedAt
+      //   (B1.10 away banner / S4.4 presence dock — written by every staff member
+      //    when they go on/off duty)
+      //   absenceVoiceNoteRef, absenceVoiceNoteDuration (B1.10 absence voice note)
+      //   isOnline, lastActiveAt (operational presence telemetry)
+      //   updatedAt (incidental serverTimestamp on any of the above)
+      //
+      // Tier 2 — identity / lifecycle / branding (bhaiya only):
+      //   includes everything in Tier 1 PLUS:
+      //   shopLifecycle, shopLifecycleChangedAt, shopLifecycleReason,
+      //   dpdpRetentionUntil (ADR-013 lifecycle state machine)
+      //   upiVpa, gstNumber, whatsappNumberE164 (payment + contact identity)
+      //   primaryColorHex, shopkeeperFaceUrl, taglineDevanagari, taglineEnglish
+      //   (branding — also gated at /branding storage path)
+      //   brandName, brandNameDevanagari, market, activeFromDay (shop identity)
+      //
+      // Notes:
+      //   - shopId, ownerUid, createdAt are ownership/provenance fields. NEVER
+      //     in either allowlist. Set server-side by provisionNewShop. Any
+      //     client-side change is a tenant-pollution / identity-theft surface.
+      //   - The allowlist style (hasOnly) is the inverse of the previous
+      //     denylist (hasAny). It rejects fields we did not foresee, instead of
+      //     letting them through. Adding a new client-writable field becomes a
+      //     deliberate, reviewable rule change.
+      allow update: if isShopOperator(shopId) && shopIsWritable(shopId) && (
+        request.resource.data.diff(resource.data).affectedKeys().hasOnly([
+          'presenceStatus', 'presenceMessage', 'presenceReturnTime',
+          'presenceUpdatedAt',
+          'absenceVoiceNoteRef', 'absenceVoiceNoteDuration',
+          'isOnline', 'lastActiveAt',
+          'updatedAt'
+        ])
+        || (
+          isBhaiyaOf(shopId)
+          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
+            // Tier 1 (operational) fields — bhaiya can also touch these.
+            'presenceStatus', 'presenceMessage', 'presenceReturnTime',
+            'presenceUpdatedAt',
+            'absenceVoiceNoteRef', 'absenceVoiceNoteDuration',
+            'isOnline', 'lastActiveAt',
+            'updatedAt',
+            // Tier 2 (bhaiya-only) — lifecycle.
+            'shopLifecycle', 'shopLifecycleChangedAt', 'shopLifecycleReason',
+            'dpdpRetentionUntil',
+            // Tier 2 — payment + contact identity.
+            'upiVpa', 'gstNumber', 'whatsappNumberE164',
+            // Tier 2 — branding.
+            'primaryColorHex', 'shopkeeperFaceUrl',
+            'taglineDevanagari', 'taglineEnglish',
+            // Tier 2 — shop identity (rare; e.g., correcting brand spelling).
+            'brandName', 'brandNameDevanagari', 'market', 'activeFromDay'
+          ])
+        )
+      );
       allow delete: if false;
 
       // ---------------------------------------------------------------------
@@ -204,7 +290,9 @@ service cloud.firestore {
 
       match /theme/{themeDocId} {
         allow read: if isSignedIn();
-        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
+        // Theme writes are bhaiya-only — they affect shop branding visible to
+        // all customers. beta/munshi must not be able to change brand tokens.
+        allow write: if isBhaiyaOf(shopId) && shopIsWritable(shopId);
       }
 
       // ---------------------------------------------------------------------
@@ -239,6 +327,15 @@ service cloud.firestore {
       // Create/update/delete: bhaiya-only (PRD S4.2 AC + SAD §5 permissions).
       // The `signupNewOperator` Cloud Function bypasses rules via admin SDK
       // for the very first operator (PRD PQ-C locked answer).
+      //
+      // pending_* docs: bhaiya creates pre-registration invite markers with
+      // docId `pending_{timestamp}` and status: 'pending_invite'. These satisfy
+      // shopIdMatches(shopId) because the shopId field is written into the doc.
+      // When the invitee signs in with Google, the signupNewOperator Cloud
+      // Function matches their email to the pending doc, creates a proper
+      // /operators/{firebase_uid} doc (keyed by real UID), and issues
+      // {role, shopId} custom claims via Admin SDK. The pending_* doc is then
+      // deleted by the Cloud Function. Client code never sets custom claims.
 
       match /operators/{operatorUid} {
         allow read: if isShopOperator(shopId);
@@ -826,15 +923,113 @@ service cloud.firestore {
                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                           || isShopOperator(shopId));
 
-          // Create: only the thread's customerUid or a shop operator may post.
-          // authorUid must match the caller. shopIsWritable prevents writes
-          // into deactivated shops. The get() on the parent thread verifies
-          // membership without a separate collection lookup.
+          // Create: strict per-type schema allowlist (B6 hardening).
+          //
+          // Common guards (apply to every branch):
+          //   - authorUid must equal request.auth.uid (no impersonation)
+          //   - messageId field must equal the path messageId (the adapter
+          //     pre-allocates with .doc() and sets messageId=doc.id; this
+          //     pins the doc-id ↔ field-id contract at the rule layer)
+          //   - shopId / threadId / projectId must equal path values
+          //   - projectId == threadId (the chat-message adapter contract:
+          //     a thread is 1:1 with a project, so threadId IS the projectId)
+          //   - shopIsWritable(shopId) — ADR-013 write-freeze
+          //   - authorRole must match the caller's actual identity via
+          //     isAuthorRoleCallerMatch — closes role spoofing, including
+          //     the 'system' impersonation surface
+          //   - thread membership: customer authors must be the thread
+          //     customer; operator authors must be Google-signed operators
+          //     on this shop
+          //
+          // Per-type shape (hasOnly keys + type-specific required fields):
+          //   - text:           textBody (non-empty string)
+          //   - voice_note:     voiceNoteId + voiceNoteDurationSeconds (5..60)
+          //   - image:          imageUrl (non-empty string)
+          //   - price_proposal: proposedPrice (>= 0) + lineItemId (operator only)
+          //
+          // 'system' type is NOT in any branch — clients cannot write
+          // system messages. The legacy customer-side price-acceptance
+          // confirmation that wrote authorRole='system' was tightened to
+          // require a Cloud Function path in Phase B+ work; until then,
+          // that single legacy write is blocked at the rule layer (the
+          // customer can still accept proposals — only the optional
+          // confirmation bubble is suppressed).
+          //
+          // Extra/unknown fields are REJECTED — hasOnly() is the inverse
+          // of hasAll(): the document must use EXACTLY the listed keys.
           allow create: if isSignedIn()
                         && shopIsWritable(shopId)
+                        // ---- Common identity + path bindings ----
                         && request.resource.data.authorUid == request.auth.uid
+                        && request.resource.data.messageId == messageId
+                        && request.resource.data.shopId == shopId
+                        && request.resource.data.threadId == threadId
+                        && request.resource.data.projectId == threadId
+                        // ---- Membership ----
                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
-                            || isShopOperator(shopId));
+                            || isShopOperator(shopId))
+                        // ---- Author-role spoofing guard ----
+                        && isAuthorRoleCallerMatch(
+                             request.resource.data.authorRole,
+                             get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid
+                           )
+                        // ---- Common field type guards (all message types) ----
+                        // hasOnly ensures no extra keys; hasAll + type checks
+                        // ensure the required common fields are present and valid.
+                        // Without hasAll, a client can omit sentAt/readByUids
+                        // and bypass chat queries / parsers that assume them.
+                        && request.resource.data.sentAt is timestamp
+                        && request.resource.data.readByUids is list
+                        // ---- Per-type schema ----
+                        && (
+                          // ---- text ----
+                          (request.resource.data.type == 'text'
+                           && request.resource.data.textBody is string
+                           && request.resource.data.textBody.size() > 0
+                           && request.resource.data.keys().hasOnly([
+                                'messageId', 'shopId', 'threadId', 'projectId',
+                                'authorUid', 'authorRole', 'type', 'textBody',
+                                'sentAt', 'readByUids'
+                              ]))
+                          ||
+                          // ---- voice_note ----
+                          (request.resource.data.type == 'voice_note'
+                           && request.resource.data.voiceNoteId is string
+                           && request.resource.data.voiceNoteId.size() > 0
+                           && request.resource.data.voiceNoteDurationSeconds is number
+                           && request.resource.data.voiceNoteDurationSeconds >= 5
+                           && request.resource.data.voiceNoteDurationSeconds <= 60
+                           && request.resource.data.keys().hasOnly([
+                                'messageId', 'shopId', 'threadId', 'projectId',
+                                'authorUid', 'authorRole', 'type',
+                                'voiceNoteId', 'voiceNoteDurationSeconds',
+                                'sentAt', 'readByUids'
+                              ]))
+                          ||
+                          // ---- image ----
+                          (request.resource.data.type == 'image'
+                           && request.resource.data.imageUrl is string
+                           && request.resource.data.imageUrl.size() > 0
+                           && request.resource.data.keys().hasOnly([
+                                'messageId', 'shopId', 'threadId', 'projectId',
+                                'authorUid', 'authorRole', 'type', 'imageUrl',
+                                'sentAt', 'readByUids'
+                              ]))
+                          ||
+                          // ---- price_proposal — operator only ----
+                          (request.resource.data.type == 'price_proposal'
+                           && isShopOperator(shopId)
+                           && request.resource.data.proposedPrice is number
+                           && request.resource.data.proposedPrice >= 0
+                           && request.resource.data.lineItemId is string
+                           && request.resource.data.lineItemId.size() > 0
+                           && request.resource.data.keys().hasOnly([
+                                'messageId', 'shopId', 'threadId', 'projectId',
+                                'authorUid', 'authorRole', 'type',
+                                'proposedPrice', 'lineItemId',
+                                'sentAt', 'readByUids'
+                              ]))
+                        );
 
           // Update: ONLY readByUids (read-tracking). Caller must be the thread
           // owner or a shop operator — same membership check as create.
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- firestore.rules | Select-Object -Skip 260 -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 487ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class ChatMessage\\|authorRole\\|textBody\\|voiceNoteDurationSeconds\\|proposedPrice\\|lineItemId\\|readByUids\" packages apps | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 521ms:
apps/customer_app/lib/features/chat/chat_controller.dart:192:      authorRole: MessageAuthorRole.customer,
apps/customer_app/lib/features/chat/chat_controller.dart:195:      textBody: text,
apps/customer_app/lib/features/chat/chat_controller.dart:219:        'authorRole': 'customer',
apps/customer_app/lib/features/chat/chat_controller.dart:222:        'textBody': text,
apps/customer_app/lib/features/chat/chat_controller.dart:223:        'readByUids': <String>[],
apps/customer_app/lib/features/chat/chat_controller.dart:242:  /// 1. Reads the proposal message to get proposedPrice + lineItemId
apps/customer_app/lib/features/chat/chat_controller.dart:255:  /// CR #9: aborts if target lineItemId not found in project.
apps/customer_app/lib/features/chat/chat_controller.dart:271:      final proposedPrice = proposalMsg.proposedPrice!;
apps/customer_app/lib/features/chat/chat_controller.dart:272:      final targetLineItemId = proposalMsg.lineItemId!;
apps/customer_app/lib/features/chat/chat_controller.dart:305:          if (item['lineItemId'] == targetLineItemId) {
apps/customer_app/lib/features/chat/chat_controller.dart:306:            item['finalPrice'] = proposedPrice;
apps/customer_app/lib/features/chat/chat_controller.dart:321:            'acceptPriceProposal: lineItemId=$targetLineItemId not found '
apps/customer_app/lib/features/chat/chat_controller.dart:337:        // authorRole='system'. The B6 message-create rule (firestore.rules)
apps/customer_app/lib/features/chat/customer_chat_screen.dart:133:                .where((li) => li.lineItemId == msg.lineItemId)
apps/customer_app/lib/features/chat/customer_chat_screen.dart:135:            final isAccepted = lineItem?.finalPrice == msg.proposedPrice;
apps/customer_app/lib/features/chat/customer_chat_screen.dart:180:                durationSeconds: message.voiceNoteDurationSeconds ?? 0,
apps/customer_app/lib/features/chat/read_tracking_controller.dart:4:// AC #1: message doc has readByUids array (already in Message model)
apps/customer_app/lib/features/chat/read_tracking_controller.dart:18:/// by appending the current UID to readByUids.
apps/customer_app/lib/features/chat/read_tracking_controller.dart:29:  /// AC #2: adds uid to readByUids via arrayUnion (idempotent).
apps/customer_app/lib/features/chat/read_tracking_controller.dart:39:      if (msg.readByUids.contains(currentUid)) continue;
apps/customer_app/lib/features/chat/read_tracking_controller.dart:50:        'readByUids': FieldValue.arrayUnion([currentUid]),
apps/customer_app/lib/features/chat/read_tracking_controller.dart:73:/// P2.7 AC #3: helper to build "à¤¦à¥‡à¤–à¤¾ à¤—à¤¯à¤¾" label from readByUids.
apps/customer_app/lib/features/chat/read_tracking_controller.dart:75:String readStatusLabel(List<String> readByUids, String currentUid) {
apps/customer_app/lib/features/chat/read_tracking_controller.dart:78:  final others = readByUids.where((uid) => uid != currentUid).toList();
apps/customer_app/lib/features/project/draft_controller.dart:147:      lineItemId: _generateId(),
apps/customer_app/lib/features/project/draft_controller.dart:170:  /// Remove a line item from the draft by lineItemId.
apps/customer_app/lib/features/project/draft_controller.dart:174:  Future<void> removeLineItem(String lineItemId) async {
apps/customer_app/lib/features/project/draft_controller.dart:180:        current.lineItems.where((i) => i.lineItemId != lineItemId).toList();
apps/customer_app/lib/features/project/draft_controller.dart:203:  Future<void> updateQuantity(String lineItemId, int newQuantity) async {
apps/customer_app/lib/features/project/draft_controller.dart:210:      if (item.lineItemId == lineItemId) {
apps/customer_app/lib/features/project/draft_controller.dart:212:          lineItemId: item.lineItemId,
apps/customer_app/lib/features/project/draft_list_screen.dart:153:                key: ValueKey(item.lineItemId),
apps/customer_app/lib/features/project/draft_list_screen.dart:173:                      .removeLineItem(removedItem.lineItemId);
apps/customer_app/lib/features/project/draft_list_screen.dart:183:                          // perfect (generates new lineItemId), but
apps/customer_app/lib/features/project/draft_list_screen.dart:203:                              .removeLineItem(item.lineItemId);
apps/customer_app/lib/features/project/draft_list_screen.dart:252:                              .updateQuantity(item.lineItemId, qty);
apps/customer_app/test/features/auth/dpdp_consent_test.dart:79:          'lineItemId': 'li-1',
apps/customer_app/test/features/auth/dpdp_consent_test.dart:310:          lineItemId: 'li-1',
apps/customer_app/test/features/auth/dpdp_consent_test.dart:325:  Future<void> removeLineItem(String lineItemId) async {}
apps/customer_app/test/features/auth/dpdp_consent_test.dart:327:  Future<void> updateQuantity(String lineItemId, int newQuantity) async {}
apps/customer_app/test/features/orders/invoice_template_test.dart:119:        lineItemId: 'li_1',
apps/customer_app/test/features/project/draft_controller_test.dart:46:        lineItems: [_testLineItem(), _testLineItem(lineItemId: 'li-2')],
apps/customer_app/test/features/project/draft_controller_test.dart:69:        lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:86:          lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:93:          lineItemId: 'li-2',
apps/customer_app/test/features/project/draft_controller_test.dart:113:          lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:120:          lineItemId: 'li-2',
apps/customer_app/test/features/project/draft_controller_test.dart:146:        lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:156:        lineItemId: original.lineItemId,
apps/customer_app/test/features/project/draft_controller_test.dart:175:          state.lineItems.where((i) => i.lineItemId != 'li-1').toList();
apps/customer_app/test/features/project/draft_controller_test.dart:187:          _testLineItem(lineItemId: 'li-1'),
apps/customer_app/test/features/project/draft_controller_test.dart:188:          _testLineItem(lineItemId: 'li-2'),
apps/customer_app/test/features/project/draft_controller_test.dart:193:          state.lineItems.where((i) => i.lineItemId != 'li-1').toList();
apps/customer_app/test/features/project/draft_controller_test.dart:195:      expect(updatedItems.first.lineItemId, 'li-2');
apps/customer_app/test/features/project/draft_controller_test.dart:201:      final removed = _testLineItem(lineItemId: 'li-1');
apps/customer_app/test/features/project/draft_controller_test.dart:204:        lineItems: [_testLineItem(lineItemId: 'li-2')],
apps/customer_app/test/features/project/draft_controller_test.dart:209:      expect(restored.any((i) => i.lineItemId == 'li-1'), isTrue);
apps/customer_app/test/features/project/draft_controller_test.dart:214:      final removed = _testLineItem(lineItemId: 'li-1');
apps/customer_app/test/features/project/draft_controller_test.dart:229:        lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:241:        lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:254:        lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:267:          lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:275:          lineItemId: 'li-2',
apps/customer_app/test/features/project/draft_controller_test.dart:292:        lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:303:        lineItemId: 'li-1',
apps/customer_app/test/features/project/draft_controller_test.dart:344:LineItem _testLineItem({String lineItemId = 'li-1'}) {
apps/customer_app/test/features/project/draft_controller_test.dart:346:    lineItemId: lineItemId,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:6://   AC #2: Text messages sent as authorRole: "bhaiya" (or beta/munshi)
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:69:  MessageAuthorRole get _authorRole {
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:80:  String get _authorRoleString {
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:166:      authorRole: _authorRole,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:169:      textBody: text,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:191:        'authorRole': _authorRoleString,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:194:        'textBody': text,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:195:        'readByUids': <String>[],
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:211:    required String lineItemId,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:212:    required int proposedPrice,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:243:      authorRole: _authorRole,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:246:      proposedPrice: proposedPrice,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:247:      lineItemId: lineItemId,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:269:        'authorRole': _authorRoleString,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:272:        'proposedPrice': proposedPrice,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:273:        'lineItemId': lineItemId,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:274:        'readByUids': <String>[],
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:284:          'price proposal sent: lineItem=$lineItemId price=$proposedPrice');
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:6://   AC #2: Messages sent as authorRole: "bhaiya"
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:252:              authorRole: op.isBhaiya
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:287:              'voiceNoteDurationSeconds': result.durationSeconds,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:289:              'authorRole': op.isBhaiya ? 'bhaiya' : op.role.name,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:291:              'readByUids': <String>[],
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:336:          onSend: (lineItemId, price) {
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:339:                .where((li) => li.lineItemId == lineItemId)
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:345:                  lineItemId: lineItemId,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:346:                  proposedPrice: price,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:370:  final void Function(String lineItemId, int price) onSend;
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:419:            final isSelected = _selectedLineItemId == item.lineItemId;
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:425:                    _selectedLineItemId = item.lineItemId;
apps/shopkeeper_app/lib/features/dashboard/nps_card.dart:89:      'textBody': _textController.text.trim(),
apps/shopkeeper_app/lib/features/dashboard/nps_card.dart:91:      'authorRole': op.role.name,
apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart:403:              authorRole: op.isBhaiya
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:1227:    final isCustomer = message.authorRole == MessageAuthorRole.customer;
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:1232:      MessageType.text || MessageType.system => message.textBody ?? '',
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:1233:      MessageType.priceProposal => '₹${message.proposedPrice ?? 0}',
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:324:              authorRole: VoiceNoteAuthorRole.bhaiya,
packages/lib_core/lib/src/adapters/comms_channel.dart:188:    required MessageAuthorRole authorRole,
packages/lib_core/lib/src/adapters/comms_channel.dart:207:    required MessageAuthorRole authorRole,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:85:    required MessageAuthorRole authorRole,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:120:      'authorRole': authorRole.name,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:122:      'textBody': text,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:124:      'readByUids': <String>[authorUid],
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:153:    required MessageAuthorRole authorRole,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:189:      'authorRole': authorRole.name,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:192:      'voiceNoteDurationSeconds': durationSeconds,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:194:      'readByUids': <String>[authorUid],
packages/lib_core/lib/src/adapters/comms_channel_whatsapp.dart:162:    required MessageAuthorRole authorRole,
packages/lib_core/lib/src/adapters/comms_channel_whatsapp.dart:179:    required MessageAuthorRole authorRole,
packages/lib_core/lib/src/components/chat/chat_bubble.dart:92:  /// from the Project's line items using message.lineItemId.
packages/lib_core/lib/src/components/chat/chat_bubble.dart:108:  bool get _isSystemMessage => message.authorRole == MessageAuthorRole.system;
packages/lib_core/lib/src/components/chat/chat_bubble.dart:136:              message.textBody ?? '',
packages/lib_core/lib/src/components/chat/chat_bubble.dart:239:    switch (message.authorRole) {
packages/lib_core/lib/src/components/chat/chat_bubble.dart:256:          message.textBody ?? '',
packages/lib_core/lib/src/components/chat/chat_bubble.dart:262:          durationSeconds: message.voiceNoteDurationSeconds ?? 0,
packages/lib_core/lib/src/components/chat/chat_bubble.dart:293:          message.textBody ?? '',
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:5://   AC #2: shopkeeper sends type: "price_proposal" with proposedPrice + lineItemId
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:69:    final proposedPrice = message.proposedPrice ?? 0;
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:99:              if (originalPrice != null && originalPrice != proposedPrice) ...[
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:112:                strings.proposalPriceLine(proposedPrice),
packages/lib_core/lib/src/models/line_item.dart:13:    required String lineItemId,
packages/lib_core/lib/src/models/message.dart:18:  /// Plain text written by a customer or operator. `textBody` is set.
packages/lib_core/lib/src/models/message.dart:34:  /// "udhaar opened", "delivery scheduled"). `textBody` is the rendered
packages/lib_core/lib/src/models/message.dart:40:  /// `proposedPrice` and `lineItemId` are set. Customer-side renders
packages/lib_core/lib/src/models/message.dart:79:/// Immutable after create per SAD §6 rules. The `readByUids` array is the
packages/lib_core/lib/src/models/message.dart:85:/// - `textBody` is set for `text` and `system` messages, null otherwise
packages/lib_core/lib/src/models/message.dart:87:/// - `voiceNoteDurationSeconds` is set alongside `voiceNoteId` for UI rendering
packages/lib_core/lib/src/models/message.dart:101:    required MessageAuthorRole authorRole,
packages/lib_core/lib/src/models/message.dart:106:    String? textBody,
packages/lib_core/lib/src/models/message.dart:115:    int? voiceNoteDurationSeconds,
packages/lib_core/lib/src/models/message.dart:126:    int? proposedPrice,
packages/lib_core/lib/src/models/message.dart:129:    /// `Project.lineItems[].lineItemId`.
packages/lib_core/lib/src/models/message.dart:130:    String? lineItemId,
packages/lib_core/lib/src/models/message.dart:134:    @Default(<String>[]) List<String> readByUids,
packages/lib_core/lib/src/models/message.dart:152:      proposedPrice != null &&
packages/lib_core/lib/src/models/message.dart:153:      lineItemId != null;
packages/lib_core/lib/src/models/voice_note.dart:50:/// SAD §5 VoiceNote.authorRole field constraint.
packages/lib_core/lib/src/models/voice_note.dart:76:    required VoiceNoteAuthorRole authorRole,
packages/lib_core/lib/src/models/voice_note.dart:120:  bool get isByBhaiya => authorRole == VoiceNoteAuthorRole.bhaiya;
packages/lib_core/lib/src/repositories/project_repo.dart:660:    String lineItemId,
packages/lib_core/lib/src/repositories/project_repo.dart:661:    int proposedPrice,
packages/lib_core/lib/src/repositories/project_repo.dart:683:        if (item['lineItemId'] == lineItemId) {
packages/lib_core/lib/src/repositories/project_repo.dart:684:          item['finalPrice'] = proposedPrice;
packages/lib_core/lib/src/repositories/project_repo.dart:696:          'lineItemId=$lineItemId not found in project=$projectId',
packages/lib_core/lib/src/repositories/project_repo.dart:708:      'lineItemId=$lineItemId proposedPrice=$proposedPrice',
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:97:          authorRole: MessageAuthorRole.customer,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:115:        expect(doc['authorRole'], equals('customer'));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:117:        expect(doc['textBody'], equals('Bhaiya, polish kab tak ho jayega?'));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:118:        expect(doc['readByUids'], contains(customerUid));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:126:          authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:141:        expect(doc['authorRole'], equals('bhaiya'));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:150:            authorRole: MessageAuthorRole.customer,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:174:            authorRole: MessageAuthorRole.customer,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:203:            authorRole: MessageAuthorRole.customer,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:227:          authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:245:        expect(doc['voiceNoteDurationSeconds'], equals(23));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:246:        expect(doc['authorRole'], equals('bhaiya'));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:255:            authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:275:            authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:294:          authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:303:          authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:326:            authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:363:          'authorRole': 'customer',
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:365:          'textBody': 'first',
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:367:          'readByUids': <String>[customerUid],
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:376:          'authorRole': 'bhaiya',
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:378:          'textBody': 'second',
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:380:          'readByUids': <String>[bhaiyaUid],
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:391:        expect(messages[0].textBody, equals('first'));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:392:        expect(messages[1].textBody, equals('second'));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:393:        expect(messages[0].authorRole, equals(MessageAuthorRole.customer));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:394:        expect(messages[1].authorRole, equals(MessageAuthorRole.bhaiya));
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:427:          'authorRole': 'customer',
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:429:          'textBody': 'first',
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:431:          'readByUids': <String>[customerUid],
packages/lib_core/test/adapters/comms_channel_firestore_test.dart:457:          authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/adapters/comms_channel_whatsapp_test.dart:384:            authorRole: MessageAuthorRole.customer,
packages/lib_core/test/adapters/comms_channel_whatsapp_test.dart:403:            authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/components/chat_bubble_test.dart:10://   6. Text messages render textBody
packages/lib_core/test/components/chat_bubble_test.dart:48:  MessageAuthorRole authorRole = MessageAuthorRole.customer,
packages/lib_core/test/components/chat_bubble_test.dart:49:  String textBody = 'Hello Sunil-bhaiya',
packages/lib_core/test/components/chat_bubble_test.dart:58:    authorRole: authorRole,
packages/lib_core/test/components/chat_bubble_test.dart:61:    textBody: textBody,
packages/lib_core/test/components/chat_bubble_test.dart:67:  MessageAuthorRole authorRole = MessageAuthorRole.bhaiya,
packages/lib_core/test/components/chat_bubble_test.dart:75:    authorRole: authorRole,
packages/lib_core/test/components/chat_bubble_test.dart:79:    voiceNoteDurationSeconds: 15,
packages/lib_core/test/components/chat_bubble_test.dart:90:    authorRole: MessageAuthorRole.system,
packages/lib_core/test/components/chat_bubble_test.dart:93:    textBody: 'Project state changed',
packages/lib_core/test/components/chat_bubble_test.dart:135:        authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/components/chat_bubble_test.dart:136:        textBody: 'Ji, bilkul',
packages/lib_core/test/components/chat_bubble_test.dart:253:        authorRole: MessageAuthorRole.bhaiya,
packages/lib_core/test/components/chat_bubble_test.dart:254:        textBody: 'Ji',
packages/lib_core/test/components/chat_bubble_test.dart:318:        authorRole: MessageAuthorRole.bhaiya,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/customer_app/lib/features/chat/chat_controller.dart apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart packages/lib_core/lib/src/adapters/comms_channel_firestore.dart packages/lib_core/lib/src/components/chat/chat_screen.dart packages/lib_core/lib/src/components/chat/chat_bubble.dart packages/lib_core/lib/src/components/voice_note_player.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 587ms:
diff --git a/apps/customer_app/lib/features/chat/chat_controller.dart b/apps/customer_app/lib/features/chat/chat_controller.dart
index 6039f7f..04e1bb4 100644
--- a/apps/customer_app/lib/features/chat/chat_controller.dart
+++ b/apps/customer_app/lib/features/chat/chat_controller.dart
@@ -297,7 +297,6 @@ class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
 
         final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
         final updatedItems = <Map<String, dynamic>>[];
-        String? skuName;
         var totalAmount = 0;
         var lineItemFound = false;
 
@@ -305,7 +304,6 @@ class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
           final item = Map<String, dynamic>.from(raw as Map);
           if (item['lineItemId'] == targetLineItemId) {
             item['finalPrice'] = proposedPrice;
-            skuName = item['skuName'] as String?;
             lineItemFound = true;
           }
           // Recompute using finalPrice if set, otherwise unitPriceInr.
@@ -334,31 +332,17 @@ class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
           'updatedAt': FieldValue.serverTimestamp(),
         });
 
-        // Send a system message confirming the acceptance (AC #6).
-        // CR #6: use locale-resolved string with INR formatting.
-        final sysMsgRef = firestore
-            .collection('shops')
-            .doc(shopId)
-            .collection('chatThreads')
-            .doc(_projectId)
-            .collection('messages')
-            .doc();
-
-        txn.set(sysMsgRef, {
-          'messageId': sysMsgRef.id,
-          'shopId': shopId,
-          'threadId': _projectId,
-          'projectId': _projectId,
-          'authorUid': user.uid,
-          'authorRole': 'system',
-          'type': 'system',
-          'sentAt': FieldValue.serverTimestamp(),
-          // Hindi source-of-truth for system messages (persisted in Firestore,
-          // not locale-switched at render time).
-          'textBody':
-              '₹${formatInr(proposedPrice)} पर ${skuName ?? ''} पक्का हुआ',
-          'readByUids': <String>[],
-        });
+        // NOTE: the legacy "₹X par <SKU> pakka hua" confirmation system
+        // message used to be written client-side here, attributed to
+        // authorRole='system'. The B6 message-create rule (firestore.rules)
+        // tightens the client trust surface: system messages must be
+        // authored server-side via Cloud Functions (Admin SDK bypasses
+        // rules), not by clients. The proposal bubble itself surfaces the
+        // accepted state to the user via proposalMetadata derived from
+        // the project's lineItems[].finalPrice, so removing the
+        // confirmation bubble does not break UX. A Cloud Function trigger
+        // on project state transitions (negotiating → committed) is
+        // queued for Phase D as the canonical authorship path.
       });
 
       // Surface error to UI if the line item was removed while proposal
diff --git a/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart b/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart
index 90c787f..64c5c09 100644
--- a/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart
+++ b/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart
@@ -20,6 +20,7 @@ import 'package:logging/logging.dart';
 
 import 'package:shopkeeper_app/features/auth/role_gate.dart';
 import 'package:shopkeeper_app/main.dart';
+import 'package:shopkeeper_app/providers.dart';
 
 /// State for the shopkeeper chat screen.
 class ShopkeeperChatState {
@@ -136,6 +137,16 @@ class ShopkeeperChatController
     final current = state.valueOrNull;
     if (current == null) return;
 
+    // Kill-switch guard — block Firestore writes when flagged (PRD I6.7 AC #7).
+    if (ref.read(killSwitchListenerProvider).isFirestoreBlocked) {
+      _log.warning('sendText blocked: Firestore kill-switch active');
+      state = AsyncError(
+        Exception('अभी संदेश नहीं भेजा जा सकता — बाद में कोशिश करें'),
+        StackTrace.current,
+      );
+      return;
+    }
+
     final shopId = ref.read(shopIdProviderProvider).shopId;
     final firestore = FirebaseFirestore.instance;
     final authProvider = ref.read(shopkeeperAuthProviderInstance);
@@ -204,6 +215,16 @@ class ShopkeeperChatController
     final current = state.valueOrNull;
     if (current == null) return;
 
+    // Kill-switch guard — block Firestore writes when flagged (PRD I6.7 AC #7).
+    if (ref.read(killSwitchListenerProvider).isFirestoreBlocked) {
+      _log.warning('sendPriceProposal blocked: Firestore kill-switch active');
+      state = AsyncError(
+        Exception('अभी price proposal नहीं भेजा जा सकता — बाद में कोशिश करें'),
+        StackTrace.current,
+      );
+      return;
+    }
+
     final shopId = ref.read(shopIdProviderProvider).shopId;
     final firestore = FirebaseFirestore.instance;
     final authProvider = ref.read(shopkeeperAuthProviderInstance);
diff --git a/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart b/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
index ba76e4d..7932ad0 100644
--- a/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
+++ b/apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
@@ -22,6 +22,7 @@ import 'package:shopkeeper_app/features/chat/shopkeeper_chat_controller.dart';
 import 'package:shopkeeper_app/features/orders/project_detail_screen.dart';
 import 'package:shopkeeper_app/features/voice/voice_recorder_widget.dart';
 import 'package:shopkeeper_app/main.dart';
+import 'package:shopkeeper_app/providers.dart';
 
 /// Shopkeeper-side chat screen.
 class ShopkeeperChatScreen extends ConsumerWidget {
@@ -210,12 +211,32 @@ class _ProposePriceBar extends ConsumerWidget {
 
           final voiceNoteId = 'vn_${DateTime.now().millisecondsSinceEpoch}';
 
+          // Check kill switch before any upload or Firestore write.
+          // Mirrors PRD I6.7 AC #7 — writes blocked within <5 s of flag flip.
+          final killSwitch = ref.read(killSwitchListenerProvider);
+          if (killSwitch.isCloudinaryBlocked || killSwitch.isFirestoreBlocked) {
+            if (context.mounted) {
+              ScaffoldMessenger.of(context).showSnackBar(
+                const SnackBar(
+                  content: Text('अभी upload नहीं हो रहा — बाद में कोशिश करें'),
+                  duration: Duration(seconds: 4),
+                ),
+              );
+            }
+            return;
+          }
+
           try {
             // Step 1: Upload audio via shared MediaStore provider.
+            // Use uploadChatVoiceNote (chat_voice_notes/ path) rather than
+            // uploadVoiceNote (voice_notes/ path) so Storage rules can apply
+            // tighter read access — requiring a verified shop customer doc
+            // rather than any anonymous visitor who knows the shopId.
             final mediaStore = ref.read(mediaStoreProvider);
-            await mediaStore.uploadVoiceNote(
+            await mediaStore.uploadChatVoiceNote(
               bytes: result.bytes,
               shopId: shopId,
+              projectId: projectId,
               voiceNoteId: voiceNoteId,
             );
 
@@ -232,7 +253,10 @@ class _ProposePriceBar extends ConsumerWidget {
                   ? VoiceNoteAuthorRole.bhaiya
                   : VoiceNoteAuthorRole.beta,
               durationSeconds: result.durationSeconds,
-              audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
+              // Codex r7 finding #2: project-scoped path so Storage rules
+              // can tie reads to the owning chat thread's customerUid.
+              audioStorageRef:
+                  'shops/$shopId/chat_voice_notes/$projectId/$voiceNoteId.m4a',
               audioSizeBytes: result.bytes.length,
               attachmentType: VoiceNoteAttachment.project,
               attachmentRefId: projectId,
@@ -241,18 +265,30 @@ class _ProposePriceBar extends ConsumerWidget {
 
             // Step 3: Create chat Message with type voiceNote.
             // B1.7 AC #4: message doc in chat thread.
-            await FirebaseFirestore.instance
+            //
+            // Pre-allocate the doc ID so messageId == doc.id matches the
+            // firestore.rules constraint: `request.resource.data.messageId == messageId`.
+            // Using .add() would create a random ID the rules layer never sees;
+            // .doc() + .set() pins the field-id ↔ path-id contract.
+            final msgRef = FirebaseFirestore.instance
                 .collection('shops')
                 .doc(shopId)
                 .collection('chatThreads')
                 .doc(projectId)
                 .collection('messages')
-                .add(<String, dynamic>{
+                .doc();
+            await msgRef.set(<String, dynamic>{
+              'messageId': msgRef.id,
+              'shopId': shopId,
+              'threadId': projectId,
+              'projectId': projectId,
               'type': 'voice_note',
               'voiceNoteId': voiceNoteId,
+              'voiceNoteDurationSeconds': result.durationSeconds,
               'authorUid': op.uid,
-              'authorRole': 'bhaiya',
+              'authorRole': op.isBhaiya ? 'bhaiya' : op.role.name,
               'sentAt': FieldValue.serverTimestamp(),
+              'readByUids': <String>[],
             });
 
             // Phase 7b (post-deploy of updateMessagePreview CF): the
diff --git a/packages/lib_core/lib/src/components/chat/chat_bubble.dart b/packages/lib_core/lib/src/components/chat/chat_bubble.dart
index 0fef6e8..0597169 100644
--- a/packages/lib_core/lib/src/components/chat/chat_bubble.dart
+++ b/packages/lib_core/lib/src/components/chat/chat_bubble.dart
@@ -53,6 +53,7 @@ class ChatBubble extends StatelessWidget {
     this.deliveryStatus = MessageDeliveryStatus.delivered,
     this.onVoiceNotePlayPause,
     this.voiceNoteProgress,
+    this.isVoiceNotePlaying = false,
     this.imageUrl,
     // C3.3 price proposal fields
     this.proposalSkuName,
@@ -79,6 +80,9 @@ class ChatBubble extends StatelessWidget {
   /// Current voice note playback progress [0.0, 1.0], if applicable.
   final double? voiceNoteProgress;
 
+  /// Whether this voice note is currently playing.
+  final bool isVoiceNotePlaying;
+
   /// Image URL loader — called to resolve image URLs for image messages.
   final String? imageUrl;
 
@@ -258,6 +262,7 @@ class ChatBubble extends StatelessWidget {
           durationSeconds: message.voiceNoteDurationSeconds ?? 0,
           onPlayPause: onVoiceNotePlayPause,
           progress: voiceNoteProgress,
+          isPlaying: isVoiceNotePlaying,
         );
 
       case MessageType.image:
diff --git a/packages/lib_core/lib/src/components/chat/chat_screen.dart b/packages/lib_core/lib/src/components/chat/chat_screen.dart
index 0580eff..7ff0b66 100644
--- a/packages/lib_core/lib/src/components/chat/chat_screen.dart
+++ b/packages/lib_core/lib/src/components/chat/chat_screen.dart
@@ -61,6 +61,11 @@ class ChatScreen extends StatefulWidget {
     // C3.3 negotiation support
     this.onAcceptProposal,
     this.proposalMetadata = const {},
+    // P2.6 voice playback support
+    this.onVoiceNotePlayPause,
+    this.activeVoiceNoteId,
+    this.activeVoiceNoteProgress = 0.0,
+    this.isActiveVoiceNotePlaying = false,
   });
 
   /// Thread title — e.g., "सुनील भैया का कमरा — आपका ऑर्डर #A3F".
@@ -98,6 +103,18 @@ class ChatScreen extends StatefulWidget {
   /// Each entry contains { 'skuName', 'originalPrice', 'isAccepted' }.
   final Map<String, ProposalDisplayMetadata> proposalMetadata;
 
+  /// Called when a voice note bubble is played or paused.
+  final void Function(Message message, bool shouldPlay)? onVoiceNotePlayPause;
+
+  /// The voice note ID currently controlled by the consuming app.
+  final String? activeVoiceNoteId;
+
+  /// Progress for [activeVoiceNoteId] in [0.0, 1.0].
+  final double activeVoiceNoteProgress;
+
+  /// Whether [activeVoiceNoteId] is actively playing.
+  final bool isActiveVoiceNotePlaying;
+
   @override
   State<ChatScreen> createState() => _ChatScreenState();
 }
@@ -252,6 +269,8 @@ class _ChatScreenState extends State<ChatScreen> {
 
         // C3.3: resolve proposal metadata if this is a price_proposal message.
         final proposalMeta = widget.proposalMetadata[message.messageId];
+        final isActiveVoiceNote = message.voiceNoteId != null &&
+            message.voiceNoteId == widget.activeVoiceNoteId;
 
         return ChatBubble(
           message: message,
@@ -266,6 +285,15 @@ class _ChatScreenState extends State<ChatScreen> {
                   widget.onAcceptProposal != null
               ? () => widget.onAcceptProposal!(message.messageId)
               : null,
+          voiceNoteProgress:
+              isActiveVoiceNote ? widget.activeVoiceNoteProgress : null,
+          isVoiceNotePlaying:
+              isActiveVoiceNote && widget.isActiveVoiceNotePlaying,
+          onVoiceNotePlayPause:
+              message.hasVoiceNote && widget.onVoiceNotePlayPause != null
+                  ? (shouldPlay) =>
+                      widget.onVoiceNotePlayPause!(message, shouldPlay)
+                  : null,
         );
       },
     );
diff --git a/packages/lib_core/lib/src/components/voice_note_player.dart b/packages/lib_core/lib/src/components/voice_note_player.dart
index 1e0688b..9c9f298 100644
--- a/packages/lib_core/lib/src/components/voice_note_player.dart
+++ b/packages/lib_core/lib/src/components/voice_note_player.dart
@@ -38,12 +38,16 @@ class VoiceNotePlayerWidget extends StatefulWidget {
   /// to the right are muted. When null, all bars use the accent color.
   final double? progress;
 
+  /// Optional controlled playing state from the consuming app.
+  final bool? isPlaying;
+
   const VoiceNotePlayerWidget({
     super.key,
     required this.durationSeconds,
     this.isOnPrimary = false,
     this.onPlayPause,
     this.progress,
+    this.isPlaying,
   });
 
   @override
@@ -54,8 +58,11 @@ class _VoiceNotePlayerWidgetState extends State<VoiceNotePlayerWidget> {
   bool _playing = false;
 
   void _toggle() {
-    setState(() => _playing = !_playing);
-    widget.onPlayPause?.call(_playing);
+    final next = !(widget.isPlaying ?? _playing);
+    if (widget.isPlaying == null) {
+      setState(() => _playing = next);
+    }
+    widget.onPlayPause?.call(next);
   }
 
   @override
@@ -74,6 +81,7 @@ class _VoiceNotePlayerWidgetState extends State<VoiceNotePlayerWidget> {
     // Pseudo-random waveform bar heights (static aesthetic pattern)
     const barHeights = [8, 14, 18, 22, 16, 12, 20, 14, 18, 10, 16, 22, 12, 8];
     const barCount = 14;
+    final playing = widget.isPlaying ?? _playing;
 
     return Row(
       mainAxisSize: MainAxisSize.min,
@@ -89,7 +97,7 @@ class _VoiceNotePlayerWidgetState extends State<VoiceNotePlayerWidget> {
               width: buttonSize,
               height: buttonSize,
               child: Icon(
-                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
+                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                 color: theme.shopPrimaryDeep,
                 size: iconSize,
               ),
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/chat/chat_controller.dart | Select-Object -First 260 | ForEach-Object {"{0,4}: {1}" -f ($global:j=$global:j+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 571ms:
   1: // =============================================================================
   2: // ChatController â€” Riverpod controller for the customer-side chat.
   3: //
   4: // Responsibilities:
   5: //   1. Ensure ChatThread document exists for the project (create if missing)
   6: //   2. Listen to real-time Firestore message stream (P2.4 AC #8)
   7: //   3. Send text messages with optimistic UI (P2.5 AC #2, #3)
   8: //   4. Paginate older messages â€” limit(20), infinite scroll (P2.4 AC #4)
   9: //
  10: // Per Standing Rule 11:
  11: //   - ChatThread writes via ChatThreadParticipantPatch ONLY
  12: //   - Message documents are written directly (immutable after create per SAD Â§6)
  13: //
  14: // Per P2.5 AC #4:
  15: //   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
  16: //   - These are system-owned fields â€” in v1 the Cloud Function handles them.
  17: //     The controller writes the Message only; the Cloud Function triggers
  18: //     on new messages to update the Project and ChatThread system fields.
  19: // =============================================================================
  20: 
  21: import 'dart:async';
  22: 
  23: import 'package:cloud_firestore/cloud_firestore.dart';
  24: import 'package:customer_app/features/project/draft_controller.dart';
  25: import 'package:customer_app/main.dart';
  26: import 'package:flutter_riverpod/flutter_riverpod.dart';
  27: import 'package:lib_core/lib_core.dart';
  28: import 'package:logging/logging.dart';
  29: 
  30: /// State for the chat screen.
  31: class ChatState {
  32:   const ChatState({
  33:     required this.messages,
  34:     required this.pendingMessageIds,
  35:     required this.thread,
  36:     this.isLoadingOlder = false,
  37:     this.hasOlderMessages = true,
  38:   });
  39: 
  40:   /// All messages currently visible, ordered oldest-to-newest.
  41:   final List<Message> messages;
  42: 
  43:   /// Message IDs that are pending Firestore confirmation (optimistic UI).
  44:   final Set<String> pendingMessageIds;
  45: 
  46:   /// The ChatThread document, or null if not yet created.
  47:   final ChatThread? thread;
  48: 
  49:   /// True while fetching older messages for pagination.
  50:   final bool isLoadingOlder;
  51: 
  52:   /// False once we've loaded all messages (no more pagination).
  53:   final bool hasOlderMessages;
  54: 
  55:   ChatState copyWith({
  56:     List<Message>? messages,
  57:     Set<String>? pendingMessageIds,
  58:     ChatThread? thread,
  59:     bool? isLoadingOlder,
  60:     bool? hasOlderMessages,
  61:   }) {
  62:     return ChatState(
  63:       messages: messages ?? this.messages,
  64:       pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
  65:       thread: thread ?? this.thread,
  66:       isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
  67:       hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
  68:     );
  69:   }
  70: }
  71: 
  72: /// Family provider â€” one controller per projectId.
  73: final chatControllerProvider =
  74:     AsyncNotifierProvider.autoDispose.family<ChatController, ChatState, String>(
  75:   ChatController.new,
  76: );
  77: 
  78: class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
  79:   static final Logger _log = Logger('ChatController');
  80:   StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;
  81: 
  82:   /// CR #2: lock to prevent double-tap on Accept button.
  83:   bool _acceptingProposal = false;
  84: 
  85:   String get _projectId => arg;
  86: 
  87:   @override
  88:   Future<ChatState> build(String arg) async {
  89:     ref.onDispose(() {
  90:       _messagesSub?.cancel();
  91:     });
  92: 
  93:     final shopId = ref.read(shopIdProviderProvider).shopId;
  94:     final firestore = FirebaseFirestore.instance;
  95:     final authProvider = ref.read(authProviderInstanceProvider);
  96:     final user = authProvider.currentUser;
  97: 
  98:     if (user == null) {
  99:       return const ChatState(
 100:         messages: [],
 101:         pendingMessageIds: {},
 102:         thread: null,
 103:       );
 104:     }
 105: 
 106:     // Ensure ChatThread exists (create if missing).
 107:     final threadRef = firestore
 108:         .collection('shops')
 109:         .doc(shopId)
 110:         .collection('chatThreads')
 111:         .doc(_projectId);
 112: 
 113:     final threadSnap = await threadRef.get();
 114:     ChatThread? thread;
 115: 
 116:     if (threadSnap.exists) {
 117:       thread = ChatThread.fromJson(<String, dynamic>{
 118:         ...threadSnap.data()!,
 119:         'threadId': _projectId,
 120:       });
 121:     } else {
 122:       // Create the chat thread document.
 123:       final threadData = <String, dynamic>{
 124:         'threadId': _projectId,
 125:         'shopId': shopId,
 126:         'projectId': _projectId,
 127:         'customerUid': user.uid,
 128:         'customerDisplayName': user.displayName ?? '',
 129:         'participantUids': [user.uid],
 130:         'createdAt': FieldValue.serverTimestamp(),
 131:         'unreadCountForCustomer': 0,
 132:         'unreadCountForShopkeeper': 0,
 133:       };
 134:       await threadRef.set(threadData);
 135:       thread = ChatThread(
 136:         threadId: _projectId,
 137:         shopId: shopId,
 138:         projectId: _projectId,
 139:         customerUid: user.uid,
 140:         customerDisplayName: user.displayName ?? '',
 141:         participantUids: [user.uid],
 142:         createdAt: DateTime.now(),
 143:       );
 144:     }
 145: 
 146:     // Reset customer unread count on open.
 147:     final chatThreadRepo = ChatThreadRepo(
 148:       firestore: firestore,
 149:       shopIdProvider: ShopIdProvider(shopId),
 150:     );
 151:     await chatThreadRepo.applyParticipantPatch(
 152:       _projectId,
 153:       const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
 154:     );
 155: 
 156:     // Start listening to messages in real-time.
 157:     _startMessageListener(firestore, shopId);
 158: 
 159:     // Fetch initial batch of messages.
 160:     final initialMessages = await _fetchMessages(firestore, shopId);
 161: 
 162:     return ChatState(
 163:       messages: initialMessages,
 164:       pendingMessageIds: const {},
 165:       thread: thread,
 166:       hasOlderMessages: initialMessages.length >= 20,
 167:     );
 168:   }
 169: 
 170:   /// Send a text message with optimistic UI.
 171:   Future<void> sendText(String text) async {
 172:     final current = state.valueOrNull;
 173:     if (current == null) return;
 174: 
 175:     final authProvider = ref.read(authProviderInstanceProvider);
 176:     final user = authProvider.currentUser;
 177:     if (user == null) return;
 178: 
 179:     final shopId = ref.read(shopIdProviderProvider).shopId;
 180:     final firestore = FirebaseFirestore.instance;
 181: 
 182:     final messageId = firestore.collection('_').doc().id;
 183:     final now = DateTime.now();
 184: 
 185:     // Optimistic message â€” appears immediately with pending status.
 186:     final optimisticMessage = Message(
 187:       messageId: messageId,
 188:       shopId: shopId,
 189:       threadId: _projectId,
 190:       projectId: _projectId,
 191:       authorUid: user.uid,
 192:       authorRole: MessageAuthorRole.customer,
 193:       type: MessageType.text,
 194:       sentAt: now,
 195:       textBody: text,
 196:     );
 197: 
 198:     // Update state optimistically.
 199:     state = AsyncData(current.copyWith(
 200:       messages: [...current.messages, optimisticMessage],
 201:       pendingMessageIds: {...current.pendingMessageIds, messageId},
 202:     ));
 203: 
 204:     // Write to Firestore.
 205:     try {
 206:       await firestore
 207:           .collection('shops')
 208:           .doc(shopId)
 209:           .collection('chatThreads')
 210:           .doc(_projectId)
 211:           .collection('messages')
 212:           .doc(messageId)
 213:           .set({
 214:         'messageId': messageId,
 215:         'shopId': shopId,
 216:         'threadId': _projectId,
 217:         'projectId': _projectId,
 218:         'authorUid': user.uid,
 219:         'authorRole': 'customer',
 220:         'type': 'text',
 221:         'sentAt': FieldValue.serverTimestamp(),
 222:         'textBody': text,
 223:         'readByUids': <String>[],
 224:       });
 225: 
 226:       // Mark as delivered â€” remove from pending.
 227:       final updated = state.valueOrNull;
 228:       if (updated != null) {
 229:         final newPending = Set<String>.from(updated.pendingMessageIds)
 230:           ..remove(messageId);
 231:         state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
 232:       }
 233:     } catch (_) {
 234:       // On failure, the optimistic message stays with pending status.
 235:       // The real-time listener will eventually reconcile if the write
 236:       // succeeds on retry. For now, the clock icon remains visible.
 237:     }
 238:   }
 239: 
 240:   /// C3.3: Accept a price proposal.
 241:   ///
 242:   /// 1. Reads the proposal message to get proposedPrice + lineItemId
 243:   /// 2. Updates the target LineItem's finalPrice in the Project document
 244:   /// 3. Recomputes totalAmount atomically
 245:   /// 4. Sends a system message confirming acceptance
 246:   ///
 247:   /// The write to lineItems + totalAmount is a direct Firestore update
 248:   /// (same pattern as DraftController._updateDraftLineItems) â€” security rules
 249:   /// allow customer writes to these fields when state in ['draft', 'negotiating'].
 250:   ///
 251:   /// CR #1: wrapped in try/catch for error handling.
 252:   /// CR #2: double-tap guard via _acceptingProposal lock.
 253:   /// CR #6: system message uses AppStrings (locale-resolved) + INR formatting.
 254:   /// CR #8: invalidates draftControllerProvider after success.
 255:   /// CR #9: aborts if target lineItemId not found in project.
 256:   Future<void> acceptPriceProposal(String messageId) async {
 257:     // CR #2: prevent double-tap.
 258:     if (_acceptingProposal) return;
 259:     _acceptingProposal = true;
 260: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- storage.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 458ms:
diff --git a/storage.rules b/storage.rules
index 105b731..1ac4d76 100644
--- a/storage.rules
+++ b/storage.rules
@@ -14,9 +14,14 @@ service firebase.storage {
       return request.auth != null;
     }
 
+    // Phase 5B defensive fix: use Map.get() not dot-access. Dot-access on a
+    // missing claim THROWS in Storage rules (same class as the Firestore fix
+    // applied to callerShopId() in firestore.rules). Operators always carry
+    // the shopId claim; customers (anonymous / phone-OTP) genuinely lack it.
+    // get() returns null safely for customer tokens.
     function isShopMember(shopId) {
       return isSignedIn()
-        && request.auth.token.shopId == shopId;
+        && request.auth.token.get('shopId', null) == shopId;
     }
 
     function isShopOperator(shopId) {
@@ -27,6 +32,13 @@ service firebase.storage {
             || request.auth.token.role == 'munshi');
     }
 
+    // isBhaiyaOf mirrors the Firestore helper. Branding uploads (logo, face
+    // photo) are bhaiya-only — they represent the shop's public identity and
+    // must not be overwritten by beta or munshi.
+    function isBhaiyaOf(shopId) {
+      return isShopOperator(shopId) && request.auth.token.role == 'bhaiya';
+    }
+
     function isReasonableSize() {
       return request.resource.size < 10 * 1024 * 1024; // 10 MB
     }
@@ -55,8 +67,32 @@ service firebase.storage {
     // Path: /shops/{shopId}/voice_notes/{noteId}.aac
 
     match /shops/{shopId}/voice_notes/{noteId} {
-      allow read: if isShopMember(shopId);
+      // Read policy — three branches, no overlap:
+      //
+      // 1. Shop operators (shopId claim == shopId): direct allow.
+      // 2. Anonymous customers (no claim, anon provider): allowed when the shop
+      //    exists — validates shopId before serving the greeting/presence audio
+      //    to a first-visit browser. Anon users have no persistent identity so
+      //    cross-shop guessing buys them nothing replayable.
+      // 3. Phone-verified customers (no claim, phone provider): allowed when a
+      //    /customers/{uid} doc exists in this shop — proves they completed OTP
+      //    onboarding HERE, not at another shop. Chat voice notes are only
+      //    reachable after the customer has their project/thread in this shop.
+      //
+      // Google-signed callers without a shopId claim remain denied — they should
+      // be operators; if they have no claim they are unauthorized per auth flow.
+      allow read: if isSignedIn()
+                  && (request.auth.token.get('shopId', null) == shopId
+                      || (request.auth.token.get('shopId', null) == null
+                          && request.auth.token.firebase.sign_in_provider == 'anonymous'
+                          && firestore.exists(/databases/(default)/documents/shops/$(shopId)))
+                      || (request.auth.token.get('shopId', null) == null
+                          && request.auth.token.firebase.sign_in_provider == 'phone'
+                          && firestore.exists(/databases/(default)/documents/shops/$(shopId)/customers/$(request.auth.uid))));
+      // munshi may not upload or replace voice notes — greeting management
+      // is bhaiya-only (B1.8 AC #5). beta is allowed for operational notes.
       allow write: if isShopOperator(shopId)
+                   && request.auth.token.role != 'munshi'
                    && isReasonableSize()
                    && isAudio()
                    && shopIsWritable(shopId);
@@ -67,12 +103,65 @@ service firebase.storage {
 
     match /shops/{shopId}/branding/{filename} {
       allow read: if true; // public — used by marketing site at build time
+      // Branding writes are bhaiya-only — logo, face photo, hero image
+      // represent the shop's public identity and must not be overwritten by
+      // beta or munshi operators.
+      allow write: if isBhaiyaOf(shopId)
+                   && isReasonableSize()
+                   && isImage()
+                   && shopIsWritable(shopId);
+    }
+
+    // ---------- Catalog images (interim Firebase Storage path — F006 fix) ----------
+    // Per ADR-006, catalog images ultimately go to Cloudinary. Until the
+    // generateCloudinarySignature Cloud Function deploys, images are stored
+    // in Firebase Storage at this path and served via download URL.
+    // Write: bhaiya or beta (not munshi — catalog management is content work).
+    // Read: public — catalog images are CDN-served to the customer app.
+
+    match /shops/{shopId}/catalog/{filename} {
+      allow read: if true; // public catalog delivery
       allow write: if isShopOperator(shopId)
+                   && request.auth.token.role != 'munshi'
                    && isReasonableSize()
                    && isImage()
                    && shopIsWritable(shopId);
     }
 
-    // Catalog images go to Cloudinary, NOT Firebase Storage — see ADR-006
+    // ---------- Chat voice notes (private — project thread audio) ----------
+    // Path: /shops/{shopId}/chat_voice_notes/{projectId}/{noteId}.m4a
+    //
+    // Project-scoped (Codex r7 finding #2 fix). Earlier path was
+    // `/chat_voice_notes/{noteId}.m4a`, which let any phone-OTP'd customer
+    // of shop X read ANY chat voice note in shop X if they could guess the
+    // auto-generated noteId. Encoding the projectId in the path lets the
+    // rule resolve the owning chat thread and tie reads to its
+    // `customerUid`.
+    //
+    // Read:
+    //   - Shop operators (bhaiya/beta/munshi): can always read for chat support.
+    //   - Customer = thread owner: the caller's auth.uid must equal
+    //     /shops/{shopId}/chatThreads/{projectId}.customerUid. This covers
+    //     both anonymous draft-chat customers (no shopId claim) and
+    //     phone-verified customers (no shopId claim either — only operators
+    //     hold the claim).
+    //
+    // Write: bhaiya/beta only (not munshi per voice note authoring rules).
+
+    match /shops/{shopId}/chat_voice_notes/{projectId}/{noteId} {
+      allow read: if isSignedIn()
+                  && (isShopOperator(shopId)
+                      || (
+                        firestore.exists(/databases/(default)/documents/shops/$(shopId)/chatThreads/$(projectId))
+                        && firestore.get(/databases/(default)/documents/shops/$(shopId)/chatThreads/$(projectId)).data.customerUid == request.auth.uid
+                      ));
+      allow write: if isShopOperator(shopId)
+                   && request.auth.token.get('role', null) != 'munshi'
+                   && isReasonableSize()
+                   && isAudio()
+                   && shopIsWritable(shopId);
+    }
+
+    // NOTE: Catalog images temporarily also use Firebase Storage (see F006 fix above).
   }
 }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/chat/voice_playback_controller.dart | ForEach-Object {"{0,4}: {1}" -f ($global:k=$global:k+1), $_}; git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/customer_app/lib/features/chat/voice_playback_controller.dart apps/customer_app/lib/features/chat/customer_chat_screen.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 521ms:
   1: // =============================================================================
   2: // VoicePlaybackController â€” P2.6: voice note playback in chat.
   3: //
   4: // AC #1: messages with type voiceNote render as audio player (ChatBubble)
   5: // AC #2: player shows play/pause, waveform, duration, position, sender label
   6: // AC #4: only one plays at a time (auto-pause previous)
   7: // AC #5: cached locally after first play (just_audio default cache)
   8: //
   9: // Uses just_audio for actual platform audio playback with Firebase Storage
  10: // download URLs. Provides progress stream for waveform display.
  11: // =============================================================================
  12: 
  13: import 'dart:async';
  14: 
  15: import 'package:firebase_storage/firebase_storage.dart';
  16: import 'package:flutter_riverpod/flutter_riverpod.dart';
  17: 
  18: import 'package:just_audio/just_audio.dart';
  19: 
  20: /// State for a single voice note playback.
  21: class VoicePlaybackState {
  22:   const VoicePlaybackState({
  23:     this.activeVoiceNoteId,
  24:     this.isPlaying = false,
  25:     this.progress = 0.0,
  26:     this.durationSeconds = 0,
  27:   });
  28: 
  29:   /// Currently active voice note ID (null if nothing is playing).
  30:   final String? activeVoiceNoteId;
  31:   final bool isPlaying;
  32: 
  33:   /// Playback progress [0.0, 1.0].
  34:   final double progress;
  35:   final int durationSeconds;
  36: }
  37: 
  38: /// P2.6 â€” Voice playback controller.
  39: ///
  40: /// Ensures only one voice note plays at a time (AC #4).
  41: /// Tracks progress for the waveform display (AC #2).
  42: final voicePlaybackProvider =
  43:     StateNotifierProvider<VoicePlaybackNotifier, VoicePlaybackState>((ref) {
  44:   return VoicePlaybackNotifier();
  45: });
  46: 
  47: class VoicePlaybackNotifier extends StateNotifier<VoicePlaybackState> {
  48:   VoicePlaybackNotifier() : super(const VoicePlaybackState());
  49: 
  50:   bool _disposed = false;
  51:   AudioPlayer? _player;
  52:   StreamSubscription<Duration>? _positionSub;
  53:   StreamSubscription<PlayerState>? _playerStateSub;
  54: 
  55:   /// Start or resume playback for a voice note.
  56:   /// AC #4: auto-pauses any currently playing note.
  57:   ///
  58:   /// [audioStorageRef] is the Firebase Storage path (e.g.,
  59:   /// "shops/{shopId}/voice_notes/{noteId}.aac").
  60:   Future<void> play({
  61:     required String voiceNoteId,
  62:     required int durationSeconds,
  63:     required String audioStorageRef,
  64:   }) async {
  65:     // If a different note is playing, stop it first (AC #4).
  66:     if (state.activeVoiceNoteId != null &&
  67:         state.activeVoiceNoteId != voiceNoteId) {
  68:       await stop();
  69:     }
  70: 
  71:     // If same note is paused, resume.
  72:     if (state.activeVoiceNoteId == voiceNoteId && !state.isPlaying) {
  73:       state = VoicePlaybackState(
  74:         activeVoiceNoteId: voiceNoteId,
  75:         isPlaying: true,
  76:         progress: state.progress,
  77:         durationSeconds: durationSeconds,
  78:       );
  79:       await _player?.play();
  80:       return;
  81:     }
  82: 
  83:     // New note â€” create player and start fresh.
  84:     _player ??= AudioPlayer();
  85: 
  86:     state = VoicePlaybackState(
  87:       activeVoiceNoteId: voiceNoteId,
  88:       isPlaying: true,
  89:       progress: 0.0,
  90:       durationSeconds: durationSeconds,
  91:     );
  92: 
  93:     try {
  94:       // Fetch download URL from Firebase Storage.
  95:       final ref = FirebaseStorage.instance.ref(audioStorageRef);
  96:       final url = await ref.getDownloadURL();
  97: 
  98:       // Re-check that this request is still the active one after the async
  99:       // gap. The user may have tapped another note or pressed pause while
 100:       // getDownloadURL() was in-flight; if so, state.activeVoiceNoteId has
 101:       // changed and starting playback now would overwrite the current selection.
 102:       if (_disposed || state.activeVoiceNoteId != voiceNoteId || !state.isPlaying) {
 103:         return;
 104:       }
 105: 
 106:       // Set source â€” just_audio caches internally (AC #5).
 107:       await _player!.setUrl(url);
 108: 
 109:       // Re-check again after setUrl() â€” another async gap.
 110:       if (_disposed || state.activeVoiceNoteId != voiceNoteId || !state.isPlaying) {
 111:         return;
 112:       }
 113: 
 114:       // Listen to position for progress updates.
 115:       _positionSub?.cancel();
 116:       _positionSub = _player!.positionStream.listen((position) {
 117:         final totalMs = _player!.duration?.inMilliseconds ?? 1;
 118:         if (totalMs > 0) {
 119:           final progress = (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
 120:           if (!_disposed) {
 121:             state = VoicePlaybackState(
 122:               activeVoiceNoteId: voiceNoteId,
 123:               isPlaying: state.isPlaying,
 124:               progress: progress,
 125:               durationSeconds: durationSeconds,
 126:             );
 127:           }
 128:         }
 129:       });
 130: 
 131:       // Listen for completion.
 132:       _playerStateSub?.cancel();
 133:       _playerStateSub = _player!.playerStateStream.listen((playerState) {
 134:         if (playerState.processingState == ProcessingState.completed) {
 135:           if (!_disposed) {
 136:             stop();
 137:           }
 138:         }
 139:       });
 140: 
 141:       await _player!.play();
 142:     } catch (e) {
 143:       // On error (network, storage, etc.), reset to idle.
 144:       if (!_disposed) {
 145:         state = const VoicePlaybackState();
 146:       }
 147:     }
 148:   }
 149: 
 150:   /// Pause the current playback.
 151:   void pause() {
 152:     if (state.isPlaying) {
 153:       _player?.pause();
 154:       state = VoicePlaybackState(
 155:         activeVoiceNoteId: state.activeVoiceNoteId,
 156:         isPlaying: false,
 157:         progress: state.progress,
 158:         durationSeconds: state.durationSeconds,
 159:       );
 160:     }
 161:   }
 162: 
 163:   /// Stop and reset playback.
 164:   Future<void> stop() async {
 165:     _positionSub?.cancel();
 166:     _playerStateSub?.cancel();
 167:     await _player?.stop();
 168:     if (!_disposed) {
 169:       state = const VoicePlaybackState();
 170:     }
 171:   }
 172: 
 173:   @override
 174:   void dispose() {
 175:     _disposed = true;
 176:     _positionSub?.cancel();
 177:     _playerStateSub?.cancel();
 178:     _player?.dispose();
 179:     super.dispose();
 180:   }
 181: }
diff --git a/apps/customer_app/lib/features/chat/customer_chat_screen.dart b/apps/customer_app/lib/features/chat/customer_chat_screen.dart
index 6d04cd2..c570f1f 100644
--- a/apps/customer_app/lib/features/chat/customer_chat_screen.dart
+++ b/apps/customer_app/lib/features/chat/customer_chat_screen.dart
@@ -12,8 +12,11 @@
 // Per Standing Rule 11: this screen ONLY imports customer-safe patches.
 // =============================================================================
 
+import 'dart:async';
+
 import 'package:customer_app/features/chat/chat_controller.dart';
 import 'package:customer_app/features/chat/read_tracking_controller.dart';
+import 'package:customer_app/features/chat/voice_playback_controller.dart';
 import 'package:customer_app/features/project/draft_controller.dart';
 import 'package:customer_app/main.dart';
 import 'package:flutter/material.dart';
@@ -121,6 +124,8 @@ class _CustomerChatScreenState extends ConsumerState<CustomerChatScreen> {
         // C3.3: Build proposal metadata from draft line items.
         final draftState = ref.watch(draftControllerProvider).valueOrNull;
         final proposalMetadata = <String, ProposalDisplayMetadata>{};
+        final voicePlayback = ref.watch(voicePlaybackProvider);
+        final shopId = ref.read(shopIdProviderProvider).shopId;
 
         for (final msg in chatState.messages) {
           if (msg.isPriceProposal) {
@@ -161,6 +166,27 @@ class _CustomerChatScreenState extends ConsumerState<CustomerChatScreen> {
                 .acceptPriceProposal(messageId);
           },
           proposalMetadata: proposalMetadata,
+          activeVoiceNoteId: voicePlayback.activeVoiceNoteId,
+          activeVoiceNoteProgress: voicePlayback.progress,
+          isActiveVoiceNotePlaying: voicePlayback.isPlaying,
+          onVoiceNotePlayPause: (message, shouldPlay) {
+            final voiceNoteId = message.voiceNoteId;
+            if (voiceNoteId == null || voiceNoteId.isEmpty) return;
+
+            final playback = ref.read(voicePlaybackProvider.notifier);
+            if (shouldPlay) {
+              unawaited(playback.play(
+                voiceNoteId: voiceNoteId,
+                durationSeconds: message.voiceNoteDurationSeconds ?? 0,
+                // Codex r7 finding #2: project-scoped path matches the
+                // shopkeeper upload site + the tightened Storage rule.
+                audioStorageRef:
+                    'shops/$shopId/chat_voice_notes/${widget.projectId}/$voiceNoteId.m4a',
+              ));
+            } else {
+              playback.pause();
+            }
+          },
         );
       },
     );
diff --git a/apps/customer_app/lib/features/chat/voice_playback_controller.dart b/apps/customer_app/lib/features/chat/voice_playback_controller.dart
index 1396aa1..e5495d2 100644
--- a/apps/customer_app/lib/features/chat/voice_playback_controller.dart
+++ b/apps/customer_app/lib/features/chat/voice_playback_controller.dart
@@ -95,9 +95,22 @@ class VoicePlaybackNotifier extends StateNotifier<VoicePlaybackState> {
       final ref = FirebaseStorage.instance.ref(audioStorageRef);
       final url = await ref.getDownloadURL();
 
+      // Re-check that this request is still the active one after the async
+      // gap. The user may have tapped another note or pressed pause while
+      // getDownloadURL() was in-flight; if so, state.activeVoiceNoteId has
+      // changed and starting playback now would overwrite the current selection.
+      if (_disposed || state.activeVoiceNoteId != voiceNoteId || !state.isPlaying) {
+        return;
+      }
+
       // Set source — just_audio caches internally (AC #5).
       await _player!.setUrl(url);
 
+      // Re-check again after setUrl() — another async gap.
+      if (_disposed || state.activeVoiceNoteId != voiceNoteId || !state.isPlaying) {
+        return;
+      }
+
       // Listen to position for progress updates.
       _positionSub?.cancel();
       _positionSub = _player!.positionStream.listen((position) {
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content storage.rules | Select-Object -First 190 | ForEach-Object {"{0,4}: {1}" -f ($global:sr=$global:sr+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 549ms:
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
  17:     // Phase 5B defensive fix: use Map.get() not dot-access. Dot-access on a
  18:     // missing claim THROWS in Storage rules (same class as the Firestore fix
  19:     // applied to callerShopId() in firestore.rules). Operators always carry
  20:     // the shopId claim; customers (anonymous / phone-OTP) genuinely lack it.
  21:     // get() returns null safely for customer tokens.
  22:     function isShopMember(shopId) {
  23:       return isSignedIn()
  24:         && request.auth.token.get('shopId', null) == shopId;
  25:     }
  26: 
  27:     function isShopOperator(shopId) {
  28:       return isShopMember(shopId)
  29:         && request.auth.token.keys().hasAny(['role'])
  30:         && (request.auth.token.role == 'bhaiya'
  31:             || request.auth.token.role == 'beta'
  32:             || request.auth.token.role == 'munshi');
  33:     }
  34: 
  35:     // isBhaiyaOf mirrors the Firestore helper. Branding uploads (logo, face
  36:     // photo) are bhaiya-only â€” they represent the shop's public identity and
  37:     // must not be overwritten by beta or munshi.
  38:     function isBhaiyaOf(shopId) {
  39:       return isShopOperator(shopId) && request.auth.token.role == 'bhaiya';
  40:     }
  41: 
  42:     function isReasonableSize() {
  43:       return request.resource.size < 10 * 1024 * 1024; // 10 MB
  44:     }
  45: 
  46:     function isImage() {
  47:       return request.resource.contentType.matches('image/.*');
  48:     }
  49: 
  50:     function isAudio() {
  51:       return request.resource.contentType.matches('audio/.*');
  52:     }
  53: 
  54:     // Mirrors the Firestore helper â€” freezes Storage writes when the shop is
  55:     // not active (deactivating / purge_scheduled / purged).
  56:     function shopIsWritable(shopId) {
  57:       return firestore.get(/databases/(default)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
  58:     }
  59: 
  60:     // ---------- Catch-all default deny ----------
  61: 
  62:     match /{allPaths=**} {
  63:       allow read, write: if false;
  64:     }
  65: 
  66:     // ---------- Voice notes (per SAD Â§11 ADR-006) ----------
  67:     // Path: /shops/{shopId}/voice_notes/{noteId}.aac
  68: 
  69:     match /shops/{shopId}/voice_notes/{noteId} {
  70:       // Read policy â€” three branches, no overlap:
  71:       //
  72:       // 1. Shop operators (shopId claim == shopId): direct allow.
  73:       // 2. Anonymous customers (no claim, anon provider): allowed when the shop
  74:       //    exists â€” validates shopId before serving the greeting/presence audio
  75:       //    to a first-visit browser. Anon users have no persistent identity so
  76:       //    cross-shop guessing buys them nothing replayable.
  77:       // 3. Phone-verified customers (no claim, phone provider): allowed when a
  78:       //    /customers/{uid} doc exists in this shop â€” proves they completed OTP
  79:       //    onboarding HERE, not at another shop. Chat voice notes are only
  80:       //    reachable after the customer has their project/thread in this shop.
  81:       //
  82:       // Google-signed callers without a shopId claim remain denied â€” they should
  83:       // be operators; if they have no claim they are unauthorized per auth flow.
  84:       allow read: if isSignedIn()
  85:                   && (request.auth.token.get('shopId', null) == shopId
  86:                       || (request.auth.token.get('shopId', null) == null
  87:                           && request.auth.token.firebase.sign_in_provider == 'anonymous'
  88:                           && firestore.exists(/databases/(default)/documents/shops/$(shopId)))
  89:                       || (request.auth.token.get('shopId', null) == null
  90:                           && request.auth.token.firebase.sign_in_provider == 'phone'
  91:                           && firestore.exists(/databases/(default)/documents/shops/$(shopId)/customers/$(request.auth.uid))));
  92:       // munshi may not upload or replace voice notes â€” greeting management
  93:       // is bhaiya-only (B1.8 AC #5). beta is allowed for operational notes.
  94:       allow write: if isShopOperator(shopId)
  95:                    && request.auth.token.role != 'munshi'
  96:                    && isReasonableSize()
  97:                    && isAudio()
  98:                    && shopIsWritable(shopId);
  99:     }
 100: 
 101:     // ---------- Shop branding (logo, shopkeeper face, hero image) ----------
 102:     // Path: /shops/{shopId}/branding/{filename}
 103: 
 104:     match /shops/{shopId}/branding/{filename} {
 105:       allow read: if true; // public â€” used by marketing site at build time
 106:       // Branding writes are bhaiya-only â€” logo, face photo, hero image
 107:       // represent the shop's public identity and must not be overwritten by
 108:       // beta or munshi operators.
 109:       allow write: if isBhaiyaOf(shopId)
 110:                    && isReasonableSize()
 111:                    && isImage()
 112:                    && shopIsWritable(shopId);
 113:     }
 114: 
 115:     // ---------- Catalog images (interim Firebase Storage path â€” F006 fix) ----------
 116:     // Per ADR-006, catalog images ultimately go to Cloudinary. Until the
 117:     // generateCloudinarySignature Cloud Function deploys, images are stored
 118:     // in Firebase Storage at this path and served via download URL.
 119:     // Write: bhaiya or beta (not munshi â€” catalog management is content work).
 120:     // Read: public â€” catalog images are CDN-served to the customer app.
 121: 
 122:     match /shops/{shopId}/catalog/{filename} {
 123:       allow read: if true; // public catalog delivery
 124:       allow write: if isShopOperator(shopId)
 125:                    && request.auth.token.role != 'munshi'
 126:                    && isReasonableSize()
 127:                    && isImage()
 128:                    && shopIsWritable(shopId);
 129:     }
 130: 
 131:     // ---------- Chat voice notes (private â€” project thread audio) ----------
 132:     // Path: /shops/{shopId}/chat_voice_notes/{projectId}/{noteId}.m4a
 133:     //
 134:     // Project-scoped (Codex r7 finding #2 fix). Earlier path was
 135:     // `/chat_voice_notes/{noteId}.m4a`, which let any phone-OTP'd customer
 136:     // of shop X read ANY chat voice note in shop X if they could guess the
 137:     // auto-generated noteId. Encoding the projectId in the path lets the
 138:     // rule resolve the owning chat thread and tie reads to its
 139:     // `customerUid`.
 140:     //
 141:     // Read:
 142:     //   - Shop operators (bhaiya/beta/munshi): can always read for chat support.
 143:     //   - Customer = thread owner: the caller's auth.uid must equal
 144:     //     /shops/{shopId}/chatThreads/{projectId}.customerUid. This covers
 145:     //     both anonymous draft-chat customers (no shopId claim) and
 146:     //     phone-verified customers (no shopId claim either â€” only operators
 147:     //     hold the claim).
 148:     //
 149:     // Write: bhaiya/beta only (not munshi per voice note authoring rules).
 150: 
 151:     match /shops/{shopId}/chat_voice_notes/{projectId}/{noteId} {
 152:       allow read: if isSignedIn()
 153:                   && (isShopOperator(shopId)
 154:                       || (
 155:                         firestore.exists(/databases/(default)/documents/shops/$(shopId)/chatThreads/$(projectId))
 156:                         && firestore.get(/databases/(default)/documents/shops/$(shopId)/chatThreads/$(projectId)).data.customerUid == request.auth.uid
 157:                       ));
 158:       allow write: if isShopOperator(shopId)
 159:                    && request.auth.token.get('role', null) != 'munshi'
 160:                    && isReasonableSize()
 161:                    && isAudio()
 162:                    && shopIsWritable(shopId);
 163:     }
 164: 
 165:     // NOTE: Catalog images temporarily also use Firebase Storage (see F006 fix above).
 166:   }
 167: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- packages/lib_core/lib/src/adapters/media_store.dart packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart packages/lib_core/lib/src/adapters/media_store_r2.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 467ms:
diff --git a/packages/lib_core/lib/src/adapters/media_store.dart b/packages/lib_core/lib/src/adapters/media_store.dart
index e1d3b74..6a91283 100644
--- a/packages/lib_core/lib/src/adapters/media_store.dart
+++ b/packages/lib_core/lib/src/adapters/media_store.dart
@@ -238,4 +238,38 @@ abstract class MediaStore {
     required String shopId,
     required String voiceNoteId,
   });
+
+  /// Upload a PRIVATE chat voice note to shop-scoped Cloud Storage.
+  ///
+  /// Path is project-scoped so Storage rules can tie reads to the owning
+  /// chat thread's customer:
+  ///   `shops/{shopId}/chat_voice_notes/{projectId}/{voiceNoteId}.m4a`
+  ///
+  /// Public greeting and presence voice notes continue to use [uploadVoiceNote]
+  /// under `voice_notes/`. The project-scoped path lets the Storage rule
+  /// resolve the chat thread (`chatThreads/{projectId}.customerUid`) via a
+  /// single `firestore.get()` and reject cross-customer access — closing
+  /// Codex r7 finding #2.
+  ///
+  /// May throw [MediaStoreException] with codes:
+  ///   - [MediaStoreErrorCode.network]
+  ///   - [MediaStoreErrorCode.unauthorized]
+  ///   - [MediaStoreErrorCode.uploadFailed]
+  Future<void> uploadChatVoiceNote({
+    required List<int> bytes,
+    required String shopId,
+    required String projectId,
+    required String voiceNoteId,
+  });
+
+  /// Get a download URL for a previously-uploaded chat voice note.
+  ///
+  /// Mirrors [getVoiceNoteUrl] but resolves against the private,
+  /// project-scoped `chat_voice_notes/{projectId}/{voiceNoteId}.m4a` path
+  /// used by [uploadChatVoiceNote].
+  Future<String> getChatVoiceNoteUrl({
+    required String shopId,
+    required String projectId,
+    required String voiceNoteId,
+  });
 }
diff --git a/packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart b/packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart
index 85356d6..7404f9e 100644
--- a/packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart
+++ b/packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart
@@ -112,8 +112,12 @@ class MediaStoreCloudinaryFirebase implements MediaStore {
       final downloadUrl = await uploadTask.ref.getDownloadURL();
       _log.info('uploadCatalogImage: stored in Firebase Storage ($path)');
 
+      // F006: return the download URL as publicId so callers that persist the
+      // ID and later call getCatalogUrl(publicId) get a usable URL back.
+      // getCatalogUrl detects https:// prefixes and short-circuits to the URL
+      // directly instead of building a Cloudinary path from a Firebase ID.
       return CatalogUploadResult(
-        publicId: path,
+        publicId: downloadUrl,
         url: downloadUrl,
         width: 0, // Not available without image decoding
         height: 0,
@@ -129,6 +133,14 @@ class MediaStoreCloudinaryFirebase implements MediaStore {
 
   @override
   String getCatalogUrl(String publicId, {String? transform}) {
+    // F006 interim path: if the publicId is a full https:// URL (Firebase
+    // Storage download URL stored during the interim catalog upload phase),
+    // return it directly — Cloudinary transform syntax does not apply and
+    // the URL is already delivery-ready via Firebase Storage CDN.
+    if (publicId.startsWith('https://')) {
+      return publicId;
+    }
+
     // Cloudinary delivery URL format:
     //   https://res.cloudinary.com/{cloud_name}/image/upload/{transform}/{public_id}
     //
@@ -221,6 +233,97 @@ class MediaStoreCloudinaryFirebase implements MediaStore {
     }
   }
 
+  // ---------------------------------------------------------------------------
+  // Chat voice notes — private Firebase Storage path
+  // ---------------------------------------------------------------------------
+
+  @override
+  Future<void> uploadChatVoiceNote({
+    required List<int> bytes,
+    required String shopId,
+    required String projectId,
+    required String voiceNoteId,
+  }) async {
+    // NOTE: No kill-switch probe here. _isUploadKillSwitchActive is wired to
+    // listener.isCloudinaryBlocked in the app — a Cloudinary budget breaker
+    // that is NOT appropriate for Firebase Storage chat audio. Using it here
+    // would silence the chat mic whenever Cloudinary catalog uploads are blocked
+    // (a separate cost concern). The UI layer already calls isFirestoreBlocked
+    // before invoking this method, which covers the kill-switch contract for
+    // Firebase Storage writes. The master kill switch (killSwitchActive) would
+    // be the correct probe for this path, but the adapter receives only the
+    // Cloudinary probe via constructor injection; a separate probe parameter
+    // would be the clean fix — queued for a future MediaStore interface revision.
+    _validateShopScope(shopId);
+    _validateProjectId(projectId);
+    _validateVoiceNoteId(voiceNoteId);
+
+    final ref = _chatVoiceNoteRef(shopId, projectId, voiceNoteId);
+    final payload = Uint8List.fromList(bytes);
+
+    try {
+      await ref.putData(
+        payload,
+        SettableMetadata(
+          contentType: 'audio/mp4',
+          customMetadata: <String, String>{
+            'shopId': shopId,
+            'projectId': projectId,
+            'voiceNoteId': voiceNoteId,
+            'type': 'chat',
+          },
+        ),
+      );
+      _log.info(
+        'chat voice note uploaded: shop=$shopId, project=$projectId, '
+        'id=$voiceNoteId',
+      );
+    } on FirebaseException catch (e) {
+      throw MediaStoreException(
+        _mapFirebaseStorageError(e.code),
+        'Firebase Storage chat voice note upload failed: ${e.message ?? e.code}',
+        e,
+      );
+    } on Object catch (e, st) {
+      _log.warning('chat voice note upload failed: $e\n$st');
+      throw MediaStoreException(
+        MediaStoreErrorCode.unknown,
+        'Unexpected error uploading chat voice note: $e',
+        e,
+      );
+    }
+  }
+
+  @override
+  Future<String> getChatVoiceNoteUrl({
+    required String shopId,
+    required String projectId,
+    required String voiceNoteId,
+  }) async {
+    _validateShopScope(shopId);
+    _validateProjectId(projectId);
+    _validateVoiceNoteId(voiceNoteId);
+
+    final ref = _chatVoiceNoteRef(shopId, projectId, voiceNoteId);
+
+    try {
+      return await ref.getDownloadURL();
+    } on FirebaseException catch (e) {
+      if (e.code == 'object-not-found' || e.code == 'storage/object-not-found') {
+        throw MediaStoreException(
+          MediaStoreErrorCode.notFound,
+          'Chat voice note $voiceNoteId not found in shop $shopId',
+          e,
+        );
+      }
+      throw MediaStoreException(
+        _mapFirebaseStorageError(e.code),
+        'Firebase Storage getChatVoiceNoteUrl failed: ${e.message ?? e.code}',
+        e,
+      );
+    }
+  }
+
   // ---------------------------------------------------------------------------
   // Internal helpers
   // ---------------------------------------------------------------------------
@@ -230,14 +333,32 @@ class MediaStoreCloudinaryFirebase implements MediaStore {
   /// Path contract per PRD I6.6 AC #6:
   ///   `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`
   ///
-  /// The bucket prefix (`gs://yugma-dukaan-{env}.appspot.com/`) is supplied
-  /// by the `FirebaseStorage` instance the caller passed to the constructor —
-  /// which is the current Firebase project's default bucket. Dev tests write
-  /// to `yugma-dukaan-dev`, staging to staging, prod to prod.
+  /// Public voice notes (greeting, presence). Chat voice notes use
+  /// [_chatVoiceNoteRef] to enable stricter Storage access rules.
   Reference _voiceNoteRef(String shopId, String voiceNoteId) {
     return _firebaseStorage.ref('shops/$shopId/voice_notes/$voiceNoteId.m4a');
   }
 
+  /// Build the PRIVATE chat voice note Storage reference.
+  ///
+  ///   `shops/{shopId}/chat_voice_notes/{projectId}/{voiceNoteId}.m4a`
+  ///
+  /// Project-scoped (Codex r7 finding #2 fix): Storage rules can now tie
+  /// reads to the owning chat thread's customerUid via
+  /// `firestore.get(chatThreads/{projectId}).data.customerUid`. Previously
+  /// the rule could only verify the caller had a customer doc in this
+  /// shop, which let any phone-OTP'd customer of shop X read any chat
+  /// voice note in shop X if they guessed the auto-generated noteId.
+  Reference _chatVoiceNoteRef(
+    String shopId,
+    String projectId,
+    String voiceNoteId,
+  ) {
+    return _firebaseStorage.ref(
+      'shops/$shopId/chat_voice_notes/$projectId/$voiceNoteId.m4a',
+    );
+  }
+
   /// Reject empty strings and path traversal attempts.
   void _validateShopScope(String shopId) {
     if (shopId.isEmpty) {
@@ -269,6 +390,21 @@ class MediaStoreCloudinaryFirebase implements MediaStore {
     }
   }
 
+  void _validateProjectId(String projectId) {
+    if (projectId.isEmpty) {
+      throw const MediaStoreException(
+        MediaStoreErrorCode.uploadFailed,
+        'projectId must not be empty',
+      );
+    }
+    if (projectId.contains('/') || projectId.contains('..')) {
+      throw MediaStoreException(
+        MediaStoreErrorCode.uploadFailed,
+        'projectId contains illegal characters: $projectId',
+      );
+    }
+  }
+
   /// Map Firebase Storage error codes to our normalized enum.
   /// Reference: https://firebase.google.com/docs/storage/web/handle-errors
   static MediaStoreErrorCode _mapFirebaseStorageError(String code) {
diff --git a/packages/lib_core/lib/src/adapters/media_store_r2.dart b/packages/lib_core/lib/src/adapters/media_store_r2.dart
index c1758eb..30ec01b 100644
--- a/packages/lib_core/lib/src/adapters/media_store_r2.dart
+++ b/packages/lib_core/lib/src/adapters/media_store_r2.dart
@@ -61,4 +61,21 @@ class MediaStoreR2 implements MediaStore {
     required String voiceNoteId,
   }) =>
       _unimplemented('getVoiceNoteUrl');
+
+  @override
+  Future<void> uploadChatVoiceNote({
+    required List<int> bytes,
+    required String shopId,
+    required String projectId,
+    required String voiceNoteId,
+  }) =>
+      _unimplemented('uploadChatVoiceNote');
+
+  @override
+  Future<String> getChatVoiceNoteUrl({
+    required String shopId,
+    required String projectId,
+    required String voiceNoteId,
+  }) =>
+      _unimplemented('getChatVoiceNoteUrl');
 }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class KillSwitchListener\\|isCloudinaryBlocked\\|isFirestoreBlocked\" packages apps functions firestore.rules" in C:\Alok\Business Projects\Almira-Project
 succeeded in 458ms:
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:141:    if (ref.read(killSwitchListenerProvider).isFirestoreBlocked) {
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:219:    if (ref.read(killSwitchListenerProvider).isFirestoreBlocked) {
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:217:          if (killSwitch.isCloudinaryBlocked || killSwitch.isFirestoreBlocked) {
apps/shopkeeper_app/lib/main.dart:150:    isUploadKillSwitchActive: () => listener.isCloudinaryBlocked,
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:248:    // listener.isCloudinaryBlocked in the app — a Cloudinary budget breaker
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:251:    // (a separate cost concern). The UI layer already calls isFirestoreBlocked
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:12:// bool getters exposed by the listener (`isCloudinaryBlocked`, etc.). Their
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:43:///   isUploadKillSwitchActive: () => listener.isCloudinaryBlocked,
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:49:///   isWriteKillSwitchActive: () => listener.isFirestoreBlocked,
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:78:class KillSwitchListener {
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:141:  bool get isCloudinaryBlocked =>
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:146:  bool get isFirestoreBlocked =>
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:55:        expect(listener.isCloudinaryBlocked, isFalse);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:56:        expect(listener.isFirestoreBlocked, isFalse);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:136:        expect(listener.isCloudinaryBlocked, isFalse);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:160:        expect(listener.isCloudinaryBlocked, isTrue);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:161:        expect(listener.isFirestoreBlocked, isFalse);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:178:          listener.isCloudinaryBlocked,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:199:        expect(listener.isCloudinaryBlocked, isFalse);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:208:          listener.isCloudinaryBlocked,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:229:          listener.isCloudinaryBlocked,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:235:          listener.isFirestoreBlocked,
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:286:        Future<bool> probeCloudinary() async => listener.isCloudinaryBlocked;
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:317:        expect(listener.isCloudinaryBlocked, isTrue);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:318:        expect(listener.isFirestoreBlocked, isFalse);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:347:        expect(listener.isCloudinaryBlocked, isTrue);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:352:        expect(listener.isCloudinaryBlocked, isTrue);
packages/lib_core/test/feature_flags/kill_switch_listener_test.dart:361:          listener.isCloudinaryBlocked,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart | Select-Object -First 200 | ForEach-Object {"{0,4}: {1}" -f ($global:ks=$global:ks+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 544ms:
   1: // =============================================================================
   2: // KillSwitchListener â€” real-time Firestore onSnapshot watcher for the
   3: // /shops/{shopId}/featureFlags/runtime document.
   4: //
   5: // PRD I6.7 AC #7 + SAD ADR-007 v1.0.4 mandate that billable kill-switch
   6: // flags propagate from server flip â†’ client behavior change in <5 seconds
   7: // end-to-end. That's tighter than Remote Config's 1-hour minimum fetch
   8: // interval can achieve, so the canonical list of real-time flags lives in
   9: // Firestore and is consumed via `onSnapshot`.
  10: //
  11: // Adapters (MediaStore, CommsChannel, Auth) consume this via synchronous
  12: // bool getters exposed by the listener (`isCloudinaryBlocked`, etc.). Their
  13: // factory's kill-switch probe parameter is a `() => listener.isXBlocked`
  14: // lambda â€” no async state, no stale cache, no retry loop.
  15: //
  16: // See `runtime_feature_flags.dart` for the flag set and default values.
  17: // =============================================================================
  18: 
  19: import 'dart:async';
  20: 
  21: import 'package:cloud_firestore/cloud_firestore.dart';
  22: import 'package:logging/logging.dart';
  23: 
  24: import 'runtime_feature_flags.dart';
  25: 
  26: /// Watches `/shops/{shopId}/featureFlags/runtime` and caches the latest
  27: /// snapshot for synchronous probe queries by adapter factories.
  28: ///
  29: /// Usage pattern (customer_app / shopkeeper_app):
  30: /// ```dart
  31: /// final listener = KillSwitchListener(
  32: ///   firestore: FirebaseFirestore.instance,
  33: ///   shopId: shopId,
  34: /// );
  35: /// await listener.start();
  36: ///
  37: /// // Note: the probe parameter is FutureOr<bool> Function() so you can
  38: /// // pass a sync closure directly â€” no `async =>` wrapper needed.
  39: /// final mediaStore = MediaStoreFactory.build(
  40: ///   remoteConfig: remoteConfig,
  41: ///   firebaseStorage: FirebaseStorage.instance,
  42: ///   cloudinaryCloudName: 'yugma-prod',
  43: ///   isUploadKillSwitchActive: () => listener.isCloudinaryBlocked,
  44: /// );
  45: ///
  46: /// final commsChannel = CommsChannelFactory.build(
  47: ///   remoteConfig: remoteConfig,
  48: ///   firestore: FirebaseFirestore.instance,
  49: ///   isWriteKillSwitchActive: () => listener.isFirestoreBlocked,
  50: /// );
  51: /// // ... later, on app shutdown:
  52: /// await listener.stop();
  53: /// ```
  54: ///
  55: /// **Error recovery posture (Phase 1.9 code review cleanup â€” Agent A
  56: /// finding #2):** if the Firestore `onSnapshot` subscription errors
  57: /// (transient 3G blip, emulator restart, rule change), the listener
  58: /// keeps emitting the last-known-good `_current` snapshot AND logs the
  59: /// error. This is DELIBERATELY fail-open-on-transient-error because:
  60: ///
  61: /// 1. Kill-switch FLIPS are rare manual operator actions (approximately
  62: ///    monthly under normal Blaze budget cap conditions). The initial
  63: ///    snapshot, which we successfully read, is very likely still valid.
  64: /// 2. Tier-3 3G connectivity is flaky â€” a fail-closed posture would
  65: ///    block every adapter upload on every transient blip, which breaks
  66: ///    the normal UX far more often than a kill-switch flip does.
  67: /// 3. The typical kill-switch operator workflow (Cloud Function writes
  68: ///    the flag from a Pub/Sub budget alert) produces an immediate
  69: ///    onSnapshot, so the window between "flag set server-side" and
  70: ///    "client observes new state" is bounded by Firestore's propagation
  71: ///    latency (tens of ms under normal conditions), not by this
  72: ///    listener's error state.
  73: ///
  74: /// The [lastSnapshotAt] field exposes the age of the cached state so
  75: /// future refinements (Sprint 4+) can add a staleness check if needed.
  76: /// Callers that want stronger guarantees can read [lastSnapshotAt] and
  77: /// apply their own staleness threshold before honoring the probe.
  78: class KillSwitchListener {
  79:   /// Create a listener scoped to a single shop. One listener per shopId
  80:   /// per app lifecycle â€” the app is single-tenant at runtime (PRD I6.4).
  81:   KillSwitchListener({
  82:     required FirebaseFirestore firestore,
  83:     required String shopId,
  84:   })  : _firestore = firestore,
  85:         _shopId = shopId;
  86: 
  87:   final FirebaseFirestore _firestore;
  88:   final String _shopId;
  89: 
  90:   static final Logger _log = Logger('KillSwitchListener');
  91: 
  92:   StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  93: 
  94:   final StreamController<RuntimeFeatureFlags> _controller =
  95:       StreamController<RuntimeFeatureFlags>.broadcast();
  96: 
  97:   RuntimeFeatureFlags _current = RuntimeFeatureFlags.safeDefaults;
  98: 
  99:   DateTime? _lastSnapshotAt;
 100: 
 101:   // ---------------------------------------------------------------------------
 102:   // Current snapshot accessors â€” used by adapter probes
 103:   // ---------------------------------------------------------------------------
 104: 
 105:   /// The latest observed flag snapshot. Starts at [RuntimeFeatureFlags.safeDefaults]
 106:   /// before [start] is called, which means adapter probes called during
 107:   /// app startup (before the first onSnapshot emission) get safe defaults
 108:   /// instead of null / throw / crash.
 109:   RuntimeFeatureFlags get current => _current;
 110: 
 111:   /// Wall-clock time the last successful onSnapshot emission was received.
 112:   /// Null before [start] completes its first snapshot. Advances on every
 113:   /// subsequent successful snapshot (errors do NOT advance this).
 114:   ///
 115:   /// Phase 1.9 code review cleanup (Agent A finding #2): exposes the
 116:   /// cached state's age so callers can apply their own staleness
 117:   /// threshold if they need fail-closed semantics. Example:
 118:   /// ```dart
 119:   /// final ageMinutes = DateTime.now().difference(listener.lastSnapshotAt ?? DateTime.now()).inMinutes;
 120:   /// if (ageMinutes > 10) {
 121:   ///   // treat as stale â€” refuse the upload out of an abundance of caution
 122:   /// }
 123:   /// ```
 124:   /// Sprint 4+ refinement: the adapter factories' probe signature may
 125:   /// add an optional `maxStalenessMinutes` parameter that reads this
 126:   /// field internally.
 127:   DateTime? get lastSnapshotAt => _lastSnapshotAt;
 128: 
 129:   /// Broadcast stream of flag snapshots. Subscribe to react to flips in
 130:   /// real time â€” typically used by state management layers (Riverpod /
 131:   /// riverpod_generator providers in the app layer) that need to rebuild
 132:   /// UI when a flag flips (e.g., showing a "à¤…à¤­à¥€ upload à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹ à¤°à¤¹à¤¾" banner).
 133:   Stream<RuntimeFeatureFlags> get stream => _controller.stream;
 134: 
 135:   /// Synchronous probe for the master kill-switch.
 136:   bool get isKillSwitchActive => _current.killSwitchActive;
 137: 
 138:   /// Synchronous probe used by `MediaStoreCloudinaryFirebase.uploadCatalogImage`.
 139:   /// Returns true if the master kill-switch is on OR `cloudinaryUploadsBlocked`
 140:   /// is specifically set â€” master kill implies all sub-kills.
 141:   bool get isCloudinaryBlocked =>
 142:       _current.killSwitchActive || _current.cloudinaryUploadsBlocked;
 143: 
 144:   /// Synchronous probe used by `CommsChannelFirestore.sendText` /
 145:   /// `sendVoiceNote`. Master kill implies all sub-kills.
 146:   bool get isFirestoreBlocked =>
 147:       _current.killSwitchActive || _current.firestoreWritesBlocked;
 148: 
 149:   /// Current auth provider strategy. Consumed by AuthProviderFactory on
 150:   /// rebuild. Defaults to `firebase` before first snapshot.
 151:   String get authProviderStrategy => _current.authProviderStrategy;
 152: 
 153:   /// Current comms channel strategy. Consumed by CommsChannelFactory on
 154:   /// rebuild. Defaults to `firestore` before first snapshot.
 155:   String get commsChannelStrategy => _current.commsChannelStrategy;
 156: 
 157:   /// Current media store strategy. Consumed by MediaStoreFactory on
 158:   /// rebuild. Defaults to `cloudinary_firebase` before first snapshot.
 159:   String get mediaStoreStrategy => _current.mediaStoreStrategy;
 160: 
 161:   /// Current OTP-at-commit flag. R12 kill-switch.
 162:   bool get isOtpAtCommitEnabled => _current.otpAtCommitEnabled;
 163: 
 164:   // ---------------------------------------------------------------------------
 165:   // Lifecycle
 166:   // ---------------------------------------------------------------------------
 167: 
 168:   /// Start listening. MUST be called before any adapter probe relies on
 169:   /// the listener's state (though the probes are safe to call before start;
 170:   /// they just return [RuntimeFeatureFlags.safeDefaults]).
 171:   ///
 172:   /// Idempotent â€” calling twice is a no-op.
 173:   Future<void> start() async {
 174:     if (_subscription != null) {
 175:       _log.warning('start() called twice on KillSwitchListener for $_shopId');
 176:       return;
 177:     }
 178: 
 179:     final docRef = _firestore
 180:         .collection('shops')
 181:         .doc(_shopId)
 182:         .collection('featureFlags')
 183:         .doc('runtime');
 184: 
 185:     _subscription = docRef.snapshots().listen(
 186:       (snapshot) {
 187:         if (!snapshot.exists) {
 188:           _log.info(
 189:             'no featureFlags/runtime doc for $_shopId yet â€” using safe defaults',
 190:           );
 191:           _current = RuntimeFeatureFlags.safeDefaults;
 192:           _lastSnapshotAt = DateTime.now();
 193:         } else {
 194:           try {
 195:             final raw = snapshot.data()!;
 196:             _current = RuntimeFeatureFlags.fromJson(<String, dynamic>{
 197:               ...raw,
 198:               // Normalize Firestore Timestamp â†’ ISO string for Freezed JSON.
 199:               'updatedAt': _normalizeTimestamp(raw['updatedAt']),
 200:             });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart | Select-Object -First 500' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:27:32.673482Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.7 seconds
Output:
diff --git a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
index 29bccc9..602b5cb 100644
--- a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
+++ b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
@@ -72,173 +72,179 @@ class _PresenceToggleScreenState extends ConsumerState<PresenceToggleScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: Padding(
-        padding: const EdgeInsets.all(YugmaSpacing.s4),
-        child: Column(
-          crossAxisAlignment: CrossAxisAlignment.start,
-          children: [
-            // Status options
-            ...PresenceStatus.values.map((status) {
-              final isSelected = _selected == status;
-              return Padding(
-                padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
-                child: InkWell(
-                  onTap: () => setState(() => _selected = status),
-                  borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s4),
-                    decoration: BoxDecoration(
-                      color: isSelected
-                          ? YugmaColors.primary.withValues(alpha: 0.08)
-                          : YugmaColors.surface,
-                      borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                      border: Border.all(
+      body: SafeArea(
+        child: Padding(
+          padding: const EdgeInsets.all(YugmaSpacing.s4),
+          child: Column(
+            crossAxisAlignment: CrossAxisAlignment.start,
+            children: [
+              // Status options
+              ...PresenceStatus.values.map((status) {
+                final isSelected = _selected == status;
+                return Padding(
+                  padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
+                  child: InkWell(
+                    onTap: () => setState(() => _selected = status),
+                    borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s4),
+                      decoration: BoxDecoration(
                         color: isSelected
-                            ? YugmaColors.primary
-                            : YugmaColors.divider,
-                        width: isSelected ? 2 : 1,
+                            ? YugmaColors.primary.withValues(alpha: 0.08)
+                            : YugmaColors.surface,
+                        borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                        border: Border.all(
+                          color: isSelected
+                              ? YugmaColors.primary
+                              : YugmaColors.divider,
+                          width: isSelected ? 2 : 1,
+                        ),
                       ),
-                    ),
-                    child: Row(
-                      children: [
-                        Icon(status.icon, color: YugmaColors.primary, size: 24),
-                        const SizedBox(width: YugmaSpacing.s3),
-                        Text(
-                          status.label(strings),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.body,
-                            fontWeight:
-                                isSelected ? FontWeight.w700 : FontWeight.w500,
-                            color: YugmaColors.textPrimary,
+                      child: Row(
+                        children: [
+                          Icon(status.icon,
+                              color: YugmaColors.primary, size: 24),
+                          const SizedBox(width: YugmaSpacing.s3),
+                          Text(
+                            status.label(strings),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.body,
+                              fontWeight: isSelected
+                                  ? FontWeight.w700
+                                  : FontWeight.w500,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
-                ),
-              );
-            }),
+                );
+              }),
 
-            // Return time (for away/atEvent)
-            if (_selected != PresenceStatus.available) ...[
-              const SizedBox(height: YugmaSpacing.s2),
-              TextField(
-                controller: _returnTimeController,
-                decoration: InputDecoration(
-                  labelText: strings.presenceReturnTimePrompt,
-                  labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
-                  hintText: strings.presenceReturnTimeDefault,
-                  border: OutlineInputBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Return time (for away/atEvent)
+              if (_selected != PresenceStatus.available) ...[
+                const SizedBox(height: YugmaSpacing.s2),
+                TextField(
+                  controller: _returnTimeController,
+                  decoration: InputDecoration(
+                    labelText: strings.presenceReturnTimePrompt,
+                    labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
+                    hintText: strings.presenceReturnTimeDefault,
+                    border: OutlineInputBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
+                  ),
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
                   ),
                 ),
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                ),
-              ),
-            ],
+              ],
 
-            // B-10: absence voice note (away / atEvent only)
-            if (_selected == PresenceStatus.away ||
-                _selected == PresenceStatus.atEvent) ...[
-              const SizedBox(height: YugmaSpacing.s3),
-              Text(
-                strings.presenceVoicePrompt,
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                  fontWeight: FontWeight.w600,
-                  color: YugmaColors.textPrimary,
-                ),
-              ),
-              const SizedBox(height: YugmaSpacing.s2),
-              if (_absenceVoiceNoteBytes != null)
-                Container(
-                  padding: const EdgeInsets.all(YugmaSpacing.s3),
-                  decoration: BoxDecoration(
-                    color: YugmaColors.primary.withValues(alpha: 0.08),
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    border: Border.all(color: YugmaColors.primary),
+              // B-10: absence voice note (away / atEvent only)
+              if (_selected == PresenceStatus.away ||
+                  _selected == PresenceStatus.atEvent) ...[
+                const SizedBox(height: YugmaSpacing.s3),
+                Text(
+                  strings.presenceVoicePrompt,
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
+                    fontWeight: FontWeight.w600,
+                    color: YugmaColors.textPrimary,
                   ),
-                  child: Row(
-                    children: [
-                      Icon(Icons.check_circle,
-                          color: YugmaColors.primary, size: 20),
-                      const SizedBox(width: YugmaSpacing.s2),
-                      Expanded(
-                        child: Text(
-                          strings
-                              .presenceVoiceRecorded(_absenceVoiceNoteDuration),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                ),
+                const SizedBox(height: YugmaSpacing.s2),
+                if (_absenceVoiceNoteBytes != null)
+                  Container(
+                    padding: const EdgeInsets.all(YugmaSpacing.s3),
+                    decoration: BoxDecoration(
+                      color: YugmaColors.primary.withValues(alpha: 0.08),
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      border: Border.all(color: YugmaColors.primary),
+                    ),
+                    child: Row(
+                      children: [
+                        Icon(Icons.check_circle,
+                            color: YugmaColors.primary, size: 20),
+                        const SizedBox(width: YugmaSpacing.s2),
+                        Expanded(
+                          child: Text(
+                            strings.presenceVoiceRecorded(
+                                _absenceVoiceNoteDuration),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
                         ),
-                      ),
-                      IconButton(
-                        onPressed: () => setState(() {
-                          _absenceVoiceNoteBytes = null;
-                          _absenceVoiceNoteDuration = 0;
-                        }),
-                        icon: Icon(Icons.close,
-                            color: YugmaColors.textMuted, size: 20),
-                        tooltip: strings.presenceRemoveVoice,
-                      ),
-                    ],
+                        IconButton(
+                          onPressed: () => setState(() {
+                            _absenceVoiceNoteBytes = null;
+                            _absenceVoiceNoteDuration = 0;
+                          }),
+                          icon: Icon(Icons.close,
+                              color: YugmaColors.textMuted, size: 20),
+                          tooltip: strings.presenceRemoveVoice,
+                        ),
+                      ],
+                    ),
+                  )
+                else
+                  VoiceRecorderWidget(
+                    onSend: (result) {
+                      setState(() {
+                        _absenceVoiceNoteBytes =
+                            Uint8List.fromList(result.bytes);
+                        _absenceVoiceNoteDuration = result.durationSeconds;
+                      });
+                    },
+                    onCancel: () {
+                      // Nothing to do — widget stays in place
+                    },
                   ),
-                )
-              else
-                VoiceRecorderWidget(
-                  onSend: (result) {
-                    setState(() {
-                      _absenceVoiceNoteBytes = Uint8List.fromList(result.bytes);
-                      _absenceVoiceNoteDuration = result.durationSeconds;
-                    });
-                  },
-                  onCancel: () {
-                    // Nothing to do — widget stays in place
-                  },
-                ),
-            ],
+              ],
 
-            const Spacer(),
+              const Spacer(),
 
-            // Save button
-            SizedBox(
-              width: double.infinity,
-              height: YugmaSpacing.s12,
-              child: ElevatedButton(
-                onPressed: _saving ? null : _save,
-                style: ElevatedButton.styleFrom(
-                  backgroundColor: YugmaColors.primary,
-                  foregroundColor: YugmaColors.textOnPrimary,
-                  textStyle: TextStyle(
-                    fontFamily: YugmaFonts.devaBody,
-                    fontWeight: FontWeight.w600,
-                  ),
-                  shape: RoundedRectangleBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Save button
+              SizedBox(
+                width: double.infinity,
+                height: YugmaSpacing.s12,
+                child: ElevatedButton(
+                  onPressed: _saving ? null : _save,
+                  style: ElevatedButton.styleFrom(
+                    backgroundColor: YugmaColors.primary,
+                    foregroundColor: YugmaColors.textOnPrimary,
+                    textStyle: TextStyle(
+                      fontFamily: YugmaFonts.devaBody,
+                      fontWeight: FontWeight.w600,
+                    ),
+                    shape: RoundedRectangleBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
                   ),
+                  child: _saving
+                      ? SizedBox(
+                          width: 24,
+                          height: 24,
+                          child: CircularProgressIndicator(
+                            strokeWidth: 2,
+                            color: YugmaColors.textOnPrimary,
+                          ),
+                        )
+                      : Text(strings.presenceUpdateButton),
                 ),
-                child: _saving
-                    ? SizedBox(
-                        width: 24,
-                        height: 24,
-                        child: CircularProgressIndicator(
-                          strokeWidth: 2,
-                          color: YugmaColors.textOnPrimary,
-                        ),
-                      )
-                    : Text(strings.presenceUpdateButton),
               ),
-            ),
-          ],
+            ],
+          ),
         ),
       ),
     );
diff --git a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
index 91fd62a..b88be15 100644
--- a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
+++ b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
@@ -21,7 +21,8 @@ import 'package:url_launcher/url_launcher.dart';
 import '../auth/auth_controller.dart';
 
 // A5 / DPDP: privacy + terms URLs hosted on the marketing site.
-const String _kPrivacyUrl = 'https://sunil-trading-company.yugmalabs.ai/privacy';
+const String _kPrivacyUrl =
+    'https://sunil-trading-company.yugmalabs.ai/privacy';
 const String _kTermsUrl = 'https://sunil-trading-company.yugmalabs.ai/terms';
 
 /// S4.12 — Settings screen (bhaiya only).
@@ -66,6 +67,40 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
 
   @override
   Widget build(BuildContext context) {
+    // AC #4 — bhaiya role check. Defence-in-depth layer: the router already
+    // redirects non-bhaiya operators away from /settings, but if somehow they
+    // land here (deep link, state race) we render an explicit unauthorized view
+    // rather than silently showing a screen whose writes will be rule-denied.
+    final role =
+        ref.watch(opsAuthControllerProvider).valueOrNull?.operator?.role;
+    if (role != OperatorRole.bhaiya) {
+      return Scaffold(
+        backgroundColor: YugmaColors.background,
+        appBar: AppBar(
+          backgroundColor: YugmaColors.primary,
+          foregroundColor: YugmaColors.textOnPrimary,
+          title: Text(
+            _strings.settingsTitle,
+            style: TextStyle(
+              fontFamily: YugmaFonts.devaDisplay,
+              fontSize: YugmaTypeScale.h3,
+              color: YugmaColors.textOnPrimary,
+            ),
+          ),
+        ),
+        body: Center(
+          child: Text(
+            'यह पेज सिर्फ़ भैया के लिए है',
+            style: TextStyle(
+              fontFamily: YugmaFonts.devaBody,
+              fontSize: YugmaTypeScale.bodyLarge,
+              color: YugmaColors.textSecondary,
+            ),
+          ),
+        ),
+      );
+    }
+
     final shopId = ref.read(shopIdProviderProvider).shopId;
     final strings = _strings;
 
@@ -79,34 +114,37 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: FirebaseFirestore.instance
-            .collection('shops')
-            .doc(shopId)
-            .collection('theme')
-            .doc('current')
-            .snapshots(),
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
-
-          final raw = snapshot.data!.data()!;
-          // Normalize updatedAt timestamp
-          if (raw['updatedAt'] is Timestamp) {
-            raw['updatedAt'] =
-                (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
-          }
-          final tokens = ShopThemeTokens.fromJson(raw);
-          _populateFromTokens(tokens);
-
-          return _buildSettings(context, tokens, shopId, strings);
-        },
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: FirebaseFirestore.instance
+              .collection('shops')
+              .doc(shopId)
+              .collection('theme')
+              .doc('current')
+              .snapshots(),
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
+
+            final raw = snapshot.data!.data()!;
+            // Normalize updatedAt timestamp
+            if (raw['updatedAt'] is Timestamp) {
+              raw['updatedAt'] =
+                  (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
+            }
+            final tokens = ShopThemeTokens.fromJson(raw);
+            _populateFromTokens(tokens);
+
+            return _buildSettings(context, tokens, shopId, strings);
+          },
+        ),
       ),
     );
   }
@@ -258,7 +296,8 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
     final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
     if (!ok && mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
-        const SnackBar(content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
+        const SnackBar(
+            content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
       );
     }
   }
@@ -519,7 +558,10 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
     final bytes = await xFile.readAsBytes();
     final storageRef =
         FirebaseStorage.instance.ref('shops/$shopId/branding/face.jpg');
-    await storageRef.putData(bytes);
+    await storageRef.putData(
+      bytes,
+      SettableMetadata(contentType: 'image/jpeg'),
+    );
     final downloadUrl = await storageRef.getDownloadURL();
 
     await FirebaseFirestore.instance
@@ -577,6 +619,7 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
               const SizedBox(height: YugmaSpacing.s3),
               TextField(
                 controller: nameController,
+                onChanged: (_) => setDialogState(() {}),
                 decoration: InputDecoration(
                   labelText: 'Name',
                   border: OutlineInputBorder(
@@ -588,6 +631,7 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
               TextField(
                 controller: emailController,
                 keyboardType: TextInputType.emailAddress,
+                onChanged: (_) => setDialogState(() {}),
                 decoration: InputDecoration(
                   labelText: 'Email',
                   border: OutlineInputBorder(
@@ -603,7 +647,10 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
               child: Text(_strings.draftQtyHighCancel),
             ),
             ElevatedButton(
-              onPressed: () => Navigator.of(ctx).pop(true),
+              onPressed: (nameController.text.trim().isNotEmpty &&
+                          emailController.text.trim().isNotEmpty)
+                  ? () => Navigator.of(ctx).pop(true)
+                  : null,
               style: ElevatedButton.styleFrom(
                 backgroundColor: YugmaColors.primary,
               ),
@@ -617,12 +664,28 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
       ), // StatefulBuilder
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

 exited 1 in 660ms:
diff --git a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
index 29bccc9..602b5cb 100644
--- a/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
+++ b/apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart
@@ -72,173 +72,179 @@ class _PresenceToggleScreenState extends ConsumerState<PresenceToggleScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: Padding(
-        padding: const EdgeInsets.all(YugmaSpacing.s4),
-        child: Column(
-          crossAxisAlignment: CrossAxisAlignment.start,
-          children: [
-            // Status options
-            ...PresenceStatus.values.map((status) {
-              final isSelected = _selected == status;
-              return Padding(
-                padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
-                child: InkWell(
-                  onTap: () => setState(() => _selected = status),
-                  borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s4),
-                    decoration: BoxDecoration(
-                      color: isSelected
-                          ? YugmaColors.primary.withValues(alpha: 0.08)
-                          : YugmaColors.surface,
-                      borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                      border: Border.all(
+      body: SafeArea(
+        child: Padding(
+          padding: const EdgeInsets.all(YugmaSpacing.s4),
+          child: Column(
+            crossAxisAlignment: CrossAxisAlignment.start,
+            children: [
+              // Status options
+              ...PresenceStatus.values.map((status) {
+                final isSelected = _selected == status;
+                return Padding(
+                  padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
+                  child: InkWell(
+                    onTap: () => setState(() => _selected = status),
+                    borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s4),
+                      decoration: BoxDecoration(
                         color: isSelected
-                            ? YugmaColors.primary
-                            : YugmaColors.divider,
-                        width: isSelected ? 2 : 1,
+                            ? YugmaColors.primary.withValues(alpha: 0.08)
+                            : YugmaColors.surface,
+                        borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                        border: Border.all(
+                          color: isSelected
+                              ? YugmaColors.primary
+                              : YugmaColors.divider,
+                          width: isSelected ? 2 : 1,
+                        ),
                       ),
-                    ),
-                    child: Row(
-                      children: [
-                        Icon(status.icon, color: YugmaColors.primary, size: 24),
-                        const SizedBox(width: YugmaSpacing.s3),
-                        Text(
-                          status.label(strings),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.body,
-                            fontWeight:
-                                isSelected ? FontWeight.w700 : FontWeight.w500,
-                            color: YugmaColors.textPrimary,
+                      child: Row(
+                        children: [
+                          Icon(status.icon,
+                              color: YugmaColors.primary, size: 24),
+                          const SizedBox(width: YugmaSpacing.s3),
+                          Text(
+                            status.label(strings),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.body,
+                              fontWeight: isSelected
+                                  ? FontWeight.w700
+                                  : FontWeight.w500,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
-                ),
-              );
-            }),
+                );
+              }),
 
-            // Return time (for away/atEvent)
-            if (_selected != PresenceStatus.available) ...[
-              const SizedBox(height: YugmaSpacing.s2),
-              TextField(
-                controller: _returnTimeController,
-                decoration: InputDecoration(
-                  labelText: strings.presenceReturnTimePrompt,
-                  labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
-                  hintText: strings.presenceReturnTimeDefault,
-                  border: OutlineInputBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Return time (for away/atEvent)
+              if (_selected != PresenceStatus.available) ...[
+                const SizedBox(height: YugmaSpacing.s2),
+                TextField(
+                  controller: _returnTimeController,
+                  decoration: InputDecoration(
+                    labelText: strings.presenceReturnTimePrompt,
+                    labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
+                    hintText: strings.presenceReturnTimeDefault,
+                    border: OutlineInputBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
+                  ),
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
                   ),
                 ),
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                ),
-              ),
-            ],
+              ],
 
-            // B-10: absence voice note (away / atEvent only)
-            if (_selected == PresenceStatus.away ||
-                _selected == PresenceStatus.atEvent) ...[
-              const SizedBox(height: YugmaSpacing.s3),
-              Text(
-                strings.presenceVoicePrompt,
-                style: TextStyle(
-                  fontFamily: YugmaFonts.devaBody,
-                  fontSize: YugmaTypeScale.body,
-                  fontWeight: FontWeight.w600,
-                  color: YugmaColors.textPrimary,
-                ),
-              ),
-              const SizedBox(height: YugmaSpacing.s2),
-              if (_absenceVoiceNoteBytes != null)
-                Container(
-                  padding: const EdgeInsets.all(YugmaSpacing.s3),
-                  decoration: BoxDecoration(
-                    color: YugmaColors.primary.withValues(alpha: 0.08),
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    border: Border.all(color: YugmaColors.primary),
+              // B-10: absence voice note (away / atEvent only)
+              if (_selected == PresenceStatus.away ||
+                  _selected == PresenceStatus.atEvent) ...[
+                const SizedBox(height: YugmaSpacing.s3),
+                Text(
+                  strings.presenceVoicePrompt,
+                  style: TextStyle(
+                    fontFamily: YugmaFonts.devaBody,
+                    fontSize: YugmaTypeScale.body,
+                    fontWeight: FontWeight.w600,
+                    color: YugmaColors.textPrimary,
                   ),
-                  child: Row(
-                    children: [
-                      Icon(Icons.check_circle,
-                          color: YugmaColors.primary, size: 20),
-                      const SizedBox(width: YugmaSpacing.s2),
-                      Expanded(
-                        child: Text(
-                          strings
-                              .presenceVoiceRecorded(_absenceVoiceNoteDuration),
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                ),
+                const SizedBox(height: YugmaSpacing.s2),
+                if (_absenceVoiceNoteBytes != null)
+                  Container(
+                    padding: const EdgeInsets.all(YugmaSpacing.s3),
+                    decoration: BoxDecoration(
+                      color: YugmaColors.primary.withValues(alpha: 0.08),
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      border: Border.all(color: YugmaColors.primary),
+                    ),
+                    child: Row(
+                      children: [
+                        Icon(Icons.check_circle,
+                            color: YugmaColors.primary, size: 20),
+                        const SizedBox(width: YugmaSpacing.s2),
+                        Expanded(
+                          child: Text(
+                            strings.presenceVoiceRecorded(
+                                _absenceVoiceNoteDuration),
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                            ),
                           ),
                         ),
-                      ),
-                      IconButton(
-                        onPressed: () => setState(() {
-                          _absenceVoiceNoteBytes = null;
-                          _absenceVoiceNoteDuration = 0;
-                        }),
-                        icon: Icon(Icons.close,
-                            color: YugmaColors.textMuted, size: 20),
-                        tooltip: strings.presenceRemoveVoice,
-                      ),
-                    ],
+                        IconButton(
+                          onPressed: () => setState(() {
+                            _absenceVoiceNoteBytes = null;
+                            _absenceVoiceNoteDuration = 0;
+                          }),
+                          icon: Icon(Icons.close,
+                              color: YugmaColors.textMuted, size: 20),
+                          tooltip: strings.presenceRemoveVoice,
+                        ),
+                      ],
+                    ),
+                  )
+                else
+                  VoiceRecorderWidget(
+                    onSend: (result) {
+                      setState(() {
+                        _absenceVoiceNoteBytes =
+                            Uint8List.fromList(result.bytes);
+                        _absenceVoiceNoteDuration = result.durationSeconds;
+                      });
+                    },
+                    onCancel: () {
+                      // Nothing to do — widget stays in place
+                    },
                   ),
-                )
-              else
-                VoiceRecorderWidget(
-                  onSend: (result) {
-                    setState(() {
-                      _absenceVoiceNoteBytes = Uint8List.fromList(result.bytes);
-                      _absenceVoiceNoteDuration = result.durationSeconds;
-                    });
-                  },
-                  onCancel: () {
-                    // Nothing to do — widget stays in place
-                  },
-                ),
-            ],
+              ],
 
-            const Spacer(),
+              const Spacer(),
 
-            // Save button
-            SizedBox(
-              width: double.infinity,
-              height: YugmaSpacing.s12,
-              child: ElevatedButton(
-                onPressed: _saving ? null : _save,
-                style: ElevatedButton.styleFrom(
-                  backgroundColor: YugmaColors.primary,
-                  foregroundColor: YugmaColors.textOnPrimary,
-                  textStyle: TextStyle(
-                    fontFamily: YugmaFonts.devaBody,
-                    fontWeight: FontWeight.w600,
-                  ),
-                  shape: RoundedRectangleBorder(
-                    borderRadius: BorderRadius.circular(YugmaRadius.md),
+              // Save button
+              SizedBox(
+                width: double.infinity,
+                height: YugmaSpacing.s12,
+                child: ElevatedButton(
+                  onPressed: _saving ? null : _save,
+                  style: ElevatedButton.styleFrom(
+                    backgroundColor: YugmaColors.primary,
+                    foregroundColor: YugmaColors.textOnPrimary,
+                    textStyle: TextStyle(
+                      fontFamily: YugmaFonts.devaBody,
+                      fontWeight: FontWeight.w600,
+                    ),
+                    shape: RoundedRectangleBorder(
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                    ),
                   ),
+                  child: _saving
+                      ? SizedBox(
+                          width: 24,
+                          height: 24,
+                          child: CircularProgressIndicator(
+                            strokeWidth: 2,
+                            color: YugmaColors.textOnPrimary,
+                          ),
+                        )
+                      : Text(strings.presenceUpdateButton),
                 ),
-                child: _saving
-                    ? SizedBox(
-                        width: 24,
-                        height: 24,
-                        child: CircularProgressIndicator(
-                          strokeWidth: 2,
-                          color: YugmaColors.textOnPrimary,
-                        ),
-                      )
-                    : Text(strings.presenceUpdateButton),
               ),
-            ),
-          ],
+            ],
+          ),
         ),
       ),
     );
diff --git a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
index 91fd62a..b88be15 100644
--- a/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
+++ b/apps/shopkeeper_app/lib/features/settings/settings_screen.dart
@@ -21,7 +21,8 @@ import 'package:url_launcher/url_launcher.dart';
 import '../auth/auth_controller.dart';
 
 // A5 / DPDP: privacy + terms URLs hosted on the marketing site.
-const String _kPrivacyUrl = 'https://sunil-trading-company.yugmalabs.ai/privacy';
+const String _kPrivacyUrl =
+    'https://sunil-trading-company.yugmalabs.ai/privacy';
 const String _kTermsUrl = 'https://sunil-trading-company.yugmalabs.ai/terms';
 
 /// S4.12 — Settings screen (bhaiya only).
@@ -66,6 +67,40 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
 
   @override
   Widget build(BuildContext context) {
+    // AC #4 — bhaiya role check. Defence-in-depth layer: the router already
+    // redirects non-bhaiya operators away from /settings, but if somehow they
+    // land here (deep link, state race) we render an explicit unauthorized view
+    // rather than silently showing a screen whose writes will be rule-denied.
+    final role =
+        ref.watch(opsAuthControllerProvider).valueOrNull?.operator?.role;
+    if (role != OperatorRole.bhaiya) {
+      return Scaffold(
+        backgroundColor: YugmaColors.background,
+        appBar: AppBar(
+          backgroundColor: YugmaColors.primary,
+          foregroundColor: YugmaColors.textOnPrimary,
+          title: Text(
+            _strings.settingsTitle,
+            style: TextStyle(
+              fontFamily: YugmaFonts.devaDisplay,
+              fontSize: YugmaTypeScale.h3,
+              color: YugmaColors.textOnPrimary,
+            ),
+          ),
+        ),
+        body: Center(
+          child: Text(
+            'यह पेज सिर्फ़ भैया के लिए है',
+            style: TextStyle(
+              fontFamily: YugmaFonts.devaBody,
+              fontSize: YugmaTypeScale.bodyLarge,
+              color: YugmaColors.textSecondary,
+            ),
+          ),
+        ),
+      );
+    }
+
     final shopId = ref.read(shopIdProviderProvider).shopId;
     final strings = _strings;
 
@@ -79,34 +114,37 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: FirebaseFirestore.instance
-            .collection('shops')
-            .doc(shopId)
-            .collection('theme')
-            .doc('current')
-            .snapshots(),
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
-
-          final raw = snapshot.data!.data()!;
-          // Normalize updatedAt timestamp
-          if (raw['updatedAt'] is Timestamp) {
-            raw['updatedAt'] =
-                (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
-          }
-          final tokens = ShopThemeTokens.fromJson(raw);
-          _populateFromTokens(tokens);
-
-          return _buildSettings(context, tokens, shopId, strings);
-        },
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: FirebaseFirestore.instance
+              .collection('shops')
+              .doc(shopId)
+              .collection('theme')
+              .doc('current')
+              .snapshots(),
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
+
+            final raw = snapshot.data!.data()!;
+            // Normalize updatedAt timestamp
+            if (raw['updatedAt'] is Timestamp) {
+              raw['updatedAt'] =
+                  (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
+            }
+            final tokens = ShopThemeTokens.fromJson(raw);
+            _populateFromTokens(tokens);
+
+            return _buildSettings(context, tokens, shopId, strings);
+          },
+        ),
       ),
     );
   }
@@ -258,7 +296,8 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
     final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
     if (!ok && mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
-        const SnackBar(content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
+        const SnackBar(
+            content: Text('Browser नहीं खुला — link खुद copy कीजिए')),
       );
     }
   }
@@ -519,7 +558,10 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
     final bytes = await xFile.readAsBytes();
     final storageRef =
         FirebaseStorage.instance.ref('shops/$shopId/branding/face.jpg');
-    await storageRef.putData(bytes);
+    await storageRef.putData(
+      bytes,
+      SettableMetadata(contentType: 'image/jpeg'),
+    );
     final downloadUrl = await storageRef.getDownloadURL();
 
     await FirebaseFirestore.instance
@@ -577,6 +619,7 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
               const SizedBox(height: YugmaSpacing.s3),
               TextField(
                 controller: nameController,
+                onChanged: (_) => setDialogState(() {}),
                 decoration: InputDecoration(
                   labelText: 'Name',
                   border: OutlineInputBorder(
@@ -588,6 +631,7 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
               TextField(
                 controller: emailController,
                 keyboardType: TextInputType.emailAddress,
+                onChanged: (_) => setDialogState(() {}),
                 decoration: InputDecoration(
                   labelText: 'Email',
                   border: OutlineInputBorder(
@@ -603,7 +647,10 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
               child: Text(_strings.draftQtyHighCancel),
             ),
             ElevatedButton(
-              onPressed: () => Navigator.of(ctx).pop(true),
+              onPressed: (nameController.text.trim().isNotEmpty &&
+                          emailController.text.trim().isNotEmpty)
+                  ? () => Navigator.of(ctx).pop(true)
+                  : null,
               style: ElevatedButton.styleFrom(
                 backgroundColor: YugmaColors.primary,
               ),
@@ -617,12 +664,28 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
       ), // StatefulBuilder
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/settings/settings_screen.dart | Select-Object -Skip 190 -First 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 490ms:
+      // case-sensitive — without normalization, "Rahul@gmail.com" in the
+      // invite never matches "rahul@gmail.com" from the callable. We keep
+      // the bhaiya's original casing in the SnackBar feedback so the UX
+      // does not appear to "correct" their typing.
+      final rawEmail = emailController.text.trim();
+      final invitedEmail = rawEmail.toLowerCase();
       final operatorId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
       await FirebaseFirestore.instance
           .collection('shops')
@@ -631,12 +694,21 @@ class _SettingsScreenState extends ConsumerState<SettingsScreen> {
           .doc(operatorId)
           .set(<String, dynamic>{
         'displayName': nameController.text.trim(),
-        'email': emailController.text.trim(),
+        'email': invitedEmail,
         'role': selectedRole,
         'status': 'pending_invite',
         'addedAt': FieldValue.serverTimestamp(),
         'shopId': shopId,
       });
+      if (mounted) {
+        ScaffoldMessenger.of(context).showSnackBar(
+          SnackBar(
+            content: Text(
+              'आमंत्रण भेजा गया — $rawEmail को साइन-इन के बाद activate होगा',
+            ),
+          ),
+        );
+      }
     }
     nameController.dispose();
     emailController.dispose();
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/settings/settings_screen.dart | Select-Object -Skip 500 -First 250 | ForEach-Object {"{0,4}: {1}" -f ($global:ss=($global:ss+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 525ms:
   1:     showDialog<void>(
   2:       context: context,
   3:       builder: (ctx) => AlertDialog(
   4:         title: Text(
   5:           _strings.settingsColorPicker,
   6:           style: TextStyle(fontFamily: YugmaFonts.devaBody),
   7:         ),
   8:         content: SingleChildScrollView(
   9:           child: BlockPicker(
  10:             pickerColor: pickerColor,
  11:             onColorChanged: (color) => pickerColor = color,
  12:           ),
  13:         ),
  14:         actions: [
  15:           TextButton(
  16:             onPressed: () => Navigator.of(ctx).pop(),
  17:             child: Text(_strings.draftQtyHighCancel),
  18:           ),
  19:           ElevatedButton(
  20:             onPressed: () async {
  21:               final hexString =
  22:                   '#${pickerColor.value.toRadixString(16).substring(2).toUpperCase()}';
  23:               await FirebaseFirestore.instance
  24:                   .collection('shops')
  25:                   .doc(shopId)
  26:                   .collection('theme')
  27:                   .doc('current')
  28:                   .set(<String, dynamic>{
  29:                 'primaryColorHex': hexString,
  30:                 'updatedAt': FieldValue.serverTimestamp(),
  31:               }, SetOptions(merge: true));
  32:               if (ctx.mounted) Navigator.of(ctx).pop();
  33:             },
  34:             style: ElevatedButton.styleFrom(
  35:               backgroundColor: YugmaColors.primary,
  36:             ),
  37:             child: Text(
  38:               _strings.settingsSave,
  39:               style: TextStyle(color: YugmaColors.textOnPrimary),
  40:             ),
  41:           ),
  42:         ],
  43:       ),
  44:     );
  45:   }
  46: 
  47:   // ---- D-10: Face photo upload ----
  48:   Future<void> _pickAndUploadFace(String shopId) async {
  49:     final picker = ImagePicker();
  50:     final xFile = await picker.pickImage(
  51:       source: ImageSource.camera,
  52:       maxWidth: 512,
  53:       maxHeight: 512,
  54:       imageQuality: 80,
  55:     );
  56:     if (xFile == null) return;
  57: 
  58:     final bytes = await xFile.readAsBytes();
  59:     final storageRef =
  60:         FirebaseStorage.instance.ref('shops/$shopId/branding/face.jpg');
  61:     await storageRef.putData(
  62:       bytes,
  63:       SettableMetadata(contentType: 'image/jpeg'),
  64:     );
  65:     final downloadUrl = await storageRef.getDownloadURL();
  66: 
  67:     await FirebaseFirestore.instance
  68:         .collection('shops')
  69:         .doc(shopId)
  70:         .collection('theme')
  71:         .doc('current')
  72:         .set(<String, dynamic>{
  73:       'shopkeeperFaceUrl': downloadUrl,
  74:       'updatedAt': FieldValue.serverTimestamp(),
  75:     }, SetOptions(merge: true));
  76: 
  77:     if (mounted) {
  78:       ScaffoldMessenger.of(context).showSnackBar(
  79:         SnackBar(content: Text(_strings.settingsSaved)),
  80:       );
  81:     }
  82:   }
  83: 
  84:   // ---- D-10: Add operator ----
  85:   // SK006 fix: use a proper Firebase UID-based docId (email serves as lookup
  86:   // context, not docId). SK007 fix: add role dropdown (beta/munshi).
  87:   Future<void> _addOperator(String shopId) async {
  88:     final nameController = TextEditingController();
  89:     final emailController = TextEditingController();
  90:     var selectedRole = 'beta'; // Default to beta (nephew) per playbook
  91:     final result = await showDialog<bool>(
  92:       context: context,
  93:       builder: (ctx) => StatefulBuilder(
  94:         builder: (ctx, setDialogState) => AlertDialog(
  95:           title: Text(
  96:             _strings.settingsAddOperator,
  97:             style: TextStyle(fontFamily: YugmaFonts.devaBody),
  98:           ),
  99:           content: Column(
 100:             mainAxisSize: MainAxisSize.min,
 101:             children: [
 102:               // SK007 fix: role dropdown
 103:               DropdownButtonFormField<String>(
 104:                 value: selectedRole,
 105:                 decoration: InputDecoration(
 106:                   labelText: 'Role',
 107:                   border: OutlineInputBorder(
 108:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 109:                   ),
 110:                 ),
 111:                 items: const [
 112:                   DropdownMenuItem(value: 'beta', child: Text('Beta (à¤¬à¥‡à¤Ÿà¤¾)')),
 113:                   DropdownMenuItem(
 114:                       value: 'munshi', child: Text('Munshi (à¤®à¥à¤‚à¤¶à¥€)')),
 115:                 ],
 116:                 onChanged: (v) =>
 117:                     setDialogState(() => selectedRole = v ?? 'beta'),
 118:               ),
 119:               const SizedBox(height: YugmaSpacing.s3),
 120:               TextField(
 121:                 controller: nameController,
 122:                 onChanged: (_) => setDialogState(() {}),
 123:                 decoration: InputDecoration(
 124:                   labelText: 'Name',
 125:                   border: OutlineInputBorder(
 126:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 127:                   ),
 128:                 ),
 129:               ),
 130:               const SizedBox(height: YugmaSpacing.s2),
 131:               TextField(
 132:                 controller: emailController,
 133:                 keyboardType: TextInputType.emailAddress,
 134:                 onChanged: (_) => setDialogState(() {}),
 135:                 decoration: InputDecoration(
 136:                   labelText: 'Email',
 137:                   border: OutlineInputBorder(
 138:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 139:                   ),
 140:                 ),
 141:               ),
 142:             ],
 143:           ),
 144:           actions: [
 145:             TextButton(
 146:               onPressed: () => Navigator.of(ctx).pop(false),
 147:               child: Text(_strings.draftQtyHighCancel),
 148:             ),
 149:             ElevatedButton(
 150:               onPressed: (nameController.text.trim().isNotEmpty &&
 151:                           emailController.text.trim().isNotEmpty)
 152:                   ? () => Navigator.of(ctx).pop(true)
 153:                   : null,
 154:               style: ElevatedButton.styleFrom(
 155:                 backgroundColor: YugmaColors.primary,
 156:               ),
 157:               child: Text(
 158:                 _strings.settingsAddOperator,
 159:                 style: TextStyle(color: YugmaColors.textOnPrimary),
 160:               ),
 161:             ),
 162:           ],
 163:         ),
 164:       ), // StatefulBuilder
 165:     );
 166: 
 167:     // The ElevatedButton's onPressed is null when name/email are empty, so the
 168:     // dialog can only pop(true) when both fields are filled. The guard below
 169:     // is a defensive check only.
 170:     if (result == true &&
 171:         nameController.text.trim().isNotEmpty &&
 172:         emailController.text.trim().isNotEmpty) {
 173:       // SK006 fix: use a timestamp-based docId so auth lookup by UID works.
 174:       // The email is stored as a field for human reference, not as docId.
 175:       // When the operator signs in via Google, the signupNewOperator Cloud
 176:       // Function will create a proper doc keyed by their Firebase UID and
 177:       // issue {role, shopId} custom claims via Admin SDK.
 178:       // This pre-registration doc serves as an invitation marker.
 179:       //
 180:       // Codex r5 fix: normalize email to lowercase at write time. The
 181:       // signupNewOperator function lowercases the caller's Google token
 182:       // email before querying Firestore, and Firestore equality is
 183:       // case-sensitive â€” without normalization, "Rahul@gmail.com" in the
 184:       // invite never matches "rahul@gmail.com" from the callable. We keep
 185:       // the bhaiya's original casing in the SnackBar feedback so the UX
 186:       // does not appear to "correct" their typing.
 187:       final rawEmail = emailController.text.trim();
 188:       final invitedEmail = rawEmail.toLowerCase();
 189:       final operatorId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
 190:       await FirebaseFirestore.instance
 191:           .collection('shops')
 192:           .doc(shopId)
 193:           .collection('operators')
 194:           .doc(operatorId)
 195:           .set(<String, dynamic>{
 196:         'displayName': nameController.text.trim(),
 197:         'email': invitedEmail,
 198:         'role': selectedRole,
 199:         'status': 'pending_invite',
 200:         'addedAt': FieldValue.serverTimestamp(),
 201:         'shopId': shopId,
 202:       });
 203:       if (mounted) {
 204:         ScaffoldMessenger.of(context).showSnackBar(
 205:           SnackBar(
 206:             content: Text(
 207:               'à¤†à¤®à¤‚à¤¤à¥à¤°à¤£ à¤­à¥‡à¤œà¤¾ à¤—à¤¯à¤¾ â€” $rawEmail à¤•à¥‹ à¤¸à¤¾à¤‡à¤¨-à¤‡à¤¨ à¤•à¥‡ à¤¬à¤¾à¤¦ activate à¤¹à¥‹à¤—à¤¾',
 208:             ),
 209:           ),
 210:         );
 211:       }
 212:     }
 213:     nameController.dispose();
 214:     emailController.dispose();
 215:   }
 216: 
 217:   // ---- D-10: Remove operator ----
 218:   // SK008 fix: add confirmation dialog before destructive action.
 219:   Future<void> _removeOperator(String shopId, String operatorId) async {
 220:     final confirmed = await showDialog<bool>(
 221:       context: context,
 222:       builder: (ctx) => AlertDialog(
 223:         title: Text(
 224:           _strings.settingsRemoveOperator,
 225:           style: TextStyle(fontFamily: YugmaFonts.devaBody),
 226:         ),
 227:         content: Text(
 228:           _strings.settingsRemoveOperatorConfirm,
 229:           style: TextStyle(fontFamily: YugmaFonts.devaBody),
 230:         ),
 231:         actions: [
 232:           TextButton(
 233:             onPressed: () => Navigator.of(ctx).pop(false),
 234:             child: Text(_strings.draftQtyHighCancel),
 235:           ),
 236:           ElevatedButton(
 237:             onPressed: () => Navigator.of(ctx).pop(true),
 238:             style: ElevatedButton.styleFrom(
 239:               backgroundColor: YugmaColors.error,
 240:             ),
 241:             child: Text(
 242:               _strings.settingsRemoveOperator,
 243:               style: const TextStyle(color: Colors.white),
 244:             ),
 245:           ),
 246:         ],
 247:       ),
 248:     );
 249:     if (confirmed != true) return;
 250: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/customer_app/lib/features/project/draft_controller.dart apps/customer_app/lib/features/project/draft_list_screen.dart packages/lib_core/lib/src/repositories/project_repo.dart packages/lib_core/test/repositories/project_repo_test.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 429ms:
diff --git a/apps/customer_app/lib/features/project/draft_controller.dart b/apps/customer_app/lib/features/project/draft_controller.dart
index dee2d93..630c6df 100644
--- a/apps/customer_app/lib/features/project/draft_controller.dart
+++ b/apps/customer_app/lib/features/project/draft_controller.dart
@@ -77,7 +77,12 @@ class DraftController extends AsyncNotifier<DraftState> {
     final shopId = ref.read(shopIdProviderProvider).shopId;
     final firestore = FirebaseFirestore.instance;
 
-    // Query for existing draft projects by this customer.
+    // Query for the customer's active pre-commit project.
+    //
+    // A project moves from draft -> negotiating when the customer accepts a
+    // shopkeeper price proposal. It is still the customer's active "My List"
+    // and can be committed, but Firestore rules no longer allow line-item
+    // edits at that stage.
     debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');
     late final QuerySnapshot<Map<String, dynamic>> query;
     try {
@@ -86,7 +91,7 @@ class DraftController extends AsyncNotifier<DraftState> {
           .doc(shopId)
           .collection('projects')
           .where('customerUid', isEqualTo: user.uid)
-          .where('state', isEqualTo: 'draft')
+          .where('state', whereIn: ['draft', 'negotiating'])
           .orderBy('createdAt', descending: true)
           .limit(1)
           .get();
@@ -125,6 +130,14 @@ class DraftController extends AsyncNotifier<DraftState> {
   Future<bool> addSku(InventorySku sku) async {
     final current = await _currentOrBuild();
 
+    // After a price proposal is accepted the active project is negotiating.
+    // Customers can review and commit it, but cannot add new line items until
+    // an operator reverts it to draft.
+    if (current.project != null &&
+        current.project!.state != ProjectState.draft) {
+      return false;
+    }
+
     // Check if SKU is already in the draft.
     final alreadyExists =
         current.lineItems.any((item) => item.skuId == sku.skuId);
@@ -161,6 +174,7 @@ class DraftController extends AsyncNotifier<DraftState> {
   Future<void> removeLineItem(String lineItemId) async {
     final current = state.valueOrNull;
     if (current == null || current.project == null) return;
+    if (current.project!.state != ProjectState.draft) return;
 
     final updatedItems =
         current.lineItems.where((i) => i.lineItemId != lineItemId).toList();
@@ -189,6 +203,7 @@ class DraftController extends AsyncNotifier<DraftState> {
   Future<void> updateQuantity(String lineItemId, int newQuantity) async {
     final current = state.valueOrNull;
     if (current == null || current.project == null) return;
+    if (current.project!.state != ProjectState.draft) return;
     if (newQuantity < 1) return;
 
     final updatedItems = current.lineItems.map((item) {
@@ -219,6 +234,10 @@ class DraftController extends AsyncNotifier<DraftState> {
   Future<void> undoRemoveLineItem(LineItem item) async {
     final current = state.valueOrNull;
     if (current == null) return;
+    if (current.project != null &&
+        current.project!.state != ProjectState.draft) {
+      return;
+    }
 
     final updatedItems = [...current.lineItems, item];
 
diff --git a/apps/customer_app/lib/features/project/draft_list_screen.dart b/apps/customer_app/lib/features/project/draft_list_screen.dart
index 96234a6..3d1d7b1 100644
--- a/apps/customer_app/lib/features/project/draft_list_screen.dart
+++ b/apps/customer_app/lib/features/project/draft_list_screen.dart
@@ -134,9 +134,12 @@ class DraftListScreen extends ConsumerWidget {
     DraftState draftState,
   ) {
     final items = draftState.lineItems;
+    final canEditLineItems = draftState.project?.state == ProjectState.draft;
 
     return Column(
       children: [
+        if (!canEditLineItems)
+          _NegotiatedListBanner(theme: theme, strings: strings),
         Expanded(
           child: ListView.separated(
             padding: const EdgeInsets.all(YugmaSpacing.s4),
@@ -148,7 +151,9 @@ class DraftListScreen extends ConsumerWidget {
               // C3.2 AC #2: swipe-to-dismiss with undo snackbar.
               return Dismissible(
                 key: ValueKey(item.lineItemId),
-                direction: DismissDirection.endToStart,
+                direction: canEditLineItems
+                    ? DismissDirection.endToStart
+                    : DismissDirection.none,
                 background: Container(
                   alignment: Alignment.centerRight,
                   padding: const EdgeInsets.only(right: YugmaSpacing.s4),
@@ -160,6 +165,7 @@ class DraftListScreen extends ConsumerWidget {
                   ),
                 ),
                 onDismissed: (_) {
+                  if (!canEditLineItems) return;
                   HapticFeedback.mediumImpact();
                   final removedItem = item;
                   ref
@@ -189,54 +195,63 @@ class DraftListScreen extends ConsumerWidget {
                   item: item,
                   theme: theme,
                   strings: strings,
-                  onRemove: () {
-                    ref
-                        .read(draftControllerProvider.notifier)
-                        .removeLineItem(item.lineItemId);
-                  },
-                  onQuantityChanged: (qty) async {
-                    // C3.2 Edge #3: qty > 10 confirmation prompt.
-                    if (qty > 10) {
-                      final confirmed = await showDialog<bool>(
-                        context: context,
-                        builder: (_) => AlertDialog(
-                          title: Text(
-                            strings.draftQtyHighTitle,
-                            style: theme.h2Deva,
-                          ),
-                          content: Text(
-                            strings.draftQtyHighBody(qty, item.skuName),
-                            style: theme.bodyDeva,
-                          ),
-                          actions: [
-                            TextButton(
-                              onPressed: () => Navigator.of(context).pop(false),
-                              child: Text(
-                                strings.draftQtyHighCancel,
-                                style: TextStyle(
-                                  fontFamily: theme.fontFamilyDevanagariBody,
+                  canEdit: canEditLineItems,
+                  onRemove: canEditLineItems
+                      ? () {
+                          ref
+                              .read(draftControllerProvider.notifier)
+                              .removeLineItem(item.lineItemId);
+                        }
+                      : null,
+                  onQuantityChanged: canEditLineItems
+                      ? (qty) async {
+                          // C3.2 Edge #3: qty > 10 confirmation prompt.
+                          if (qty > 10) {
+                            final confirmed = await showDialog<bool>(
+                              context: context,
+                              builder: (_) => AlertDialog(
+                                title: Text(
+                                  strings.draftQtyHighTitle,
+                                  style: theme.h2Deva,
                                 ),
-                              ),
-                            ),
-                            TextButton(
-                              onPressed: () => Navigator.of(context).pop(true),
-                              child: Text(
-                                strings.draftQtyHighConfirm,
-                                style: TextStyle(
-                                  fontFamily: theme.fontFamilyDevanagariBody,
-                                  color: theme.shopPrimary,
+                                content: Text(
+                                  strings.draftQtyHighBody(qty, item.skuName),
+                                  style: theme.bodyDeva,
                                 ),
+                                actions: [
+                                  TextButton(
+                                    onPressed: () =>
+                                        Navigator.of(context).pop(false),
+                                    child: Text(
+                                      strings.draftQtyHighCancel,
+                                      style: TextStyle(
+                                        fontFamily:
+                                            theme.fontFamilyDevanagariBody,
+                                      ),
+                                    ),
+                                  ),
+                                  TextButton(
+                                    onPressed: () =>
+                                        Navigator.of(context).pop(true),
+                                    child: Text(
+                                      strings.draftQtyHighConfirm,
+                                      style: TextStyle(
+                                        fontFamily:
+                                            theme.fontFamilyDevanagariBody,
+                                        color: theme.shopPrimary,
+                                      ),
+                                    ),
+                                  ),
+                                ],
                               ),
-                            ),
-                          ],
-                        ),
-                      );
-                      if (confirmed != true) return;
-                    }
-                    ref
-                        .read(draftControllerProvider.notifier)
-                        .updateQuantity(item.lineItemId, qty);
-                  },
+                            );
+                            if (confirmed != true) return;
+                          }
+                          ref
+                              .read(draftControllerProvider.notifier)
+                              .updateQuantity(item.lineItemId, qty);
+                        }
+                      : null,
                 ),
               );
             },
@@ -344,15 +359,17 @@ class _DraftLineItemTile extends StatelessWidget {
     required this.item,
     required this.theme,
     required this.strings,
-    required this.onRemove,
-    required this.onQuantityChanged,
+    required this.canEdit,
+    this.onRemove,
+    this.onQuantityChanged,
   });
 
   final LineItem item;
   final YugmaThemeExtension theme;
   final AppStrings strings;
-  final VoidCallback onRemove;
-  final ValueChanged<int> onQuantityChanged;
+  final bool canEdit;
+  final VoidCallback? onRemove;
+  final ValueChanged<int>? onQuantityChanged;
 
   @override
   Widget build(BuildContext context) {
@@ -388,8 +405,8 @@ class _DraftLineItemTile extends StatelessWidget {
                 icon: Icons.remove,
                 theme: theme,
                 semanticLabel: 'Decrease quantity',
-                onTap: item.quantity > 1
-                    ? () => onQuantityChanged(item.quantity - 1)
+                onTap: canEdit && item.quantity > 1
+                    ? () => onQuantityChanged!(item.quantity - 1)
                     : null,
               ),
               Padding(
@@ -406,30 +423,63 @@ class _DraftLineItemTile extends StatelessWidget {
                 icon: Icons.add,
                 theme: theme,
                 semanticLabel: 'Increase quantity',
-                onTap: () => onQuantityChanged(item.quantity + 1),
+                onTap: canEdit
+                    ? () => onQuantityChanged!(item.quantity + 1)
+                    : null,
               ),
             ],
           ),
           // Remove button
-          IconButton(
-            icon: Icon(
-              Icons.close,
-              color: theme.shopTextMuted,
-              size: 20,
-              semanticLabel: 'Remove item',
-            ),
-            onPressed: onRemove,
-            constraints: BoxConstraints(
-              minWidth: theme.tapTargetMin,
-              minHeight: theme.tapTargetMin,
+          if (canEdit)
+            IconButton(
+              icon: Icon(
+                Icons.close,
+                color: theme.shopTextMuted,
+                size: 20,
+                semanticLabel: 'Remove item',
+              ),
+              onPressed: onRemove,
+              constraints: BoxConstraints(
+                minWidth: theme.tapTargetMin,
+                minHeight: theme.tapTargetMin,
+              ),
             ),
-          ),
         ],
       ),
     );
   }
 }
 
+class _NegotiatedListBanner extends StatelessWidget {
+  const _NegotiatedListBanner({
+    required this.theme,
+    required this.strings,
+  });
+
+  final YugmaThemeExtension theme;
+  final AppStrings strings;
+
+  @override
+  Widget build(BuildContext context) {
+    return Container(
+      width: double.infinity,
+      padding: const EdgeInsets.symmetric(
+        horizontal: YugmaSpacing.s4,
+        vertical: YugmaSpacing.s3,
+      ),
+      color: theme.shopAccent.withValues(alpha: 0.12),
+      child: Text(
+        strings.stateBadgeNegotiating,
+        style: theme.captionDeva.copyWith(
+          color: theme.shopAccent,
+          fontWeight: FontWeight.w700,
+        ),
+        textAlign: TextAlign.center,
+      ),
+    );
+  }
+}
+
 /// Small quantity +/- button.
 class _QuantityButton extends StatelessWidget {
   const _QuantityButton({
diff --git a/packages/lib_core/lib/src/repositories/project_repo.dart b/packages/lib_core/lib/src/repositories/project_repo.dart
index 4d946ae..2eebdfa 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -512,6 +512,14 @@ class ProjectRepo {
       }
 
       // Compute totalAmount from server-side line items (authoritative).
+      //
+      // Codex r6 fix: honour `finalPrice` when set (C3.3 negotiated price).
+      // Without this, committing a `negotiating` project (where the customer
+      // has accepted a shopkeeper's counter-offer via a price_proposal
+      // message) reverts the agreed total back to the catalog `unitPriceInr`
+      // — silently overwriting the negotiated discount. The LineItem model's
+      // `effectivePrice` getter is `finalPrice ?? unitPriceInr`; the
+      // server-side recompute here must mirror it.
       final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
       if (rawItems.isEmpty) {
         throw const ProjectRepoException(
@@ -523,8 +531,10 @@ class ProjectRepo {
       for (final raw in rawItems) {
         final item = raw as Map<String, dynamic>;
         final qty = (item['quantity'] as num?)?.toInt() ?? 1;
-        final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;
-        totalAmount += qty * price;
+        final unitPrice = (item['unitPriceInr'] as num?)?.toInt() ?? 0;
+        final finalPrice = (item['finalPrice'] as num?)?.toInt();
+        final effectivePrice = finalPrice ?? unitPrice;
+        totalAmount += qty * effectivePrice;
       }
       if (totalAmount <= 0) {
         throw ProjectRepoException(
diff --git a/packages/lib_core/test/repositories/project_repo_test.dart b/packages/lib_core/test/repositories/project_repo_test.dart
index 4c69fb7..a0147a7 100644
--- a/packages/lib_core/test/repositories/project_repo_test.dart
+++ b/packages/lib_core/test/repositories/project_repo_test.dart
@@ -204,6 +204,49 @@ void main() {
       expect((snap.data()!['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
     });
 
+    test('Codex r6 fix: commit honours finalPrice over unitPriceInr (C3.3)',
+        () async {
+      // Negotiating-state commit must preserve the customer-accepted
+      // counter-offer prices stored as `finalPrice` on individual line
+      // items. Previously the recompute used only `unitPriceInr`, which
+      // silently restored the catalog total and wiped the negotiated
+      // discount. Mirrors the LineItem model's effectivePrice contract
+      // (`finalPrice ?? unitPriceInr`).
+      final projectId = await seedDraftProject(
+        lineItems: [
+          // Negotiated down from 15000 to 12000.
+          {
+            'lineItemId': 'li-1',
+            'skuId': 'sku-1',
+            'skuName': 'शीशम अलमीरा',
+            'quantity': 2,
+            'unitPriceInr': 15000,
+            'finalPrice': 12000,
+          },
+          // Catalog price (no negotiation).
+          {
+            'lineItemId': 'li-2',
+            'skuId': 'sku-2',
+            'skuName': 'सागवान',
+            'quantity': 1,
+            'unitPriceInr': 22000,
+          },
+        ],
+        state: 'negotiating',
+      );
+
+      await repo.applyCustomerCommitPatch(
+        projectId,
+        const ProjectCustomerCommitPatch(),
+      );
+
+      final snap = await projectsCol.doc(projectId).get();
+      expect(snap.data()!['state'], 'committed');
+      // 2 * 12000 (negotiated) + 1 * 22000 (catalog) = 46000.
+      // The pre-fix code would have computed 2 * 15000 + 22000 = 52000.
+      expect(snap.data()!['totalAmount'], 46000);
+    });
+
     test('throws on non-existent Project', () async {
       expect(
         () => repo.applyCustomerCommitPatch(
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.indexes.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
{
  "indexes": [
    {
      "collectionGroup": "projects",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "customerUid", "order": "ASCENDING" },
        { "fieldPath": "updatedAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "projects",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "customerUid", "order": "ASCENDING" },
        { "fieldPath": "state", "order": "ASCENDING" },
        { "fieldPath": "createdAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "projects",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "state", "order": "ASCENDING" },
        { "fieldPath": "updatedAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "voiceNotes",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "attachmentType", "order": "ASCENDING" },
        { "fieldPath": "attachmentRefId", "order": "ASCENDING" },
        { "fieldPath": "recordedAt", "order": "DESCENDING" }
      ]
    },
    {
      "collectionGroup": "udhaarLedger",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "reminderOptInByBhaiya", "order": "ASCENDING" },
        { "fieldPath": "closedAt", "order": "ASCENDING" }
      ]
    },
    {
      "collectionGroup": "udhaarLedger",
      "queryScope": "COLLECTION",
      "fields": [
        { "fieldPath": "closedAt", "order": "ASCENDING" },
        { "fieldPath": "runningBalance", "order": "DESCENDING" }
      ]
    }
  ],
  "fieldOverrides": []
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"match /projects\\|lineItems\\|negotiating\" firestore.rules | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 472ms:
firestore.rules:506:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
firestore.rules:507:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
firestore.rules:525:      match /projects/{projectId} {
firestore.rules:575:                           'lineItems', 'lineItemsCount',
firestore.rules:591:        // that bypass them. Earlier states (draft, negotiating) are
firestore.rules:597:        // clients that bypass them. Earlier states (draft, negotiating,
firestore.rules:626:                              // (b) Draft-only commerce fields: lineItems + lineItemsCount + totalAmount.
firestore.rules:627:                              // lineItemsCount added per C3.2 AC #3 (denormalized on every draft
firestore.rules:629:                              // correct item count without reading the full lineItems array).
firestore.rules:632:                                    'lineItems', 'lineItemsCount', 'totalAmount', 'updatedAt'
firestore.rules:652:                           // (1) Price acceptance — draft|negotiating →
firestore.rules:653:                           //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
firestore.rules:654:                           //     which writes state='negotiating' from EITHER
firestore.rules:655:                           //     draft OR negotiating (subsequent re-propose).
firestore.rules:659:                           //     negotiating → negotiating.
firestore.rules:660:                           (request.resource.data.state == 'negotiating'
firestore.rules:661:                            && resource.data.state in ['draft', 'negotiating']
firestore.rules:663:                                 'state', 'lineItems', 'totalAmount', 'updatedAt'
firestore.rules:666:                           // (2) Commit — draft|negotiating → committed.
firestore.rules:669:                           //     Excludes lineItems (server-authoritative),
firestore.rules:776:                                 'negotiating', 'committed', 'paid',
firestore.rules:810:                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules | Select-Object -Skip 500 -First 240 | ForEach-Object {"{0,4}: {1}" -f ($global:fr=500+($global:frc=$global:frc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 517ms:
 501:       // ---------------------------------------------------------------------
 502:       // State-machine helper for Project transitions (SAD Â§9 + PRD C3.x)
 503:       // ---------------------------------------------------------------------
 504: 
 505:       function isValidProjectStateTransition(fromState, toState) {
 506:         return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
 507:             || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
 508:             || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled', 'draft'])
 509:             || (fromState == 'paid' && toState in ['delivering', 'closed'])
 510:             || (fromState == 'delivering' && toState in ['closed'])
 511:             || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
 512:       }
 513: 
 514:       // ---------------------------------------------------------------------
 515:       // /shops/{shopId}/projects/{projectId} â€” per PRD C3.1â€“C3.12, SAD Â§9
 516:       // Core commerce collection: project lifecycle from draft to closed.
 517:       // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
 518:       // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
 519:       // classes + CI import audit. At the rule layer we enforce:
 520:       //   1. Identity: who is writing (customer vs operator)
 521:       //   2. State machine: which transitions are valid for each role
 522:       //   3. shopId scoping + lifecycle freeze
 523:       // ---------------------------------------------------------------------
 524: 
 525:       match /projects/{projectId} {
 526:         // Read: customer sees only own projects; operator sees all.
 527:         // BE002 fix: restrict customer reads to their own projects to
 528:         // prevent PII leakage (phone, VPA, name) of other customers.
 529:         allow read: if isSignedIn()
 530:                     && (resource.data.customerUid == request.auth.uid
 531:                         || isShopOperator(shopId));
 532: 
 533:         // Create: customer creates draft. Anonymous or phone-verified.
 534:         // callerShopMatchesOrUnset: anonymous users (no claim) may create;
 535:         // authenticated users from another shop are blocked.
 536:         //
 537:         // Phase 5B hardening (PR #4):
 538:         //   1. customerId == auth.uid   â€” closes the customerUid/customerId
 539:         //      mismatch attack via REST API where one identity field bypassed
 540:         //      the partition check while the other tagged the doc to a victim.
 541:         //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
 542:         //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
 543:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
 544:         //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
 545:         //      upiTransactionId cannot be pre-set at create â€” they belong to
 546:         //      operator-update or system-patch flows. (Phase 7c additionally
 547:         //      locked lastMessagePreview/lastMessageAt out of operator
 548:         //      *update* â€” they are now writable only via the Admin SDK CF.)
 549:         //   3. amountReceivedByShop IS allowed at create but constrained to
 550:         //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
 551:         //      non-zero value at create is money-state pre-pollution and is
 552:         //      rejected; the Triple Zero invariant remains enforced at the
 553:         //      paid/closed state transitions in `allow update` below.
 554:         //   4. shopIsWritable(shopId) â€” Phase 5B r3 (Codex r2 #1).
 555:         //      Honours the ADR-013 lifecycle freeze for anonymous callers
 556:         //      too. Previously omitted on the (incorrect) premise that
 557:         //      shopIsWritable's internal get() required the caller's
 558:         //      shopId claim â€” it does not. Without this gate, an anonymous
 559:         //      caller could create projects in a missing or deactivated
 560:         //      shop, bypassing the documented write-freeze.
 561:         allow create: if isSignedIn()
 562:                       && shopIdMatches(shopId)
 563:                       && callerShopMatchesOrUnset(shopId)
 564:                       && shopIsWritable(shopId)
 565:                       && request.resource.data.customerUid == request.auth.uid
 566:                       && request.resource.data.customerId == request.auth.uid
 567:                       && request.resource.data.state == 'draft'
 568:                       && (
 569:                         !('amountReceivedByShop' in request.resource.data)
 570:                         || request.resource.data.amountReceivedByShop == 0
 571:                       )
 572:                       && request.resource.data.keys().hasOnly([
 573:                            'projectId', 'shopId', 'customerUid', 'customerId',
 574:                            'state', 'totalAmount', 'amountReceivedByShop',
 575:                            'lineItems', 'lineItemsCount',
 576:                            'unreadCountForCustomer', 'unreadCountForShopkeeper',
 577:                            'occasion', 'customerDisplayName', 'customerPhone',
 578:                            'createdAt', 'updatedAt'
 579:                          ]);
 580: 
 581:         // Update: partitioned by identity + state machine + field restriction.
 582:         // SEC004 fix: customer updates are now field-restricted via
 583:         // affectedKeys().hasOnly() to prevent REST API bypass of Dart
 584:         // typed-patch classes. Without this, a malicious client could set
 585:         // totalAmount: 0 via the Firebase REST API.
 586:         //
 587:         // Â§15.1.B Triple Zero invariant â€” the close-state predicate.
 588:         // Whenever a project transitions into (or remains in) `closed`,
 589:         // amountReceivedByShop MUST equal totalAmount. The Dart typed
 590:         // patches enforce this client-side; this rule blocks REST clients
 591:         // that bypass them. Earlier states (draft, negotiating) are
 592:         // allowed to have the values diverge transiently.
 593:         // Â§15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
 594:         // Whenever a project transitions into (or remains in) `paid` or
 595:         // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
 596:         // typed patches enforce this client-side; this rule blocks REST
 597:         // clients that bypass them. Earlier states (draft, negotiating,
 598:         // committed, awaiting_verification) are allowed to have the values
 599:         // diverge transiently.
 600:         allow update: if isSignedIn()
 601:                       && shopIsWritable(shopId)
 602:                       && (
 603:                         !(request.resource.data.state in ['paid', 'closed'])
 604:                         || request.resource.data.amountReceivedByShop
 605:                              == request.resource.data.totalAmount
 606:                       )
 607:                       && (
 608:                         // --- Customer updates ---
 609:                         // Customer can update ONLY customer-partition fields.
 610:                         // Field allowlist enforces the partition discipline at
 611:                         // the security-rule layer, not just the Dart layer.
 612:                         (resource.data.customerUid == request.auth.uid
 613:                          && (
 614:                            // Customer same-state writes â€” three sub-branches.
 615:                            (request.resource.data.state == resource.data.state
 616:                             && (
 617:                               // (a) General metadata: allowed in any state.
 618:                               //     customerVpa is NOT here â€” it travels with
 619:                               //     the awaiting_verification UPI claim only.
 620:                               request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 621:                                 'occasion', 'unreadCountForCustomer',
 622:                                 'updatedAt', 'customerDisplayName',
 623:                                 'customerPhone'
 624:                               ])
 625:                               ||
 626:                               // (b) Draft-only commerce fields: lineItems + lineItemsCount + totalAmount.
 627:                               // lineItemsCount added per C3.2 AC #3 (denormalized on every draft
 628:                               // edit so downstream consumers like CommsChannelWhatsApp show the
 629:                               // correct item count without reading the full lineItems array).
 630:                               (resource.data.state == 'draft'
 631:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 632:                                     'lineItems', 'lineItemsCount', 'totalAmount', 'updatedAt'
 633:                                   ]))
 634:                               ||
 635:                               // (c) Phase 3 COD same-state branch: customer
 636:                               //     self-tags COD on a committed project.
 637:                               //     Stays in committed; only paymentMethod
 638:                               //     flips, and only to 'cod'. Mirrors the
 639:                               //     Dart applyCustomerCodPatch surface.
 640:                               (resource.data.state == 'committed'
 641:                                && request.resource.data.paymentMethod == 'cod'
 642:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 643:                                     'paymentMethod', 'updatedAt'
 644:                                   ]))
 645:                             ))
 646:                            ||
 647:                            // State transitions: each target gets its own branch
 648:                            // with a narrow hasOnly allowlist mirroring the
 649:                            // corresponding Dart typed patch. Phase 3: customer
 650:                            // can NEVER write paid, delivering, or closed.
 651: 
 652:                            // (1) Price acceptance â€” draft|negotiating â†’
 653:                            //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
 654:                            //     which writes state='negotiating' from EITHER
 655:                            //     draft OR negotiating (subsequent re-propose).
 656:                            //     Uses an explicit source-state check rather
 657:                            //     than the global state-machine helper, because
 658:                            //     the helper intentionally does not include
 659:                            //     negotiating â†’ negotiating.
 660:                            (request.resource.data.state == 'negotiating'
 661:                             && resource.data.state in ['draft', 'negotiating']
 662:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 663:                                  'state', 'lineItems', 'totalAmount', 'updatedAt'
 664:                                ]))
 665:                            ||
 666:                            // (2) Commit â€” draft|negotiating â†’ committed.
 667:                            //     Mirrors applyCustomerCommitPatch (computes
 668:                            //     totalAmount from server-side line items).
 669:                            //     Excludes lineItems (server-authoritative),
 670:                            //     paymentMethod, customerVpa,
 671:                            //     amountReceivedByShop, paidAt.
 672:                            //
 673:                            //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
 674:                            //     is the OTP-at-commit gate (Five Truths #2 â€”
 675:                            //     "Anon â†’ Phone OTP at commit â†’ silent
 676:                            //     forever"). Without it, an anonymous caller
 677:                            //     who created a draft via the Phase 5B path
 678:                            //     could immediately commit it via REST,
 679:                            //     bypassing the OTP requirement that the Dart
 680:                            //     applyCustomerCommitPatch enforces
 681:                            //     client-side. The check is defensive against
 682:                            //     REST clients that bypass Dart.
 683:                            (request.resource.data.state == 'committed'
 684:                             && isPhoneVerified()
 685:                             && isValidProjectStateTransition(
 686:                                  resource.data.state,
 687:                                  request.resource.data.state
 688:                                )
 689:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 690:                                  'state', 'totalAmount',
 691:                                  'customerPhone', 'committedAt',
 692:                                  'customerDisplayName', 'updatedAt'
 693:                                ]))
 694:                            ||
 695:                            // (3) UPI / bank-transfer claim â€” committed â†’
 696:                            //     awaiting_verification. Mirrors
 697:                            //     applyCustomerPaymentPatch (UPI) +
 698:                            //     applyCustomerBankTransferPatch.
 699:                            //     paymentMethod must be in {upi,bank_transfer};
 700:                            //     cod has its own same-state branch above.
 701:                            (request.resource.data.state == 'awaiting_verification'
 702:                             && isValidProjectStateTransition(
 703:                                  resource.data.state,
 704:                                  request.resource.data.state
 705:                                )
 706:                             && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
 707:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 708:                                  'state', 'paymentMethod', 'customerVpa', 'updatedAt'
 709:                                ]))
 710:                            ||
 711:                            // (4) Cancel â€” anything reachable â†’ cancelled.
 712:                            //     Mirrors applyCustomerCancelPatch.
 713:                            //     Dart writes only {state: 'cancelled'} + repo
 714:                            //     adds updatedAt. No audit fields today.
 715:                            (request.resource.data.state == 'cancelled'
 716:                             && isValidProjectStateTransition(
 717:                                  resource.data.state,
 718:                                  request.resource.data.state
 719:                                )
 720:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 721:                                  'state', 'updatedAt'
 722:                                ]))
 723:                          ))
 724:                         ||
 725:                         // --- Operator updates ---
 726:                         // Allowed fields: ProjectOperatorPatch + revert fields.
 727:                         // Identity fields (projectId, customerId, shopId, customerUid) frozen.
 728:                         //
 729:                         // Phase 7c: lastMessagePreview / lastMessageAt are NO LONGER
 730:                         // in this allowlist. Those fields are system-owned and
 731:                         // written exclusively by the updateMessagePreview Cloud
 732:                         // Function via the Admin SDK (Phase 7a). The
 733:                         // shopkeeper_chat_screen.dart client write was removed
 734:                         // in Phase 7b.
 735:                         //
 736:                         // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
 737:                         // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
 738:                         (isShopOperator(shopId)
 739:                          && request.resource.data.shopId == resource.data.shopId
 740:                          && request.resource.data.customerUid == resource.data.customerUid

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/customer_app/lib/routes/router.dart apps/customer_app/lib/features/shop/customer_presence_provider.dart packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart packages/lib_core/lib/src/components/browse/sku_detail_card.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:
diff --git a/apps/customer_app/lib/features/shop/customer_presence_provider.dart b/apps/customer_app/lib/features/shop/customer_presence_provider.dart
new file mode 100644
index 0000000..a51d402
--- /dev/null
+++ b/apps/customer_app/lib/features/shop/customer_presence_provider.dart
@@ -0,0 +1,86 @@
+import 'package:cloud_firestore/cloud_firestore.dart';
+import 'package:flutter_riverpod/flutter_riverpod.dart';
+import 'package:lib_core/lib_core.dart';
+
+/// Customer-facing projection of the shopkeeper presence fields on Shop.
+class CustomerPresenceState {
+  /// Creates a customer-facing shopkeeper presence state.
+  const CustomerPresenceState({
+    required this.status,
+    required this.message,
+    required this.returnTime,
+    required this.absenceVoiceNoteRef,
+    required this.absenceVoiceNoteDuration,
+  });
+
+  /// Shopkeeper availability status.
+  final String status;
+
+  /// Human-readable status message set by the shopkeeper app.
+  final String message;
+
+  /// Optional expected return time text.
+  final String returnTime;
+
+  /// Firebase Storage path for the absence voice note, if available.
+  final String? absenceVoiceNoteRef;
+
+  /// Duration of the absence voice note in seconds.
+  final int absenceVoiceNoteDuration;
+
+  /// Whether an absence voice note can be played.
+  bool get hasAbsenceVoiceNote =>
+      absenceVoiceNoteRef != null && absenceVoiceNoteRef!.isNotEmpty;
+
+  /// Default state when the shopkeeper is available or data is missing.
+  static const available = CustomerPresenceState(
+    status: 'available',
+    message: '',
+    returnTime: '',
+    absenceVoiceNoteRef: null,
+    absenceVoiceNoteDuration: 0,
+  );
+}
+
+/// Streams the current shopkeeper presence state for customer UI surfaces.
+final customerPresenceProvider =
+    StreamProvider.autoDispose<CustomerPresenceState>((ref) {
+  final shopId = ref.read(shopIdProviderProvider).shopId;
+
+  return FirebaseFirestore.instance
+      .collection('shops')
+      .doc(shopId)
+      .snapshots()
+      .map((snap) {
+    final data = snap.data();
+    if (data == null) return CustomerPresenceState.available;
+
+    final status = data['presenceStatus'] as String? ?? 'available';
+    if (status.isEmpty || status == 'available') {
+      return CustomerPresenceState.available;
+    }
+
+    // Absence voice notes are only meaningful for statuses that represent a
+    // genuine absence — 'away' and 'event_today'. 'busyWithCustomer' is a
+    // transient in-shop state; exposing a stale absence ref recorded from a
+    // prior away session would play misleading audio under the busy banner.
+    // Values must match the shopkeeper-side presenceStatus enum member names.
+    // The shopkeeper enum uses 'atEvent' (Dart enum name convention),
+    // not 'event_today'; using the wrong key silently suppressed event-day
+    // absence voice notes for customers.
+    const absenceStatuses = {'away', 'atEvent'};
+    final supportsAbsenceNote = absenceStatuses.contains(status);
+
+    return CustomerPresenceState(
+      status: status,
+      message: data['presenceMessage'] as String? ?? '',
+      returnTime: data['presenceReturnTime'] as String? ?? '',
+      absenceVoiceNoteRef: supportsAbsenceNote
+          ? data['absenceVoiceNoteRef'] as String?
+          : null,
+      absenceVoiceNoteDuration: supportsAbsenceNote
+          ? (data['absenceVoiceNoteDuration'] as num?)?.toInt() ?? 0
+          : 0,
+    );
+  });
+});
diff --git a/apps/customer_app/lib/routes/router.dart b/apps/customer_app/lib/routes/router.dart
index ec4d41a..f0a20c3 100644
--- a/apps/customer_app/lib/routes/router.dart
+++ b/apps/customer_app/lib/routes/router.dart
@@ -27,17 +27,22 @@
 //   /project/:projectId → bypass landing, go to Project view (future sprint)
 // =============================================================================
 
+import 'dart:async';
+
 import 'package:flutter/material.dart';
 import 'package:flutter/services.dart';
 import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:go_router/go_router.dart';
 import 'package:lib_core/lib_core.dart';
+import 'package:share_plus/share_plus.dart';
 
 import 'package:customer_app/features/chat/customer_chat_screen.dart';
+import 'package:customer_app/features/chat/voice_playback_controller.dart';
 import 'package:customer_app/features/onboarding/onboarding_controller.dart';
 import 'package:customer_app/features/onboarding/splash_screen.dart';
 import 'package:customer_app/features/orders/order_detail_screen.dart';
 import 'package:customer_app/features/orders/order_list_screen.dart';
+import 'package:customer_app/features/shop/customer_presence_provider.dart';
 import 'package:customer_app/features/shop/deactivation_banner.dart';
 import 'package:customer_app/features/shop/presence_banner.dart';
 import 'package:customer_app/features/project/commit_screen.dart';
@@ -75,6 +80,73 @@ CustomTransitionPage<void> _buildTransitionPage({
   );
 }
 
+void _playVoiceNoteRef(
+  WidgetRef ref, {
+  required String voiceNoteId,
+  required String audioStorageRef,
+  required int durationSeconds,
+}) {
+  if (voiceNoteId.isEmpty || audioStorageRef.isEmpty) return;
+  unawaited(ref.read(voicePlaybackProvider.notifier).play(
+        voiceNoteId: voiceNoteId,
+        audioStorageRef: audioStorageRef,
+        durationSeconds: durationSeconds,
+      ));
+}
+
+void _playGreetingVoiceNote(WidgetRef ref, OnboardingState data) {
+  final greetingId = data.themeTokens.greetingVoiceNoteId;
+  if (greetingId.isEmpty) return;
+
+  final shopId = ref.read(shopIdProviderProvider).shopId;
+  _playVoiceNoteRef(
+    ref,
+    voiceNoteId: greetingId,
+    audioStorageRef: 'shops/$shopId/voice_notes/$greetingId.m4a',
+    durationSeconds: 0,
+  );
+}
+
+void _playPresenceOrGreetingVoiceNote(
+  WidgetRef ref,
+  CustomerPresenceState presence,
+  OnboardingState data,
+) {
+  final absenceRef = presence.absenceVoiceNoteRef;
+  if (presence.hasAbsenceVoiceNote && absenceRef != null) {
+    _playVoiceNoteRef(
+      ref,
+      voiceNoteId: absenceRef,
+      audioStorageRef: absenceRef,
+      durationSeconds: presence.absenceVoiceNoteDuration,
+    );
+    return;
+  }
+
+  _playGreetingVoiceNote(ref, data);
+}
+
+Future<void> _addSkuToDraft(
+  BuildContext context,
+  WidgetRef ref,
+  InventorySku sku,
+  AppStrings strings, {
+  bool navigateToDraft = false,
+}) async {
+  final added = await ref.read(draftControllerProvider.notifier).addSku(sku);
+  if (!context.mounted) return;
+
+  if (added) {
+    ScaffoldMessenger.of(context).showSnackBar(
+      SnackBar(content: Text(strings.addedToList)),
+    );
+  }
+
+  if (navigateToDraft) {
+    context.push('/draft');
+  }
+}
+
 final routerProvider = Provider<GoRouter>((ref) {
   final onboarding = ref.watch(onboardingControllerProvider);
 
@@ -132,6 +204,9 @@ final routerProvider = Provider<GoRouter>((ref) {
               // Featured products for carousel + grid.
               final featuredProducts =
                   innerRef.watch(allActiveSkusProvider).valueOrNull ?? const [];
+              final presence =
+                  innerRef.watch(customerPresenceProvider).valueOrNull ??
+                      CustomerPresenceState.available;
 
               // C3.12: Build deactivation banner if shop is not active.
               final lifecycle = data.shop.shopLifecycle;
@@ -145,10 +220,19 @@ final routerProvider = Provider<GoRouter>((ref) {
                 );
               }
 
-              // B1.9: Presence banner (defaults to available — hidden).
+              // B1.9: Presence banner (hidden when available).
               final presenceBanner = PresenceBanner(
-                presenceStatus: 'available',
-                presenceMessage: '',
+                presenceStatus: presence.status,
+                presenceMessage: presence.message,
+                returnTime: presence.returnTime,
+                hasAwayVoiceNote: presence.hasAbsenceVoiceNote,
+                onPlayVoiceNote: presence.hasAbsenceVoiceNote
+                    ? () => _playPresenceOrGreetingVoiceNote(
+                          innerRef,
+                          presence,
+                          data,
+                        )
+                    : null,
                 strings: data.strings,
               );
 
@@ -156,9 +240,13 @@ final routerProvider = Provider<GoRouter>((ref) {
                 onShortlistTap: (occasionTag) {
                   context.push('/shortlist/$occasionTag');
                 },
-                onGreetingPlay: () {},
+                onGreetingPlay: () => _playGreetingVoiceNote(innerRef, data),
                 autoPlayGreeting: false,
-                onPresenceVoiceNote: () {},
+                onPresenceVoiceNote: () => _playPresenceOrGreetingVoiceNote(
+                  innerRef,
+                  presence,
+                  data,
+                ),
                 previewShortlists: previews,
                 strings: data.strings,
                 hasGreetingVoiceNote:
@@ -183,12 +271,18 @@ final routerProvider = Provider<GoRouter>((ref) {
                 shopLifecycle: lifecycle.name,
                 dpdpRetentionUntil: data.shop.dpdpRetentionUntil,
                 onDeactivationFaqTap: () => context.push('/deactivation-faq'),
-                presenceStatus: 'available',
-                presenceMessage: '',
+                presenceStatus: presence.status,
+                presenceMessage: presence.message,
                 deactivationBanner: deactivationBanner,
                 presenceBanner: presenceBanner,
                 featuredProducts: featuredProducts,
                 onProductTap: (skuId) => context.push('/sku/$skuId'),
+                onWishlistTap: (sku) => _addSkuToDraft(
+                  context,
+                  innerRef,
+                  sku,
+                  data.strings,
+                ),
               );
             },
           );
@@ -250,6 +344,9 @@ final routerProvider = Provider<GoRouter>((ref) {
                   shellRef.watch(onboardingControllerProvider);
               final data = shellOnboarding.valueOrNull;
               if (data == null) return child;
+              final presence =
+                  shellRef.watch(customerPresenceProvider).valueOrNull ??
+                      CustomerPresenceState.available;
               return Scaffold(
                 backgroundColor: Colors.transparent,
                 body: child,
@@ -257,8 +354,13 @@ final routerProvider = Provider<GoRouter>((ref) {
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     ShopkeeperPresenceDock(
-                      onVoiceNote: () {},
+                      onVoiceNote: () => _playPresenceOrGreetingVoiceNote(
+                        shellRef,
+                        presence,
+                        data,
+                      ),
                       strings: data.strings,
+                      presenceStatus: presence.status,
                       onMyListTap: () => context.go('/draft'),
                       onOrdersTap: () => context.go('/orders'),
                       onUdhaarTap: () => context.go('/udhaar'),
@@ -574,12 +676,13 @@ final routerProvider = Provider<GoRouter>((ref) {
                           workingLightPhotoUrl: workingUrl,
                           onAddToList: () async {
                             HapticFeedback.lightImpact();
-                            await innerRef
-                                .read(draftControllerProvider.notifier)
-                                .addSku(sku);
-                            if (context.mounted) {
-                              context.push('/draft');
-                            }
+                            await _addSkuToDraft(
+                              context,
+                              innerRef,
+                              sku,
+                              data.strings,
+                              navigateToDraft: true,
+                            );
                           },
                           onTalkToBhaiya: () async {
                             HapticFeedback.lightImpact();
@@ -598,6 +701,20 @@ final routerProvider = Provider<GoRouter>((ref) {
                               }
                             }
                           },
+                          onShare: () {
+                            final shareText = [
+                              data.themeTokens.brandName,
+                              sku.nameDevanagari,
+                              '\u20B9${formatInr(sku.basePrice)}',
+                            ].where((line) => line.isNotEmpty).join('\n');
+                            unawaited(Share.share(shareText));
+                          },
+                          onToggleWishlist: () => _addSkuToDraft(
+                            context,
+                            innerRef,
+                            sku,
+                            data.strings,
+                          ),
                         );
                       },
                     );
diff --git a/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart b/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart
index e37b570..bdf830a 100644
--- a/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart
+++ b/packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart
@@ -66,6 +66,7 @@ class BharosaLanding extends StatefulWidget {
   final Widget? presenceBanner;
   final List<InventorySku> featuredProducts;
   final void Function(String skuId)? onProductTap;
+  final void Function(InventorySku sku)? onWishlistTap;
 
   const BharosaLanding({
     super.key,
@@ -92,6 +93,7 @@ class BharosaLanding extends StatefulWidget {
     this.presenceBanner,
     this.featuredProducts = const [],
     this.onProductTap,
+    this.onWishlistTap,
   });
 
   @override
@@ -231,6 +233,7 @@ class _BharosaLandingState extends State<BharosaLanding>
               ShopkeeperPresenceDock(
                 onVoiceNote: widget.onPresenceVoiceNote,
                 strings: widget.strings,
+                presenceStatus: widget.presenceStatus,
                 onMyListTap: widget.onMyListTap,
                 onOrdersTap: widget.onOrdersTap,
                 onUdhaarTap: widget.onUdhaarTap,
@@ -824,6 +827,9 @@ class _BharosaLandingState extends State<BharosaLanding>
                       product: product,
                       width: tileWidth,
                       theme: theme,
+                      onWishlistTap: widget.onWishlistTap == null
+                          ? null
+                          : () => widget.onWishlistTap!(product),
                       onTap: () {
                         HapticFeedback.lightImpact();
                         widget.onProductTap?.call(product.skuId);
@@ -1076,12 +1082,14 @@ class _ProductCard extends StatelessWidget {
   final double width;
   final YugmaThemeExtension theme;
   final VoidCallback onTap;
+  final VoidCallback? onWishlistTap;
 
   const _ProductCard({
     required this.product,
     required this.width,
     required this.theme,
     required this.onTap,
+    this.onWishlistTap,
   });
 
   @override
@@ -1090,10 +1098,6 @@ class _ProductCard extends StatelessWidget {
         ? product.fallbackPhotoUrls.first
         : null;
 
-    // Calculate fake MRP (20-30% higher) for strikethrough effect
-    final mrp = (product.basePrice * 1.25).round();
-    final discountPct = (((mrp - product.basePrice) / mrp) * 100).round();
-
     return GestureDetector(
       onTap: onTap,
       child: Container(
@@ -1124,56 +1128,32 @@ class _ProductCard extends StatelessWidget {
                     )
                   else
                     _imagePlaceholder(),
-
-                  // Discount badge — top-left (like Flipkart)
-                  Positioned(
-                    top: 8,
-                    left: 8,
-                    child: Container(
-                      padding: const EdgeInsets.symmetric(
-                        horizontal: 6,
-                        vertical: 3,
-                      ),
-                      decoration: BoxDecoration(
-                        color: const Color(0xFF388E3C),
-                        borderRadius: BorderRadius.circular(4),
-                      ),
-                      child: Text(
-                        '$discountPct% OFF',
-                        style: const TextStyle(
-                          fontFamily: 'DM Mono',
-                          fontSize: 9,
-                          color: Colors.white,
-                          fontWeight: FontWeight.w700,
-                        ),
-                      ),
-                    ),
-                  ),
-
-                  // Wishlist heart — top-right (like Godrej Interio)
-                  Positioned(
-                    top: 6,
-                    right: 6,
-                    child: Container(
-                      width: 32,
-                      height: 32,
-                      decoration: BoxDecoration(
+                  if (onWishlistTap != null)
+                    Positioned(
+                      top: 6,
+                      right: 6,
+                      child: Material(
                         color: Colors.white,
-                        shape: BoxShape.circle,
-                        boxShadow: [
-                          BoxShadow(
-                            color: Colors.black.withValues(alpha: 0.1),
-                            blurRadius: 4,
+                        shape: const CircleBorder(),
+                        elevation: 1,
+                        child: InkWell(
+                          customBorder: const CircleBorder(),
+                          onTap: () {
+                            HapticFeedback.lightImpact();
+                            onWishlistTap!();
+                          },
+                          child: SizedBox(
+                            width: 32,
+                            height: 32,
+                            child: Icon(
+                              Icons.favorite_border_rounded,
+                              size: 16,
+                              color: theme.shopTextMuted,
+                            ),
                           ),
-                        ],
-                      ),
-                      child: Icon(
-                        Icons.favorite_border_rounded,
-                        size: 16,
-                        color: theme.shopTextMuted,
+                        ),
                       ),
                     ),
-                  ),
                 ],
               ),
             ),
@@ -1198,7 +1178,7 @@ class _ProductCard extends StatelessWidget {
                     overflow: TextOverflow.ellipsis,
                   ),
                   const SizedBox(height: 6),
-                  // Price row — selling price + MRP strikethrough
+                  // Price row
                   Row(
                     crossAxisAlignment: CrossAxisAlignment.baseline,
                     textBaseline: TextBaseline.alphabetic,
@@ -1213,18 +1193,6 @@ class _ProductCard extends StatelessWidget {
                           letterSpacing: -0.3,
                         ),
                       ),
-                      const SizedBox(width: 6),
-                      // MRP strikethrough
-                      Text(
-                        '\u20B9${_BharosaLandingState._formatPrice(mrp)}',
-                        style: TextStyle(
-                          fontFamily: YugmaFonts.mono,
-                          fontSize: 11,
-                          color: theme.shopTextMuted,
-                          decoration: TextDecoration.lineThrough,
-                          decorationColor: theme.shopTextMuted,
-                        ),
-                      ),
                     ],
                   ),
                   const SizedBox(height: 4),
@@ -1238,7 +1206,7 @@ class _ProductCard extends StatelessWidget {
                     ),
                   ),
                   const SizedBox(height: 6),
-                  // "Free delivery" tag (like Amazon/Flipkart)
+                  // Delivery tag
                   Row(
                     children: [
                       Icon(
@@ -1248,7 +1216,7 @@ class _ProductCard extends StatelessWidget {
                       ),
                       const SizedBox(width: 4),
                       Text(
-                        '\u092B\u094D\u0930\u0940 \u0921\u093F\u0932\u0940\u0935\u0930\u0940',
+                        '\u0918\u0930 \u092A\u0930 \u0921\u093F\u0932\u0940\u0935\u0930\u0940',
                         style: TextStyle(
                           fontFamily: theme.fontFamilyDevanagariBody,
                           fontSize: 10,
diff --git a/packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart b/packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart
index 2fe130b..d5f27f4 100644
--- a/packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart
+++ b/packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart
@@ -33,10 +33,15 @@ class ShopkeeperPresenceDock extends StatelessWidget {
   /// Locale strings for status labels.
   final AppStrings strings;
 
+  /// Current shopkeeper presence status. Values mirror the shopkeeper app:
+  /// available, away, busyWithCustomer, atEvent.
+  final String presenceStatus;
+
   const ShopkeeperPresenceDock({
     super.key,
     required this.onVoiceNote,
     required this.strings,
+    this.presenceStatus = 'available',
     this.onMyListTap,
     this.onOrdersTap,
     this.onUdhaarTap,
@@ -45,6 +50,7 @@ class ShopkeeperPresenceDock extends StatelessWidget {
   @override
   Widget build(BuildContext context) {
     final theme = context.yugmaTheme;
+    final statusColor = _statusColor(theme);
 
     return Container(
       padding: const EdgeInsets.symmetric(
@@ -77,7 +83,7 @@ class ShopkeeperPresenceDock extends StatelessWidget {
                   width: 12,
                   height: 12,
                   decoration: BoxDecoration(
-                    color: const Color(0xFF3D5C2A), // success green
+                    color: statusColor,
                     shape: BoxShape.circle,
                     border: Border.all(
                       color: theme.shopSurface,
@@ -105,7 +111,7 @@ class ShopkeeperPresenceDock extends StatelessWidget {
                 ),
                 const SizedBox(height: 2),
                 Text(
-                  strings.presenceStatusAvailable,
+                  _statusLabel,
                   style: TextStyle(
                     fontFamily: theme.fontFamilyDevanagariBody,
                     fontSize: theme.isElderTier ? 13 : 12,
@@ -162,6 +168,19 @@ class ShopkeeperPresenceDock extends StatelessWidget {
       ),
     );
   }
+
+  String get _statusLabel => switch (presenceStatus) {
+        'away' => strings.presenceAway,
+        'busyWithCustomer' => strings.presenceBusyWithCustomer,
+        'atEvent' => strings.presenceAtEvent,
+        _ => strings.presenceStatusAvailable,
+      };
+
+  Color _statusColor(YugmaThemeExtension theme) => switch (presenceStatus) {
+        'away' || 'atEvent' => theme.shopAccent,
+        'busyWithCustomer' => YugmaColors.info,
+        _ => YugmaColors.success,
+      };
 }
 
 /// Compact icon button for dock navigation targets.
diff --git a/packages/lib_core/lib/src/components/browse/sku_detail_card.dart b/packages/lib_core/lib/src/components/browse/sku_detail_card.dart
index 6fb57df..1e7da7c 100644
--- a/packages/lib_core/lib/src/components/browse/sku_detail_card.dart
+++ b/packages/lib_core/lib/src/components/browse/sku_detail_card.dart
@@ -3,7 +3,7 @@
 //
 // Layout:
 //   1. Image gallery with page dots (swipe between photos)
-//   2. Price section: selling price + MRP strikethrough + discount badge
+//   2. Price section: current selling price
 //   3. Product name + description
 //   4. Specs table (dimensions, material, warranty)
 //   5. Delivery & trust signals
@@ -29,6 +29,8 @@ class SkuDetailCard extends StatefulWidget {
   final String? workingLightPhotoUrl;
   final VoidCallback? onAddToList;
   final VoidCallback? onTalkToBhaiya;
+  final VoidCallback? onShare;
+  final VoidCallback? onToggleWishlist;
 
   const SkuDetailCard({
     super.key,
@@ -38,6 +40,8 @@ class SkuDetailCard extends StatefulWidget {
     this.workingLightPhotoUrl,
     this.onAddToList,
     this.onTalkToBhaiya,
+    this.onShare,
+    this.onToggleWishlist,
   });
 
   @override
@@ -69,10 +73,6 @@ class _SkuDetailCardState extends State<SkuDetailCard> {
     final sku = widget.sku;
     final images = _imageUrls;
 
-    // MRP calculation (25% markup for display)
-    final mrp = (sku.basePrice * 1.25).round();
-    final discountPct = (((mrp - sku.basePrice) / mrp) * 100).round();
-
     return Scaffold(
       backgroundColor: Colors.white,
       body: Column(
@@ -87,7 +87,7 @@ class _SkuDetailCardState extends State<SkuDetailCard> {
                   _buildImageGallery(theme, images),
 
                   // ── 2. PRICE SECTION ──
-                  _buildPriceSection(theme, sku, mrp, discountPct),
+                  _buildPriceSection(theme, sku),
 
                   // Divider
                   Divider(height: 1, color: theme.shopDivider),
@@ -187,48 +187,52 @@ class _SkuDetailCardState extends State<SkuDetailCard> {
         ),
 
         // Share button — top-right
-        Positioned(
-          top: MediaQuery.of(context).padding.top + 8,
-          right: 8,
-          child: Material(
-            color: Colors.white.withValues(alpha: 0.9),
-            shape: const CircleBorder(),
-            elevation: 2,
-            child: InkWell(
-              customBorder: const CircleBorder(),
-              onTap: () {
-                HapticFeedback.lightImpact();
-              },
-              child: const SizedBox(
-                width: 40,
-                height: 40,
-                child: Icon(Icons.share_outlined, size: 20),
+        if (widget.onShare != null)
+          Positioned(
+            top: MediaQuery.of(context).padding.top + 8,
+            right: 8,
+            child: Material(
+              color: Colors.white.withValues(alpha: 0.9),
+              shape: const CircleBorder(),
+              elevation: 2,
+              child: InkWell(
+                customBorder: const CircleBorder(),
+                onTap: () {
+                  HapticFeedback.lightImpact();
+                  widget.onShare!();
+                },
+                child: const SizedBox(
+                  width: 40,
+                  height: 40,
+                  child: Icon(Icons.share_outlined, size: 20),
+                ),
               ),
             ),
           ),
-        ),
 
         // Wishlist heart — top-right, below share
-        Positioned(
-          top: MediaQuery.of(context).padding.top + 56,
-          right: 8,
-          child: Material(
-            color: Colors.white.withValues(alpha: 0.9),
-            shape: const CircleBorder(),
-            elevation: 2,
-            child: InkWell(
-              customBorder: const CircleBorder(),
-              onTap: () {
-                HapticFeedback.lightImpact();
-              },
-              child: const SizedBox(
-                width: 40,
-                height: 40,
-                child: Icon(Icons.favorite_border_rounded, size: 20),
+        if (widget.onToggleWishlist != null)
+          Positioned(
+            top: MediaQuery.of(context).padding.top + 56,
+            right: 8,
+            child: Material(
+              color: Colors.white.withValues(alpha: 0.9),
+              shape: const CircleBorder(),
+              elevation: 2,
+              child: InkWell(
+                customBorder: const CircleBorder(),
+                onTap: () {
+                  HapticFeedback.lightImpact();
+                  widget.onToggleWishlist!();
+                },
+                child: const SizedBox(
+                  width: 40,
+                  height: 40,
+                  child: Icon(Icons.favorite_border_rounded, size: 20),
+                ),
               ),
             ),
           ),
-        ),
 
         // Page indicator dots — bottom center
         if (images.length > 1)
@@ -285,10 +289,9 @@ class _SkuDetailCardState extends State<SkuDetailCard> {
   }
 
   // ═══════════════════════════════════════════════════════════════════
-  // 2. PRICE SECTION — like Godrej Interio / Flipkart
+  // 2. PRICE SECTION
   // ═══════════════════════════════════════════════════════════════════
-  Widget _buildPriceSection(
-      YugmaThemeExtension theme, InventorySku sku, int mrp, int discountPct) {
+  Widget _buildPriceSection(YugmaThemeExtension theme, InventorySku sku) {
     return Padding(
       padding: const EdgeInsets.all(YugmaSpacing.s4),
       child: Row(
@@ -306,39 +309,6 @@ class _SkuDetailCardState extends State<SkuDetailCard> {
               letterSpacing: -0.5,
             ),
           ),
-          const SizedBox(width: 10),
-          // MRP strikethrough
-          Text(
-            'MRP \u20B9${formatInr(mrp)}',
-            style: TextStyle(
-              fontFamily: YugmaFonts.mono,
-              fontSize: 14,
-              color: theme.shopTextMuted,
-              decoration: TextDecoration.lineThrough,
-              decorationColor: theme.shopTextMuted,
-            ),
-          ),
-          const SizedBox(width: 10),
-          // Discount badge
-          Container(
-            padding: const EdgeInsets.symmetric(
-              horizontal: 8,
-              vertical: 3,
-            ),
-            decoration: BoxDecoration(
-              color: const Color(0xFF388E3C),
-              borderRadius: BorderRadius.circular(4),
-            ),
-            child: Text(
-              '$discountPct% OFF',
-              style: const TextStyle(
-                fontFamily: 'DM Mono',
-                fontSize: 12,
-                fontWeight: FontWeight.w700,
-                color: Colors.white,
-              ),
-            ),
-          ),
         ],
       ),
     );
@@ -481,7 +451,7 @@ class _SkuDetailCardState extends State<SkuDetailCard> {
   }
 
   // ═══════════════════════════════════════════════════════════════════
-  // 5. TRUST SECTION — delivery, warranty signals
+  // 5. TRUST SECTION — delivery and shop support signals
   // ═══════════════════════════════════════════════════════════════════
   Widget _buildTrustSection(YugmaThemeExtension theme) {
     return Padding(
@@ -491,20 +461,20 @@ class _SkuDetailCardState extends State<SkuDetailCard> {
           _TrustItem(
             icon: Icons.local_shipping_outlined,
             label:
-                '\u092B\u094D\u0930\u0940 \u0921\u093F\u0932\u0940\u0935\u0930\u0940',
+                '\u0918\u0930 \u092A\u0930 \u0921\u093F\u0932\u0940\u0935\u0930\u0940',
             theme: theme,
           ),
           const SizedBox(width: YugmaSpacing.s6),
           _TrustItem(
-            icon: Icons.verified_user_outlined,
-            label: '10 \u0938\u093E\u0932 \u0935\u093E\u0930\u0902\u091F\u0940',
+            icon: Icons.chat_bubble_outline_rounded,
+            label: widget.strings.skuTalkToBhaiya,
             theme: theme,
           ),
           const SizedBox(width: YugmaSpacing.s6),
           _TrustItem(
-            icon: Icons.swap_horiz_rounded,
+            icon: Icons.storefront_rounded,
             label:
-                '\u0906\u0938\u093E\u0928 \u0930\u093F\u091F\u0930\u094D\u0928',
+                '\u0926\u0941\u0915\u093E\u0928 \u0938\u0947 \u091C\u093E\u0928\u0915\u093E\u0930\u0940',
             theme: theme,
           ),
         ],
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"absenceVoiceNoteRef\\|presenceStatus\\|presenceReturnTime\" apps/shopkeeper_app/lib/features/presence packages/lib_core/lib/src | Select-Object -First 100" in C:\Alok\Business Projects\Almira-Project
 succeeded in 504ms:
apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart:136:                    labelText: strings.presenceReturnTimePrompt,
apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart:138:                    hintText: strings.presenceReturnTimeDefault,
apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart:276:        'presenceStatus': _selected.name,
apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart:278:        'presenceReturnTime': _returnTimeController.text.trim(),
apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart:281:          'absenceVoiceNoteRef': absenceVoiceStorageRef,
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:63:  final String presenceStatus;
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:90:    this.presenceStatus = 'available',
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:236:                presenceStatus: widget.presenceStatus,
packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart:38:  final String presenceStatus;
packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart:44:    this.presenceStatus = 'available',
packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart:172:  String get _statusLabel => switch (presenceStatus) {
packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart:176:        _ => strings.presenceStatusAvailable,
packages/lib_core/lib/src/components/bharosa_landing/shopkeeper_presence_dock.dart:179:  Color _statusColor(YugmaThemeExtension theme) => switch (presenceStatus) {
packages/lib_core/lib/src/locale/strings_base.dart:97:  String get presenceStatusAvailable;
packages/lib_core/lib/src/locale/strings_base.dart:885:  String get presenceReturnTimePrompt;
packages/lib_core/lib/src/locale/strings_base.dart:888:  String get presenceReturnTimeDefault;
packages/lib_core/lib/src/locale/strings_en.dart:72:  String get presenceStatusAvailable => '● At the shop';
packages/lib_core/lib/src/locale/strings_en.dart:810:  String get presenceReturnTimePrompt => 'When will you be back?';
packages/lib_core/lib/src/locale/strings_en.dart:813:  String get presenceReturnTimeDefault => '6 PM';
packages/lib_core/lib/src/locale/strings_hi.dart:78:  String get presenceStatusAvailable => '● दुकान पर हैं';
packages/lib_core/lib/src/locale/strings_hi.dart:813:  String get presenceReturnTimePrompt => 'कितने बजे तक वापस?';
packages/lib_core/lib/src/locale/strings_hi.dart:816:  String get presenceReturnTimeDefault => '6 बजे';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart | Select-Object -Skip 240 -First 90 | ForEach-Object {"{0,4}: {1}" -f ($global:pt=240+($global:ptc=$global:ptc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 701ms:
 241:                           ),
 242:                         )
 243:                       : Text(strings.presenceUpdateButton),
 244:                 ),
 245:               ),
 246:             ],
 247:           ),
 248:         ),
 249:       ),
 250:     );
 251:   }
 252: 
 253:   Future<void> _save() async {
 254:     setState(() => _saving = true);
 255:     final shopId = ref.read(shopIdProviderProvider).shopId;
 256: 
 257:     try {
 258:       // B-10: upload absence voice note if recorded
 259:       String? absenceVoiceStorageRef;
 260:       if (_absenceVoiceNoteBytes != null) {
 261:         final voiceNoteId =
 262:             'vn_absence_${DateTime.now().millisecondsSinceEpoch}';
 263:         final mediaStore = ref.read(mediaStoreProvider);
 264:         await mediaStore.uploadVoiceNote(
 265:           bytes: _absenceVoiceNoteBytes!.toList(),
 266:           shopId: shopId,
 267:           voiceNoteId: voiceNoteId,
 268:         );
 269:         absenceVoiceStorageRef = 'shops/$shopId/voice_notes/$voiceNoteId.m4a';
 270:       }
 271: 
 272:       await FirebaseFirestore.instance
 273:           .collection('shops')
 274:           .doc(shopId)
 275:           .set(<String, dynamic>{
 276:         'presenceStatus': _selected.name,
 277:         'presenceMessage': _selected.label(const AppStringsHi()),
 278:         'presenceReturnTime': _returnTimeController.text.trim(),
 279:         'presenceUpdatedAt': FieldValue.serverTimestamp(),
 280:         if (absenceVoiceStorageRef != null)
 281:           'absenceVoiceNoteRef': absenceVoiceStorageRef,
 282:         if (absenceVoiceStorageRef != null)
 283:           'absenceVoiceNoteDuration': _absenceVoiceNoteDuration,
 284:       }, SetOptions(merge: true));
 285: 
 286:       if (mounted) {
 287:         ScaffoldMessenger.of(context).showSnackBar(
 288:           SnackBar(content: Text(const AppStringsHi().presenceUpdated)),
 289:         );
 290:         Navigator.of(context).pop();
 291:       }
 292:     } catch (e) {
 293:       if (mounted) {
 294:         ScaffoldMessenger.of(context).showSnackBar(
 295:           SnackBar(content: Text(e.toString())),
 296:         );
 297:       }
 298:     } finally {
 299:       if (mounted) setState(() => _saving = false);
 300:     }
 301:   }
 302: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/marketing_site/src/lib/fetch_shop_content.ts apps/marketing_site/src/layouts/BaseLayout.astro apps/marketing_site/src/pages/index.astro | Select-Object -First 500' in C:\Alok\Business Projects\Almira-Project
 succeeded in 518ms:
diff --git a/apps/marketing_site/src/layouts/BaseLayout.astro b/apps/marketing_site/src/layouts/BaseLayout.astro
index 81cec1f..c92fb76 100644
--- a/apps/marketing_site/src/layouts/BaseLayout.astro
+++ b/apps/marketing_site/src/layouts/BaseLayout.astro
@@ -141,6 +141,7 @@ const { title, description = '' } = Astro.props;
 
       html {
         scroll-behavior: smooth;
+        max-width: 100%;
       }
 
       body {
@@ -149,6 +150,8 @@ const { title, description = '' } = Astro.props;
         color: var(--color-text-primary);
         line-height: 1.6;
         -webkit-font-smoothing: antialiased;
+        max-width: 100%;
+        overflow-x: hidden;
       }
 
       a {
@@ -177,6 +180,10 @@ const { title, description = '' } = Astro.props;
         border: none;
         transition: all 0.2s ease;
         text-decoration: none;
+        max-width: 100%;
+        text-align: center;
+        white-space: normal;
+        overflow-wrap: anywhere;
       }
 
       .btn:hover { opacity: 0.92; transform: translateY(-1px); }
@@ -218,8 +225,10 @@ const { title, description = '' } = Astro.props;
       }
 
       .section-inner {
+        width: 100%;
         max-width: 900px;
         margin: 0 auto;
+        min-width: 0;
       }
 
       .section-title {
diff --git a/apps/marketing_site/src/lib/fetch_shop_content.ts b/apps/marketing_site/src/lib/fetch_shop_content.ts
index b173786..baa69db 100644
--- a/apps/marketing_site/src/lib/fetch_shop_content.ts
+++ b/apps/marketing_site/src/lib/fetch_shop_content.ts
@@ -66,46 +66,46 @@ const FALLBACK_SHOP: ShopContent = {
   greetingVoiceNoteUrl: '',
   curatedPreview: [
     {
-      skuId: 'placeholder-godrej-2d',
-      nameDevanagari: 'गोदरेज स्टील अलमारी (2 दरवाज़ा)',
-      nameEnglish: 'Godrej Steel Almirah — 2 Door',
-      priceInr: 14500,
-      thumbnailUrl: '',
+      skuId: 'godrej-slimline-2door-locker',
+      nameDevanagari: 'गोदरेज स्लिमलाइन 2 दरवाज़े लॉकर वाली',
+      nameEnglish: 'Godrej Slimline 2-Door with Locker',
+      priceInr: 24190,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/9/v/r/-original-imahh5k8nmfpvhgz.jpeg',
     },
     {
-      skuId: 'placeholder-godrej-4d',
-      nameDevanagari: 'गोदरेज स्टील अलमारी (4 दरवाज़ा)',
-      nameEnglish: 'Godrej Steel Almirah — 4 Door',
-      priceInr: 28000,
-      thumbnailUrl: '',
+      skuId: 'godrej-interio-aceline-6door',
+      nameDevanagari: 'गोदरेज एलाइन 6 दरवाज़े प्रीमियम',
+      nameEnglish: 'Godrej Interio Aceline 6-Door Premium',
+      priceInr: 35999,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/o/1/l/no-carbon-steel-900-66-slim00242f-brown-godrej-interio-1950-original-imahfw7gjsxmeahw.jpeg',
     },
     {
-      skuId: 'placeholder-triveni',
-      nameDevanagari: 'त्रिवेणी लोहे की अलमारी',
-      nameEnglish: 'Triveni Iron Almirah',
-      priceInr: 11000,
-      thumbnailUrl: '',
+      skuId: 'godrej-slimline-3door-mirror',
+      nameDevanagari: 'गोदरेज 3 दरवाज़े आईना वाली अलमारी',
+      nameEnglish: 'Godrej Interio Slimline 3-Door with Mirror',
+      priceInr: 29990,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/x/6/o/no-carbon-steel-900-78-30161803sd00983-red-godrej-interio-1985-original-imahfw7edzpcvyzh.jpeg',
     },
     {
-      skuId: 'placeholder-local-single',
-      nameDevanagari: 'लोकल लोहे की अलमारी (सिंगल)',
-      nameEnglish: 'Local Iron Almirah — Single',
-      priceInr: 6500,
-      thumbnailUrl: '',
+      skuId: 'godrej-storease-2door-compact',
+      nameDevanagari: 'गोदरेज स्टोरईज़ 2 दरवाज़े कॉम्पैक्ट',
+      nameEnglish: 'Godrej StorEase 2-Door Compact',
+      priceInr: 12790,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/m/d/n/no-carbon-steel-900-29-6-30161803sd01741-blue-godrej-interio-450-original-imahh7qgttusfzwm.jpeg',
     },
     {
-      skuId: 'placeholder-local-double',
-      nameDevanagari: 'लोकल लोहे की अलमारी (डबल)',
-      nameEnglish: 'Local Iron Almirah — Double',
-      priceInr: 12000,
-      thumbnailUrl: '',
+      skuId: 'budget-single-door-steel',
+      nameDevanagari: 'बजट सिंगल दरवाज़ा स्टील अलमारी',
+      nameEnglish: 'Budget Single-Door Steel Almirah',
+      priceInr: 5841,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/y/k/5/no-carbon-steel-914-25-48-30161803sd01749-grey-godrej-interio-original-imahk7f7pgytksbr.jpeg',
     },
     {
-      skuId: 'placeholder-dressing',
-      nameDevanagari: 'लोहे की ड्रेसिंग टेबल',
-      nameEnglish: 'Iron Dressing Table',
-      priceInr: 5500,
-      thumbnailUrl: '',
+      skuId: 'godrej-heavy-duty-locker',
+      nameDevanagari: 'गोदरेज हैवी ड्यूटी लॉकर अलमारी',
+      nameEnglish: 'Godrej Storofix Heavy Duty Locker',
+      priceInr: 10990,
+      thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/d/0/m/no-carbon-steel-90-71-3-slim00782-green-godrej-interio-195-body-original-imahk7f7qatd2ejf.jpeg',
     },
   ],
   primaryColor: '#1B3A4B',
diff --git a/apps/marketing_site/src/pages/index.astro b/apps/marketing_site/src/pages/index.astro
index 0e17fc2..e0fdb95 100644
--- a/apps/marketing_site/src/pages/index.astro
+++ b/apps/marketing_site/src/pages/index.astro
@@ -32,12 +32,35 @@ const appUrl = 'https://play.google.com/store/apps/details?id=com.suniltrading.a
 const hasVoiceNote = shop.greetingVoiceNoteUrl.length > 0;
 const hasFacePhoto = shop.shopkeeperFaceUrl.length > 0;
 const hasCatalog = shop.curatedPreview.length > 0;
+const heroSku = shop.curatedPreview.find((sku) => sku.thumbnailUrl.length > 0) ?? shop.curatedPreview[0] ?? null;
+const startingPrice = hasCatalog
+  ? Math.min(...shop.curatedPreview.map((sku) => sku.priceInr))
+  : 0;
+const heroProofs = [
+  { value: '50+', label: 'डिज़ाइन' },
+  { value: '2 दिन', label: 'लोकल डिलीवरी' },
+  { value: 'ब्रांड', label: 'वारंटी' },
+  { value: startingPrice > 0 ? `₹${startingPrice.toLocaleString('en-IN')}` : '₹₹', label: 'से शुरू' },
+];
+const servicePromises = [
+  { title: 'घर तक डिलीवरी', desc: 'अयोध्या और आसपास डिलीवरी सहायता' },
+  { title: 'फिटिंग सहायता', desc: 'सेटअप, लॉक और शेल्फ़ समझाकर' },
+  { title: 'ब्रांड वारंटी', desc: 'Godrej और भरोसेमंद मॉडल' },
+  { title: 'WhatsApp भाव', desc: 'फ़ोटो भेजिए, तुरंत सही सलाह' },
+];
+const catalogChips = ['2 Door', '3 Door', 'Mirror', 'Locker', 'Budget', 'Premium'];
+const skuLabels = ['Best pick', 'Premium', 'Mirror', 'Compact', 'Budget', 'Locker'];
+const skuMeta = ['ब्रांड वारंटी', 'डिलीवरी सहायता', 'स्टॉक पूछिए'];
 
 // Build WhatsApp URL per SKU
 function skuWhatsApp(skuName: string): string {
   return `${whatsappBase}?text=${encodeURIComponent(`नमस्ते ${shop.ownerName}, मुझे ${skuName} के बारे में जानना है`)}`;
 }
 
+function skuLabel(index: number): string {
+  return skuLabels[index % skuLabels.length];
+}
+
 // Group SKUs by occasion for tabbed display
 const occasions = [
   { id: 'shaadi', label: 'शादी के लिए', labelEn: 'Wedding' },
@@ -54,9 +77,11 @@ const occasions = [
   <header class="hero">
     <div class="hero-bg-pattern"></div>
     <div class="hero-content">
+      <div class="hero-inner">
+        <div class="hero-copy">
       <!-- Bhaiya's face -->
-      <div class="hero-photo-wrap">
-        {hasFacePhoto ? (
+      {hasFacePhoto && (
+        <div class="hero-photo-wrap">
           <img
             src={shop.shopkeeperFaceUrl}
             alt={shop.ownerName}
@@ -65,19 +90,24 @@ const occasions = [
             height="140"
             loading="eager"
           />
-        ) : (
-          <div class="hero-photo-fallback">
-            <span class="hero-initials">{shop.brandName.charAt(0)}</span>
-          </div>
-        )}
-        <div class="hero-photo-ring"></div>
-      </div>
+          <div class="hero-photo-ring"></div>
+        </div>
+      )}
 
       <h1 class="hero-name">{shop.brandName}</h1>
       <p class="hero-name-en">{shop.brandNameEnglish}</p>
 
       <p class="hero-tagline">{shop.taglineDevanagari}</p>
 
+      <div class="hero-proof-grid" aria-label="Shop highlights">
+        {heroProofs.map((proof) => (
+          <div class="hero-proof">
+            <strong>{proof.value}</strong>
+            <span>{proof.label}</span>
+          </div>
+        ))}
+      </div>
+
       <!-- Trust badges inline -->
       <div class="hero-badges">
         <span class="badge">
@@ -116,9 +146,62 @@ const occasions = [
           दुकान ऐप खोलिए
         </a>
       </div>
+        </div>
+
+        {heroSku && (
+          <div class="hero-showcase" aria-label="Featured almirah">
+            <div class="hero-showcase-card">
+              {heroSku.thumbnailUrl ? (
+                <img
+                  src={heroSku.thumbnailUrl}
+                  alt={heroSku.nameDevanagari}
+                  class="hero-showcase-image"
+                  width="520"
+                  height="390"
+                  loading="eager"
+                  decoding="async"
+                />
+              ) : (
+                <div class="hero-showcase-placeholder">
+                  <svg class="sku-almirah-svg" viewBox="0 0 80 96" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">
+                    <rect x="6" y="4" width="68" height="78" rx="3"/>
+                    <line x1="40" y1="4" x2="40" y2="82"/>
+                    <line x1="6" y1="26" x2="40" y2="26"/>
+                    <line x1="40" y1="26" x2="74" y2="26"/>
+                    <circle cx="33" cy="46" r="3.5"/>
+                    <circle cx="47" cy="46" r="3.5"/>
+                    <line x1="16" y1="82" x2="16" y2="92"/>
+                    <line x1="64" y1="82" x2="64" y2="92"/>
+                  </svg>
+                </div>
+              )}
+              <div class="hero-showcase-body">
+                <span class="hero-showcase-kicker">भैया की पसंद</span>
+                <strong class="hero-showcase-name">{heroSku.nameDevanagari}</strong>
+                <span class="hero-showcase-price">₹{heroSku.priceInr.toLocaleString('en-IN')}</span>
+              </div>
+            </div>
+            <p class="hero-showcase-note">फ़ोटो, दाम और WhatsApp पूछताछ एक ही जगह</p>
+          </div>
+        )}
+      </div>
     </div>
   </header>
 
+  <section class="assurance-strip" aria-label="Shop services">
+    <div class="assurance-inner">
+      {servicePromises.map((promise) => (
+        <div class="assurance-item">
+          <span class="assurance-mark" aria-hidden="true"></span>
+          <div>
+            <strong>{promise.title}</strong>
+            <span>{promise.desc}</span>
+          </div>
+        </div>
+      ))}
+    </div>
+  </section>
+
   <!-- ═══════════════════════════════════════════════════════
        §2 भरोसा (TRUST) — Why this shop, why 23 years
        ═══════════════════════════════════════════════════════ -->
@@ -175,11 +258,24 @@ const occasions = [
       <p class="section-subtitle">Hand-picked by Sunil-bhaiya for every occasion</p>
       <hr class="brass-divider" />
 
+      <div class="catalog-toolbar" aria-label="Catalog filters">
+        <div class="catalog-count">
+          <strong>{shop.curatedPreview.length}</strong>
+          <span>ताज़ा मॉडल चुने गए</span>
+        </div>
+        <div class="catalog-chips">
+          {catalogChips.map((chip) => (
+            <a href="#catalog" class="catalog-chip">{chip}</a>
+          ))}
+        </div>
+      </div>
+
       {hasCatalog ? (
         <div class="catalog-grid">
-          {shop.curatedPreview.map((sku: SkuPreview) => (
+          {shop.curatedPreview.map((sku: SkuPreview, index: number) => (
             <div class="sku-card">
               <div class="sku-photo-wrap">
+                <span class="sku-badge">{skuLabel(index)}</span>
                 {sku.thumbnailUrl ? (
                   <img
                     src={sku.thumbnailUrl}
@@ -207,7 +303,15 @@ const occasions = [
               <div class="sku-body">
                 <h3 class="sku-name">{sku.nameDevanagari}</h3>
                 <p class="sku-name-en">{sku.nameEnglish}</p>
-                <p class="sku-price">₹{sku.priceInr.toLocaleString('en-IN')}</p>
+                <div class="sku-price-row">
+                  <span class="sku-price-label">आज का भाव</span>
+                  <p class="sku-price">₹{sku.priceInr.toLocaleString('en-IN')}</p>
+                </div>
+                <div class="sku-meta">
+                  {skuMeta.map((meta) => (
+                    <span>{meta}</span>
+                  ))}
+                </div>
                 <a
                   href={skuWhatsApp(sku.nameDevanagari)}
                   class="btn btn-whatsapp sku-cta"
@@ -373,10 +477,24 @@ const occasions = [
 
   .hero-content {
     position: relative;
-    max-width: 600px;
+    max-width: 1100px;
     margin: 0 auto;
   }
 
+  .hero-inner {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s8);
+    align-items: center;
+  }
+
+  .hero-copy {
+    width: 100%;
+    max-width: 620px;
+    margin: 0 auto;
+    min-width: 0;
+  }
+
   /* Face photo with brass ring */
   .hero-photo-wrap {
     position: relative;
@@ -420,6 +538,89 @@ const occasions = [
     pointer-events: none;
   }
 
+  .hero-showcase {
+    width: 100%;
+    max-width: min(430px, 100%);
+    margin: 0 auto;
+    color: var(--color-text-primary);
+    min-width: 0;
+  }
+
+  .hero-showcase-card {
+    display: grid;
+    grid-template-columns: minmax(128px, 42%) minmax(0, 1fr);
+    overflow: hidden;
+    border: 1px solid rgba(212, 165, 71, 0.48);
+    border-radius: 12px;
+    background: var(--color-surface);
+    box-shadow: 0 18px 50px rgba(0, 0, 0, 0.22);
+    text-align: left;
+    min-width: 0;
+  }
+
+  .hero-showcase-image,
+  .hero-showcase-placeholder {
+    width: 100%;
+    max-width: 100%;
+    height: 100%;
+    min-height: 164px;
+    background: #EFE4D0;
+    min-width: 0;
+  }
+
+  .hero-showcase-image {
+    display: block;
+    object-fit: cover;
+  }
+
+  .hero-showcase-placeholder {
+    display: flex;
+    align-items: center;
+    justify-content: center;
+    color: var(--color-primary);
+  }
+
+  .hero-showcase-body {
+    display: flex;
+    flex-direction: column;
+    justify-content: center;
+    min-width: 0;
+    max-width: 100%;
+    padding: var(--s4);
+  }
+
+  .hero-showcase-kicker {
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    font-weight: 700;
+    color: var(--color-primary);
+    margin-bottom: var(--s2);
+  }
+
+  .hero-showcase-name {
+    font-family: var(--font-deva-body);
+    font-size: 1rem;
+    line-height: 1.35;
+    color: var(--color-text-primary);
+    margin-bottom: var(--s2);
+    overflow-wrap: anywhere;
+  }
+
+  .hero-showcase-price {
+    font-family: var(--font-mono);
+    font-size: 1.1rem;
+    font-weight: 700;
+    color: var(--color-accent);
+  }
+
+  .hero-showcase-note {
+    font-family: var(--font-deva-body);
+    font-size: 0.86rem;
+    color: rgba(250, 243, 231, 0.72);
+    margin-top: var(--s3);
+    text-align: center;
+  }
+
   .hero-name {
     font-family: var(--font-deva-display);
     font-size: 2.5rem;
@@ -445,6 +646,38 @@ const occasions = [
     line-height: 1.5;
   }
 
+  .hero-proof-grid {
+    display: grid;
+    grid-template-columns: repeat(2, minmax(0, 1fr));
+    gap: var(--s2);
+    margin-bottom: var(--s5);
+  }
+
+  .hero-proof {
+    padding: var(--s3);
+    border: 1px solid rgba(212, 165, 71, 0.22);
+    border-radius: 8px;
+    background: rgba(255, 255, 255, 0.06);
+    text-align: left;
+    min-width: 0;
+  }
+
+  .hero-proof strong {
+    display: block;
+    font-family: var(--font-mono);
+    font-size: 1rem;
+    line-height: 1.2;
+    color: var(--color-accent-glow);
+  }
+
+  .hero-proof span {
+    display: block;
+    font-family: var(--font-deva-body);
+    font-size: 0.78rem;
+    color: rgba(250, 243, 231, 0.74);
+    line-height: 1.35;
+  }
+
   /* Trust badges */
   .hero-badges {
     display: flex;
@@ -513,11 +746,12 @@ const occasions = [
     flex-direction: column;
     gap: var(--s3);
     align-items: center;
+    width: 100%;
   }
 
   .hero-cta {
     width: 100%;
-    max-width: 320px;
+    max-width: min(320px, 100%);
     font-size: 1rem;
   }
 
@@ -536,6 +770,70 @@ const occasions = [
     flex-shrink: 0;
   }
 
+  .assurance-strip {
+    background: #FFF8EA;
+    border-bottom: 1px solid var(--color-divider-solid);
+    padding: var(--s4);
+  }
+
+  .assurance-inner {
+    display: grid;
+    grid-template-columns: 1fr;
+    gap: var(--s3);
+    width: 100%;
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/android/app/build.gradle.kts apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml apps/shopkeeper_app/ios/Runner/Info.plist apps/shopkeeper_app/pubspec.yaml apps/shopkeeper_app/README.md apps/shopkeeper_app/.gitignore apps/shopkeeper_app/android/.gitignore apps/shopkeeper_app/ios/.gitignore | Select-Object -First 500' in C:\Alok\Business Projects\Almira-Project
 succeeded in 530ms:
diff --git a/apps/shopkeeper_app/.gitignore b/apps/shopkeeper_app/.gitignore
index 79c113f..ef57f00 100644
--- a/apps/shopkeeper_app/.gitignore
+++ b/apps/shopkeeper_app/.gitignore
@@ -43,3 +43,10 @@ app.*.map.json
 /android/app/debug
 /android/app/profile
 /android/app/release
+
+# Real Firebase options for staging/prod (use templates; run flutterfire configure per env)
+# The committed *_staging.dart and *_prod.dart files are placeholders — never commit real
+# credentials. If you run `flutterfire configure --out ...` for prod/staging, save to these
+# _real.dart filenames so they stay gitignored.
+lib/firebase_options_prod_real.dart
+lib/firebase_options_staging_real.dart
diff --git a/apps/shopkeeper_app/README.md b/apps/shopkeeper_app/README.md
index a0736ef..9e464de 100644
--- a/apps/shopkeeper_app/README.md
+++ b/apps/shopkeeper_app/README.md
@@ -1,6 +1,33 @@
 # shopkeeper_app
 
-A new Flutter project.
+Yugma Dukaan Ops — the shopkeeper-facing Flutter app for Sunil Trading Company.
+
+## Local development
+
+### Code analysis
+
+```sh
+# Canonical command (used in CI via melos run analyze):
+dart analyze --fatal-warnings
+```
+
+`flutter analyze` may exit non-zero on info-level lints (prefer_const, require_trailing_commas, etc.) even when there are no warnings or errors. The CI pipeline uses `dart analyze --fatal-warnings` for consistent, stable results. Use the same command locally to avoid false positives.
+
+### Running tests
+
+```sh
+# From repo root:
+melos run test
+
+# Cross-tenant integrity test (blocks every PR):
+melos run test:cross-tenant
+```
+
+### Running the app
+
+```sh
+melos run dev:shopkeeper
+```
 
 ## Getting Started
 
diff --git a/apps/shopkeeper_app/android/.gitignore b/apps/shopkeeper_app/android/.gitignore
index be3943c..04fb1a8 100644
--- a/apps/shopkeeper_app/android/.gitignore
+++ b/apps/shopkeeper_app/android/.gitignore
@@ -10,5 +10,6 @@ GeneratedPluginRegistrant.java
 # Remember to never publicly share your keystore.
 # See https://flutter.dev/to/reference-keystore
 key.properties
+keystore.properties
 **/*.keystore
 **/*.jks
diff --git a/apps/shopkeeper_app/android/app/build.gradle.kts b/apps/shopkeeper_app/android/app/build.gradle.kts
index 6e5c071..35d594d 100644
--- a/apps/shopkeeper_app/android/app/build.gradle.kts
+++ b/apps/shopkeeper_app/android/app/build.gradle.kts
@@ -1,3 +1,6 @@
+import java.util.Properties
+import java.io.FileInputStream
+
 plugins {
     id("com.android.application")
     // START: FlutterFire Configuration
@@ -8,6 +11,85 @@ plugins {
     id("dev.flutter.flutter-gradle-plugin")
 }
 
+// Load keystore.properties if it exists (not committed — see keystore.properties.template)
+val keystorePropertiesFile = rootProject.file("keystore.properties")
+val keystoreProperties = Properties()
+if (keystorePropertiesFile.exists()) {
+    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
+}
+
+// ---------------------------------------------------------------------------
+// google-services.json environment selection
+// ---------------------------------------------------------------------------
+// The google-services Gradle plugin always reads android/app/google-services.json.
+// Per-environment files (google-services.{staging,prod}.json) must be copied
+// over the default before the plugin runs.
+//
+// IMPORTANT: Flutter's --dart-define=FIREBASE_ENV=staging is NOT the same as
+// setting the OS environment variable. --dart-define is Flutter/Dart-only;
+// Gradle reads neither System.getenv() nor a Gradle property from it.
+// You MUST set the environment variable SEPARATELY alongside --dart-define:
+//
+//   FIREBASE_ENV=staging flutter build apk --release --dart-define=FIREBASE_ENV=staging
+//   FIREBASE_ENV=prod    flutter build apk --release --dart-define=FIREBASE_ENV=prod
+//   (no FIREBASE_ENV)    flutter build apk --debug                ← uses dev (default)
+//
+// In CI: export FIREBASE_ENV=staging before the flutter build step.
+// Alternatively pass as a Gradle project property: -PFIREBASE_ENV=staging
+val firebaseEnvRaw: String? = System.getenv("FIREBASE_ENV")
+    ?: (project.findProperty("FIREBASE_ENV") as String?)
+
+// Fail-fast for release/profile builds without an explicit FIREBASE_ENV.
+// Release builds MUST NOT silently use dev Firebase — that bundles dev
+// native google-services.json with a prod/staging Dart FirebaseOptions,
+// breaking Google Sign-In + FCM. Profile builds are used for performance
+// profiling of staging/prod and must also be explicit.
+val isNonDebugBuild = gradle.startParameter.taskNames.any { taskName ->
+    val lower = taskName.lowercase()
+    lower.contains("assemblerelease") || lower.contains("bundlerelease") ||
+        lower.contains("packagerelease") || lower.contains("assembleprofile") ||
+        lower.contains("bundleprofile") || lower.endsWith(":assemblerelease") ||
+        lower.endsWith(":bundlerelease") || lower.endsWith(":assembleprofile")
+}
+if (isNonDebugBuild && (firebaseEnvRaw == null || firebaseEnvRaw == "dev")) {
+    throw GradleException(
+        "[yugma] Release/profile build refused: FIREBASE_ENV must be 'staging' or 'prod' " +
+        "(got ${if (firebaseEnvRaw == null) "<unset>" else "'$firebaseEnvRaw'"}). " +
+        "Set the OS env var:\n" +
+        "  FIREBASE_ENV=prod flutter build apk --release --dart-define=FIREBASE_ENV=prod\n" +
+        "or Gradle property: -PFIREBASE_ENV=prod"
+    )
+}
+
+// Validate the env value — reject typos like 'production' or 'PROD' that
+// would silently fall through to the dev google-services.json.
+val firebaseEnv: String = when (firebaseEnvRaw) {
+    null, "dev" -> "dev"
+    "staging", "prod" -> firebaseEnvRaw
+    else -> throw GradleException(
+        "[yugma] Unknown FIREBASE_ENV='$firebaseEnvRaw'. " +
+        "Allowed values: dev, staging, prod."
+    )
+}
+
+// Always copy from the env-specific source file so a workspace that previously
+// built prod/staging is restored to dev on the next dev build.
+val googleServicesSource = when (firebaseEnv) {
+    "staging" -> file("google-services.staging.json")
+    "prod"    -> file("google-services.prod.json")
+    else      -> file("google-services.dev.json")   // dev
+}
+if (googleServicesSource.exists()) {
+    googleServicesSource.copyTo(file("google-services.json"), overwrite = true)
+    println("[yugma] Copied ${googleServicesSource.name} → google-services.json (FIREBASE_ENV=$firebaseEnv)")
+} else {
+    throw GradleException(
+        "[yugma] FIREBASE_ENV=$firebaseEnv but ${googleServicesSource.name} not found. " +
+        "Run: firebase apps:sdkconfig android <appId> --project yugma-dukaan-$firebaseEnv " +
+        "--out apps/shopkeeper_app/android/app/google-services.$firebaseEnv.json"
+    )
+}
+
 android {
     namespace = "com.yugmalabs.shopkeeper_app"
     compileSdk = flutter.compileSdkVersion
@@ -23,21 +105,33 @@ android {
     }
 
     defaultConfig {
-        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
         applicationId = "com.yugmalabs.shopkeeper_app"
-        // You can update the following values to match your application needs.
-        // For more information, see: https://flutter.dev/to/review-gradle-config.
         minSdk = 23 // Firebase Auth 23.x requires API 23+
         targetSdk = flutter.targetSdkVersion
         versionCode = flutter.versionCode
         versionName = flutter.versionName
     }
 
+    signingConfigs {
+        if (keystorePropertiesFile.exists()) {
+            create("release") {
+                keyAlias = keystoreProperties["keyAlias"] as String
+                keyPassword = keystoreProperties["keyPassword"] as String
+                storeFile = file(keystoreProperties["storeFile"] as String)
+                storePassword = keystoreProperties["storePassword"] as String
+            }
+        }
+    }
+
     buildTypes {
         release {
-            // TODO: Add your own signing config for the release build.
-            // Signing with the debug keys for now, so `flutter run --release` works.
-            signingConfig = signingConfigs.getByName("debug")
+            signingConfig = if (keystorePropertiesFile.exists()) {
+                signingConfigs.getByName("release")
+            } else {
+                // keystore.properties not present — release builds will fail at signing.
+                // Run with --debug for local testing, or provide keystore.properties for prod.
+                null
+            }
         }
     }
 }
diff --git a/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml b/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
index 0c032ba..b3634c1 100644
--- a/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
+++ b/apps/shopkeeper_app/android/app/src/main/AndroidManifest.xml
@@ -1,8 +1,39 @@
-<manifest xmlns:android="http://schemas.android.com/apk/res/android">
+<manifest xmlns:android="http://schemas.android.com/apk/res/android"
+    xmlns:tools="http://schemas.android.com/tools">
+
+    <!--
+         Ad-identifier permission removal (manifest merger directive).
+         This uses-permission element MUST be a direct child of <manifest>,
+         NOT nested inside <application>, or the AAPT2 manifest merger fails
+         with WrongManifestParent at "flutter build apk release" time.
+
+         com.google.android.gms.permission.AD_ID is injected by
+         play-services-ads-identifier (transitive dep of Firebase Analytics).
+         The Yugma Dukaan shopkeeper app is a B2B operator tool: it does not
+         display ads, track advertising IDs, or build audience segments.
+         Removing this permission is required for Play Store data-safety
+         disclosure to remain truthful and to keep the app eligible for the
+         "no ads" badge.
+
+         Reference: https://developer.android.com/training/articles/user-data-ids
+
+         The Android 13+ ad-services configuration
+         (android.adservices.AD_SERVICES_CONFIG) is injected as a <property>
+         element under <application> by recent Firebase SDKs, not a
+         <uses-permission>. Removing it requires
+         &lt;property android:name="..." tools:node="remove"&gt;, which
+         depends on AGP 8.3+. Until the AGP baseline is bumped we rely on
+         the AD_ID removal above plus Firebase Analytics having
+         measurement collection disabled.
+    -->
+    <uses-permission android:name="com.google.android.gms.permission.AD_ID"
+        tools:node="remove" />
+
     <application
         android:label="Yugma Dukaan Ops"
         android:name="${applicationName}"
         android:icon="@mipmap/ic_launcher">
+
         <activity
             android:name=".MainActivity"
             android:exported="true"
diff --git a/apps/shopkeeper_app/ios/.gitignore b/apps/shopkeeper_app/ios/.gitignore
index 7a7f987..5b0570d 100644
--- a/apps/shopkeeper_app/ios/.gitignore
+++ b/apps/shopkeeper_app/ios/.gitignore
@@ -27,6 +27,17 @@ Flutter/flutter_export_environment.sh
 ServiceDefinitions.json
 Runner/GeneratedPluginRegistrant.*
 
+# Firebase — the runtime Runner/GoogleService-Info.plist copy is gitignored
+# (it's swapped at build time from one of the committed per-env plists under
+# ios/firebase/GoogleService-Info.{staging,prod}.plist).
+GoogleService-Info.plist
+
+# Google Sign-In OAuth redirect xcconfig — the dev variant is developer-local
+# only (each dev's machine targets the dev Firebase project). The staging +
+# prod variants ARE committed because OAuth client IDs are public-by-design
+# per Google's docs. See Debug.xcconfig / Release.xcconfig for the wiring.
+firebase/google_sign_in.dev.xcconfig
+
 # Exceptions to above rules.
 !default.mode1v3
 !default.mode2v3
diff --git a/apps/shopkeeper_app/ios/Runner/Info.plist b/apps/shopkeeper_app/ios/Runner/Info.plist
index c9dccbd..55c6da8 100644
--- a/apps/shopkeeper_app/ios/Runner/Info.plist
+++ b/apps/shopkeeper_app/ios/Runner/Info.plist
@@ -45,5 +45,26 @@
 	<true/>
 	<key>UIApplicationSupportsIndirectInputEvents</key>
 	<true/>
+	<!-- Camera — for Golden Hour photo capture (S4.5) -->
+	<key>NSCameraUsageDescription</key>
+	<string>Golden Hour के लिए फ़ोटो खींचने की ज़रूरत है।</string>
+	<!-- Microphone — for voice note recording (B1.6/B1.7) -->
+	<key>NSMicrophoneUsageDescription</key>
+	<string>आवाज़ नोट रिकॉर्ड करने के लिए माइक्रोफ़ोन चाहिए।</string>
+	<!-- Photo library — for profile/branding uploads (S4.12) -->
+	<key>NSPhotoLibraryUsageDescription</key>
+	<string>दुकान की ब्रांडिंग के लिए फ़ोटो चुनने की ज़रूरत है।</string>
+	<!-- Google Sign-In URL scheme — set via REVERSED_CLIENT_ID from GoogleService-Info.plist -->
+	<key>CFBundleURLTypes</key>
+	<array>
+		<dict>
+			<key>CFBundleTypeRole</key>
+			<string>Editor</string>
+			<key>CFBundleURLSchemes</key>
+			<array>
+				<string>$(GOOGLE_SIGN_IN_CLIENT_ID_REVERSED)</string>
+			</array>
+		</dict>
+	</array>
 </dict>
 </plist>
diff --git a/apps/shopkeeper_app/pubspec.yaml b/apps/shopkeeper_app/pubspec.yaml
index 53168a0..469fbbf 100644
--- a/apps/shopkeeper_app/pubspec.yaml
+++ b/apps/shopkeeper_app/pubspec.yaml
@@ -25,7 +25,10 @@ dependencies:
 
   # ---- Firebase ----
   cloud_firestore: ^5.6.5
+  cloud_functions: ^5.1.3
   firebase_auth: ^5.5.1
+  firebase_remote_config: ^5.1.3
+  firebase_storage: ^12.3.4
 
   # ---- Local storage ----
   shared_preferences: ^2.3.4
@@ -33,6 +36,7 @@ dependencies:
   # ---- Models ----
   freezed_annotation: ^2.4.4
   json_annotation: ^4.9.0
+  logging: ^1.2.0
 
   # ---- Camera capture (S4.5 Golden Hour photos + D-10 face upload) ----
   image_picker: ^1.1.2
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps/shopkeeper_app/ios/Flutter/Debug.xcconfig; Write-Host '---'; Get-Content apps/shopkeeper_app/ios/Flutter/Release.xcconfig; Write-Host '---'; Get-Content apps/shopkeeper_app/ios/firebase/google_sign_in.prod.xcconfig; Write-Host '---'; Get-Content apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig.template" in C:\Alok\Business Projects\Almira-Project
 succeeded in 532ms:
#include "Generated.xcconfig"

// =============================================================================
// Debug.xcconfig â€” Yugma Dukaan shopkeeper iOS debug build.
//
// Google Sign-In URL scheme:
//
// The Info.plist references $(GOOGLE_SIGN_IN_CLIENT_ID_REVERSED) for the
// OAuth callback URL scheme. The actual value differs per Firebase
// environment (dev / staging / prod) because each environment has its own
// OAuth client. We pull the value from a per-env include file rather than
// hardcoding so debug builds do not silently use prod's OAuth scheme â€” that
// previously made Google Sign-In on a debug build redirect through the
// prod OAuth client, leaking debug-session credentials into prod logs.
//
// To configure for local debug:
//   1. Copy the template:
//        cp ios/firebase/google_sign_in.dev.xcconfig.template \
//           ios/firebase/google_sign_in.dev.xcconfig
//   2. Open the copy and set GOOGLE_SIGN_IN_CLIENT_ID_REVERSED to the
//      REVERSED_CLIENT_ID from the dev project's GoogleService-Info.plist
//      (download from Firebase Console â†’ yugma-dukaan-dev â†’ iOS app).
//   3. The local file is gitignored â€” your value never leaves your machine.
//
// If the include file is missing the build still succeeds but the OAuth
// scheme is empty â€” Google Sign-In will surface "scheme not registered"
// at first sign-in. That's the intended failure mode: fail visibly rather
// than silently bounce through the wrong OAuth client.
// =============================================================================

#include? "../firebase/google_sign_in.dev.xcconfig"
---
#include "Generated.xcconfig"

// =============================================================================
// Release.xcconfig â€” Yugma Dukaan shopkeeper iOS release (archive) build.
//
// Release builds target prod by default (matches `flutter build ipa
// --release --dart-define=FIREBASE_ENV=prod`). The committed file at
// ios/firebase/google_sign_in.prod.xcconfig provides the real prod
// REVERSED_CLIENT_ID â€” it's safe to commit because OAuth client IDs are
// public per Google's documentation (security comes from App Check + the
// signed app binary, not from the client ID being secret).
//
// To target staging from a release build, pass:
//   flutter build ipa --release --dart-define=FIREBASE_ENV=staging
// AND ensure ios/firebase/google_sign_in.staging.xcconfig exists with the
// staging REVERSED_CLIENT_ID. (Staging Google Sign-In must first be
// enabled in the staging Firebase Console â€” see
// docs/runbook/staging-setup.md.) Then EITHER:
//   - swap the include below to .staging.xcconfig manually before archive,
//   - or use the Xcode "Release-staging" build configuration (Phase D
//     deliverable; until then, manual swap is the documented procedure).
//
// If the include file is missing, the build still succeeds but Google
// Sign-In will fail at first sign-in attempt with "scheme not registered"
// â€” the intended failure mode (fail visibly rather than silently use
// the wrong OAuth client).
// =============================================================================

#include? "../firebase/google_sign_in.prod.xcconfig"
---
// =============================================================================
// google_sign_in.prod.xcconfig
//
// Prod Firebase project (yugma-dukaan-prod) Google Sign-In OAuth redirect
// URL scheme. This file IS committed â€” OAuth client IDs are public-by-design
// per Google's documentation (the security boundary is the signed app
// binary + App Check, not the client ID being secret).
//
// Source: yugma-dukaan-prod GoogleService-Info.plist â†’ REVERSED_CLIENT_ID.
// If the prod OAuth client is ever rotated, update this value and re-archive.
// =============================================================================

GOOGLE_SIGN_IN_CLIENT_ID_REVERSED = com.googleusercontent.apps.1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2
---
// =============================================================================
// google_sign_in.dev.xcconfig.template
//
// Template for the DEV Firebase project's Google Sign-In OAuth redirect.
//
// To use:
//   1. Copy this file to google_sign_in.dev.xcconfig in the same directory.
//   2. Replace the placeholder below with the REVERSED_CLIENT_ID from the
//      dev project's GoogleService-Info.plist (Firebase Console â†’ iOS app
//      under project yugma-dukaan-dev). Format:
//        com.googleusercontent.apps.{PROJECT_NUMBER}-{HASH}
//   3. The real .dev.xcconfig file is gitignored so your local value never
//      gets committed.
//
// If you do not configure Google Sign-In for the dev project, leave this
// file uncopied â€” debug builds will still launch but Google Sign-In will
// fail at first attempt with an "OAuth scheme not registered" error.
// That's the intended failure mode (visible failure > silent prod
// credential leak).
// =============================================================================

GOOGLE_SIGN_IN_CLIENT_ID_REVERSED = com.googleusercontent.apps.PLACEHOLDER-replace-me

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"GoogleService-Info\\|firebase\" apps/shopkeeper_app/ios/Runner.xcodeproj apps/shopkeeper_app/ios apps/shopkeeper_app/lib/main.dart" in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
apps/shopkeeper_app/ios/.gitignore:30:# Firebase — the runtime Runner/GoogleService-Info.plist copy is gitignored
apps/shopkeeper_app/ios/.gitignore:32:# ios/firebase/GoogleService-Info.{staging,prod}.plist).
apps/shopkeeper_app/ios/.gitignore:33:GoogleService-Info.plist
apps/shopkeeper_app/ios/.gitignore:39:firebase/google_sign_in.dev.xcconfig
apps/shopkeeper_app/ios/Flutter/Debug.xcconfig:18://        cp ios/firebase/google_sign_in.dev.xcconfig.template \
apps/shopkeeper_app/ios/Flutter/Debug.xcconfig:19://           ios/firebase/google_sign_in.dev.xcconfig
apps/shopkeeper_app/ios/Flutter/Debug.xcconfig:21://      REVERSED_CLIENT_ID from the dev project's GoogleService-Info.plist
apps/shopkeeper_app/ios/Flutter/Debug.xcconfig:31:#include? "../firebase/google_sign_in.dev.xcconfig"
apps/shopkeeper_app/ios/Flutter/Release.xcconfig:8:// ios/firebase/google_sign_in.prod.xcconfig provides the real prod
apps/shopkeeper_app/ios/Flutter/Release.xcconfig:15:// AND ensure ios/firebase/google_sign_in.staging.xcconfig exists with the
apps/shopkeeper_app/ios/Flutter/Release.xcconfig:29:#include? "../firebase/google_sign_in.prod.xcconfig"
apps/shopkeeper_app/ios/Runner/Info.plist:57:	<!-- Google Sign-In URL scheme — set via REVERSED_CLIENT_ID from GoogleService-Info.plist -->
apps/shopkeeper_app/ios/firebase/GoogleService-Info.prod.plist:22:	<string>yugma-dukaan-prod.firebasestorage.app</string>
apps/shopkeeper_app/ios/firebase/GoogleService-Info.staging.plist:16:	<string>yugma-dukaan-staging.firebasestorage.app</string>
apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig.template:9://      dev project's GoogleService-Info.plist (Firebase Console → iOS app
apps/shopkeeper_app/ios/firebase/google_sign_in.prod.xcconfig:9:// Source: yugma-dukaan-prod GoogleService-Info.plist → REVERSED_CLIENT_ID.
apps/shopkeeper_app/lib/main.dart:13:import 'package:firebase_auth/firebase_auth.dart' as fb;
apps/shopkeeper_app/lib/main.dart:14:import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
apps/shopkeeper_app/lib/main.dart:15:import 'package:firebase_remote_config/firebase_remote_config.dart';
apps/shopkeeper_app/lib/main.dart:16:import 'package:firebase_storage/firebase_storage.dart';
apps/shopkeeper_app/lib/main.dart:24:import 'firebase_env.dart';
apps/shopkeeper_app/lib/main.dart:25:import 'firebase_options_dev.dart';
apps/shopkeeper_app/lib/main.dart:26:import 'firebase_options_prod.dart';
apps/shopkeeper_app/lib/main.dart:27:import 'firebase_options_staging.dart';
apps/shopkeeper_app/lib/main.dart:43:      final FirebaseOptions firebaseOptions;
apps/shopkeeper_app/lib/main.dart:44:      switch (firebaseEnv) {
apps/shopkeeper_app/lib/main.dart:46:          firebaseOptions = ProdFirebaseOptions.currentPlatform;
apps/shopkeeper_app/lib/main.dart:47:          assertFirebaseEnvConfigured(firebaseOptions);
apps/shopkeeper_app/lib/main.dart:49:          firebaseOptions = StagingFirebaseOptions.currentPlatform;
apps/shopkeeper_app/lib/main.dart:50:          assertFirebaseEnvConfigured(firebaseOptions);
apps/shopkeeper_app/lib/main.dart:52:          firebaseOptions = DevFirebaseOptions.currentPlatform;
apps/shopkeeper_app/lib/main.dart:55:            'Unknown FIREBASE_ENV value: "$firebaseEnv". '
apps/shopkeeper_app/lib/main.dart:61:        options: firebaseOptions,
apps/shopkeeper_app/lib/main.dart:68:        firebaseAuth: fb.FirebaseAuth.instance,
apps/shopkeeper_app/lib/main.dart:148:    firebaseStorage: FirebaseStorage.instance,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"signInWithGoogle\\|GoogleSignIn\" packages apps/shopkeeper_app apps/customer_app | Select-Object -First 100" in C:\Alok\Business Projects\Almira-Project
 succeeded in 504ms:
apps/customer_app/test/features/auth/dpdp_consent_test.dart:383:  Future<AppUser> signInWithGoogle() async => throw UnimplementedError();
apps/shopkeeper_app/lib/features/auth/auth_controller.dart:104:  Future<void> signInWithGoogle() async {
apps/shopkeeper_app/lib/features/auth/auth_controller.dart:109:      final user = await authProvider.signInWithGoogle();
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart:77:              _GoogleSignInButton(
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart:83:                      .signInWithGoogle();
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart:198:class _GoogleSignInButton extends StatelessWidget {
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart:199:  const _GoogleSignInButton({
apps/shopkeeper_app/lib/features/auth/sign_in_screen.dart:234:                strings.signInWithGoogle,
apps/shopkeeper_app/test/inventory_test.dart:769:  Future<void> signInWithGoogle() async {}
apps/shopkeeper_app/test/widget_test.dart:197:      expect(hi.signInWithGoogle, isNotEmpty);
apps/shopkeeper_app/test/widget_test.dart:210:      expect(en.signInWithGoogle, isNotEmpty);
apps/shopkeeper_app/test/widget_test.dart:259:        hi.signInWithGoogle,
apps/shopkeeper_app/test/widget_test.dart:269:        en.signInWithGoogle,
apps/shopkeeper_app/test/widget_test.dart:305:      expect(find.text(const AppStringsHi().signInWithGoogle), findsOneWidget);
apps/shopkeeper_app/test/widget_test.dart:383:      expect(find.text(const AppStringsHi().signInWithGoogle), findsOneWidget);
apps/shopkeeper_app/test/widget_test.dart:597:  Future<void> signInWithGoogle() async {}
packages/lib_core/lib/src/adapters/auth_provider.dart:286:  Future<AppUser> signInWithGoogle();
packages/lib_core/lib/src/adapters/auth_provider_email_magic_link.dart:64:  Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:23:  /// callers should pass `fb.FirebaseAuth.instance` and a default `GoogleSignIn`.
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:31:    GoogleSignIn? googleSignIn,
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:35:        _googleSignIn = googleSignIn ?? GoogleSignIn(),
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:41:  final GoogleSignIn _googleSignIn;
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:265:  Future<AppUser> signInWithGoogle() async {
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:269:    final GoogleSignInAccount? googleUser;
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:273:      _log.severe('GoogleSignIn.signIn() failed: $e\n$st');
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:292:    final GoogleSignInAuthentication googleAuth;
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:296:      _log.severe('GoogleSignInAccount.authentication failed: $e\n$st');
packages/lib_core/lib/src/adapters/auth_provider_msg91.dart:75:  Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
packages/lib_core/lib/src/adapters/auth_provider_upi_only.dart:58:  Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
packages/lib_core/lib/src/locale/strings_base.dart:536:  String get signInWithGoogle;
packages/lib_core/lib/src/locale/strings_en.dart:476:  String get signInWithGoogle => 'Sign in with Google';
packages/lib_core/lib/src/locale/strings_hi.dart:479:  String get signInWithGoogle => 'Google से sign in कीजिए';
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:19:  // Required for tests that touch GoogleSignIn which calls platform channels.
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:134:    // signInWithGoogle
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:137:    group('signInWithGoogle', () {
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:141:          // The default GoogleSignIn instance returns null (cancelled) in tests.
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:143:            provider.signInWithGoogle(),
packages/lib_core/test/adapters/auth_provider_stubs_test.dart:6://   2. Delegate signInAnonymous + signInWithGoogle + signOut to a wrapped
packages/lib_core/test/locale/strings_test.dart:162:    'signInWithGoogle': s.signInWithGoogle,
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:136:  Future<AppUser> signInWithGoogle() {
packages/lib_core/test/services/phone_upgrade_coordinator_test.dart:204:  Future<AppUser> signInWithGoogle() => throw UnimplementedError();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/adapters/auth_provider_firebase.dart | Select-Object -First 360 | ForEach-Object {"{0,4}: {1}" -f ($global:ap=$global:ap+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 537ms:
   1: // =============================================================================
   2: // AuthProviderFirebase â€” the default implementation of AuthProvider.
   3: //
   4: // Wraps `firebase_auth` and `google_sign_in`. Anonymous + Phone + Google are
   5: // all routed through Firebase. The 10k/mo Blaze SMS quota is the cost ceiling
   6: // (per SAD Â§10).
   7: //
   8: // PRD I6.1 AC #2: this class.
   9: // =============================================================================
  10: 
  11: import 'dart:async';
  12: 
  13: import 'package:cloud_firestore/cloud_firestore.dart';
  14: import 'package:firebase_auth/firebase_auth.dart' as fb;
  15: import 'package:google_sign_in/google_sign_in.dart';
  16: import 'package:logging/logging.dart';
  17: 
  18: import 'auth_provider.dart';
  19: 
  20: /// Firebase-backed [AuthProvider]. Production default.
  21: class AuthProviderFirebase implements AuthProvider {
  22:   /// [auth] and [googleSignIn] are injectable for testability â€” production
  23:   /// callers should pass `fb.FirebaseAuth.instance` and a default `GoogleSignIn`.
  24:   ///
  25:   /// [shopId]: when provided, a successful [confirmPhoneVerification] writes a
  26:   /// fire-and-forget increment to `system/phone_auth_quota/shops/{shopId}` so
  27:   /// the per-shop quota monitor (WS6.2) can apply graduated responses per-shop
  28:   /// rather than globally. Omit in tests that don't need Firestore.
  29:   AuthProviderFirebase({
  30:     required fb.FirebaseAuth auth,
  31:     GoogleSignIn? googleSignIn,
  32:     String? shopId,
  33:     FirebaseFirestore? firestore,
  34:   })  : _auth = auth,
  35:         _googleSignIn = googleSignIn ?? GoogleSignIn(),
  36:         _shopId = shopId,
  37:         _firestore =
  38:             firestore ?? (shopId != null ? FirebaseFirestore.instance : null);
  39: 
  40:   final fb.FirebaseAuth _auth;
  41:   final GoogleSignIn _googleSignIn;
  42:   final String? _shopId;
  43:   final FirebaseFirestore? _firestore;
  44:   static final Logger _log = Logger('AuthProviderFirebase');
  45: 
  46:   @override
  47:   Stream<AppUser?> get authStateChanges =>
  48:       _auth.authStateChanges().map(_toAppUser);
  49: 
  50:   @override
  51:   AppUser? get currentUser => _toAppUser(_auth.currentUser);
  52: 
  53:   // ---------------------------------------------------------------------------
  54:   // Tier 0 â€” Anonymous
  55:   // ---------------------------------------------------------------------------
  56: 
  57:   @override
  58:   Future<AppUser> signInAnonymous() async {
  59:     // Idempotent â€” if already signed in (anonymous OR upgraded), return current.
  60:     final existing = _auth.currentUser;
  61:     if (existing != null) {
  62:       return _toAppUser(existing)!;
  63:     }
  64: 
  65:     try {
  66:       final cred = await _auth.signInAnonymously();
  67:       final user = cred.user;
  68:       if (user == null) {
  69:         throw const AuthException(
  70:           AuthErrorCode.unknown,
  71:           'Anonymous sign-in returned null user',
  72:         );
  73:       }
  74:       _log.info('Anonymous sign-in successful: ${user.uid}');
  75:       return _toAppUser(user)!;
  76:     } on fb.FirebaseAuthException catch (e) {
  77:       throw _normalize(e);
  78:     }
  79:   }
  80: 
  81:   // ---------------------------------------------------------------------------
  82:   // Tier 1 â€” Phone OTP (with anonymous â†’ phone upgrade preserving UID)
  83:   // ---------------------------------------------------------------------------
  84: 
  85:   @override
  86:   Future<PhoneVerificationResult> requestPhoneVerification(
  87:     String phoneE164,
  88:   ) async {
  89:     if (!_isE164(phoneE164)) {
  90:       throw AuthException(
  91:         AuthErrorCode.invalidPhoneNumber,
  92:         'Phone number "$phoneE164" is not in E.164 format',
  93:       );
  94:     }
  95: 
  96:     final completer = Completer<PhoneVerificationResult>();
  97: 
  98:     // Explicit completion flag â€” the Completer.isCompleted check alone is
  99:     // insufficient under race conditions where two callbacks fire in the
 100:     // same microtask (observed on slow tier-3 Android during network flap).
 101:     // Sprint 2.1 code review finding C7: without this flag,
 102:     // `verificationFailed` and `codeSent` firing simultaneously could both
 103:     // pass the `isCompleted` check and throw "Future already completed".
 104:     // The flag closes the race because Dart is single-threaded within a
 105:     // single isolate â€” once any callback sets it, no other callback can
 106:     // enter the critical section on the same event-loop turn.
 107:     var completed = false;
 108: 
 109:     void safeComplete(PhoneVerificationResult result) {
 110:       if (completed) return;
 111:       completed = true;
 112:       completer.complete(result);
 113:     }
 114: 
 115:     void safeCompleteError(Object error) {
 116:       if (completed) return;
 117:       completed = true;
 118:       completer.completeError(error);
 119:     }
 120: 
 121:     try {
 122:       await _auth.verifyPhoneNumber(
 123:         phoneNumber: phoneE164,
 124:         timeout: const Duration(seconds: 60),
 125: 
 126:         // Android instant-verification path. We treat this as a normal code
 127:         // delivery so the upper layer flow is consistent with iOS.
 128:         verificationCompleted: (fb.PhoneAuthCredential credential) {
 129:           // Intentional no-op: we want the user to type the code so the funnel
 130:           // event is recorded the same way on every platform. Instant-verify
 131:           // does happen on the device but we ignore it.
 132:         },
 133: 
 134:         verificationFailed: (fb.FirebaseAuthException e) {
 135:           safeCompleteError(_normalize(e));
 136:         },
 137: 
 138:         codeSent: (String verificationId, int? resendToken) {
 139:           safeComplete(
 140:             PhoneVerificationResult(
 141:               verificationId: verificationId,
 142:               codeExpiry: const Duration(seconds: 60),
 143:               resendToken: resendToken,
 144:             ),
 145:           );
 146:         },
 147: 
 148:         codeAutoRetrievalTimeout: (String verificationId) {
 149:           // Auto-retrieval timed out â€” that's fine, the user types it manually.
 150:         },
 151:       );
 152:     } on fb.FirebaseAuthException catch (e) {
 153:       safeCompleteError(_normalize(e));
 154:     }
 155: 
 156:     return completer.future;
 157:   }
 158: 
 159:   @override
 160:   Future<AppUser> confirmPhoneVerification(
 161:     String verificationId,
 162:     String code,
 163:   ) async {
 164:     final credential = fb.PhoneAuthProvider.credential(
 165:       verificationId: verificationId,
 166:       smsCode: code,
 167:     );
 168: 
 169:     final existing = _auth.currentUser;
 170:     final sourceAnonymousUid =
 171:         (existing != null && existing.isAnonymous) ? existing.uid : null;
 172: 
 173:     // ---- Anonymous â†’ Phone upgrade (SAD Â§4 Flow 1) ----
 174:     if (sourceAnonymousUid != null) {
 175:       try {
 176:         final linkResult = await existing!.linkWithCredential(credential);
 177:         final user = linkResult.user;
 178:         if (user == null) {
 179:           throw const AuthException(
 180:             AuthErrorCode.unknown,
 181:             'linkWithCredential returned null user',
 182:           );
 183:         }
 184:         _log.info('Anonymous â†’ Phone upgrade successful: ${user.uid}');
 185:         _incrementPerShopSmsCounter();
 186:         return _toAppUser(user)!;
 187:       } on fb.FirebaseAuthException catch (e) {
 188:         // ---- Collision recovery (SAD Â§4 Flow 4) ----
 189:         //
 190:         // Fixed in response to Sprint 2.1 code review findings C1 + C2.
 191:         // Original implementation threw and let the coordinator re-call
 192:         // confirmPhoneVerification, but Firebase consumes the verification
 193:         // code on first use â€” a second call would fail with
 194:         // invalid-verification-code. The correct pattern is to extract
 195:         // e.credential (the already-validated PhoneAuthCredential) and
 196:         // call signInWithCredential with it, which signs into the
 197:         // existing phone-verified UID without consuming a new OTP.
 198:         if (e.code == 'credential-already-in-use' ||
 199:             e.code == 'account-exists-with-different-credential') {
 200:           final recovered = e.credential;
 201:           if (recovered == null) {
 202:             // Firebase didn't give us a recoverable credential â€” this
 203:             // shouldn't happen for phone auth but we handle it defensively.
 204:             _log.severe(
 205:               'credential-already-in-use with null e.credential â€” '
 206:               'cannot recover. UID=${sourceAnonymousUid}',
 207:             );
 208:             throw _normalize(e);
 209:           }
 210:           try {
 211:             final signInResult = await _auth.signInWithCredential(recovered);
 212:             final destUser = signInResult.user;
 213:             if (destUser == null) {
 214:               throw const AuthException(
 215:                 AuthErrorCode.unknown,
 216:                 'collision recovery signInWithCredential returned null user',
 217:               );
 218:             }
 219:             _log.info(
 220:               'collision recovery: source=$sourceAnonymousUid '
 221:               'dest=${destUser.uid}',
 222:             );
 223:             // Throw the specialized collision exception so the coordinator
 224:             // can detect this path and run migration + cleanup.
 225:             throw AuthCollisionException(
 226:               destinationUser: _toAppUser(destUser)!,
 227:               sourceAnonymousUid: sourceAnonymousUid,
 228:             );
 229:           } on fb.FirebaseAuthException catch (recoveryError) {
 230:             _log.severe(
 231:               'collision recovery signInWithCredential failed: '
 232:               '${recoveryError.code} â€” ${recoveryError.message}',
 233:             );
 234:             throw _normalize(recoveryError);
 235:           }
 236:         }
 237:         // Other errors â€” normalize and rethrow.
 238:         throw _normalize(e);
 239:       }
 240:     }
 241: 
 242:     // ---- Plain phone sign-in (no anonymous session) ----
 243:     try {
 244:       final cred = await _auth.signInWithCredential(credential);
 245:       final user = cred.user;
 246:       if (user == null) {
 247:         throw const AuthException(
 248:           AuthErrorCode.unknown,
 249:           'signInWithCredential returned null user',
 250:         );
 251:       }
 252:       _log.info('Phone sign-in successful: ${user.uid}');
 253:       _incrementPerShopSmsCounter();
 254:       return _toAppUser(user)!;
 255:     } on fb.FirebaseAuthException catch (e) {
 256:       throw _normalize(e);
 257:     }
 258:   }
 259: 
 260:   // ---------------------------------------------------------------------------
 261:   // Tier 2 â€” Google Sign-In (shopkeeper ops only)
 262:   // ---------------------------------------------------------------------------
 263: 
 264:   @override
 265:   Future<AppUser> signInWithGoogle() async {
 266:     // Step 1 â€” Google picker. Errors from google_sign_in are NOT
 267:     // FirebaseAuthException; they are platform exceptions that must be
 268:     // caught separately per Sprint 2.1 code review finding C6.
 269:     final GoogleSignInAccount? googleUser;
 270:     try {
 271:       googleUser = await _googleSignIn.signIn();
 272:     } on Object catch (e, st) {
 273:       _log.severe('GoogleSignIn.signIn() failed: $e\n$st');
 274:       throw AuthException(
 275:         AuthErrorCode.unknown,
 276:         'Google sign-in picker failed: $e',
 277:         e,
 278:       );
 279:     }
 280: 
 281:     if (googleUser == null) {
 282:       // User dismissed the picker.
 283:       throw const AuthException(
 284:         AuthErrorCode.cancelled,
 285:         'Google sign-in cancelled by user',
 286:       );
 287:     }
 288: 
 289:     // Step 2 â€” Fetch the Google auth tokens. Can also throw
 290:     // google_sign_in platform errors if the Google account is in a
 291:     // weird state (revoked refresh token, network flap).
 292:     final GoogleSignInAuthentication googleAuth;
 293:     try {
 294:       googleAuth = await googleUser.authentication;
 295:     } on Object catch (e, st) {
 296:       _log.severe('GoogleSignInAccount.authentication failed: $e\n$st');
 297:       throw AuthException(
 298:         AuthErrorCode.unknown,
 299:         'Google auth token fetch failed: $e',
 300:         e,
 301:       );
 302:     }
 303: 
 304:     // Step 3 â€” Exchange for Firebase credential + sign in. This is the
 305:     // only step that legitimately throws FirebaseAuthException.
 306:     final credential = fb.GoogleAuthProvider.credential(
 307:       accessToken: googleAuth.accessToken,
 308:       idToken: googleAuth.idToken,
 309:     );
 310: 
 311:     try {
 312:       final cred = await _auth.signInWithCredential(credential);
 313:       final user = cred.user;
 314:       if (user == null) {
 315:         throw const AuthException(
 316:           AuthErrorCode.unknown,
 317:           'Google signInWithCredential returned null user',
 318:         );
 319:       }
 320:       _log.info('Google sign-in successful: ${user.uid} (${user.email})');
 321:       return _toAppUser(user)!;
 322:     } on fb.FirebaseAuthException catch (e) {
 323:       throw _normalize(e);
 324:     }
 325:   }
 326: 
 327:   // ---------------------------------------------------------------------------
 328:   // Sign out
 329:   // ---------------------------------------------------------------------------
 330: 
 331:   @override
 332:   Future<void> signOut() async {
 333:     try {
 334:       // Sign out of Google first (no-op if not signed in via Google).
 335:       if (await _googleSignIn.isSignedIn()) {
 336:         await _googleSignIn.signOut();
 337:       }
 338:       await _auth.signOut();
 339:       _log.info('Signed out');
 340:     } on fb.FirebaseAuthException catch (e) {
 341:       throw _normalize(e);
 342:     }
 343:   }
 344: 
 345:   // ---------------------------------------------------------------------------
 346:   // Token claims
 347:   // ---------------------------------------------------------------------------
 348: 
 349:   @override
 350:   Future<Map<String, dynamic>> getTokenClaims({
 351:     bool forceRefresh = false,
 352:   }) async {
 353:     final user = _auth.currentUser;
 354:     if (user == null) return {};
 355:     final result = await user.getIdTokenResult(forceRefresh);
 356:     return result.claims ?? {};
 357:   }
 358: 
 359:   // ---------------------------------------------------------------------------
 360:   // Per-shop SMS quota counter (WS6.2)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse apps/shopkeeper_app/ios -Filter GoogleService-Info.plist -Force | ForEach-Object {$_.FullName}; git ls-files apps/shopkeeper_app/ios | Select-String -Pattern "GoogleService|project.pbxproj|xcconfig"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 524ms:

apps/shopkeeper_app/ios/Flutter/Debug.xcconfig
apps/shopkeeper_app/ios/Flutter/Release.xcconfig
apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj
apps/shopkeeper_app/ios/firebase/GoogleService-Info.prod.plist
apps/shopkeeper_app/ios/firebase/GoogleService-Info.staging.plist
apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig.template
apps/shopkeeper_app/ios/firebase/google_sign_in.prod.xcconfig



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart analyze --fatal-warnings apps/shopkeeper_app apps/customer_app packages/lib_core functions/src tools/src' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:31:14.761413Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120254 milliseconds

 exited 124 in 120254ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart analyze --fatal-warnings apps/shopkeeper_app' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:34:17.675348Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 180.3 seconds
Output:
command timed out after 180343 milliseconds

 exited 124 in 180343ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps/shopkeeper_app/lib/firebase_options_dev.dart; Write-Host '---prod'; Get-Content apps/shopkeeper_app/lib/firebase_options_prod.dart; Write-Host '---staging'; Get-Content apps/shopkeeper_app/lib/firebase_options_staging.dart" in C:\Alok\Business Projects\Almira-Project
 succeeded in 646ms:
// File generated by FlutterFire CLI â€” DEV environment.
// ignore_for_file: type=lint
//
// This file is the dev-environment equivalent of firebase_options.dart.
// It points to the yugma-dukaan-dev Firebase project and is safe to commit.
// Switching between environments happens in main.dart via --dart-define=FIREBASE_ENV=dev|staging|prod.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// [FirebaseOptions] for the DEV environment (yugma-dukaan-dev).
///
/// Selected at build time when --dart-define=FIREBASE_ENV=dev (the default).
class DevFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DevFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DevFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DevFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DevFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DevFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_8',
    appId: '1:934939527575:android:4d1d0fcee98640ae98dcd2',
    messagingSenderId: '934939527575',
    projectId: 'yugma-dukaan-dev',
    storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyALRsfjo7C8QD1hODxP6YB9xrSK94mgCwk',
    appId: '1:934939527575:ios:d85adf8e4f6cb00f98dcd2',
    messagingSenderId: '934939527575',
    projectId: 'yugma-dukaan-dev',
    storageBucket: 'yugma-dukaan-dev.firebasestorage.app',
    iosBundleId: 'com.yugmalabs.shopkeeperApp',
  );
}
---prod
// PRODUCTION environment Firebase options â€” TEMPLATE FILE.
// ignore_for_file: type=lint
//
// These are placeholder values. Before building for production, run:
//   flutterfire configure --project yugma-dukaan-prod \
//     --out apps/shopkeeper_app/lib/firebase_options_prod.dart
//
// CRITICAL: Do NOT commit real credentials to git. Real credentials must
// never be stored in version control. The assertFirebaseEnvConfigured()
// check in firebase_env.dart will throw immediately at app startup if
// placeholder strings are detected, causing the release build to fail
// visibly rather than silently connecting to the wrong Firebase project.
//
// Workflow:
//   1. Run the flutterfire configure command above (generates real options).
//   2. Build: flutter build apk --release --dart-define=FIREBASE_ENV=prod
//   3. Do NOT commit the file after step 1 â€” keep real credentials out of git.
//      The template (this file) stays committed; the real output is ephemeral.
//   4. Verify the Codex review gate passes before distributing the APK/IPA.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// [FirebaseOptions] for the PRODUCTION environment (yugma-dukaan-prod).
///
/// Selected at build time when --dart-define=FIREBASE_ENV=prod.
/// All values below are PLACEHOLDERS â€” replace by running:
///   flutterfire configure --project yugma-dukaan-prod
class ProdFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'ProdFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'ProdFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'ProdFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'ProdFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'ProdFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAUiCeFyyhUCUp2Vb84pQ2xBSw5wMwi2Gk',
    appId: '1:1066843618613:android:434b7310b76bf7c627e07c', // com.yugmalabs.shopkeeper_app
    messagingSenderId: '1066843618613',
    projectId: 'yugma-dukaan-prod',
    storageBucket: 'yugma-dukaan-prod.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDhLuxPYRda5yhOphuSJa0izgJnS5PKepg',
    appId: '1:1066843618613:ios:4c64d31d44384cdd27e07c',
    messagingSenderId: '1066843618613',
    projectId: 'yugma-dukaan-prod',
    storageBucket: 'yugma-dukaan-prod.firebasestorage.app',
    iosBundleId: 'com.yugmalabs.shopkeeperApp',
    iosClientId: '1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2.apps.googleusercontent.com',
  );
}
---staging
// Staging environment Firebase options â€” generated 2026-05-15.
// Project: yugma-dukaan-staging (939619699554)
// ignore_for_file: type=lint
//
// iOS app registered via: firebase apps:create ios --bundle-id com.yugmalabs.shopkeeperApp
// Regenerate: firebase apps:sdkconfig ios 1:939619699554:ios:0009a7a9997dd8e6e3ba3b
//
//     --out apps/shopkeeper_app/lib/firebase_options_staging.dart
//
// IMPORTANT: Do NOT commit real credentials to git. The CI pipeline and
// the assertFirebaseEnvConfigured() check in firebase_env.dart will fail
// fast if placeholder strings are detected at runtime for non-dev environments.
//
// Workflow:
//   1. Run the flutterfire configure command above (generates real options).
//   2. Build: flutter build apk --release --dart-define=FIREBASE_ENV=staging
//   3. Do NOT commit the file after step 1 â€” keep real credentials out of git.
//      The template (this file) stays committed; the real output is ephemeral.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// [FirebaseOptions] for the STAGING environment (yugma-dukaan-staging).
///
/// Selected at build time when --dart-define=FIREBASE_ENV=staging.
/// All values below are PLACEHOLDERS â€” replace by running:
///   flutterfire configure --project yugma-dukaan-staging
class StagingFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'StagingFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'StagingFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'StagingFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'StagingFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'StagingFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB1Omunx7rrG7OOBT47MFu6aFxl97Xk8jg',
    appId: '1:939619699554:android:270e72adf15c52e6e3ba3b', // com.yugmalabs.shopkeeper_app
    messagingSenderId: '939619699554',
    projectId: 'yugma-dukaan-staging',
    storageBucket: 'yugma-dukaan-staging.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBU7eQ_dH69J7CCPwl41pV8RP4OcpeSojU',
    appId: '1:939619699554:ios:0009a7a9997dd8e6e3ba3b',
    messagingSenderId: '939619699554',
    projectId: 'yugma-dukaan-staging',
    storageBucket: 'yugma-dukaan-staging.firebasestorage.app',
    iosBundleId: 'com.yugmalabs.shopkeeperApp',
  );
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
import json, pathlib
for fn in ['dev','staging','prod']:
 p=pathlib.Path(f'apps/shopkeeper_app/android/app/google-services.{fn}.json')
 data=json.loads(p.read_text())
 print(fn, data.get('project_info',{}).get('project_id'), [c['client_info']['android_client_info']['package_name'] for c in data.get('client',[]) if 'android_client_info' in c.get('client_info',{})])
 print('storage', data.get('project_info',{}).get('storage_bucket'))
'@ | python -" in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:34:28.278808Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
dev yugma-dukaan-dev ['com.suniltrading.app', 'com.yugmalabs.customer_app', 'com.yugmalabs.shopkeeper_app']
storage yugma-dukaan-dev.firebasestorage.app
Traceback (most recent call last):
  File "<stdin>", line 4, in <module>
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\json\__init__.py", line 346, in loads
    return _default_decoder.decode(s)
           ^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\json\decoder.py", line 338, in decode
    obj, end = self.raw_decode(s, idx=_w(s, 0).end())
               ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\json\decoder.py", line 356, in raw_decode
    raise JSONDecodeError("Expecting value", s, err.value) from None
json.decoder.JSONDecodeError: Expecting value: line 1 column 1 (char 0)

 exited 1 in 535ms:
dev yugma-dukaan-dev ['com.suniltrading.app', 'com.yugmalabs.customer_app', 'com.yugmalabs.shopkeeper_app']
storage yugma-dukaan-dev.firebasestorage.app
Traceback (most recent call last):
  File "<stdin>", line 4, in <module>
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\json\__init__.py", line 346, in loads
    return _default_decoder.decode(s)
           ^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\json\decoder.py", line 338, in decode
    obj, end = self.raw_decode(s, idx=_w(s, 0).end())
               ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "C:\Users\alokt\AppData\Local\Programs\Python\Python312\Lib\json\decoder.py", line 356, in raw_decode
    raise JSONDecodeError("Expecting value", s, err.value) from None
json.decoder.JSONDecodeError: Expecting value: line 1 column 1 (char 0)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps/shopkeeper_app/android/app/google-services.staging.json -TotalCount 80; Write-Host '---prod'; Get-Content apps/shopkeeper_app/android/app/google-services.prod.json -TotalCount 40" in C:\Alok\Business Projects\Almira-Project
 succeeded in 758ms:
{
  "project_info": {
    "project_number": "939619699554",
    "project_id": "yugma-dukaan-staging",
    "storage_bucket": "yugma-dukaan-staging.firebasestorage.app"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:939619699554:android:161fff1517d73b5ee3ba3b",
        "android_client_info": {
          "package_name": "ai.yugmalabs.dukaan"
        }
      },
      "oauth_client": [],
      "api_key": [
        {
          "current_key": "AIzaSyB1Omunx7rrG7OOBT47MFu6aFxl97Xk8jg"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": []
        }
      }
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:939619699554:android:d29c3aca7cf65056e3ba3b",
        "android_client_info": {
          "package_name": "ai.yugmalabs.dukaan.ops"
        }
      },
      "oauth_client": [],
      "api_key": [
        {
          "current_key": "AIzaSyB1Omunx7rrG7OOBT47MFu6aFxl97Xk8jg"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": []
        }
      }
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:939619699554:android:270e72adf15c52e6e3ba3b",
        "android_client_info": {
          "package_name": "com.yugmalabs.shopkeeper_app"
        }
      },
      "oauth_client": [],
      "api_key": [
        {
          "current_key": "AIzaSyB1Omunx7rrG7OOBT47MFu6aFxl97Xk8jg"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": []
        }
      }
    }
  ],
  "configuration_version": "1"
}
---prod
{
  "project_info": {
    "project_number": "1066843618613",
    "project_id": "yugma-dukaan-prod",
    "storage_bucket": "yugma-dukaan-prod.firebasestorage.app"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:1066843618613:android:8ccf1b6e793194e927e07c",
        "android_client_info": {
          "package_name": "ai.yugmalabs.dukaan"
        }
      },
      "oauth_client": [
        {
          "client_id": "1066843618613-91utancf275ie57cf47llhcerqu410q0.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "ai.yugmalabs.dukaan",
            "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
          }
        },
        {
          "client_id": "1066843618613-lqccfq17ii0ss0bdrakn7aosevdalft7.apps.googleusercontent.com",
          "client_type": 1,
          "android_info": {
            "package_name": "ai.yugmalabs.dukaan",
            "certificate_hash": "34248e2ac5fe39990f2e19f76ca279975d2ba123"
          }
        },
        {
          "client_id": "1066843618613-nspjao5c27e8egjg2r39r8bg66k36bh7.apps.googleusercontent.com",
          "client_type": 3
        }
      ],
      "api_key": [
        {
          "current_key": "AIzaSyAUiCeFyyhUCUp2Vb84pQ2xBSw5wMwi2Gk"
        }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
import json, pathlib
for fn in ['staging','prod']:
 p=pathlib.Path(f'apps/shopkeeper_app/android/app/google-services.{fn}.json')
 txt=p.read_text(encoding='utf-8-sig')
 data=json.loads(txt)
 print(fn, data['project_info']['project_id'])
 for c in data['client']:
  ci=c.get('client_info',{}).get('android_client_info',{})
  if ci.get('package_name')=='com.yugmalabs.shopkeeper_app':
   print('  shopkeeper app id', c['client_info']['mobilesdk_app_id'], 'oauth count', len(c.get('oauth_client',[])))
   print(c.get('oauth_client',[])[:3])
'@ | python -" in C:\Alok\Business Projects\Almira-Project
 succeeded in 475ms:
staging yugma-dukaan-staging
  shopkeeper app id 1:939619699554:android:270e72adf15c52e6e3ba3b oauth count 0
[]
prod yugma-dukaan-prod
  shopkeeper app id 1:1066843618613:android:434b7310b76bf7c627e07c oauth count 1
[{'client_id': '1066843618613-nspjao5c27e8egjg2r39r8bg66k36bh7.apps.googleusercontent.com', 'client_type': 3}]

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
import json,pathlib
p=pathlib.Path('apps/shopkeeper_app/android/app/google-services.dev.json')
data=json.loads(p.read_text(encoding='utf-8-sig'))
for c in data['client']:
 ci=c['client_info']['android_client_info']['package_name']
 if ci=='com.yugmalabs.shopkeeper_app':
  print('dev oauth', c.get('oauth_client',[]))
'@ | python -" in C:\Alok\Business Projects\Almira-Project
 succeeded in 498ms:
dev oauth [{'client_id': '934939527575-mlq36chrhfid7qunqs60ug2dqmi2n6js.apps.googleusercontent.com', 'client_type': 1, 'android_info': {'package_name': 'com.yugmalabs.shopkeeper_app', 'certificate_hash': '3df23e55392522dfc549d75e69c7c5aec5d2b8fa'}}, {'client_id': '934939527575-k4mhdmh7efelba11l6o3fcibfbdaa93l.apps.googleusercontent.com', 'client_type': 3}]

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$files=@('"'apps/shopkeeper_app/android/app/google-services.staging.json','apps/shopkeeper_app/android/app/google-services.prod.json'); foreach("'$f in $files){Write-Host '"'---' "'$f; $i=0; Get-Content $f | ForEach-Object {$i++; if($i -ge 35 -and $i -le 120){"{0,4}: {1}" -f $i,$_}}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 649ms:
--- apps/shopkeeper_app/android/app/google-services.staging.json
  35:       "api_key": [
  36:         {
  37:           "current_key": "AIzaSyB1Omunx7rrG7OOBT47MFu6aFxl97Xk8jg"
  38:         }
  39:       ],
  40:       "services": {
  41:         "appinvite_service": {
  42:           "other_platform_oauth_client": []
  43:         }
  44:       }
  45:     },
  46:     {
  47:       "client_info": {
  48:         "mobilesdk_app_id": "1:939619699554:android:270e72adf15c52e6e3ba3b",
  49:         "android_client_info": {
  50:           "package_name": "com.yugmalabs.shopkeeper_app"
  51:         }
  52:       },
  53:       "oauth_client": [],
  54:       "api_key": [
  55:         {
  56:           "current_key": "AIzaSyB1Omunx7rrG7OOBT47MFu6aFxl97Xk8jg"
  57:         }
  58:       ],
  59:       "services": {
  60:         "appinvite_service": {
  61:           "other_platform_oauth_client": []
  62:         }
  63:       }
  64:     }
  65:   ],
  66:   "configuration_version": "1"
  67: }
--- apps/shopkeeper_app/android/app/google-services.prod.json
  35:         }
  36:       ],
  37:       "api_key": [
  38:         {
  39:           "current_key": "AIzaSyAUiCeFyyhUCUp2Vb84pQ2xBSw5wMwi2Gk"
  40:         }
  41:       ],
  42:       "services": {
  43:         "appinvite_service": {
  44:           "other_platform_oauth_client": [
  45:             {
  46:               "client_id": "1066843618613-nspjao5c27e8egjg2r39r8bg66k36bh7.apps.googleusercontent.com",
  47:               "client_type": 3
  48:             },
  49:             {
  50:               "client_id": "1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2.apps.googleusercontent.com",
  51:               "client_type": 2,
  52:               "ios_info": {
  53:                 "bundle_id": "com.yugmalabs.shopkeeperApp"
  54:               }
  55:             }
  56:           ]
  57:         }
  58:       }
  59:     },
  60:     {
  61:       "client_info": {
  62:         "mobilesdk_app_id": "1:1066843618613:android:070562deae6db91c27e07c",
  63:         "android_client_info": {
  64:           "package_name": "ai.yugmalabs.dukaan.ops"
  65:         }
  66:       },
  67:       "oauth_client": [
  68:         {
  69:           "client_id": "1066843618613-1am517uo7ivj53322n000hepb69pd3ud.apps.googleusercontent.com",
  70:           "client_type": 1,
  71:           "android_info": {
  72:             "package_name": "ai.yugmalabs.dukaan.ops",
  73:             "certificate_hash": "3df23e55392522dfc549d75e69c7c5aec5d2b8fa"
  74:           }
  75:         },
  76:         {
  77:           "client_id": "1066843618613-2ik7gd456unjqk0r5bli7t22qvsbvdqi.apps.googleusercontent.com",
  78:           "client_type": 1,
  79:           "android_info": {
  80:             "package_name": "ai.yugmalabs.dukaan.ops",
  81:             "certificate_hash": "34248e2ac5fe39990f2e19f76ca279975d2ba123"
  82:           }
  83:         },
  84:         {
  85:           "client_id": "1066843618613-nspjao5c27e8egjg2r39r8bg66k36bh7.apps.googleusercontent.com",
  86:           "client_type": 3
  87:         }
  88:       ],
  89:       "api_key": [
  90:         {
  91:           "current_key": "AIzaSyAUiCeFyyhUCUp2Vb84pQ2xBSw5wMwi2Gk"
  92:         }
  93:       ],
  94:       "services": {
  95:         "appinvite_service": {
  96:           "other_platform_oauth_client": [
  97:             {
  98:               "client_id": "1066843618613-nspjao5c27e8egjg2r39r8bg66k36bh7.apps.googleusercontent.com",
  99:               "client_type": 3
 100:             },
 101:             {
 102:               "client_id": "1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2.apps.googleusercontent.com",
 103:               "client_type": 2,
 104:               "ios_info": {
 105:                 "bundle_id": "com.yugmalabs.shopkeeperApp"
 106:               }
 107:             }
 108:           ]
 109:         }
 110:       }
 111:     },
 112:     {
 113:       "client_info": {
 114:         "mobilesdk_app_id": "1:1066843618613:android:434b7310b76bf7c627e07c",
 115:         "android_client_info": {
 116:           "package_name": "com.yugmalabs.shopkeeper_app"
 117:         }
 118:       },
 119:       "oauth_client": [
 120:         {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content apps/shopkeeper_app/android/app/google-services.prod.json | ForEach-Object {$i++; if($i -ge 112 -and $i -le 155){"{0,4}: {1}" -f $i,$_}}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 451ms:
 112:     {
 113:       "client_info": {
 114:         "mobilesdk_app_id": "1:1066843618613:android:434b7310b76bf7c627e07c",
 115:         "android_client_info": {
 116:           "package_name": "com.yugmalabs.shopkeeper_app"
 117:         }
 118:       },
 119:       "oauth_client": [
 120:         {
 121:           "client_id": "1066843618613-nspjao5c27e8egjg2r39r8bg66k36bh7.apps.googleusercontent.com",
 122:           "client_type": 3
 123:         }
 124:       ],
 125:       "api_key": [
 126:         {
 127:           "current_key": "AIzaSyAUiCeFyyhUCUp2Vb84pQ2xBSw5wMwi2Gk"
 128:         }
 129:       ],
 130:       "services": {
 131:         "appinvite_service": {
 132:           "other_platform_oauth_client": [
 133:             {
 134:               "client_id": "1066843618613-nspjao5c27e8egjg2r39r8bg66k36bh7.apps.googleusercontent.com",
 135:               "client_type": 3
 136:             },
 137:             {
 138:               "client_id": "1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2.apps.googleusercontent.com",
 139:               "client_type": 2,
 140:               "ios_info": {
 141:                 "bundle_id": "com.yugmalabs.shopkeeperApp"
 142:               }
 143:             }
 144:           ]
 145:         }
 146:       }
 147:     }
 148:   ],
 149:   "configuration_version": "1"
 150: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "PRODUCT_BUNDLE_IDENTIFIER" apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj' in C:\Alok\Business Projects\Almira-Project
 succeeded in 457ms:
apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj:371:				PRODUCT_BUNDLE_IDENTIFIER = com.yugmalabs.shopkeeperApp;
apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj:387:				PRODUCT_BUNDLE_IDENTIFIER = com.yugmalabs.shopkeeperApp.RunnerTests;
apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj:404:				PRODUCT_BUNDLE_IDENTIFIER = com.yugmalabs.shopkeeperApp.RunnerTests;
apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj:419:				PRODUCT_BUNDLE_IDENTIFIER = com.yugmalabs.shopkeeperApp.RunnerTests;
apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj:550:				PRODUCT_BUNDLE_IDENTIFIER = com.yugmalabs.shopkeeperApp;
apps/shopkeeper_app/ios/Runner.xcodeproj/project.pbxproj:572:				PRODUCT_BUNDLE_IDENTIFIER = com.yugmalabs.shopkeeperApp;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content functions/package.json; Write-Host '---tsconfig'; Get-Content functions/tsconfig.json" in C:\Alok\Business Projects\Almira-Project
 succeeded in 558ms:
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
---tsconfig
{
  "compilerOptions": {
    "target": "es2022",
    "module": "commonjs",
    "moduleResolution": "node",
    "lib": ["es2022"],
    "outDir": "lib",
    "rootDir": "src",
    "strict": true,
    "noImplicitAny": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "esModuleInterop": true,
    "forceConsistentCasingInFileNames": true,
    "skipLibCheck": true,
    "resolveJsonModule": true,
    "sourceMap": true,
    "declaration": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "lib", "test"]
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2138ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runTestsByPath test/signup_new_operator.test.ts test/provision_new_shop.test.ts --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2645ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runTestsByPath test/signup_new_operator.test.ts test/provision_new_shop.test.ts --runInBand

PASS test/signup_new_operator.test.ts
PASS test/provision_new_shop.test.ts

Test Suites: 2 passed, 2 total
Tests:       23 passed, 23 total
Snapshots:   0 total
Time:        1.183 s, estimated 2 s
Ran all test suites within paths "test/signup_new_operator.test.ts", "test/provision_new_shop.test.ts".

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runTestsByPath ../tools/src/cross_tenant_integrity.test.ts ../tools/src/bhaiya_permissions.test.ts --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
2026-05-16T12:35:40.576780Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.1 seconds
Output:

> yugma-dukaan-functions@0.1.0 test
> jest --runTestsByPath ../tools/src/cross_tenant_integrity.test.ts ../tools/src/bhaiya_permissions.test.ts --runInBand

No tests found, exiting with code 1
Run with `--passWithNoTests` to exit with code 0
No files found in C:\Alok\Business Projects\Almira-Project\functions.
Make sure Jest's configuration does not exclude this directory.
To set up Jest, make sure a package.json file exists.
Jest Documentation: https://jestjs.io/docs/configuration
Files: "../tools/src/cross_tenant_integrity.test.ts", "../tools/src/bhaiya_permissions.test.ts"

 exited 1 in 1135ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runTestsByPath ../tools/src/cross_tenant_integrity.test.ts ../tools/src/bhaiya_permissions.test.ts --runInBand

No tests found, exiting with code 1
Run with `--passWithNoTests` to exit with code 0
No files found in C:\Alok\Business Projects\Almira-Project\functions.
Make sure Jest's configuration does not exclude this directory.
To set up Jest, make sure a package.json file exists.
Jest Documentation: https://jestjs.io/docs/configuration
Files: "../tools/src/cross_tenant_integrity.test.ts", "../tools/src/bhaiya_permissions.test.ts"

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- .github/workflows/ci-flutter.yml .codex-review-passed' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
diff --git a/.codex-review-passed b/.codex-review-passed
index b7651ca..2d3209a 100644
--- a/.codex-review-passed
+++ b/.codex-review-passed
@@ -1 +1,28 @@
-{"timestamp":"2026-05-07T16:53:11-04:00","commit":"c8a40e844062b6b4acc344016c6ac7b24df36260","reviewer":"codex","rounds":15,"findings_resolved":43,"accepted_phase_b_debt":["direct-TextStyle-font-namespace-sweep"]}
+{
+  "timestamp": "2026-05-16T08:09:38-04:00",
+  "commit": "6b0331a75ea02d569165a9a12a222d548235c129",
+  "reviewer": "codex",
+  "rounds": 8,
+  "verdict": "passed-with-deferred-P2",
+  "deferred_findings": [
+    {
+      "id": "r8-P2-1",
+      "summary": "Kill-switch listener warm-up race in providers.dart:53",
+      "rationale": "Already partially mitigated by home_dashboard.dart eager ref.watch (codex-r4). Narrow ms-scale race window; cost circuit breaker. Phase D scope: prefetch first flag value in start()."
+    },
+    {
+      "id": "r8-P2-2",
+      "summary": "uploadVoiceNote (greeting/SKU/presence) bypasses media kill-switch",
+      "rationale": "Pre-existing scope, not introduced by this branch. Follow-up: thread the kill-switch probe through uploadVoiceNote uniformly in lib_core MediaStore adapter."
+    }
+  ],
+  "validation": {
+    "functions_tests": "121/121",
+    "rules_tests": "264/264",
+    "lib_core_tests": "375/377_with_2_pre_existing_user_ui_regressions_unrelated_to_session",
+    "customer_app_tests": "41/41",
+    "shopkeeper_app_tests": "75/75",
+    "android_release_build_with_FIREBASE_ENV": "pass",
+    "android_release_build_without_FIREBASE_ENV": "fails_fast_at_gradle_layer_as_intended"
+  }
+}
diff --git a/.github/workflows/ci-flutter.yml b/.github/workflows/ci-flutter.yml
index 807be3b..1379ee9 100644
--- a/.github/workflows/ci-flutter.yml
+++ b/.github/workflows/ci-flutter.yml
@@ -56,6 +56,8 @@ jobs:
         run: melos run build_runner
 
       - name: Static analysis
+        # melos run analyze → `dart analyze --fatal-warnings` (NOT flutter analyze,
+        # which exits non-zero on info-level lints). See melos.yaml scripts.analyze.
         run: melos run analyze
 
       - name: Format check
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart apps/shopkeeper_app/lib/features/curation/curation_screen.dart apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart | Select-Object -First 800' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:36:08.949092Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.6 seconds
Output:
diff --git a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
index 9ab6e3a..58539d6 100644
--- a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
+++ b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
@@ -35,6 +35,15 @@ String _occasionLabel(String key, AppStrings strings) => switch (key) {
       _ => key,
     };
 
+String _occasionTitleEnglish(String key) => switch (key) {
+      'shaadi' => 'For weddings',
+      'naya_ghar' => 'For new homes',
+      'beti_ka_ghar' => "For daughter's new home",
+      'replacement' => 'To replace the old one',
+      'budget' => 'Budget-friendly picks',
+      _ => key,
+    };
+
 /// Provider for all shortlists in the shop.
 final shortlistsProvider =
     StreamProvider.autoDispose<Map<String, List<String>>>((ref) {
@@ -49,9 +58,10 @@ final shortlistsProvider =
       .map((snap) {
     final result = <String, List<String>>{};
     for (final doc in snap.docs) {
-      final skuIds = List<String>.from(
-        doc.data()['skuIds'] as List? ?? <String>[],
-      );
+      final data = doc.data();
+      final rawSkuIds =
+          data['skuIdsInOrder'] as List? ?? data['skuIds'] as List?;
+      final skuIds = List<String>.from(rawSkuIds ?? <String>[]);
       result[doc.id] = skuIds;
     }
     return result;
@@ -127,6 +137,7 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
         bottom: TabBar(
@@ -176,26 +187,28 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           }).toList(),
         ),
       ),
-      body: shortlistsAsync.when(
-        loading: () => Center(
-          child: CircularProgressIndicator(color: YugmaColors.primary),
+      body: SafeArea(
+        child: shortlistsAsync.when(
+          loading: () => Center(
+            child: CircularProgressIndicator(color: YugmaColors.primary),
+          ),
+          error: (err, _) => Center(child: Text(err.toString())),
+          data: (shortlists) {
+            final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
+            return TabBarView(
+              controller: _tabController,
+              children: _occasionKeys.map((occasionTag) {
+                final skuIds = shortlists[occasionTag] ?? <String>[];
+                return _OccasionTab(
+                  occasionTag: occasionTag,
+                  skuIds: skuIds,
+                  allInventory: inventory,
+                  strings: strings,
+                );
+              }).toList(),
+            );
+          },
         ),
-        error: (err, _) => Center(child: Text(err.toString())),
-        data: (shortlists) {
-          final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
-          return TabBarView(
-            controller: _tabController,
-            children: _occasionKeys.map((occasionTag) {
-              final skuIds = shortlists[occasionTag] ?? <String>[];
-              return _OccasionTab(
-                occasionTag: occasionTag,
-                skuIds: skuIds,
-                allInventory: inventory,
-                strings: strings,
-              );
-            }).toList(),
-          );
-        },
       ),
     );
   }
@@ -244,7 +257,7 @@ class _OccasionTab extends ConsumerWidget {
                     if (newIndex > oldIndex) newIndex--;
                     final item = updated.removeAt(oldIndex);
                     updated.insert(newIndex, item);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   itemBuilder: (ctx, i) {
                     final sku = allInventory
@@ -263,7 +276,7 @@ class _OccasionTab extends ConsumerWidget {
                       // AC #5: long-press or swipe to remove
                       onDismissed: (_) {
                         final updated = List<String>.from(skuIds)..removeAt(i);
-                        _saveOrder(ref, updated);
+                        _saveOrder(context, ref, updated);
                       },
                       child: Container(
                         margin: const EdgeInsets.only(bottom: YugmaSpacing.s1),
@@ -275,29 +288,61 @@ class _OccasionTab extends ConsumerWidget {
                         ),
                         child: Row(
                           children: [
-                            // AC #6: drag handle
-                            Icon(Icons.drag_handle,
-                                color: YugmaColors.textMuted, size: 20),
+                            _SkuPhoto(sku: sku),
                             const SizedBox(width: YugmaSpacing.s2),
                             Expanded(
-                              child: Text(
-                                sku?.nameDevanagari ?? skuIds[i],
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.devaBody,
-                                  fontSize: YugmaTypeScale.body,
-                                  color: YugmaColors.textPrimary,
-                                ),
+                              child: Column(
+                                crossAxisAlignment: CrossAxisAlignment.start,
+                                children: [
+                                  Text(
+                                    sku?.nameDevanagari ?? skuIds[i],
+                                    maxLines: 2,
+                                    overflow: TextOverflow.ellipsis,
+                                    style: TextStyle(
+                                      fontFamily: YugmaFonts.devaBody,
+                                      fontSize: YugmaTypeScale.body,
+                                      color: YugmaColors.textPrimary,
+                                      fontWeight: FontWeight.w600,
+                                    ),
+                                  ),
+                                  if (sku?.name.isNotEmpty == true &&
+                                      sku!.name != sku.nameDevanagari)
+                                    Padding(
+                                      padding: const EdgeInsets.only(top: 2),
+                                      child: Text(
+                                        sku.name,
+                                        maxLines: 1,
+                                        overflow: TextOverflow.ellipsis,
+                                        style: TextStyle(
+                                          fontFamily: YugmaFonts.enBody,
+                                          fontSize: YugmaTypeScale.caption,
+                                          color: YugmaColors.textMuted,
+                                        ),
+                                      ),
+                                    ),
+                                ],
                               ),
                             ),
+                            const SizedBox(width: YugmaSpacing.s2),
                             if (sku != null)
-                              Text(
-                                '₹${sku.basePrice}',
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.mono,
-                                  fontSize: YugmaTypeScale.caption,
-                                  color: YugmaColors.textSecondary,
+                              SizedBox(
+                                width: 76,
+                                child: Text(
+                                  '₹${formatInr(sku.basePrice)}',
+                                  maxLines: 1,
+                                  overflow: TextOverflow.ellipsis,
+                                  textAlign: TextAlign.end,
+                                  style: TextStyle(
+                                    fontFamily: YugmaFonts.mono,
+                                    fontSize: YugmaTypeScale.caption,
+                                    color: YugmaColors.textSecondary,
+                                  ),
                                 ),
                               ),
+                            const SizedBox(width: YugmaSpacing.s1),
+                            // AC #6: drag handle
+                            Icon(Icons.drag_handle,
+                                color: YugmaColors.textMuted, size: 20),
                           ],
                         ),
                       ),
@@ -308,7 +353,7 @@ class _OccasionTab extends ConsumerWidget {
         // AC #4: "Add from inventory" horizontal scroll
         if (available.isNotEmpty)
           Container(
-            height: 80,
+            height: 138,
             decoration: BoxDecoration(
               color: YugmaColors.surface,
               border: Border(
@@ -326,38 +371,47 @@ class _OccasionTab extends ConsumerWidget {
                 return InkWell(
                   onTap: () {
                     final updated = List<String>.from(skuIds)..add(sku.skuId);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   borderRadius: BorderRadius.circular(YugmaRadius.md),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s2),
-                    decoration: BoxDecoration(
-                      border: Border.all(color: YugmaColors.divider),
-                      borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    ),
-                    child: Column(
-                      mainAxisAlignment: MainAxisAlignment.center,
-                      children: [
-                        Text(
-                          sku.nameDevanagari,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                  child: SizedBox(
+                    width: 132,
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s2),
+                      decoration: BoxDecoration(
+                        border: Border.all(color: YugmaColors.divider),
+                        borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      ),
+                      child: Column(
+                        mainAxisAlignment: MainAxisAlignment.center,
+                        crossAxisAlignment: CrossAxisAlignment.stretch,
+                        children: [
+                          Center(child: _SkuPhoto(sku: sku)),
+                          const SizedBox(height: YugmaSpacing.s1),
+                          Text(
+                            sku.nameDevanagari,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                              fontWeight: FontWeight.w600,
+                            ),
+                            maxLines: 1,
+                            overflow: TextOverflow.ellipsis,
                           ),
-                          maxLines: 1,
-                          overflow: TextOverflow.ellipsis,
-                        ),
-                        Text(
-                          strings.curationAddButton,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: 10,
-                            color: YugmaColors.primary,
-                            fontWeight: FontWeight.w600,
+                          Text(
+                            strings.curationAddButton,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: 10,
+                              color: YugmaColors.primary,
+                              fontWeight: FontWeight.w600,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
                 );
@@ -369,17 +423,101 @@ class _OccasionTab extends ConsumerWidget {
   }
 
   /// AC #7: auto-save on every change.
-  void _saveOrder(WidgetRef ref, List<String> updatedSkuIds) {
+  Future<void> _saveOrder(
+    BuildContext context,
+    WidgetRef ref,
+    List<String> updatedSkuIds,
+  ) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    FirebaseFirestore.instance
+    final docRef = FirebaseFirestore.instance
         .collection('shops')
         .doc(shopId)
         .collection('curatedShortlists')
-        .doc(occasionTag)
-        .set(<String, dynamic>{
-      'occasionTag': occasionTag,
-      'skuIds': updatedSkuIds,
-      'updatedAt': FieldValue.serverTimestamp(),
-    }, SetOptions(merge: true));
+        .doc(occasionTag);
+
+    try {
+      final existing = await docRef.get();
+      final payload = <String, dynamic>{
+        'shortlistId': occasionTag,
+        'shopId': shopId,
+        'occasionTag': occasionTag,
+        'occasion': occasionTag,
+        'titleDevanagari': _occasionLabel(occasionTag, strings),
+        'titleEnglish': _occasionTitleEnglish(occasionTag),
+        'skuIdsInOrder': updatedSkuIds,
+        'isActive': true,
+        'updatedAt': FieldValue.serverTimestamp(),
+      };
+      // Set createdAt when the doc is new OR when it already exists but was
+      // created before createdAt was added to the schema (legacy shortlist).
+      // Without this backfill, legacy docs activated here are returned by the
+      // customer shortlist query and fail CuratedShortlist.fromJson because
+      // createdAt is required. merge: true means existing createdAt is not
+      // overwritten if already present.
+      if (!existing.exists || existing.data()?['createdAt'] == null) {
+        payload['createdAt'] = FieldValue.serverTimestamp();
+      }
+
+      await docRef.set(payload, SetOptions(merge: true));
+    } catch (e) {
+      if (context.mounted) {
+        ScaffoldMessenger.of(context).showSnackBar(
+          SnackBar(content: Text(e.toString())),
+        );
+      }
+    }
+  }
+}
+
+class _SkuPhoto extends StatelessWidget {
+  const _SkuPhoto({required this.sku});
+
+  final InventorySku? sku;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl = sku != null && sku!.fallbackPhotoUrls.isNotEmpty
+        ? sku!.fallbackPhotoUrls.first
+        : null;
+
+    return ClipRRect(
+      borderRadius: BorderRadius.circular(YugmaRadius.sm),
+      child: Container(
+        width: 48,
+        height: 58,
+        decoration: BoxDecoration(
+          color: YugmaColors.background,
+          border: Border.all(color: YugmaColors.divider),
+        ),
+        child: imageUrl == null
+            ? Icon(
+                Icons.inventory_2_outlined,
+                color: YugmaColors.textMuted,
+                size: 22,
+              )
+            : Image.network(
+                imageUrl,
+                fit: BoxFit.cover,
+                errorBuilder: (_, __, ___) => Icon(
+                  Icons.inventory_2_outlined,
+                  color: YugmaColors.textMuted,
+                  size: 22,
+                ),
+                loadingBuilder: (context, child, loadingProgress) {
+                  if (loadingProgress == null) return child;
+                  return Center(
+                    child: SizedBox(
+                      width: 16,
+                      height: 16,
+                      child: CircularProgressIndicator(
+                        strokeWidth: 2,
+                        color: YugmaColors.primary,
+                      ),
+                    ),
+                  );
+                },
+              ),
+      ),
+    );
   }
 }
diff --git a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
index 5d0b4af..77c5f6c 100644
--- a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
+++ b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
@@ -19,6 +19,7 @@ import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:go_router/go_router.dart';
 import 'package:lib_core/lib_core.dart';
 
+import '../../providers.dart';
 import '../auth/auth_controller.dart';
 import '../auth/role_gate.dart';
 import '../presence/presence_toggle_screen.dart';
@@ -82,6 +83,13 @@ class HomeDashboard extends ConsumerWidget {
     final strings = const AppStringsHi();
     final operator = authState.value?.operator;
 
+    // Eagerly start the kill-switch listener as soon as the home screen renders.
+    // Without this, killSwitchListenerProvider is lazily constructed on the
+    // first sendText/sendVoiceNote call — that first write can bypass a live
+    // kill-switch because the initial Firestore snapshot hasn't arrived yet.
+    // Watching here ensures the listener is active before any chat interaction.
+    ref.watch(killSwitchListenerProvider);
+
     return Scaffold(
       backgroundColor: theme.shopBackground,
       appBar: AppBar(
@@ -204,45 +212,11 @@ class _InventorySection extends StatelessWidget {
     final theme = context.yugmaTheme;
     final strings = const AppStringsHi();
 
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.inventory_2_outlined,
+      label: strings.inventoryTitle,
       onTap: () => context.push('/inventory'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.inventory_2_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.inventoryTitle,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -259,47 +233,12 @@ class _OrdersSection extends ConsumerWidget {
     final pendingCount =
         ref.watch(_pendingOrdersCountProvider).valueOrNull ?? 0;
 
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.receipt_long_outlined,
+      label: strings.ordersTitle,
       onTap: () => context.push('/orders'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.receipt_long_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.ordersTitle,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            if (pendingCount > 0)
-              _CountBadge(count: pendingCount, theme: theme),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
-        ),
-      ),
+      badgeCount: pendingCount,
+      theme: theme,
     );
   }
 }
@@ -312,38 +251,11 @@ class _CurationSection extends StatelessWidget {
   Widget build(BuildContext context) {
     final strings = const AppStringsHi();
     final theme = context.yugmaTheme;
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.star_outline,
+      label: strings.homeSectionMyPicks,
       onTap: () => context.push('/curation'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(Icons.star_outline, color: theme.shopPrimary, size: 24),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionMyPicks,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(Icons.chevron_right, color: theme.shopTextMuted),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -356,38 +268,11 @@ class _SettingsSection extends StatelessWidget {
   Widget build(BuildContext context) {
     final strings = const AppStringsHi();
     final theme = context.yugmaTheme;
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.settings_outlined,
+      label: strings.homeSectionSettings,
       onTap: () => context.push('/settings'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(Icons.settings_outlined, color: theme.shopPrimary, size: 24),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionSettings,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(Icons.chevron_right, color: theme.shopTextMuted),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -400,47 +285,11 @@ class _DashboardSection extends StatelessWidget {
   Widget build(BuildContext context) {
     final strings = const AppStringsHi();
     final theme = context.yugmaTheme;
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.bar_chart_outlined,
+      label: strings.homeSectionDashboard,
       onTap: () => context.push('/dashboard'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.bar_chart_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionDashboard,
-              style: TextStyle(
-                fontFamily: theme.fontFamilyDevanagariBody,
-                fontSize: YugmaTypeScale.body,
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -456,44 +305,99 @@ class _UdhaarSection extends ConsumerWidget {
     final theme = context.yugmaTheme;
     final openCount = ref.watch(_openUdhaarCountProvider).valueOrNull ?? 0;
 
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.account_balance_wallet_outlined,
+      label: strings.homeSectionUdhaar,
       onTap: () => context.push('/udhaar'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
+      badgeCount: openCount,
+      theme: theme,
+    );
+  }
+}
+
+class _DashboardActionTile extends StatelessWidget {
+  const _DashboardActionTile({
+    required this.icon,
+    required this.label,
+    required this.onTap,
+    required this.theme,
+    this.badgeCount = 0,
+  });
+
+  final IconData icon;
+  final String label;
+  final VoidCallback onTap;
+  final YugmaThemeExtension theme;
+  final int badgeCount;
+
+  @override
+  Widget build(BuildContext context) {
+    return Padding(
+      padding: const EdgeInsets.symmetric(
+        horizontal: YugmaSpacing.s4,
+        vertical: YugmaSpacing.s2,
+      ),
+      child: Material(
+        color: theme.shopSurface,
+        elevation: 1,
+        shadowColor: theme.shopPrimaryDeep.withValues(alpha: 0.18),
+        shape: RoundedRectangleBorder(
           borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
+          side: BorderSide(
+            color: theme.shopPrimary.withValues(alpha: 0.16),
           ),
-          boxShadow: YugmaShadows.card,
         ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.account_balance_wallet_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionUdhaar,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
+        clipBehavior: Clip.antiAlias,
+        child: InkWell(
+          onTap: onTap,
+          child: ConstrainedBox(
+            constraints: const BoxConstraints(minHeight: 72),
+            child: Padding(
+              padding: const EdgeInsets.symmetric(
+                horizontal: YugmaSpacing.s4,
+                vertical: YugmaSpacing.s3,
+              ),
+              child: Row(
+                children: [
+                  Container(
+                    width: 44,
+                    height: 44,
+                    decoration: BoxDecoration(
+                      color: theme.shopPrimary.withValues(alpha: 0.08),
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      border: Border.all(
+                        color: theme.shopAccent.withValues(alpha: 0.28),
+                      ),
+                    ),
+                    child: Icon(
+                      icon,
+                      color: theme.shopPrimary,
+                      size: 24,
+                    ),
+                  ),
+                  const SizedBox(width: YugmaSpacing.s3),
+                  Expanded(
+                    child: Text(
+                      label,
+                      maxLines: 2,
+                      overflow: TextOverflow.ellipsis,
+                      style: theme.bodyDeva.copyWith(
+                        color: theme.shopTextPrimary,
+                        fontSize: YugmaTypeScale.bodyLarge,
+                        fontWeight: FontWeight.w700,
+                      ),
+                    ),
+                  ),
+                  if (badgeCount > 0)
+                    _CountBadge(count: badgeCount, theme: theme),
+                  Icon(
+                    Icons.chevron_right,
+                    color: theme.shopTextMuted,
+                  ),
+                ],
               ),
             ),
-            const Spacer(),
-            if (openCount > 0) _CountBadge(count: openCount, theme: theme),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
+          ),
         ),
       ),
     );
diff --git a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
index 01e914f..ac3cecc 100644
--- a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
@@ -9,7 +9,7 @@
 //   - Base price (₹), Negotiable floor (₹) — internal
 //   - In stock toggle, Stock count (optional)
 //   - Description in Devanagari (textarea)
-//   - Golden Hour photo button — placeholder for S4.5
+//   - Golden Hour photo button — saves first, then opens S4.5 capture
 //
 // Binding rules enforced:
 //   - ALL strings via AppStrings (no hardcoded Devanagari in render paths)
@@ -52,6 +52,7 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
   SkuCategory _category = SkuCategory.steelAlmirah;
   SkuMaterial _material = SkuMaterial.steel;
   bool _inStock = true;
+  bool _captureAfterSave = false;
 
   @override
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

 exited 1 in 574ms:
diff --git a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
index 9ab6e3a..58539d6 100644
--- a/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
+++ b/apps/shopkeeper_app/lib/features/curation/curation_screen.dart
@@ -35,6 +35,15 @@ String _occasionLabel(String key, AppStrings strings) => switch (key) {
       _ => key,
     };
 
+String _occasionTitleEnglish(String key) => switch (key) {
+      'shaadi' => 'For weddings',
+      'naya_ghar' => 'For new homes',
+      'beti_ka_ghar' => "For daughter's new home",
+      'replacement' => 'To replace the old one',
+      'budget' => 'Budget-friendly picks',
+      _ => key,
+    };
+
 /// Provider for all shortlists in the shop.
 final shortlistsProvider =
     StreamProvider.autoDispose<Map<String, List<String>>>((ref) {
@@ -49,9 +58,10 @@ final shortlistsProvider =
       .map((snap) {
     final result = <String, List<String>>{};
     for (final doc in snap.docs) {
-      final skuIds = List<String>.from(
-        doc.data()['skuIds'] as List? ?? <String>[],
-      );
+      final data = doc.data();
+      final rawSkuIds =
+          data['skuIdsInOrder'] as List? ?? data['skuIds'] as List?;
+      final skuIds = List<String>.from(rawSkuIds ?? <String>[]);
       result[doc.id] = skuIds;
     }
     return result;
@@ -127,6 +137,7 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
         bottom: TabBar(
@@ -176,26 +187,28 @@ class _CurationScreenState extends ConsumerState<CurationScreen>
           }).toList(),
         ),
       ),
-      body: shortlistsAsync.when(
-        loading: () => Center(
-          child: CircularProgressIndicator(color: YugmaColors.primary),
+      body: SafeArea(
+        child: shortlistsAsync.when(
+          loading: () => Center(
+            child: CircularProgressIndicator(color: YugmaColors.primary),
+          ),
+          error: (err, _) => Center(child: Text(err.toString())),
+          data: (shortlists) {
+            final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
+            return TabBarView(
+              controller: _tabController,
+              children: _occasionKeys.map((occasionTag) {
+                final skuIds = shortlists[occasionTag] ?? <String>[];
+                return _OccasionTab(
+                  occasionTag: occasionTag,
+                  skuIds: skuIds,
+                  allInventory: inventory,
+                  strings: strings,
+                );
+              }).toList(),
+            );
+          },
         ),
-        error: (err, _) => Center(child: Text(err.toString())),
-        data: (shortlists) {
-          final inventory = inventoryAsync.valueOrNull ?? <InventorySku>[];
-          return TabBarView(
-            controller: _tabController,
-            children: _occasionKeys.map((occasionTag) {
-              final skuIds = shortlists[occasionTag] ?? <String>[];
-              return _OccasionTab(
-                occasionTag: occasionTag,
-                skuIds: skuIds,
-                allInventory: inventory,
-                strings: strings,
-              );
-            }).toList(),
-          );
-        },
       ),
     );
   }
@@ -244,7 +257,7 @@ class _OccasionTab extends ConsumerWidget {
                     if (newIndex > oldIndex) newIndex--;
                     final item = updated.removeAt(oldIndex);
                     updated.insert(newIndex, item);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   itemBuilder: (ctx, i) {
                     final sku = allInventory
@@ -263,7 +276,7 @@ class _OccasionTab extends ConsumerWidget {
                       // AC #5: long-press or swipe to remove
                       onDismissed: (_) {
                         final updated = List<String>.from(skuIds)..removeAt(i);
-                        _saveOrder(ref, updated);
+                        _saveOrder(context, ref, updated);
                       },
                       child: Container(
                         margin: const EdgeInsets.only(bottom: YugmaSpacing.s1),
@@ -275,29 +288,61 @@ class _OccasionTab extends ConsumerWidget {
                         ),
                         child: Row(
                           children: [
-                            // AC #6: drag handle
-                            Icon(Icons.drag_handle,
-                                color: YugmaColors.textMuted, size: 20),
+                            _SkuPhoto(sku: sku),
                             const SizedBox(width: YugmaSpacing.s2),
                             Expanded(
-                              child: Text(
-                                sku?.nameDevanagari ?? skuIds[i],
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.devaBody,
-                                  fontSize: YugmaTypeScale.body,
-                                  color: YugmaColors.textPrimary,
-                                ),
+                              child: Column(
+                                crossAxisAlignment: CrossAxisAlignment.start,
+                                children: [
+                                  Text(
+                                    sku?.nameDevanagari ?? skuIds[i],
+                                    maxLines: 2,
+                                    overflow: TextOverflow.ellipsis,
+                                    style: TextStyle(
+                                      fontFamily: YugmaFonts.devaBody,
+                                      fontSize: YugmaTypeScale.body,
+                                      color: YugmaColors.textPrimary,
+                                      fontWeight: FontWeight.w600,
+                                    ),
+                                  ),
+                                  if (sku?.name.isNotEmpty == true &&
+                                      sku!.name != sku.nameDevanagari)
+                                    Padding(
+                                      padding: const EdgeInsets.only(top: 2),
+                                      child: Text(
+                                        sku.name,
+                                        maxLines: 1,
+                                        overflow: TextOverflow.ellipsis,
+                                        style: TextStyle(
+                                          fontFamily: YugmaFonts.enBody,
+                                          fontSize: YugmaTypeScale.caption,
+                                          color: YugmaColors.textMuted,
+                                        ),
+                                      ),
+                                    ),
+                                ],
                               ),
                             ),
+                            const SizedBox(width: YugmaSpacing.s2),
                             if (sku != null)
-                              Text(
-                                '₹${sku.basePrice}',
-                                style: TextStyle(
-                                  fontFamily: YugmaFonts.mono,
-                                  fontSize: YugmaTypeScale.caption,
-                                  color: YugmaColors.textSecondary,
+                              SizedBox(
+                                width: 76,
+                                child: Text(
+                                  '₹${formatInr(sku.basePrice)}',
+                                  maxLines: 1,
+                                  overflow: TextOverflow.ellipsis,
+                                  textAlign: TextAlign.end,
+                                  style: TextStyle(
+                                    fontFamily: YugmaFonts.mono,
+                                    fontSize: YugmaTypeScale.caption,
+                                    color: YugmaColors.textSecondary,
+                                  ),
                                 ),
                               ),
+                            const SizedBox(width: YugmaSpacing.s1),
+                            // AC #6: drag handle
+                            Icon(Icons.drag_handle,
+                                color: YugmaColors.textMuted, size: 20),
                           ],
                         ),
                       ),
@@ -308,7 +353,7 @@ class _OccasionTab extends ConsumerWidget {
         // AC #4: "Add from inventory" horizontal scroll
         if (available.isNotEmpty)
           Container(
-            height: 80,
+            height: 138,
             decoration: BoxDecoration(
               color: YugmaColors.surface,
               border: Border(
@@ -326,38 +371,47 @@ class _OccasionTab extends ConsumerWidget {
                 return InkWell(
                   onTap: () {
                     final updated = List<String>.from(skuIds)..add(sku.skuId);
-                    _saveOrder(ref, updated);
+                    _saveOrder(context, ref, updated);
                   },
                   borderRadius: BorderRadius.circular(YugmaRadius.md),
-                  child: Container(
-                    padding: const EdgeInsets.all(YugmaSpacing.s2),
-                    decoration: BoxDecoration(
-                      border: Border.all(color: YugmaColors.divider),
-                      borderRadius: BorderRadius.circular(YugmaRadius.md),
-                    ),
-                    child: Column(
-                      mainAxisAlignment: MainAxisAlignment.center,
-                      children: [
-                        Text(
-                          sku.nameDevanagari,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: YugmaTypeScale.caption,
-                            color: YugmaColors.textPrimary,
+                  child: SizedBox(
+                    width: 132,
+                    child: Container(
+                      padding: const EdgeInsets.all(YugmaSpacing.s2),
+                      decoration: BoxDecoration(
+                        border: Border.all(color: YugmaColors.divider),
+                        borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      ),
+                      child: Column(
+                        mainAxisAlignment: MainAxisAlignment.center,
+                        crossAxisAlignment: CrossAxisAlignment.stretch,
+                        children: [
+                          Center(child: _SkuPhoto(sku: sku)),
+                          const SizedBox(height: YugmaSpacing.s1),
+                          Text(
+                            sku.nameDevanagari,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: YugmaTypeScale.caption,
+                              color: YugmaColors.textPrimary,
+                              fontWeight: FontWeight.w600,
+                            ),
+                            maxLines: 1,
+                            overflow: TextOverflow.ellipsis,
                           ),
-                          maxLines: 1,
-                          overflow: TextOverflow.ellipsis,
-                        ),
-                        Text(
-                          strings.curationAddButton,
-                          style: TextStyle(
-                            fontFamily: YugmaFonts.devaBody,
-                            fontSize: 10,
-                            color: YugmaColors.primary,
-                            fontWeight: FontWeight.w600,
+                          Text(
+                            strings.curationAddButton,
+                            textAlign: TextAlign.center,
+                            style: TextStyle(
+                              fontFamily: YugmaFonts.devaBody,
+                              fontSize: 10,
+                              color: YugmaColors.primary,
+                              fontWeight: FontWeight.w600,
+                            ),
                           ),
-                        ),
-                      ],
+                        ],
+                      ),
                     ),
                   ),
                 );
@@ -369,17 +423,101 @@ class _OccasionTab extends ConsumerWidget {
   }
 
   /// AC #7: auto-save on every change.
-  void _saveOrder(WidgetRef ref, List<String> updatedSkuIds) {
+  Future<void> _saveOrder(
+    BuildContext context,
+    WidgetRef ref,
+    List<String> updatedSkuIds,
+  ) async {
     final shopId = ref.read(shopIdProviderProvider).shopId;
-    FirebaseFirestore.instance
+    final docRef = FirebaseFirestore.instance
         .collection('shops')
         .doc(shopId)
         .collection('curatedShortlists')
-        .doc(occasionTag)
-        .set(<String, dynamic>{
-      'occasionTag': occasionTag,
-      'skuIds': updatedSkuIds,
-      'updatedAt': FieldValue.serverTimestamp(),
-    }, SetOptions(merge: true));
+        .doc(occasionTag);
+
+    try {
+      final existing = await docRef.get();
+      final payload = <String, dynamic>{
+        'shortlistId': occasionTag,
+        'shopId': shopId,
+        'occasionTag': occasionTag,
+        'occasion': occasionTag,
+        'titleDevanagari': _occasionLabel(occasionTag, strings),
+        'titleEnglish': _occasionTitleEnglish(occasionTag),
+        'skuIdsInOrder': updatedSkuIds,
+        'isActive': true,
+        'updatedAt': FieldValue.serverTimestamp(),
+      };
+      // Set createdAt when the doc is new OR when it already exists but was
+      // created before createdAt was added to the schema (legacy shortlist).
+      // Without this backfill, legacy docs activated here are returned by the
+      // customer shortlist query and fail CuratedShortlist.fromJson because
+      // createdAt is required. merge: true means existing createdAt is not
+      // overwritten if already present.
+      if (!existing.exists || existing.data()?['createdAt'] == null) {
+        payload['createdAt'] = FieldValue.serverTimestamp();
+      }
+
+      await docRef.set(payload, SetOptions(merge: true));
+    } catch (e) {
+      if (context.mounted) {
+        ScaffoldMessenger.of(context).showSnackBar(
+          SnackBar(content: Text(e.toString())),
+        );
+      }
+    }
+  }
+}
+
+class _SkuPhoto extends StatelessWidget {
+  const _SkuPhoto({required this.sku});
+
+  final InventorySku? sku;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl = sku != null && sku!.fallbackPhotoUrls.isNotEmpty
+        ? sku!.fallbackPhotoUrls.first
+        : null;
+
+    return ClipRRect(
+      borderRadius: BorderRadius.circular(YugmaRadius.sm),
+      child: Container(
+        width: 48,
+        height: 58,
+        decoration: BoxDecoration(
+          color: YugmaColors.background,
+          border: Border.all(color: YugmaColors.divider),
+        ),
+        child: imageUrl == null
+            ? Icon(
+                Icons.inventory_2_outlined,
+                color: YugmaColors.textMuted,
+                size: 22,
+              )
+            : Image.network(
+                imageUrl,
+                fit: BoxFit.cover,
+                errorBuilder: (_, __, ___) => Icon(
+                  Icons.inventory_2_outlined,
+                  color: YugmaColors.textMuted,
+                  size: 22,
+                ),
+                loadingBuilder: (context, child, loadingProgress) {
+                  if (loadingProgress == null) return child;
+                  return Center(
+                    child: SizedBox(
+                      width: 16,
+                      height: 16,
+                      child: CircularProgressIndicator(
+                        strokeWidth: 2,
+                        color: YugmaColors.primary,
+                      ),
+                    ),
+                  );
+                },
+              ),
+      ),
+    );
   }
 }
diff --git a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
index 5d0b4af..77c5f6c 100644
--- a/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
+++ b/apps/shopkeeper_app/lib/features/dashboard/home_dashboard.dart
@@ -19,6 +19,7 @@ import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:go_router/go_router.dart';
 import 'package:lib_core/lib_core.dart';
 
+import '../../providers.dart';
 import '../auth/auth_controller.dart';
 import '../auth/role_gate.dart';
 import '../presence/presence_toggle_screen.dart';
@@ -82,6 +83,13 @@ class HomeDashboard extends ConsumerWidget {
     final strings = const AppStringsHi();
     final operator = authState.value?.operator;
 
+    // Eagerly start the kill-switch listener as soon as the home screen renders.
+    // Without this, killSwitchListenerProvider is lazily constructed on the
+    // first sendText/sendVoiceNote call — that first write can bypass a live
+    // kill-switch because the initial Firestore snapshot hasn't arrived yet.
+    // Watching here ensures the listener is active before any chat interaction.
+    ref.watch(killSwitchListenerProvider);
+
     return Scaffold(
       backgroundColor: theme.shopBackground,
       appBar: AppBar(
@@ -204,45 +212,11 @@ class _InventorySection extends StatelessWidget {
     final theme = context.yugmaTheme;
     final strings = const AppStringsHi();
 
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.inventory_2_outlined,
+      label: strings.inventoryTitle,
       onTap: () => context.push('/inventory'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.inventory_2_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.inventoryTitle,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -259,47 +233,12 @@ class _OrdersSection extends ConsumerWidget {
     final pendingCount =
         ref.watch(_pendingOrdersCountProvider).valueOrNull ?? 0;
 
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.receipt_long_outlined,
+      label: strings.ordersTitle,
       onTap: () => context.push('/orders'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.receipt_long_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.ordersTitle,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            if (pendingCount > 0)
-              _CountBadge(count: pendingCount, theme: theme),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
-        ),
-      ),
+      badgeCount: pendingCount,
+      theme: theme,
     );
   }
 }
@@ -312,38 +251,11 @@ class _CurationSection extends StatelessWidget {
   Widget build(BuildContext context) {
     final strings = const AppStringsHi();
     final theme = context.yugmaTheme;
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.star_outline,
+      label: strings.homeSectionMyPicks,
       onTap: () => context.push('/curation'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(Icons.star_outline, color: theme.shopPrimary, size: 24),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionMyPicks,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(Icons.chevron_right, color: theme.shopTextMuted),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -356,38 +268,11 @@ class _SettingsSection extends StatelessWidget {
   Widget build(BuildContext context) {
     final strings = const AppStringsHi();
     final theme = context.yugmaTheme;
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.settings_outlined,
+      label: strings.homeSectionSettings,
       onTap: () => context.push('/settings'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(Icons.settings_outlined, color: theme.shopPrimary, size: 24),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionSettings,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(Icons.chevron_right, color: theme.shopTextMuted),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -400,47 +285,11 @@ class _DashboardSection extends StatelessWidget {
   Widget build(BuildContext context) {
     final strings = const AppStringsHi();
     final theme = context.yugmaTheme;
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.bar_chart_outlined,
+      label: strings.homeSectionDashboard,
       onTap: () => context.push('/dashboard'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
-          borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
-          ),
-          boxShadow: YugmaShadows.card,
-        ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.bar_chart_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionDashboard,
-              style: TextStyle(
-                fontFamily: theme.fontFamilyDevanagariBody,
-                fontSize: YugmaTypeScale.body,
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
-              ),
-            ),
-            const Spacer(),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
-        ),
-      ),
+      theme: theme,
     );
   }
 }
@@ -456,44 +305,99 @@ class _UdhaarSection extends ConsumerWidget {
     final theme = context.yugmaTheme;
     final openCount = ref.watch(_openUdhaarCountProvider).valueOrNull ?? 0;
 
-    return GestureDetector(
+    return _DashboardActionTile(
+      icon: Icons.account_balance_wallet_outlined,
+      label: strings.homeSectionUdhaar,
       onTap: () => context.push('/udhaar'),
-      child: Container(
-        margin: const EdgeInsets.symmetric(
-          horizontal: YugmaSpacing.s4,
-          vertical: YugmaSpacing.s2,
-        ),
-        padding: const EdgeInsets.all(YugmaSpacing.s5),
-        decoration: BoxDecoration(
-          color: theme.shopSurface,
+      badgeCount: openCount,
+      theme: theme,
+    );
+  }
+}
+
+class _DashboardActionTile extends StatelessWidget {
+  const _DashboardActionTile({
+    required this.icon,
+    required this.label,
+    required this.onTap,
+    required this.theme,
+    this.badgeCount = 0,
+  });
+
+  final IconData icon;
+  final String label;
+  final VoidCallback onTap;
+  final YugmaThemeExtension theme;
+  final int badgeCount;
+
+  @override
+  Widget build(BuildContext context) {
+    return Padding(
+      padding: const EdgeInsets.symmetric(
+        horizontal: YugmaSpacing.s4,
+        vertical: YugmaSpacing.s2,
+      ),
+      child: Material(
+        color: theme.shopSurface,
+        elevation: 1,
+        shadowColor: theme.shopPrimaryDeep.withValues(alpha: 0.18),
+        shape: RoundedRectangleBorder(
           borderRadius: BorderRadius.circular(YugmaRadius.lg),
-          border: Border.all(
-            color: theme.shopPrimary.withValues(alpha: 0.2),
+          side: BorderSide(
+            color: theme.shopPrimary.withValues(alpha: 0.16),
           ),
-          boxShadow: YugmaShadows.card,
         ),
-        child: Row(
-          children: [
-            Icon(
-              Icons.account_balance_wallet_outlined,
-              color: theme.shopPrimary,
-              size: 24,
-            ),
-            const SizedBox(width: YugmaSpacing.s3),
-            Text(
-              strings.homeSectionUdhaar,
-              style: theme.bodyDeva.copyWith(
-                color: theme.shopTextPrimary,
-                fontWeight: FontWeight.w600,
+        clipBehavior: Clip.antiAlias,
+        child: InkWell(
+          onTap: onTap,
+          child: ConstrainedBox(
+            constraints: const BoxConstraints(minHeight: 72),
+            child: Padding(
+              padding: const EdgeInsets.symmetric(
+                horizontal: YugmaSpacing.s4,
+                vertical: YugmaSpacing.s3,
+              ),
+              child: Row(
+                children: [
+                  Container(
+                    width: 44,
+                    height: 44,
+                    decoration: BoxDecoration(
+                      color: theme.shopPrimary.withValues(alpha: 0.08),
+                      borderRadius: BorderRadius.circular(YugmaRadius.md),
+                      border: Border.all(
+                        color: theme.shopAccent.withValues(alpha: 0.28),
+                      ),
+                    ),
+                    child: Icon(
+                      icon,
+                      color: theme.shopPrimary,
+                      size: 24,
+                    ),
+                  ),
+                  const SizedBox(width: YugmaSpacing.s3),
+                  Expanded(
+                    child: Text(
+                      label,
+                      maxLines: 2,
+                      overflow: TextOverflow.ellipsis,
+                      style: theme.bodyDeva.copyWith(
+                        color: theme.shopTextPrimary,
+                        fontSize: YugmaTypeScale.bodyLarge,
+                        fontWeight: FontWeight.w700,
+                      ),
+                    ),
+                  ),
+                  if (badgeCount > 0)
+                    _CountBadge(count: badgeCount, theme: theme),
+                  Icon(
+                    Icons.chevron_right,
+                    color: theme.shopTextMuted,
+                  ),
+                ],
               ),
             ),
-            const Spacer(),
-            if (openCount > 0) _CountBadge(count: openCount, theme: theme),
-            Icon(
-              Icons.chevron_right,
-              color: theme.shopTextMuted,
-            ),
-          ],
+          ),
         ),
       ),
     );
diff --git a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
index 01e914f..ac3cecc 100644
--- a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
@@ -9,7 +9,7 @@
 //   - Base price (₹), Negotiable floor (₹) — internal
 //   - In stock toggle, Stock count (optional)
 //   - Description in Devanagari (textarea)
-//   - Golden Hour photo button — placeholder for S4.5
+//   - Golden Hour photo button — saves first, then opens S4.5 capture
 //
 // Binding rules enforced:
 //   - ALL strings via AppStrings (no hardcoded Devanagari in render paths)
@@ -52,6 +52,7 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
   SkuCategory _category = SkuCategory.steelAlmirah;
   SkuMaterial _material = SkuMaterial.steel;
   bool _inStock = true;
+  bool _captureAfterSave = false;
 
   @override
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart | Select-Object -Skip 780 -First 700' in C:\Alok\Business Projects\Almira-Project
 succeeded in 514ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart | Select-Object -First 500' in C:\Alok\Business Projects\Almira-Project
 succeeded in 510ms:
diff --git a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
index 01e914f..ac3cecc 100644
--- a/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart
@@ -9,7 +9,7 @@
 //   - Base price (₹), Negotiable floor (₹) — internal
 //   - In stock toggle, Stock count (optional)
 //   - Description in Devanagari (textarea)
-//   - Golden Hour photo button — placeholder for S4.5
+//   - Golden Hour photo button — saves first, then opens S4.5 capture
 //
 // Binding rules enforced:
 //   - ALL strings via AppStrings (no hardcoded Devanagari in render paths)
@@ -52,6 +52,7 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
   SkuCategory _category = SkuCategory.steelAlmirah;
   SkuMaterial _material = SkuMaterial.steel;
   bool _inStock = true;
+  bool _captureAfterSave = false;
 
   @override
   void dispose() {
@@ -75,6 +76,7 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
     // Listen for save success.
     ref.listen<CreateSkuState>(createSkuControllerProvider, (prev, next) {
       if (next.status == CreateSkuStatus.saved) {
+        final savedSkuId = next.savedSkuId;
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(
@@ -87,9 +89,24 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
             backgroundColor: YugmaColors.success,
           ),
         );
-        context.pop();
+        if (_captureAfterSave && savedSkuId != null && savedSkuId.isNotEmpty) {
+          _captureAfterSave = false;
+          Navigator.of(context).pushReplacement(
+            MaterialPageRoute<void>(
+              builder: (_) => GoldenHourCaptureScreen(
+                skuId: savedSkuId,
+                skuName: _nameDevanagariController.text.trim().isNotEmpty
+                    ? _nameDevanagariController.text.trim()
+                    : 'New SKU',
+              ),
+            ),
+          );
+        } else {
+          context.pop();
+        }
       } else if (next.status == CreateSkuStatus.error &&
           next.errorMessage != null) {
+        _captureAfterSave = false;
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(
@@ -291,35 +308,10 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
               ),
               const SizedBox(height: YugmaSpacing.s4),
 
-              // ── Golden Hour photo placeholder (S4.5) ──
-              // SK004 fix: defer Golden Hour capture until SKU is saved
-              // and has a real skuId. Show guidance to save first.
+              // ── Golden Hour photo capture (S4.5) ──
               OutlinedButton.icon(
-                onPressed: () {
-                  final savedSkuId = controllerState.savedSkuId;
-                  if (savedSkuId == null || savedSkuId.isEmpty) {
-                    ScaffoldMessenger.of(context).showSnackBar(
-                      SnackBar(
-                        content: Text(
-                          strings.skuSaveBeforePhoto,
-                          style: TextStyle(fontFamily: YugmaFonts.devaBody),
-                        ),
-                      ),
-                    );
-                    return;
-                  }
-                  Navigator.of(context).push(
-                    MaterialPageRoute<void>(
-                      builder: (_) => GoldenHourCaptureScreen(
-                        skuId: savedSkuId,
-                        skuName:
-                            _nameDevanagariController.text.trim().isNotEmpty
-                                ? _nameDevanagariController.text.trim()
-                                : 'New SKU',
-                      ),
-                    ),
-                  );
-                },
+                onPressed:
+                    isSaving ? null : () => _onSave(captureAfterSave: true),
                 icon: Icon(
                   Icons.camera_alt_outlined,
                   color: YugmaColors.accent,
@@ -354,7 +346,7 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
                 width: double.infinity,
                 height: YugmaTapTargets.minDefault,
                 child: ElevatedButton(
-                  onPressed: isSaving ? null : _onSave,
+                  onPressed: isSaving ? null : () => _onSave(),
                   style: ElevatedButton.styleFrom(
                     backgroundColor: YugmaColors.primary,
                     foregroundColor: YugmaColors.textOnPrimary,
@@ -399,9 +391,10 @@ class _CreateSkuScreenState extends ConsumerState<CreateSkuScreen> {
     return null;
   }
 
-  void _onSave() {
+  void _onSave({bool captureAfterSave = false}) {
     if (!_formKey.currentState!.validate()) return;
 
+    _captureAfterSave = captureAfterSave;
     ref.read(createSkuControllerProvider.notifier).save(
           nameDevanagari: _nameDevanagariController.text.trim(),
           nameEnglish: _nameEnglishController.text.trim(),
diff --git a/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart b/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
index 9a275b3..b19a2a5 100644
--- a/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/edit_sku_screen.dart
@@ -68,7 +68,7 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
     _loaded = true;
     _basePriceController.text = sku.basePrice.toString();
     _floorPriceController.text = sku.negotiableDownTo.toString();
-    _stockCountController.text = (sku.stockCount ?? 0).toString();
+    _stockCountController.text = sku.stockCount?.toString() ?? '';
     _descriptionController.text = sku.description;
     _inStock = sku.inStock;
   }
@@ -87,28 +87,31 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: _skuStream,
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
-          final raw = snapshot.data!.data()!;
-          final sku = InventorySku.fromJson(<String, dynamic>{
-            ...raw,
-            'skuId': widget.skuId,
-            'createdAt': _normalizeTimestamp(raw['createdAt']),
-            'updatedAt': _normalizeTimestamp(raw['updatedAt']),
-          });
-          _populateFromSku(sku);
-
-          return _buildForm(context, sku, strings);
-        },
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: _skuStream,
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
+            final raw = snapshot.data!.data()!;
+            final sku = InventorySku.fromJson(<String, dynamic>{
+              ...raw,
+              'skuId': widget.skuId,
+              'createdAt': _normalizeTimestamp(raw['createdAt']),
+              'updatedAt': _normalizeTimestamp(raw['updatedAt']),
+            });
+            _populateFromSku(sku);
+
+            return _buildForm(context, sku, strings);
+          },
+        ),
       ),
     );
   }
@@ -132,12 +135,23 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
           const SizedBox(height: YugmaSpacing.s1),
           Text(
             sku.name,
+            maxLines: 2,
+            overflow: TextOverflow.ellipsis,
             style: TextStyle(
               fontFamily: YugmaFonts.enBody,
               fontSize: YugmaTypeScale.caption,
               color: YugmaColors.textSecondary,
             ),
           ),
+          const SizedBox(height: YugmaSpacing.s4),
+
+          _SkuPhotoPanel(
+            sku: sku,
+            onCapture: () => context.push(
+              '/golden-hour/${sku.skuId}?name=${Uri.encodeComponent(sku.nameDevanagari)}',
+            ),
+            strings: strings,
+          ),
           const SizedBox(height: YugmaSpacing.s6),
 
           // Base price
@@ -476,6 +490,73 @@ class _EditSkuScreenState extends ConsumerState<EditSkuScreen> {
   }
 }
 
+/// Product image preview so the operator can verify the exact SKU being edited.
+class _SkuPhotoPanel extends StatelessWidget {
+  const _SkuPhotoPanel({
+    required this.sku,
+    required this.onCapture,
+    required this.strings,
+  });
+
+  final InventorySku sku;
+  final VoidCallback onCapture;
+  final AppStrings strings;
+
+  @override
+  Widget build(BuildContext context) {
+    final imageUrl =
+        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
+
+    return Column(
+      crossAxisAlignment: CrossAxisAlignment.stretch,
+      children: [
+        ClipRRect(
+          borderRadius: BorderRadius.circular(YugmaRadius.md),
+          child: Container(
+            height: 220,
+            color: YugmaColors.surface,
+            child: imageUrl == null
+                ? Icon(
+                    sku.hasGoldenHourPhoto
+                        ? Icons.photo_camera_outlined
+                        : Icons.inventory_2_outlined,
+                    color: YugmaColors.textMuted,
+                    size: 48,
+                  )
+                : Image.network(
+                    imageUrl,
+                    fit: BoxFit.cover,
+                    errorBuilder: (_, __, ___) => Icon(
+                      Icons.inventory_2_outlined,
+                      color: YugmaColors.textMuted,
+                      size: 48,
+                    ),
+                  ),
+          ),
+        ),
+        const SizedBox(height: YugmaSpacing.s2),
+        OutlinedButton.icon(
+          onPressed: onCapture,
+          icon: const Icon(Icons.camera_alt_outlined),
+          label: Text(strings.skuGoldenHourPhotoButton),
+          style: OutlinedButton.styleFrom(
+            foregroundColor: YugmaColors.accent,
+            side: BorderSide(color: YugmaColors.accent),
+            textStyle: TextStyle(
+              fontFamily: YugmaFonts.devaBody,
+              fontSize: YugmaTypeScale.body,
+              fontWeight: FontWeight.w600,
+            ),
+            shape: RoundedRectangleBorder(
+              borderRadius: BorderRadius.circular(YugmaRadius.md),
+            ),
+          ),
+        ),
+      ],
+    );
+  }
+}
+
 /// Small stock +/- button.
 class _StockButton extends StatelessWidget {
   const _StockButton({required this.icon, required this.onTap});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class CreateSkuState\\|savedSkuId\\|CreateSkuController\" apps/shopkeeper_app/lib/features/inventory" in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:2:// CreateSkuController — Riverpod controller for S4.3 inventory SKU creation.
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:36:class CreateSkuState {
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:40:    this.savedSkuId,
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:45:  final String? savedSkuId;
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:50:    String? savedSkuId,
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:55:      savedSkuId: savedSkuId ?? this.savedSkuId,
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:62:    AutoDisposeNotifierProvider<CreateSkuController, CreateSkuState>(
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:63:  CreateSkuController.new,
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:67:class CreateSkuController extends AutoDisposeNotifier<CreateSkuState> {
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:68:  static final Logger _log = Logger('CreateSkuController');
apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart:132:        savedSkuId: skuId,
apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart:79:        final savedSkuId = next.savedSkuId;
apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart:92:        if (_captureAfterSave && savedSkuId != null && savedSkuId.isNotEmpty) {
apps/shopkeeper_app/lib/features/inventory/create_sku_screen.dart:97:                skuId: savedSkuId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/inventory/create_sku_controller.dart | Select-Object -First 170 | ForEach-Object {"{0,4}: {1}" -f ($global:csc=$global:csc+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 679ms:
   1: // =============================================================================
   2: // CreateSkuController â€” Riverpod controller for S4.3 inventory SKU creation.
   3: //
   4: // Manages form state + Firestore write via InventorySkuRepo.upsert().
   5: // On save: creates doc at shops/{shopId}/inventory/{skuId}.
   6: //
   7: // Edge cases handled:
   8: //   - Duplicate name: warning shown, save allowed (AC edge case #3)
   9: //   - Photo capture deferred: SKU created with empty photo lists (AC edge case #2)
  10: //   - Validation: name required, price > 0, floor < base, dimensions > 0
  11: // =============================================================================
  12: 
  13: import 'dart:async';
  14: 
  15: import 'package:cloud_firestore/cloud_firestore.dart';
  16: import 'package:flutter_riverpod/flutter_riverpod.dart';
  17: import 'package:lib_core/lib_core.dart';
  18: import 'package:logging/logging.dart';
  19: 
  20: /// Possible states for the SKU creation flow.
  21: enum CreateSkuStatus {
  22:   /// Form is idle and editable.
  23:   idle,
  24: 
  25:   /// Save in progress.
  26:   saving,
  27: 
  28:   /// Save succeeded.
  29:   saved,
  30: 
  31:   /// Save failed.
  32:   error,
  33: }
  34: 
  35: /// State for the create-SKU controller.
  36: class CreateSkuState {
  37:   const CreateSkuState({
  38:     this.status = CreateSkuStatus.idle,
  39:     this.errorMessage,
  40:     this.savedSkuId,
  41:   });
  42: 
  43:   final CreateSkuStatus status;
  44:   final String? errorMessage;
  45:   final String? savedSkuId;
  46: 
  47:   CreateSkuState copyWith({
  48:     CreateSkuStatus? status,
  49:     String? errorMessage,
  50:     String? savedSkuId,
  51:   }) {
  52:     return CreateSkuState(
  53:       status: status ?? this.status,
  54:       errorMessage: errorMessage ?? this.errorMessage,
  55:       savedSkuId: savedSkuId ?? this.savedSkuId,
  56:     );
  57:   }
  58: }
  59: 
  60: /// Provider for the create-SKU controller.
  61: final createSkuControllerProvider =
  62:     AutoDisposeNotifierProvider<CreateSkuController, CreateSkuState>(
  63:   CreateSkuController.new,
  64: );
  65: 
  66: /// Controller for the SKU creation form. Handles validation + Firestore write.
  67: class CreateSkuController extends AutoDisposeNotifier<CreateSkuState> {
  68:   static final Logger _log = Logger('CreateSkuController');
  69: 
  70:   @override
  71:   CreateSkuState build() => const CreateSkuState();
  72: 
  73:   /// Save the SKU to Firestore. Returns true on success.
  74:   Future<bool> save({
  75:     required String nameDevanagari,
  76:     required String nameEnglish,
  77:     required SkuCategory category,
  78:     required SkuMaterial material,
  79:     required int heightCm,
  80:     required int widthCm,
  81:     required int depthCm,
  82:     required int basePrice,
  83:     required int negotiableDownTo,
  84:     required bool inStock,
  85:     int? stockCount,
  86:     required String description,
  87:   }) async {
  88:     state = state.copyWith(status: CreateSkuStatus.saving);
  89: 
  90:     try {
  91:       final shopIdProvider = ref.read(shopIdProviderProvider);
  92:       final firestore = FirebaseFirestore.instance;
  93:       final repo = InventorySkuRepo(
  94:         firestore: firestore,
  95:         shopIdProvider: shopIdProvider,
  96:       );
  97: 
  98:       // Generate a new document ID.
  99:       final skuId = firestore
 100:           .collection('shops')
 101:           .doc(shopIdProvider.shopId)
 102:           .collection('inventory')
 103:           .doc()
 104:           .id;
 105: 
 106:       final sku = InventorySku(
 107:         skuId: skuId,
 108:         shopId: shopIdProvider.shopId,
 109:         name: nameEnglish.isNotEmpty ? nameEnglish : nameDevanagari,
 110:         nameDevanagari: nameDevanagari,
 111:         description: description,
 112:         category: category,
 113:         material: material,
 114:         dimensions: SkuDimensions(
 115:           heightCm: heightCm,
 116:           widthCm: widthCm,
 117:           depthCm: depthCm,
 118:         ),
 119:         basePrice: basePrice,
 120:         negotiableDownTo: negotiableDownTo,
 121:         inStock: inStock,
 122:         stockCount: stockCount,
 123:         createdAt: DateTime.now(),
 124:         isActive: true,
 125:       );
 126: 
 127:       await repo.upsert(sku);
 128:       _log.info('SKU created: skuId=$skuId name=$nameDevanagari');
 129: 
 130:       state = CreateSkuState(
 131:         status: CreateSkuStatus.saved,
 132:         savedSkuId: skuId,
 133:       );
 134:       return true;
 135:     } on InventorySkuRepoException catch (e) {
 136:       _log.warning('SKU creation failed: ${e.code} ${e.message}');
 137:       state = CreateSkuState(
 138:         status: CreateSkuStatus.error,
 139:         errorMessage: e.message,
 140:       );
 141:       return false;
 142:     } on FirebaseException catch (e) {
 143:       _log.warning('SKU creation failed: ${e.code} ${e.message}');
 144:       state = CreateSkuState(
 145:         status: CreateSkuStatus.error,
 146:         errorMessage: e.message ?? e.code,
 147:       );
 148:       return false;
 149:     }
 150:   }
 151: 
 152:   /// Reset the controller to idle state (e.g., after showing success).
 153:   void reset() {
 154:     state = const CreateSkuState();
 155:   }
 156: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart | Select-Object -First 700' in C:\Alok\Business Projects\Almira-Project
 succeeded in 583ms:
diff --git a/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart b/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
index e9cc5b1..f2bf2a6 100644
--- a/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
+++ b/apps/shopkeeper_app/lib/features/inventory/inventory_list_screen.dart
@@ -53,6 +53,12 @@ Object? _normalizeTimestamp(Object? value) {
   return value;
 }
 
+YugmaThemeExtension _inventoryTheme(BuildContext context) =>
+    Theme.of(context).extension<YugmaThemeExtension>() ??
+    YugmaThemeExtension.fromTokens(
+      ShopThemeTokens.sunilTradingCompanyDefault(),
+    );
+
 /// The inventory list screen — shows all active SKUs with a + FAB.
 class InventoryListScreen extends ConsumerStatefulWidget {
   const InventoryListScreen({super.key});
@@ -77,25 +83,27 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
   @override
   Widget build(BuildContext context) {
     final strings = const AppStringsHi();
+    final theme = _inventoryTheme(context);
     final inventoryAsync = ref.watch(inventoryListProvider);
 
     return Scaffold(
-      backgroundColor: YugmaColors.background,
+      backgroundColor: theme.shopBackground,
       appBar: AppBar(
-        backgroundColor: YugmaColors.primary,
-        foregroundColor: YugmaColors.textOnPrimary,
+        backgroundColor: theme.shopPrimary,
+        foregroundColor: theme.shopTextOnPrimary,
+        elevation: 0,
         title: Text(
           strings.inventoryTitle,
-          style: TextStyle(
-            fontFamily: YugmaFonts.devaDisplay,
+          style: theme.h2Deva.copyWith(
             fontSize: YugmaTypeScale.h3,
+            color: theme.shopTextOnPrimary,
           ),
         ),
       ),
       floatingActionButton: FloatingActionButton(
         onPressed: () => context.push('/inventory/create'),
-        backgroundColor: YugmaColors.primary,
-        foregroundColor: YugmaColors.textOnPrimary,
+        backgroundColor: theme.shopCommit,
+        foregroundColor: theme.shopTextOnPrimary,
         tooltip: strings.createSkuButton,
         child: const Icon(Icons.add),
       ),
@@ -126,15 +134,14 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
                     Icon(
                       Icons.inventory_2_outlined,
                       size: 64,
-                      color: YugmaColors.textMuted,
+                      color: theme.shopTextMuted,
                     ),
                     const SizedBox(height: YugmaSpacing.s4),
                     Text(
                       strings.inventoryEmpty,
-                      style: TextStyle(
-                        fontFamily: YugmaFonts.devaBody,
+                      style: theme.bodyDeva.copyWith(
                         fontSize: YugmaTypeScale.body,
-                        color: YugmaColors.textMuted,
+                        color: theme.shopTextMuted,
                         height: YugmaLineHeights.normal,
                       ),
                       textAlign: TextAlign.center,
@@ -149,6 +156,17 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
 
           return Column(
             children: [
+              _InventorySummary(
+                totalCount: skus.length,
+                inStockCount: skus.where((sku) => sku.inStock).length,
+                photoCount: skus
+                    .where((sku) =>
+                        sku.hasGoldenHourPhoto ||
+                        sku.fallbackPhotoUrls.isNotEmpty)
+                    .length,
+                strings: strings,
+                theme: theme,
+              ),
               // Search field
               Padding(
                 padding: const EdgeInsets.fromLTRB(
@@ -159,47 +177,45 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
                 ),
                 child: TextField(
                   onChanged: (v) => setState(() => _searchQuery = v),
-                  style: TextStyle(
-                    fontFamily: YugmaFonts.devaBody,
+                  style: theme.bodyDeva.copyWith(
                     fontSize: YugmaTypeScale.body,
-                    color: YugmaColors.textPrimary,
+                    color: theme.shopTextPrimary,
                   ),
                   decoration: InputDecoration(
                     hintText: 'खोजें...',
-                    hintStyle: TextStyle(
-                      fontFamily: YugmaFonts.devaBody,
+                    hintStyle: theme.bodyDeva.copyWith(
                       fontSize: YugmaTypeScale.body,
-                      color: YugmaColors.textMuted,
+                      color: theme.shopTextMuted,
                     ),
                     prefixIcon: Icon(
                       Icons.search,
-                      color: YugmaColors.textMuted,
+                      color: theme.shopTextMuted,
                     ),
                     filled: true,
-                    fillColor: YugmaColors.surface,
+                    fillColor: theme.shopSurface,
                     contentPadding: const EdgeInsets.symmetric(
                       horizontal: YugmaSpacing.s4,
                       vertical: YugmaSpacing.s2,
                     ),
                     border: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(YugmaRadius.md),
-                      borderSide: BorderSide(color: YugmaColors.divider),
+                      borderSide: BorderSide(color: theme.shopDivider),
                     ),
                     enabledBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(YugmaRadius.md),
-                      borderSide: BorderSide(color: YugmaColors.divider),
+                      borderSide: BorderSide(color: theme.shopDivider),
                     ),
                     focusedBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(YugmaRadius.md),
-                      borderSide: BorderSide(color: YugmaColors.primary),
+                      borderSide: BorderSide(color: theme.shopPrimary),
                     ),
                   ),
                 ),
               ),
               Expanded(
                 child: RefreshIndicator(
-                  color: YugmaColors.accent,
-                  backgroundColor: YugmaColors.surface,
+                  color: theme.shopAccent,
+                  backgroundColor: theme.shopSurface,
                   onRefresh: () async {
                     ref.invalidate(inventoryListProvider);
                     await Future<void>.delayed(
@@ -211,12 +227,8 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
                       bottom: YugmaSpacing.s16, // space for FAB
                     ),
                     itemCount: filtered.length,
-                    separatorBuilder: (_, __) => Divider(
-                      height: 1,
-                      color: YugmaColors.divider,
-                      indent: YugmaSpacing.s4,
-                      endIndent: YugmaSpacing.s4,
-                    ),
+                    separatorBuilder: (_, __) =>
+                        const SizedBox(height: YugmaSpacing.s2),
                     itemBuilder: (context, index) {
                       final sku = filtered[index];
                       return GestureDetector(
@@ -235,6 +247,182 @@ class _InventoryListScreenState extends ConsumerState<InventoryListScreen> {
   }
 }
 
+class _InventorySummary extends StatelessWidget {
+  const _InventorySummary({
+    required this.totalCount,
+    required this.inStockCount,
+    required this.photoCount,
+    required this.strings,
+    required this.theme,
+  });
+
+  final int totalCount;
+  final int inStockCount;
+  final int photoCount;
+  final AppStringsHi strings;
+  final YugmaThemeExtension theme;
+
+  @override
+  Widget build(BuildContext context) {
+    return Container(
+      margin: const EdgeInsets.fromLTRB(
+        YugmaSpacing.s4,
+        YugmaSpacing.s4,
+        YugmaSpacing.s4,
+        YugmaSpacing.s2,
+      ),
+      padding: const EdgeInsets.all(YugmaSpacing.s3),
+      decoration: BoxDecoration(
+        color: theme.shopSurface,
+        borderRadius: BorderRadius.circular(YugmaRadius.lg),
+        border: Border.all(color: theme.shopDivider),
+        boxShadow: YugmaShadows.card,
+      ),
+      child: Row(
+        children: [
+          _InventorySummaryMetric(
+            count: totalCount,
+            label: strings.orderItemCount(totalCount),
+            icon: Icons.inventory_2_outlined,
+            theme: theme,
+          ),
+          _InventorySummaryMetric(
+            count: inStockCount,
+            label: strings.skuInStockLabel,
+            icon: Icons.check_circle_outline,
+            theme: theme,
+          ),
+          _InventorySummaryMetric(
+            count: photoCount,
+            label: strings.goldenHourHeroLabel,
+            icon: Icons.photo_camera_outlined,
+            theme: theme,
+          ),
+        ],
+      ),
+    );
+  }
+}
+
+class _InventorySummaryMetric extends StatelessWidget {
+  const _InventorySummaryMetric({
+    required this.count,
+    required this.label,
+    required this.icon,
+    required this.theme,
+  });
+
+  final int count;
+  final String label;
+  final IconData icon;
+  final YugmaThemeExtension theme;
+
+  @override
+  Widget build(BuildContext context) {
+    return Expanded(
+      child: Row(
+        children: [
+          Container(
+            width: 34,
+            height: 34,
+            decoration: BoxDecoration(
+              color: theme.shopPrimary.withValues(alpha: 0.08),
+              borderRadius: BorderRadius.circular(YugmaRadius.md),
+            ),
+            child: Icon(
+              icon,
+              color: theme.shopPrimary,
+              size: 20,
+            ),
+          ),
+          const SizedBox(width: YugmaSpacing.s2),
+          Expanded(
+            child: Column(
+              crossAxisAlignment: CrossAxisAlignment.start,
+              mainAxisSize: MainAxisSize.min,
+              children: [
+                Text(
+                  count.toString(),
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
+                  style: theme.monoNumeral.copyWith(
+                    color: theme.shopPrimary,
+                    fontSize: YugmaTypeScale.bodyLarge,
+                  ),
+                ),
+                Text(
+                  label,
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
+                  style: theme.captionDeva.copyWith(
+                    color: theme.shopTextMuted,
+                  ),
+                ),
+              ],
+            ),
+          ),
+        ],
+      ),
+    );
+  }
+}
+
+/// Visual product cue for fast stock recognition in the ops list.
+class _SkuThumbnail extends StatelessWidget {
+  const _SkuThumbnail({required this.sku});
+
+  final InventorySku sku;
+
+  @override
+  Widget build(BuildContext context) {
+    final theme = _inventoryTheme(context);
+    final imageUrl =
+        sku.fallbackPhotoUrls.isNotEmpty ? sku.fallbackPhotoUrls.first : null;
+
+    return ClipRRect(
+      borderRadius: BorderRadius.circular(YugmaRadius.md),
+      child: Container(
+        width: 66,
+        height: 84,
+        decoration: BoxDecoration(
+          color: theme.shopBackgroundWarmer,
+          border: Border.all(color: theme.shopDivider),
+        ),
+        child: imageUrl == null
+            ? Icon(
+                sku.hasGoldenHourPhoto
+                    ? Icons.photo_camera_outlined
+                    : Icons.inventory_2_outlined,
+                color: theme.shopTextMuted,
+                size: 28,
+              )
+            : Image.network(
+                imageUrl,
+                fit: BoxFit.cover,
+                errorBuilder: (_, __, ___) => Icon(
+                  Icons.inventory_2_outlined,
+                  color: theme.shopTextMuted,
+                  size: 28,
+                ),
+                loadingBuilder: (context, child, loadingProgress) {
+                  if (loadingProgress == null) return child;
+                  return Center(
+                    child: SizedBox(
+                      width: 18,
+                      height: 18,
+                      child: CircularProgressIndicator(
+                        strokeWidth: 2,
+                        color: theme.shopPrimary,
+                      ),
+                    ),
+                  );
+                },
+              ),
+      ),
+    );
+  }
+}
+
 /// Single SKU list tile — shows name, category, price, stock status.
 class _SkuListTile extends StatelessWidget {
   const _SkuListTile({required this.sku});
@@ -243,14 +431,22 @@ class _SkuListTile extends StatelessWidget {
 
   @override
   Widget build(BuildContext context) {
+    final theme = _inventoryTheme(context);
+
     return Container(
-      padding: const EdgeInsets.symmetric(
-        horizontal: YugmaSpacing.s4,
-        vertical: YugmaSpacing.s3,
+      margin: const EdgeInsets.symmetric(horizontal: YugmaSpacing.s4),
+      padding: const EdgeInsets.all(YugmaSpacing.s3),
+      decoration: BoxDecoration(
+        color: theme.shopSurface,
+        borderRadius: BorderRadius.circular(YugmaRadius.lg),
+        border: Border.all(color: theme.shopDivider),
+        boxShadow: YugmaShadows.card,
       ),
       child: Row(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
+          _SkuThumbnail(sku: sku),
+          const SizedBox(width: YugmaSpacing.s3),
           // SKU info
           Expanded(
             child: Column(
@@ -259,11 +455,12 @@ class _SkuListTile extends StatelessWidget {
                 // Devanagari name
                 Text(
                   sku.nameDevanagari,
-                  style: TextStyle(
-                    fontFamily: YugmaFonts.devaBody,
+                  maxLines: 2,
+                  overflow: TextOverflow.ellipsis,
+                  style: theme.bodyDeva.copyWith(
                     fontSize: YugmaTypeScale.bodyLarge,
-                    color: YugmaColors.textPrimary,
-                    fontWeight: FontWeight.w600,
+                    color: theme.shopTextPrimary,
+                    fontWeight: FontWeight.w700,
                   ),
                 ),
                 if (sku.name != sku.nameDevanagari && sku.name.isNotEmpty)
@@ -271,10 +468,12 @@ class _SkuListTile extends StatelessWidget {
                     padding: const EdgeInsets.only(top: YugmaSpacing.s1),
                     child: Text(
                       sku.name,
+                      maxLines: 2,
+                      overflow: TextOverflow.ellipsis,
                       style: TextStyle(
                         fontFamily: YugmaFonts.enBody,
                         fontSize: YugmaTypeScale.bodySmall,
-                        color: YugmaColors.textSecondary,
+                        color: theme.shopTextSecondary,
                       ),
                     ),
                   ),
@@ -282,52 +481,60 @@ class _SkuListTile extends StatelessWidget {
                 // Category + material
                 Text(
                   '${_categoryLabel(sku.category)} · ${_materialLabel(sku.material)}',
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
                   style: TextStyle(
                     fontFamily: YugmaFonts.enBody,
                     fontSize: YugmaTypeScale.caption,
-                    color: YugmaColors.textMuted,
+                    color: theme.shopTextMuted,
                   ),
                 ),
               ],
             ),
           ),
+          const SizedBox(width: YugmaSpacing.s2),
           // Price + stock badge
-          Column(
-            crossAxisAlignment: CrossAxisAlignment.end,
-            children: [
-              Text(
-                '\u20b9${formatInr(sku.basePrice)}',
-                style: TextStyle(
-                  fontFamily: YugmaFonts.mono,
-                  fontSize: YugmaTypeScale.bodyLarge,
-                  color: YugmaColors.primary,
-                  fontWeight: FontWeight.w600,
-                ),
-              ),
-              const SizedBox(height: YugmaSpacing.s1),
-              Container(
-                padding: const EdgeInsets.symmetric(
-                  horizontal: YugmaSpacing.s2,
-                  vertical: YugmaSpacing.s1,
-                ),
-                decoration: BoxDecoration(
-                  color: sku.inStock
-                      ? YugmaColors.success.withValues(alpha: 0.12)
-                      : YugmaColors.error.withValues(alpha: 0.12),
-                  borderRadius: BorderRadius.circular(YugmaRadius.sm),
+          SizedBox(
+            width: 76,
+            child: Column(
+              crossAxisAlignment: CrossAxisAlignment.end,
+              children: [
+                Text(
+                  '\u20b9${formatInr(sku.basePrice)}',
+                  maxLines: 1,
+                  overflow: TextOverflow.ellipsis,
+                  style: theme.monoNumeral.copyWith(
+                    fontSize: YugmaTypeScale.bodyLarge,
+                    color: theme.shopPrimary,
+                  ),
                 ),
-                child: Text(
-                  sku.inStock ? 'स्टॉक में' : 'खत्म',
-                  style: TextStyle(
-                    fontFamily: YugmaFonts.enBody,
-                    fontSize: YugmaTypeScale.label,
-                    color:
-                        sku.inStock ? YugmaColors.success : YugmaColors.error,
-                    fontWeight: FontWeight.w600,
+                const SizedBox(height: YugmaSpacing.s1),
+                Container(
+                  padding: const EdgeInsets.symmetric(
+                    horizontal: YugmaSpacing.s2,
+                    vertical: YugmaSpacing.s1,
+                  ),
+                  decoration: BoxDecoration(
+                    color: sku.inStock
+                        ? YugmaColors.success.withValues(alpha: 0.12)
+                        : YugmaColors.error.withValues(alpha: 0.12),
+                    borderRadius: BorderRadius.circular(YugmaRadius.sm),
+                  ),
+                  child: Text(
+                    sku.inStock ? 'स्टॉक में' : 'खत्म',
+                    maxLines: 1,
+                    overflow: TextOverflow.ellipsis,
+                    style: TextStyle(
+                      fontFamily: YugmaFonts.enBody,
+                      fontSize: YugmaTypeScale.label,
+                      color:
+                          sku.inStock ? YugmaColors.success : YugmaColors.error,
+                      fontWeight: FontWeight.w600,
+                    ),
                   ),
                 ),
-              ),
-            ],
+              ],
+            ),
           ),
         ],
       ),
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "curatedShortlists" -A80 firestore.rules' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:36:42.269420Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
fatal: option '-A80' must come before non-option arguments

 exited 1 in 529ms:
fatal: option '-A80' must come before non-option arguments

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n -A80 "curatedShortlists" firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
firestore.rules:313:      //   inventory/, operators/, voiceNotes/, curatedShortlists/
firestore.rules-314-      // Each needs an explicit match clause — otherwise they fall through
firestore.rules-315-      // to the catch-all `allow read, write: if false` at line 122-124 and
firestore.rules-316-      // every repo call fails with permission-denied at runtime. Baseline
firestore.rules-317-      // rules below honor the documented access model; per-story stories
firestore.rules-318-      // (B1.4, B1.5, B1.6, B1.12, S4.1, S4.3, S4.4, S4.5) may refine.
firestore.rules-319-      // ---------------------------------------------------------------------
firestore.rules-320-
firestore.rules-321-      // ---------------------------------------------------------------------
firestore.rules-322-      // /shops/{shopId}/operators/{uid} — per PRD S4.1 + S4.2.
firestore.rules-323-      // Phase 1.9 add.
firestore.rules-324-      // ---------------------------------------------------------------------
firestore.rules-325-      // Read: any signed-in operator of the shop (they may need to see
firestore.rules-326-      //       other operators' roles for the S4.12 Settings list).
firestore.rules-327-      // Create/update/delete: bhaiya-only (PRD S4.2 AC + SAD §5 permissions).
firestore.rules-328-      // The `signupNewOperator` Cloud Function bypasses rules via admin SDK
firestore.rules-329-      // for the very first operator (PRD PQ-C locked answer).
firestore.rules-330-      //
firestore.rules-331-      // pending_* docs: bhaiya creates pre-registration invite markers with
firestore.rules-332-      // docId `pending_{timestamp}` and status: 'pending_invite'. These satisfy
firestore.rules-333-      // shopIdMatches(shopId) because the shopId field is written into the doc.
firestore.rules-334-      // When the invitee signs in with Google, the signupNewOperator Cloud
firestore.rules-335-      // Function matches their email to the pending doc, creates a proper
firestore.rules-336-      // /operators/{firebase_uid} doc (keyed by real UID), and issues
firestore.rules-337-      // {role, shopId} custom claims via Admin SDK. The pending_* doc is then
firestore.rules-338-      // deleted by the Cloud Function. Client code never sets custom claims.
firestore.rules-339-
firestore.rules-340-      match /operators/{operatorUid} {
firestore.rules-341-        allow read: if isShopOperator(shopId);
firestore.rules-342-        allow create, update: if isShopOperator(shopId)
firestore.rules-343-                              && callerRole() == 'bhaiya'
firestore.rules-344-                              && shopIdMatches(shopId)
firestore.rules-345-                              && shopIsWritable(shopId);
firestore.rules-346-        // Self-delete forbidden — enforces the "can't remove yourself as
firestore.rules-347-        // bhaiya" posture in SAD §6 rule table. Bhaiya can delete OTHER
firestore.rules-348-        // operators but not their own doc.
firestore.rules-349-        allow delete: if isShopOperator(shopId)
firestore.rules-350-                      && callerRole() == 'bhaiya'
firestore.rules-351-                      && request.auth.uid != operatorUid
firestore.rules-352-                      && shopIsWritable(shopId);
firestore.rules-353-      }
firestore.rules-354-
firestore.rules-355-      // ---------------------------------------------------------------------
firestore.rules-356-      // /shops/{shopId}/inventory/{skuId} — per PRD B1.4/B1.5/S4.3/S4.4/S4.5.
firestore.rules-357-      // Phase 1.9 add.
firestore.rules-358-      // ---------------------------------------------------------------------
firestore.rules-359-      // Read: public to any shop member (customer + operator) — SKUs are
firestore.rules-360-      //       the catalog and must be visible to the customer app without
firestore.rules-361-      //       extra auth gates.
firestore.rules-362-      // Write: operator-only. B1.5 AC #7 notes `negotiableDownTo` is
firestore.rules-363-      //       operator-only — the rule permits the field (the model has
firestore.rules-364-      //       it) but customer reads never surface it in UI because the
firestore.rules-365-      //       customer_app layer filters at render time.
firestore.rules-366-
firestore.rules-367-      match /inventory/{skuId} {
firestore.rules-368-        allow read: if isSignedIn();
firestore.rules-369-        allow create, update: if isShopOperator(shopId)
firestore.rules-370-                              && shopIdMatches(shopId)
firestore.rules-371-                              && shopIsWritable(shopId);
firestore.rules-372-        // Soft-delete only per PRD PQ-D — `isActive: false` via update.
firestore.rules-373-        // Hard-delete forbidden in v1.
firestore.rules-374-        allow delete: if false;
firestore.rules-375-      }
firestore.rules-376-
firestore.rules-377-      // ---------------------------------------------------------------------
firestore.rules-378-      // /shops/{shopId}/voiceNotes/{voiceNoteId} — per PRD B1.6/B1.7/B1.8/B1.10.
firestore.rules-379-      // Phase 1.9 add.
firestore.rules-380-      // ---------------------------------------------------------------------
firestore.rules-381-      // Read: public to any shop member — customers hear voice notes
firestore.rules-382-      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
firestore.rules-383-      //       B1.10 away banner. The audio file itself is in Cloud Storage
firestore.rules-384-      //       and is governed by storage.rules (Sprint 3+ delta).
firestore.rules-385-      // Write: operator-only. Only bhaiya + beta record voice notes per
firestore.rules-386-      //       VoiceNoteAuthorRole enum. Munshi cannot.
firestore.rules-387-
firestore.rules-388-      match /voiceNotes/{voiceNoteId} {
firestore.rules-389-        allow read: if isSignedIn();
firestore.rules-390-        allow create, update: if isShopOperator(shopId)
firestore.rules-391-                              && callerRole() != 'munshi'
firestore.rules-392-                              && shopIdMatches(shopId)
firestore.rules-393-                              && shopIsWritable(shopId);
--
firestore.rules:399:      // /shops/{shopId}/curatedShortlists/{shortlistId} — per PRD B1.4/B1.12.
firestore.rules-400-      // Phase 1.9 add.
firestore.rules-401-      // ---------------------------------------------------------------------
firestore.rules-402-      // Read: public to any shop member — customers browse shortlists on
firestore.rules-403-      //       B1.4.
firestore.rules-404-      // Write: operator-only (bhaiya + beta can curate; munshi cannot).
firestore.rules-405-      //       Finite cap of 6 per UX Spec §4.3 is enforced in the Dart
firestore.rules-406-      //       CuratedShortlistRepo, not here — the rule layer doesn't know
firestore.rules-407-      //       about the SKU count invariant (would require a list-length
firestore.rules-408-      //       check on `request.resource.data.skuIdsInOrder` which is
firestore.rules-409-      //       possible but adds rule complexity). Defense-in-depth via
firestore.rules-410-      //       repo + security rule would require a future `hasAtMost(6)`
firestore.rules-411-      //       helper; queued as Phase 2+ refinement.
firestore.rules-412-
firestore.rules:413:      match /curatedShortlists/{shortlistId} {
firestore.rules-414-        allow read: if isSignedIn();
firestore.rules-415-        allow create, update: if isShopOperator(shopId)
firestore.rules-416-                              && callerRole() != 'munshi'
firestore.rules-417-                              && shopIdMatches(shopId)
firestore.rules-418-                              && shopIsWritable(shopId);
firestore.rules-419-        // Soft-delete via `isActive: false` update — hard delete forbidden.
firestore.rules-420-        allow delete: if false;
firestore.rules-421-      }
firestore.rules-422-
firestore.rules-423-      // ---------------------------------------------------------------------
firestore.rules-424-      // /shops/{shopId}/cost_attribution/{month} — WS6.3 MediaSpendTile source
firestore.rules-425-      // Written daily by aggregateCostAttribution Cloud Function (admin SDK).
firestore.rules-426-      // Read: operator only — cost data is internal to the shop.
firestore.rules-427-      // Write: Cloud Function only (admin SDK bypasses rules).
firestore.rules-428-      // ---------------------------------------------------------------------
firestore.rules-429-
firestore.rules-430-      match /cost_attribution/{month} {
firestore.rules-431-        allow read: if isShopOperator(shopId);
firestore.rules-432-        allow write: if false;
firestore.rules-433-      }
firestore.rules-434-
firestore.rules-435-      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
firestore.rules-436-      // can assert the forbidden-field guard works from day one. Writes
firestore.rules-437-      // freeze automatically when shopLifecycle != 'active' per ADR-013.
firestore.rules-438-      match /udhaarLedger/{ledgerId} {
firestore.rules-439-        // Read: operator sees all; customer sees only own ledgers.
firestore.rules-440-        allow read: if isSignedIn()
firestore.rules-441-                    && (isShopOperator(shopId)
firestore.rules-442-                        || resource.data.customerId == request.auth.uid);
firestore.rules-443-        allow create: if isShopOperator(shopId)
firestore.rules-444-                      && shopIdMatches(shopId)
firestore.rules-445-                      && !hasForbiddenUdhaarFields(request.resource.data)
firestore.rules-446-                      && shopIsWritable(shopId);
firestore.rules-447-        // Update: operator only + forbidden vocabulary + RBI reminder caps.
firestore.rules-448-        // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
firestore.rules-449-        // reminderCadenceDays must be 7–30 per PRD S4.10 AC #9.
firestore.rules-450-        // DI005 fix: guard checks with field existence to avoid null comparison
firestore.rules-451-        // failures on ledgers created without these optional fields.
firestore.rules-452-        allow update: if isShopOperator(shopId)
firestore.rules-453-                      && shopIdMatches(shopId)
firestore.rules-454-                      && !hasForbiddenUdhaarFields(request.resource.data)
firestore.rules-455-                      && shopIsWritable(shopId)
firestore.rules-456-                      && (!('reminderCountLifetime' in request.resource.data)
firestore.rules-457-                          || request.resource.data.reminderCountLifetime <= 3)
firestore.rules-458-                      && (!('reminderCadenceDays' in request.resource.data)
firestore.rules-459-                          || (request.resource.data.reminderCadenceDays >= 7
firestore.rules-460-                              && request.resource.data.reminderCadenceDays <= 30));
firestore.rules-461-        allow delete: if false;
firestore.rules-462-      }
firestore.rules-463-
firestore.rules-464-      // ---------------------------------------------------------------------
firestore.rules-465-      // v1.0.4 patch — feedback sub-collection (SAD §6 + S4.17 NPS + burnout)
firestore.rules-466-      // ---------------------------------------------------------------------
firestore.rules-467-      // Customers create their own customer_nps / customer_csat documents.
firestore.rules-468-      // Operators create their own shopkeeper_burnout_self_report /
firestore.rules-469-      // shopkeeper_usage_sample documents. All feedback is immutable after
firestore.rules-470-      // create — no update, no delete. Reads: operators see everything in
firestore.rules-471-      // their shop; customers see only their own submissions.
firestore.rules-472-
firestore.rules-473-      match /feedback/{feedbackId} {
firestore.rules-474-        allow read: if isSignedIn()
firestore.rules-475-                    && (isShopOperator(shopId)
firestore.rules-476-                        || (resource.data.authorUid == request.auth.uid
firestore.rules-477-                            && resource.data.authorRole == 'customer'));
firestore.rules-478-        // Uses shopIdMatches() helper for consistency with udhaarLedger
firestore.rules-479-        // rule. Sprint 2.3 cleanup per code review finding Agent A 🟡 #1.
firestore.rules-480-        allow create: if isSignedIn()
firestore.rules-481-                      && shopIdMatches(shopId)
firestore.rules-482-                      && request.resource.data.authorUid == request.auth.uid
firestore.rules-483-                      && shopIsWritable(shopId)
firestore.rules-484-                      && (
firestore.rules-485-                           (request.resource.data.type in ['customer_nps', 'customer_csat']
firestore.rules-486-                            && isCustomerOf(shopId))
firestore.rules-487-                           ||
firestore.rules-488-                           (request.resource.data.type in ['shopkeeper_burnout_self_report', 'shopkeeper_usage_sample']
firestore.rules-489-                            && isOperatorOf(shopId))
firestore.rules-490-                         );
firestore.rules-491-        allow update, delete: if false;
firestore.rules-492-      }
firestore.rules-493-

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart | Select-Object -First 380 | ForEach-Object {"{0,4}: {1}" -f ($global:scs=$global:scs+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 536ms:
   1: // =============================================================================
   2: // ShopkeeperChatScreen â€” wraps lib_core ChatScreen for shopkeeper ops app.
   3: //
   4: // Per S4.8:
   5: //   AC #1: Text input + voice note button (voice deferred to B1.7)
   6: //   AC #2: Messages sent as authorRole: "bhaiya"
   7: //   AC #4: Price proposal sending UI (bottom sheet)
   8: //   AC #5: Operator name appears next to messages
   9: //
  10: // This screen also wires the "propose price" button that opens a
  11: // bottom sheet for selecting a line item and entering a proposed price.
  12: // =============================================================================
  13: 
  14: import 'package:cloud_firestore/cloud_firestore.dart';
  15: import 'package:flutter/material.dart';
  16: import 'package:flutter_riverpod/flutter_riverpod.dart';
  17: import 'package:go_router/go_router.dart';
  18: import 'package:lib_core/lib_core.dart';
  19: 
  20: import 'package:shopkeeper_app/features/auth/auth_controller.dart';
  21: import 'package:shopkeeper_app/features/chat/shopkeeper_chat_controller.dart';
  22: import 'package:shopkeeper_app/features/orders/project_detail_screen.dart';
  23: import 'package:shopkeeper_app/features/voice/voice_recorder_widget.dart';
  24: import 'package:shopkeeper_app/main.dart';
  25: import 'package:shopkeeper_app/providers.dart';
  26: 
  27: /// Shopkeeper-side chat screen.
  28: class ShopkeeperChatScreen extends ConsumerWidget {
  29:   const ShopkeeperChatScreen({
  30:     super.key,
  31:     required this.projectId,
  32:   });
  33: 
  34:   final String projectId;
  35: 
  36:   @override
  37:   Widget build(BuildContext context, WidgetRef ref) {
  38:     final strings = const AppStringsHi();
  39:     final chatAsync = ref.watch(shopkeeperChatControllerProvider(projectId));
  40:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
  41:     final currentUser = authProvider.currentUser;
  42: 
  43:     if (currentUser == null) {
  44:       return Scaffold(
  45:         backgroundColor: YugmaColors.background,
  46:         body: Center(
  47:           child: Text(strings.opsAppNotAuthorized,
  48:               style: TextStyle(fontFamily: YugmaFonts.devaBody)),
  49:         ),
  50:       );
  51:     }
  52: 
  53:     // Generate order suffix.
  54:     final orderSuffix = projectId.length >= 3
  55:         ? projectId.substring(projectId.length - 3).toUpperCase()
  56:         : projectId.toUpperCase();
  57:     final threadTitle = strings.chatThreadTitleWithOrder(orderSuffix);
  58: 
  59:     return chatAsync.when(
  60:       loading: () => Scaffold(
  61:         backgroundColor: YugmaColors.background,
  62:         appBar: AppBar(
  63:           backgroundColor: YugmaColors.primary,
  64:           foregroundColor: YugmaColors.textOnPrimary,
  65:           title: Text(threadTitle,
  66:               style: TextStyle(fontFamily: YugmaFonts.devaBody)),
  67:         ),
  68:         body: Center(
  69:           child: CircularProgressIndicator(color: YugmaColors.primary),
  70:         ),
  71:       ),
  72:       error: (err, _) => Scaffold(
  73:         backgroundColor: YugmaColors.background,
  74:         body: Center(child: Text(err.toString())),
  75:       ),
  76:       data: (chatState) {
  77:         final deliveryStatuses = <String, MessageDeliveryStatus>{};
  78:         for (final msg in chatState.messages) {
  79:           deliveryStatuses[msg.messageId] =
  80:               chatState.pendingMessageIds.contains(msg.messageId)
  81:                   ? MessageDeliveryStatus.pending
  82:                   : MessageDeliveryStatus.delivered;
  83:         }
  84: 
  85:         return Scaffold(
  86:           backgroundColor: YugmaColors.background,
  87:           body: Column(
  88:             children: [
  89:               // Chat screen takes most of the space
  90:               Expanded(
  91:                 child: ChatScreen(
  92:                   threadTitle: threadTitle,
  93:                   strings: strings,
  94:                   currentUserUid: currentUser.uid,
  95:                   messages: chatState.messages,
  96:                   deliveryStatuses: deliveryStatuses,
  97:                   isLoadingOlder: chatState.isLoadingOlder,
  98:                   onSendText: (text) {
  99:                     ref
 100:                         .read(shopkeeperChatControllerProvider(projectId)
 101:                             .notifier)
 102:                         .sendText(text);
 103:                   },
 104:                   onBack: () => context.pop(),
 105:                 ),
 106:               ),
 107:               // "Propose price" button bar
 108:               _ProposePriceBar(
 109:                 projectId: projectId,
 110:                 strings: strings,
 111:               ),
 112:             ],
 113:           ),
 114:         );
 115:       },
 116:     );
 117:   }
 118: }
 119: 
 120: /// Bottom bar with "propose price" button.
 121: class _ProposePriceBar extends ConsumerWidget {
 122:   const _ProposePriceBar({
 123:     required this.projectId,
 124:     required this.strings,
 125:   });
 126: 
 127:   final String projectId;
 128:   final AppStrings strings;
 129: 
 130:   @override
 131:   Widget build(BuildContext context, WidgetRef ref) {
 132:     return Container(
 133:       decoration: BoxDecoration(
 134:         color: YugmaColors.surface,
 135:         border: Border(top: BorderSide(color: YugmaColors.divider)),
 136:       ),
 137:       padding: const EdgeInsets.symmetric(
 138:         horizontal: YugmaSpacing.s4,
 139:         vertical: YugmaSpacing.s2,
 140:       ),
 141:       child: SafeArea(
 142:         top: false,
 143:         child: Row(
 144:           children: [
 145:             // B1.7 AC #1: voice note button, always visible
 146:             SizedBox(
 147:               height: YugmaSpacing.s12,
 148:               child: OutlinedButton.icon(
 149:                 onPressed: () => _showVoiceRecorder(context, ref),
 150:                 icon: const Icon(Icons.mic, size: 20),
 151:                 label: const Text('ðŸŽ¤'),
 152:                 style: OutlinedButton.styleFrom(
 153:                   foregroundColor: YugmaColors.primary,
 154:                   side: BorderSide(color: YugmaColors.primary),
 155:                   shape: RoundedRectangleBorder(
 156:                     borderRadius: BorderRadius.circular(YugmaRadius.md),
 157:                   ),
 158:                 ),
 159:               ),
 160:             ),
 161:             const SizedBox(width: YugmaSpacing.s2),
 162:             // Propose price button
 163:             Expanded(
 164:               child: SizedBox(
 165:                 height: YugmaSpacing.s12,
 166:                 child: OutlinedButton.icon(
 167:                   onPressed: () => _showProposePriceSheet(context, ref),
 168:                   icon: const Icon(Icons.local_offer_outlined, size: 20),
 169:                   label: Text(strings.proposePriceButton),
 170:                   style: OutlinedButton.styleFrom(
 171:                     foregroundColor: YugmaColors.accent,
 172:                     side: BorderSide(color: YugmaColors.accent),
 173:                     textStyle: TextStyle(
 174:                       fontFamily: YugmaFonts.devaBody,
 175:                       fontSize: YugmaTypeScale.body,
 176:                       fontWeight: FontWeight.w600,
 177:                     ),
 178:                     shape: RoundedRectangleBorder(
 179:                       borderRadius: BorderRadius.circular(YugmaRadius.md),
 180:                     ),
 181:                   ),
 182:                 ),
 183:               ),
 184:             ),
 185:           ],
 186:         ),
 187:       ),
 188:     );
 189:   }
 190: 
 191:   /// B1.7 AC #1â€“6: open voice recorder, upload, create Message + VoiceNote doc.
 192:   void _showVoiceRecorder(BuildContext context, WidgetRef ref) {
 193:     showModalBottomSheet<void>(
 194:       context: context,
 195:       isScrollControlled: true,
 196:       backgroundColor: YugmaColors.surface,
 197:       shape: const RoundedRectangleBorder(
 198:         borderRadius: BorderRadius.vertical(
 199:           top: Radius.circular(YugmaRadius.lg),
 200:         ),
 201:       ),
 202:       builder: (ctx) => VoiceRecorderWidget(
 203:         onCancel: () => Navigator.of(ctx).pop(),
 204:         onSend: (result) async {
 205:           Navigator.of(ctx).pop();
 206: 
 207:           final shopId = ref.read(shopIdProviderProvider).shopId;
 208:           final authState = ref.read(opsAuthControllerProvider).value;
 209:           final op = authState?.operator;
 210:           if (op == null) return;
 211: 
 212:           final voiceNoteId = 'vn_${DateTime.now().millisecondsSinceEpoch}';
 213: 
 214:           // Check kill switch before any upload or Firestore write.
 215:           // Mirrors PRD I6.7 AC #7 â€” writes blocked within <5 s of flag flip.
 216:           final killSwitch = ref.read(killSwitchListenerProvider);
 217:           if (killSwitch.isCloudinaryBlocked || killSwitch.isFirestoreBlocked) {
 218:             if (context.mounted) {
 219:               ScaffoldMessenger.of(context).showSnackBar(
 220:                 const SnackBar(
 221:                   content: Text('à¤…à¤­à¥€ upload à¤¨à¤¹à¥€à¤‚ à¤¹à¥‹ à¤°à¤¹à¤¾ â€” à¤¬à¤¾à¤¦ à¤®à¥‡à¤‚ à¤•à¥‹à¤¶à¤¿à¤¶ à¤•à¤°à¥‡à¤‚'),
 222:                   duration: Duration(seconds: 4),
 223:                 ),
 224:               );
 225:             }
 226:             return;
 227:           }
 228: 
 229:           try {
 230:             // Step 1: Upload audio via shared MediaStore provider.
 231:             // Use uploadChatVoiceNote (chat_voice_notes/ path) rather than
 232:             // uploadVoiceNote (voice_notes/ path) so Storage rules can apply
 233:             // tighter read access â€” requiring a verified shop customer doc
 234:             // rather than any anonymous visitor who knows the shopId.
 235:             final mediaStore = ref.read(mediaStoreProvider);
 236:             await mediaStore.uploadChatVoiceNote(
 237:               bytes: result.bytes,
 238:               shopId: shopId,
 239:               projectId: projectId,
 240:               voiceNoteId: voiceNoteId,
 241:             );
 242: 
 243:             // Step 2: Create VoiceNote metadata doc.
 244:             final vnRepo = VoiceNoteRepo(
 245:               firestore: FirebaseFirestore.instance,
 246:               shopIdProvider: ShopIdProvider(shopId),
 247:             );
 248:             await vnRepo.create(VoiceNote(
 249:               voiceNoteId: voiceNoteId,
 250:               shopId: shopId,
 251:               authorUid: op.uid,
 252:               authorRole: op.isBhaiya
 253:                   ? VoiceNoteAuthorRole.bhaiya
 254:                   : VoiceNoteAuthorRole.beta,
 255:               durationSeconds: result.durationSeconds,
 256:               // Codex r7 finding #2: project-scoped path so Storage rules
 257:               // can tie reads to the owning chat thread's customerUid.
 258:               audioStorageRef:
 259:                   'shops/$shopId/chat_voice_notes/$projectId/$voiceNoteId.m4a',
 260:               audioSizeBytes: result.bytes.length,
 261:               attachmentType: VoiceNoteAttachment.project,
 262:               attachmentRefId: projectId,
 263:               recordedAt: DateTime.now(),
 264:             ));
 265: 
 266:             // Step 3: Create chat Message with type voiceNote.
 267:             // B1.7 AC #4: message doc in chat thread.
 268:             //
 269:             // Pre-allocate the doc ID so messageId == doc.id matches the
 270:             // firestore.rules constraint: `request.resource.data.messageId == messageId`.
 271:             // Using .add() would create a random ID the rules layer never sees;
 272:             // .doc() + .set() pins the field-id â†” path-id contract.
 273:             final msgRef = FirebaseFirestore.instance
 274:                 .collection('shops')
 275:                 .doc(shopId)
 276:                 .collection('chatThreads')
 277:                 .doc(projectId)
 278:                 .collection('messages')
 279:                 .doc();
 280:             await msgRef.set(<String, dynamic>{
 281:               'messageId': msgRef.id,
 282:               'shopId': shopId,
 283:               'threadId': projectId,
 284:               'projectId': projectId,
 285:               'type': 'voice_note',
 286:               'voiceNoteId': voiceNoteId,
 287:               'voiceNoteDurationSeconds': result.durationSeconds,
 288:               'authorUid': op.uid,
 289:               'authorRole': op.isBhaiya ? 'bhaiya' : op.role.name,
 290:               'sentAt': FieldValue.serverTimestamp(),
 291:               'readByUids': <String>[],
 292:             });
 293: 
 294:             // Phase 7b (post-deploy of updateMessagePreview CF): the
 295:             // project-level lastMessagePreview / lastMessageAt fields are
 296:             // now updated by the Firestore-trigger Cloud Function that
 297:             // fires on message create. Client no longer writes these
 298:             // fields directly. The CF also updates the chatThread doc and
 299:             // increments the recipient-side unread counter; see
 300:             // functions/src/update_message_preview.ts.
 301:             //
 302:             // Phase 7c will tighten the operator allowlist in
 303:             // firestore.rules to remove `lastMessagePreview` /
 304:             // `lastMessageAt` once this code is shipped and the staging
 305:             // smoke test confirms the CF takes over.
 306: 
 307:             if (context.mounted) {
 308:               ScaffoldMessenger.of(context).showSnackBar(
 309:                 SnackBar(content: Text('à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ à¤­à¥‡à¤œà¤¾ à¤—à¤¯à¤¾')),
 310:               );
 311:             }
 312:           } catch (e) {
 313:             if (context.mounted) {
 314:               ScaffoldMessenger.of(context).showSnackBar(
 315:                 SnackBar(content: Text(e.toString())),
 316:               );
 317:             }
 318:           }
 319:         },
 320:       ),
 321:     );
 322:   }
 323: 
 324:   void _showProposePriceSheet(BuildContext context, WidgetRef ref) {
 325:     final projectAsync = ref.read(projectDetailProvider(projectId));
 326:     final project = projectAsync.valueOrNull;
 327:     if (project == null || project.lineItems.isEmpty) return;
 328: 
 329:     showModalBottomSheet<void>(
 330:       context: context,
 331:       isScrollControlled: true,
 332:       builder: (sheetContext) {
 333:         return _PriceProposalSheet(
 334:           lineItems: project.lineItems,
 335:           strings: strings,
 336:           onSend: (lineItemId, price) {
 337:             // CR #4: safe lookup â€” line item may have been removed concurrently.
 338:             final lineItem = project.lineItems
 339:                 .where((li) => li.lineItemId == lineItemId)
 340:                 .firstOrNull;
 341:             if (lineItem == null) return;
 342:             ref
 343:                 .read(shopkeeperChatControllerProvider(projectId).notifier)
 344:                 .sendPriceProposal(
 345:                   lineItemId: lineItemId,
 346:                   proposedPrice: price,
 347:                   skuName: lineItem.skuName,
 348:                 );
 349:             Navigator.of(sheetContext).pop();
 350:             ScaffoldMessenger.of(context).showSnackBar(
 351:               SnackBar(content: Text(strings.proposalSentConfirmation)),
 352:             );
 353:           },
 354:         );
 355:       },
 356:     );
 357:   }
 358: }
 359: 
 360: /// Bottom sheet for selecting a line item and entering a proposed price.
 361: class _PriceProposalSheet extends StatefulWidget {
 362:   const _PriceProposalSheet({
 363:     required this.lineItems,
 364:     required this.strings,
 365:     required this.onSend,
 366:   });
 367: 
 368:   final List<LineItem> lineItems;
 369:   final AppStrings strings;
 370:   final void Function(String lineItemId, int price) onSend;
 371: 
 372:   @override
 373:   State<_PriceProposalSheet> createState() => _PriceProposalSheetState();
 374: }
 375: 
 376: class _PriceProposalSheetState extends State<_PriceProposalSheet> {
 377:   String? _selectedLineItemId;
 378:   final _priceController = TextEditingController();
 379: 
 380:   @override

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class VoiceRecorderWidget\\|durationSeconds\\|min\" apps/shopkeeper_app/lib/features/voice packages/lib_core/lib/src | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 511ms:
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:325:              durationSeconds: result.durationSeconds,
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:341:              'greetingVoiceNoteDuration': result.durationSeconds,
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:383:  int? _durationSeconds;
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:421:          _durationSeconds = dur;
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:436:        _durationSeconds =
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:437:            (vnDoc.data()?['durationSeconds'] as num?)?.toInt() ?? 10;
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:499:              durationSeconds: _durationSeconds ?? 10,
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:501:                // Actual audio playback is wired by consuming screen.
apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart:5:// B1.6 AC #2: 5s min, 60s max
apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart:27:    required this.durationSeconds,
apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart:31:  final int durationSeconds;
apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart:35:class VoiceRecorderWidget extends StatefulWidget {
apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart:132:      durationSeconds: _elapsedSeconds,
apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart:155:          mainAxisSize: MainAxisSize.min,
apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart:181:        mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:197:        // existing phone-verified UID without consuming a new OTP.
packages/lib_core/lib/src/adapters/comms_channel.dart:199:  /// [durationSeconds] must be in [5, 60] per PRD B1.6 AC #2.
packages/lib_core/lib/src/adapters/comms_channel.dart:209:    required int durationSeconds,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:155:    required int durationSeconds,
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:166:    if (durationSeconds < 5 || durationSeconds > 60) {
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:169:        'durationSeconds must be in [5, 60] per PRD B1.6 AC #2, '
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:170:        'got $durationSeconds',
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:192:      'voiceNoteDurationSeconds': durationSeconds,
packages/lib_core/lib/src/adapters/comms_channel_whatsapp.dart:181:    required int durationSeconds,
packages/lib_core/lib/src/adapters/comms_channel_whatsapp.dart:217:  /// nouns, and direct framing.
packages/lib_core/lib/src/adapters/media_store.dart:19:/// public_id naming convention and any per-category transformation defaults.
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:5:// circles + Amazon's image-dominant product grid + Meesho's streamlined
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:377:                                    mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:681:                    mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:734:  // 5. PRODUCT GRID — Amazon/Flipkart style, image-dominant
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:1021:              mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/bharosa_landing/bharosa_landing.dart:1079:/// Product card — image-dominant, clean price, stock badge.
packages/lib_core/lib/src/components/browse/curated_shortlist_card.dart:25:/// the consuming screen) — this widget has zero hardcoded Devanagari.
packages/lib_core/lib/src/components/browse/curated_shortlist_card.dart:27:  /// Devanagari SKU name — the dominant label.
packages/lib_core/lib/src/components/browse/curated_shortlist_card.dart:95:            minHeight: theme.isElderTier ? 130 : 110,
packages/lib_core/lib/src/components/browse/curated_shortlist_card.dart:157:          constraints: BoxConstraints(minHeight: size),
packages/lib_core/lib/src/components/browse/golden_hour_photo_view.dart:83:                minScale: 1.0,
packages/lib_core/lib/src/components/browse/shortlist_screen.dart:88:              ? null // Photo URL resolution is done at the consuming app level
packages/lib_core/lib/src/components/browse/shortlist_screen.dart:106:          mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/browse/shortlist_screen.dart:155:      case SkuMaterial.plyLaminate:
packages/lib_core/lib/src/components/browse/shortlist_screen.dart:156:        return 'Ply/Laminate';
packages/lib_core/lib/src/components/browse/sku_detail_card.dart:372:                mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/browse/sku_detail_card.dart:580:        SkuMaterial.plyLaminate =>
packages/lib_core/lib/src/components/chat/chat_bubble.dart:74:  /// The current customer's UID — used to determine alignment.
packages/lib_core/lib/src/components/chat/chat_bubble.dart:91:  /// SKU name for price proposal rendering. Resolved by the consuming app
packages/lib_core/lib/src/components/chat/chat_bubble.dart:262:          durationSeconds: message.voiceNoteDurationSeconds ?? 0,
packages/lib_core/lib/src/components/chat/chat_bubble.dart:317:      mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/chat/chat_bubble.dart:364:    final m = dt.minute.toString().padLeft(2, '0');
packages/lib_core/lib/src/components/chat/chat_screen.dart:10:// injected via parameters — the consuming app (customer_app) wires up the
packages/lib_core/lib/src/components/chat/chat_screen.dart:46:/// does NOT directly depend on Firestore or Riverpod. The consuming
packages/lib_core/lib/src/components/chat/chat_screen.dart:109:  /// The voice note ID currently controlled by the consuming app.
packages/lib_core/lib/src/components/chat/chat_screen.dart:163:        _scrollController.position.minScrollExtent + 50) {
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:12://   - Original price (strikethrough) + proposed price (prominent)
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:83:        mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:110:              // Proposed price (prominent)
packages/lib_core/lib/src/components/chat/price_proposal_bubble.dart:167:        mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/voice_note_player.dart:11:// consuming screen (which holds the AudioPlayer instance).
packages/lib_core/lib/src/components/voice_note_player.dart:22:/// [onPlayPause] is called when the user taps play/pause — the consuming
packages/lib_core/lib/src/components/voice_note_player.dart:26:  final int durationSeconds;
packages/lib_core/lib/src/components/voice_note_player.dart:41:  /// Optional controlled playing state from the consuming app.
packages/lib_core/lib/src/components/voice_note_player.dart:46:    required this.durationSeconds,
packages/lib_core/lib/src/components/voice_note_player.dart:77:    // Elder tier: inflate tap target to 56dp minimum
packages/lib_core/lib/src/components/voice_note_player.dart:87:      mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/voice_note_player.dart:134:          _formatDuration(widget.durationSeconds),
packages/lib_core/lib/src/components/yugma_alert_dialog.dart:92:            minimumSize: Size(0, theme.tapTargetMin),
packages/lib_core/lib/src/components/yugma_empty_state.dart:35:          mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/components/yugma_empty_state.dart:72:                  minimumSize: Size(0, theme.tapTargetMin),
packages/lib_core/lib/src/components/yugma_error_banner.dart:22:          mainAxisSize: MainAxisSize.min,
packages/lib_core/lib/src/feature_flags/kill_switch_listener.dart:7:// end-to-end. That's tighter than Remote Config's 1-hour minimum fetch
packages/lib_core/lib/src/feature_flags/remote_config_loader.dart:61:        // 1 hour minimum between fetches in production. In debug, fetch every time.
packages/lib_core/lib/src/feature_flags/remote_config_loader.dart:62:        minimumFetchInterval: const Duration(hours: 1),
packages/lib_core/lib/src/feature_flags/runtime_feature_flags.dart:5:// Unlike Remote Config (which polls with a 1-hour minimum fetch interval),
packages/lib_core/lib/src/feature_flags/runtime_feature_flags.dart:10:// the admin SDK. Client writes are denied at the rule layer (firestore.rules
packages/lib_core/lib/src/locale/strings_base.dart:12://   - Domain-grounded enum naming: the methods reference `bhaiya`,
packages/lib_core/lib/src/locale/strings_base.dart:267:  /// OTP framing — reframes OTP as shopkeeper-need, not app-distrust.
packages/lib_core/lib/src/locale/strings_base.dart:388:  /// Udhaar reminder push notification body with parameter.
packages/lib_core/lib/src/locale/strings_base.dart:390:  String udhaarReminderPush(int amount);
packages/lib_core/lib/src/locale/strings_base.dart:519:  // §16 — S4.10 Udhaar reminder affordances (UX Spec §5.5 #48–50)
packages/lib_core/lib/src/locale/strings_base.dart:522:  /// Per-ledger reminder opt-in toggle — bhaiya-authored question.
packages/lib_core/lib/src/locale/strings_base.dart:523:  String get udhaarReminderOptInPrompt;
packages/lib_core/lib/src/locale/strings_base.dart:525:  /// Reminder count badge with parameter — "Reminded: {count}/3".
packages/lib_core/lib/src/locale/strings_base.dart:526:  String udhaarReminderCountBadge(int count);
packages/lib_core/lib/src/locale/strings_base.dart:529:  String get udhaarReminderCadencePrompt;
packages/lib_core/lib/src/locale/strings_base.dart:547:  /// Time estimate with minutes parameter.
packages/lib_core/lib/src/locale/strings_base.dart:850:  /// "At least 5 seconds" minimum duration warning.
packages/lib_core/lib/src/locale/strings_base.dart:1030:  /// Reminders sent count: "N रिमाइंडर भेजे गए"
packages/lib_core/lib/src/locale/strings_base.dart:1031:  String udhaarRemindersSentCount(int count);
packages/lib_core/lib/src/locale/strings_en.dart:323:  String get emptyOrdersList => 'First order coming soon.';
packages/lib_core/lib/src/locale/strings_en.dart:338:  String udhaarReminderPush(int amount) =>
packages/lib_core/lib/src/locale/strings_en.dart:379:      '(usually within 1–2 minutes). Wait a moment, then sign in again. '
packages/lib_core/lib/src/locale/strings_en.dart:461:  // ---- §16 S4.10 Udhaar reminder affordances ----
packages/lib_core/lib/src/locale/strings_en.dart:464:  String get udhaarReminderOptInPrompt => 'Should I remind this customer?';
packages/lib_core/lib/src/locale/strings_en.dart:467:  String udhaarReminderCountBadge(int count) => 'Reminded: $count/3';
packages/lib_core/lib/src/locale/strings_en.dart:470:  String get udhaarReminderCadencePrompt =>
packages/lib_core/lib/src/locale/strings_en.dart:471:      'After how many days should I remind?';
packages/lib_core/lib/src/locale/strings_en.dart:488:  String todaysTaskMinutes(int n) => '$n min';
packages/lib_core/lib/src/locale/strings_en.dart:949:  String udhaarRemindersSentCount(int count) =>
packages/lib_core/lib/src/locale/strings_en.dart:950:      '$count ${count == 1 ? 'reminder' : 'reminders'} sent';
packages/lib_core/lib/src/locale/strings_hi.dart:343:  String udhaarReminderPush(int amount) =>
packages/lib_core/lib/src/locale/strings_hi.dart:465:  // ---- §16 S4.10 Udhaar reminder affordances ----
packages/lib_core/lib/src/locale/strings_hi.dart:468:  String get udhaarReminderOptInPrompt => 'क्या मैं इस ग्राहक को याद दिलाऊँ?';
packages/lib_core/lib/src/locale/strings_hi.dart:471:  String udhaarReminderCountBadge(int count) => 'याद दिलाया गया: $count/3';
packages/lib_core/lib/src/locale/strings_hi.dart:474:  String get udhaarReminderCadencePrompt => 'कितने दिन बाद याद दिलाना है?';
packages/lib_core/lib/src/locale/strings_hi.dart:951:  String udhaarRemindersSentCount(int count) => '$count रिमाइंडर भेजे गए';
packages/lib_core/lib/src/models/curated_shortlist.dart:22:/// AC #1 + UX Spec v1.1 §5.5 rows #3-5. Domain-grounded naming — NOT
packages/lib_core/lib/src/models/curated_shortlist.dart:38:  /// buyer). Honest framing per Maya's reframe.
packages/lib_core/lib/src/models/customer_memory.dart:76:    /// Preferred price range — minimum (INR).
packages/lib_core/lib/src/models/inventory_sku.dart:33:  /// Modular / knock-down wardrobes (laminate or ply construction).
packages/lib_core/lib/src/models/inventory_sku.dart:60:  /// Ply / laminate construction — modular, lighter, budget-friendly.
packages/lib_core/lib/src/models/inventory_sku.dart:61:  @JsonValue('ply_laminate')
packages/lib_core/lib/src/models/inventory_sku.dart:62:  plyLaminate,
packages/lib_core/lib/src/models/inventory_sku.dart:94:    /// shopkeeper's own naming. Customer app shows THIS as the dominant
packages/lib_core/lib/src/models/inventory_sku.dart:134:    /// Occasion tags determining which curated shortlists this SKU
packages/lib_core/lib/src/models/inventory_sku.dart:155:  /// false, the B1.5 UI shows a "जल्द ही असली रूप" (real form coming soon)
packages/lib_core/lib/src/models/message.dart:48:/// are not generic "user / admin" values; they are the specific roles in a
packages/lib_core/lib/src/models/message.dart:72:  /// Cloud Function-authored system message (state changes, reminders).
packages/lib_core/lib/src/models/operator.dart:25:/// An operator's role in the shop family. Per SAD §5 canonical naming.
packages/lib_core/lib/src/models/operator.dart:27:/// Domain-grounded vocabulary (NOT generic "admin / manager / user"):
packages/lib_core/lib/src/models/udhaar_ledger.dart:5:// the v1.0.4 RBI guardrail fields (Fn 3 reminder constraints).
packages/lib_core/lib/src/models/udhaar_ledger.dart:51:    /// Whether the shopkeeper has explicitly opted in to sending reminders

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart | Select-Object -First 220 | ForEach-Object {"{0,4}: {1}" -f ($global:vr=$global:vr+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 527ms:
   1: // =============================================================================
   2: // VoiceRecorderWidget â€” shared recording UI for B1.6 + B1.7.
   3: //
   4: // B1.6 AC #1: press to record, release to stop
   5: // B1.6 AC #2: 5s min, 60s max
   6: // B1.6 AC #3: send / re-record / cancel buttons
   7: // B1.6 AC #7: waveform + duration counter
   8: // Edge #1: mic permission prompt in Hindi
   9: // Edge #3: auto-stop at 60s
  10: //
  11: // Returns recorded bytes + duration via callback. Caller handles upload.
  12: // =============================================================================
  13: 
  14: import 'dart:async';
  15: import 'dart:io';
  16: 
  17: import 'package:flutter/material.dart';
  18: import 'package:flutter/services.dart';
  19: import 'package:lib_core/lib_core.dart';
  20: import 'package:path_provider/path_provider.dart';
  21: import 'package:record/record.dart';
  22: 
  23: /// Result of a voice recording session.
  24: class VoiceRecordingResult {
  25:   const VoiceRecordingResult({
  26:     required this.bytes,
  27:     required this.durationSeconds,
  28:   });
  29: 
  30:   final List<int> bytes;
  31:   final int durationSeconds;
  32: }
  33: 
  34: /// Shared voice recorder widget. Used by B1.6 (SKU) and B1.7 (chat).
  35: class VoiceRecorderWidget extends StatefulWidget {
  36:   const VoiceRecorderWidget({
  37:     super.key,
  38:     required this.onSend,
  39:     required this.onCancel,
  40:     this.strings = const AppStringsHi(),
  41:   });
  42: 
  43:   /// Called when the user taps "send" with the recorded audio.
  44:   final void Function(VoiceRecordingResult result) onSend;
  45: 
  46:   /// Called when the user cancels recording.
  47:   final VoidCallback onCancel;
  48: 
  49:   /// Locale strings for UI labels.
  50:   final AppStrings strings;
  51: 
  52:   @override
  53:   State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
  54: }
  55: 
  56: class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget> {
  57:   final _recorder = AudioRecorder();
  58:   Timer? _timer;
  59:   int _elapsedSeconds = 0;
  60:   bool _isRecording = false;
  61:   bool _hasRecording = false;
  62:   String? _filePath;
  63:   bool _permissionDenied = false;
  64: 
  65:   @override
  66:   void dispose() {
  67:     _timer?.cancel();
  68:     _recorder.dispose();
  69:     // Clean up temp file
  70:     if (_filePath != null) {
  71:       File(_filePath!).delete().catchError((Object _) => File(''));
  72:     }
  73:     super.dispose();
  74:   }
  75: 
  76:   Future<void> _startRecording() async {
  77:     HapticFeedback.lightImpact();
  78:     final hasPermission = await _recorder.hasPermission();
  79:     if (!hasPermission) {
  80:       setState(() => _permissionDenied = true);
  81:       return;
  82:     }
  83: 
  84:     final dir = await getTemporaryDirectory();
  85:     final path =
  86:         '${dir.path}/voice_note_${DateTime.now().millisecondsSinceEpoch}.m4a';
  87: 
  88:     await _recorder.start(
  89:       const RecordConfig(
  90:         encoder: AudioEncoder.aacLc,
  91:         bitRate: 128000,
  92:         sampleRate: 44100,
  93:       ),
  94:       path: path,
  95:     );
  96: 
  97:     setState(() {
  98:       _isRecording = true;
  99:       _elapsedSeconds = 0;
 100:       _filePath = path;
 101:       _permissionDenied = false;
 102:     });
 103: 
 104:     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
 105:       setState(() => _elapsedSeconds++);
 106:       // B1.6 edge #3: auto-stop at 60s
 107:       if (_elapsedSeconds >= 60) {
 108:         _stopRecording();
 109:       }
 110:     });
 111:   }
 112: 
 113:   Future<void> _stopRecording() async {
 114:     _timer?.cancel();
 115:     final path = await _recorder.stop();
 116: 
 117:     setState(() {
 118:       _isRecording = false;
 119:       _hasRecording = path != null && _elapsedSeconds >= 5;
 120:       if (path != null) _filePath = path;
 121:     });
 122:   }
 123: 
 124:   Future<void> _send() async {
 125:     if (_filePath == null) return;
 126:     final file = File(_filePath!);
 127:     if (!await file.exists()) return;
 128: 
 129:     final bytes = await file.readAsBytes();
 130:     widget.onSend(VoiceRecordingResult(
 131:       bytes: bytes,
 132:       durationSeconds: _elapsedSeconds,
 133:     ));
 134:   }
 135: 
 136:   Future<void> _reRecord() async {
 137:     // Delete old file
 138:     if (_filePath != null) {
 139:       File(_filePath!).delete().catchError((Object _) => File(''));
 140:     }
 141:     setState(() {
 142:       _hasRecording = false;
 143:       _elapsedSeconds = 0;
 144:     });
 145:     await _startRecording();
 146:   }
 147: 
 148:   @override
 149:   Widget build(BuildContext context) {
 150:     // Edge #1: mic permission denied
 151:     if (_permissionDenied) {
 152:       return Container(
 153:         padding: const EdgeInsets.all(YugmaSpacing.s4),
 154:         child: Column(
 155:           mainAxisSize: MainAxisSize.min,
 156:           children: [
 157:             Icon(Icons.mic_off, color: YugmaColors.commit, size: 40),
 158:             const SizedBox(height: YugmaSpacing.s2),
 159:             Text(
 160:               widget.strings.micPermissionNeeded,
 161:               textAlign: TextAlign.center,
 162:               style: TextStyle(
 163:                 fontFamily: YugmaFonts.devaBody,
 164:                 fontSize: YugmaTypeScale.body,
 165:                 color: YugmaColors.textPrimary,
 166:               ),
 167:             ),
 168:             const SizedBox(height: YugmaSpacing.s3),
 169:             TextButton(
 170:               onPressed: widget.onCancel,
 171:               child: Text(widget.strings.voiceGoBack),
 172:             ),
 173:           ],
 174:         ),
 175:       );
 176:     }
 177: 
 178:     return Container(
 179:       padding: const EdgeInsets.all(YugmaSpacing.s4),
 180:       child: Column(
 181:         mainAxisSize: MainAxisSize.min,
 182:         children: [
 183:           // Duration counter
 184:           Text(
 185:             _formatDuration(_elapsedSeconds),
 186:             style: TextStyle(
 187:               fontFamily: YugmaFonts.mono,
 188:               fontSize: YugmaTypeScale.display,
 189:               fontWeight: FontWeight.w700,
 190:               color:
 191:                   _isRecording ? YugmaColors.commit : YugmaColors.textPrimary,
 192:             ),
 193:           ),
 194:           const SizedBox(height: YugmaSpacing.s2),
 195: 
 196:           // Minimum duration hint
 197:           if (_isRecording && _elapsedSeconds < 5)
 198:             Text(
 199:               widget.strings.voiceMinDuration,
 200:               style: TextStyle(
 201:                 fontFamily: YugmaFonts.devaBody,
 202:                 fontSize: YugmaTypeScale.caption,
 203:                 color: YugmaColors.textMuted,
 204:               ),
 205:             ),
 206: 
 207:           // Recording indicator
 208:           if (_isRecording)
 209:             Padding(
 210:               padding: const EdgeInsets.symmetric(vertical: YugmaSpacing.s3),
 211:               child: Row(
 212:                 mainAxisAlignment: MainAxisAlignment.center,
 213:                 children: [
 214:                   Container(
 215:                     width: 12,
 216:                     height: 12,
 217:                     decoration: BoxDecoration(
 218:                       shape: BoxShape.circle,
 219:                       color: YugmaColors.commit,
 220:                     ),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/voice/voice_recorder_widget.dart | Select-Object -Skip 220 -First 100 | ForEach-Object {"{0,4}: {1}" -f ($global:vr2=220+($global:vr2c=$global:vr2c+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 656ms:
 221:                   ),
 222:                   const SizedBox(width: YugmaSpacing.s2),
 223:                   Text(
 224:                     widget.strings.voiceRecordingInProgress,
 225:                     style: TextStyle(
 226:                       fontFamily: YugmaFonts.devaBody,
 227:                       fontSize: YugmaTypeScale.body,
 228:                       color: YugmaColors.commit,
 229:                     ),
 230:                   ),
 231:                 ],
 232:               ),
 233:             ),
 234: 
 235:           const SizedBox(height: YugmaSpacing.s4),
 236: 
 237:           // Buttons
 238:           if (!_isRecording && !_hasRecording) ...[
 239:             // Not started â€” show record button
 240:             SizedBox(
 241:               width: 80,
 242:               height: 80,
 243:               child: ElevatedButton(
 244:                 onPressed: _startRecording,
 245:                 style: ElevatedButton.styleFrom(
 246:                   backgroundColor: YugmaColors.commit,
 247:                   shape: const CircleBorder(),
 248:                 ),
 249:                 child:
 250:                     Icon(Icons.mic, color: YugmaColors.textOnPrimary, size: 36),
 251:               ),
 252:             ),
 253:             const SizedBox(height: YugmaSpacing.s2),
 254:             TextButton(
 255:               onPressed: widget.onCancel,
 256:               child: Text(
 257:                 widget.strings.voiceCancel,
 258:                 style: TextStyle(
 259:                   fontFamily: YugmaFonts.devaBody,
 260:                   color: YugmaColors.textMuted,
 261:                 ),
 262:               ),
 263:             ),
 264:           ] else if (_isRecording) ...[
 265:             // Recording â€” show stop button
 266:             SizedBox(
 267:               width: 80,
 268:               height: 80,
 269:               child: ElevatedButton(
 270:                 onPressed: _elapsedSeconds >= 5 ? _stopRecording : null,
 271:                 style: ElevatedButton.styleFrom(
 272:                   backgroundColor: _elapsedSeconds >= 5
 273:                       ? YugmaColors.primary
 274:                       : YugmaColors.divider,
 275:                   shape: const CircleBorder(),
 276:                 ),
 277:                 child: Icon(Icons.stop,
 278:                     color: YugmaColors.textOnPrimary, size: 36),
 279:               ),
 280:             ),
 281:           ] else if (_hasRecording) ...[
 282:             // B1.6 AC #3: send / re-record / cancel
 283:             Row(
 284:               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
 285:               children: [
 286:                 // Re-record
 287:                 Column(
 288:                   children: [
 289:                     IconButton(
 290:                       onPressed: _reRecord,
 291:                       icon: Icon(Icons.refresh,
 292:                           color: YugmaColors.textSecondary, size: 28),
 293:                     ),
 294:                     Text(
 295:                       widget.strings.voiceReRecord,
 296:                       style: TextStyle(
 297:                         fontFamily: YugmaFonts.devaBody,
 298:                         fontSize: YugmaTypeScale.caption,
 299:                         color: YugmaColors.textSecondary,
 300:                       ),
 301:                     ),
 302:                   ],
 303:                 ),
 304:                 // Send
 305:                 SizedBox(
 306:                   width: 72,
 307:                   height: 72,
 308:                   child: ElevatedButton(
 309:                     onPressed: _send,
 310:                     style: ElevatedButton.styleFrom(
 311:                       backgroundColor: YugmaColors.primary,
 312:                       shape: const CircleBorder(),
 313:                     ),
 314:                     child: Icon(Icons.send,
 315:                         color: YugmaColors.textOnPrimary, size: 28),
 316:                   ),
 317:                 ),
 318:                 // Cancel
 319:                 Column(
 320:                   children: [

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/voice_note.dart | Select-Object -First 150 | ForEach-Object {"{0,4}: {1}" -f ($global:vn=$global:vn+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 603ms:
   1: // =============================================================================
   2: // VoiceNote â€” Freezed model for /shops/{shopId}/voiceNotes/{voiceNoteId}.
   3: //
   4: // Schema per SAD Â§5 VoiceNote entity. VoiceNote is the core Bharosa pillar
   5: // primitive â€” every voice-note-enabled screen (B1.2 landing greeting, B1.5
   6: // SKU detail, B1.7 chat reply, B1.8 greeting update, B1.10 away banner)
   7: // references these documents.
   8: //
   9: // **Audio file location:** Firebase Storage at
  10: //   gs://yugma-dukaan-{env}.appspot.com/shops/{shopId}/voice_notes/{voiceNoteId}.m4a
  11: // Uploaded via MediaStore.uploadVoiceNote (Phase 1.1). The Firestore doc
  12: // itself holds ONLY metadata â€” the audio bytes are in Storage.
  13: // =============================================================================
  14: 
  15: import 'package:freezed_annotation/freezed_annotation.dart';
  16: 
  17: part 'voice_note.freezed.dart';
  18: part 'voice_note.g.dart';
  19: 
  20: /// The types of thing a voice note can be attached to â€” per SAD Â§5 schema.
  21: enum VoiceNoteAttachment {
  22:   /// Attached to an InventorySku document (played inline in B1.5).
  23:   @JsonValue('sku')
  24:   sku,
  25: 
  26:   /// Attached to a Project â€” shopkeeper's voice reply in a Project chat
  27:   /// thread (B1.7). Also references the Project via messages sub-sub-
  28:   /// collection.
  29:   @JsonValue('project')
  30:   project,
  31: 
  32:   /// Attached to a specific customer â€” the shopkeeper's voice memo ABOUT
  33:   /// this customer (stored in customer_memory). Not a chat message.
  34:   @JsonValue('customer')
  35:   customer,
  36: 
  37:   /// Attached to the shop's presence status â€” "I'm at a wedding, back by
  38:   /// 6 PM" pre-recorded away voice notes (B1.10).
  39:   @JsonValue('absence_status')
  40:   absenceStatus,
  41: 
  42:   /// Attached to the shop's landing (the greeting voice note every
  43:   /// customer hears on first app open per B1.3).
  44:   @JsonValue('shop_landing')
  45:   shopLanding,
  46: }
  47: 
  48: /// The operator who recorded a voice note. Subset of [OperatorRole] â€” only
  49: /// `bhaiya` and `beta` record voice notes (munshi does not). Matches the
  50: /// SAD Â§5 VoiceNote.authorRole field constraint.
  51: enum VoiceNoteAuthorRole {
  52:   /// Sunil-bhaiya himself â€” the primary voice the customer expects to hear.
  53:   @JsonValue('bhaiya')
  54:   bhaiya,
  55: 
  56:   /// The son / nephew â€” secondary voice for routine notes when bhaiya
  57:   /// is away or busy.
  58:   @JsonValue('beta')
  59:   beta,
  60: }
  61: 
  62: /// The voice note metadata document.
  63: @freezed
  64: class VoiceNote with _$VoiceNote {
  65:   /// Construct a VoiceNote.
  66:   const factory VoiceNote({
  67:     required String voiceNoteId,
  68:     required String shopId,
  69: 
  70:     /// UID of the Operator who recorded it.
  71:     required String authorUid,
  72: 
  73:     /// Operator role at record time. Denormalized so the customer-side
  74:     /// render doesn't need a second read into the operators collection
  75:     /// just to show "à¤†à¤µà¤¾à¤œà¤¼: à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾" vs "à¤†à¤µà¤¾à¤œà¤¼: à¤†à¤¦à¤¿à¤¤à¥à¤¯ (à¤¬à¥‡à¤Ÿà¤¾)".
  76:     required VoiceNoteAuthorRole authorRole,
  77: 
  78:     /// Duration in seconds. PRD B1.6 AC #2 enforces [5, 60]. Stored up
  79:     /// front so the waveform player can render without loading the audio.
  80:     required int durationSeconds,
  81: 
  82:     /// Firebase Storage path (NOT a URL). Format:
  83:     ///   shops/{shopId}/voice_notes/{voiceNoteId}.m4a
  84:     /// Matches `MediaStore.uploadVoiceNote` path contract (Phase 1.1).
  85:     /// The download URL is resolved lazily via `MediaStore.getVoiceNoteUrl`.
  86:     required String audioStorageRef,
  87: 
  88:     /// Audio file size in bytes. Used for the S4.16 media-spend telemetry
  89:     /// tile + cost forecasting per ADR-014.
  90:     required int audioSizeBytes,
  91: 
  92:     /// What this voice note is attached to. Type-safe enum.
  93:     required VoiceNoteAttachment attachmentType,
  94: 
  95:     /// ID of the attached entity (SKU ID, Project ID, customer UID, etc.)
  96:     /// Resolution depends on [attachmentType].
  97:     required String attachmentRefId,
  98:     required DateTime recordedAt,
  99: 
 100:     /// Transcription of the voice note. NULL in v1 â€” deferred to v1.5+
 101:     /// per Brief Â§10 (STT is not free-tier-friendly in 2026).
 102:     String? transcript,
 103:   }) = _VoiceNote;
 104: 
 105:   /// JSON round-trip for Firestore serialization.
 106:   factory VoiceNote.fromJson(Map<String, dynamic> json) =>
 107:       _$VoiceNoteFromJson(json);
 108: 
 109:   const VoiceNote._();
 110: 
 111:   /// True iff duration is within the PRD B1.6 AC #2 bounds [5, 60]. Used
 112:   /// by the repo to double-check before writing, as a defense-in-depth
 113:   /// layer above the security rule.
 114:   bool get hasValidDuration => durationSeconds >= 5 && durationSeconds <= 60;
 115: 
 116:   /// True iff this voice note was recorded by Sunil-bhaiya himself (as
 117:   /// opposed to his beta). Used by the landing greeting UI to decide
 118:   /// whether to label as "à¤¸à¥à¤µà¤¾à¤—à¤¤ à¤¸à¤‚à¤¦à¥‡à¤¶" (if bhaiya) vs "à¤†à¤¦à¤¿à¤¤à¥à¤¯ à¤•à¤¾ à¤¸à¤‚à¤¦à¥‡à¤¶"
 119:   /// (if beta â€” in the absence-presence fallback per B1.10).
 120:   bool get isByBhaiya => authorRole == VoiceNoteAuthorRole.bhaiya;
 121: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content functions/src/update_message_preview.ts | Select-Object -First 260 | ForEach-Object {"{0,4}: {1}" -f ($global:ump=$global:ump+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 549ms:
   1: // =============================================================================
   2: // updateMessagePreview â€” Phase 7 chat preview Cloud Function migration.
   3: //
   4: // Firestore-trigger CF on
   5: //   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
   6: // that:
   7: //   1. Derives a message preview by message type (text / voice_note /
   8: //      system / price_proposal).
   9: //   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
  10: //      and the chatThread doc in one batch.
  11: //   3. Increments the recipient-side unread counter on the chatThread doc:
  12: //        - authorRole == 'customer' â†’ unreadCountForShopkeeper += 1
  13: //        - authorRole in {bhaiya, beta, munshi} â†’ unreadCountForCustomer += 1
  14: //        - unknown / missing authorRole â†’ log warning, do not increment.
  15: //
  16: // **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
  17: // at-least-once. The preview field writes are last-write-wins â€” safe to
  18: // retry. The unread-count increment is NOT idempotent â€” a retry will
  19: // double-increment. Phase 7 explicitly accepts this best-effort behavior
  20: // because either side opening the chat thread resets the count via the
  21: // existing ChatThreadParticipantPatch flow. Real idempotency (a
  22: // processed-events marker doc + transactional create) is queued for
  23: // Phase 9+.
  24: //
  25: // **Preview ordering caveat (Codex r1 #2 â€” accepted, queued for Phase 9+):**
  26: // Under concurrent or retried events, an older message's CF can run AFTER
  27: // a newer message's CF and overwrite the newer preview / lastMessageAt
  28: // values. The plan accepts this best-effort behavior because it self-heals
  29: // on the next message (the next CF call writes the actual newest preview).
  30: // Real ordering guarantees require a transactional read of stored
  31: // lastMessageAt + compare with message.sentAt before write â€” same Phase
  32: // 9+ slice as the idempotency marker.
  33: //
  34: // **Parent existence (Codex r1 #1 â€” fixed):** uses batch.update (NOT
  35: // batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
  36: // fails with NOT_FOUND if the parent doc does not exist, which is caught
  37: // and logged as a warn. Without this, set+merge would CREATE a malformed
  38: // chatThread doc (preview/unread fields only, no customerUid / shopId /
  39: // projectId), causing customer reads to be denied permanently.
  40: //
  41: // **Trusted unread routing (Codex r2 #1 â€” fixed):** the recipient-side
  42: // unread field is derived by comparing the trust-bound authorUid (the
  43: // message-create rule binds `request.resource.data.authorUid ==
  44: // request.auth.uid` per firestore.rules:784) with the parent thread's
  45: // `customerUid`. The previous form used the message's `authorRole` field,
  46: // which is NOT securely bound by the message-create rule and which the
  47: // price-acceptance flow legitimately writes as `'system'` with the
  48: // customer's authorUid â€” both cases would have routed the unread to the
  49: // wrong side. The new derivation is symmetric: authorUid == customerUid
  50: // â†’ customer message â†’ shopkeeper unread; otherwise â†’ operator message
  51: // â†’ customer unread.
  52: //
  53: // **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
  54: // packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier drafts
  55: // of the rules included a phantom `unreadCountForOperator` field with no
  56: // model attribute; cleanup of that residue is queued separately.
  57: //
  58: // Phase 7 deploy ordering (CRITICAL):
  59: //   PR 7a: this CF + tests + index export (deploy + verify on staging)
  60: //   PR 7b: remove the existing client-side write in
  61: //          apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
  62: //   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
  63: //          allowlist in firestore.rules
  64: // 7a â†’ 7b â†’ 7c. Each as its own PR with its own Codex review.
  65: // =============================================================================
  66: 
  67: import * as admin from 'firebase-admin';
  68: import {
  69:   FirestoreEvent,
  70:   onDocumentCreated,
  71:   QueryDocumentSnapshot,
  72: } from 'firebase-functions/v2/firestore';
  73: import { logger } from 'firebase-functions/v2';
  74: 
  75: const PREVIEW_MAX_CHARS = 80;
  76: 
  77: type MessageEvent = FirestoreEvent<
  78:   QueryDocumentSnapshot | undefined,
  79:   { shopId: string; threadId: string; messageId: string }
  80: >;
  81: 
  82: /// Pure helper â€” exposed for unit testing.
  83: ///
  84: /// Phase 7a r5 (Codex r5 #1): guards every read against the message
  85: /// document with typeof checks. Message docs are client-created and the
  86: /// create rule only enforces authorUid + thread membership â€” fields like
  87: /// `textBody`, `type`, `proposedPrice` are NOT shape-validated by the
  88: /// rule layer. A malformed write (e.g. textBody set to a Map) would
  89: /// previously have either crashed `substring` or written a non-string
  90: /// preview into the project doc via the Admin SDK.
  91: export function derivePreview(message: Record<string, unknown>): string {
  92:   const type = typeof message.type === 'string' ? message.type : undefined;
  93:   switch (type) {
  94:     case 'voice_note':
  95:       return 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ';
  96:     case 'price_proposal': {
  97:       const rawPrice = message.proposedPrice;
  98:       if (typeof rawPrice === 'number' && Number.isFinite(rawPrice)) {
  99:         return `à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ: â‚¹${rawPrice.toLocaleString('en-IN')}`;
 100:       }
 101:       return 'à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ';
 102:     }
 103:     case 'text':
 104:     case 'system':
 105:     default: {
 106:       const text =
 107:         typeof message.textBody === 'string' ? message.textBody : '';
 108:       if (text.length > PREVIEW_MAX_CHARS) {
 109:         return `${text.substring(0, PREVIEW_MAX_CHARS)}â€¦`;
 110:       }
 111:       return text || 'à¤¨à¤¯à¤¾ à¤¸à¤‚à¤¦à¥‡à¤¶';
 112:     }
 113:   }
 114: }
 115: 
 116: /// Exported for unit testing â€” allows the test suite to invoke the handler
 117: /// directly with a mocked admin.firestore() and a constructed event.
 118: export async function handleMessageCreate(event: MessageEvent): Promise<void> {
 119:   const snap = event.data;
 120:   if (!snap) {
 121:     logger.warn('updateMessagePreview: no snapshot in event');
 122:     return;
 123:   }
 124:   const message = snap.data();
 125:   const { shopId, threadId, messageId } = event.params;
 126: 
 127:   const preview = derivePreview(message);
 128:   // Trust anchor: rule layer binds `request.resource.data.authorUid ==
 129:   // request.auth.uid` on message create (firestore.rules:784).
 130:   const authorUid = message.authorUid as string | undefined;
 131: 
 132:   const db = admin.firestore();
 133:   const shopRef = db.collection('shops').doc(shopId);
 134:   // threadId == projectId (1:1 chat per project per PRD P2.4).
 135:   const projectRef = shopRef.collection('projects').doc(threadId);
 136:   const threadRef = shopRef.collection('chatThreads').doc(threadId);
 137: 
 138:   // Pre-batch read of the chatThread doc, for two reasons:
 139:   //   (a) Verify it exists â€” Codex Phase 7a r1 #1. If the thread parent
 140:   //       is absent, return early so we don't even try to write a preview
 141:   //       (the batch.update on a missing parent would NOT_FOUND below
 142:   //       anyway, but reading first lets us also guard the project doc
 143:   //       which lives under the same conceptual session).
 144:   //   (b) Read the trusted `customerUid` for unread routing â€” Codex
 145:   //       Phase 7a r2 #1. Compared against the message's authorUid to
 146:   //       decide which side's unread counter to increment.
 147:   // Read project + chatThread parents in parallel.
 148:   //   - Project doc verified (a) to exist, (b) Codex r4 #1: to actually be
 149:   //     owned by the same customer the thread claims. The chatThread
 150:   //     create rule only enforces `customerUid == auth.uid`, NOT that the
 151:   //     threadId resolves to a project owned by that customer. So a
 152:   //     malicious customer could create chatThreads/{victimProjectId},
 153:   //     post a message, and trigger this Admin-SDK CF to overwrite the
 154:   //     victim's project preview. Verifying project.customerUid ==
 155:   //     thread.customerUid here closes that path defensively from the CF
 156:   //     side (the rule layer fix is queued for Phase 9+).
 157:   //   - chatThread doc read for the trusted customerUid (Codex r2 #1)
 158:   //     and for parent-existence (Codex r1 #1). If absent, project
 159:   //     update still flows (Codex r3 #1) so the first operator message
 160:   //     appears in the project list.
 161:   const [projectSnap, threadSnap] = await Promise.all([
 162:     projectRef.get(),
 163:     threadRef.get(),
 164:   ]);
 165: 
 166:   if (!projectSnap.exists) {
 167:     // Without a project, we can neither verify ownership nor write a
 168:     // project preview. Skip entirely.
 169:     logger.warn(
 170:       'updateMessagePreview: project parent missing, skipping',
 171:       { shopId, threadId, messageId },
 172:     );
 173:     return;
 174:   }
 175: 
 176:   const threadExists = threadSnap.exists;
 177:   const threadCustomerUid = threadExists
 178:     ? (threadSnap.data()?.customerUid as string | undefined)
 179:     : undefined;
 180:   const projectCustomerUid = projectSnap.data()?.customerUid as
 181:     | string
 182:     | undefined;
 183: 
 184:   // Codex r4 #1: refuse to update the project preview when the thread's
 185:   // customerUid does not match the project's customerUid. This is the
 186:   // cross-customer thread-spoofing defense.
 187:   if (threadExists && threadCustomerUid !== projectCustomerUid) {
 188:     logger.warn(
 189:       'updateMessagePreview: thread.customerUid does not match project.customerUid â€” refusing to update preview (cross-customer spoof attempt)',
 190:       {
 191:         shopId,
 192:         threadId,
 193:         messageId,
 194:         threadCustomerUid,
 195:         projectCustomerUid,
 196:       },
 197:     );
 198:     return;
 199:   }
 200: 
 201:   if (!threadExists) {
 202:     logger.warn(
 203:       'updateMessagePreview: chatThread parent missing, will update project preview only',
 204:       { shopId, threadId, messageId },
 205:     );
 206:   }
 207: 
 208:   // Recipient-side unread routing â€” derived from the rule-bound authorUid
 209:   // and the parent thread's customerUid (trusted comparison). authorRole
 210:   // is intentionally ignored; see the doc-comment above.
 211:   let unreadField:
 212:     | 'unreadCountForShopkeeper'
 213:     | 'unreadCountForCustomer'
 214:     | null = null;
 215:   if (authorUid && threadCustomerUid) {
 216:     if (authorUid === threadCustomerUid) {
 217:       // Customer wrote the message â€” shopkeeper-side unread increments.
 218:       unreadField = 'unreadCountForShopkeeper';
 219:     } else {
 220:       // Anyone other than the thread's customer (operator) â€” customer-side.
 221:       unreadField = 'unreadCountForCustomer';
 222:     }
 223:   } else {
 224:     logger.warn(
 225:       'updateMessagePreview: cannot derive unread field â€” authorUid or thread.customerUid missing',
 226:       {
 227:         shopId,
 228:         threadId,
 229:         messageId,
 230:         authorUidPresent: authorUid != null,
 231:         threadCustomerUidPresent: threadCustomerUid != null,
 232:       },
 233:     );
 234:   }
 235: 
 236:   const batch = db.batch();
 237:   const now = admin.firestore.FieldValue.serverTimestamp();
 238: 
 239:   // Codex r1 #1: use batch.update (NOT batch.set+merge). update fails with
 240:   // NOT_FOUND if the parent doc does not exist, which we catch below. set
 241:   // with merge:true would silently CREATE a malformed parent doc.
 242:   batch.update(projectRef, {
 243:     lastMessagePreview: preview,
 244:     lastMessageAt: now,
 245:     updatedAt: now,
 246:   });
 247: 
 248:   // Codex r3 #1: only enqueue the thread update if the thread doc exists.
 249:   // Skipping the thread write when missing avoids the batch-NOT_FOUND
 250:   // (which would also drop the project write because batch is atomic);
 251:   // the project write proceeds independently so the project/order list
 252:   // shows the first operator message even before the customer opens the
 253:   // chat (and creates the thread doc).
 254:   if (threadExists) {
 255:     const threadUpdate: Record<string, unknown> = {
 256:       lastMessagePreview: preview,
 257:       lastMessageAt: now,
 258:       updatedAt: now,
 259:     };
 260:     if (unreadField !== null) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/routes/router.dart | Select-Object -First 220 | ForEach-Object {"{0,4}: {1}" -f ($global:rr=$global:rr+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 511ms:
   1: // =============================================================================
   2: // Shopkeeper app router â€” GoRouter with auth-based routing.
   3: //
   4: // Flow per S4.1:
   5: //   / (boot splash) â†’ /sign-in (if not authenticated) â†’ /home (dashboard)
   6: //
   7: // S4.3 additions:
   8: //   /inventory â†’ inventory list with + FAB
   9: //   /inventory/create â†’ SKU creation form
  10: //
  11: // The router watches the OpsAuthController state and redirects accordingly:
  12: //   - loading â†’ boot splash
  13: //   - signedOut / unauthorized / permissionRevoked â†’ sign-in screen
  14: //   - authorized â†’ home dashboard
  15: // =============================================================================
  16: 
  17: import 'package:flutter/material.dart';
  18: import 'package:flutter_riverpod/flutter_riverpod.dart';
  19: import 'package:go_router/go_router.dart';
  20: import 'package:lib_core/lib_core.dart';
  21: 
  22: import '../features/auth/auth_controller.dart';
  23: import '../features/auth/sign_in_screen.dart';
  24: import '../features/dashboard/analytics_dashboard_screen.dart';
  25: import '../features/dashboard/home_dashboard.dart';
  26: import '../features/inventory/create_sku_screen.dart';
  27: import '../features/inventory/edit_sku_screen.dart';
  28: import '../features/inventory/inventory_list_screen.dart';
  29: import '../features/chat/shopkeeper_chat_screen.dart';
  30: import '../features/curation/curation_screen.dart';
  31: import '../features/inventory/golden_hour_capture_screen.dart';
  32: import '../features/presence/presence_toggle_screen.dart';
  33: import '../features/settings/settings_screen.dart';
  34: import '../features/settings/shop_deactivation_screen.dart';
  35: import '../features/orders/active_projects_screen.dart';
  36: import '../features/orders/project_detail_screen.dart';
  37: import '../features/udhaar/udhaar_detail_screen.dart';
  38: import '../features/udhaar/udhaar_list_screen.dart';
  39: import '../features/voice/greeting_management_screen.dart';
  40: 
  41: final shopkeeperRouterProvider = Provider<GoRouter>((ref) {
  42:   final authAsync = ref.watch(opsAuthControllerProvider);
  43: 
  44:   return GoRouter(
  45:     initialLocation: '/',
  46:     redirect: (context, state) {
  47:       final authState = authAsync.valueOrNull;
  48:       final isOnSignIn = state.matchedLocation == '/sign-in';
  49: 
  50:       // Still loading â€” stay on splash.
  51:       if (authAsync.isLoading || authState == null) {
  52:         if (authAsync.hasError) {
  53:           return isOnSignIn ? null : '/sign-in';
  54:         }
  55:         return state.matchedLocation == '/' ? null : '/';
  56:       }
  57: 
  58:       final isOnHome = state.matchedLocation == '/home';
  59: 
  60:       switch (authState.status) {
  61:         case OpsAuthStatus.loading:
  62:           return state.matchedLocation == '/' ? null : '/';
  63: 
  64:         case OpsAuthStatus.signedOut:
  65:         case OpsAuthStatus.unauthorized:
  66:         case OpsAuthStatus.permissionRevoked:
  67:           return isOnSignIn ? null : '/sign-in';
  68: 
  69:         case OpsAuthStatus.authorized:
  70:           // Bhaiya-only routes: settings, deactivation flow, and greeting
  71:           // management (B1.8 AC #5). beta / munshi are redirected to /home;
  72:           // the screens themselves also render an unauthorized view as a
  73:           // defence-in-depth layer.
  74:           if (state.matchedLocation.startsWith('/settings') ||
  75:               state.matchedLocation.startsWith('/deactivate') ||
  76:               state.matchedLocation.startsWith('/greeting')) {
  77:             final role = authState.operator?.role;
  78:             if (role != OperatorRole.bhaiya) return '/home';
  79:           }
  80: 
  81:           // Allow navigation to sub-routes when authorized.
  82:           if (isOnHome ||
  83:               state.matchedLocation.startsWith('/inventory') ||
  84:               state.matchedLocation.startsWith('/orders') ||
  85:               state.matchedLocation.startsWith('/udhaar') ||
  86:               state.matchedLocation.startsWith('/dashboard') ||
  87:               state.matchedLocation.startsWith('/greeting') ||
  88:               state.matchedLocation.startsWith('/curation') ||
  89:               state.matchedLocation.startsWith('/golden-hour') ||
  90:               state.matchedLocation.startsWith('/settings') ||
  91:               state.matchedLocation.startsWith('/deactivate') ||
  92:               state.matchedLocation.startsWith('/presence')) {
  93:             return null;
  94:           }
  95:           return '/home';
  96:       }
  97:     },
  98:     routes: <RouteBase>[
  99:       GoRoute(
 100:         path: '/',
 101:         builder: (context, state) => const _OpsBootSplash(),
 102:       ),
 103:       GoRoute(
 104:         path: '/sign-in',
 105:         builder: (context, state) => const OpsSignInScreen(),
 106:       ),
 107:       GoRoute(
 108:         path: '/home',
 109:         builder: (context, state) => const HomeDashboard(),
 110:       ),
 111:       // S4.6 â€” Active projects / orders list
 112:       GoRoute(
 113:         path: '/orders',
 114:         builder: (context, state) => const ActiveProjectsScreen(),
 115:         routes: <RouteBase>[
 116:           // S4.7 â€” Project detail
 117:           GoRoute(
 118:             path: ':projectId',
 119:             builder: (context, state) {
 120:               final projectId = state.pathParameters['projectId'];
 121:               if (projectId == null) {
 122:                 return const Scaffold(
 123:                     body: Center(child: Text('Missing route parameter')));
 124:               }
 125:               return ProjectDetailScreen(projectId: projectId);
 126:             },
 127:             routes: <RouteBase>[
 128:               // S4.8 â€” Shopkeeper chat
 129:               GoRoute(
 130:                 path: 'chat',
 131:                 builder: (context, state) {
 132:                   final projectId = state.pathParameters['projectId'];
 133:                   if (projectId == null) {
 134:                     return const Scaffold(
 135:                         body: Center(child: Text('Missing route parameter')));
 136:                   }
 137:                   return ShopkeeperChatScreen(projectId: projectId);
 138:                 },
 139:               ),
 140:             ],
 141:           ),
 142:         ],
 143:       ),
 144:       // S4.11 â€” Analytics dashboard
 145:       GoRoute(
 146:         path: '/dashboard',
 147:         builder: (context, state) => const AnalyticsDashboardScreen(),
 148:       ),
 149:       // S4.12 â€” Settings (bhaiya only)
 150:       GoRoute(
 151:         path: '/settings',
 152:         builder: (context, state) => const SettingsScreen(),
 153:       ),
 154:       // B1.9 â€” Presence status toggle
 155:       GoRoute(
 156:         path: '/presence',
 157:         builder: (context, state) => const PresenceToggleScreen(),
 158:       ),
 159:       // S4.19 â€” Shop deactivation flow
 160:       GoRoute(
 161:         path: '/deactivate',
 162:         builder: (context, state) => const ShopDeactivationScreen(),
 163:       ),
 164:       // S4.5 â€” Golden Hour photo capture
 165:       GoRoute(
 166:         path: '/golden-hour/:skuId',
 167:         builder: (context, state) {
 168:           final skuId = state.pathParameters['skuId'];
 169:           if (skuId == null) {
 170:             return const Scaffold(
 171:                 body: Center(child: Text('Missing route parameter')));
 172:           }
 173:           return GoldenHourCaptureScreen(
 174:             skuId: skuId,
 175:             skuName: state.uri.queryParameters['name'] ?? '',
 176:           );
 177:         },
 178:       ),
 179:       // B1.12 â€” Curation screen
 180:       GoRoute(
 181:         path: '/curation',
 182:         builder: (context, state) => const CurationScreen(),
 183:       ),
 184:       // B1.8 â€” Greeting voice note management (bhaiya only)
 185:       GoRoute(
 186:         path: '/greeting',
 187:         builder: (context, state) => const GreetingManagementScreen(),
 188:       ),
 189:       // S4.10 â€” Udhaar ledger management
 190:       GoRoute(
 191:         path: '/udhaar',
 192:         builder: (context, state) => const UdhaarListScreen(),
 193:         routes: <RouteBase>[
 194:           GoRoute(
 195:             path: ':ledgerId',
 196:             builder: (context, state) {
 197:               final ledgerId = state.pathParameters['ledgerId'];
 198:               if (ledgerId == null) {
 199:                 return const Scaffold(
 200:                     body: Center(child: Text('Missing route parameter')));
 201:               }
 202:               return UdhaarDetailScreen(ledgerId: ledgerId);
 203:             },
 204:           ),
 205:         ],
 206:       ),
 207:       GoRoute(
 208:         path: '/inventory',
 209:         builder: (context, state) => const InventoryListScreen(),
 210:         routes: <RouteBase>[
 211:           GoRoute(
 212:             path: 'create',
 213:             builder: (context, state) => const CreateSkuScreen(),
 214:           ),
 215:           // S4.4 â€” Edit existing SKU
 216:           GoRoute(
 217:             path: ':skuId',
 218:             builder: (context, state) {
 219:               final skuId = state.pathParameters['skuId'];
 220:               if (skuId == null) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/routes/router.dart | Select-Object -Skip 220 -First 100 | ForEach-Object {"{0,4}: {1}" -f ($global:rr2=220+($global:rr2c=$global:rr2c+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 527ms:
 221:                 return const Scaffold(
 222:                     body: Center(child: Text('Missing route parameter')));
 223:               }
 224:               return EditSkuScreen(skuId: skuId);
 225:             },
 226:           ),
 227:         ],
 228:       ),
 229:     ],
 230:   );
 231: });
 232: 
 233: /// Boot splash â€” shown while the auth state is being resolved.
 234: class _OpsBootSplash extends StatelessWidget {
 235:   const _OpsBootSplash();
 236: 
 237:   @override
 238:   Widget build(BuildContext context) {
 239:     return Scaffold(
 240:       backgroundColor: YugmaColors.background,
 241:       body: Center(
 242:         child: Column(
 243:           mainAxisAlignment: MainAxisAlignment.center,
 244:           children: [
 245:             Text(
 246:               const AppStringsHi().shopDisplayName,
 247:               style: TextStyle(
 248:                 fontFamily: YugmaFonts.devaDisplay,
 249:                 fontSize: YugmaTypeScale.display,
 250:                 height: YugmaLineHeights.tight,
 251:                 color: YugmaColors.primary,
 252:               ),
 253:             ),
 254:             const SizedBox(height: YugmaSpacing.s2),
 255:             Text(
 256:               'Ops',
 257:               style: TextStyle(
 258:                 fontFamily: YugmaFonts.enDisplay,
 259:                 fontSize: YugmaTypeScale.h3,
 260:                 fontStyle: FontStyle.italic,
 261:                 color: YugmaColors.textSecondary,
 262:               ),
 263:             ),
 264:             const SizedBox(height: YugmaSpacing.s8),
 265:             CircularProgressIndicator(
 266:               color: YugmaColors.primary,
 267:             ),
 268:           ],
 269:         ),
 270:       ),
 271:     );
 272:   }
 273: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart --version' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:39:32.836821Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.4 seconds
Output:
command timed out after 120412 milliseconds

 exited 124 in 120412ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Command dart | Format-List *' in C:\Alok\Business Projects\Almira-Project
 succeeded in 555ms:


HelpUri            : 
FileVersionInfo    : File:             C:\dev\flutter\bin\dart.bat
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
                     
Path               : C:\dev\flutter\bin\dart.bat
Extension          : .bat
Definition         : C:\dev\flutter\bin\dart.bat
Source             : C:\dev\flutter\bin\dart.bat
Version            : 0.0.0.0
Visibility         : Public
OutputType         : {System.String}
Name               : dart.bat
CommandType        : Application
ModuleName         : 
Module             : 
RemotingCapability : PowerShell
Parameters         : 
ParameterSets      : 




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path apps/shopkeeper_app/android/app/google-services.json; git status --short apps/shopkeeper_app/android/app/google-services.json; git check-ignore -v apps/shopkeeper_app/android/app/google-services.json apps/shopkeeper_app/android/app/google-services.dev.json' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:39:45.531963Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
True
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

 exited 1 in 516ms:
True
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git ls-files apps/shopkeeper_app/android/app/google-services.json; git check-ignore -v apps/shopkeeper_app/android/app/google-services.json' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:39:51.339553Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
apps/shopkeeper_app/android/app/google-services.json
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

 exited 1 in 475ms:
apps/shopkeeper_app/android/app/google-services.json
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/dashboard/nps_card.dart | Select-Object -First 160 | ForEach-Object {"{0,4}: {1}" -f ($global:nps=$global:nps+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 527ms:
   1: // =============================================================================
   2: // NpsCard â€” S4.17 AC #1â€“3: bi-weekly NPS prompt on the ops dashboard.
   3: //
   4: // AC #1: every 14 days of active use, show a non-intrusive card with
   5: //        1-10 rating + optional textarea. NOT a modal.
   6: // AC #2: writes feedback doc to shops/{shopId}/feedback/{id}
   7: // AC #3: dismissible with 7-day snooze.
   8: // Edge #1: first 14 days â†’ card not shown.
   9: // =============================================================================
  10: 
  11: import 'package:cloud_firestore/cloud_firestore.dart';
  12: import 'package:flutter/material.dart';
  13: import 'package:flutter_riverpod/flutter_riverpod.dart';
  14: import 'package:lib_core/lib_core.dart';
  15: import 'package:shared_preferences/shared_preferences.dart';
  16: 
  17: import '../auth/auth_controller.dart';
  18: 
  19: /// S4.17 â€” NPS survey card for the ops dashboard.
  20: class NpsCard extends ConsumerStatefulWidget {
  21:   const NpsCard({super.key});
  22: 
  23:   @override
  24:   ConsumerState<NpsCard> createState() => _NpsCardState();
  25: }
  26: 
  27: class _NpsCardState extends ConsumerState<NpsCard> {
  28:   int? _selectedScore;
  29:   final _textController = TextEditingController();
  30:   bool _submitted = false;
  31:   bool _dismissed = false;
  32:   bool _loading = true;
  33:   bool _shouldShow = false;
  34: 
  35:   @override
  36:   void initState() {
  37:     super.initState();
  38:     _checkShouldShow();
  39:   }
  40: 
  41:   @override
  42:   void dispose() {
  43:     _textController.dispose();
  44:     super.dispose();
  45:   }
  46: 
  47:   Future<void> _checkShouldShow() async {
  48:     final prefs = await SharedPreferences.getInstance();
  49:     final lastDismissed = prefs.getInt('nps_last_dismissed_ms') ?? 0;
  50:     final lastSubmitted = prefs.getInt('nps_last_submitted_ms') ?? 0;
  51: 
  52:     final now = DateTime.now().millisecondsSinceEpoch;
  53:     const fourteenDays = 14 * 24 * 60 * 60 * 1000;
  54:     const sevenDays = 7 * 24 * 60 * 60 * 1000;
  55: 
  56:     // AC #1: every 14 days since last submit
  57:     final dueSinceSubmit = (now - lastSubmitted) >= fourteenDays;
  58:     // AC #3: snooze for 7 days after dismiss
  59:     final snoozePassed = (now - lastDismissed) >= sevenDays;
  60: 
  61:     // Edge #1: check operator joined > 14 days ago
  62:     final op = ref.read(opsAuthControllerProvider).valueOrNull?.operator;
  63:     final joinedDaysAgo =
  64:         op != null ? DateTime.now().difference(op.joinedAt).inDays : 0;
  65: 
  66:     setState(() {
  67:       _shouldShow = dueSinceSubmit && snoozePassed && joinedDaysAgo >= 14;
  68:       _loading = false;
  69:     });
  70:   }
  71: 
  72:   Future<void> _submit() async {
  73:     if (_selectedScore == null) return;
  74: 
  75:     final authState = ref.read(opsAuthControllerProvider).valueOrNull;
  76:     final op = authState?.operator;
  77:     if (op == null) return;
  78: 
  79:     final shopId = ref.read(shopIdProviderProvider).shopId;
  80: 
  81:     // AC #2: write feedback document
  82:     await FirebaseFirestore.instance
  83:         .collection('shops')
  84:         .doc(shopId)
  85:         .collection('feedback')
  86:         .add(<String, dynamic>{
  87:       'type': 'shopkeeper_burnout_self_report',
  88:       'score': _selectedScore,
  89:       'textBody': _textController.text.trim(),
  90:       'authorUid': op.uid,
  91:       'authorRole': op.role.name,
  92:       'sampledAt': FieldValue.serverTimestamp(),
  93:     });
  94: 
  95:     final prefs = await SharedPreferences.getInstance();
  96:     await prefs.setInt(
  97:       'nps_last_submitted_ms',
  98:       DateTime.now().millisecondsSinceEpoch,
  99:     );
 100: 
 101:     setState(() => _submitted = true);
 102:   }
 103: 
 104:   Future<void> _dismiss() async {
 105:     final prefs = await SharedPreferences.getInstance();
 106:     await prefs.setInt(
 107:       'nps_last_dismissed_ms',
 108:       DateTime.now().millisecondsSinceEpoch,
 109:     );
 110:     setState(() => _dismissed = true);
 111:   }
 112: 
 113:   @override
 114:   Widget build(BuildContext context) {
 115:     if (_loading || !_shouldShow || _submitted || _dismissed) {
 116:       return const SizedBox.shrink();
 117:     }
 118: 
 119:     final strings = const AppStringsHi();
 120: 
 121:     return Container(
 122:       margin: const EdgeInsets.symmetric(
 123:         horizontal: YugmaSpacing.s4,
 124:         vertical: YugmaSpacing.s2,
 125:       ),
 126:       padding: const EdgeInsets.all(YugmaSpacing.s4),
 127:       decoration: BoxDecoration(
 128:         color: YugmaColors.surface,
 129:         borderRadius: BorderRadius.circular(YugmaRadius.lg),
 130:         border: Border.all(
 131:           color: YugmaColors.accent.withValues(alpha: 0.3),
 132:         ),
 133:         boxShadow: YugmaShadows.card,
 134:       ),
 135:       child: Column(
 136:         crossAxisAlignment: CrossAxisAlignment.start,
 137:         children: [
 138:           Row(
 139:             children: [
 140:               Expanded(
 141:                 child: Text(
 142:                   strings.npsCardHeadline,
 143:                   style: TextStyle(
 144:                     fontFamily: YugmaFonts.devaBody,
 145:                     fontSize: YugmaTypeScale.bodyLarge,
 146:                     fontWeight: FontWeight.w700,
 147:                     color: YugmaColors.textPrimary,
 148:                   ),
 149:                 ),
 150:               ),
 151:               // AC #3: dismiss button
 152:               InkWell(
 153:                 onTap: _dismiss,
 154:                 child: Text(
 155:                   strings.npsSnoozeLater,
 156:                   style: TextStyle(
 157:                     fontFamily: YugmaFonts.devaBody,
 158:                     fontSize: YugmaTypeScale.caption,
 159:                     color: YugmaColors.textMuted,
 160:                   ),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules | Select-Object -First 150 | ForEach-Object {"{0,4}: {1}" -f ($global:fh=$global:fh+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 519ms:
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
  36:     // Phase 5B: defensive read of the shopId custom claim.
  37:     //
  38:     // Firestore rules `Map.foo` member-access THROWS when the key is absent
  39:     // (per rules.Map docs); `Map.get('foo', default)` returns the default.
  40:     // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
  41:     // /projects create rule is documented as allowing them. Returning null
  42:     // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  43:     // anonymous users instead of erroring and forcing the rule into deny.
  44:     // No behavior change for authenticated callers (operator + phone-OTP).
  45:     function callerShopId() {
  46:       return request.auth.token.get('shopId', null);
  47:     }
  48: 
  49:     function callerRole() {
  50:       return request.auth.token.role;
  51:     }
  52: 
  53:     // True when the caller's shopId claim matches the target shopId, OR the
  54:     // caller is a customer (anonymous OR phone-verified) without a shopId
  55:     // claim. Customers are the documented missing-claim path: only operators
  56:     // (bhaiya/beta/munshi) receive a shopId custom claim â€” issued by
  57:     // provisionNewShop / signupNewOperator. Customers â€” both anonymous
  58:     // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
  59:     // they identify themselves via `customerUid == auth.uid` on the document
  60:     // itself, enforced by the per-collection rules above this layer.
  61:     //
  62:     // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
  63:     // gate the null-claim branch on isAnonymous(), closing the cross-tenant
  64:     // pollution path for non-anonymous-non-customer signed-in users.
  65:     //
  66:     // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
  67:     // without a claim. A returning customer who completed phone-OTP has
  68:     // sign_in_provider='phone' but still no shopId claim (no auth-flow
  69:     // code path issues one for customer UIDs); without this branch they
  70:     // were blocked from creating new drafts, chat threads, and decision
  71:     // circles. Google-signed callers without a shopId claim remain
  72:     // rejected â€” operators must have their claim provisioned before they
  73:     // reach a write rule.
  74:     function callerShopMatchesOrUnset(shopId) {
  75:       return callerShopId() == shopId
  76:           || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
  77:     }
  78: 
  79:     function isShopMember(shopId) {
  80:       return isSignedIn() && callerShopId() == shopId;
  81:     }
  82: 
  83:     function isShopOperator(shopId) {
  84:       return isShopMember(shopId) && isGoogleSignedIn() &&
  85:         (callerRole() == 'bhaiya'
  86:          || callerRole() == 'beta'
  87:          || callerRole() == 'munshi');
  88:     }
  89: 
  90:     // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
  91:     // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
  92:     // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
  93:     // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
  94:     // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
  95:     // with the same canonical names.
  96: 
  97:     function hasShopId(data) {
  98:       return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
  99:     }
 100: 
 101:     function shopIdMatches(shopId) {
 102:       return hasShopId(request.resource.data)
 103:           && request.resource.data.shopId == shopId;
 104:     }
 105: 
 106:     // App Check enforcement: callable Cloud Functions enforce it via
 107:     // `enforceAppCheck: true` in their onCall options (functions/src/
 108:     // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
 109:     // Storage, App Check enforcement must be toggled on in the Firebase
 110:     // Console (Project Settings â†’ App Check); the rule layer additionally
 111:     // gates writes via the shopId token claim issued through auth flows.
 112: 
 113:     // -------------------------------------------------------------------------
 114:     // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
 115:     // -------------------------------------------------------------------------
 116:     // Freezes ALL client writes as soon as shopLifecycle leaves "active".
 117:     // Reads continue so customers/operators can access their data during the
 118:     // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
 119:     // mutations while the shop is not active, including scoped deletion at
 120:     // retention expiry. Every allow create/update/delete below AND-gates on
 121:     // this helper per the non-optional I6.4 acceptance criterion.
 122: 
 123:     function shopIsWritable(shopId) {
 124:       return exists(/databases/$(database)/documents/shops/$(shopId))
 125:           && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
 126:     }
 127: 
 128:     // -------------------------------------------------------------------------
 129:     // Role helpers (Phase 6 addition â€” aligned with SAD Â§6 naming)
 130:     // -------------------------------------------------------------------------
 131: 
 132:     function isOperatorOf(shopId) {
 133:       return isShopOperator(shopId);
 134:     }
 135: 
 136:     function isCustomerOf(shopId) {
 137:       return isShopMember(shopId)
 138:           && (isAnonymous() || isPhoneVerified());
 139:     }
 140: 
 141:     // Yugma Labs platform admin â€” issued only via Admin SDK to Yugma engineers.
 142:     // Never issued to shop-level operators (bhaiya/beta/munshi).
 143:     // Required for cross-shop audit reads at /system/*.
 144:     //
 145:     // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
 146:     // Phase 5B's callerShopId â€” `request.auth.token.yugmaAdmin` THROWS on
 147:     // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
 148:     // short-circuit on the new project-revert audit read rule and on the
 149:     // pre-existing /system/audit_results read rules. Defensive Map.get()
 150:     // returns false safely for tokens without the claim. No behavior change

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart | Select-Object -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 702ms:
diff --git a/apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart b/apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart
index dc1bb86..6da67aa 100644
--- a/apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart
+++ b/apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart
@@ -11,6 +11,8 @@ import 'package:flutter/material.dart';
 import 'package:flutter_riverpod/flutter_riverpod.dart';
 import 'package:lib_core/lib_core.dart';
 
+import '../auth/auth_controller.dart';
+
 /// S4.19 — Shop deactivation flow.
 class ShopDeactivationScreen extends ConsumerStatefulWidget {
   const ShopDeactivationScreen({super.key});
@@ -35,6 +37,39 @@ class _ShopDeactivationScreenState
 
   @override
   Widget build(BuildContext context) {
+    // S4.19 bhaiya-only guard. The router redirects non-bhaiya operators to
+    // /home, but this defence-in-depth layer handles any residual edge case
+    // (deep link, state race) so a non-bhaiya operator never sees the
+    // deactivation flow UI.
+    final role =
+        ref.watch(opsAuthControllerProvider).valueOrNull?.operator?.role;
+    if (role != OperatorRole.bhaiya) {
+      return Scaffold(
+        backgroundColor: YugmaColors.background,
+        appBar: AppBar(
+          backgroundColor: YugmaColors.commit,
+          foregroundColor: YugmaColors.textOnPrimary,
+          title: Text(
+            const AppStringsHi().shopClosureSettingsOption,
+            style: TextStyle(
+              fontFamily: YugmaFonts.devaDisplay,
+              fontSize: YugmaTypeScale.h3,
+            ),
+          ),
+        ),
+        body: Center(
+          child: Text(
+            'यह पेज सिर्फ़ भैया के लिए है',
+            style: TextStyle(
+              fontFamily: YugmaFonts.devaBody,
+              fontSize: YugmaTypeScale.bodyLarge,
+              color: YugmaColors.textSecondary,
+            ),
+          ),
+        ),
+      );
+    }
+
     final strings = const AppStringsHi();
 
     return Scaffold(
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 54a445d999f177800e8c37779cb50b4fa524054a:storage.rules | Select-Object -First 60 | ForEach-Object {"{0,4}: {1}" -f ($global:bs=$global:bs+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 525ms:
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
  42:     // Mirrors the Firestore helper — freezes Storage writes when the shop is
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
  54:     // ---------- Voice notes (per SAD §11 ADR-006) ----------
  55:     // Path: /shops/{shopId}/voice_notes/{noteId}.aac
  56: 
  57:     match /shops/{shopId}/voice_notes/{noteId} {
  58:       allow read: if isShopMember(shopId);
  59:       allow write: if isShopOperator(shopId)
  60:                    && isReasonableSize()

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules | Select-Object -Skip 740 -First 130 | ForEach-Object {"{0,4}: {1}" -f ($global:ct=740+($global:ctc=$global:ctc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 621ms:
 741:                          && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
 742:                          && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
 743:                          && (
 744:                            // Same-state OR forward state transition through the
 745:                            // canonical state machine (excluding any â†’ draft).
 746:                            request.resource.data.state == resource.data.state
 747:                            || (isValidProjectStateTransition(
 748:                                  resource.data.state,
 749:                                  request.resource.data.state
 750:                                )
 751:                                && request.resource.data.state != 'draft')
 752:                            ||
 753:                            // Phase 6 revert path. Target state is 'draft'. Source
 754:                            // is enumerated explicitly â€” only states with semantic
 755:                            // operator-revertability. `cancelled` is terminal and
 756:                            // is intentionally excluded (Codex Phase 6 r1 #1):
 757:                            // a cancelled project that has no outgoing state-
 758:                            // machine transition should not be implicitly
 759:                            // resurrected via revert. Lifts the
 760:                            // isValidProjectStateTransition restriction so the
 761:                            // operator may revert from paid / delivering / closed
 762:                            // / awaiting_verification (which the helper alone
 763:                            // would block).
 764:                            //
 765:                            // Strict required fields:
 766:                            //   - revertedByUid == caller (audit identity)
 767:                            //   - revertReason present
 768:                            //   - amountReceivedByShop == 0   (Triple Zero reset)
 769:                            //   - paidAt / committedAt / deliveredAt / closedAt
 770:                            //     all == null
 771:                            // The audit row at /shops/{shopId}/system/
 772:                            // project_reverts/history/{auditId} is best-effort
 773:                            // (see that rule); rules cannot force its creation.
 774:                            (request.resource.data.state == 'draft'
 775:                             && resource.data.state in [
 776:                                  'negotiating', 'committed', 'paid',
 777:                                  'delivering', 'closed',
 778:                                  'awaiting_verification'
 779:                                ]
 780:                             && request.resource.data.revertedByUid == request.auth.uid
 781:                             // Phase 6 r3 (Codex r3 #2): revertReason must be a
 782:                             // non-empty string, not just present. The previous
 783:                             // `'revertReason' in request.resource.data` accepted
 784:                             // a null value AND let a stale revertReason from a
 785:                             // prior revert/recommit cycle satisfy the check
 786:                             // without the operator writing a fresh reason.
 787:                             // Rules cannot enforce "freshly written" cleanly,
 788:                             // but requiring `is string` + `size() > 0` rules
 789:                             // out null/empty/wrong-type values from REST
 790:                             // bypassers and matches what the Dart layer already
 791:                             // writes (always a non-empty string).
 792:                             && request.resource.data.revertReason is string
 793:                             && request.resource.data.revertReason.size() > 0
 794:                             && request.resource.data.amountReceivedByShop == 0
 795:                             && request.resource.data.paidAt == null
 796:                             && request.resource.data.committedAt == null
 797:                             && request.resource.data.deliveredAt == null
 798:                             && request.resource.data.closedAt == null
 799:                             // Phase 6 r2 (Codex r2 #1): customer-payment
 800:                             // metadata must also be cleared. Without this,
 801:                             // a draft inherits a stale paymentMethod /
 802:                             // customerVpa from a previous paid lifecycle
 803:                             // and the mark-paid flow's `?? 'cash'` fallback
 804:                             // applies it to a new payment.
 805:                             && request.resource.data.paymentMethod == null
 806:                             && request.resource.data.customerVpa == null)
 807:                          )
 808:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 809:                               // ProjectOperatorPatch fields
 810:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
 811:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
 812:                               'customerDisplayName', 'customerPhone', 'customerVpa',
 813:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
 814:                               'unreadCountForShopkeeper',
 815:                               // ProjectOperatorRevertPatch audit fields
 816:                               'revertedByUid', 'revertReason',
 817:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
 818:                               'updatedAt'
 819:                               // Phase 7c: lastMessagePreview / lastMessageAt
 820:                               // REMOVED from the operator allowlist. Those
 821:                               // fields are now system-owned and written
 822:                               // exclusively by the updateMessagePreview
 823:                               // Cloud Function via the Admin SDK (which
 824:                               // bypasses rules). PR 7a added the CF; PR 7b
 825:                               // removed the last client-side write in
 826:                               // shopkeeper_chat_screen.dart; this
 827:                               // tightening locks the rule layer to match
 828:                               // the new client trust surface.
 829:                             ]))
 830:                       );
 831: 
 832:         // Customers can delete their own DRAFT projects (removing last item).
 833:         // Non-draft projects are never deleted (audit trail requirement).
 834:         allow delete: if isSignedIn()
 835:                       && resource.data.customerUid == request.auth.uid
 836:                       && resource.data.state == 'draft';
 837:       }
 838: 
 839:       // ---------------------------------------------------------------------
 840:       // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
 841:       // 1:1 chat per project (threadId == projectId).
 842:       // Metadata doc: participantUids, unread counts, last message preview.
 843:       // ---------------------------------------------------------------------
 844: 
 845:       match /chatThreads/{threadId} {
 846:         // Read: customer reads their own thread via customerUid match (works for
 847:         // anonymous users who have no shopId claim); operators read all threads
 848:         // in their shop via isShopOperator (which checks the shopId token claim).
 849:         // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
 850:         // able to read shop A's threads before this fix.
 851:         allow get: if isSignedIn()
 852:                    && (
 853:                      (exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
 854:                       && (resource.data.customerUid == request.auth.uid
 855:                           || isShopOperator(shopId)))
 856:                      ||
 857:                      (!exists(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId))
 858:                       && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(threadId))
 859:                       && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(threadId)).data.customerUid == request.auth.uid)
 860:                    );
 861:         allow list: if isSignedIn() && isShopOperator(shopId);
 862: 
 863:         // Create: thread owner must be the caller; cross-shop callers blocked.
 864:         // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
 865:         allow create: if isSignedIn()
 866:                       && shopIdMatches(shopId)
 867:                       && shopIsWritable(shopId)
 868:                       && request.resource.data.customerUid == request.auth.uid
 869:                       && callerShopMatchesOrUnset(shopId);
 870: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules | Select-Object -Skip 860 -First 70 | ForEach-Object {"{0,4}: {1}" -f ($global:ct2=860+($global:ct2c=$global:ct2c+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 513ms:
 861:         allow list: if isSignedIn() && isShopOperator(shopId);
 862: 
 863:         // Create: thread owner must be the caller; cross-shop callers blocked.
 864:         // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
 865:         allow create: if isSignedIn()
 866:                       && shopIdMatches(shopId)
 867:                       && shopIsWritable(shopId)
 868:                       && request.resource.data.customerUid == request.auth.uid
 869:                       && callerShopMatchesOrUnset(shopId);
 870: 
 871:         // Update: participants may update metadata fields only â€” split
 872:         // by actor so each side can only mutate its OWN unread counter.
 873:         // shopId / customerUid / threadId are ownership fields â€” never
 874:         // in any branch's allowlist.
 875:         //
 876:         // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
 877:         // (phantom â€” no model attribute, no callers) to the canonical
 878:         // `unreadCountForShopkeeper` per chat_thread.dart:25.
 879:         //
 880:         // Phase 7a r4 (Codex r4 #2): partitioned by actor. Previously a
 881:         // shared allowlist let the thread customer write
 882:         // `unreadCountForShopkeeper` (the operator-owned counter), which
 883:         // would have allowed customers to spoof / clear the shopkeeper
 884:         // unread badge. Now:
 885:         //   - customer (resource.data.customerUid == auth.uid)
 886:         //     may write only `unreadCountForCustomer` + the preview
 887:         //     metadata fields.
 888:         //   - shop operator may write only `unreadCountForShopkeeper`
 889:         //     + the preview metadata fields.
 890:         // The CF (Admin SDK) bypasses rules and writes both sides as
 891:         // designed.
 892:         allow update: if isSignedIn()
 893:                       && shopIsWritable(shopId)
 894:                       && (
 895:                         // Customer branch â€” owns unreadCountForCustomer.
 896:                         (resource.data.customerUid == request.auth.uid
 897:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 898:                               'unreadCountForCustomer',
 899:                               'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 900:                             ]))
 901:                         ||
 902:                         // Operator branch â€” owns unreadCountForShopkeeper.
 903:                         (isShopOperator(shopId)
 904:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 905:                               'unreadCountForShopkeeper',
 906:                               'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 907:                             ]))
 908:                       );
 909: 
 910:         allow delete: if false;
 911: 
 912:         // -----------------------------------------------------------------
 913:         // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
 914:         // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
 915:         // Messages are immutable after create â€” only readByUids can update.
 916:         // -----------------------------------------------------------------
 917: 
 918:         match /messages/{messageId} {
 919:           // Read: look up the parent thread's customerUid to allow the thread
 920:           // owner (including anonymous users who have no shopId claim) and
 921:           // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
 922:           allow read: if isSignedIn()
 923:                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 924:                           || isShopOperator(shopId));
 925: 
 926:           // Create: strict per-type schema allowlist (B6 hardening).
 927:           //
 928:           // Common guards (apply to every branch):
 929:           //   - authorUid must equal request.auth.uid (no impersonation)
 930:           //   - messageId field must equal the path messageId (the adapter

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 54a445d999f177800e8c37779cb50b4fa524054a:apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart | Select-Object -Skip 190 -First 100 | ForEach-Object {"{0,4}: {1}" -f ($global:bsc=190+($global:bscc=$global:bscc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 546ms:
 191:   void _showVoiceRecorder(BuildContext context, WidgetRef ref) {
 192:     showModalBottomSheet<void>(
 193:       context: context,
 194:       isScrollControlled: true,
 195:       backgroundColor: YugmaColors.surface,
 196:       shape: const RoundedRectangleBorder(
 197:         borderRadius: BorderRadius.vertical(
 198:           top: Radius.circular(YugmaRadius.lg),
 199:         ),
 200:       ),
 201:       builder: (ctx) => VoiceRecorderWidget(
 202:         onCancel: () => Navigator.of(ctx).pop(),
 203:         onSend: (result) async {
 204:           Navigator.of(ctx).pop();
 205: 
 206:           final shopId = ref.read(shopIdProviderProvider).shopId;
 207:           final authState = ref.read(opsAuthControllerProvider).value;
 208:           final op = authState?.operator;
 209:           if (op == null) return;
 210: 
 211:           final voiceNoteId = 'vn_${DateTime.now().millisecondsSinceEpoch}';
 212: 
 213:           try {
 214:             // Step 1: Upload audio via shared MediaStore provider.
 215:             final mediaStore = ref.read(mediaStoreProvider);
 216:             await mediaStore.uploadVoiceNote(
 217:               bytes: result.bytes,
 218:               shopId: shopId,
 219:               voiceNoteId: voiceNoteId,
 220:             );
 221: 
 222:             // Step 2: Create VoiceNote metadata doc.
 223:             final vnRepo = VoiceNoteRepo(
 224:               firestore: FirebaseFirestore.instance,
 225:               shopIdProvider: ShopIdProvider(shopId),
 226:             );
 227:             await vnRepo.create(VoiceNote(
 228:               voiceNoteId: voiceNoteId,
 229:               shopId: shopId,
 230:               authorUid: op.uid,
 231:               authorRole: op.isBhaiya
 232:                   ? VoiceNoteAuthorRole.bhaiya
 233:                   : VoiceNoteAuthorRole.beta,
 234:               durationSeconds: result.durationSeconds,
 235:               audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
 236:               audioSizeBytes: result.bytes.length,
 237:               attachmentType: VoiceNoteAttachment.project,
 238:               attachmentRefId: projectId,
 239:               recordedAt: DateTime.now(),
 240:             ));
 241: 
 242:             // Step 3: Create chat Message with type voiceNote.
 243:             // B1.7 AC #4: message doc in chat thread.
 244:             await FirebaseFirestore.instance
 245:                 .collection('shops')
 246:                 .doc(shopId)
 247:                 .collection('chatThreads')
 248:                 .doc(projectId)
 249:                 .collection('messages')
 250:                 .add(<String, dynamic>{
 251:               'type': 'voice_note',
 252:               'voiceNoteId': voiceNoteId,
 253:               'authorUid': op.uid,
 254:               'authorRole': 'bhaiya',
 255:               'sentAt': FieldValue.serverTimestamp(),
 256:             });
 257: 
 258:             // Phase 7b (post-deploy of updateMessagePreview CF): the
 259:             // project-level lastMessagePreview / lastMessageAt fields are
 260:             // now updated by the Firestore-trigger Cloud Function that
 261:             // fires on message create. Client no longer writes these
 262:             // fields directly. The CF also updates the chatThread doc and
 263:             // increments the recipient-side unread counter; see
 264:             // functions/src/update_message_preview.ts.
 265:             //
 266:             // Phase 7c will tighten the operator allowlist in
 267:             // firestore.rules to remove `lastMessagePreview` /
 268:             // `lastMessageAt` once this code is shipped and the staging
 269:             // smoke test confirms the CF takes over.
 270: 
 271:             if (context.mounted) {
 272:               ScaffoldMessenger.of(context).showSnackBar(
 273:                 SnackBar(content: Text('आवाज़ नोट भेजा गया')),
 274:               );
 275:             }
 276:           } catch (e) {
 277:             if (context.mounted) {
 278:               ScaffoldMessenger.of(context).showSnackBar(
 279:                 SnackBar(content: Text(e.toString())),
 280:               );
 281:             }
 282:           }
 283:         },
 284:       ),
 285:     );
 286:   }
 287: 
 288:   void _showProposePriceSheet(BuildContext context, WidgetRef ref) {
 289:     final projectAsync = ref.read(projectDetailProvider(projectId));
 290:     final project = projectAsync.valueOrNull;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart | Select-Object -First 500' in C:\Alok\Business Projects\Almira-Project
 succeeded in 710ms:
diff --git a/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart b/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
index 975bef9..46da191 100644
--- a/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
+++ b/apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart
@@ -27,6 +27,24 @@ class GreetingManagementScreen extends ConsumerWidget {
 
   @override
   Widget build(BuildContext context, WidgetRef ref) {
+    // bhaiya-only guard (AC #5 of B1.8 — greeting management is bhaiya only)
+    final role = ref.watch(opsAuthControllerProvider).valueOrNull?.operator?.role;
+    if (role != OperatorRole.bhaiya) {
+      return Scaffold(
+        backgroundColor: YugmaColors.background,
+        body: Center(
+          child: Text(
+            'यह पेज सिर्फ़ भैया के लिए है',
+            style: TextStyle(
+              fontFamily: YugmaFonts.devaBody,
+              fontSize: YugmaTypeScale.body,
+              color: YugmaColors.textSecondary,
+            ),
+          ),
+        ),
+      );
+    }
+
     final shopId = ref.read(shopIdProviderProvider).shopId;
 
     return Scaffold(
@@ -39,97 +57,131 @@ class GreetingManagementScreen extends ConsumerWidget {
           style: TextStyle(
             fontFamily: YugmaFonts.devaDisplay,
             fontSize: YugmaTypeScale.h3,
+            color: YugmaColors.textOnPrimary,
           ),
         ),
       ),
-      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
-        stream: FirebaseFirestore.instance
-            .collection('shops')
-            .doc(shopId)
-            .collection('theme')
-            .doc('current')
-            .snapshots(),
-        builder: (context, snapshot) {
-          if (!snapshot.hasData || !snapshot.data!.exists) {
-            return Center(
-              child: CircularProgressIndicator(color: YugmaColors.primary),
-            );
-          }
+      body: SafeArea(
+        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
+          stream: FirebaseFirestore.instance
+              .collection('shops')
+              .doc(shopId)
+              .collection('theme')
+              .doc('current')
+              .snapshots(),
+          builder: (context, snapshot) {
+            if (!snapshot.hasData || !snapshot.data!.exists) {
+              return Center(
+                child: CircularProgressIndicator(color: YugmaColors.primary),
+              );
+            }
 
-          final raw = snapshot.data!.data()!;
-          final currentVoiceNoteId =
-              raw['greetingVoiceNoteId'] as String? ?? '';
-          final version = (raw['version'] as num?)?.toInt() ?? 1;
-
-          return SingleChildScrollView(
-            padding: const EdgeInsets.all(YugmaSpacing.s4),
-            child: Column(
-              crossAxisAlignment: CrossAxisAlignment.start,
-              children: [
-                // Current greeting info
-                Container(
-                  width: double.infinity,
-                  padding: const EdgeInsets.all(YugmaSpacing.s4),
-                  decoration: BoxDecoration(
-                    color: YugmaColors.surface,
-                    borderRadius: BorderRadius.circular(YugmaRadius.lg),
-                    boxShadow: YugmaShadows.card,
+            final raw = snapshot.data!.data()!;
+            final currentVoiceNoteId =
+                raw['greetingVoiceNoteId'] as String? ?? '';
+            final version = (raw['version'] as num?)?.toInt() ?? 1;
+
+            return SingleChildScrollView(
+              padding: const EdgeInsets.all(YugmaSpacing.s4),
+              child: Column(
+                crossAxisAlignment: CrossAxisAlignment.start,
+                children: [
+                  // Current greeting info
+                  Container(
+                    width: double.infinity,
+                    padding: const EdgeInsets.all(YugmaSpacing.s4),
+                    decoration: BoxDecoration(
+                      color: YugmaColors.surface,
+                      borderRadius: BorderRadius.circular(YugmaRadius.lg),
+                      boxShadow: YugmaShadows.card,
+                    ),
+                    child: Column(
+                      children: [
+                        Icon(
+                          Icons.record_voice_over,
+                          color: YugmaColors.primary,
+                          size: 48,
+                        ),
+                        const SizedBox(height: YugmaSpacing.s2),
+                        Text(
+                          'मौजूदा स्वागत संदेश',
+                          style: TextStyle(
+                            fontFamily: YugmaFonts.devaBody,
+                            fontSize: YugmaTypeScale.bodyLarge,
+                            fontWeight: FontWeight.w700,
+                            color: YugmaColors.textPrimary,
+                          ),
+                        ),
+                        const SizedBox(height: YugmaSpacing.s1),
+                        Text(
+                          currentVoiceNoteId.isEmpty
+                              ? 'कोई संदेश नहीं'
+                              : 'ID: ${currentVoiceNoteId.length > 10 ? '...${currentVoiceNoteId.substring(currentVoiceNoteId.length - 10)}' : currentVoiceNoteId}',
+                          style: TextStyle(
+                            fontFamily: YugmaFonts.mono,
+                            fontSize: YugmaTypeScale.caption,
+                            color: YugmaColors.textMuted,
+                          ),
+                        ),
+                      ],
+                    ),
                   ),
-                  child: Column(
-                    children: [
-                      Icon(
-                        Icons.record_voice_over,
-                        color: YugmaColors.primary,
-                        size: 48,
-                      ),
-                      const SizedBox(height: YugmaSpacing.s2),
-                      Text(
-                        'मौजूदा स्वागत संदेश',
-                        style: TextStyle(
-                          fontFamily: YugmaFonts.devaBody,
-                          fontSize: YugmaTypeScale.bodyLarge,
-                          fontWeight: FontWeight.w700,
-                          color: YugmaColors.textPrimary,
+                  // B-11: playback of current greeting
+                  if (currentVoiceNoteId.isNotEmpty) ...[
+                    const SizedBox(height: YugmaSpacing.s4),
+                    _GreetingPlaybackCard(
+                      shopId: shopId,
+                      voiceNoteId: currentVoiceNoteId,
+                    ),
+                  ],
+
+                  // B-11: reset to default
+                  if (currentVoiceNoteId.isNotEmpty) ...[
+                    const SizedBox(height: YugmaSpacing.s3),
+                    SizedBox(
+                      width: double.infinity,
+                      height: YugmaSpacing.s12,
+                      child: OutlinedButton(
+                        onPressed: () => _confirmReset(
+                          context,
+                          shopId,
+                          version,
                         ),
-                      ),
-                      const SizedBox(height: YugmaSpacing.s1),
-                      Text(
-                        currentVoiceNoteId.isEmpty
-                            ? 'कोई संदेश नहीं'
-                            : 'ID: ${currentVoiceNoteId.length > 10 ? '...${currentVoiceNoteId.substring(currentVoiceNoteId.length - 10)}' : currentVoiceNoteId}',
-                        style: TextStyle(
-                          fontFamily: YugmaFonts.mono,
-                          fontSize: YugmaTypeScale.caption,
-                          color: YugmaColors.textMuted,
+                        style: OutlinedButton.styleFrom(
+                          foregroundColor: YugmaColors.commit,
+                          side: BorderSide(color: YugmaColors.commit),
+                          textStyle: TextStyle(
+                            fontFamily: YugmaFonts.devaBody,
+                            fontSize: YugmaTypeScale.body,
+                            fontWeight: FontWeight.w600,
+                          ),
+                          shape: RoundedRectangleBorder(
+                            borderRadius: BorderRadius.circular(YugmaRadius.md),
+                          ),
                         ),
+                        child: const Text('पहले वाला वापस लाएँ'),
                       ),
-                    ],
-                  ),
-                ),
-                // B-11: playback of current greeting
-                if (currentVoiceNoteId.isNotEmpty) ...[
+                    ),
+                  ],
+
                   const SizedBox(height: YugmaSpacing.s4),
-                  _GreetingPlaybackCard(
-                    shopId: shopId,
-                    voiceNoteId: currentVoiceNoteId,
-                  ),
-                ],
 
-                // B-11: reset to default
-                if (currentVoiceNoteId.isNotEmpty) ...[
-                  const SizedBox(height: YugmaSpacing.s3),
+                  // AC #2: Replace button → opens voice recorder
                   SizedBox(
                     width: double.infinity,
                     height: YugmaSpacing.s12,
-                    child: OutlinedButton(
-                      onPressed: () => _confirmReset(
+                    child: ElevatedButton.icon(
+                      onPressed: () => _showRecorder(
                         context,
+                        ref,
                         shopId,
                         version,
                       ),
-                      style: OutlinedButton.styleFrom(
-                        foregroundColor: YugmaColors.commit,
-                        side: BorderSide(color: YugmaColors.commit),
+                      icon: const Icon(Icons.mic, size: 20),
+                      label: const Text('नया संदेश रिकॉर्ड कीजिए'),
+                      style: ElevatedButton.styleFrom(
+                        backgroundColor: YugmaColors.primary,
+                        foregroundColor: YugmaColors.textOnPrimary,
                         textStyle: TextStyle(
                           fontFamily: YugmaFonts.devaBody,
                           fontSize: YugmaTypeScale.body,
@@ -139,44 +191,13 @@ class GreetingManagementScreen extends ConsumerWidget {
                           borderRadius: BorderRadius.circular(YugmaRadius.md),
                         ),
                       ),
-                      child: const Text('पहले वाला वापस लाएँ'),
                     ),
                   ),
                 ],
-
-                const SizedBox(height: YugmaSpacing.s4),
-
-                // AC #2: Replace button → opens voice recorder
-                SizedBox(
-                  width: double.infinity,
-                  height: YugmaSpacing.s12,
-                  child: ElevatedButton.icon(
-                    onPressed: () => _showRecorder(
-                      context,
-                      ref,
-                      shopId,
-                      version,
-                    ),
-                    icon: const Icon(Icons.mic, size: 20),
-                    label: const Text('नया संदेश रिकॉर्ड कीजिए'),
-                    style: ElevatedButton.styleFrom(
-                      backgroundColor: YugmaColors.primary,
-                      foregroundColor: YugmaColors.textOnPrimary,
-                      textStyle: TextStyle(
-                        fontFamily: YugmaFonts.devaBody,
-                        fontSize: YugmaTypeScale.body,
-                        fontWeight: FontWeight.w600,
-                      ),
-                      shape: RoundedRectangleBorder(
-                        borderRadius: BorderRadius.circular(YugmaRadius.md),
-                      ),
-                    ),
-                  ),
-                ),
-              ],
-            ),
-          );
-        },
+              ),
+            );
+          },
+        ),
       ),
     );
   }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart | Select-Object -Skip 500 -First 260' in C:\Alok\Business Projects\Almira-Project
 succeeded in 489ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart | Select-Object -Skip 240 -First 320 | ForEach-Object {"{0,4}: {1}" -f ($global:gms=240+($global:gmsc=$global:gmsc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 532ms:
 241:                     .collection('shops')
 242:                     .doc(shopId)
 243:                     .collection('theme')
 244:                     .doc('current')
 245:                     .set(<String, dynamic>{
 246:                   'greetingVoiceNoteId': '',
 247:                   'greetingVoiceNoteDuration': 0,
 248:                   'version': currentVersion + 1,
 249:                   'updatedAt': FieldValue.serverTimestamp(),
 250:                 }, SetOptions(merge: true));
 251: 
 252:                 if (context.mounted) {
 253:                   ScaffoldMessenger.of(context).showSnackBar(
 254:                     SnackBar(content: Text('à¤¡à¤¿à¤«à¤¼à¥‰à¤²à¥à¤Ÿ à¤¸à¤‚à¤¦à¥‡à¤¶ à¤µà¤¾à¤ªà¤¸ à¤† à¤—à¤¯à¤¾')),
 255:                   );
 256:                 }
 257:               } catch (e) {
 258:                 if (context.mounted) {
 259:                   ScaffoldMessenger.of(context).showSnackBar(
 260:                     SnackBar(content: Text(e.toString())),
 261:                   );
 262:                 }
 263:               }
 264:             },
 265:             style: ElevatedButton.styleFrom(
 266:               backgroundColor: YugmaColors.commit,
 267:               foregroundColor: YugmaColors.textOnPrimary,
 268:             ),
 269:             child: Text(
 270:               'à¤¹à¤¾à¤, à¤¹à¤Ÿà¤¾à¤‡à¤',
 271:               style: TextStyle(fontFamily: YugmaFonts.devaBody),
 272:             ),
 273:           ),
 274:         ],
 275:       ),
 276:     );
 277:   }
 278: 
 279:   void _showRecorder(
 280:     BuildContext context,
 281:     WidgetRef ref,
 282:     String shopId,
 283:     int currentVersion,
 284:   ) {
 285:     showModalBottomSheet<void>(
 286:       context: context,
 287:       isScrollControlled: true,
 288:       backgroundColor: YugmaColors.surface,
 289:       shape: const RoundedRectangleBorder(
 290:         borderRadius: BorderRadius.vertical(
 291:           top: Radius.circular(YugmaRadius.lg),
 292:         ),
 293:       ),
 294:       builder: (ctx) => VoiceRecorderWidget(
 295:         onCancel: () => Navigator.of(ctx).pop(),
 296:         onSend: (result) async {
 297:           Navigator.of(ctx).pop();
 298: 
 299:           final authState = ref.read(opsAuthControllerProvider).value;
 300:           final op = authState?.operator;
 301:           if (op == null) return;
 302: 
 303:           final voiceNoteId =
 304:               'vn_greeting_${DateTime.now().millisecondsSinceEpoch}';
 305: 
 306:           try {
 307:             // Upload audio via shared MediaStore provider
 308:             final mediaStore = ref.read(mediaStoreProvider);
 309:             await mediaStore.uploadVoiceNote(
 310:               bytes: result.bytes,
 311:               shopId: shopId,
 312:               voiceNoteId: voiceNoteId,
 313:             );
 314: 
 315:             // Create VoiceNote doc
 316:             final vnRepo = VoiceNoteRepo(
 317:               firestore: FirebaseFirestore.instance,
 318:               shopIdProvider: ShopIdProvider(shopId),
 319:             );
 320:             await vnRepo.create(VoiceNote(
 321:               voiceNoteId: voiceNoteId,
 322:               shopId: shopId,
 323:               authorUid: op.uid,
 324:               authorRole: VoiceNoteAuthorRole.bhaiya,
 325:               durationSeconds: result.durationSeconds,
 326:               audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
 327:               audioSizeBytes: result.bytes.length,
 328:               attachmentType: VoiceNoteAttachment.shopLanding,
 329:               attachmentRefId: shopId,
 330:               recordedAt: DateTime.now(),
 331:             ));
 332: 
 333:             // AC #2+3: Update ShopThemeTokens with new voice note ID + bump version
 334:             await FirebaseFirestore.instance
 335:                 .collection('shops')
 336:                 .doc(shopId)
 337:                 .collection('theme')
 338:                 .doc('current')
 339:                 .set(<String, dynamic>{
 340:               'greetingVoiceNoteId': voiceNoteId,
 341:               'greetingVoiceNoteDuration': result.durationSeconds,
 342:               'version': currentVersion + 1,
 343:               'updatedAt': FieldValue.serverTimestamp(),
 344:             }, SetOptions(merge: true));
 345: 
 346:             if (context.mounted) {
 347:               ScaffoldMessenger.of(context).showSnackBar(
 348:                 SnackBar(content: Text('à¤¸à¥à¤µà¤¾à¤—à¤¤ à¤¸à¤‚à¤¦à¥‡à¤¶ à¤¬à¤¦à¤² à¤—à¤¯à¤¾')),
 349:               );
 350:             }
 351:           } catch (e) {
 352:             if (context.mounted) {
 353:               ScaffoldMessenger.of(context).showSnackBar(
 354:                 SnackBar(content: Text(e.toString())),
 355:               );
 356:             }
 357:           }
 358:         },
 359:       ),
 360:     );
 361:   }
 362: }
 363: 
 364: // =============================================================================
 365: // B-11: playback card for the current greeting voice note.
 366: // Uses VoiceNotePlayerWidget from lib_core with Firebase Storage download URL.
 367: // =============================================================================
 368: 
 369: class _GreetingPlaybackCard extends StatefulWidget {
 370:   const _GreetingPlaybackCard({
 371:     required this.shopId,
 372:     required this.voiceNoteId,
 373:   });
 374: 
 375:   final String shopId;
 376:   final String voiceNoteId;
 377: 
 378:   @override
 379:   State<_GreetingPlaybackCard> createState() => _GreetingPlaybackCardState();
 380: }
 381: 
 382: class _GreetingPlaybackCardState extends State<_GreetingPlaybackCard> {
 383:   int? _durationSeconds;
 384:   bool _loading = true;
 385:   String? _error;
 386: 
 387:   @override
 388:   void initState() {
 389:     super.initState();
 390:     _loadDuration();
 391:   }
 392: 
 393:   @override
 394:   void didUpdateWidget(covariant _GreetingPlaybackCard old) {
 395:     super.didUpdateWidget(old);
 396:     if (old.voiceNoteId != widget.voiceNoteId) {
 397:       _loadDuration();
 398:     }
 399:   }
 400: 
 401:   Future<void> _loadDuration() async {
 402:     setState(() {
 403:       _loading = true;
 404:       _error = null;
 405:     });
 406: 
 407:     try {
 408:       // Try to read duration from the theme doc (stored since B-11)
 409:       final themeDoc = await FirebaseFirestore.instance
 410:           .collection('shops')
 411:           .doc(widget.shopId)
 412:           .collection('theme')
 413:           .doc('current')
 414:           .get();
 415: 
 416:       final raw = themeDoc.data();
 417:       final dur = (raw?['greetingVoiceNoteDuration'] as num?)?.toInt();
 418: 
 419:       if (dur != null && dur > 0) {
 420:         setState(() {
 421:           _durationSeconds = dur;
 422:           _loading = false;
 423:         });
 424:         return;
 425:       }
 426: 
 427:       // Fallback: read from the VoiceNote doc
 428:       final vnDoc = await FirebaseFirestore.instance
 429:           .collection('shops')
 430:           .doc(widget.shopId)
 431:           .collection('voice_notes')
 432:           .doc(widget.voiceNoteId)
 433:           .get();
 434: 
 435:       setState(() {
 436:         _durationSeconds =
 437:             (vnDoc.data()?['durationSeconds'] as num?)?.toInt() ?? 10;
 438:         _loading = false;
 439:       });
 440:     } catch (e) {
 441:       setState(() {
 442:         _error = e.toString();
 443:         _loading = false;
 444:       });
 445:     }
 446:   }
 447: 
 448:   @override
 449:   Widget build(BuildContext context) {
 450:     if (_loading) {
 451:       return Container(
 452:         width: double.infinity,
 453:         padding: const EdgeInsets.all(YugmaSpacing.s4),
 454:         decoration: BoxDecoration(
 455:           color: YugmaColors.surface,
 456:           borderRadius: BorderRadius.circular(YugmaRadius.lg),
 457:           boxShadow: YugmaShadows.card,
 458:         ),
 459:         child: Center(
 460:           child: SizedBox(
 461:             width: 24,
 462:             height: 24,
 463:             child: CircularProgressIndicator(
 464:               strokeWidth: 2,
 465:               color: YugmaColors.primary,
 466:             ),
 467:           ),
 468:         ),
 469:       );
 470:     }
 471: 
 472:     if (_error != null) {
 473:       return const SizedBox.shrink();
 474:     }
 475: 
 476:     return Container(
 477:       width: double.infinity,
 478:       padding: const EdgeInsets.all(YugmaSpacing.s4),
 479:       decoration: BoxDecoration(
 480:         color: YugmaColors.surface,
 481:         borderRadius: BorderRadius.circular(YugmaRadius.lg),
 482:         boxShadow: YugmaShadows.card,
 483:       ),
 484:       child: Column(
 485:         crossAxisAlignment: CrossAxisAlignment.start,
 486:         children: [
 487:           Text(
 488:             'à¤®à¥Œà¤œà¥‚à¤¦à¤¾ à¤¸à¤‚à¤¦à¥‡à¤¶ à¤¸à¥à¤¨à¤¿à¤',
 489:             style: TextStyle(
 490:               fontFamily: YugmaFonts.devaBody,
 491:               fontSize: YugmaTypeScale.body,
 492:               fontWeight: FontWeight.w600,
 493:               color: YugmaColors.textPrimary,
 494:             ),
 495:           ),
 496:           const SizedBox(height: YugmaSpacing.s3),
 497:           Center(
 498:             child: VoiceNotePlayerWidget(
 499:               durationSeconds: _durationSeconds ?? 10,
 500:               onPlayPause: (_) {
 501:                 // Actual audio playback is wired by consuming screen.
 502:                 // Full playback integration requires AudioPlayer setup
 503:                 // which will be added when the audio pipeline lands.
 504:               },
 505:             ),
 506:           ),
 507:         ],
 508:       ),
 509:     );
 510:   }
 511: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 54a445d999f177800e8c37779cb50b4fa524054a:apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart | Select-Object -Skip 360 -First 90 | ForEach-Object {"{0,4}: {1}" -f ($global:bgms=360+($global:bgmsc=$global:bgmsc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 545ms:
 361: class _GreetingPlaybackCardState extends State<_GreetingPlaybackCard> {
 362:   int? _durationSeconds;
 363:   bool _loading = true;
 364:   String? _error;
 365: 
 366:   @override
 367:   void initState() {
 368:     super.initState();
 369:     _loadDuration();
 370:   }
 371: 
 372:   @override
 373:   void didUpdateWidget(covariant _GreetingPlaybackCard old) {
 374:     super.didUpdateWidget(old);
 375:     if (old.voiceNoteId != widget.voiceNoteId) {
 376:       _loadDuration();
 377:     }
 378:   }
 379: 
 380:   Future<void> _loadDuration() async {
 381:     setState(() {
 382:       _loading = true;
 383:       _error = null;
 384:     });
 385: 
 386:     try {
 387:       // Try to read duration from the theme doc (stored since B-11)
 388:       final themeDoc = await FirebaseFirestore.instance
 389:           .collection('shops')
 390:           .doc(widget.shopId)
 391:           .collection('theme')
 392:           .doc('current')
 393:           .get();
 394: 
 395:       final raw = themeDoc.data();
 396:       final dur = (raw?['greetingVoiceNoteDuration'] as num?)?.toInt();
 397: 
 398:       if (dur != null && dur > 0) {
 399:         setState(() {
 400:           _durationSeconds = dur;
 401:           _loading = false;
 402:         });
 403:         return;
 404:       }
 405: 
 406:       // Fallback: read from the VoiceNote doc
 407:       final vnDoc = await FirebaseFirestore.instance
 408:           .collection('shops')
 409:           .doc(widget.shopId)
 410:           .collection('voice_notes')
 411:           .doc(widget.voiceNoteId)
 412:           .get();
 413: 
 414:       setState(() {
 415:         _durationSeconds =
 416:             (vnDoc.data()?['durationSeconds'] as num?)?.toInt() ?? 10;
 417:         _loading = false;
 418:       });
 419:     } catch (e) {
 420:       setState(() {
 421:         _error = e.toString();
 422:         _loading = false;
 423:       });
 424:     }
 425:   }
 426: 
 427:   @override
 428:   Widget build(BuildContext context) {
 429:     if (_loading) {
 430:       return Container(
 431:         width: double.infinity,
 432:         padding: const EdgeInsets.all(YugmaSpacing.s4),
 433:         decoration: BoxDecoration(
 434:           color: YugmaColors.surface,
 435:           borderRadius: BorderRadius.circular(YugmaRadius.lg),
 436:           boxShadow: YugmaShadows.card,
 437:         ),
 438:         child: Center(
 439:           child: SizedBox(
 440:             width: 24,
 441:             height: 24,
 442:             child: CircularProgressIndicator(
 443:               strokeWidth: 2,
 444:               color: YugmaColors.primary,
 445:             ),
 446:           ),
 447:         ),
 448:       );
 449:     }
 450: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "& 'C:\\dev\\flutter\\bin\\cache\\dart-sdk\\bin\\dart.exe' --version" in C:\Alok\Business Projects\Almira-Project
 succeeded in 458ms:
Dart SDK version: 3.8.1 (stable) (Wed May 28 00:47:25 2025 -0700) on "windows_x64"

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "& 'C:\\dev\\flutter\\bin\\cache\\dart-sdk\\bin\\dart.exe' analyze --fatal-warnings apps/shopkeeper_app/lib/main.dart apps/shopkeeper_app/lib/firebase_env.dart apps/shopkeeper_app/lib/features/auth/auth_controller.dart apps/shopkeeper_app/lib/providers.dart" in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:42:12.307410Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.7 seconds
Output:
Analyzing main.dart, firebase_env.dart, auth_controller.dart, providers.dart...
CreateFile failed 5
ProcessException: Access is denied.

  Command: C:\dev\flutter\bin\cache\dart-sdk\bin\dart.exe C:\dev\flutter\bin\cache\dart-sdk\bin\snapshots\analysis_server.dart.snapshot --client-id=dart-analyze --disable-server-feature-completion --disable-server-feature-search --disable-status-notification-debouncing --disable-silent-analysis-exceptions --sdk C:\dev\flutter\bin\cache\dart-sdk
#0      _ProcessImpl._start (dart:io-patch/process_patch.dart:418:33)
#1      Process.start (dart:io-patch/process_patch.dart:42:20)
#2      startDartProcess (package:dartdev/src/core.dart:99:18)
#3      AnalysisServer.start (package:dartdev/src/analysis_server.dart:127:27)
#4      AnalyzeCommand.run (package:dartdev/src/commands/analyze.dart:201:28)
#5      CommandRunner.runCommand (package:args/command_runner.dart:212:27)
#6      DartdevRunner.runCommand (package:dartdev/dartdev.dart:247:30)
#7      CommandRunner.run.<anonymous closure> (package:args/command_runner.dart:122:25)
#8      new Future.sync (dart:async/future.dart:315:27)
#9      CommandRunner.run (package:args/command_runner.dart:122:14)
#10     runDartdev (package:dartdev/dartdev.dart:47:29)
#11     main (file:///C:/b/s/w/ir/x/w/sdk/pkg/dartdev/bin/dartdev.dart:13:11)
#12     _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:310:33)
#13     _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:193:12)


 exited 1 in 651ms:
Analyzing main.dart, firebase_env.dart, auth_controller.dart, providers.dart...
CreateFile failed 5
ProcessException: Access is denied.

  Command: C:\dev\flutter\bin\cache\dart-sdk\bin\dart.exe C:\dev\flutter\bin\cache\dart-sdk\bin\snapshots\analysis_server.dart.snapshot --client-id=dart-analyze --disable-server-feature-completion --disable-server-feature-search --disable-status-notification-debouncing --disable-silent-analysis-exceptions --sdk C:\dev\flutter\bin\cache\dart-sdk
#0      _ProcessImpl._start (dart:io-patch/process_patch.dart:418:33)
#1      Process.start (dart:io-patch/process_patch.dart:42:20)
#2      startDartProcess (package:dartdev/src/core.dart:99:18)
#3      AnalysisServer.start (package:dartdev/src/analysis_server.dart:127:27)
#4      AnalyzeCommand.run (package:dartdev/src/commands/analyze.dart:201:28)
#5      CommandRunner.runCommand (package:args/command_runner.dart:212:27)
#6      DartdevRunner.runCommand (package:dartdev/dartdev.dart:247:30)
#7      CommandRunner.run.<anonymous closure> (package:args/command_runner.dart:122:25)
#8      new Future.sync (dart:async/future.dart:315:27)
#9      CommandRunner.run (package:args/command_runner.dart:122:14)
#10     runDartdev (package:dartdev/dartdev.dart:47:29)
#11     main (file:///C:/b/s/w/ir/x/w/sdk/pkg/dartdev/bin/dartdev.dart:13:11)
#12     _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:310:33)
#13     _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:193:12)


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
void main(){
 var x='a';
 switch(x){
  case 'a':
    print('a');
  case 'b':
    print('b');
 }
}
'@ | Set-Content -Path .tmp_switch_test.dart; & 'C:\\dev\\flutter\\bin\\cache\\dart-sdk\\bin\\dart.exe' run .tmp_switch_test.dart; Remove-Item .tmp_switch_test.dart" in C:\Alok\Business Projects\Almira-Project
 succeeded in 855ms:
a

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- apps/customer_app/pubspec.yaml apps/customer_app/pubspec.lock pubspec.yaml melos.yaml; git grep -n "share_plus" apps/customer_app/pubspec.yaml apps/customer_app/pubspec.lock pubspec.lock' in C:\Alok\Business Projects\Almira-Project
 succeeded in 616ms:
apps/customer_app/pubspec.yaml:42:  share_plus: ^10.0.0
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Test-Path apps/shopkeeper_app/pubspec.lock; git ls-files apps/shopkeeper_app/pubspec.lock; git status --short apps/shopkeeper_app/pubspec.lock' in C:\Alok\Business Projects\Almira-Project
 succeeded in 548ms:
True
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "@'
import plistlib, pathlib
for env in ['prod','staging']:
 p=pathlib.Path(f'apps/shopkeeper_app/ios/firebase/GoogleService-Info.{env}.plist')
 data=plistlib.loads(p.read_bytes())
 print(env, {k:data.get(k) for k in ['GOOGLE_APP_ID','BUNDLE_ID','CLIENT_ID','REVERSED_CLIENT_ID','PROJECT_ID']})
'@ | python -" in C:\Alok\Business Projects\Almira-Project
 succeeded in 522ms:
prod {'GOOGLE_APP_ID': '1:1066843618613:ios:4c64d31d44384cdd27e07c', 'BUNDLE_ID': 'com.yugmalabs.shopkeeperApp', 'CLIENT_ID': '1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2.apps.googleusercontent.com', 'REVERSED_CLIENT_ID': 'com.googleusercontent.apps.1066843618613-2s9chb28l09stsubb6gqjgn1q9sgq8n2', 'PROJECT_ID': 'yugma-dukaan-prod'}
staging {'GOOGLE_APP_ID': '1:939619699554:ios:0009a7a9997dd8e6e3ba3b', 'BUNDLE_ID': 'com.yugmalabs.shopkeeperApp', 'CLIENT_ID': None, 'REVERSED_CLIENT_ID': None, 'PROJECT_ID': 'yugma-dukaan-staging'}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- tools/seed_operator.mjs docs/runbook/operator_provisioning.md docs/runbook/staging-setup.md | Select-Object -First 400' in C:\Alok\Business Projects\Almira-Project
 succeeded in 542ms:
diff --git a/docs/runbook/operator_provisioning.md b/docs/runbook/operator_provisioning.md
new file mode 100644
index 0000000..e6de129
--- /dev/null
+++ b/docs/runbook/operator_provisioning.md
@@ -0,0 +1,123 @@
+# Runbook: Operator Invite & Provisioning
+
+**Scope:** How a new operator (beta/munshi) is invited by bhaiya and provisioned into the system via the `signupNewOperator` Cloud Function.
+
+---
+
+## 1. Bhaiya creates a pending invite (Settings screen)
+
+1. Bhaiya opens **Settings → Operators → Add Operator**.
+2. Fills in: **Name**, **Email** (the exact Google account the invitee will use to sign in), **Role** (beta / munshi).
+3. Both fields must be non-empty — the confirm button is disabled otherwise.
+4. On confirm, a pending invite doc is written:
+
+```
+/shops/{shopId}/operators/pending_{timestamp}
+```
+
+with fields:
+```json
+{
+  "displayName": "Rahul Tiwari",
+  "email": "rahul@gmail.com",
+  "role": "beta",
+  "status": "pending_invite",
+  "addedAt": "<server timestamp>",
+  "shopId": "sunil-trading-company"
+}
+```
+
+5. A SnackBar confirms: `आमंत्रण भेजा गया — rahul@gmail.com को साइन-इन के बाद activate होगा`.
+
+The operator **cannot log in yet** — the pending doc is a pre-registration marker only. Custom claims are not set at this point.
+
+---
+
+## 2. Self-service provisioning via `signupNewOperator`
+
+When the invitee signs in to the shopkeeper app with the invited Google account:
+
+1. `OpsAuthController` (apps/shopkeeper_app/lib/features/auth/auth_controller.dart) inspects the new user's custom claims via `getTokenClaims(forceRefresh: true)`.
+2. The user has NO `shopId` claim yet — they were just provisioned in Firebase Auth via Google Sign-In, but `signupNewOperator` has not been called yet.
+3. The state resolves to `OpsAuthStatus.unauthorized` (per the B3 fix: no `shopId` claim = unauthorized; the controller does NOT fall back to the flagship shop).
+4. The sign-in screen UI surfaces a "Just a moment — provisioning your access" affordance and calls the `signupNewOperator` HTTPS callable.
+5. The function ([functions/src/signup_new_operator.ts](../../functions/src/signup_new_operator.ts)):
+   - Verifies the caller is Google-signed, has a verified email, and does NOT already hold a `{shopId, role}` claim (idempotent recovery path otherwise).
+   - Uses a `collectionGroup('operators')` query to find a pending invite with `status == 'pending_invite' && email == callerEmail`.
+   - If no match: returns `{ provisioned: false, reason: 'no_invite' }`. The app surfaces the standard "not authorized" state.
+   - If a match is found:
+     1. Creates `/shops/{shopId}/operators/{firebaseUid}` with `{uid, shopId, role, displayName, email, joinedAt, status: 'active'}` via Admin SDK (bypasses rules).
+     2. Sets `{shopId, role}` custom claims on the user via `admin.auth().setCustomUserClaims(uid, ...)`.
+     3. Deletes the `pending_{timestamp}` invite doc in the same batch.
+     4. Writes an audit row at `/system/operator_provisioning_log/{shopId}/{auto-id}`.
+   - Returns `{ provisioned: true, shopId, role }`.
+6. The app then asks the user to sign out and back in (or calls `getIdToken(true)` to force a refresh) so the new claims propagate. After the refresh, `OpsAuthController` resolves to `authorized`.
+
+---
+
+## 3. Why a callable, not a Firebase Auth blocking trigger
+
+Firebase Functions v2 supports `beforeUserCreated` / `beforeUserSignedIn` identity blocking triggers, but they require **Google Cloud Identity Platform (GCIP)** — a paid Firebase upgrade.
+
+Per Yugma Dukaan's free-tier posture (`CLAUDE.md` — "free features only — never recommend paid SaaS/APIs"), we use an HTTPS callable invoked by the client after Google Sign-In. Security is unchanged:
+
+- Custom claims are still set server-side via Admin SDK only. Clients never set claims.
+- The Firestore rule for `/shops/{shopId}/operators` requires `callerRole() == 'bhaiya'` for client writes — bhaiya creates the pending invite, the function (Admin SDK) promotes it.
+- App Check is enforced on the callable (same posture as `provisionNewShop` and `generateWaMeLink`).
+
+If the project is ever upgraded to GCIP, `signupNewOperator` can be re-shaped as a `beforeUserCreated` trigger without UI changes — the call site (`OpsAuthController`) simply becomes vestigial.
+
+---
+
+## 4. Manual provisioning fallback (admin emergency only)
+
+If `signupNewOperator` is unavailable (function not deployed in a fresh environment, or a one-off recovery), Yugma admin can provision manually:
+
+**Step A — Create the operators doc (Firebase Console or Admin SDK):**
+```
+/shops/{shopId}/operators/{firebase_uid}
+{
+  "uid": "<firebase_uid>",
+  "displayName": "Rahul Tiwari",
+  "email": "rahul@gmail.com",
+  "role": "beta",
+  "shopId": "sunil-trading-company",
+  "status": "active",
+  "joinedAt": <now>
+}
+```
+
+**Step B — Set custom claims via Admin SDK (Node script or Cloud Shell):**
+```js
+await admin.auth().setCustomUserClaims(uid, { role: 'beta', shopId: 'sunil-trading-company' });
+```
+
+**Step C — Ask the operator to sign out and back in** to receive a fresh token with the new claims. Without this, Firestore rules will deny their writes.
+
+**Step D — Delete the `pending_*` marker doc** from `/shops/{shopId}/operators/`.
+
+If the operator doc already exists but the claim was never set (e.g., from a previous botched provisioning), `signupNewOperator` enters its **claim-reissue** path: it re-runs `setCustomUserClaims`, deletes any leftover pending invite, and returns `{ reissued: true }`. No manual recovery needed.
+
+---
+
+## 5. Security invariants (non-negotiable)
+
+- **Client code never sets custom claims.** Claims are server-side only (Admin SDK from Cloud Functions or the Firebase Console).
+- The Firestore rule `allow create, update` on `/shops/{shopId}/operators/{operatorUid}` requires `callerRole() == 'bhaiya'`. Only bhaiya can write pending invite markers from a client.
+- The top-level `/operators/{uid}` collection is written by the Cloud Function only (`allow write: if false` for clients).
+- `OpsAuthController` (apps/shopkeeper_app/lib/features/auth/auth_controller.dart) treats a missing `shopId` claim as **unauthorized** — it does NOT fall back to `ShopIdProvider.flagshipShopId`. This closes the previous cross-tenant probe attack window where any signed-in Google user could resolve against the flagship shop's operator doc. Tests pin this contract in `tools/src/cross_tenant_integrity.test.ts` (the "B3 — operator-doc tenant isolation" describe block).
+- `signupNewOperator` rejects non-Google sign-ins, unverified emails, and (defense-in-depth) tokens lacking an email field. The pending-invite document is the authorization anchor — without it, no provisioning happens regardless of who calls.
+
+---
+
+## 6. Where to look in code
+
+| Component | Path |
+|---|---|
+| Callable function | `functions/src/signup_new_operator.ts` |
+| Export wiring | `functions/src/index.ts` |
+| Function tests | `functions/test/signup_new_operator.test.ts` |
+| Pending-invite UI | `apps/shopkeeper_app/lib/features/settings/settings_screen.dart` |
+| Auth state machine | `apps/shopkeeper_app/lib/features/auth/auth_controller.dart` |
+| Operator-doc rule | `firestore.rules` → `/shops/{shopId}/operators/{operatorUid}` |
+| Operator tenant tests | `tools/src/cross_tenant_integrity.test.ts` (B3 describe block) |
diff --git a/docs/runbook/staging-setup.md b/docs/runbook/staging-setup.md
index b1f3f80..d56103a 100644
--- a/docs/runbook/staging-setup.md
+++ b/docs/runbook/staging-setup.md
@@ -496,4 +496,147 @@ Prod rollback is **never** done via this runbook — production recovery is a se
 
 ---
 
-*Last updated: 2026-04-11 (Phase 1.8 / staging prep runbook, approval pending Alok's go for Sprint 5).*
+---
+
+## Build commands per environment
+
+### Dev (local development — default)
+```
+flutter run --debug
+# or
+flutter build apk --debug
+```
+No extra flags needed. `FIREBASE_ENV` defaults to `dev`, which selects
+`firebase_options_dev.dart` (real dev credentials, safe to commit).
+
+### Staging
+```bash
+# First, ensure firebase_options_staging.dart has real credentials:
+flutterfire configure --project yugma-dukaan-staging \
+  --out apps/shopkeeper_app/lib/firebase_options_staging.dart
+
+# Build — FIREBASE_ENV must be set BOTH as an OS env var (so the Android
+# Gradle plugin in build.gradle.kts picks the right google-services.{env}.json)
+# AND as a --dart-define (so the Flutter app selects the right
+# FirebaseOptions). Flutter's --dart-define does NOT propagate to Gradle.
+
+# macOS / Linux:
+FIREBASE_ENV=staging flutter build apk --release --dart-define=FIREBASE_ENV=staging
+FIREBASE_ENV=staging flutter build ipa --release --dart-define=FIREBASE_ENV=staging
+
+# Windows PowerShell:
+$env:FIREBASE_ENV='staging'; flutter build apk --release --dart-define=FIREBASE_ENV=staging
+$env:FIREBASE_ENV='staging'; flutter build ipa --release --dart-define=FIREBASE_ENV=staging
+```
+
+### Production
+```bash
+# First, ensure firebase_options_prod.dart has real credentials:
+flutterfire configure --project yugma-dukaan-prod \
+  --out apps/shopkeeper_app/lib/firebase_options_prod.dart
+
+# Build — same dual-set rule as staging: FIREBASE_ENV in the env AND
+# --dart-define. If you forget the env var, Gradle silently builds against
+# google-services.json (which on most workspaces is dev), while Dart talks
+# to prod Firebase — a split-brain that breaks Google Sign-In + FCM.
+
+# macOS / Linux:
+FIREBASE_ENV=prod flutter build apk --release --dart-define=FIREBASE_ENV=prod
+FIREBASE_ENV=prod flutter build ipa --release --dart-define=FIREBASE_ENV=prod
+
+# Windows PowerShell:
+$env:FIREBASE_ENV='prod'; flutter build apk --release --dart-define=FIREBASE_ENV=prod
+$env:FIREBASE_ENV='prod'; flutter build ipa --release --dart-define=FIREBASE_ENV=prod
+```
+
+Note: Never run a release build for staging/prod without first running
+`flutterfire configure` for that environment. The `assertFirebaseEnvConfigured()`
+call in `firebase_env.dart` will throw a `StateError` at app startup if
+placeholder credentials are detected — the build fails fast with a clear error
+rather than silently connecting to the wrong Firebase project. Likewise the
+Android Gradle plugin (`android/app/build.gradle.kts`) throws a
+`GradleException` if FIREBASE_ENV is set to an env whose
+`google-services.{env}.json` is missing from `android/app/`.
+
+The committed `firebase_options_staging.dart` and `firebase_options_prod.dart`
+are **template files** with placeholder strings. They compile cleanly and
+are safe to commit. Only the real-credential output (which you must NOT
+commit) enables actual staging/prod connectivity.
+
+---
+
+---
+
+## iOS GoogleService-Info.plist setup
+
+`GoogleService-Info.plist` is gitignored (see `apps/shopkeeper_app/ios/.gitignore`). You must place the real file for each environment before building or running the iOS app.
+
+### Step 1 — Download the plist for each environment
+
+1. Open the [Firebase Console](https://console.firebase.google.com/).
+2. Select the Firebase project for the target environment (`yugma-dukaan-dev`, `yugma-dukaan-staging`, or `yugma-dukaan-prod`).
+3. Go to **Project Settings** (gear icon) → **Your apps** → select the iOS app (bundle ID `com.yugmalabs.shopkeeperApp` or similar).
+4. Click **Download GoogleService-Info.plist**.
+5. Place it at `apps/shopkeeper_app/ios/Runner/GoogleService-Info.plist`.
+
+Repeat for each environment, swapping the file at build time (or maintain separate files named `GoogleService-Info-dev.plist` etc. and copy the right one before each build).
+
+### Step 2 — Configure `GOOGLE_SIGN_IN_CLIENT_ID_REVERSED` per environment
+
+`Info.plist` references `$(GOOGLE_SIGN_IN_CLIENT_ID_REVERSED)` for the Google Sign-In OAuth callback URL scheme. The value differs per Firebase environment because each environment has its own OAuth client.
+
+The repo holds the wiring in three files (per the B5 cleanup):
+
+| File | Purpose | Committed? |
+|---|---|---|
+| `apps/shopkeeper_app/ios/Flutter/Debug.xcconfig` | Includes `firebase/google_sign_in.dev.xcconfig` | yes |
+| `apps/shopkeeper_app/ios/Flutter/Release.xcconfig` | Includes `firebase/google_sign_in.prod.xcconfig` | yes |
+| `apps/shopkeeper_app/ios/firebase/google_sign_in.prod.xcconfig` | Real prod REVERSED_CLIENT_ID | yes (public OAuth ID) |
+| `apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig.template` | Template for the dev variant | yes |
+| `apps/shopkeeper_app/ios/firebase/google_sign_in.dev.xcconfig` | Developer-local dev REVERSED_CLIENT_ID | **no — gitignored** |
+| `apps/shopkeeper_app/ios/firebase/google_sign_in.staging.xcconfig` | Staging REVERSED_CLIENT_ID | yes (when populated — see below) |
+
+**For a debug build against dev Firebase (your laptop):**
+
+```bash
+cd apps/shopkeeper_app/ios/firebase
+cp google_sign_in.dev.xcconfig.template google_sign_in.dev.xcconfig
+# Edit and set GOOGLE_SIGN_IN_CLIENT_ID_REVERSED to the dev project's
+# REVERSED_CLIENT_ID from its GoogleService-Info.plist.
+```
+
+The local `.dev.xcconfig` is gitignored — your value never leaves your machine.
+
+**For a release build against staging:**
+
+1. Enable Google Sign-In for `yugma-dukaan-staging` in the Firebase Console (Authentication → Sign-in method → Google → Enable). This generates the staging OAuth client.
+2. Download the updated `GoogleService-Info.plist` for the staging iOS app and place it at `apps/shopkeeper_app/ios/firebase/GoogleService-Info.staging.plist` (overwriting the existing one). The new plist will include `REVERSED_CLIENT_ID`.
+3. Create `apps/shopkeeper_app/ios/firebase/google_sign_in.staging.xcconfig` with:
+   ```
+   GOOGLE_SIGN_IN_CLIENT_ID_REVERSED = com.googleusercontent.apps.939619699554-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
+   ```
+   Substitute the real REVERSED_CLIENT_ID from the staging plist. Commit this file — OAuth client IDs are public per Google's documentation.
+4. Switch the `#include?` line in `Release.xcconfig` to `google_sign_in.staging.xcconfig` before archiving (or wait for Phase D "Release-staging" Xcode configuration).
+
+**Why this matters:** without the right xcconfig include, iOS will not register the correct custom URL scheme for the OAuth callback. The sign-in flow will fail with an "OAuth scheme not registered" error on the first sign-in attempt — the intended failure mode (visible failure > silently bouncing through the prod OAuth client like the old hardcoded setup did).
+
+### Step 3 — SHA registration for Android (keystore steps)
+
+When you generate a release keystore, register its SHA-1 fingerprint with Firebase so Google Sign-In works on Android release builds:
+
+1. Extract the SHA-1 from your keystore:
+   ```bash
+   keytool -list -v -keystore /path/to/release.keystore -alias YOUR_KEY_ALIAS
+   ```
+   Copy the `SHA1:` line from the output.
+
+2. Go to **Firebase Console** → **Project Settings** → **Your apps** → select the Android app.
+3. Scroll to **SHA certificate fingerprints** → **Add fingerprint**.
+4. Paste the SHA-1 value and save.
+5. Re-download `google-services.json` and commit the updated file to `apps/shopkeeper_app/android/app/google-services.json`.
+
+Repeat for each environment (dev / staging / prod), using the corresponding keystore and Firebase project.
+
+---
+
+*Last updated: 2026-05-14 (Phase B prod-readiness — Android release signing + iOS permission strings + GoogleService-Info.plist setup).*
diff --git a/tools/seed_operator.mjs b/tools/seed_operator.mjs
new file mode 100644
index 0000000..0817b1b
--- /dev/null
+++ b/tools/seed_operator.mjs
@@ -0,0 +1,100 @@
+/**
+ * One-shot script: look up a Gmail user in Firebase Auth and create/update
+ * their Operator document in Firestore so the shopkeeper app authorises them.
+ *
+ * Usage:
+ *   node tools/seed_operator.mjs <email> <role> [shopId]
+ *
+ * role: bhaiya | beta | munshi
+ * shopId defaults to sunil-trading-company
+ *
+ * Requires GOOGLE_APPLICATION_CREDENTIALS or `firebase login` via ADC.
+ */
+
+import { initializeApp, cert, getApps } from 'firebase-admin/app';
+import { getAuth } from 'firebase-admin/auth';
+import { getFirestore, FieldValue } from 'firebase-admin/firestore';
+
+const [, , email, role = 'bhaiya', shopId = 'sunil-trading-company'] = process.argv;
+
+if (!email) {
+  console.error('Usage: node tools/seed_operator.mjs <email> [role] [shopId]');
+  process.exit(1);
+}
+
+const validRoles = ['bhaiya', 'beta', 'munshi'];
+if (!validRoles.includes(role)) {
+  console.error(`role must be one of: ${validRoles.join(', ')}`);
+  process.exit(1);
+}
+
+// Use Application Default Credentials (works with `firebase login --reauth` ADC
+// or a service account via GOOGLE_APPLICATION_CREDENTIALS).
+if (!getApps().length) {
+  initializeApp({ projectId: 'yugma-dukaan-dev' });
+}
+
+const auth = getAuth();
+const db = getFirestore();
+
+async function main() {
+  console.log(`Looking up ${email} in Firebase Auth (project: yugma-dukaan-dev)...`);
+
+  let userRecord;
+  try {
+    userRecord = await auth.getUserByEmail(email);
+  } catch (e) {
+    console.error(`User not found in Firebase Auth: ${e.message}`);
+    console.error('The user must sign in at least once before the operator doc can be created.');
+    process.exit(1);
+  }
+
+  const uid = userRecord.uid;
+  const displayName = userRecord.displayName ?? email.split('@')[0];
+  console.log(`Found: uid=${uid} displayName="${displayName}"`);
+
+  const docRef = db
+    .collection('shops')
+    .doc(shopId)
+    .collection('operators')
+    .doc(uid);
+
+  const existing = await docRef.get();
+  if (existing.exists) {
+    console.log(`Operator doc already exists — updating role to "${role}".`);
+    await docRef.set({ role }, { merge: true });
+  } else {
+    console.log(`Creating operator doc at shops/${shopId}/operators/${uid}...`);
+    await docRef.set({
+      uid,
+      shopId,                          // required by Operator.fromJson
+      displayName,
+      email,
+      role,
+      // permissions must be a map (OperatorPermissions fields), not an array.
+      // Defaults mirror OperatorPermissions() constructor — bhaiya gets full
+      // permissions; beta/munshi get restricted defaults.
+      permissions: {
+        canEditInventory: true,
+        canApproveDiscounts: role === 'bhaiya',
+        canRecordUdhaar: role === 'bhaiya' || role === 'munshi',
+        canDeleteOrders: role === 'bhaiya',
+        canManageOperators: role === 'bhaiya',
+      },
+      joinedAt: FieldValue.serverTimestamp(),
+      lastActiveAt: FieldValue.serverTimestamp(),
+    });
+  }
+
+  console.log(`Done. Operator "${displayName}" (${role}) can now sign in to the shopkeeper app.`);
+
+  // Optionally set custom claim so Firestore rules see request.auth.token.role.
+  console.log(`Setting custom claim role="${role}" on uid=${uid}...`);
+  await auth.setCustomUserClaims(uid, { role, shopId });
+  console.log('Custom claim set. User must sign out and back in (or force token refresh) to pick it up.');
+}
+
+main().catch((e) => {
+  console.error('Fatal:', e);
+  process.exit(1);
+});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/seed_operator.mjs | ForEach-Object {"{0,4}: {1}" -f ($global:so=$global:so+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 663ms:
   1: /**
   2:  * One-shot script: look up a Gmail user in Firebase Auth and create/update
   3:  * their Operator document in Firestore so the shopkeeper app authorises them.
   4:  *
   5:  * Usage:
   6:  *   node tools/seed_operator.mjs <email> <role> [shopId]
   7:  *
   8:  * role: bhaiya | beta | munshi
   9:  * shopId defaults to sunil-trading-company
  10:  *
  11:  * Requires GOOGLE_APPLICATION_CREDENTIALS or `firebase login` via ADC.
  12:  */
  13: 
  14: import { initializeApp, cert, getApps } from 'firebase-admin/app';
  15: import { getAuth } from 'firebase-admin/auth';
  16: import { getFirestore, FieldValue } from 'firebase-admin/firestore';
  17: 
  18: const [, , email, role = 'bhaiya', shopId = 'sunil-trading-company'] = process.argv;
  19: 
  20: if (!email) {
  21:   console.error('Usage: node tools/seed_operator.mjs <email> [role] [shopId]');
  22:   process.exit(1);
  23: }
  24: 
  25: const validRoles = ['bhaiya', 'beta', 'munshi'];
  26: if (!validRoles.includes(role)) {
  27:   console.error(`role must be one of: ${validRoles.join(', ')}`);
  28:   process.exit(1);
  29: }
  30: 
  31: // Use Application Default Credentials (works with `firebase login --reauth` ADC
  32: // or a service account via GOOGLE_APPLICATION_CREDENTIALS).
  33: if (!getApps().length) {
  34:   initializeApp({ projectId: 'yugma-dukaan-dev' });
  35: }
  36: 
  37: const auth = getAuth();
  38: const db = getFirestore();
  39: 
  40: async function main() {
  41:   console.log(`Looking up ${email} in Firebase Auth (project: yugma-dukaan-dev)...`);
  42: 
  43:   let userRecord;
  44:   try {
  45:     userRecord = await auth.getUserByEmail(email);
  46:   } catch (e) {
  47:     console.error(`User not found in Firebase Auth: ${e.message}`);
  48:     console.error('The user must sign in at least once before the operator doc can be created.');
  49:     process.exit(1);
  50:   }
  51: 
  52:   const uid = userRecord.uid;
  53:   const displayName = userRecord.displayName ?? email.split('@')[0];
  54:   console.log(`Found: uid=${uid} displayName="${displayName}"`);
  55: 
  56:   const docRef = db
  57:     .collection('shops')
  58:     .doc(shopId)
  59:     .collection('operators')
  60:     .doc(uid);
  61: 
  62:   const existing = await docRef.get();
  63:   if (existing.exists) {
  64:     console.log(`Operator doc already exists â€” updating role to "${role}".`);
  65:     await docRef.set({ role }, { merge: true });
  66:   } else {
  67:     console.log(`Creating operator doc at shops/${shopId}/operators/${uid}...`);
  68:     await docRef.set({
  69:       uid,
  70:       shopId,                          // required by Operator.fromJson
  71:       displayName,
  72:       email,
  73:       role,
  74:       // permissions must be a map (OperatorPermissions fields), not an array.
  75:       // Defaults mirror OperatorPermissions() constructor â€” bhaiya gets full
  76:       // permissions; beta/munshi get restricted defaults.
  77:       permissions: {
  78:         canEditInventory: true,
  79:         canApproveDiscounts: role === 'bhaiya',
  80:         canRecordUdhaar: role === 'bhaiya' || role === 'munshi',
  81:         canDeleteOrders: role === 'bhaiya',
  82:         canManageOperators: role === 'bhaiya',
  83:       },
  84:       joinedAt: FieldValue.serverTimestamp(),
  85:       lastActiveAt: FieldValue.serverTimestamp(),
  86:     });
  87:   }
  88: 
  89:   console.log(`Done. Operator "${displayName}" (${role}) can now sign in to the shopkeeper app.`);
  90: 
  91:   // Optionally set custom claim so Firestore rules see request.auth.token.role.
  92:   console.log(`Setting custom claim role="${role}" on uid=${uid}...`);
  93:   await auth.setCustomUserClaims(uid, { role, shopId });
  94:   console.log('Custom claim set. User must sign out and back in (or force token refresh) to pick it up.');
  95: }
  96: 
  97: main().catch((e) => {
  98:   console.error('Fatal:', e);
  99:   process.exit(1);
 100: });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 54a445d999f177800e8c37779cb50b4fa524054a -- tools/run_rules_tests.sh tools/run_rules_tests.bat tools/src/bhaiya_permissions.test.ts tools/src/cross_tenant_integrity.test.ts | Select-Object -First 400' in C:\Alok\Business Projects\Almira-Project
2026-05-16T12:43:24.445709Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
diff --git a/tools/run_rules_tests.bat b/tools/run_rules_tests.bat
new file mode 100644
index 0000000..e6dbee9
--- /dev/null
+++ b/tools/run_rules_tests.bat
@@ -0,0 +1,9 @@
+@echo off
+REM Run Firestore + Storage rules tests via firebase emulators:exec (Windows)
+REM Usage: from repo root: tools\run_rules_tests.bat
+REM        or: cd tools && ..\run_rules_tests.bat
+REM
+REM Requirements: firebase-tools installed globally (npm i -g firebase-tools)
+
+cd /d "%~dp0\.."
+firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test "cd tools && npm run test:rules -- --runInBand --testPathPattern=src/"
diff --git a/tools/run_rules_tests.sh b/tools/run_rules_tests.sh
new file mode 100644
index 0000000..006239c
--- /dev/null
+++ b/tools/run_rules_tests.sh
@@ -0,0 +1,17 @@
+#!/usr/bin/env bash
+# Run Firestore + Storage rules tests via firebase emulators:exec
+# so the emulator starts automatically and tests don't need ECONNREFUSED.
+#
+# Usage (from repo root or tools/):
+#   ./tools/run_rules_tests.sh
+#
+# Requirements: firebase-tools installed globally (npm i -g firebase-tools)
+
+set -euo pipefail
+
+cd "$(dirname "$0")/.."  # repo root
+
+firebase emulators:exec \
+  --only firestore,storage \
+  --project yugma-dukaan-rules-test \
+  "cd tools && npm run test:rules -- --runInBand --testPathPattern='src/'"
diff --git a/tools/src/bhaiya_permissions.test.ts b/tools/src/bhaiya_permissions.test.ts
new file mode 100644
index 0000000..40a3fc8
--- /dev/null
+++ b/tools/src/bhaiya_permissions.test.ts
@@ -0,0 +1,267 @@
+// =============================================================================
+// bhaiya_permissions.test.ts
+//
+// Role-based permission tests for bhaiya-only Firestore and Storage paths.
+//
+// Covers:
+//   Firestore:
+//     1. bhaiya CAN write to /shops/{shopId}/theme/current
+//     2. beta  CANNOT write to /shops/{shopId}/theme/current
+//     3. munshi CANNOT write to /shops/{shopId}/theme/current
+//     4. bhaiya CAN update shopLifecycle on /shops/{shopId}
+//     5. beta  CANNOT update shopLifecycle on /shops/{shopId}
+//     6. munshi CANNOT update shopLifecycle on /shops/{shopId}
+//     7. any operator CAN update operational fields (presence/isOnline)
+//        on /shops/{shopId} (non-bhaiya-only fields)
+//
+//   Storage:
+//     8. bhaiya CAN write branding to /shops/{shopId}/branding/face.jpg
+//     9. beta   CANNOT write branding (bhaiya-only after Sprint 3 tightening)
+//    10. munshi  CANNOT write branding
+//    11. bhaiya CAN write voice notes
+//    12. beta   CAN write voice notes (bhaiya + beta per voiceNotes Firestore rule)
+//    13. munshi  CANNOT write voice notes (Storage uses isShopOperator — the
+//                munshi exclusion lives in the Firestore voiceNotes sub-collection
+//                rule; Storage voice_notes are written via isShopOperator which
+//                includes munshi. This test documents the current Storage state.)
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
+import { doc, setDoc, updateDoc } from 'firebase/firestore';
+import firebase from 'firebase/compat/app';
+import 'firebase/compat/storage';
+import { readFileSync } from 'fs';
+import { resolve } from 'path';
+
+const PROJECT_ID = 'yugma-dukaan-rules-test';
+const FIRESTORE_RULES_PATH = resolve(__dirname, '../../firestore.rules');
+const STORAGE_RULES_PATH   = resolve(__dirname, '../../storage.rules');
+
+const SHOP_ID = 'shop_bhaiya_perm_test';
+
+// Small PNG magic bytes — rules only check contentType metadata.
+const IMAGE_BYTES = new Uint8Array([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
+const AUDIO_BYTES = new Uint8Array([0xFF, 0xF1, 0x50, 0x80, 0x00, 0x1F, 0x00, 0x00]);
+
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
+  // Seed the shop document so shopIsWritable() lookups resolve correctly.
+  await testEnv.withSecurityRulesDisabled(async (ctx) => {
+    const db = ctx.firestore();
+    await db.collection('shops').doc(SHOP_ID).set({
+      shopId: SHOP_ID,
+      shopLifecycle: 'active',
+      shopLifecycleChangedAt: new Date(),
+      brandName: 'Test Bhaiya Shop',
+      isOnline: false,
+      presence: 'offline',
+      taglineDevanagari: 'टेस्ट',
+      taglineEnglish: 'test',
+    });
+
+    // Seed the theme doc so bhaiya can update (merge: true) it.
+    await db
+      .collection('shops')
+      .doc(SHOP_ID)
+      .collection('theme')
+      .doc('current')
+      .set({ shopId: SHOP_ID, primaryColorHex: '#7B1F1F', version: 1 });
+  });
+});
+
+// ---- Auth context helpers ----------------------------------------------------
+
+function asBhaiya() {
+  return testEnv.authenticatedContext(`op-${SHOP_ID}-bhaiya`, {
+    shopId: SHOP_ID,
+    role: 'bhaiya',
+    firebase: { sign_in_provider: 'google.com' },
+  });
+}
+
+function asBeta() {
+  return testEnv.authenticatedContext(`op-${SHOP_ID}-beta`, {
+    shopId: SHOP_ID,
+    role: 'beta',
+    firebase: { sign_in_provider: 'google.com' },
+  });
+}
+
+function asMunshi() {
+  return testEnv.authenticatedContext(`op-${SHOP_ID}-munshi`, {
+    shopId: SHOP_ID,
+    role: 'munshi',
+    firebase: { sign_in_provider: 'google.com' },
+  });
+}
+
+// =============================================================================
+// Firestore — /shops/{shopId}/theme/{themeDocId}
+// =============================================================================
+
+describe('Firestore — /shops/{shopId}/theme (bhaiya-only write)', () => {
+  const themeData = { primaryColorHex: '#FFFFFF', updatedAt: new Date() };
+
+  test('bhaiya CAN write to /theme/current', async () => {
+    const db = asBhaiya().firestore();
+    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
+    await assertSucceeds(setDoc(ref, themeData, { merge: true }));
+  });
+
+  test('beta CANNOT write to /theme/current', async () => {
+    const db = asBeta().firestore();
+    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
+    await assertFails(setDoc(ref, themeData, { merge: true }));
+  });
+
+  test('munshi CANNOT write to /theme/current', async () => {
+    const db = asMunshi().firestore();
+    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
+    await assertFails(setDoc(ref, themeData, { merge: true }));
+  });
+});
+
+// =============================================================================
+// Firestore — /shops/{shopId} bhaiya-only fields (shopLifecycle)
+// =============================================================================
+
+describe('Firestore — /shops/{shopId} shopLifecycle update (bhaiya-only)', () => {
+  test('bhaiya CAN update shopLifecycle on /shops/{shopId}', async () => {
+    const db = asBhaiya().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertSucceeds(updateDoc(ref, {
+      shopLifecycle: 'deactivating',
+      shopLifecycleChangedAt: new Date(),
+      shopLifecycleReason: 'retiring',
+    }));
+  });
+
+  test('beta CANNOT update shopLifecycle on /shops/{shopId}', async () => {
+    const db = asBeta().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertFails(updateDoc(ref, {
+      shopLifecycle: 'deactivating',
+      shopLifecycleChangedAt: new Date(),
+      shopLifecycleReason: 'no permission',
+    }));
+  });
+
+  test('munshi CANNOT update shopLifecycle on /shops/{shopId}', async () => {
+    const db = asMunshi().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertFails(updateDoc(ref, {
+      shopLifecycle: 'deactivating',
+      shopLifecycleChangedAt: new Date(),
+      shopLifecycleReason: 'no permission',
+    }));
+  });
+
+  test('beta CAN update non-bhaiya-only operational fields (presence)', async () => {
+    // Verify the operational-field path is NOT accidentally locked to bhaiya.
+    const db = asBeta().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertSucceeds(updateDoc(ref, { isOnline: true, lastActiveAt: new Date() }));
+  });
+
+  test('munshi CAN update non-bhaiya-only operational fields (presence)', async () => {
+    const db = asMunshi().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertSucceeds(updateDoc(ref, { isOnline: true, lastActiveAt: new Date() }));
+  });
+});
+
+// =============================================================================
+// Storage — /shops/{shopId}/branding (bhaiya-only write)
+// =============================================================================
+
+describe('Storage — /shops/{shopId}/branding (bhaiya-only write)', () => {
+  test('bhaiya CAN upload branding (face.jpg)', async () => {
+    const storage = asBhaiya().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
+    await assertSucceeds(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
+  });
+
+  test('beta CANNOT upload branding (bhaiya-only after Sprint 3 tightening)', async () => {
+    const storage = asBeta().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
+    await assertFails(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
+  });
+
+  test('munshi CANNOT upload branding', async () => {
+    const storage = asMunshi().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
+    await assertFails(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
+  });
+});
+
+// =============================================================================
+// Storage — /shops/{shopId}/voice_notes (bhaiya + beta; munshi excluded)
+//
+// Per SAD §5 + voiceNotes Firestore rule: only bhaiya + beta record voice
+// notes. The Storage voice_notes rule additionally blocks munshi at the
+// binary-upload layer (defence-in-depth: `role != 'munshi'` added to prevent
+// orphaned audio files when the Firestore metadata write is rejected).
+// =============================================================================
+
+describe('Storage — /shops/{shopId}/voice_notes (bhaiya + beta access)', () => {
+  test('bhaiya CAN write a voice note', async () => {
+    const storage = asBhaiya().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/greeting.aac`);
+    await assertSucceeds(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('beta CAN write a voice note', async () => {
+    const storage = asBeta().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/reply.aac`);
+    await assertSucceeds(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  // Storage layer now also blocks munshi (role != 'munshi' in voice_notes write rule).
+  // This prevents orphaned audio blobs when the Firestore metadata doc is rejected.
+  test('munshi CANNOT write audio at Storage layer (blocked at both layers)', async () => {
+    const storage = asMunshi().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/munshi-attempt.aac`);
+    await assertFails(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+});
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index b4c52f9..1eb69ee 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1730,17 +1730,26 @@ describe('Cross-tenant integrity (rules.test)', () => {
     test('thread owner can send message (no false positive)', async () => {
       const uid = 'cust-shop_1-uid';
       const db = ctxAsCustomer('shop_1', uid).firestore();
+      // The B6 message rule requires messageId == path messageId, so we use
+      // .doc(id).set(body) to pin the doc-id ↔ field-id contract. This
+      // matches what CommsChannelFirestore actually does in production.
+      const messageId = 'm-thread-owner-happy';
       await assertSucceeds(
         db
-          .collection('shops')
-          .doc('shop_1')
-          .collection('chatThreads')
-          .doc('thread-p1')
-          .collection('messages')
-          .add({
+          .doc(
+            `shops/shop_1/chatThreads/thread-p1/messages/${messageId}`,
+          )
+          .set({
+            messageId,
+            shopId: 'shop_1',
+            threadId: 'thread-p1',
+            projectId: 'thread-p1',
+            type: 'text',
             authorUid: uid,
-            text: 'Hello from the owner',
-            createdAt: new Date(),
+            authorRole: 'customer',
+            sentAt: new Date(),
+            readByUids: [],
+            textBody: 'Hello from the owner',
           }),
       );
     });
@@ -3850,4 +3859,647 @@ describe('Cross-tenant integrity (rules.test)', () => {
       );
     });
   });
+
+  // ---------------------------------------------------------------------------
+  // B3 — Multi-shop operator tenant isolation at /shops/{shopId}/operators
+  //
+  // Locks the rule-layer contract that backs the Dart-side OpsAuthController
+  // fix: an operator with shopId='shop_X' MUST read their own operator doc
+  // under /shops/shop_X/operators/{uid}, and MUST NOT be able to read any
+  // other shop's operator collection. A Google-signed user with no shopId
+  // claim MUST not be able to read any /shops/*/operators path — this closes
+  // the previous "fall back to flagshipShopId" attack window where a
+  // foreign Google user could read the flagship shop's operator roster.
+  // ---------------------------------------------------------------------------
+
+  describe('B3 — operator-doc tenant isolation (multi-shop auth)', () => {
+    test('shop_1 operator CAN read own /shops/shop_1/operators/{uid}', async () => {
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertSucceeds(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('operators')
+          .doc('op-shop_1-owner')
+          .get(),
+      );
+    });
+
+    test('shop_1 operator CANNOT read /shops/shop_0/operators (cross-tenant)', async () => {
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_0')
+          .collection('operators')
+          .doc('op-shop_0-owner')
+          .get(),
+      );
+    });
+
+    test('Google-signed user WITHOUT shopId claim CANNOT read any operators collection', async () => {
+      // This is the regression test for the flagship-fallback bug.
+      // Previously, OpsAuthController used ShopIdProvider.flagshipShopId
+      // when the shopId claim was missing, which would have probed the
+      // flagship shop's operator collection. The rule layer must deny it
+      // regardless — defense-in-depth alongside the auth_controller fix.
+      const ctx = testEnv.authenticatedContext('google-no-claim', {
+        firebase: { sign_in_provider: 'google.com' },
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

 exited 1 in 533ms:
diff --git a/tools/run_rules_tests.bat b/tools/run_rules_tests.bat
new file mode 100644
index 0000000..e6dbee9
--- /dev/null
+++ b/tools/run_rules_tests.bat
@@ -0,0 +1,9 @@
+@echo off
+REM Run Firestore + Storage rules tests via firebase emulators:exec (Windows)
+REM Usage: from repo root: tools\run_rules_tests.bat
+REM        or: cd tools && ..\run_rules_tests.bat
+REM
+REM Requirements: firebase-tools installed globally (npm i -g firebase-tools)
+
+cd /d "%~dp0\.."
+firebase emulators:exec --only firestore,storage --project yugma-dukaan-rules-test "cd tools && npm run test:rules -- --runInBand --testPathPattern=src/"
diff --git a/tools/run_rules_tests.sh b/tools/run_rules_tests.sh
new file mode 100644
index 0000000..006239c
--- /dev/null
+++ b/tools/run_rules_tests.sh
@@ -0,0 +1,17 @@
+#!/usr/bin/env bash
+# Run Firestore + Storage rules tests via firebase emulators:exec
+# so the emulator starts automatically and tests don't need ECONNREFUSED.
+#
+# Usage (from repo root or tools/):
+#   ./tools/run_rules_tests.sh
+#
+# Requirements: firebase-tools installed globally (npm i -g firebase-tools)
+
+set -euo pipefail
+
+cd "$(dirname "$0")/.."  # repo root
+
+firebase emulators:exec \
+  --only firestore,storage \
+  --project yugma-dukaan-rules-test \
+  "cd tools && npm run test:rules -- --runInBand --testPathPattern='src/'"
diff --git a/tools/src/bhaiya_permissions.test.ts b/tools/src/bhaiya_permissions.test.ts
new file mode 100644
index 0000000..40a3fc8
--- /dev/null
+++ b/tools/src/bhaiya_permissions.test.ts
@@ -0,0 +1,267 @@
+// =============================================================================
+// bhaiya_permissions.test.ts
+//
+// Role-based permission tests for bhaiya-only Firestore and Storage paths.
+//
+// Covers:
+//   Firestore:
+//     1. bhaiya CAN write to /shops/{shopId}/theme/current
+//     2. beta  CANNOT write to /shops/{shopId}/theme/current
+//     3. munshi CANNOT write to /shops/{shopId}/theme/current
+//     4. bhaiya CAN update shopLifecycle on /shops/{shopId}
+//     5. beta  CANNOT update shopLifecycle on /shops/{shopId}
+//     6. munshi CANNOT update shopLifecycle on /shops/{shopId}
+//     7. any operator CAN update operational fields (presence/isOnline)
+//        on /shops/{shopId} (non-bhaiya-only fields)
+//
+//   Storage:
+//     8. bhaiya CAN write branding to /shops/{shopId}/branding/face.jpg
+//     9. beta   CANNOT write branding (bhaiya-only after Sprint 3 tightening)
+//    10. munshi  CANNOT write branding
+//    11. bhaiya CAN write voice notes
+//    12. beta   CAN write voice notes (bhaiya + beta per voiceNotes Firestore rule)
+//    13. munshi  CANNOT write voice notes (Storage uses isShopOperator — the
+//                munshi exclusion lives in the Firestore voiceNotes sub-collection
+//                rule; Storage voice_notes are written via isShopOperator which
+//                includes munshi. This test documents the current Storage state.)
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
+import { doc, setDoc, updateDoc } from 'firebase/firestore';
+import firebase from 'firebase/compat/app';
+import 'firebase/compat/storage';
+import { readFileSync } from 'fs';
+import { resolve } from 'path';
+
+const PROJECT_ID = 'yugma-dukaan-rules-test';
+const FIRESTORE_RULES_PATH = resolve(__dirname, '../../firestore.rules');
+const STORAGE_RULES_PATH   = resolve(__dirname, '../../storage.rules');
+
+const SHOP_ID = 'shop_bhaiya_perm_test';
+
+// Small PNG magic bytes — rules only check contentType metadata.
+const IMAGE_BYTES = new Uint8Array([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
+const AUDIO_BYTES = new Uint8Array([0xFF, 0xF1, 0x50, 0x80, 0x00, 0x1F, 0x00, 0x00]);
+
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
+  // Seed the shop document so shopIsWritable() lookups resolve correctly.
+  await testEnv.withSecurityRulesDisabled(async (ctx) => {
+    const db = ctx.firestore();
+    await db.collection('shops').doc(SHOP_ID).set({
+      shopId: SHOP_ID,
+      shopLifecycle: 'active',
+      shopLifecycleChangedAt: new Date(),
+      brandName: 'Test Bhaiya Shop',
+      isOnline: false,
+      presence: 'offline',
+      taglineDevanagari: 'टेस्ट',
+      taglineEnglish: 'test',
+    });
+
+    // Seed the theme doc so bhaiya can update (merge: true) it.
+    await db
+      .collection('shops')
+      .doc(SHOP_ID)
+      .collection('theme')
+      .doc('current')
+      .set({ shopId: SHOP_ID, primaryColorHex: '#7B1F1F', version: 1 });
+  });
+});
+
+// ---- Auth context helpers ----------------------------------------------------
+
+function asBhaiya() {
+  return testEnv.authenticatedContext(`op-${SHOP_ID}-bhaiya`, {
+    shopId: SHOP_ID,
+    role: 'bhaiya',
+    firebase: { sign_in_provider: 'google.com' },
+  });
+}
+
+function asBeta() {
+  return testEnv.authenticatedContext(`op-${SHOP_ID}-beta`, {
+    shopId: SHOP_ID,
+    role: 'beta',
+    firebase: { sign_in_provider: 'google.com' },
+  });
+}
+
+function asMunshi() {
+  return testEnv.authenticatedContext(`op-${SHOP_ID}-munshi`, {
+    shopId: SHOP_ID,
+    role: 'munshi',
+    firebase: { sign_in_provider: 'google.com' },
+  });
+}
+
+// =============================================================================
+// Firestore — /shops/{shopId}/theme/{themeDocId}
+// =============================================================================
+
+describe('Firestore — /shops/{shopId}/theme (bhaiya-only write)', () => {
+  const themeData = { primaryColorHex: '#FFFFFF', updatedAt: new Date() };
+
+  test('bhaiya CAN write to /theme/current', async () => {
+    const db = asBhaiya().firestore();
+    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
+    await assertSucceeds(setDoc(ref, themeData, { merge: true }));
+  });
+
+  test('beta CANNOT write to /theme/current', async () => {
+    const db = asBeta().firestore();
+    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
+    await assertFails(setDoc(ref, themeData, { merge: true }));
+  });
+
+  test('munshi CANNOT write to /theme/current', async () => {
+    const db = asMunshi().firestore();
+    const ref = doc(db, 'shops', SHOP_ID, 'theme', 'current');
+    await assertFails(setDoc(ref, themeData, { merge: true }));
+  });
+});
+
+// =============================================================================
+// Firestore — /shops/{shopId} bhaiya-only fields (shopLifecycle)
+// =============================================================================
+
+describe('Firestore — /shops/{shopId} shopLifecycle update (bhaiya-only)', () => {
+  test('bhaiya CAN update shopLifecycle on /shops/{shopId}', async () => {
+    const db = asBhaiya().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertSucceeds(updateDoc(ref, {
+      shopLifecycle: 'deactivating',
+      shopLifecycleChangedAt: new Date(),
+      shopLifecycleReason: 'retiring',
+    }));
+  });
+
+  test('beta CANNOT update shopLifecycle on /shops/{shopId}', async () => {
+    const db = asBeta().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertFails(updateDoc(ref, {
+      shopLifecycle: 'deactivating',
+      shopLifecycleChangedAt: new Date(),
+      shopLifecycleReason: 'no permission',
+    }));
+  });
+
+  test('munshi CANNOT update shopLifecycle on /shops/{shopId}', async () => {
+    const db = asMunshi().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertFails(updateDoc(ref, {
+      shopLifecycle: 'deactivating',
+      shopLifecycleChangedAt: new Date(),
+      shopLifecycleReason: 'no permission',
+    }));
+  });
+
+  test('beta CAN update non-bhaiya-only operational fields (presence)', async () => {
+    // Verify the operational-field path is NOT accidentally locked to bhaiya.
+    const db = asBeta().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertSucceeds(updateDoc(ref, { isOnline: true, lastActiveAt: new Date() }));
+  });
+
+  test('munshi CAN update non-bhaiya-only operational fields (presence)', async () => {
+    const db = asMunshi().firestore();
+    const ref = doc(db, 'shops', SHOP_ID);
+    await assertSucceeds(updateDoc(ref, { isOnline: true, lastActiveAt: new Date() }));
+  });
+});
+
+// =============================================================================
+// Storage — /shops/{shopId}/branding (bhaiya-only write)
+// =============================================================================
+
+describe('Storage — /shops/{shopId}/branding (bhaiya-only write)', () => {
+  test('bhaiya CAN upload branding (face.jpg)', async () => {
+    const storage = asBhaiya().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
+    await assertSucceeds(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
+  });
+
+  test('beta CANNOT upload branding (bhaiya-only after Sprint 3 tightening)', async () => {
+    const storage = asBeta().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
+    await assertFails(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
+  });
+
+  test('munshi CANNOT upload branding', async () => {
+    const storage = asMunshi().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
+    await assertFails(upload(ref, IMAGE_BYTES, { contentType: 'image/jpeg' }));
+  });
+});
+
+// =============================================================================
+// Storage — /shops/{shopId}/voice_notes (bhaiya + beta; munshi excluded)
+//
+// Per SAD §5 + voiceNotes Firestore rule: only bhaiya + beta record voice
+// notes. The Storage voice_notes rule additionally blocks munshi at the
+// binary-upload layer (defence-in-depth: `role != 'munshi'` added to prevent
+// orphaned audio files when the Firestore metadata write is rejected).
+// =============================================================================
+
+describe('Storage — /shops/{shopId}/voice_notes (bhaiya + beta access)', () => {
+  test('bhaiya CAN write a voice note', async () => {
+    const storage = asBhaiya().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/greeting.aac`);
+    await assertSucceeds(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  test('beta CAN write a voice note', async () => {
+    const storage = asBeta().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/reply.aac`);
+    await assertSucceeds(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+
+  // Storage layer now also blocks munshi (role != 'munshi' in voice_notes write rule).
+  // This prevents orphaned audio blobs when the Firestore metadata doc is rejected.
+  test('munshi CANNOT write audio at Storage layer (blocked at both layers)', async () => {
+    const storage = asMunshi().storage();
+    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/munshi-attempt.aac`);
+    await assertFails(upload(ref, AUDIO_BYTES, { contentType: 'audio/aac' }));
+  });
+});
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index b4c52f9..1eb69ee 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1730,17 +1730,26 @@ describe('Cross-tenant integrity (rules.test)', () => {
     test('thread owner can send message (no false positive)', async () => {
       const uid = 'cust-shop_1-uid';
       const db = ctxAsCustomer('shop_1', uid).firestore();
+      // The B6 message rule requires messageId == path messageId, so we use
+      // .doc(id).set(body) to pin the doc-id ↔ field-id contract. This
+      // matches what CommsChannelFirestore actually does in production.
+      const messageId = 'm-thread-owner-happy';
       await assertSucceeds(
         db
-          .collection('shops')
-          .doc('shop_1')
-          .collection('chatThreads')
-          .doc('thread-p1')
-          .collection('messages')
-          .add({
+          .doc(
+            `shops/shop_1/chatThreads/thread-p1/messages/${messageId}`,
+          )
+          .set({
+            messageId,
+            shopId: 'shop_1',
+            threadId: 'thread-p1',
+            projectId: 'thread-p1',
+            type: 'text',
             authorUid: uid,
-            text: 'Hello from the owner',
-            createdAt: new Date(),
+            authorRole: 'customer',
+            sentAt: new Date(),
+            readByUids: [],
+            textBody: 'Hello from the owner',
           }),
       );
     });
@@ -3850,4 +3859,647 @@ describe('Cross-tenant integrity (rules.test)', () => {
       );
     });
   });
+
+  // ---------------------------------------------------------------------------
+  // B3 — Multi-shop operator tenant isolation at /shops/{shopId}/operators
+  //
+  // Locks the rule-layer contract that backs the Dart-side OpsAuthController
+  // fix: an operator with shopId='shop_X' MUST read their own operator doc
+  // under /shops/shop_X/operators/{uid}, and MUST NOT be able to read any
+  // other shop's operator collection. A Google-signed user with no shopId
+  // claim MUST not be able to read any /shops/*/operators path — this closes
+  // the previous "fall back to flagshipShopId" attack window where a
+  // foreign Google user could read the flagship shop's operator roster.
+  // ---------------------------------------------------------------------------
+
+  describe('B3 — operator-doc tenant isolation (multi-shop auth)', () => {
+    test('shop_1 operator CAN read own /shops/shop_1/operators/{uid}', async () => {
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertSucceeds(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('operators')
+          .doc('op-shop_1-owner')
+          .get(),
+      );
+    });
+
+    test('shop_1 operator CANNOT read /shops/shop_0/operators (cross-tenant)', async () => {
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_0')
+          .collection('operators')
+          .doc('op-shop_0-owner')
+          .get(),
+      );
+    });
+
+    test('Google-signed user WITHOUT shopId claim CANNOT read any operators collection', async () => {
+      // This is the regression test for the flagship-fallback bug.
+      // Previously, OpsAuthController used ShopIdProvider.flagshipShopId
+      // when the shopId claim was missing, which would have probed the
+      // flagship shop's operator collection. The rule layer must deny it
+      // regardless — defense-in-depth alongside the auth_controller fix.
+      const ctx = testEnv.authenticatedContext('google-no-claim', {
+        firebase: { sign_in_provider: 'google.com' },
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"chat_voice_notes\\|voice_notes\\|anonymous.*voice\\|storage\" tools/src/cross_tenant_integrity.test.ts tools/src/bhaiya_permissions.test.ts | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 528ms:
tools/src/bhaiya_permissions.test.ts:25://                rule; Storage voice_notes are written via isShopOperator which
tools/src/bhaiya_permissions.test.ts:28:// Run: firebase emulators:exec --only firestore,storage \
tools/src/bhaiya_permissions.test.ts:41:import 'firebase/compat/storage';
tools/src/bhaiya_permissions.test.ts:47:const STORAGE_RULES_PATH   = resolve(__dirname, '../../storage.rules');
tools/src/bhaiya_permissions.test.ts:56:  ref: firebase.storage.Reference,
tools/src/bhaiya_permissions.test.ts:73:    storage: {
tools/src/bhaiya_permissions.test.ts:220:    const storage = asBhaiya().storage();
tools/src/bhaiya_permissions.test.ts:221:    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
tools/src/bhaiya_permissions.test.ts:226:    const storage = asBeta().storage();
tools/src/bhaiya_permissions.test.ts:227:    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
tools/src/bhaiya_permissions.test.ts:232:    const storage = asMunshi().storage();
tools/src/bhaiya_permissions.test.ts:233:    const ref = storage.ref(`shops/${SHOP_ID}/branding/face.jpg`);
tools/src/bhaiya_permissions.test.ts:239:// Storage — /shops/{shopId}/voice_notes (bhaiya + beta; munshi excluded)
tools/src/bhaiya_permissions.test.ts:242:// notes. The Storage voice_notes rule additionally blocks munshi at the
tools/src/bhaiya_permissions.test.ts:247:describe('Storage — /shops/{shopId}/voice_notes (bhaiya + beta access)', () => {
tools/src/bhaiya_permissions.test.ts:249:    const storage = asBhaiya().storage();
tools/src/bhaiya_permissions.test.ts:250:    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/greeting.aac`);
tools/src/bhaiya_permissions.test.ts:255:    const storage = asBeta().storage();
tools/src/bhaiya_permissions.test.ts:256:    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/reply.aac`);
tools/src/bhaiya_permissions.test.ts:260:  // Storage layer now also blocks munshi (role != 'munshi' in voice_notes write rule).
tools/src/bhaiya_permissions.test.ts:263:    const storage = asMunshi().storage();
tools/src/bhaiya_permissions.test.ts:264:    const ref = storage.ref(`shops/${SHOP_ID}/voice_notes/munshi-attempt.aac`);
tools/src/cross_tenant_integrity.test.ts:223:          storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"collection('shops')\\|doc(shopId).*set\\|update\" apps/shopkeeper_app/lib/features/settings/settings_screen.dart apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 489ms:
apps/shopkeeper_app/lib/features/presence/presence_toggle_screen.dart:273:          .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:5:// AC #2: saving updates Firestore + bumps version
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:124:              .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:137:            // Normalize updatedAt timestamp
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:138:            if (raw['updatedAt'] is Timestamp) {
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:139:              raw['updatedAt'] =
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:140:                  (raw['updatedAt'] as Timestamp).toDate().toIso8601String();
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:406:          .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:524:                  .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:530:                'updatedAt': FieldValue.serverTimestamp(),
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:568:        .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:574:      'updatedAt': FieldValue.serverTimestamp(),
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:691:          .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:752:        .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:763:      // AC #2: update Firestore + bump version
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:765:          .collection('shops')
apps/shopkeeper_app/lib/features/settings/settings_screen.dart:778:        'updatedAt': FieldValue.serverTimestamp(),
apps/shopkeeper_app/lib/features/settings/shop_deactivation_screen.dart:335:          .collection('shops')
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:67:              .collection('shops')
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:241:                    .collection('shops')
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:249:                  'updatedAt': FieldValue.serverTimestamp(),
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:335:                .collection('shops')
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:343:              'updatedAt': FieldValue.serverTimestamp(),
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:410:          .collection('shops')
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:429:          .collection('shops')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/settings/settings_screen.dart | Select-Object -Skip 380 -First 180 | ForEach-Object {"{0,4}: {1}" -f ($global:set=380+($global:setc=$global:setc+1)), $_}; Get-Content apps/shopkeeper_app/lib/features/settings/settings_screen.dart | Select-Object -Skip 740 -First 60 | ForEach-Object {"{0,4}: {1}" -f ($global:set2=740+($global:set2c=$global:set2c+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 635ms:
 381:         children: [
 382:           Icon(
 383:             enabled ? Icons.check_circle : Icons.cancel_outlined,
 384:             size: 18,
 385:             color: enabled ? YugmaColors.primary : YugmaColors.textMuted,
 386:           ),
 387:           const SizedBox(width: YugmaSpacing.s2),
 388:           Text(
 389:             name,
 390:             style: TextStyle(
 391:               fontFamily: YugmaFonts.enBody,
 392:               fontSize: YugmaTypeScale.body,
 393:               color: YugmaColors.textPrimary,
 394:             ),
 395:           ),
 396:         ],
 397:       ),
 398:     );
 399:   }
 400: 
 401:   Widget _operatorsSection(String shopId, AppStrings strings) {
 402:     final currentUid =
 403:         ref.read(opsAuthControllerProvider).valueOrNull?.user?.uid;
 404:     return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
 405:       stream: FirebaseFirestore.instance
 406:           .collection('shops')
 407:           .doc(shopId)
 408:           .collection('operators')
 409:           .snapshots(),
 410:       builder: (context, snapshot) {
 411:         if (!snapshot.hasData) {
 412:           return const SizedBox(height: 40);
 413:         }
 414:         final docs = snapshot.data!.docs;
 415:         return Column(
 416:           children: [
 417:             ...docs.map((doc) {
 418:               final data = doc.data();
 419:               final name = data['displayName'] as String? ?? doc.id;
 420:               final role = data['role'] as String? ?? 'unknown';
 421:               final isSelf = doc.id == currentUid;
 422:               return Container(
 423:                 margin: const EdgeInsets.only(bottom: YugmaSpacing.s1),
 424:                 padding: const EdgeInsets.all(YugmaSpacing.s3),
 425:                 decoration: BoxDecoration(
 426:                   color: YugmaColors.surface,
 427:                   borderRadius: BorderRadius.circular(YugmaRadius.md),
 428:                   border: Border.all(color: YugmaColors.divider),
 429:                 ),
 430:                 child: Row(
 431:                   children: [
 432:                     Icon(Icons.person_outline,
 433:                         color: YugmaColors.primary, size: 20),
 434:                     const SizedBox(width: YugmaSpacing.s2),
 435:                     Expanded(
 436:                       child: Text(
 437:                         name,
 438:                         style: TextStyle(
 439:                           fontFamily: YugmaFonts.devaBody,
 440:                           fontSize: YugmaTypeScale.body,
 441:                           color: YugmaColors.textPrimary,
 442:                         ),
 443:                       ),
 444:                     ),
 445:                     Container(
 446:                       padding: const EdgeInsets.symmetric(
 447:                         horizontal: YugmaSpacing.s2,
 448:                         vertical: 2,
 449:                       ),
 450:                       decoration: BoxDecoration(
 451:                         color: YugmaColors.accent.withValues(alpha: 0.15),
 452:                         borderRadius: BorderRadius.circular(YugmaRadius.sm),
 453:                       ),
 454:                       child: Text(
 455:                         role,
 456:                         style: TextStyle(
 457:                           fontFamily: YugmaFonts.enBody,
 458:                           fontSize: YugmaTypeScale.caption,
 459:                           color: YugmaColors.accent,
 460:                         ),
 461:                       ),
 462:                     ),
 463:                     // D-10: Remove button (bhaiya-only, hidden for self per
 464:                     // firestore.rules)
 465:                     if (!isSelf)
 466:                       IconButton(
 467:                         onPressed: () => _removeOperator(shopId, doc.id),
 468:                         icon: Icon(Icons.close,
 469:                             color: YugmaColors.textMuted, size: 18),
 470:                         tooltip: strings.settingsRemoveOperator,
 471:                         padding: EdgeInsets.zero,
 472:                         constraints: const BoxConstraints(),
 473:                       ),
 474:                   ],
 475:                 ),
 476:               );
 477:             }),
 478:             // D-10: Add operator button
 479:             const SizedBox(height: YugmaSpacing.s2),
 480:             _actionTile(
 481:               icon: Icons.person_add,
 482:               label: strings.settingsAddOperator,
 483:               onTap: () => _addOperator(shopId),
 484:             ),
 485:           ],
 486:         );
 487:       },
 488:     );
 489:   }
 490: 
 491:   // ---- D-10: Color picker ----
 492:   void _showColorPicker(
 493:     BuildContext context,
 494:     ShopThemeTokens tokens,
 495:     String shopId,
 496:   ) {
 497:     final currentHex = tokens.primaryColorHex;
 498:     Color pickerColor =
 499:         Color(int.parse('FF${currentHex.replaceAll('#', '')}', radix: 16));
 500: 
 501:     showDialog<void>(
 502:       context: context,
 503:       builder: (ctx) => AlertDialog(
 504:         title: Text(
 505:           _strings.settingsColorPicker,
 506:           style: TextStyle(fontFamily: YugmaFonts.devaBody),
 507:         ),
 508:         content: SingleChildScrollView(
 509:           child: BlockPicker(
 510:             pickerColor: pickerColor,
 511:             onColorChanged: (color) => pickerColor = color,
 512:           ),
 513:         ),
 514:         actions: [
 515:           TextButton(
 516:             onPressed: () => Navigator.of(ctx).pop(),
 517:             child: Text(_strings.draftQtyHighCancel),
 518:           ),
 519:           ElevatedButton(
 520:             onPressed: () async {
 521:               final hexString =
 522:                   '#${pickerColor.value.toRadixString(16).substring(2).toUpperCase()}';
 523:               await FirebaseFirestore.instance
 524:                   .collection('shops')
 525:                   .doc(shopId)
 526:                   .collection('theme')
 527:                   .doc('current')
 528:                   .set(<String, dynamic>{
 529:                 'primaryColorHex': hexString,
 530:                 'updatedAt': FieldValue.serverTimestamp(),
 531:               }, SetOptions(merge: true));
 532:               if (ctx.mounted) Navigator.of(ctx).pop();
 533:             },
 534:             style: ElevatedButton.styleFrom(
 535:               backgroundColor: YugmaColors.primary,
 536:             ),
 537:             child: Text(
 538:               _strings.settingsSave,
 539:               style: TextStyle(color: YugmaColors.textOnPrimary),
 540:             ),
 541:           ),
 542:         ],
 543:       ),
 544:     );
 545:   }
 546: 
 547:   // ---- D-10: Face photo upload ----
 548:   Future<void> _pickAndUploadFace(String shopId) async {
 549:     final picker = ImagePicker();
 550:     final xFile = await picker.pickImage(
 551:       source: ImageSource.camera,
 552:       maxWidth: 512,
 553:       maxHeight: 512,
 554:       imageQuality: 80,
 555:     );
 556:     if (xFile == null) return;
 557: 
 558:     final bytes = await xFile.readAsBytes();
 559:     final storageRef =
 560:         FirebaseStorage.instance.ref('shops/$shopId/branding/face.jpg');
 741:             child: Text(
 742:               _strings.settingsRemoveOperator,
 743:               style: const TextStyle(color: Colors.white),
 744:             ),
 745:           ),
 746:         ],
 747:       ),
 748:     );
 749:     if (confirmed != true) return;
 750: 
 751:     await FirebaseFirestore.instance
 752:         .collection('shops')
 753:         .doc(shopId)
 754:         .collection('operators')
 755:         .doc(operatorId)
 756:         .delete();
 757:   }
 758: 
 759:   Future<void> _save(ShopThemeTokens current, String shopId) async {
 760:     setState(() => _saving = true);
 761: 
 762:     try {
 763:       // AC #2: update Firestore + bump version
 764:       await FirebaseFirestore.instance
 765:           .collection('shops')
 766:           .doc(shopId)
 767:           .collection('theme')
 768:           .doc('current')
 769:           .set(<String, dynamic>{
 770:         'taglineDevanagari': _taglineDevaController.text.trim(),
 771:         'taglineEnglish': _taglineEnController.text.trim(),
 772:         'gstNumber': _gstController.text.trim().isEmpty
 773:             ? null
 774:             : _gstController.text.trim(),
 775:         'whatsappNumberE164': _whatsappController.text.trim(),
 776:         'upiVpa': _upiVpaController.text.trim(),
 777:         'version': current.version + 1,
 778:         'updatedAt': FieldValue.serverTimestamp(),
 779:       }, SetOptions(merge: true));
 780: 
 781:       if (mounted) {
 782:         ScaffoldMessenger.of(context).showSnackBar(
 783:           SnackBar(content: Text(_strings.settingsSaved)),
 784:         );
 785:       }
 786:     } catch (e) {
 787:       if (mounted) {
 788:         ScaffoldMessenger.of(context).showSnackBar(
 789:           SnackBar(content: Text(e.toString())),
 790:         );
 791:       }
 792:     } finally {
 793:       if (mounted) setState(() => _saving = false);
 794:     }
 795:   }
 796: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class VoiceNoteRepo\\|collection('voice\" packages apps | Select-Object -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 492ms:
apps/shopkeeper_app/lib/features/voice/greeting_management_screen.dart:431:          .collection('voice_notes')
packages/lib_core/lib/src/repositories/voice_note_repo.dart:28:class VoiceNoteRepoException implements Exception {
packages/lib_core/lib/src/repositories/voice_note_repo.dart:42:class VoiceNoteRepo {
packages/lib_core/lib/src/repositories/voice_note_repo.dart:63:      .collection('voiceNotes');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/repositories/voice_note_repo.dart | Select-Object -First 160 | ForEach-Object {"{0,4}: {1}" -f ($global:vnr=$global:vnr+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 534ms:
   1: // =============================================================================
   2: // VoiceNoteRepo â€” /shops/{shopId}/voiceNotes/{voiceNoteId}.
   3: //
   4: // The Firestore-side metadata repo for VoiceNote documents. The actual
   5: // audio bytes live in Firebase Storage and are handled by MediaStore
   6: // (Phase 1.1). Callers orchestrate the two-step flow:
   7: //
   8: //   1. MediaStore.uploadVoiceNote(bytes, shopId, voiceNoteId)
   9: //   2. VoiceNoteRepo.create(VoiceNote(...))
  10: //
  11: // The repo enforces PRD B1.6 AC #2 duration bounds [5, 60] client-side
  12: // as a defense-in-depth check above the security rule.
  13: //
  14: // Consumed by:
  15: //   - PRD B1.6 (shopkeeper records voice note on SKU)
  16: //   - PRD B1.7 (shopkeeper records voice note in Project chat)
  17: //   - PRD B1.8 (shopkeeper updates shop landing greeting voice note)
  18: //   - PRD B1.10 (shopkeeper records away-banner voice note)
  19: // =============================================================================
  20: 
  21: import 'package:cloud_firestore/cloud_firestore.dart';
  22: import 'package:logging/logging.dart';
  23: 
  24: import '../models/voice_note.dart';
  25: import '../shop_id_provider.dart';
  26: 
  27: /// Normalized exceptions thrown by VoiceNoteRepo.
  28: class VoiceNoteRepoException implements Exception {
  29:   /// Wrap a code + message.
  30:   const VoiceNoteRepoException(this.code, this.message);
  31: 
  32:   /// Stable error code.
  33:   final String code;
  34: 
  35:   /// Human-readable message.
  36:   final String message;
  37:   @override
  38:   String toString() => 'VoiceNoteRepoException($code): $message';
  39: }
  40: 
  41: /// Repository for VoiceNote metadata documents.
  42: class VoiceNoteRepo {
  43:   /// Construct with Firestore + shopIdProvider.
  44:   VoiceNoteRepo({
  45:     required FirebaseFirestore firestore,
  46:     required ShopIdProvider shopIdProvider,
  47:   })  : _firestore = firestore,
  48:         _shopIdProvider = shopIdProvider;
  49: 
  50:   final FirebaseFirestore _firestore;
  51:   final ShopIdProvider _shopIdProvider;
  52:   static final Logger _log = Logger('VoiceNoteRepo');
  53: 
  54:   /// PRD B1.6 AC #2 minimum duration.
  55:   static const int minDurationSeconds = 5;
  56: 
  57:   /// PRD B1.6 AC #2 maximum duration.
  58:   static const int maxDurationSeconds = 60;
  59: 
  60:   CollectionReference<Map<String, dynamic>> _collection() => _firestore
  61:       .collection('shops')
  62:       .doc(_shopIdProvider.shopId)
  63:       .collection('voiceNotes');
  64: 
  65:   /// Read one voice note metadata doc by ID. The audio URL is resolved
  66:   /// separately via [MediaStore.getVoiceNoteUrl] using the stored
  67:   /// `audioStorageRef`.
  68:   Future<VoiceNote?> getById(String voiceNoteId) async {
  69:     try {
  70:       final snap = await _collection().doc(voiceNoteId).get();
  71:       if (!snap.exists) return null;
  72:       final raw = snap.data()!;
  73:       return VoiceNote.fromJson(<String, dynamic>{
  74:         ...raw,
  75:         'voiceNoteId': voiceNoteId,
  76:         'recordedAt': _normalizeTimestamp(raw['recordedAt']),
  77:       });
  78:     } on FirebaseException catch (e) {
  79:       throw VoiceNoteRepoException(
  80:         e.code,
  81:         'Failed to read voice note $voiceNoteId: ${e.message ?? e.code}',
  82:       );
  83:     }
  84:   }
  85: 
  86:   /// Bulk read voice notes by ID â€” used by B1.5 SKU detail to resolve
  87:   /// `InventorySku.voiceNoteIds` into actual VoiceNote objects.
  88:   /// Firestore whereIn cap of 10 â€” in practice SKUs have â‰¤3 voice notes.
  89:   Future<List<VoiceNote>> getByIds(List<String> voiceNoteIds) async {
  90:     if (voiceNoteIds.isEmpty) return const <VoiceNote>[];
  91:     if (voiceNoteIds.length > 10) {
  92:       throw const VoiceNoteRepoException(
  93:         'too-many-ids',
  94:         'getByIds accepts at most 10 voice note IDs per call',
  95:       );
  96:     }
  97:     try {
  98:       final snap = await _collection()
  99:           .where(FieldPath.documentId, whereIn: voiceNoteIds)
 100:           .get();
 101:       final byId = <String, VoiceNote>{
 102:         for (final doc in snap.docs)
 103:           doc.id: VoiceNote.fromJson(<String, dynamic>{
 104:             ...doc.data(),
 105:             'voiceNoteId': doc.id,
 106:             'recordedAt': _normalizeTimestamp(doc.data()['recordedAt']),
 107:           }),
 108:       };
 109:       return voiceNoteIds
 110:           .map((id) => byId[id])
 111:           .whereType<VoiceNote>()
 112:           .toList(growable: false);
 113:     } on FirebaseException catch (e) {
 114:       throw VoiceNoteRepoException(
 115:         e.code,
 116:         'Failed to read voice notes: ${e.message ?? e.code}',
 117:       );
 118:     }
 119:   }
 120: 
 121:   /// Create a new voice note metadata doc. Caller must have already
 122:   /// uploaded the audio file via MediaStore â€” the `audioStorageRef`
 123:   /// field must point to an existing Firebase Storage object.
 124:   ///
 125:   /// Enforces the [5, 60] second duration invariant client-side.
 126:   Future<void> create(VoiceNote voiceNote) async {
 127:     if (!voiceNote.hasValidDuration) {
 128:       throw VoiceNoteRepoException(
 129:         'invalid-duration',
 130:         'durationSeconds must be in [$minDurationSeconds, $maxDurationSeconds] '
 131:             'per PRD B1.6 AC #2, got ${voiceNote.durationSeconds}',
 132:       );
 133:     }
 134:     try {
 135:       await _collection().doc(voiceNote.voiceNoteId).set(<String, dynamic>{
 136:         ...voiceNote.toJson(),
 137:         'recordedAt': FieldValue.serverTimestamp(),
 138:       });
 139:       _log.info(
 140:         'voice note created: id=${voiceNote.voiceNoteId} '
 141:         'duration=${voiceNote.durationSeconds}s attachment=${voiceNote.attachmentType.name}',
 142:       );
 143:     } on FirebaseException catch (e) {
 144:       throw VoiceNoteRepoException(
 145:         e.code,
 146:         'Failed to create voice note ${voiceNote.voiceNoteId}: '
 147:         '${e.message ?? e.code}',
 148:       );
 149:     }
 150:   }
 151: 
 152:   /// List voice notes by attachment. Used by B1.5 SKU detail to find
 153:   /// every voice note attached to a specific SKU in one query.
 154:   /// **Read budget:** up to N reads where N is the number of voice notes
 155:   /// on that attachment target (typically â‰¤3).
 156:   Future<List<VoiceNote>> listByAttachment({
 157:     required VoiceNoteAttachment attachmentType,
 158:     required String attachmentRefId,
 159:   }) async {
 160:     try {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/routes/router.dart | Select-Object -Skip 650 -First 90 | ForEach-Object {"{0,4}: {1}" -f ($global:cr=650+($global:crc=$global:crc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 528ms:
 651:                         child: CircularProgressIndicator(
 652:                           color: theme.shopAccent,
 653:                         ),
 654:                       ),
 655:                       error: (e, _) => Center(child: Text('$e')),
 656:                       data: (sku) {
 657:                         if (sku == null) {
 658:                           return Center(
 659:                             child: Text(
 660:                               data.strings.emptyShortlistNotYetCurated,
 661:                               style: theme.bodyDeva,
 662:                             ),
 663:                           );
 664:                         }
 665:                         final goldenHourUrl = sku.fallbackPhotoUrls.isNotEmpty
 666:                             ? sku.fallbackPhotoUrls.first
 667:                             : '';
 668:                         final workingUrl = sku.fallbackPhotoUrls.length > 1
 669:                             ? sku.fallbackPhotoUrls[1]
 670:                             : null;
 671: 
 672:                         return SkuDetailCard(
 673:                           sku: sku,
 674:                           strings: data.strings,
 675:                           goldenHourPhotoUrl: goldenHourUrl,
 676:                           workingLightPhotoUrl: workingUrl,
 677:                           onAddToList: () async {
 678:                             HapticFeedback.lightImpact();
 679:                             await _addSkuToDraft(
 680:                               context,
 681:                               innerRef,
 682:                               sku,
 683:                               data.strings,
 684:                               navigateToDraft: true,
 685:                             );
 686:                           },
 687:                           onTalkToBhaiya: () async {
 688:                             HapticFeedback.lightImpact();
 689:                             final draft = innerRef
 690:                                 .read(draftControllerProvider)
 691:                                 .valueOrNull;
 692:                             final projectId = draft?.projectId;
 693:                             if (projectId != null) {
 694:                               context.push('/project/$projectId/chat');
 695:                             } else {
 696:                               await innerRef
 697:                                   .read(draftControllerProvider.notifier)
 698:                                   .addSku(sku);
 699:                               if (context.mounted) {
 700:                                 context.push('/draft');
 701:                               }
 702:                             }
 703:                           },
 704:                           onShare: () {
 705:                             final shareText = [
 706:                               data.themeTokens.brandName,
 707:                               sku.nameDevanagari,
 708:                               '\u20B9${formatInr(sku.basePrice)}',
 709:                             ].where((line) => line.isNotEmpty).join('\n');
 710:                             unawaited(Share.share(shareText));
 711:                           },
 712:                           onToggleWishlist: () => _addSkuToDraft(
 713:                             context,
 714:                             innerRef,
 715:                             sku,
 716:                             data.strings,
 717:                           ),
 718:                         );
 719:                       },
 720:                     );
 721:                   },
 722:                 ),
 723:               );
 724:             },
 725:           ),
 726:           // P2.4 + P2.5 â€” Chat thread screen
 727:           GoRoute(
 728:             path: '/project/:id/chat',
 729:             pageBuilder: (context, state) {
 730:               final data = onboarding.valueOrNull;
 731:               if (data == null) {
 732:                 return _buildTransitionPage(
 733:                     key: state.pageKey, child: const SplashScreen());
 734:               }
 735: 
 736:               final projectId = state.pathParameters['id'];
 737:               if (projectId == null) {
 738:                 return _buildTransitionPage(
 739:                   key: state.pageKey,
 740:                   child: const Center(child: Text('Missing route parameter')),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/message.dart | Select-Object -First 180 | ForEach-Object {"{0,4}: {1}" -f ($global:mm=$global:mm+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 532ms:
   1: // =============================================================================
   2: // Message â€” Freezed model for chat messages in the Sunil-bhaiya Ka Kamra
   3: // thread at:
   4: //   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
   5: //
   6: // Schema per SAD v1.0.4 Â§5 Message entity. Messages are immutable once sent
   7: // (no update, no delete per SAD Â§6 security rule) â€” they are the historical
   8: // record of the shopkeeperâ†”customer conversation attached to a Project.
   9: // =============================================================================
  10: 
  11: import 'package:freezed_annotation/freezed_annotation.dart';
  12: 
  13: part 'message.freezed.dart';
  14: part 'message.g.dart';
  15: 
  16: /// What kind of content this message carries.
  17: enum MessageType {
  18:   /// Plain text written by a customer or operator. `textBody` is set.
  19:   @JsonValue('text')
  20:   text,
  21: 
  22:   /// Voice note reference. `voiceNoteId` is set; audio lives in Firebase
  23:   /// Storage at the path `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`.
  24:   /// Played inline in the chat UI via the bundled VoiceNotePlayer widget.
  25:   @JsonValue('voice_note')
  26:   voiceNote,
  27: 
  28:   /// Image attached to the conversation (photos of delivered almirahs,
  29:   /// customer reference photos, etc.). `imageUrl` is set.
  30:   @JsonValue('image')
  31:   image,
  32: 
  33:   /// System-generated message (e.g., "Project state changed to committed",
  34:   /// "udhaar opened", "delivery scheduled"). `textBody` is the rendered
  35:   /// Devanagari sentence.
  36:   @JsonValue('system')
  37:   system,
  38: 
  39:   /// C3.3: Price proposal from shopkeeper for a specific line item.
  40:   /// `proposedPrice` and `lineItemId` are set. Customer-side renders
  41:   /// an "Accept" button. Multiple proposals for the same lineItem are
  42:   /// allowed; only the most recently accepted one applies.
  43:   @JsonValue('price_proposal')
  44:   priceProposal,
  45: }
  46: 
  47: /// Who sent the message. Mapped to PRD S4.1 / SAD Â§5 operator roles â€” these
  48: /// are not generic "user / admin" values; they are the specific roles in a
  49: /// multi-generational almirah shop family per Brief Â§5.
  50: enum MessageAuthorRole {
  51:   /// The customer side of the conversation (anonymous or phone-verified).
  52:   /// Maps to PRD `anonymous` + `phoneVerified` auth tiers.
  53:   @JsonValue('customer')
  54:   customer,
  55: 
  56:   /// Sunil-bhaiya himself â€” the primary shopkeeper, owner of all customer
  57:   /// relationships. Google Sign-In with role=shopkeeper.
  58:   @JsonValue('bhaiya')
  59:   bhaiya,
  60: 
  61:   /// The shopkeeper's son or nephew (Aditya in the playbook) â€” digital
  62:   /// native, handles inventory entry, photo capture, day-to-day chat
  63:   /// replies. Google Sign-In with role=son.
  64:   @JsonValue('beta')
  65:   beta,
  66: 
  67:   /// The shop's munshi â€” optional role, handles payments and udhaar ledger
  68:   /// reconciliation. Google Sign-In with role=munshi.
  69:   @JsonValue('munshi')
  70:   munshi,
  71: 
  72:   /// Cloud Function-authored system message (state changes, reminders).
  73:   @JsonValue('system')
  74:   system,
  75: }
  76: 
  77: /// Chat message in a Sunil-bhaiya Ka Kamra thread.
  78: ///
  79: /// Immutable after create per SAD Â§6 rules. The `readByUids` array is the
  80: /// ONE field that can be updated after write, and only by the system (not
  81: /// directly by client code) via a dedicated ChatThreadSystemPatch flow â€”
  82: /// Sprint 4 P2.7 will ship the read-tracking mechanism.
  83: ///
  84: /// Field notes:
  85: /// - `textBody` is set for `text` and `system` messages, null otherwise
  86: /// - `voiceNoteId` is set for `voiceNote` messages only
  87: /// - `voiceNoteDurationSeconds` is set alongside `voiceNoteId` for UI rendering
  88: ///   (waveform player needs the duration up front to avoid a second fetch)
  89: /// - `imageUrl` is set for `image` messages only (catalog images are
  90: ///   referenced by publicId, not URL â€” this is for one-off customer
  91: ///   reference photos that do not go through Cloudinary)
  92: @freezed
  93: class Message with _$Message {
  94:   /// Create a message document.
  95:   const factory Message({
  96:     required String messageId,
  97:     required String shopId,
  98:     required String threadId,
  99:     required String projectId,
 100:     required String authorUid,
 101:     required MessageAuthorRole authorRole,
 102:     required MessageType type,
 103:     required DateTime sentAt,
 104: 
 105:     /// Present for `text` and `system` message types.
 106:     String? textBody,
 107: 
 108:     /// Present for `voiceNote` message type. References
 109:     /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
 110:     String? voiceNoteId,
 111: 
 112:     /// Duration of the voice note in seconds (5â€“60 per PRD B1.6 AC #2).
 113:     /// Stored so the chat UI can render the waveform without fetching the
 114:     /// audio first.
 115:     int? voiceNoteDurationSeconds,
 116: 
 117:     /// Present for `image` message type. One-off image URL (customer
 118:     /// reference photos, delivery confirmation shots). Catalog images use
 119:     /// `MediaStore.getCatalogUrl(publicId)` instead.
 120:     String? imageUrl,
 121: 
 122:     // ---- C3.3 price proposal fields ----
 123: 
 124:     /// Proposed price in INR for a specific line item (price_proposal type).
 125:     /// Set by shopkeeper when sending a counter-offer.
 126:     int? proposedPrice,
 127: 
 128:     /// Target line item ID for a price proposal. References
 129:     /// `Project.lineItems[].lineItemId`.
 130:     String? lineItemId,
 131: 
 132:     /// UIDs that have marked this message as read. Updated via a system
 133:     /// patch, not by client code directly. Sprint 4 P2.7 wires this up.
 134:     @Default(<String>[]) List<String> readByUids,
 135:   }) = _Message;
 136: 
 137:   /// JSON round-trip for Firestore serialization.
 138:   factory Message.fromJson(Map<String, dynamic> json) =>
 139:       _$MessageFromJson(json);
 140: 
 141:   const Message._();
 142: 
 143:   /// True iff this message has a renderable text body (text or system type).
 144:   bool get hasText => type == MessageType.text || type == MessageType.system;
 145: 
 146:   /// True iff this message has an inline voice note for playback.
 147:   bool get hasVoiceNote => type == MessageType.voiceNote && voiceNoteId != null;
 148: 
 149:   /// True iff this is a price proposal with valid fields (C3.3).
 150:   bool get isPriceProposal =>
 151:       type == MessageType.priceProposal &&
 152:       proposedPrice != null &&
 153:       lineItemId != null;
 154: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart | Select-Object -First 320 | ForEach-Object {"{0,4}: {1}" -f ($global:scc=$global:scc+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 513ms:
   1: // =============================================================================
   2: // ShopkeeperChatController â€” Riverpod controller for shopkeeper-side chat.
   3: //
   4: // Per S4.8:
   5: //   AC #1: Chat screen with text input + voice note button (voice deferred)
   6: //   AC #2: Text messages sent as authorRole: "bhaiya" (or beta/munshi)
   7: //   AC #4: Price proposal sending for a specific line item
   8: //
   9: // Per Standing Rule 11:
  10: //   - ChatThread writes via ChatThreadOperatorPatch ONLY
  11: //   - Message documents written directly (immutable after create per SAD Â§6)
  12: // =============================================================================
  13: 
  14: import 'dart:async';
  15: 
  16: import 'package:cloud_firestore/cloud_firestore.dart';
  17: import 'package:flutter_riverpod/flutter_riverpod.dart';
  18: import 'package:lib_core/lib_core.dart';
  19: import 'package:logging/logging.dart';
  20: 
  21: import 'package:shopkeeper_app/features/auth/role_gate.dart';
  22: import 'package:shopkeeper_app/main.dart';
  23: import 'package:shopkeeper_app/providers.dart';
  24: 
  25: /// State for the shopkeeper chat screen.
  26: class ShopkeeperChatState {
  27:   const ShopkeeperChatState({
  28:     required this.messages,
  29:     required this.pendingMessageIds,
  30:     this.isLoadingOlder = false,
  31:     this.hasOlderMessages = true,
  32:   });
  33: 
  34:   final List<Message> messages;
  35:   final Set<String> pendingMessageIds;
  36:   final bool isLoadingOlder;
  37:   final bool hasOlderMessages;
  38: 
  39:   ShopkeeperChatState copyWith({
  40:     List<Message>? messages,
  41:     Set<String>? pendingMessageIds,
  42:     bool? isLoadingOlder,
  43:     bool? hasOlderMessages,
  44:   }) {
  45:     return ShopkeeperChatState(
  46:       messages: messages ?? this.messages,
  47:       pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
  48:       isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
  49:       hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
  50:     );
  51:   }
  52: }
  53: 
  54: /// Family provider â€” one controller per projectId.
  55: final shopkeeperChatControllerProvider = AsyncNotifierProvider.autoDispose
  56:     .family<ShopkeeperChatController, ShopkeeperChatState, String>(
  57:   ShopkeeperChatController.new,
  58: );
  59: 
  60: class ShopkeeperChatController
  61:     extends AutoDisposeFamilyAsyncNotifier<ShopkeeperChatState, String> {
  62:   static final Logger _log = Logger('ShopkeeperChatController');
  63:   StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;
  64: 
  65:   String get _projectId => arg;
  66: 
  67:   /// Map operator role to message author role.
  68:   /// Falls back to bhaiya if operator data is unavailable (defensive).
  69:   MessageAuthorRole get _authorRole {
  70:     final op = ref.read(currentOperatorProvider);
  71:     if (op == null) return MessageAuthorRole.bhaiya;
  72:     return switch (op.role) {
  73:       OperatorRole.bhaiya => MessageAuthorRole.bhaiya,
  74:       OperatorRole.beta => MessageAuthorRole.beta,
  75:       OperatorRole.munshi => MessageAuthorRole.munshi,
  76:     };
  77:   }
  78: 
  79:   /// String representation for Firestore document writes.
  80:   String get _authorRoleString {
  81:     final op = ref.read(currentOperatorProvider);
  82:     if (op == null) return 'bhaiya';
  83:     return op.role.name; // 'bhaiya', 'beta', 'munshi' â€” matches @JsonValue
  84:   }
  85: 
  86:   @override
  87:   Future<ShopkeeperChatState> build(String arg) async {
  88:     ref.onDispose(() {
  89:       _messagesSub?.cancel();
  90:     });
  91: 
  92:     final shopId = ref.read(shopIdProviderProvider).shopId;
  93:     final firestore = FirebaseFirestore.instance;
  94: 
  95:     // Start real-time listener.
  96:     _startMessageListener(firestore, shopId);
  97: 
  98:     // Fetch initial messages.
  99:     final messages = await _fetchMessages(firestore, shopId);
 100: 
 101:     // Phase 7a r6 (Codex r6 #1): reset the shopkeeper-side unread counter
 102:     // on chat open. The Phase 7a updateMessagePreview Cloud Function
 103:     // increments `chatThreads/{threadId}.unreadCountForShopkeeper` on
 104:     // customer messages; without this reset the badge grows unboundedly
 105:     // because the counter is never cleared anywhere else. Symmetric with
 106:     // the customer-side reset that ChatScreen drives via
 107:     // ChatThreadParticipantPatch(unreadCountForCustomer: 0).
 108:     //
 109:     // Wrapped in try/catch so a transient failure (network blip, rule
 110:     // change in flight) does NOT block the chat from opening. The next
 111:     // open attempt is idempotent and will succeed.
 112:     try {
 113:       final chatThreadRepo = ChatThreadRepo(
 114:         firestore: firestore,
 115:         shopIdProvider: ref.read(shopIdProviderProvider),
 116:       );
 117:       await chatThreadRepo.applyOperatorPatch(
 118:         arg, // projectId == threadId per PRD P2.4 (1:1 chat per project)
 119:         const ChatThreadOperatorPatch(unreadCountForShopkeeper: 0),
 120:       );
 121:     } catch (e, stack) {
 122:       // Never block chat open. Log via the package logger if it surfaces;
 123:       // operator can re-open the chat to retry.
 124:       // ignore: avoid_print
 125:       print('shopkeeper_chat_controller: unread reset failed: $e\n$stack');
 126:     }
 127: 
 128:     return ShopkeeperChatState(
 129:       messages: messages,
 130:       pendingMessageIds: const {},
 131:       hasOlderMessages: messages.length >= 20,
 132:     );
 133:   }
 134: 
 135:   /// Send a text message as shopkeeper (bhaiya role).
 136:   Future<void> sendText(String text) async {
 137:     final current = state.valueOrNull;
 138:     if (current == null) return;
 139: 
 140:     // Kill-switch guard â€” block Firestore writes when flagged (PRD I6.7 AC #7).
 141:     if (ref.read(killSwitchListenerProvider).isFirestoreBlocked) {
 142:       _log.warning('sendText blocked: Firestore kill-switch active');
 143:       state = AsyncError(
 144:         Exception('à¤…à¤­à¥€ à¤¸à¤‚à¤¦à¥‡à¤¶ à¤¨à¤¹à¥€à¤‚ à¤­à¥‡à¤œà¤¾ à¤œà¤¾ à¤¸à¤•à¤¤à¤¾ â€” à¤¬à¤¾à¤¦ à¤®à¥‡à¤‚ à¤•à¥‹à¤¶à¤¿à¤¶ à¤•à¤°à¥‡à¤‚'),
 145:         StackTrace.current,
 146:       );
 147:       return;
 148:     }
 149: 
 150:     final shopId = ref.read(shopIdProviderProvider).shopId;
 151:     final firestore = FirebaseFirestore.instance;
 152:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
 153:     final user = authProvider.currentUser;
 154:     if (user == null) return;
 155: 
 156:     final messageId = firestore.collection('_').doc().id;
 157:     final now = DateTime.now();
 158: 
 159:     // Optimistic message.
 160:     final optimistic = Message(
 161:       messageId: messageId,
 162:       shopId: shopId,
 163:       threadId: _projectId,
 164:       projectId: _projectId,
 165:       authorUid: user.uid,
 166:       authorRole: _authorRole,
 167:       type: MessageType.text,
 168:       sentAt: now,
 169:       textBody: text,
 170:     );
 171: 
 172:     state = AsyncData(current.copyWith(
 173:       messages: [...current.messages, optimistic],
 174:       pendingMessageIds: {...current.pendingMessageIds, messageId},
 175:     ));
 176: 
 177:     try {
 178:       await firestore
 179:           .collection('shops')
 180:           .doc(shopId)
 181:           .collection('chatThreads')
 182:           .doc(_projectId)
 183:           .collection('messages')
 184:           .doc(messageId)
 185:           .set({
 186:         'messageId': messageId,
 187:         'shopId': shopId,
 188:         'threadId': _projectId,
 189:         'projectId': _projectId,
 190:         'authorUid': user.uid,
 191:         'authorRole': _authorRoleString,
 192:         'type': 'text',
 193:         'sentAt': FieldValue.serverTimestamp(),
 194:         'textBody': text,
 195:         'readByUids': <String>[],
 196:       });
 197: 
 198:       final updated = state.valueOrNull;
 199:       if (updated != null) {
 200:         final newPending = Set<String>.from(updated.pendingMessageIds)
 201:           ..remove(messageId);
 202:         state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
 203:       }
 204:     } catch (e) {
 205:       _log.warning('sendText failed: $e');
 206:     }
 207:   }
 208: 
 209:   /// Send a price proposal for a specific line item (C3.3 AC #2 + S4.8 AC #4).
 210:   Future<void> sendPriceProposal({
 211:     required String lineItemId,
 212:     required int proposedPrice,
 213:     required String skuName,
 214:   }) async {
 215:     final current = state.valueOrNull;
 216:     if (current == null) return;
 217: 
 218:     // Kill-switch guard â€” block Firestore writes when flagged (PRD I6.7 AC #7).
 219:     if (ref.read(killSwitchListenerProvider).isFirestoreBlocked) {
 220:       _log.warning('sendPriceProposal blocked: Firestore kill-switch active');
 221:       state = AsyncError(
 222:         Exception('à¤…à¤­à¥€ price proposal à¤¨à¤¹à¥€à¤‚ à¤­à¥‡à¤œà¤¾ à¤œà¤¾ à¤¸à¤•à¤¤à¤¾ â€” à¤¬à¤¾à¤¦ à¤®à¥‡à¤‚ à¤•à¥‹à¤¶à¤¿à¤¶ à¤•à¤°à¥‡à¤‚'),
 223:         StackTrace.current,
 224:       );
 225:       return;
 226:     }
 227: 
 228:     final shopId = ref.read(shopIdProviderProvider).shopId;
 229:     final firestore = FirebaseFirestore.instance;
 230:     final authProvider = ref.read(shopkeeperAuthProviderInstance);
 231:     final user = authProvider.currentUser;
 232:     if (user == null) return;
 233: 
 234:     final messageId = firestore.collection('_').doc().id;
 235:     final now = DateTime.now();
 236: 
 237:     final optimistic = Message(
 238:       messageId: messageId,
 239:       shopId: shopId,
 240:       threadId: _projectId,
 241:       projectId: _projectId,
 242:       authorUid: user.uid,
 243:       authorRole: _authorRole,
 244:       type: MessageType.priceProposal,
 245:       sentAt: now,
 246:       proposedPrice: proposedPrice,
 247:       lineItemId: lineItemId,
 248:     );
 249: 
 250:     state = AsyncData(current.copyWith(
 251:       messages: [...current.messages, optimistic],
 252:       pendingMessageIds: {...current.pendingMessageIds, messageId},
 253:     ));
 254: 
 255:     try {
 256:       await firestore
 257:           .collection('shops')
 258:           .doc(shopId)
 259:           .collection('chatThreads')
 260:           .doc(_projectId)
 261:           .collection('messages')
 262:           .doc(messageId)
 263:           .set({
 264:         'messageId': messageId,
 265:         'shopId': shopId,
 266:         'threadId': _projectId,
 267:         'projectId': _projectId,
 268:         'authorUid': user.uid,
 269:         'authorRole': _authorRoleString,
 270:         'type': 'price_proposal',
 271:         'sentAt': FieldValue.serverTimestamp(),
 272:         'proposedPrice': proposedPrice,
 273:         'lineItemId': lineItemId,
 274:         'readByUids': <String>[],
 275:       });
 276: 
 277:       final updated = state.valueOrNull;
 278:       if (updated != null) {
 279:         final newPending = Set<String>.from(updated.pendingMessageIds)
 280:           ..remove(messageId);
 281:         state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
 282:       }
 283:       _log.info(
 284:           'price proposal sent: lineItem=$lineItemId price=$proposedPrice');
 285:     } catch (e) {
 286:       _log.warning('sendPriceProposal failed: $e');
 287:     }
 288:   }
 289: 
 290:   // ---------------------------------------------------------------------------
 291:   // Private helpers
 292:   // ---------------------------------------------------------------------------
 293: 
 294:   Future<List<Message>> _fetchMessages(
 295:     FirebaseFirestore firestore,
 296:     String shopId,
 297:   ) async {
 298:     final snap = await firestore
 299:         .collection('shops')
 300:         .doc(shopId)
 301:         .collection('chatThreads')
 302:         .doc(_projectId)
 303:         .collection('messages')
 304:         .orderBy('sentAt', descending: true)
 305:         .limit(20)
 306:         .get();
 307: 
 308:     return snap.docs.map((doc) {
 309:       final raw = doc.data();
 310:       return Message.fromJson(<String, dynamic>{
 311:         ...raw,
 312:         'messageId': doc.id,
 313:         'sentAt': _normalizeTimestamp(raw['sentAt']),
 314:       });
 315:     }).toList()
 316:       ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
 317:   }
 318: 
 319:   /// CR #1: normalize Firestore Timestamp â†’ ISO8601 for Freezed.
 320:   static Object? _normalizeTimestamp(Object? value) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/adapters/comms_channel_firestore.dart | Select-Object -First 230 | ForEach-Object {"{0,4}: {1}" -f ($global:cc=$global:cc+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 572ms:
   1: // =============================================================================
   2: // CommsChannelFirestore â€” default CommsChannel implementation.
   3: //
   4: // Writes/reads Messages in the sub-sub-collection:
   5: //   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
   6: //
   7: // The thread is assumed to exist (created via ChatThreadRepo in Sprint 4
   8: // P2.4). This adapter is strictly the message I/O layer; it does not create
   9: // threads, does not manage participant membership, and does not update
  10: // read-tracking state â€” all of those are separate concerns.
  11: //
  12: // Kill-switch integration: sendText / sendVoiceNote check the
  13: // `firestore_writes_blocked` flag BEFORE any network call via an injected
  14: // probe. The Phase 1.3 KillSwitchListener supplies the real probe in
  15: // production via Firestore onSnapshot on the runtime feature flag doc.
  16: // =============================================================================
  17: 
  18: import 'dart:async';
  19: 
  20: import 'package:cloud_firestore/cloud_firestore.dart';
  21: import 'package:logging/logging.dart';
  22: 
  23: import '../models/message.dart';
  24: import 'comms_channel.dart';
  25: 
  26: /// Default [CommsChannel] â€” Firestore real-time sub-sub-collection writes.
  27: class CommsChannelFirestore implements CommsChannel {
  28:   /// Create the Firestore-backed CommsChannel.
  29:   ///
  30:   /// [firestore] is the current Firebase project's Firestore instance.
  31:   /// [isWriteKillSwitchActive] is the `firestore_writes_blocked` flag probe;
  32:   /// defaults to a no-op that returns false for tests.
  33:   CommsChannelFirestore({
  34:     required FirebaseFirestore firestore,
  35:     FutureOr<bool> Function()? isWriteKillSwitchActive,
  36:   })  : _firestore = firestore,
  37:         _isWriteKillSwitchActive =
  38:             isWriteKillSwitchActive ?? _defaultKillSwitchProbe;
  39: 
  40:   final FirebaseFirestore _firestore;
  41:   final FutureOr<bool> Function() _isWriteKillSwitchActive;
  42: 
  43:   static final Logger _log = Logger('CommsChannelFirestore');
  44: 
  45:   static bool _defaultKillSwitchProbe() => false;
  46: 
  47:   /// Collection reference for the messages sub-sub-collection of a thread.
  48:   /// Path: `shops/{shopId}/chatThreads/{projectId}/messages`.
  49:   /// Note: the deployed Firestore rules use `chatThreads` (camelCase) per
  50:   /// `firestore.rules` line 157 â€” this must match or writes get
  51:   /// permission-denied once rules are deployed for chat.
  52:   CollectionReference<Map<String, dynamic>> _messagesCollection(
  53:     String shopId,
  54:     String projectId,
  55:   ) {
  56:     return _firestore
  57:         .collection('shops')
  58:         .doc(shopId)
  59:         .collection('chatThreads')
  60:         .doc(projectId)
  61:         .collection('messages');
  62:   }
  63: 
  64:   @override
  65:   Future<ConversationHandle> openConversation({
  66:     required String shopId,
  67:     required String projectId,
  68:   }) async {
  69:     _validateIds(shopId: shopId, projectId: projectId);
  70: 
  71:     // Firestore backend: return a handle that keys send/observe calls.
  72:     // Does NOT create the parent thread document â€” caller's responsibility
  73:     // via ChatThreadRepo (Sprint 4 P2.4).
  74:     return FirestoreConversationHandle(
  75:       shopId: shopId,
  76:       projectId: projectId,
  77:     );
  78:   }
  79: 
  80:   @override
  81:   Future<void> sendText({
  82:     required String shopId,
  83:     required String projectId,
  84:     required String authorUid,
  85:     required MessageAuthorRole authorRole,
  86:     required String text,
  87:   }) async {
  88:     _validateIds(shopId: shopId, projectId: projectId);
  89:     _validateAuthor(authorUid: authorUid);
  90: 
  91:     if (text.isEmpty) {
  92:       throw const CommsChannelException(
  93:         CommsChannelErrorCode.sendFailed,
  94:         'text must not be empty',
  95:       );
  96:     }
  97: 
  98:     // Kill-switch gate FIRST (per PRD I6.7 AC #7 â€” no network on block).
  99:     final killed = await _isWriteKillSwitchActive();
 100:     if (killed) {
 101:       _log.warning(
 102:         'sendText blocked: kill-switch active (shop=$shopId, project=$projectId)',
 103:       );
 104:       throw const CommsChannelException(
 105:         CommsChannelErrorCode.killSwitchActive,
 106:         'Firestore writes are currently blocked by the kill-switch flag.',
 107:       );
 108:     }
 109: 
 110:     final messageRef = _messagesCollection(shopId, projectId).doc();
 111:     final message = <String, dynamic>{
 112:       'messageId': messageRef.id,
 113:       'shopId': shopId,
 114:       'threadId': projectId,
 115:       'projectId': projectId,
 116:       'authorUid': authorUid,
 117:       // MessageAuthorRole enum values already match their @JsonValue strings
 118:       // exactly (`customer`, `bhaiya`, `beta`, `munshi`, `system`) so
 119:       // `.name` is the right serialization.
 120:       'authorRole': authorRole.name,
 121:       'type': 'text',
 122:       'textBody': text,
 123:       'sentAt': FieldValue.serverTimestamp(),
 124:       'readByUids': <String>[authorUid],
 125:     };
 126: 
 127:     try {
 128:       await messageRef.set(message);
 129:       _log.info(
 130:         'message sent: shop=$shopId, project=$projectId, id=${messageRef.id}',
 131:       );
 132:     } on FirebaseException catch (e) {
 133:       throw CommsChannelException(
 134:         _mapFirestoreError(e.code),
 135:         'Firestore sendText failed: ${e.message ?? e.code}',
 136:         e,
 137:       );
 138:     } on Object catch (e, st) {
 139:       _log.warning('sendText failed with unexpected error: $e\n$st');
 140:       throw CommsChannelException(
 141:         CommsChannelErrorCode.unknown,
 142:         'Unexpected error sending text: $e',
 143:         e,
 144:       );
 145:     }
 146:   }
 147: 
 148:   @override
 149:   Future<void> sendVoiceNote({
 150:     required String shopId,
 151:     required String projectId,
 152:     required String authorUid,
 153:     required MessageAuthorRole authorRole,
 154:     required String voiceNoteId,
 155:     required int durationSeconds,
 156:   }) async {
 157:     _validateIds(shopId: shopId, projectId: projectId);
 158:     _validateAuthor(authorUid: authorUid);
 159: 
 160:     if (voiceNoteId.isEmpty) {
 161:       throw const CommsChannelException(
 162:         CommsChannelErrorCode.sendFailed,
 163:         'voiceNoteId must not be empty',
 164:       );
 165:     }
 166:     if (durationSeconds < 5 || durationSeconds > 60) {
 167:       throw CommsChannelException(
 168:         CommsChannelErrorCode.sendFailed,
 169:         'durationSeconds must be in [5, 60] per PRD B1.6 AC #2, '
 170:         'got $durationSeconds',
 171:       );
 172:     }
 173: 
 174:     final killed = await _isWriteKillSwitchActive();
 175:     if (killed) {
 176:       throw const CommsChannelException(
 177:         CommsChannelErrorCode.killSwitchActive,
 178:         'Firestore writes are currently blocked by the kill-switch flag.',
 179:       );
 180:     }
 181: 
 182:     final messageRef = _messagesCollection(shopId, projectId).doc();
 183:     final message = <String, dynamic>{
 184:       'messageId': messageRef.id,
 185:       'shopId': shopId,
 186:       'threadId': projectId,
 187:       'projectId': projectId,
 188:       'authorUid': authorUid,
 189:       'authorRole': authorRole.name,
 190:       'type': 'voice_note',
 191:       'voiceNoteId': voiceNoteId,
 192:       'voiceNoteDurationSeconds': durationSeconds,
 193:       'sentAt': FieldValue.serverTimestamp(),
 194:       'readByUids': <String>[authorUid],
 195:     };
 196: 
 197:     try {
 198:       await messageRef.set(message);
 199:       _log.info(
 200:         'voice note message sent: shop=$shopId, project=$projectId, '
 201:         'voiceNoteId=$voiceNoteId',
 202:       );
 203:     } on FirebaseException catch (e) {
 204:       throw CommsChannelException(
 205:         _mapFirestoreError(e.code),
 206:         'Firestore sendVoiceNote failed: ${e.message ?? e.code}',
 207:         e,
 208:       );
 209:     }
 210:   }
 211: 
 212:   @override
 213:   Stream<List<Message>> observeMessages({
 214:     required String shopId,
 215:     required String projectId,
 216:   }) {
 217:     _validateIds(shopId: shopId, projectId: projectId);
 218: 
 219:     return _messagesCollection(shopId, projectId)
 220:         .orderBy('sentAt')
 221:         .snapshots()
 222:         .map((snapshot) {
 223:       return snapshot.docs.map((doc) {
 224:         final raw = doc.data();
 225:         final normalized = <String, dynamic>{
 226:           ...raw,
 227:           // Ensure messageId is set in case the doc was written without it
 228:           // (defense-in-depth for out-of-band writes).
 229:           'messageId': doc.id,
 230:           // Firestore returns Timestamp for serverTimestamp writes; Message's

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/firebase_client.dart | Select-Object -First 100 | ForEach-Object {"{0,4}: {1}" -f ($global:fc=$global:fc+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 510ms:
   1: // =============================================================================
   2: // FirebaseClient â€” wraps Firebase initialization + App Check.
   3: //
   4: // Single entry point for both customer_app and shopkeeper_app `main.dart` files.
   5: // Ensures App Check is activated BEFORE any Firestore or Auth call.
   6: // =============================================================================
   7: 
   8: import 'package:firebase_app_check/firebase_app_check.dart';
   9: import 'package:firebase_core/firebase_core.dart';
  10: import 'package:flutter/foundation.dart';
  11: import 'package:logging/logging.dart';
  12: 
  13: /// Wrapper around Firebase init + App Check activation.
  14: class FirebaseClient {
  15:   FirebaseClient._();
  16: 
  17:   static final Logger _log = Logger('FirebaseClient');
  18:   static bool _initialized = false;
  19: 
  20:   /// Initialize Firebase and activate App Check.
  21:   ///
  22:   /// Must be called from `main()` before `runApp(...)`.
  23:   ///
  24:   /// In debug builds, App Check uses the debug provider so devs aren't
  25:   /// locked out (PRD I6.10 AC #6).
  26:   static Future<void> initialize({
  27:     required FirebaseOptions options,
  28:   }) async {
  29:     if (_initialized) {
  30:       _log.warning('FirebaseClient.initialize called twice â€” ignoring');
  31:       return;
  32:     }
  33: 
  34:     await Firebase.initializeApp(options: options);
  35: 
  36:     // App Check â€” Play Integrity (Android) + DeviceCheck (iOS) in release;
  37:     // debug providers in debug builds (PRD I6.10 AC #4 + #6).
  38:     await FirebaseAppCheck.instance.activate(
  39:       androidProvider:
  40:           kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
  41:       appleProvider:
  42:           kDebugMode ? AppleProvider.debug : AppleProvider.deviceCheck,
  43:     );
  44: 
  45:     _initialized = true;
  46:     _log.info('Firebase + App Check initialized (debug=$kDebugMode)');
  47:   }
  48: 
  49:   /// True after [initialize] completes successfully.
  50:   static bool get isInitialized => _initialized;
  51: 
  52:   @visibleForTesting
  53:   static void resetForTest() {
  54:     _initialized = false;
  55:   }
  56: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "catalog" packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 501ms:
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:5://   - Cloudinary Free (25 credits/month) for catalog images — transformation
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:7://     Firebase Storage's simpler model for the catalog use case
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:19:// B1.2 (BharosaLanding) does NOT need catalog upload because the D4
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:33:/// Default [MediaStore] — Cloudinary catalog + Firebase Storage voice notes.
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:41:  /// catalog uploads when the `cloudinary_uploads_blocked` kill-switch flag
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:89:    // F006 fix: use Firebase Storage as interim catalog upload path.
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:91:    // store images in Firebase Storage under /shops/{shopId}/catalog/{type}_{ts}
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:97:      final path = 'shops/$shopId/catalog/${type.name}_$timestamp.$ext';
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:137:    // Storage download URL stored during the interim catalog upload phase),
packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart:250:    // would silence the chat mic whenever Cloudinary catalog uploads are blocked

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart | Select-Object -First 130 | ForEach-Object {"{0,4}: {1}" -f ($global:ms=$global:ms+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 533ms:
   1: // =============================================================================
   2: // MediaStoreCloudinaryFirebase â€” default MediaStore implementation.
   3: //
   4: // Pairing rationale (SAD ADR-006):
   5: //   - Cloudinary Free (25 credits/month) for catalog images â€” transformation
   6: //     pipeline, CDN delivery, and per-image cost visibility outweigh
   7: //     Firebase Storage's simpler model for the catalog use case
   8: //   - Firebase Storage for voice notes â€” 5 GB free tier is sufficient for
   9: //     ~500 Ã— 2 MB voice notes per shop, and the client SDK integrates
  10: //     cleanly with the existing firebase_auth + firebase_app_check setup
  11: //
  12: // Phase 1 scope (Sprint 2 prep):
  13: //   - Voice note upload + URL retrieval via Firebase Storage â€” WORKING
  14: //   - Catalog URL builder (Cloudinary transformation syntax) â€” WORKING
  15: //   - Catalog upload â€” throws MediaStoreErrorCode.notYetWired until the
  16: //     `generateCloudinarySignature` Cloud Function deploys in Sprint 2
  17: //     (the signed-upload preset requires a server-side secret)
  18: //
  19: // B1.2 (BharosaLanding) does NOT need catalog upload because the D4
  20: // fallback (Devanagari-initial circle) is a pure Flutter widget. B1.3
  21: // (greeting voice note) uses the Firebase Storage voice note path which
  22: // IS working from Phase 1.
  23: // =============================================================================
  24: 
  25: import 'dart:async';
  26: import 'dart:typed_data';
  27: 
  28: import 'package:firebase_storage/firebase_storage.dart';
  29: import 'package:logging/logging.dart';
  30: 
  31: import 'media_store.dart';
  32: 
  33: /// Default [MediaStore] â€” Cloudinary catalog + Firebase Storage voice notes.
  34: class MediaStoreCloudinaryFirebase implements MediaStore {
  35:   /// Create the default MediaStore implementation.
  36:   ///
  37:   /// [firebaseStorage] is the active Firebase Storage instance â€” use the
  38:   /// default (current Firebase project) bucket. [cloudinaryCloudName] is the
  39:   /// Cloudinary cloud_name used to build delivery URLs.
  40:   /// [isUploadKillSwitchActive] is an optional probe that short-circuits
  41:   /// catalog uploads when the `cloudinary_uploads_blocked` kill-switch flag
  42:   /// is active â€” supplied by the Phase 1.3 KillSwitchListener in production.
  43:   MediaStoreCloudinaryFirebase({
  44:     required FirebaseStorage firebaseStorage,
  45:     required String cloudinaryCloudName,
  46:     FutureOr<bool> Function()? isUploadKillSwitchActive,
  47:   })  : _firebaseStorage = firebaseStorage,
  48:         _cloudinaryCloudName = cloudinaryCloudName,
  49:         _isUploadKillSwitchActive =
  50:             isUploadKillSwitchActive ?? _defaultKillSwitchProbe;
  51: 
  52:   final FirebaseStorage _firebaseStorage;
  53:   final String _cloudinaryCloudName;
  54:   final FutureOr<bool> Function() _isUploadKillSwitchActive;
  55: 
  56:   static final Logger _log = Logger('MediaStoreCloudinaryFirebase');
  57: 
  58:   /// Default kill-switch probe â€” returns false. Real kill-switch comes from
  59:   /// the Phase 1.3 `KillSwitchListener` which watches
  60:   /// `/shops/{shopId}/feature_flags/runtime` via Firestore onSnapshot.
  61:   /// Callers inject their own probe via the constructor in production.
  62:   static bool _defaultKillSwitchProbe() => false;
  63: 
  64:   // ---------------------------------------------------------------------------
  65:   // Catalog images â€” Cloudinary
  66:   // ---------------------------------------------------------------------------
  67: 
  68:   @override
  69:   Future<CatalogUploadResult> uploadCatalogImage({
  70:     required List<int> bytes,
  71:     required String shopId,
  72:     required CatalogMediaType type,
  73:     Map<String, String>? metadata,
  74:   }) async {
  75:     // Check kill-switch FIRST per PRD I6.7 AC #7 â€” no network call if the
  76:     // `cloudinary_uploads_blocked` flag is active.
  77:     final killed = await _isUploadKillSwitchActive();
  78:     if (killed) {
  79:       _log.warning(
  80:         'uploadCatalogImage blocked: kill-switch active (shop=$shopId)',
  81:       );
  82:       throw const MediaStoreException(
  83:         MediaStoreErrorCode.killSwitchActive,
  84:         'Cloudinary uploads are currently blocked by the kill-switch flag. '
  85:         'This is a cost-protection circuit breaker â€” check the ops dashboard.',
  86:       );
  87:     }
  88: 
  89:     // F006 fix: use Firebase Storage as interim catalog upload path.
  90:     // Cloudinary signed-upload Cloud Function is not yet deployed, so we
  91:     // store images in Firebase Storage under /shops/{shopId}/catalog/{type}_{ts}
  92:     // and return the download URL. The marketing site and customer app can
  93:     // read these via the public download URL.
  94:     try {
  95:       final timestamp = DateTime.now().millisecondsSinceEpoch;
  96:       final ext = 'jpg';
  97:       final path = 'shops/$shopId/catalog/${type.name}_$timestamp.$ext';
  98:       final ref = _firebaseStorage.ref().child(path);
  99: 
 100:       final uploadTask = await ref.putData(
 101:         Uint8List.fromList(bytes),
 102:         SettableMetadata(
 103:           contentType: 'image/jpeg',
 104:           customMetadata: {
 105:             'shopId': shopId,
 106:             'type': type.name,
 107:             if (metadata != null) ...metadata,
 108:           },
 109:         ),
 110:       );
 111: 
 112:       final downloadUrl = await uploadTask.ref.getDownloadURL();
 113:       _log.info('uploadCatalogImage: stored in Firebase Storage ($path)');
 114: 
 115:       // F006: return the download URL as publicId so callers that persist the
 116:       // ID and later call getCatalogUrl(publicId) get a usable URL back.
 117:       // getCatalogUrl detects https:// prefixes and short-circuits to the URL
 118:       // directly instead of building a Cloudinary path from a Firebase ID.
 119:       return CatalogUploadResult(
 120:         publicId: downloadUrl,
 121:         url: downloadUrl,
 122:         width: 0, // Not available without image decoding
 123:         height: 0,
 124:       );
 125:     } catch (e) {
 126:       _log.severe('uploadCatalogImage failed: $e');
 127:       throw MediaStoreException(
 128:         MediaStoreErrorCode.uploadFailed,
 129:         'Catalog image upload failed: $e',
 130:       );

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/src/lib/fetch_shop_content.ts | Select-Object -First 220 | ForEach-Object {"{0,4}: {1}" -f ($global:fsc=$global:fsc+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 522ms:
   1: // =============================================================================
   2: // fetch_shop_content.ts â€” Build-time Firestore content fetch (M5.3 + M5.5).
   3: //
   4: // Per ADR-011 + SAD Â§10 Q4: this runs during `astro build`, NOT in the
   5: // browser. Output is baked into static HTML. Zero runtime Firestore reads.
   6: //
   7: // Security: uses Firebase admin SDK with a READ-ONLY service account scoped to:
   8: //   - shops/{shopId}/theme/current
   9: //   - shops/{shopId}/voice_notes/{greetingVoiceNoteId}
  10: //   - shops/{shopId}/curatedShortlists (top 6 picks for catalog preview)
  11: //
  12: // Credential: FIREBASE_MARKETING_READONLY_SA_JSON env var (GitHub Actions
  13: // secret). Local dev falls back to hardcoded flagship shop data â€” no
  14: // credentials needed for `astro dev`.
  15: //
  16: // Adapted from: _bmad-output/planning-artifacts/frontend-design-bundle/
  17: //               marketing-site/fetch_shop_content.ts
  18: // =============================================================================
  19: 
  20: // â”€â”€â”€ Types matching ShopThemeTokens schema â”€â”€â”€
  21: 
  22: export interface ShopContent {
  23:   shopId: string;
  24:   brandName: string;
  25:   brandNameEnglish: string;
  26:   ownerName: string;
  27:   taglineDevanagari: string;
  28:   taglineEnglish: string;
  29:   city: string;
  30:   marketArea: string;
  31:   establishedYear: number;
  32:   whatsappNumberE164: string;
  33:   upiVpa: string;
  34:   gstNumber: string | null;
  35:   shopkeeperFaceUrl: string;
  36:   greetingVoiceNoteUrl: string;
  37:   curatedPreview: SkuPreview[];
  38:   primaryColor: string;
  39:   accentColor: string;
  40: }
  41: 
  42: export interface SkuPreview {
  43:   skuId: string;
  44:   nameDevanagari: string;
  45:   nameEnglish: string;
  46:   priceInr: number;
  47:   thumbnailUrl: string;
  48: }
  49: 
  50: // â”€â”€â”€ Hardcoded fallback for local dev (no Firebase creds) â”€â”€â”€
  51: 
  52: const FALLBACK_SHOP: ShopContent = {
  53:   shopId: 'sunil-trading-company',
  54:   brandName: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
  55:   brandNameEnglish: 'Sunil Trading Company',
  56:   ownerName: 'à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾',
  57:   taglineDevanagari: 'à¤¹à¥ˆà¤°à¤¿à¤‚à¤—à¤Ÿà¤¨à¤—à¤‚à¤œ, à¤…à¤¯à¥‹à¤§à¥à¤¯à¤¾ à¤•à¥€ à¤­à¤°à¥‹à¤¸à¥‡à¤®à¤‚à¤¦ à¤…à¤²à¤®à¤¾à¤°à¥€ à¤¦à¥à¤•à¤¾à¤¨',
  58:   taglineEnglish: 'The trusted almirah shop in Harringtonganj, Ayodhya',
  59:   city: 'à¤…à¤¯à¥‹à¤§à¥à¤¯à¤¾',
  60:   marketArea: 'à¤¹à¥ˆà¤°à¤¿à¤‚à¤—à¤Ÿà¤¨à¤—à¤‚à¤œ à¤¬à¤¾à¤œà¤¼à¤¾à¤°',
  61:   establishedYear: 2003,
  62:   whatsappNumberE164: '+919876543210',
  63:   upiVpa: 'sunil@oksbi',
  64:   gstNumber: 'GST: 09AXXXX1234X1ZX',
  65:   shopkeeperFaceUrl: '',
  66:   greetingVoiceNoteUrl: '',
  67:   curatedPreview: [
  68:     {
  69:       skuId: 'godrej-slimline-2door-locker',
  70:       nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¸à¥à¤²à¤¿à¤®à¤²à¤¾à¤‡à¤¨ 2 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤²à¥‰à¤•à¤° à¤µà¤¾à¤²à¥€',
  71:       nameEnglish: 'Godrej Slimline 2-Door with Locker',
  72:       priceInr: 24190,
  73:       thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/9/v/r/-original-imahh5k8nmfpvhgz.jpeg',
  74:     },
  75:     {
  76:       skuId: 'godrej-interio-aceline-6door',
  77:       nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤à¤²à¤¾à¤‡à¤¨ 6 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤ªà¥à¤°à¥€à¤®à¤¿à¤¯à¤®',
  78:       nameEnglish: 'Godrej Interio Aceline 6-Door Premium',
  79:       priceInr: 35999,
  80:       thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/o/1/l/no-carbon-steel-900-66-slim00242f-brown-godrej-interio-1950-original-imahfw7gjsxmeahw.jpeg',
  81:     },
  82:     {
  83:       skuId: 'godrej-slimline-3door-mirror',
  84:       nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ 3 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤†à¤ˆà¤¨à¤¾ à¤µà¤¾à¤²à¥€ à¤…à¤²à¤®à¤¾à¤°à¥€',
  85:       nameEnglish: 'Godrej Interio Slimline 3-Door with Mirror',
  86:       priceInr: 29990,
  87:       thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/x/6/o/no-carbon-steel-900-78-30161803sd00983-red-godrej-interio-1985-original-imahfw7edzpcvyzh.jpeg',
  88:     },
  89:     {
  90:       skuId: 'godrej-storease-2door-compact',
  91:       nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¸à¥à¤Ÿà¥‹à¤°à¤ˆà¤œà¤¼ 2 à¤¦à¤°à¤µà¤¾à¤œà¤¼à¥‡ à¤•à¥‰à¤®à¥à¤ªà¥ˆà¤•à¥à¤Ÿ',
  92:       nameEnglish: 'Godrej StorEase 2-Door Compact',
  93:       priceInr: 12790,
  94:       thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/m/d/n/no-carbon-steel-900-29-6-30161803sd01741-blue-godrej-interio-450-original-imahh7qgttusfzwm.jpeg',
  95:     },
  96:     {
  97:       skuId: 'budget-single-door-steel',
  98:       nameDevanagari: 'à¤¬à¤œà¤Ÿ à¤¸à¤¿à¤‚à¤—à¤² à¤¦à¤°à¤µà¤¾à¤œà¤¼à¤¾ à¤¸à¥à¤Ÿà¥€à¤² à¤…à¤²à¤®à¤¾à¤°à¥€',
  99:       nameEnglish: 'Budget Single-Door Steel Almirah',
 100:       priceInr: 5841,
 101:       thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/y/k/5/no-carbon-steel-914-25-48-30161803sd01749-grey-godrej-interio-original-imahk7f7pgytksbr.jpeg',
 102:     },
 103:     {
 104:       skuId: 'godrej-heavy-duty-locker',
 105:       nameDevanagari: 'à¤—à¥‹à¤¦à¤°à¥‡à¤œ à¤¹à¥ˆà¤µà¥€ à¤¡à¥à¤¯à¥‚à¤Ÿà¥€ à¤²à¥‰à¤•à¤° à¤…à¤²à¤®à¤¾à¤°à¥€',
 106:       nameEnglish: 'Godrej Storofix Heavy Duty Locker',
 107:       priceInr: 10990,
 108:       thumbnailUrl: 'https://rukminim2.flixcart.com/image/832/832/xif0q/cupboard-almirah/d/0/m/no-carbon-steel-90-71-3-slim00782-green-godrej-interio-195-body-original-imahk7f7qatd2ejf.jpeg',
 109:     },
 110:   ],
 111:   primaryColor: '#1B3A4B',
 112:   accentColor: '#B8860B',
 113: };
 114: 
 115: // â”€â”€â”€ Main fetch function â”€â”€â”€
 116: 
 117: /**
 118:  * Fetches shop content from Firestore at build time. Falls back to hardcoded
 119:  * data when credentials are unavailable (local dev, CI without secrets).
 120:  *
 121:  * M5.3 ACs:
 122:  *   #1: Top 6 SKUs from most recent curated shortlist baked at build time
 123:  *   #2: Each preview shows Golden Hour photo, Devanagari name, price
 124:  *   #4: "à¤ªà¥‚à¤°à¤¾ à¤•à¥ˆà¤Ÿà¤²à¥‰à¤— à¤¦à¥‡à¤–à¤¿à¤" CTA links into customer app
 125:  */
 126: export async function fetchShopContent(
 127:   shopId: string,
 128: ): Promise<ShopContent> {
 129:   const saJson = import.meta.env.FIREBASE_MARKETING_READONLY_SA_JSON
 130:     ?? process.env.FIREBASE_MARKETING_READONLY_SA_JSON
 131:     ?? '';
 132: 
 133:   if (!saJson) {
 134:     console.warn(
 135:       '[fetch_shop_content] No FIREBASE_MARKETING_READONLY_SA_JSON â€” using fallback data.',
 136:     );
 137:     return { ...FALLBACK_SHOP, shopId };
 138:   }
 139: 
 140:   // Dynamic import to avoid bundling firebase-admin in the static output.
 141:   // Astro tree-shakes server-only imports from the client bundle.
 142:   const { initializeApp, cert, getApps } = await import('firebase-admin/app');
 143:   const { getFirestore } = await import('firebase-admin/firestore');
 144:   const { getStorage } = await import('firebase-admin/storage');
 145: 
 146:   // Initialize admin SDK once
 147:   const serviceAccount = JSON.parse(saJson);
 148:   const app =
 149:     getApps().length > 0
 150:       ? getApps()[0]
 151:       : initializeApp({
 152:           credential: cert(serviceAccount),
 153:           storageBucket:
 154:             import.meta.env.FIREBASE_STORAGE_BUCKET
 155:             ?? process.env.FIREBASE_STORAGE_BUCKET
 156:             ?? 'yugma-dukaan-dev.firebasestorage.app',
 157:         });
 158: 
 159:   const db = getFirestore(app);
 160:   const storage = getStorage(app);
 161: 
 162:   // 1. Fetch shop theme tokens
 163:   const themeDoc = await db
 164:     .collection('shops')
 165:     .doc(shopId)
 166:     .collection('theme')
 167:     .doc('current')
 168:     .get();
 169: 
 170:   if (!themeDoc.exists) {
 171:     console.warn(
 172:       `[fetch_shop_content] No theme at shops/${shopId}/theme/current â€” using fallback.`,
 173:     );
 174:     return { ...FALLBACK_SHOP, shopId };
 175:   }
 176: 
 177:   const theme = themeDoc.data()!;
 178: 
 179:   // 2. Fetch greeting voice note signed URL (7-day expiry)
 180:   let greetingVoiceNoteUrl = '';
 181:   if (theme.greetingVoiceNoteId) {
 182:     try {
 183:       const voiceFile = storage
 184:         .bucket()
 185:         .file(`shops/${shopId}/voice_notes/${theme.greetingVoiceNoteId}.m4a`);
 186:       const [signedUrl] = await voiceFile.getSignedUrl({
 187:         action: 'read',
 188:         expires: Date.now() + 7 * 24 * 60 * 60 * 1000,
 189:       });
 190:       greetingVoiceNoteUrl = signedUrl;
 191:     } catch (e) {
 192:       console.warn(
 193:         `[fetch_shop_content] Voice note unavailable for ${shopId}:`,
 194:         e,
 195:       );
 196:     }
 197:   }
 198: 
 199:   // 3. Fetch top curated shortlist for catalog preview (M5.3 AC #1)
 200:   const curatedPreview: SkuPreview[] = [];
 201: 
 202:   try {
 203:     const shortlistsSnap = await db
 204:       .collection('shops')
 205:       .doc(shopId)
 206:       .collection('curatedShortlists')
 207:       .where('isActive', '==', true)
 208:       .where('occasion', '==', 'shaadi')
 209:       .limit(1)
 210:       .get();
 211: 
 212:     if (!shortlistsSnap.empty) {
 213:       const shortlist = shortlistsSnap.docs[0].data();
 214:       const skuIds = (shortlist.skuIdsInOrder as string[]).slice(0, 6);
 215: 
 216:       for (const skuId of skuIds) {
 217:         const skuDoc = await db
 218:           .collection('shops')
 219:           .doc(shopId)
 220:           .collection('inventory')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/marketing_site/src/lib/fetch_shop_content.ts | Select-Object -Skip 220 -First 140 | ForEach-Object {"{0,4}: {1}" -f ($global:fsc2=220+($global:fsc2c=$global:fsc2c+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 604ms:
 221:           .doc(skuId)
 222:           .get();
 223: 
 224:         if (skuDoc.exists) {
 225:           const sku = skuDoc.data()!;
 226:           curatedPreview.push({
 227:             skuId,
 228:             nameDevanagari: sku.nameDevanagari ?? sku.name ?? '',
 229:             nameEnglish: sku.nameEnglish ?? sku.name ?? '',
 230:             priceInr: sku.basePrice ?? 0,
 231:             thumbnailUrl: sku.fallbackPhotoUrls?.[0] ?? '',
 232:           });
 233:         }
 234:       }
 235:     }
 236:   } catch (e) {
 237:     console.warn(
 238:       `[fetch_shop_content] Shortlist fetch failed for ${shopId}:`,
 239:       e,
 240:     );
 241:   }
 242: 
 243:   // M5.3 Edge #1: No curated shortlist â†’ empty array (template shows "à¤œà¤²à¥à¤¦ à¤¹à¥€")
 244: 
 245:   return {
 246:     shopId: theme.shopId ?? shopId,
 247:     brandName: theme.brandName ?? FALLBACK_SHOP.brandName,
 248:     brandNameEnglish: theme.brandNameEnglish ?? FALLBACK_SHOP.brandNameEnglish,
 249:     ownerName: theme.ownerName ?? FALLBACK_SHOP.ownerName,
 250:     taglineDevanagari:
 251:       theme.taglineDevanagari ?? FALLBACK_SHOP.taglineDevanagari,
 252:     taglineEnglish: theme.taglineEnglish ?? FALLBACK_SHOP.taglineEnglish,
 253:     city: theme.city ?? FALLBACK_SHOP.city,
 254:     marketArea: theme.marketArea ?? FALLBACK_SHOP.marketArea,
 255:     establishedYear: theme.establishedYear ?? FALLBACK_SHOP.establishedYear,
 256:     whatsappNumberE164:
 257:       theme.whatsappNumberE164 ?? FALLBACK_SHOP.whatsappNumberE164,
 258:     upiVpa: theme.upiVpa ?? FALLBACK_SHOP.upiVpa,
 259:     gstNumber: theme.gstNumber ?? null,
 260:     shopkeeperFaceUrl: theme.shopkeeperFaceUrl ?? '',
 261:     greetingVoiceNoteUrl,
 262:     curatedPreview,
 263:     primaryColor: theme.primaryColorHex ?? FALLBACK_SHOP.primaryColor,
 264:     accentColor: theme.accentColorHex ?? FALLBACK_SHOP.accentColor,
 265:   };
 266: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content melos.yaml | Select-Object -First 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 487ms:
# =============================================================================
# Yugma Dukaan â€” Melos workspace config
# Per SAD Â§3 â€” recommended over native pubspec workspaces (more mature 2026)
# =============================================================================

name: yugma_dukaan

repository: https://github.com/yugmalabs/yugma-dukaan

packages:
  - apps/customer_app
  - apps/shopkeeper_app
  - packages/lib_core

command:
  bootstrap:
    runPubGetInParallel: true
    usePubspecOverrides: true

scripts:
  # ---------- Codegen ----------
  build_runner:
    description: Run build_runner across all packages (Freezed, Riverpod, json_serializable)
    run: melos exec --depends-on="build_runner" -- "dart run build_runner build --delete-conflicting-outputs"

  build_runner_watch:
    description: Watch mode for build_runner
    run: melos exec --depends-on="build_runner" -- "dart run build_runner watch --delete-conflicting-outputs"

  # ---------- Quality ----------
  analyze:
    description: Static analysis across all packages
    # --fatal-warnings escalates actual errors/warnings to exit 1.
    # --fatal-infos was removed because the 536 style infos (prefer_const,
    # require_trailing_commas, etc.) are not correctness issues and blocked CI.
    # Correctness items remain as error: in analysis_options.yaml (errors block).
    run: melos exec -- "dart analyze --fatal-warnings"

  format:
    description: Format all Dart files
    run: melos exec -- "dart format --set-exit-if-changed ."

  # ---------- Tests ----------
  test:
    description: Run unit tests across all packages
    run: melos exec --dir-exists="test" -- "flutter test"

  test:cross-tenant:
    description: Run the cross-tenant integrity test (THE one that blocks every PR â€” see ADR-012)
    run: melos exec --scope="lib_core" -- "flutter test test/cross_tenant_integrity_test.dart"

  # ---------- Dev ----------
  dev:customer:
    description: Run customer app in debug mode
    exec:
      concurrency: 1
    run: flutter run
    packageFilters:
      scope: customer_app

  dev:shopkeeper:
    description: Run shopkeeper app in debug mode
    exec:
      concurrency: 1
    run: flutter run
    packageFilters:
      scope: shopkeeper_app

  # ---------- Clean ----------
  clean:
    description: Clean all Flutter build artifacts
    run: melos exec -- "flutter clean"


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/chat/customer_chat_screen.dart | Select-Object -First 230 | ForEach-Object {"{0,4}: {1}" -f ($global:ccs=$global:ccs+1), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 570ms:
   1: // =============================================================================
   2: // CustomerChatScreen â€” wires the lib_core ChatScreen with customer-specific
   3: // send logic and Riverpod state management.
   4: //
   5: // Per P2.4 + P2.5: this is the customer_app-specific wrapper that:
   6: //   1. Reads the ChatController (family provider keyed by projectId)
   7: //   2. Passes real-time messages + delivery statuses to ChatScreen
   8: //   3. Wires the onSendText callback to ChatController.sendText
   9: //   4. Wires the onLoadOlder callback to ChatController.loadOlderMessages
  10: //   5. Generates the thread title with order suffix (P2.4 AC #5)
  11: //
  12: // Per Standing Rule 11: this screen ONLY imports customer-safe patches.
  13: // =============================================================================
  14: 
  15: import 'dart:async';
  16: 
  17: import 'package:customer_app/features/chat/chat_controller.dart';
  18: import 'package:customer_app/features/chat/read_tracking_controller.dart';
  19: import 'package:customer_app/features/chat/voice_playback_controller.dart';
  20: import 'package:customer_app/features/project/draft_controller.dart';
  21: import 'package:customer_app/main.dart';
  22: import 'package:flutter/material.dart';
  23: import 'package:flutter_riverpod/flutter_riverpod.dart';
  24: import 'package:go_router/go_router.dart';
  25: import 'package:lib_core/lib_core.dart';
  26: 
  27: /// Customer-side chat screen â€” wraps [ChatScreen] from lib_core with
  28: /// customer-app-specific Riverpod wiring.
  29: class CustomerChatScreen extends ConsumerStatefulWidget {
  30:   /// Create the customer chat screen.
  31:   const CustomerChatScreen({
  32:     super.key,
  33:     required this.projectId,
  34:     required this.strings,
  35:   });
  36: 
  37:   /// The project this chat thread is attached to.
  38:   final String projectId;
  39: 
  40:   /// Locale-resolved strings.
  41:   final AppStrings strings;
  42: 
  43:   @override
  44:   ConsumerState<CustomerChatScreen> createState() => _CustomerChatScreenState();
  45: }
  46: 
  47: class _CustomerChatScreenState extends ConsumerState<CustomerChatScreen> {
  48:   /// Guard to avoid redundant Firestore batch writes â€” markThreadAsRead is
  49:   /// idempotent (arrayUnion) but we avoid wasteful repeat calls.
  50:   bool _hasMarkedRead = false;
  51: 
  52:   @override
  53:   Widget build(BuildContext context) {
  54:     final theme = context.yugmaTheme;
  55:     final chatAsync = ref.watch(chatControllerProvider(widget.projectId));
  56:     final authProvider = ref.read(authProviderInstanceProvider);
  57:     final currentUser = authProvider.currentUser;
  58: 
  59:     if (currentUser == null) {
  60:       return Scaffold(
  61:         backgroundColor: theme.shopBackground,
  62:         body: Center(
  63:           child: Text(
  64:             widget.strings.opsAppNotAuthorized,
  65:             style: theme.bodyDeva,
  66:           ),
  67:         ),
  68:       );
  69:     }
  70: 
  71:     // Generate order suffix from projectId â€” last 3 chars uppercase.
  72:     final orderSuffix = widget.projectId.length >= 3
  73:         ? widget.projectId.substring(widget.projectId.length - 3).toUpperCase()
  74:         : widget.projectId.toUpperCase();
  75: 
  76:     final threadTitle = widget.strings.chatThreadTitleWithOrder(orderSuffix);
  77: 
  78:     return chatAsync.when(
  79:       loading: () => Scaffold(
  80:         backgroundColor: theme.shopBackground,
  81:         appBar: AppBar(
  82:           backgroundColor: theme.shopSurface,
  83:           title: Text(threadTitle, style: theme.bodyDeva),
  84:           iconTheme: IconThemeData(color: theme.shopPrimary),
  85:         ),
  86:         body: Center(
  87:           child: CircularProgressIndicator(color: theme.shopAccent),
  88:         ),
  89:       ),
  90:       error: (err, _) => Scaffold(
  91:         backgroundColor: theme.shopBackground,
  92:         appBar: AppBar(
  93:           backgroundColor: theme.shopSurface,
  94:           title: Text(threadTitle, style: theme.bodyDeva),
  95:           iconTheme: IconThemeData(color: theme.shopPrimary),
  96:         ),
  97:         body: YugmaErrorBanner(error: err),
  98:       ),
  99:       data: (chatState) {
 100:         // P2.7: Mark all messages as read when the thread is first displayed.
 101:         // markThreadAsRead uses arrayUnion â€” idempotent, but the guard avoids
 102:         // redundant Firestore batch writes on every rebuild.
 103:         if (!_hasMarkedRead && chatState.messages.isNotEmpty) {
 104:           _hasMarkedRead = true;
 105:           WidgetsBinding.instance.addPostFrameCallback((_) {
 106:             ref.read(readTrackingProvider).markThreadAsRead(
 107:                   projectId: widget.projectId,
 108:                   currentUid: currentUser.uid,
 109:                   messages: chatState.messages,
 110:                 );
 111:           });
 112:         }
 113: 
 114:         // Build delivery status map for optimistic UI.
 115:         final deliveryStatuses = <String, MessageDeliveryStatus>{};
 116:         for (final msg in chatState.messages) {
 117:           if (chatState.pendingMessageIds.contains(msg.messageId)) {
 118:             deliveryStatuses[msg.messageId] = MessageDeliveryStatus.pending;
 119:           } else {
 120:             deliveryStatuses[msg.messageId] = MessageDeliveryStatus.delivered;
 121:           }
 122:         }
 123: 
 124:         // C3.3: Build proposal metadata from draft line items.
 125:         final draftState = ref.watch(draftControllerProvider).valueOrNull;
 126:         final proposalMetadata = <String, ProposalDisplayMetadata>{};
 127:         final voicePlayback = ref.watch(voicePlaybackProvider);
 128:         final shopId = ref.read(shopIdProviderProvider).shopId;
 129: 
 130:         for (final msg in chatState.messages) {
 131:           if (msg.isPriceProposal) {
 132:             final lineItem = draftState?.lineItems
 133:                 .where((li) => li.lineItemId == msg.lineItemId)
 134:                 .firstOrNull;
 135:             final isAccepted = lineItem?.finalPrice == msg.proposedPrice;
 136:             proposalMetadata[msg.messageId] = ProposalDisplayMetadata(
 137:               skuName: lineItem?.skuName ?? '',
 138:               originalPrice: lineItem?.unitPriceInr,
 139:               isAccepted: isAccepted,
 140:             );
 141:           }
 142:         }
 143: 
 144:         return ChatScreen(
 145:           threadTitle: threadTitle,
 146:           strings: widget.strings,
 147:           currentUserUid: currentUser.uid,
 148:           messages: chatState.messages,
 149:           deliveryStatuses: deliveryStatuses,
 150:           isLoadingOlder: chatState.isLoadingOlder,
 151:           onSendText: (text) {
 152:             ref
 153:                 .read(chatControllerProvider(widget.projectId).notifier)
 154:                 .sendText(text);
 155:           },
 156:           onLoadOlder: () {
 157:             ref
 158:                 .read(chatControllerProvider(widget.projectId).notifier)
 159:                 .loadOlderMessages();
 160:           },
 161:           onBack: () => context.pop(),
 162:           // C3.3: wire proposal acceptance.
 163:           onAcceptProposal: (messageId) {
 164:             ref
 165:                 .read(chatControllerProvider(widget.projectId).notifier)
 166:                 .acceptPriceProposal(messageId);
 167:           },
 168:           proposalMetadata: proposalMetadata,
 169:           activeVoiceNoteId: voicePlayback.activeVoiceNoteId,
 170:           activeVoiceNoteProgress: voicePlayback.progress,
 171:           isActiveVoiceNotePlaying: voicePlayback.isPlaying,
 172:           onVoiceNotePlayPause: (message, shouldPlay) {
 173:             final voiceNoteId = message.voiceNoteId;
 174:             if (voiceNoteId == null || voiceNoteId.isEmpty) return;
 175: 
 176:             final playback = ref.read(voicePlaybackProvider.notifier);
 177:             if (shouldPlay) {
 178:               unawaited(playback.play(
 179:                 voiceNoteId: voiceNoteId,
 180:                 durationSeconds: message.voiceNoteDurationSeconds ?? 0,
 181:                 // Codex r7 finding #2: project-scoped path matches the
 182:                 // shopkeeper upload site + the tightened Storage rule.
 183:                 audioStorageRef:
 184:                     'shops/$shopId/chat_voice_notes/${widget.projectId}/$voiceNoteId.m4a',
 185:               ));
 186:             } else {
 187:               playback.pause();
 188:             }
 189:           },
 190:         );
 191:       },
 192:     );
 193:   }
 194: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules | Select-Object -Skip 1000 -First 80 | ForEach-Object {"{0,4}: {1}" -f ($global:mr=1000+($global:mrc=$global:mrc+1)), $_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 544ms:
1001:                            && request.resource.data.voiceNoteDurationSeconds <= 60
1002:                            && request.resource.data.keys().hasOnly([
1003:                                 'messageId', 'shopId', 'threadId', 'projectId',
1004:                                 'authorUid', 'authorRole', 'type',
1005:                                 'voiceNoteId', 'voiceNoteDurationSeconds',
1006:                                 'sentAt', 'readByUids'
1007:                               ]))
1008:                           ||
1009:                           // ---- image ----
1010:                           (request.resource.data.type == 'image'
1011:                            && request.resource.data.imageUrl is string
1012:                            && request.resource.data.imageUrl.size() > 0
1013:                            && request.resource.data.keys().hasOnly([
1014:                                 'messageId', 'shopId', 'threadId', 'projectId',
1015:                                 'authorUid', 'authorRole', 'type', 'imageUrl',
1016:                                 'sentAt', 'readByUids'
1017:                               ]))
1018:                           ||
1019:                           // ---- price_proposal â€” operator only ----
1020:                           (request.resource.data.type == 'price_proposal'
1021:                            && isShopOperator(shopId)
1022:                            && request.resource.data.proposedPrice is number
1023:                            && request.resource.data.proposedPrice >= 0
1024:                            && request.resource.data.lineItemId is string
1025:                            && request.resource.data.lineItemId.size() > 0
1026:                            && request.resource.data.keys().hasOnly([
1027:                                 'messageId', 'shopId', 'threadId', 'projectId',
1028:                                 'authorUid', 'authorRole', 'type',
1029:                                 'proposedPrice', 'lineItemId',
1030:                                 'sentAt', 'readByUids'
1031:                               ]))
1032:                         );
1033: 
1034:           // Update: ONLY readByUids (read-tracking). Caller must be the thread
1035:           // owner or a shop operator â€” same membership check as create.
1036:           allow update: if isSignedIn()
1037:                         && shopIsWritable(shopId)
1038:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
1039:                             || isShopOperator(shopId))
1040:                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
1041: 
1042:           // Messages are immutable â€” never delete.
1043:           allow delete: if false;
1044:         }
1045:       }
1046: 
1047:       // ---------------------------------------------------------------------
1048:       // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
1049:       // Customer profile doc created during anonymous auth, upgraded on
1050:       // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
1051:       // ---------------------------------------------------------------------
1052: 
1053:       match /customers/{customerId} {
1054:         // Read: self (customer reads own doc) OR operator (for customer info
1055:         // display in project detail, memory, etc.).
1056:         allow read: if isSignedIn()
1057:                     && (request.auth.uid == customerId
1058:                         || isShopOperator(shopId));
1059: 
1060:         // Create: customer creates own doc during onboarding.
1061:         // CustomerRepo.createAnonymous() is idempotent via transaction.
1062:         allow create: if isSignedIn()
1063:                       && shopIdMatches(shopId)
1064:                       && request.resource.data.customerId == request.auth.uid
1065:                       && shopIsWritable(shopId);
1066: 
1067:         // Update: partitioned into customer-self and operator branches.
1068:         // shopId and customerId are ownership fields â€” immutable after create.
1069:         // isPhoneVerified and previousProjectIds are CF-only fields: they must
1070:         // never be set by clients (Admin SDK from Cloud Functions is the only
1071:         // authorised writer for those fields).
1072:         allow update: if isSignedIn()
1073:                       && shopIsWritable(shopId)
1074:                       && request.resource.data.shopId == resource.data.shopId
1075:                       && request.resource.data.customerId == resource.data.customerId
1076:                       && (
1077:                         // Customer self-update: safe profile fields only
1078:                         (request.auth.uid == customerId
1079:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
1080:                               'displayName', 'updatedAt'

codex
The patch introduces security regressions in Storage rules and a production Android sign-in configuration issue. These are blocking for privacy and core shopkeeper authentication.

Full review comments:

- [P1] Keep legacy chat voice notes private — C:\Alok\Business Projects\Almira-Project\storage.rules:84-91
  When upgrading an environment that already has shopkeeper chat audio, those files were written by the previous client to `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` with `attachmentType: project`. This new rule makes that entire prefix readable to any anonymous user whenever the shop doc exists, so old private chat replies become downloadable by anyone who can obtain or guess the timestamp-based voice note id. Split public greeting/presence audio into a separate prefix or keep this prefix private until legacy project notes are migrated.

- [P1] Bind chat audio reads to the project owner — C:\Alok\Business Projects\Almira-Project\storage.rules:152-157
  For a project whose chat thread doc does not exist yet, the existing chatThread create rule lets any signed-in customer create `/chatThreads/{projectId}` with themselves as `customerUid`; this new storage rule then trusts that spoofable thread doc and grants access to `chat_voice_notes/{projectId}`. A customer can therefore claim another customer's uninitialized thread and read its private chat audio; check `/projects/{projectId}.customerUid` (or require both project and thread ownership to match) instead of trusting the thread alone.

- [P1] Register Android OAuth for the shipped package — C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\android\app\google-services.prod.json:119-123
  For the production config selected by `FIREBASE_ENV=prod`, the `com.yugmalabs.shopkeeper_app` client only contains a web OAuth client and no Android `client_type: 1` entry for this package/signing certificate. The shopkeeper app's core auth path uses `GoogleSignIn()`; release APKs built with this config will fail Google Sign-In with the usual Android OAuth configuration error until the actual `applicationId` has a package/SHA OAuth client (staging has the same problem with an empty `oauth_client`).

- [P2] Merge custom claims when seeding operators — C:\Alok\Business Projects\Almira-Project\tools\seed_operator.mjs:93-93
  If this emergency script is run for an account that already has unrelated custom claims, `setCustomUserClaims` replaces the entire claim map and will silently drop them (for example `yugmaAdmin`, which the production callables in this patch explicitly preserve). Read the existing user record and spread `customClaims` before setting `role` and `shopId` so the manual recovery path does not revoke other access.
2026-05-16T12:46:48.198257Z ERROR codex_core::session: failed to record rollout items: thread 019e30bf-b447-7a33-9616-a869503155c8 not found
2026-05-16T12:46:48.385737Z ERROR codex_core::session: failed to record rollout items: thread 019e30bf-b385-7441-b88d-5279025e17f9 not found
The patch introduces security regressions in Storage rules and a production Android sign-in configuration issue. These are blocking for privacy and core shopkeeper authentication.

Full review comments:

- [P1] Keep legacy chat voice notes private — C:\Alok\Business Projects\Almira-Project\storage.rules:84-91
  When upgrading an environment that already has shopkeeper chat audio, those files were written by the previous client to `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` with `attachmentType: project`. This new rule makes that entire prefix readable to any anonymous user whenever the shop doc exists, so old private chat replies become downloadable by anyone who can obtain or guess the timestamp-based voice note id. Split public greeting/presence audio into a separate prefix or keep this prefix private until legacy project notes are migrated.

- [P1] Bind chat audio reads to the project owner — C:\Alok\Business Projects\Almira-Project\storage.rules:152-157
  For a project whose chat thread doc does not exist yet, the existing chatThread create rule lets any signed-in customer create `/chatThreads/{projectId}` with themselves as `customerUid`; this new storage rule then trusts that spoofable thread doc and grants access to `chat_voice_notes/{projectId}`. A customer can therefore claim another customer's uninitialized thread and read its private chat audio; check `/projects/{projectId}.customerUid` (or require both project and thread ownership to match) instead of trusting the thread alone.

- [P1] Register Android OAuth for the shipped package — C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\android\app\google-services.prod.json:119-123
  For the production config selected by `FIREBASE_ENV=prod`, the `com.yugmalabs.shopkeeper_app` client only contains a web OAuth client and no Android `client_type: 1` entry for this package/signing certificate. The shopkeeper app's core auth path uses `GoogleSignIn()`; release APKs built with this config will fail Google Sign-In with the usual Android OAuth configuration error until the actual `applicationId` has a package/SHA OAuth client (staging has the same problem with an empty `oauth_client`).

- [P2] Merge custom claims when seeding operators — C:\Alok\Business Projects\Almira-Project\tools\seed_operator.mjs:93-93
  If this emergency script is run for an account that already has unrelated custom claims, `setCustomUserClaims` replaces the entire claim map and will silently drop them (for example `yugmaAdmin`, which the production callables in this patch explicitly preserve). Read the existing user record and spread `customClaims` before setting `role` and `shopId` so the manual recovery path does not revoke other access.
