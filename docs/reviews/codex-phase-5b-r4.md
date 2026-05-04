OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5f2-548d-75f0-b4a1-e650cb314b90
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 382ms:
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
diff --git a/firestore.rules b/firestore.rules
index 937ca06..b7ee513 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -33,19 +33,36 @@ service cloud.firestore {
       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
     }
 
+    // Phase 5B: defensive read of the shopId custom claim.
+    //
+    // Firestore rules `Map.foo` member-access THROWS when the key is absent
+    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
+    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
+    // /projects create rule is documented as allowing them. Returning null
+    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
+    // anonymous users instead of erroring and forcing the rule into deny.
+    // No behavior change for authenticated callers (operator + phone-OTP).
     function callerShopId() {
-      return request.auth.token.shopId;
+      return request.auth.token.get('shopId', null);
     }
 
     function callerRole() {
       return request.auth.token.role;
     }
 
-    // True when the caller either has no shopId claim (anonymous pre-OTP) or
-    // their claim matches the target shopId. Prevents authenticated users from
-    // a different shop writing into this shop's namespace.
+    // True when the caller's shopId claim matches the target shopId, OR the
+    // caller is *anonymous and* has no shopId claim (the pre-OTP customer
+    // path documented by PRD P2.1).
+    //
+    // Phase 5B r2 (Codex r1 #1): the previous form `callerShopId() == null`
+    // also passed for non-anonymous signed-in users whose token had not yet
+    // received a shopId claim (phone-OTP or Google operator pre-claim-issue),
+    // opening a cross-tenant pollution path on /projects, /chatThreads, and
+    // /decision_circles. The null-claim bypass is now gated on isAnonymous(),
+    // so non-anonymous users without a shopId claim are rejected.
     function callerShopMatchesOrUnset(shopId) {
-      return callerShopId() == null || callerShopId() == shopId;
+      return callerShopId() == shopId
+          || (isAnonymous() && callerShopId() == null);
     }
 
     function isShopMember(shopId) {
@@ -399,13 +416,48 @@ service cloud.firestore {
         // Create: customer creates draft. Anonymous or phone-verified.
         // callerShopMatchesOrUnset: anonymous users (no claim) may create;
         // authenticated users from another shop are blocked.
-        // shopIsWritable intentionally omitted to avoid an extra read that
-        // can fail for anonymous users who lack the shopId claim.
+        //
+        // Phase 5B hardening (PR #4):
+        //   1. customerId == auth.uid   — closes the customerUid/customerId
+        //      mismatch attack via REST API where one identity field bypassed
+        //      the partition check while the other tagged the doc to a victim.
+        //   2. keys().hasOnly([...])    — exact-keys allowlist. Settlement
+        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
+        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
+        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
+        //      upiTransactionId cannot be pre-set at create — they belong to
+        //      operator-update or system-patch flows.
+        //   3. amountReceivedByShop IS allowed at create but constrained to
+        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
+        //      non-zero value at create is money-state pre-pollution and is
+        //      rejected; the Triple Zero invariant remains enforced at the
+        //      paid/closed state transitions in `allow update` below.
+        //   4. shopIsWritable(shopId) — Phase 5B r3 (Codex r2 #1).
+        //      Honours the ADR-013 lifecycle freeze for anonymous callers
+        //      too. Previously omitted on the (incorrect) premise that
+        //      shopIsWritable's internal get() required the caller's
+        //      shopId claim — it does not. Without this gate, an anonymous
+        //      caller could create projects in a missing or deactivated
+        //      shop, bypassing the documented write-freeze.
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && callerShopMatchesOrUnset(shopId)
+                      && shopIsWritable(shopId)
                       && request.resource.data.customerUid == request.auth.uid
-                      && request.resource.data.state == 'draft';
+                      && request.resource.data.customerId == request.auth.uid
+                      && request.resource.data.state == 'draft'
+                      && (
+                        !('amountReceivedByShop' in request.resource.data)
+                        || request.resource.data.amountReceivedByShop == 0
+                      )
+                      && request.resource.data.keys().hasOnly([
+                           'projectId', 'shopId', 'customerUid', 'customerId',
+                           'state', 'totalAmount', 'amountReceivedByShop',
+                           'lineItems', 'lineItemsCount',
+                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
+                           'occasion', 'customerDisplayName', 'customerPhone',
+                           'createdAt', 'updatedAt'
+                         ]);
 
         // Update: partitioned by identity + state machine + field restriction.
         // SEC004 fix: customer updates are now field-restricted via
@@ -495,7 +547,19 @@ service cloud.firestore {
                            //     Excludes lineItems (server-authoritative),
                            //     paymentMethod, customerVpa,
                            //     amountReceivedByShop, paidAt.
+                           //
+                           //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
+                           //     is the OTP-at-commit gate (Five Truths #2 —
+                           //     "Anon → Phone OTP at commit → silent
+                           //     forever"). Without it, an anonymous caller
+                           //     who created a draft via the Phase 5B path
+                           //     could immediately commit it via REST,
+                           //     bypassing the OTP requirement that the Dart
+                           //     applyCustomerCommitPatch enforces
+                           //     client-side. The check is defensive against
+                           //     REST clients that bypass Dart.
                            (request.resource.data.state == 'committed'
+                            && isPhoneVerified()
                             && isValidProjectStateTransition(
                                  resource.data.state,
                                  request.resource.data.state
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index f3d88f8..2598e00 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1170,6 +1170,245 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
       );
     });
+
+    // -------------------------------------------------------------------------
+    // Phase 5B — /projects create identity + money-state allowlist
+    //
+    // Adds three negative tests (customerId mismatch, amountReceivedByShop
+    // pre-pollution, settlement-field pre-set) and two green-path tests
+    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
+    // body — guards against the rule accidentally rejecting the live customer
+    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
+    // -------------------------------------------------------------------------
+
+    test('Phase 5B — project create rejects customerId mismatch', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p1').set({
+          projectId: 'p1',
+          shopId: 'shop_1',
+          customerUid: 'alice', // matches caller
+          customerId: 'mallory', // does NOT match caller — should be rejected
+          state: 'draft',
+          totalAmount: 0,
+          lineItems: [],
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
+      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
+      // (it is part of the existing ProjectRepo.createDraft body) but
+      // constrains the value to == 0. Any non-zero value at create is
+      // money-state pre-pollution.
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p2').set({
+          projectId: 'p2',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 99999, // non-zero pre-pollution — rejected
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
+      // Guards against accidentally tightening the rule to exclude
+      // amountReceivedByShop entirely, which would break the existing
+      // ProjectRepo.createDraft body (which writes 0).
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/p2b').set({
+          projectId: 'p2b',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0, // explicitly 0 — must be allowed
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create rejects pre-set paidAt', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p3').set({
+          projectId: 'p3',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          paidAt: new Date(), // settlement field — should be rejected at create
+          lineItems: [],
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B r2 (Codex r1 #1) — phone-OTP user without shopId claim cannot create project (locks down null-claim bypass)', async () => {
+      // Regression test for the over-broad helper fix. The pre-r2 form
+      // `callerShopId() == null` returned true for ANY missing claim,
+      // which let phone-OTP or Google users without a shopId claim
+      // (e.g. during claim refresh windows) create projects in arbitrary
+      // shops. Post-r2 the null-claim bypass is gated on isAnonymous(),
+      // so this caller is rejected.
+      const ctx = testEnv.authenticatedContext('phone-no-claim', {
+        firebase: { sign_in_provider: 'phone' },
+        // Intentionally NO shopId claim — simulates the pre-claim window.
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p-noclaim').set({
+          projectId: 'p-noclaim',
+          shopId: 'shop_1',
+          customerUid: 'phone-no-claim',
+          customerId: 'phone-no-claim',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B r3 (Codex r2 #1) — anonymous user cannot create project when shop is deactivating', async () => {
+      // Regression test for the shopIsWritable() gate. Without it an
+      // anonymous caller could create /projects under a shop whose
+      // shopLifecycle != 'active', bypassing the ADR-013 write-freeze
+      // that the rest of the rule set honours. This test sets shop_2 to
+      // 'deactivating' and verifies the create is denied for an anon
+      // user even though every other Phase 5B condition is satisfied.
+      await setShopLifecycle('shop_2', 'deactivating');
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_2/projects/p-frozen').set({
+          projectId: 'p-frozen',
+          shopId: 'shop_2',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B r4 (Codex r3 #1) — anonymous user cannot commit own draft (Five Truths #2 OTP-at-commit gate)', async () => {
+      // Regression test for the OTP-at-commit gate. Phase 5B r1 enabled
+      // anonymous /projects create; without the isPhoneVerified() gate
+      // on the commit transition, the same anonymous caller could move
+      // draft -> committed via REST and bypass the OTP step that
+      // applyCustomerCommitPatch enforces client-side. Five Truths #2:
+      // "Anon -> Phone OTP at commit -> silent forever".
+      //
+      // Seed a draft project owned by anon uid 'alice', then have anon
+      // 'alice' try to commit it. Rule must reject because the caller is
+      // not phone-verified.
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .doc('shops/shop_1/projects/p-anon-commit')
+          .set({
+            projectId: 'p-anon-commit',
+            shopId: 'shop_1',
+            customerUid: 'alice',
+            customerId: 'alice',
+            state: 'draft',
+            totalAmount: 0,
+            amountReceivedByShop: 0,
+            lineItemsCount: 0,
+            lineItems: [],
+            unreadCountForCustomer: 0,
+            unreadCountForShopkeeper: 0,
+            createdAt: new Date(),
+            updatedAt: new Date(),
+          });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p-anon-commit').update({
+          state: 'committed',
+          committedAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
+      // Mirrors the EXACT body that ProjectRepo.createDraft writes
+      // (apps/customer_app + packages/lib_core project_repo.dart). If this
+      // test fails, customer draft creation is broken in production.
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/p4').set({
+          projectId: 'p4',
+          shopId: 'shop_1',
+          customerId: 'alice',
+          customerUid: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
   });
 
   describe('Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle', () => {
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -First 620' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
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

    // Phase 5B: defensive read of the shopId custom claim.
    //
    // Firestore rules `Map.foo` member-access THROWS when the key is absent
    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
    // /projects create rule is documented as allowing them. Returning null
    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
    // anonymous users instead of erroring and forcing the rule into deny.
    // No behavior change for authenticated callers (operator + phone-OTP).
    function callerShopId() {
      return request.auth.token.get('shopId', null);
    }

    function callerRole() {
      return request.auth.token.role;
    }

    // True when the caller's shopId claim matches the target shopId, OR the
    // caller is *anonymous and* has no shopId claim (the pre-OTP customer
    // path documented by PRD P2.1).
    //
    // Phase 5B r2 (Codex r1 #1): the previous form `callerShopId() == null`
    // also passed for non-anonymous signed-in users whose token had not yet
    // received a shopId claim (phone-OTP or Google operator pre-claim-issue),
    // opening a cross-tenant pollution path on /projects, /chatThreads, and
    // /decision_circles. The null-claim bypass is now gated on isAnonymous(),
    // so non-anonymous users without a shopId claim are rejected.
    function callerShopMatchesOrUnset(shopId) {
      return callerShopId() == shopId
          || (isAnonymous() && callerShopId() == null);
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
        //
        // Phase 5B hardening (PR #4):
        //   1. customerId == auth.uid   â€” closes the customerUid/customerId
        //      mismatch attack via REST API where one identity field bypassed
        //      the partition check while the other tagged the doc to a victim.
        //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
        //      upiTransactionId cannot be pre-set at create â€” they belong to
        //      operator-update or system-patch flows.
        //   3. amountReceivedByShop IS allowed at create but constrained to
        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
        //      non-zero value at create is money-state pre-pollution and is
        //      rejected; the Triple Zero invariant remains enforced at the
        //      paid/closed state transitions in `allow update` below.
        //   4. shopIsWritable(shopId) â€” Phase 5B r3 (Codex r2 #1).
        //      Honours the ADR-013 lifecycle freeze for anonymous callers
        //      too. Previously omitted on the (incorrect) premise that
        //      shopIsWritable's internal get() required the caller's
        //      shopId claim â€” it does not. Without this gate, an anonymous
        //      caller could create projects in a missing or deactivated
        //      shop, bypassing the documented write-freeze.
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && callerShopMatchesOrUnset(shopId)
                      && shopIsWritable(shopId)
                      && request.resource.data.customerUid == request.auth.uid
                      && request.resource.data.customerId == request.auth.uid
                      && request.resource.data.state == 'draft'
                      && (
                        !('amountReceivedByShop' in request.resource.data)
                        || request.resource.data.amountReceivedByShop == 0
                      )
                      && request.resource.data.keys().hasOnly([
                           'projectId', 'shopId', 'customerUid', 'customerId',
                           'state', 'totalAmount', 'amountReceivedByShop',
                           'lineItems', 'lineItemsCount',
                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
                           'occasion', 'customerDisplayName', 'customerPhone',
                           'createdAt', 'updatedAt'
                         ]);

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
                           //
                           //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
                           //     is the OTP-at-commit gate (Five Truths #2 â€”
                           //     "Anon â†’ Phone OTP at commit â†’ silent
                           //     forever"). Without it, an anonymous caller
                           //     who created a draft via the Phase 5B path
                           //     could immediately commit it via REST,
                           //     bypassing the OTP requirement that the Dart
                           //     applyCustomerCommitPatch enforces
                           //     client-side. The check is defensive against
                           //     REST clients that bypass Dart.
                           (request.resource.data.state == 'committed'
                            && isPhoneVerified()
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Skip 620 -First 320' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -File | Where-Object { $_.Name -match '"'\\.(dart|ts|js|rules)"'$'"' } | Select-String -Pattern 'createDraft|ProjectRepo' | Select-Object -First 100 | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 11856ms:
C:\Alok\Business Projects\Almira-Project\firestore.rules:431:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
C:\Alok\Business Projects\Almira-Project\firestore.rules:612:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
C:\Alok\Business Projects\Almira-Project\firestore.rules:635:                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:223:  /// Execute the Firestore commit transaction via ProjectRepo.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:236:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:242:      await projectRepo.applyCustomerCommitPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:255:        committed = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:267:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:149:      await _createDraftProject(updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:231:      await _createDraftProject(updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:243:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:248:    await projectRepo.applyCustomerCancelPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:261:  Future<void> _createDraftProject(List<LineItem> items) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:112:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:116:    final project = await projectRepo.getById(arg);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:187:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:193:      await projectRepo.applyCustomerCodPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:197:      final updated = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:203:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:228:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:234:      await projectRepo.applyCustomerBankTransferPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:238:      final updated = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:244:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:269:    final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:275:      await projectRepo.applyCustomerPaymentPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:281:      final paid = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:289:    } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:7:// (ProjectRepo on a fake Firestore) and verify the Phase 3 contract:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:25:  late ProjectRepo repo;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:30:    repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:731:                final projectRepo = ref.read(projectRepoProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await projectRepo.applyOperatorPatch(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:799:                final projectRepo = ref.read(projectRepoProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:800:                await projectRepo.applyOperatorMarkPaidPatch(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:868:                final projectRepo = ref.read(projectRepoProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:869:                await projectRepo.applyOperatorClosePatch(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:7:// (firestoreProvider, projectRepoProvider — both in lib_core) lets us
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:2:// firestoreProvider + projectRepoProvider — Phase 4 G3 dependency-injection.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:9:// `projectRepoProvider` constructs a ProjectRepo from `firestoreProvider`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:11:// `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ...)`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:34:/// Riverpod provider for a ProjectRepo wired to the active firestore +
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:40:final projectRepoProvider = Provider<ProjectRepo>((ref) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart:41:  return ProjectRepo(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:111:  /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\chat_thread_repo.dart:2:// ChatThreadRepo — same partition discipline as ProjectRepo.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:2:// ProjectRepo — the ONLY way to write to the /shops/{shopId}/projects/* path.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:51:class ProjectRepoException implements Exception {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:52:  const ProjectRepoException(this.code, this.message);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:56:  String toString() => 'ProjectRepoException($code): $message';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:64:class ProjectRepo {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:65:  ProjectRepo({
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:76:  static final Logger _log = Logger('ProjectRepo');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:139:      throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:155:      throw const ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:194:  /// Throws ProjectRepoException with codes:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:204:      throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:214:        throw const ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:223:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:231:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:249:  /// Throws ProjectRepoException with codes:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:261:        throw const ProjectRepoException('not-found', 'Project does not exist');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:266:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:275:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:306:        throw const ProjectRepoException('not-found', 'Project does not exist');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:310:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:332:        throw const ProjectRepoException('not-found', 'Project does not exist');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:336:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:364:        throw const ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:371:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:405:  /// Throws [ProjectRepoException] if the precondition fails.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:414:        throw const ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:422:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:432:        throw const ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:445:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:465:  /// Called only from customer_app via DraftController._createDraftProject.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:467:  Future<String> createDraft({
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:489:    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:496:  /// before writing. Throws [ProjectRepoException] if missing or non-draft.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:506:        throw const ProjectRepoException('not-found', 'Project does not exist');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:510:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:531:  /// before deleting. Throws [ProjectRepoException] if missing or non-draft.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:537:        throw const ProjectRepoException('not-found', 'Project does not exist');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:541:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:557:  /// Throws [ProjectRepoException] if the project is missing, state is
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:568:        throw const ProjectRepoException('not-found', 'Project does not exist');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:572:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:595:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:633:        throw const ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:640:        throw ProjectRepoException(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:5:// (ProjectRepo, CustomerRepo, etc.) this repo reads from the top-level
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:280:    // ProjectRepo partition enforcement — fake_cloud_firestore shape test
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:283:    group('ProjectRepo enforces partition at write time', () {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:285:      late ProjectRepo repo;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:289:        repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:2:// ProjectRepo tests â€” commit transaction + Triple Zero invariant (C3.4 AC #4).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:24:  late ProjectRepo repo;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:29:    repo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:128:      // field stays at whatever createDraft seeded (0). The Triple Zero
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:158:        throwsA(isA<ProjectRepoException>().having(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:177:        throwsA(isA<ProjectRepoException>()),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -Skip 450 -First 70" in C:\Alok\Business Projects\Almira-Project
 succeeded in 426ms:
      final map = patch.toFirestoreMap(totalAmount: totalAmount);
      map['committedAt'] = FieldValue.serverTimestamp();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer commit patch applied: projectId=$projectId');
  }

  // ---------------------------------------------------------------------------
  // Phase 2 new methods â€” all callsites that were previously direct writes.
  // ---------------------------------------------------------------------------

  /// Creates a new draft Project document.
  ///
  /// Called only from customer_app via DraftController._createDraftProject.
  /// Returns the generated projectId (also stored as a field in the document).
  Future<String> createDraft({
    required String customerUid,
    required List<LineItem> items,
  }) async {
    final projectId = _firestore.collection('_').doc().id;
    final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
    final data = <String, dynamic>{
      'projectId': projectId,
      'shopId': _shopIdProvider.shopId,
      'customerId': customerUid,
      'customerUid': customerUid,
      'state': 'draft',
      'totalAmount': totalAmount,
      'amountReceivedByShop': 0,
      'lineItemsCount': items.length,
      'lineItems': items.map((e) => e.toJson()).toList(),
      'unreadCountForCustomer': 0,
      'unreadCountForShopkeeper': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await _projectsCollection().doc(projectId).set(data);
    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
    return projectId;
  }

  /// Updates lineItems and totalAmount on a draft Project.
  ///
  /// Transaction-backed: verifies the document exists and state == 'draft'
  /// before writing. Throws [ProjectRepoException] if missing or non-draft.
  /// Does NOT write lineItemsCount (not in the customer update allowlist).
  Future<void> applyCustomerDraftLineItemPatch(
    String projectId,
    List<LineItem> items,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'draft') {
        throw ProjectRepoException(
          'invalid-state',
          'applyCustomerDraftLineItemPatch requires draft, got $currentState',
        );
      }
      final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
      txn.update(ref, <String, dynamic>{
        'lineItems': items.map((e) => e.toJson()).toList(),
        'totalAmount': totalAmount,
        'updatedAt': FieldValue.serverTimestamp(),
      });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\customer_app\\lib\\features\\project\\commit_controller.dart | Select-Object -First 330" in C:\Alok\Business Projects\Almira-Project
 succeeded in 397ms:
// =============================================================================
// CommitController â€” Riverpod controller managing the C3.4 commit flow.
//
// State machine: idle â†’ enteringPhone â†’ awaitingOtp â†’ committing â†’
//                committed | error
//
// Per C3.4:
//   AC #1: Prominent commit button when state is draft/negotiating
//   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
//   AC #3: Firestore transaction with Triple Zero invariant
//   AC #5: Post-commit confirmation â†’ payment CTA
//
// Per Standing Rule 11: uses ProjectCustomerCommitPatch (typed cross-
// partition exception, same pattern as ProjectCustomerCancelPatch).
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'package:customer_app/main.dart';

/// Stages of the commit flow.
enum CommitFlowStage {
  /// Ready to start â€” the commit button is visible.
  idle,

  /// Customer is entering their phone number for OTP.
  enteringPhone,

  /// OTP sent â€” waiting for the customer to enter the code.
  awaitingOtp,

  /// Phone verified (or OTP skipped), now writing the commit transaction.
  committing,

  /// Commit succeeded â€” show confirmation + payment CTA.
  committed,

  /// Something failed â€” the customer can retry.
  error,
}

/// Immutable state for the commit flow.
class CommitFlowState {
  const CommitFlowState({
    required this.stage,
    this.verificationId,
    this.phoneE164,
    this.errorMessage,
    this.committedProject,
  });

  /// Current stage of the flow.
  final CommitFlowStage stage;

  /// Held between requestPhoneVerification â†’ confirmPhoneVerification.
  final String? verificationId;

  /// Phone number the customer entered (E.164).
  final String? phoneE164;

  /// Human-readable error for the UI.
  final String? errorMessage;

  /// The committed Project snapshot (post-commit read).
  final Project? committedProject;

  CommitFlowState copyWith({
    CommitFlowStage? stage,
    String? verificationId,
    String? phoneE164,
    String? errorMessage,
    Project? committedProject,
  }) {
    return CommitFlowState(
      stage: stage ?? this.stage,
      verificationId: verificationId ?? this.verificationId,
      phoneE164: phoneE164 ?? this.phoneE164,
      errorMessage: errorMessage ?? this.errorMessage,
      committedProject: committedProject ?? this.committedProject,
    );
  }
}

/// Provider for the commit controller, scoped to a specific project.
final commitControllerProvider =
    AsyncNotifierProvider.family<CommitController, CommitFlowState, String>(
  CommitController.new,
);

class CommitController extends FamilyAsyncNotifier<CommitFlowState, String> {
  static final Logger _log = Logger('CommitController');

  Timer? _cooldownTimer;
  int _otpCooldownSeconds = 0;

  /// Remaining seconds before OTP can be re-sent. Zero means ready.
  int get otpCooldownSeconds => _otpCooldownSeconds;

  @override
  Future<CommitFlowState> build(String arg) async {
    ref.onDispose(() {
      _cooldownTimer?.cancel();
    });
    return const CommitFlowState(stage: CommitFlowStage.idle);
  }

  String get _projectId => arg;

  /// Start the commit flow. If the customer is anonymous and OTP is enabled,
  /// transitions to enteringPhone. Otherwise skips to committing.
  Future<void> startCommit() async {
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;

    if (user == null) {
      state = AsyncData(const CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'Not signed in',
      ));
      return;
    }

    // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
    // For Walking Skeleton, otpAtCommitEnabled defaults to true via
    // RuntimeFeatureFlags.safeDefaults (no KillSwitchListener wired yet).
    final needsOtp = user.isAnonymous;

    if (needsOtp) {
      state = AsyncData(const CommitFlowState(
        stage: CommitFlowStage.enteringPhone,
      ));
    } else {
      // Already phone-verified or OTP disabled â€” skip to commit.
      await _executeCommit(
        customerPhone: user.phoneNumber,
        customerDisplayName: user.displayName,
      );
    }
  }

  /// Customer entered their phone number. Send the OTP.
  Future<void> sendOtp(String phoneE164) async {
    if (_otpCooldownSeconds > 0) return;

    final authProvider = ref.read(authProviderInstanceProvider);

    try {
      final result = await authProvider.requestPhoneVerification(phoneE164);
      _startCooldown();
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.awaitingOtp,
        verificationId: result.verificationId,
        phoneE164: phoneE164,
      ));
    } on AuthException catch (e) {
      _log.warning('OTP send failed: $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: _mapAuthError(e),
        phoneE164: phoneE164,
      ));
    }
  }

  /// Customer entered the OTP code. Verify via PhoneUpgradeCoordinator,
  /// then execute the commit transaction.
  Future<void> verifyOtpAndCommit(String otpCode) async {
    final current = state.valueOrNull;
    if (current == null ||
        current.verificationId == null ||
        current.phoneE164 == null) {
      return;
    }

    state = AsyncData(current.copyWith(stage: CommitFlowStage.committing));

    final authProvider = ref.read(authProviderInstanceProvider);
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final customerRepo = CustomerRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    final coordinator = PhoneUpgradeCoordinator(
      authProvider: authProvider,
      customerRepo: customerRepo,
    );

    try {
      final result = await coordinator.upgradeAnonymousToPhone(
        verificationId: current.verificationId!,
        otpCode: otpCode,
        phoneE164: current.phoneE164!,
      );

      // Log analytics for the upgrade path.
      Observability.analytics.logEvent(
        name: AnalyticsEvents.authPhoneVerified,
        parameters: PhoneUpgradeAnalyticsParams.forResult(result),
      );

      // Now execute the commit transaction.
      await _executeCommit(
        customerPhone: current.phoneE164,
        customerDisplayName: result.user.displayName,
      );
    } on AuthException catch (e) {
      _log.warning('OTP verify failed: $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: _mapAuthError(e),
        verificationId: current.verificationId,
        phoneE164: current.phoneE164,
      ));
    }
  }

  /// Execute the Firestore commit transaction via ProjectRepo.
  Future<void> _executeCommit({
    String? customerPhone,
    String? customerDisplayName,
  }) async {
    final current = state.valueOrNull;
    state = AsyncData(CommitFlowState(
      stage: CommitFlowStage.committing,
      verificationId: current?.verificationId,
      phoneE164: current?.phoneE164 ?? customerPhone,
    ));

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final projectRepo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    try {
      await projectRepo.applyCustomerCommitPatch(
        _projectId,
        ProjectCustomerCommitPatch(
          customerPhone: customerPhone,
          customerDisplayName: customerDisplayName,
        ),
      );

      // Read the committed project for the confirmation screen.
      // If this read fails, the commit still succeeded â€” show confirmation
      // with whatever data we have.
      Project? committed;
      try {
        committed = await projectRepo.getById(_projectId);
      } on Exception catch (e) {
        _log.warning('post-commit read failed (commit succeeded): $e');
      }

      _log.info('project committed: $_projectId');

      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.committed,
        phoneE164: customerPhone,
        committedProject: committed,
      ));
    } on ProjectRepoException catch (e) {
      _log.warning('commit transaction failed: $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: e.message,
        phoneE164: customerPhone,
      ));
    } on Exception catch (e) {
      _log.warning('commit failed (network/unknown): $e');
      state = AsyncData(CommitFlowState(
        stage: CommitFlowStage.error,
        errorMessage: 'unknown',
        phoneE164: customerPhone,
      ));
    }
  }

  /// Reset to idle so the customer can retry.
  void retry() {
    state = const AsyncData(CommitFlowState(stage: CommitFlowStage.idle));
  }

  /// Start a 60-second cooldown preventing OTP re-sends.
  void _startCooldown() {
    _otpCooldownSeconds = 60;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _otpCooldownSeconds--;
      if (_otpCooldownSeconds <= 0) {
        timer.cancel();
        _otpCooldownSeconds = 0;
      }
      // Trigger state rebuild so the UI reflects the countdown.
      final current = state.valueOrNull;
      if (current != null) {
        state = AsyncData(current);
      }
    });
  }

  /// Map AuthException codes to user-facing error keys.
  /// The caller renders these via AppStrings.
  static String _mapAuthError(AuthException e) {
    return switch (e.code) {
      AuthErrorCode.invalidCode => 'otpInvalidCode',
      AuthErrorCode.codeExpired => 'otpCodeExpired',
      AuthErrorCode.invalidPhoneNumber => 'invalidPhoneNumber',
      AuthErrorCode.network => 'network',
      AuthErrorCode.quotaExhausted => 'quotaExhausted',
      _ => 'unknown',
    };
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -File | Where-Object { $_.Name -match '"'\\.(dart|ts|js)"'$'"' } | Select-String -Pattern 'class PhoneUpgradeCoordinator|upgradeAnonymousToPhone|shopId claim|custom claims|setCustomUserClaims|shopId' | Select-Object -First 200 | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 4478ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:8://   4. ShopId resolved from deep link / prefs / fallback (TenantResolver)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:10://      — shopId passed in so AuthProviderFirebase can tag per-shop SMS quota
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:55:      // Step 4 — ShopId resolution (WS1): deep link → prefs → flagship fallback.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:56:      // Moved before AuthProvider so the shopId can be passed into the auth
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:58:      final shopId = await TenantResolver.resolveShopId();
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:59:      _log.info('Resolved shopId=$shopId');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:65:        shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:72:      // resolved shopId so shop #2 incidents can be isolated in the dashboard.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:73:      await Observability.crashlytics.setCustomKey('shopId', shopId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:75:          .setUserProperty(name: 'shopId', value: shopId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:85:      // shopId + authProvider overridden.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:89:            shopIdProviderProvider.overrideWithValue(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:90:              ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:101:        final newShopId = TenantResolver.parseTenantSlug(uri);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:102:        if (newShopId != null && newShopId != shopId) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:103:          _log.info('shop re-bind requested: $newShopId (current=$shopId)');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\main.dart:104:          unawaited(TenantResolver.persistShopId(newShopId));
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\browse\shortlist_providers.dart:13:// All Firestore reads are scoped by shopId via lib_core repos.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\browse\shortlist_providers.dart:21:// Repo providers — scoped by shopId
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\browse\shortlist_providers.dart:27:    shopIdProvider: ref.read(shopIdProviderProvider),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\browse\shortlist_providers.dart:34:    shopIdProvider: ref.read(shopIdProviderProvider),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:93:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:109:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:125:        'shopId': shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:137:        shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:149:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:157:    _startMessageListener(firestore, shopId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:160:    final initialMessages = await _fetchMessages(firestore, shopId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:179:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:188:      shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:208:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:215:        'shopId': shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:274:      final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:282:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:341:            .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:349:          'shopId': shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:396:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:404:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:439:    String shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:443:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:464:    String shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:469:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\read_tracking_controller.dart:22:    required this.shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\read_tracking_controller.dart:26:  final String shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\read_tracking_controller.dart:43:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\read_tracking_controller.dart:66:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\read_tracking_controller.dart:69:    shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\voice_playback_controller.dart:59:  /// "shops/{shopId}/voice_notes/{noteId}.aac").
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:69:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:70:    debugPrint('[ONBOARDING] shopId=$shopId');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:90:      final shopDoc = await firestore.collection('shops').doc(shopId).get();
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:102:        shop = _fallbackShop(shopId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:106:      shop = _fallbackShop(shopId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:115:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:149:    _log.info('Onboarding complete — locale=$localeCode, shop=${shop.shopId}');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:186:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:190:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:212:  /// Uses ShopThemeTokens.fallbackForShopId so branding matches the active
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:214:  static Shop _fallbackShop(String shopId) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:215:    final tokens = ShopThemeTokens.fallbackForShopId(shopId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:217:      shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:36:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:41:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_list_screen.dart:32:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_list_screen.dart:39:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart:101:      final shopId = prefs.getString('current_shop_id');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart:103:      if (shopId != null && uid != null) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart:106:            .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:183:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:186:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:195:      final result = await coordinator.upgradeAnonymousToPhone(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:235:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:238:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:77:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:81:    debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:86:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:242:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:245:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:266:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:279:      'shopId': shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:295:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:308:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:313:        'shopId': shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:328:      shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:343:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:359:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:378:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:383:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:111:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:114:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:186:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:189:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:227:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:230:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:268:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:271:      shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\udhaar\customer_udhaar_screen.dart:25:    shopIdProvider: ref.read(shopIdProviderProvider),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:84:      // WS1.8: guard against unresolved shopId (empty string).
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:85:      // TenantResolver always returns a non-empty shopId (falls back to
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:86:      // flagshipShopId), so this only fires if the provider override was
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:88:      final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:89:      if (shopId.isEmpty && state.matchedLocation != '/unresolved-shop') {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:197:      // WS1.8: ShopId unresolved error screen — shown only if the
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:198:      // ProviderScope override was misconfigured (shopId == '').
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:199:      // In normal operation TenantResolver always supplies a non-empty shopId.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:336:    shopId: 'sunil-trading-company',
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:21:const _shopId = 'sunil-trading-company';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:32:      shopIdProvider: const ShopIdProvider(_shopId),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:35:        firestore.collection('shops').doc(_shopId).collection('projects');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:42:      'shopId': _shopId,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\auth-api-request.js:48:/** Maximum allowed number of characters in the custom claims payload. */
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\auth-api-request.js:1097:    setCustomUserClaims(uid, customUserClaims) {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\base-auth.d.ts:292:     *   passed, existing custom claims are deleted. Passing a custom claims payload
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\base-auth.d.ts:293:     *   larger than 1000 bytes will throw an error. Custom claims are added to the
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\base-auth.d.ts:300:    setCustomUserClaims(uid: string, customUserClaims: object | null): Promise<void>;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\base-auth.js:472:     *   passed, existing custom claims are deleted. Passing a custom claims payload
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\base-auth.js:473:     *   larger than 1000 bytes will throw an error. Custom claims are added to the
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\base-auth.js:480:    setCustomUserClaims(uid, customUserClaims) {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\base-auth.js:481:        return this.authRequestHandler.setCustomUserClaims(uid, customUserClaims)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\user-import-builder.d.ts:121:     * The user's custom claims object if available, typically used to define
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\user-record.d.ts:260:     * The user's custom claims object if available, typically used to define
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\firebase-admin\lib\auth\user-record.d.ts:262:     * This is set via {@link BaseAuth.setCustomUserClaims}
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:8://   - shops/{shopId}/theme/current
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:9://   - shops/{shopId}/voice_notes/{greetingVoiceNoteId}
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:10://   - shops/{shopId}/curatedShortlists (top 6 picks for catalog preview)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:23:  shopId: string;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:53:  shopId: 'sunil-trading-company',
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:127:  shopId: string,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:137:    return { ...FALLBACK_SHOP, shopId };
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:165:    .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:172:      `[fetch_shop_content] No theme at shops/${shopId}/theme/current — using fallback.`,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:174:    return { ...FALLBACK_SHOP, shopId };
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:185:        .file(`shops/${shopId}/voice_notes/${theme.greetingVoiceNoteId}.m4a`);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:193:        `[fetch_shop_content] Voice note unavailable for ${shopId}:`,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:205:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:219:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:238:      `[fetch_shop_content] Shortlist fetch failed for ${shopId}:`,
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\src\lib\fetch_shop_content.ts:246:    shopId: theme.shopId ?? shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\app.dart:16:/// Watches /shops/{shopId}/theme/current and maps to ShopThemeTokens.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\app.dart:19:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\app.dart:23:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:5://   - shopId is resolved from the Google operator's custom claim after
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:7://     we use the flagship shopId as the default.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:48:      // Post-S4.1 this should use the real shopId from the operator's Google
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:49:      // claim; for now the flagship shopId is the only valid value.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:51:          .setCustomKey('shopId', ShopIdProvider.flagshipShopId);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:53:        name: 'shopId',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:54:        value: ShopIdProvider.flagshipShopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:70:            // the real shopId comes from the operator's custom claim.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:71:            shopIdProviderProvider.overrideWithValue(
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:72:              const ShopIdProvider(ShopIdProvider.flagshipShopId),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\auth\auth_controller.dart:127:    final shopIdProvider = ref.read(shopIdProviderProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\auth\auth_controller.dart:131:      shopIdProvider: shopIdProvider,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:91:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:95:    _startMessageListener(firestore, shopId);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:98:    final messages = await _fetchMessages(firestore, shopId);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:112:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:124:      shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:142:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:149:        'shopId': shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:180:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:191:      shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:210:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:217:        'shopId': shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:248:    String shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:252:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:281:    String shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:286:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:206:          final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:218:              shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:225:              shopIdProvider: ShopIdProvider(shopId),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:229:              shopId: shopId,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:235:              audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:246:                .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:265:                .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\curation\curation_screen.dart:42:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\curation\curation_screen.dart:46:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\curation\curation_screen.dart:65:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\curation\curation_screen.dart:69:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\curation\curation_screen.dart:373:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\curation\curation_screen.dart:376:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:32:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:36:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:35:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:38:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:52:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:55:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:64:  final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:67:      .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:24:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:29:          .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:6:// AC #2: writes feedback doc to shops/{shopId}/feedback/{id}
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:79:    final shopId = ref.read(shopIdProviderProvider).shopId;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:84:        .doc(shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:254:  /// writes to Firestore `shops/{shopId}/operators/{uid}/today_tasks/{date}`.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:5:// On save: creates doc at shops/{shopId}/inventory/{skuId}.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:91:      final shopIdProvider = ref.read(shopIdProviderProvider);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:95:        shopIdProvider: shopIdProvider,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:101:          .doc(shopIdProvider.shopId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:108:        shopId: shopIdProvider.shopId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path packages apps -Recurse -File -Include *.dart,*.ts,*.js | Select-String -Pattern 'PhoneUpgradeCoordinator|upgradeAnonymousToPhone|requestPhoneVerification' | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "if (Get-Command rg -ErrorAction SilentlyContinue) { rg \"PhoneUpgradeCoordinator|upgradeAnonymousToPhone|requestPhoneVerification\" -n } else { Get-ChildItem -Path . -Recurse -File | Select-String -Pattern 'PhoneUpgradeCoordinator|upgradeAnonymousToPhone|requestPhoneVerification' | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" } }' in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:50:21.994309Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 363ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path packages\\lib_core\\lib\\src -Recurse -File | Select-Object FullName" in C:\Alok\Business Projects\Almira-Project
 succeeded in 460ms:

FullName                                                                                                               
--------                                                                                                               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firebase_client.dart                                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\firestore_provider.dart                             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\shop_id_provider.dart                               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_factory.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_msg91.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel_factory.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel_firestore.dart               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_factory.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_r2.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\voice_note_player.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\yugma_alert_dialog.dart                  
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\yugma_connectivity_banner.dart           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\yugma_empty_state.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\yugma_error_banner.dart                  
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\yugma_skeleton_card.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing_barrel...
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_face_frame....
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_do...
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\browse\browse_barrel.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\browse\curated_shortlist_card.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\browse\golden_hour_photo_view.dart       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\browse\shortlist_screen.dart             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\browse\sku_detail_card.dart              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\chat_barrel.dart                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\chat_bubble.dart                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\chat_screen.dart                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\chat\price_proposal_bubble.dart          
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flags.dart                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\remote_config_loader.dart             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\runtime_feature_flags.g.dart          
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\invoice\invoice_template.dart                       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\locale_resolver.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart                            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.dart                             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.freezed.dart                     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread.g.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.dart                       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\chat_thread_patch.freezed.dart               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\curated_shortlist.dart                       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\curated_shortlist.freezed.dart               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\curated_shortlist.g.dart                     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\customer.dart                                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\customer.freezed.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\customer.g.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\customer_memory.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\customer_memory.freezed.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\customer_memory.g.dart                       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.freezed.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.g.dart                       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.freezed.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\inventory_sku.g.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\line_item.dart                               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\line_item.freezed.dart                       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\line_item.g.dart                             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.dart                                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.freezed.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\message.g.dart                               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\operator.dart                                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\operator.freezed.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\operator.g.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart                                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart                               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart                                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.freezed.dart                            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.g.dart                                  
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\udhaar_ledger.dart                           
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\udhaar_ledger.freezed.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\udhaar_ledger.g.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\udhaar_ledger_patch.dart                     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\udhaar_ledger_patch.freezed.dart             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.dart                              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.freezed.dart                      
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\voice_note.g.dart                            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\observability\analytics_events.dart                 
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\observability\observability.dart                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\chat_thread_repo.dart                  
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\customer_memory_repo.dart              
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\customer_repo.dart                     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\inventory_sku_repo.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\operator_repo.dart                     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart                      
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart                         
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\voice_note_repo.dart                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\routing\yugma_page_transition.dart                  
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart             
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\read_budget_meter.dart                     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\session_bootstrap.dart                     
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\tenant_resolver.dart                       
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\upi_intent_builder.dart                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.freezed.dart                
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\shop_theme_tokens.g.dart                      
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\tokens.dart                                   
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\theme\yugma_theme_extension.dart                    
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\utils\firestore_helpers.dart                        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\utils\format_inr.dart                               
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\utils\retry_with_backoff.dart                       



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\services\\phone_upgrade_coordinator.dart" in C:\Alok\Business Projects\Almira-Project
 succeeded in 393ms:
// =============================================================================
// PhoneUpgradeCoordinator â€” orchestrates the anonymous â†’ phone upgrade flow.
//
// PRD I6.2 Walking Skeleton. SAD Â§4 Flow 1 (happy path) + SAD Â§4 Flow 4
// (credential-already-in-use collision merger).
//
// Architecture rationale: AuthProvider is a low-level adapter and must not
// depend on CustomerRepo or Cloud Function callers. This coordinator sits
// above both and is the single call site used by the Sprint 5 commit
// screen (C3.4). Keeping the orchestration here means the AuthProvider
// interface can be swapped (R8 mitigation) without touching the upgrade
// flow logic.
//
// Collision path (SAD Â§4 Flow 4):
//   1. anonymous user tries linkWithCredential with phone credential
//   2. Firebase returns credential-already-in-use (someone already
//      phone-verified that number with a different UID)
//   3. coordinator signs in to the existing UID via the credential
//   4. coordinator calls joinDecisionCircle (Cloud Function, SAD Â§7 Fn 6)
//      to migrate Decision Circle membership + Project drafts + chat
//      thread participation from sourceUid â†’ destUid
//   5. coordinator marks the orphaned anonymous Customer doc for cleanup
//   6. coordinator returns the final (destUid) AppUser
//
// For Sprint 2, the Cloud Function call site is stubbed â€” the real
// joinDecisionCircle Cloud Function ships in Sprint 5-6 per the Cloud
// Functions inventory. The stub is injectable so the integration test
// can pass a fake implementation.
// =============================================================================

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:logging/logging.dart';

import '../adapters/auth_provider.dart';
import '../feature_flags/feature_flags.dart';
import '../observability/analytics_events.dart';
import '../repositories/customer_repo.dart';

/// Stub interface for the `joinDecisionCircle` Cloud Function (SAD Â§7 Fn 6).
/// Real HTTPS-callable implementation lands in Sprint 5â€“6 with C3.4.
///
/// The coordinator calls this when a collision merger needs to move state
/// from the abandoned anonymous UID to the existing phone-verified UID.
abstract class StateMigrationCaller {
  /// Request that server-side state attached to [sourceUid] be reassigned
  /// to [destUid]. For Sprint 2 this is a no-op stub implementation; for
  /// Sprint 5+ this issues an HTTPS callable to `joinDecisionCircle` which
  /// atomically rewrites Decision Circle memberships, ChatThread
  /// participants, and Project drafts.
  ///
  /// Throws if the call fails. The coordinator does NOT swallow failures â€”
  /// a partial migration leaves the user in a worse state than the
  /// original collision, so the caller must surface the error to the UI.
  Future<void> migrateState({
    required String sourceUid,
    required String destUid,
  });
}

/// Sprint 2 no-op stub. Replaced by a real HttpsCallable-backed impl in
/// Sprint 5â€“6 when joinDecisionCircle deploys to dev.
class NoopStateMigrationCaller implements StateMigrationCaller {
  const NoopStateMigrationCaller();

  static final Logger _log = Logger('NoopStateMigrationCaller');

  @override
  Future<void> migrateState({
    required String sourceUid,
    required String destUid,
  }) async {
    _log.warning(
      'NoopStateMigrationCaller.migrateState called â€” no real migration '
      'performed. sourceUid=$sourceUid destUid=$destUid. This is expected '
      'during Sprint 2â€“4; replace with real HttpsCallable in Sprint 5+.',
    );
  }
}

/// C-6: Real HTTPS Callable implementation that calls the `joinDecisionCircle`
/// Cloud Function (SAD Â§7 Fn 6) to atomically migrate Decision Circle
/// memberships, ChatThread participants, and Project drafts from sourceUid
/// to destUid.
class HttpsCallableStateMigrationCaller implements StateMigrationCaller {
  HttpsCallableStateMigrationCaller({
    required String shopId,
    FirebaseFunctions? functions,
  })  : _shopId = shopId,
        _functions = functions ?? FirebaseFunctions.instance;

  final String _shopId;
  final FirebaseFunctions _functions;
  static final Logger _log = Logger('HttpsCallableStateMigrationCaller');

  @override
  Future<void> migrateState({
    required String sourceUid,
    required String destUid,
  }) async {
    _log.info(
      'Calling joinDecisionCircle: sourceUid=$sourceUid destUid=$destUid '
      'shopId=$_shopId',
    );

    final callable = _functions.httpsCallable('joinDecisionCircle');
    final result = await callable.call<Map<String, dynamic>>(<String, dynamic>{
      'sourceUid': sourceUid,
      'destUid': destUid,
      'shopId': _shopId,
    });

    _log.info(
      'joinDecisionCircle returned: ${result.data}',
    );
  }
}

/// C-6: Factory that selects NoopStateMigrationCaller or
/// HttpsCallableStateMigrationCaller based on feature flag.
///
/// Gate: `joinDecisionCircle_enabled` Remote Config flag. Returns Noop
/// when the flag is false (function not deployed), real caller when true.
class StateMigrationCallerFactory {
  StateMigrationCallerFactory._();

  static StateMigrationCaller create({
    required String shopId,
    required FirebaseRemoteConfig remoteConfig,
  }) {
    final enabled =
        remoteConfig.getBool(FeatureFlags.joinDecisionCircleEnabled);
    if (!enabled) {
      return const NoopStateMigrationCaller();
    }
    return HttpsCallableStateMigrationCaller(shopId: shopId);
  }
}

/// Result of a successful upgrade, surfacing which path was taken.
class PhoneUpgradeResult {
  const PhoneUpgradeResult({
    required this.user,
    required this.path,
    this.orphanedAnonymousUid,
  });

  /// The final signed-in user after the upgrade completes.
  final AppUser user;

  /// Which path the upgrade took â€” useful for analytics.
  final PhoneUpgradePath path;

  /// If [path] == [PhoneUpgradePath.collisionMerger], the UID of the
  /// anonymous session that was orphaned and marked for cleanup.
  final String? orphanedAnonymousUid;
}

enum PhoneUpgradePath {
  /// Clean linkWithCredential. Anonymous UID is preserved.
  /// SAD Â§4 Flow 1.
  happyPath,

  /// credential-already-in-use collision. Existing phone-verified UID
  /// signed into. Anonymous state migrated via Cloud Function. Orphan
  /// marked for cleanup. SAD Â§4 Flow 4.
  collisionMerger,
}

/// The coordinator itself.
class PhoneUpgradeCoordinator {
  PhoneUpgradeCoordinator({
    required AuthProvider authProvider,
    required CustomerRepo customerRepo,
    StateMigrationCaller? migrationCaller,
  })  : _authProvider = authProvider,
        _customerRepo = customerRepo,
        _migrationCaller = migrationCaller ?? const NoopStateMigrationCaller();

  final AuthProvider _authProvider;
  final CustomerRepo _customerRepo;
  final StateMigrationCaller _migrationCaller;
  static final Logger _log = Logger('PhoneUpgradeCoordinator');

  /// Upgrade the currently-signed-in anonymous user to phone-verified.
  ///
  /// Steps:
  ///   1. Confirm the phone OTP via AuthProvider. If the current session
  ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
  ///      internally so the UID is preserved (SAD Â§4 Flow 1).
  ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
  ///      to the Customer Firestore doc per PRD I6.2 AC #3.
  ///   3. On [AuthCollisionException]: run the merger logic per SAD Â§4
  ///      Flow 4. AuthProviderFirebase has already resolved the collision
  ///      by signing into the existing phone-verified UID via the
  ///      Firebase SDK's e.credential pattern â€” the coordinator just
  ///      needs to migrate state and mark cleanup.
  ///
  /// Returns a [PhoneUpgradeResult] with the final user and the path taken.
  ///
  /// Throws [AuthException] for unrecoverable errors (invalid code, expired
  /// code, network). The caller (Sprint 5 commit screen) must surface those
  /// to the UI.
  ///
  /// **Consistency caveat (Sprint 2.1 code review finding C3):** if
  /// `markPhoneVerified` fails after `confirmPhoneVerification` succeeds,
  /// the user is phone-verified in Firebase Auth but the Customer Firestore
  /// doc is stale. Sprint 2 accepts this gap â€” Firebase Auth IS the source
  /// of truth for the auth tier, and the Customer doc is a denormalized
  /// mirror. Ops-side repair logic in v1.5 (S4.x) can detect drift and
  /// backfill. For now the Sprint 5 commit screen will see the AuthException
  /// and surface "phone verified but profile not saved â€” please retry" to
  /// the user.
  /// TODO(v1.5): add compensating retry via Riverpod persistence queue.
  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
    required String verificationId,
    required String otpCode,
    required String phoneE164,
  }) async {
    final sourceUser = _authProvider.currentUser;
    if (sourceUser == null) {
      throw const AuthException(
        AuthErrorCode.unknown,
        'upgradeAnonymousToPhone called with no signed-in user',
      );
    }
    if (!sourceUser.isAnonymous) {
      _log.warning(
        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
        'â€” this indicates a UI flow bug. Proceeding anyway (link will fail or be no-op).',
      );
    }

    try {
      // Happy path: linkWithCredential preserves the UID (SAD Â§4 Flow 1).
      final linkedUser = await _authProvider.confirmPhoneVerification(
        verificationId,
        otpCode,
      );

      // PRD I6.2 AC #3: write the upgrade stamp to the Customer doc.
      await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);

      _log.info(
        'phone upgrade happy path: uid=${linkedUser.uid} phone=$phoneE164',
      );
      return PhoneUpgradeResult(
        user: linkedUser,
        path: PhoneUpgradePath.happyPath,
      );
    } on AuthCollisionException catch (collision) {
      // SAD Â§4 Flow 4 â€” collision merger. AuthProviderFirebase has
      // already recovered by signing into the destination UID via
      // e.credential + signInWithCredential. The exception carries the
      // resolved destination user + the original anonymous source UID.
      _log.info(
        'collision detected: source=${collision.sourceAnonymousUid} '
        'dest=${collision.destinationUser.uid} â€” running merger',
      );

      final sourceUid = collision.sourceAnonymousUid;
      final destUser = collision.destinationUser;

      // Step 1: migrate Decision Circle membership + Project drafts +
      // chat thread participation via the joinDecisionCircle Cloud
      // Function. For Sprint 2 this is a NoopStateMigrationCaller that
      // logs intent only; real migration lands in Sprint 5â€“6.
      //
      // If migration fails, we do NOT mark the source for cleanup â€”
      // leaving the source doc intact means a human operator can
      // inspect and repair. We also do NOT mark the dest phone-verified
      // because the migration is the precondition for the dest being
      // a valid target.
      await _migrationCaller.migrateState(
        sourceUid: sourceUid,
        destUid: destUser.uid,
      );

      // Step 2: write phone stamp to the destination customer doc. Per
      // review finding C4, this MUST succeed before we mark the source
      // for cleanup â€” otherwise a failed dest-write would orphan the
      // source with no cleanup recovery path.
      await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);

      // Step 3: mark the orphaned anonymous customer doc for cleanup.
      // Only reached if BOTH steps 1 and 2 succeeded â€” any earlier
      // failure surfaces to the caller before we touch the source doc.
      await _customerRepo.markForCleanup(sourceUid);

      _log.info(
        'phone upgrade collision merger complete: sourceUid=$sourceUid '
        'destUid=${destUser.uid} phone=$phoneE164',
      );

      return PhoneUpgradeResult(
        user: destUser,
        path: PhoneUpgradePath.collisionMerger,
        orphanedAnonymousUid: sourceUid,
      );
    }
  }
}

/// Analytics event name for the upgrade path taken â€” wired by the caller
/// (Sprint 5 commit screen) via `Observability.analytics.logEvent`.
///
/// Note: these are not in [AnalyticsEvents] because they're sub-events of
/// `auth_phone_verified` which IS in the canonical set. The caller fires
/// the canonical event + this as a parameter.
class PhoneUpgradeAnalyticsParams {
  PhoneUpgradeAnalyticsParams._();

  static const String paramPath = 'upgrade_path';
  static const String valueHappyPath = 'happy';
  static const String valueCollisionMerger = 'collision';

  /// Convenience: build the params map for a given [PhoneUpgradeResult].
  static Map<String, Object> forResult(PhoneUpgradeResult result) {
    return <String, Object>{
      paramPath: switch (result.path) {
        PhoneUpgradePath.happyPath => valueHappyPath,
        PhoneUpgradePath.collisionMerger => valueCollisionMerger,
      },
      if (result.orphanedAnonymousUid != null)
        'orphaned_uid': result.orphanedAnonymousUid!,
    };
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\adapters\\auth_provider.dart; Write-Host '---'; Get-Content -Path packages\\lib_core\\lib\\src\\adapters\\auth_provider_firebase.dart | Select-Object -First 260" in C:\Alok\Business Projects\Almira-Project
 succeeded in 449ms:
// =============================================================================
// AuthProvider â€” The first of the Three Adapters (R8 mitigation per ADR-002).
//
// Wraps Firebase Auth (default) so the customer app and shopkeeper app can
// authenticate against any provider tomorrow without rewriting screens.
//
// See SAD Â§4 for the four flows that consume this interface.
// See PRD I6.1 for the acceptance criteria this implementation satisfies.
// =============================================================================

import 'package:meta/meta.dart';

/// Tier of authentication a user currently holds.
///
/// Drives screen routing decisions throughout both apps. The PRD's "Auth tier"
/// field on every story maps directly to one of these.
enum AuthTier {
  /// No Firebase user yet â€” pre-launch state. Should be transient.
  signedOut,

  /// Tier 0 â€” anonymous browse session. Always available.
  /// Maps to PRD `anonymous` auth-tier value.
  anonymous,

  /// Tier 1 â€” phone-verified. Required at the commit moment per C3.4.
  /// Maps to PRD `phoneVerified`.
  phoneVerified,

  /// Tier 2 â€” Google sign-in. Shopkeeper ops app only (S4.1).
  /// Maps to PRD `googleOperator`.
  googleOperator,
}

/// The authenticated user as seen by the lib_core layer.
///
/// Deliberately framework-neutral â€” does not expose `firebase_auth`'s
/// `User` class directly so that swapping the underlying provider
/// (MSG91, email, UPI-only) does not require touching call sites.
@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.tier,
    required this.isAnonymous,
    required this.isPhoneVerified,
    this.phoneNumber,
    this.email,
    this.displayName,
    this.phoneVerifiedAt,
  });

  /// Stable Firebase UID. Survives the anonymous â†’ phone-verified upgrade
  /// per SAD Â§4 Flow 1 (linkWithCredential preserves the UID).
  final String uid;

  /// Current tier. Use this for routing decisions.
  final AuthTier tier;

  /// E.164 phone number, present once tier == phoneVerified.
  final String? phoneNumber;

  /// Set only for googleOperator tier.
  final String? email;

  /// Set only for googleOperator tier.
  final String? displayName;

  /// True iff the underlying Firebase user is anonymous.
  /// Note: an upgraded user has isAnonymous == false AND isPhoneVerified == true.
  final bool isAnonymous;

  /// True once a phone OTP has been confirmed.
  final bool isPhoneVerified;

  /// Server timestamp recorded when the upgrade succeeded.
  final DateTime? phoneVerifiedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          tier == other.tier &&
          phoneNumber == other.phoneNumber &&
          email == other.email &&
          isAnonymous == other.isAnonymous &&
          isPhoneVerified == other.isPhoneVerified;

  @override
  int get hashCode => Object.hash(
        uid,
        tier,
        phoneNumber,
        email,
        isAnonymous,
        isPhoneVerified,
      );

  @override
  String toString() =>
      'AppUser(uid: $uid, tier: $tier, phone: $phoneNumber, anon: $isAnonymous)';
}

/// Result of a phone verification request â€” opaque handle the caller must
/// pass back to [AuthProvider.confirmPhoneVerification] together with the
/// SMS code the user typed in.
@immutable
class PhoneVerificationResult {
  const PhoneVerificationResult({
    required this.verificationId,
    required this.codeExpiry,
    this.resendToken,
  });

  /// Opaque verification ID returned by the underlying provider.
  final String verificationId;

  /// How long the user has before this code is rejected.
  final Duration codeExpiry;

  /// Optional resend token (Firebase Phone Auth supports this).
  final int? resendToken;
}

/// All errors thrown by AuthProvider implementations are normalized to one
/// of these codes so screens can route on a stable enum instead of catching
/// provider-specific exceptions.
enum AuthErrorCode {
  /// User cancelled the flow (closed the OTP dialog, dismissed Google picker).
  cancelled,

  /// Code typed by the user did not match.
  invalidCode,

  /// Code expired before user typed it.
  codeExpired,

  /// Phone number was malformed (failed E.164 check).
  invalidPhoneNumber,

  /// Phone-auth daily quota exhausted (Firebase 10k/mo or MSG91 budget cap).
  quotaExhausted,

  /// Network unavailable.
  network,

  /// Account-already-in-use during anonymous â†’ phone upgrade
  /// (per SAD Â§4 Flow 4 â€” caller must run the merger logic).
  credentialAlreadyInUse,

  /// Provider is already linked to the current user â€” e.g., a phone-verified
  /// user calling `confirmPhoneVerification` again, or any duplicate linking
  /// attempt. Distinct from [credentialAlreadyInUse] which signals a
  /// collision with a DIFFERENT user. Distinguishing these two prevents
  /// the coordinator from incorrectly running merger logic when the
  /// situation is actually a benign duplicate-link (per Sprint 2.1 code
  /// review finding C12). UI should surface a "you're already signed in"
  /// message, not run the collision merger.
  providerAlreadyLinked,

  /// Underlying provider rejected the request for a reason we don't model.
  unknown,
}

/// Normalized exception thrown by AuthProvider implementations.
class AuthException implements Exception {
  const AuthException(this.code, this.message, [this.cause]);

  final AuthErrorCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'AuthException($code): $message';
}

/// Specialization of [AuthException] thrown by
/// [AuthProvider.confirmPhoneVerification] when the underlying Firebase
/// call fails with `credential-already-in-use` AND the provider has
/// successfully recovered the collision by signing into the existing
/// phone-verified UID using the same already-validated credential.
///
/// The [destinationUser] is the AppUser corresponding to the EXISTING
/// phone-verified account. Callers (PhoneUpgradeCoordinator) should:
///   1. Catch this exception specifically (before catching generic
///      AuthException)
///   2. Use [destinationUser] as the post-upgrade user
///   3. Run any state migration (Decision Circle / Project draft / chat
///      history) from the original anonymous UID to the destinationUser.uid
///   4. Mark the orphaned anonymous Customer document for cleanup
///
/// **Why an exception instead of a return value:** the collision path is
/// a real error condition at the Firebase SDK level â€” the original
/// `linkWithCredential` call DID fail. The coordinator needs to know both
/// that a collision happened AND what the resolved destination user is.
/// Returning a non-null result from `confirmPhoneVerification` would hide
/// the collision signal from the happy-path callers. Throwing with the
/// destination user attached preserves the "success" semantic for the
/// coordinator while surfacing the collision signal in the type system.
///
/// **Fixes Sprint 2.1 code review finding C1 + C2:** the original
/// implementation re-called `confirmPhoneVerification` on collision,
/// which broke because Firebase consumes the verification code on first
/// use. The correct Firebase pattern is to extract `e.credential` from
/// the failed-link exception and call `signInWithCredential` with it â€”
/// which is exactly what [AuthProviderFirebase] now does internally.
class AuthCollisionException extends AuthException {
  AuthCollisionException({
    required this.destinationUser,
    required this.sourceAnonymousUid,
    String? message,
  }) : super(
          AuthErrorCode.credentialAlreadyInUse,
          message ?? 'credential-already-in-use: collision recovered',
        );

  /// The existing phone-verified AppUser the provider signed into as
  /// recovery. This is the user the upgrade flow should treat as the
  /// surviving identity.
  final AppUser destinationUser;

  /// The UID of the anonymous session that was active BEFORE the
  /// collision. The coordinator must migrate any state attached to this
  /// UID to [destinationUser].uid and then mark the source Customer doc
  /// for cleanup.
  final String sourceAnonymousUid;

  @override
  String toString() =>
      'AuthCollisionException(source=$sourceAnonymousUid, dest=${destinationUser.uid})';
}

/// The adapter interface itself.
///
/// Every implementation MUST honor these contracts:
///
///   1. [authStateChanges] is a broadcast stream that fires whenever the
///      tier changes â€” sign-in, sign-out, upgrade.
///   2. [signInAnonymous] is idempotent â€” calling it on an already-anonymous
///      session returns the existing user.
///   3. [requestPhoneVerification] never blocks longer than 30s without
///      throwing AuthException(AuthErrorCode.network).
///   4. [confirmPhoneVerification] preserves the existing UID via
///      linkWithCredential when called on an anonymous session.
///   5. [signOut] clears any locally-cached refresh token so the next launch
///      starts fresh.
abstract class AuthProvider {
  /// Currently authenticated user (anonymous, phone-verified, or Google).
  Stream<AppUser?> get authStateChanges;

  /// Synchronous accessor for the current user. Use [authStateChanges] for
  /// reactive updates.
  AppUser? get currentUser;

  /// Tier 0: anonymous browse session. Always available.
  /// Idempotent â€” returns the existing anonymous user if one is already signed in.
  Future<AppUser> signInAnonymous();

  /// Tier 1, step 1 of 2: send the OTP code to the user's phone.
  ///
  /// Returns a [PhoneVerificationResult] the caller must hold and pass back
  /// to [confirmPhoneVerification] together with the code the user types.
  ///
  /// May throw [AuthException] with codes:
  ///   - [AuthErrorCode.invalidPhoneNumber]
  ///   - [AuthErrorCode.quotaExhausted]
  ///   - [AuthErrorCode.network]
  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164);

  /// Tier 1, step 2 of 2: confirm the OTP code and upgrade the current
  /// session to phone-verified.
  ///
  /// If the current session is anonymous, this call MUST preserve the UID
  /// via `linkWithCredential` so the customer's draft Project, Decision
  /// Circle membership, and chat history survive the upgrade (SAD Â§4 Flow 1).
  ///
  /// May throw [AuthException] with codes:
  ///   - [AuthErrorCode.invalidCode]
  ///   - [AuthErrorCode.codeExpired]
  ///   - [AuthErrorCode.credentialAlreadyInUse] â€” caller MUST run the merger
  ///     logic per SAD Â§4 Flow 4.
  Future<AppUser> confirmPhoneVerification(String verificationId, String code);

  /// Tier 2: Google Sign-In for the shopkeeper ops app (S4.1).
  Future<AppUser> signInWithGoogle();

  /// Sign out and clear locally-cached refresh token.
  Future<void> signOut();

  /// Returns the current user's ID token claims, force-refreshing when
  /// [forceRefresh] is true. Returns an empty map when no user is signed in.
  /// Ops app uses this to read the `role` custom claim set by the backend
  /// (matches what Firestore security rules see on `request.auth.token.role`).
  Future<Map<String, dynamic>> getTokenClaims({bool forceRefresh = false});
}
---
// =============================================================================
// AuthProviderFirebase â€” the default implementation of AuthProvider.
//
// Wraps `firebase_auth` and `google_sign_in`. Anonymous + Phone + Google are
// all routed through Firebase. The 10k/mo Blaze SMS quota is the cost ceiling
// (per SAD Â§10).
//
// PRD I6.1 AC #2: this class.
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logging/logging.dart';

import 'auth_provider.dart';

/// Firebase-backed [AuthProvider]. Production default.
class AuthProviderFirebase implements AuthProvider {
  /// [auth] and [googleSignIn] are injectable for testability â€” production
  /// callers should pass `fb.FirebaseAuth.instance` and a default `GoogleSignIn`.
  ///
  /// [shopId]: when provided, a successful [confirmPhoneVerification] writes a
  /// fire-and-forget increment to `system/phone_auth_quota/shops/{shopId}` so
  /// the per-shop quota monitor (WS6.2) can apply graduated responses per-shop
  /// rather than globally. Omit in tests that don't need Firestore.
  AuthProviderFirebase({
    required fb.FirebaseAuth auth,
    GoogleSignIn? googleSignIn,
    String? shopId,
    FirebaseFirestore? firestore,
  })  : _auth = auth,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _shopId = shopId,
        _firestore =
            firestore ?? (shopId != null ? FirebaseFirestore.instance : null);

  final fb.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final String? _shopId;
  final FirebaseFirestore? _firestore;
  static final Logger _log = Logger('AuthProviderFirebase');

  @override
  Stream<AppUser?> get authStateChanges =>
      _auth.authStateChanges().map(_toAppUser);

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  // ---------------------------------------------------------------------------
  // Tier 0 â€” Anonymous
  // ---------------------------------------------------------------------------

  @override
  Future<AppUser> signInAnonymous() async {
    // Idempotent â€” if already signed in (anonymous OR upgraded), return current.
    final existing = _auth.currentUser;
    if (existing != null) {
      return _toAppUser(existing)!;
    }

    try {
      final cred = await _auth.signInAnonymously();
      final user = cred.user;
      if (user == null) {
        throw const AuthException(
          AuthErrorCode.unknown,
          'Anonymous sign-in returned null user',
        );
      }
      _log.info('Anonymous sign-in successful: ${user.uid}');
      return _toAppUser(user)!;
    } on fb.FirebaseAuthException catch (e) {
      throw _normalize(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Tier 1 â€” Phone OTP (with anonymous â†’ phone upgrade preserving UID)
  // ---------------------------------------------------------------------------

  @override
  Future<PhoneVerificationResult> requestPhoneVerification(
    String phoneE164,
  ) async {
    if (!_isE164(phoneE164)) {
      throw AuthException(
        AuthErrorCode.invalidPhoneNumber,
        'Phone number "$phoneE164" is not in E.164 format',
      );
    }

    final completer = Completer<PhoneVerificationResult>();

    // Explicit completion flag â€” the Completer.isCompleted check alone is
    // insufficient under race conditions where two callbacks fire in the
    // same microtask (observed on slow tier-3 Android during network flap).
    // Sprint 2.1 code review finding C7: without this flag,
    // `verificationFailed` and `codeSent` firing simultaneously could both
    // pass the `isCompleted` check and throw "Future already completed".
    // The flag closes the race because Dart is single-threaded within a
    // single isolate â€” once any callback sets it, no other callback can
    // enter the critical section on the same event-loop turn.
    var completed = false;

    void safeComplete(PhoneVerificationResult result) {
      if (completed) return;
      completed = true;
      completer.complete(result);
    }

    void safeCompleteError(Object error) {
      if (completed) return;
      completed = true;
      completer.completeError(error);
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneE164,
        timeout: const Duration(seconds: 60),

        // Android instant-verification path. We treat this as a normal code
        // delivery so the upper layer flow is consistent with iOS.
        verificationCompleted: (fb.PhoneAuthCredential credential) {
          // Intentional no-op: we want the user to type the code so the funnel
          // event is recorded the same way on every platform. Instant-verify
          // does happen on the device but we ignore it.
        },

        verificationFailed: (fb.FirebaseAuthException e) {
          safeCompleteError(_normalize(e));
        },

        codeSent: (String verificationId, int? resendToken) {
          safeComplete(
            PhoneVerificationResult(
              verificationId: verificationId,
              codeExpiry: const Duration(seconds: 60),
              resendToken: resendToken,
            ),
          );
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          // Auto-retrieval timed out â€” that's fine, the user types it manually.
        },
      );
    } on fb.FirebaseAuthException catch (e) {
      safeCompleteError(_normalize(e));
    }

    return completer.future;
  }

  @override
  Future<AppUser> confirmPhoneVerification(
    String verificationId,
    String code,
  ) async {
    final credential = fb.PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );

    final existing = _auth.currentUser;
    final sourceAnonymousUid =
        (existing != null && existing.isAnonymous) ? existing.uid : null;

    // ---- Anonymous â†’ Phone upgrade (SAD Â§4 Flow 1) ----
    if (sourceAnonymousUid != null) {
      try {
        final linkResult = await existing!.linkWithCredential(credential);
        final user = linkResult.user;
        if (user == null) {
          throw const AuthException(
            AuthErrorCode.unknown,
            'linkWithCredential returned null user',
          );
        }
        _log.info('Anonymous â†’ Phone upgrade successful: ${user.uid}');
        _incrementPerShopSmsCounter();
        return _toAppUser(user)!;
      } on fb.FirebaseAuthException catch (e) {
        // ---- Collision recovery (SAD Â§4 Flow 4) ----
        //
        // Fixed in response to Sprint 2.1 code review findings C1 + C2.
        // Original implementation threw and let the coordinator re-call
        // confirmPhoneVerification, but Firebase consumes the verification
        // code on first use â€” a second call would fail with
        // invalid-verification-code. The correct pattern is to extract
        // e.credential (the already-validated PhoneAuthCredential) and
        // call signInWithCredential with it, which signs into the
        // existing phone-verified UID without consuming a new OTP.
        if (e.code == 'credential-already-in-use' ||
            e.code == 'account-exists-with-different-credential') {
          final recovered = e.credential;
          if (recovered == null) {
            // Firebase didn't give us a recoverable credential â€” this
            // shouldn't happen for phone auth but we handle it defensively.
            _log.severe(
              'credential-already-in-use with null e.credential â€” '
              'cannot recover. UID=${sourceAnonymousUid}',
            );
            throw _normalize(e);
          }
          try {
            final signInResult = await _auth.signInWithCredential(recovered);
            final destUser = signInResult.user;
            if (destUser == null) {
              throw const AuthException(
                AuthErrorCode.unknown,
                'collision recovery signInWithCredential returned null user',
              );
            }
            _log.info(
              'collision recovery: source=$sourceAnonymousUid '
              'dest=${destUser.uid}',
            );
            // Throw the specialized collision exception so the coordinator
            // can detect this path and run migration + cleanup.
            throw AuthCollisionException(
              destinationUser: _toAppUser(destUser)!,
              sourceAnonymousUid: sourceAnonymousUid,
            );
          } on fb.FirebaseAuthException catch (recoveryError) {
            _log.severe(
              'collision recovery signInWithCredential failed: '
              '${recoveryError.code} â€” ${recoveryError.message}',
            );
            throw _normalize(recoveryError);
          }
        }
        // Other errors â€” normalize and rethrow.
        throw _normalize(e);
      }
    }

    // ---- Plain phone sign-in (no anonymous session) ----
    try {
      final cred = await _auth.signInWithCredential(credential);
      final user = cred.user;
      if (user == null) {
        throw const AuthException(
          AuthErrorCode.unknown,
          'signInWithCredential returned null user',
        );
      }
      _log.info('Phone sign-in successful: ${user.uid}');
      _incrementPerShopSmsCounter();
      return _toAppUser(user)!;
    } on fb.FirebaseAuthException catch (e) {
      throw _normalize(e);
    }
  }

  // ---------------------------------------------------------------------------

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\adapters\\auth_provider_firebase.dart | Select-Object -Skip 260 -First 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:
  // Tier 2 â€” Google Sign-In (shopkeeper ops only)
  // ---------------------------------------------------------------------------

  @override
  Future<AppUser> signInWithGoogle() async {
    // Step 1 â€” Google picker. Errors from google_sign_in are NOT
    // FirebaseAuthException; they are platform exceptions that must be
    // caught separately per Sprint 2.1 code review finding C6.
    final GoogleSignInAccount? googleUser;
    try {
      googleUser = await _googleSignIn.signIn();
    } on Object catch (e, st) {
      _log.severe('GoogleSignIn.signIn() failed: $e\n$st');
      throw AuthException(
        AuthErrorCode.unknown,
        'Google sign-in picker failed: $e',
        e,
      );
    }

    if (googleUser == null) {
      // User dismissed the picker.
      throw const AuthException(
        AuthErrorCode.cancelled,
        'Google sign-in cancelled by user',
      );
    }

    // Step 2 â€” Fetch the Google auth tokens. Can also throw
    // google_sign_in platform errors if the Google account is in a
    // weird state (revoked refresh token, network flap).
    final GoogleSignInAuthentication googleAuth;
    try {
      googleAuth = await googleUser.authentication;
    } on Object catch (e, st) {
      _log.severe('GoogleSignInAccount.authentication failed: $e\n$st');
      throw AuthException(
        AuthErrorCode.unknown,
        'Google auth token fetch failed: $e',
        e,
      );
    }

    // Step 3 â€” Exchange for Firebase credential + sign in. This is the
    // only step that legitimately throws FirebaseAuthException.
    final credential = fb.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    try {
      final cred = await _auth.signInWithCredential(credential);
      final user = cred.user;
      if (user == null) {
        throw const AuthException(
          AuthErrorCode.unknown,
          'Google signInWithCredential returned null user',
        );
      }
      _log.info('Google sign-in successful: ${user.uid} (${user.email})');
      return _toAppUser(user)!;
    } on fb.FirebaseAuthException catch (e) {
      throw _normalize(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Sign out
  // ---------------------------------------------------------------------------

  @override
  Future<void> signOut() async {
    try {
      // Sign out of Google first (no-op if not signed in via Google).
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }
      await _auth.signOut();
      _log.info('Signed out');
    } on fb.FirebaseAuthException catch (e) {
      throw _normalize(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Token claims
  // ---------------------------------------------------------------------------

  @override
  Future<Map<String, dynamic>> getTokenClaims({
    bool forceRefresh = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return {};
    final result = await user.getIdTokenResult(forceRefresh);
    return result.claims ?? {};
  }

  // ---------------------------------------------------------------------------
  // Per-shop SMS quota counter (WS6.2)
  // ---------------------------------------------------------------------------

  /// Fire-and-forget increment of `system/phone_auth_quota/shops/{shopId}`
  /// field `smsCount_{YYYY-MM}`. Called after every successful OTP verification.
  /// Errors are logged but never rethrow â€” the auth flow must not fail due to
  /// an observability write.
  void _incrementPerShopSmsCounter() {
    final db = _firestore;
    final shopId = _shopId;
    if (db == null || shopId == null || shopId.isEmpty) return;

    final now = DateTime.now().toUtc();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    db
        .collection('system')
        .doc('phone_auth_quota')
        .collection('shops')
        .doc(shopId)
        .set(
      {
        'smsCount_$monthKey': FieldValue.increment(1),
        'shopId': shopId,
        'lastUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    ).then((_) {
      _log.fine('Per-shop SMS counter incremented: $shopId/$monthKey');
    }).catchError((Object err) {
      _log.warning(
        'Failed to increment per-shop SMS counter for $shopId: $err',
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  // India-primary pattern: +91 followed by a 10-digit mobile starting with
  // 6/7/8/9 (India's mobile number block per TRAI numbering plan). This is
  // the v1 target market â€” Sunil Trading Company is in Ayodhya and every
  // expected customer has an Indian phone number.
  static final RegExp _indiaMobilePattern = RegExp(r'^\+91[6-9]\d{9}$');

  // Permissive fallback for E.164 globally. Accepts 7-15 total digits after
  // the + per the E.164 standard. Used only if `_indiaMobilePattern` rejects
  // the input AND the caller passes an explicit non-IN phone number in a
  // future multi-country v1.5+ scenario. For Sprint 2 the India pattern
  // is what matters.
  static final RegExp _e164FallbackPattern = RegExp(r'^\+[1-9]\d{6,14}$');

  /// Validate an E.164 phone number. Indian numbers (+91) are validated
  /// strictly against the TRAI mobile block (10 digits starting with
  /// 6/7/8/9). Other countries fall back to the general E.164 shape.
  /// Tightened per Sprint 2.1 code review finding C5 (was permissive E.164
  /// only, which accepted malformed Indian numbers like `+919`).
  static bool _isE164(String phone) {
    if (phone.startsWith('+91')) {
      return _indiaMobilePattern.hasMatch(phone);
    }
    return _e164FallbackPattern.hasMatch(phone);
  }

  AppUser? _toAppUser(fb.User? user) {
    if (user == null) return null;

    final tier = _resolveTier(user);
    return AppUser(
      uid: user.uid,
      tier: tier,
      isAnonymous: user.isAnonymous,
      isPhoneVerified: user.phoneNumber != null && user.phoneNumber!.isNotEmpty,
      phoneNumber: user.phoneNumber,
      email: user.email,
      displayName: user.displayName,
      phoneVerifiedAt: user.metadata.lastSignInTime,
    );
  }

  AuthTier _resolveTier(fb.User user) {
    if (user.providerData
        .any((p) => p.providerId == fb.GoogleAuthProvider.PROVIDER_ID)) {
      return AuthTier.googleOperator;
    }
    if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
      return AuthTier.phoneVerified;
    }
    if (user.isAnonymous) {
      return AuthTier.anonymous;
    }
    return AuthTier.signedOut;
  }

  AuthException _normalize(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-verification-code':
        return AuthException(AuthErrorCode.invalidCode, e.message ?? '', e);
      case 'session-expired':
      case 'expired-action-code':
        return AuthException(AuthErrorCode.codeExpired, e.message ?? '', e);
      case 'invalid-phone-number':
        return AuthException(
            AuthErrorCode.invalidPhoneNumber, e.message ?? '', e);
      case 'quota-exceeded':
      case 'too-many-requests':
        return AuthException(AuthErrorCode.quotaExhausted, e.message ?? '', e);
      case 'network-request-failed':
        return AuthException(AuthErrorCode.network, e.message ?? '', e);
      case 'credential-already-in-use':
      case 'account-exists-with-different-credential':
        return AuthException(
            AuthErrorCode.credentialAlreadyInUse, e.message ?? '', e);
      // Sprint 2.1 code review finding C12: distinguish benign duplicate
      // linking (same user already has this provider) from the real
      // collision merger path (different user has this credential).
      case 'provider-already-linked':
        return AuthException(
            AuthErrorCode.providerAlreadyLinked, e.message ?? '', e);
      default:

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\customer_app\\lib\\features\\chat\\chat_controller.dart | Select-Object -First 540" in C:\Alok\Business Projects\Almira-Project
 succeeded in 454ms:
// =============================================================================
// ChatController â€” Riverpod controller for the customer-side chat.
//
// Responsibilities:
//   1. Ensure ChatThread document exists for the project (create if missing)
//   2. Listen to real-time Firestore message stream (P2.4 AC #8)
//   3. Send text messages with optimistic UI (P2.5 AC #2, #3)
//   4. Paginate older messages â€” limit(20), infinite scroll (P2.4 AC #4)
//
// Per Standing Rule 11:
//   - ChatThread writes via ChatThreadParticipantPatch ONLY
//   - Message documents are written directly (immutable after create per SAD Â§6)
//
// Per P2.5 AC #4:
//   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
//   - These are system-owned fields â€” in v1 the Cloud Function handles them.
//     The controller writes the Message only; the Cloud Function triggers
//     on new messages to update the Project and ChatThread system fields.
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

/// State for the chat screen.
class ChatState {
  const ChatState({
    required this.messages,
    required this.pendingMessageIds,
    required this.thread,
    this.isLoadingOlder = false,
    this.hasOlderMessages = true,
  });

  /// All messages currently visible, ordered oldest-to-newest.
  final List<Message> messages;

  /// Message IDs that are pending Firestore confirmation (optimistic UI).
  final Set<String> pendingMessageIds;

  /// The ChatThread document, or null if not yet created.
  final ChatThread? thread;

  /// True while fetching older messages for pagination.
  final bool isLoadingOlder;

  /// False once we've loaded all messages (no more pagination).
  final bool hasOlderMessages;

  ChatState copyWith({
    List<Message>? messages,
    Set<String>? pendingMessageIds,
    ChatThread? thread,
    bool? isLoadingOlder,
    bool? hasOlderMessages,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
      thread: thread ?? this.thread,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
    );
  }
}

/// Family provider â€” one controller per projectId.
final chatControllerProvider =
    AsyncNotifierProvider.autoDispose.family<ChatController, ChatState, String>(
  ChatController.new,
);

class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
  static final Logger _log = Logger('ChatController');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;

  /// CR #2: lock to prevent double-tap on Accept button.
  bool _acceptingProposal = false;

  String get _projectId => arg;

  @override
  Future<ChatState> build(String arg) async {
    ref.onDispose(() {
      _messagesSub?.cancel();
    });

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;

    if (user == null) {
      return const ChatState(
        messages: [],
        pendingMessageIds: {},
        thread: null,
      );
    }

    // Ensure ChatThread exists (create if missing).
    final threadRef = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId);

    final threadSnap = await threadRef.get();
    ChatThread? thread;

    if (threadSnap.exists) {
      thread = ChatThread.fromJson(<String, dynamic>{
        ...threadSnap.data()!,
        'threadId': _projectId,
      });
    } else {
      // Create the chat thread document.
      final threadData = <String, dynamic>{
        'threadId': _projectId,
        'shopId': shopId,
        'projectId': _projectId,
        'customerUid': user.uid,
        'customerDisplayName': user.displayName ?? '',
        'participantUids': [user.uid],
        'createdAt': FieldValue.serverTimestamp(),
        'unreadCountForCustomer': 0,
        'unreadCountForShopkeeper': 0,
      };
      await threadRef.set(threadData);
      thread = ChatThread(
        threadId: _projectId,
        shopId: shopId,
        projectId: _projectId,
        customerUid: user.uid,
        customerDisplayName: user.displayName ?? '',
        participantUids: [user.uid],
        createdAt: DateTime.now(),
      );
    }

    // Reset customer unread count on open.
    final chatThreadRepo = ChatThreadRepo(
      firestore: firestore,
      shopIdProvider: ShopIdProvider(shopId),
    );
    await chatThreadRepo.applyParticipantPatch(
      _projectId,
      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
    );

    // Start listening to messages in real-time.
    _startMessageListener(firestore, shopId);

    // Fetch initial batch of messages.
    final initialMessages = await _fetchMessages(firestore, shopId);

    return ChatState(
      messages: initialMessages,
      pendingMessageIds: const {},
      thread: thread,
      hasOlderMessages: initialMessages.length >= 20,
    );
  }

  /// Send a text message with optimistic UI.
  Future<void> sendText(String text) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    final messageId = firestore.collection('_').doc().id;
    final now = DateTime.now();

    // Optimistic message â€” appears immediately with pending status.
    final optimisticMessage = Message(
      messageId: messageId,
      shopId: shopId,
      threadId: _projectId,
      projectId: _projectId,
      authorUid: user.uid,
      authorRole: MessageAuthorRole.customer,
      type: MessageType.text,
      sentAt: now,
      textBody: text,
    );

    // Update state optimistically.
    state = AsyncData(current.copyWith(
      messages: [...current.messages, optimisticMessage],
      pendingMessageIds: {...current.pendingMessageIds, messageId},
    ));

    // Write to Firestore.
    try {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('chatThreads')
          .doc(_projectId)
          .collection('messages')
          .doc(messageId)
          .set({
        'messageId': messageId,
        'shopId': shopId,
        'threadId': _projectId,
        'projectId': _projectId,
        'authorUid': user.uid,
        'authorRole': 'customer',
        'type': 'text',
        'sentAt': FieldValue.serverTimestamp(),
        'textBody': text,
        'readByUids': <String>[],
      });

      // Mark as delivered â€” remove from pending.
      final updated = state.valueOrNull;
      if (updated != null) {
        final newPending = Set<String>.from(updated.pendingMessageIds)
          ..remove(messageId);
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
      }
    } catch (_) {
      // On failure, the optimistic message stays with pending status.
      // The real-time listener will eventually reconcile if the write
      // succeeds on retry. For now, the clock icon remains visible.
    }
  }

  /// C3.3: Accept a price proposal.
  ///
  /// 1. Reads the proposal message to get proposedPrice + lineItemId
  /// 2. Updates the target LineItem's finalPrice in the Project document
  /// 3. Recomputes totalAmount atomically
  /// 4. Sends a system message confirming acceptance
  ///
  /// The write to lineItems + totalAmount is a direct Firestore update
  /// (same pattern as DraftController._updateDraftLineItems) â€” security rules
  /// allow customer writes to these fields when state in ['draft', 'negotiating'].
  ///
  /// CR #1: wrapped in try/catch for error handling.
  /// CR #2: double-tap guard via _acceptingProposal lock.
  /// CR #6: system message uses AppStrings (locale-resolved) + INR formatting.
  /// CR #8: invalidates draftControllerProvider after success.
  /// CR #9: aborts if target lineItemId not found in project.
  Future<void> acceptPriceProposal(String messageId) async {
    // CR #2: prevent double-tap.
    if (_acceptingProposal) return;
    _acceptingProposal = true;

    try {
      final current = state.valueOrNull;
      if (current == null) return;

      // Find the proposal message.
      final proposalMsg = current.messages
          .where((m) => m.messageId == messageId && m.isPriceProposal)
          .firstOrNull;
      if (proposalMsg == null) return;

      final proposedPrice = proposalMsg.proposedPrice!;
      final targetLineItemId = proposalMsg.lineItemId!;

      final shopId = ref.read(shopIdProviderProvider).shopId;
      final firestore = FirebaseFirestore.instance;
      final authProvider = ref.read(authProviderInstanceProvider);
      final user = authProvider.currentUser;
      if (user == null) return;

      final projectRef = firestore
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc(_projectId);

      // Atomic update: read line items, set finalPrice, recompute total.
      var lineItemNotFound = false;
      await firestore.runTransaction((txn) async {
        final snap = await txn.get(projectRef);
        if (!snap.exists) return;

        final data = snap.data()!;
        final currentState = data['state'] as String?;

        // Only allow acceptance in draft or negotiating state.
        if (currentState != 'draft' && currentState != 'negotiating') return;

        final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
        final updatedItems = <Map<String, dynamic>>[];
        String? skuName;
        var totalAmount = 0;
        var lineItemFound = false;

        for (final raw in rawItems) {
          final item = Map<String, dynamic>.from(raw as Map);
          if (item['lineItemId'] == targetLineItemId) {
            item['finalPrice'] = proposedPrice;
            skuName = item['skuName'] as String?;
            lineItemFound = true;
          }
          // Recompute using finalPrice if set, otherwise unitPriceInr.
          final effectivePrice = (item['finalPrice'] as num?)?.toInt() ??
              (item['unitPriceInr'] as num?)?.toInt() ??
              0;
          final qty = (item['quantity'] as num?)?.toInt() ?? 1;
          totalAmount += effectivePrice * qty;
          updatedItems.add(item);
        }

        // CR #9: abort if the target line item was not found (e.g., removed).
        if (!lineItemFound) {
          _log.warning(
            'acceptPriceProposal: lineItemId=$targetLineItemId not found '
            'in project=$_projectId â€” aborting',
          );
          lineItemNotFound = true;
          return;
        }

        txn.update(projectRef, {
          'lineItems': updatedItems,
          'totalAmount': totalAmount,
          'state': 'negotiating',
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Send a system message confirming the acceptance (AC #6).
        // CR #6: use locale-resolved string with INR formatting.
        final sysMsgRef = firestore
            .collection('shops')
            .doc(shopId)
            .collection('chatThreads')
            .doc(_projectId)
            .collection('messages')
            .doc();

        txn.set(sysMsgRef, {
          'messageId': sysMsgRef.id,
          'shopId': shopId,
          'threadId': _projectId,
          'projectId': _projectId,
          'authorUid': user.uid,
          'authorRole': 'system',
          'type': 'system',
          'sentAt': FieldValue.serverTimestamp(),
          // Hindi source-of-truth for system messages (persisted in Firestore,
          // not locale-switched at render time).
          'textBody':
              'â‚¹${formatInr(proposedPrice)} à¤ªà¤° ${skuName ?? ''} à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥à¤†',
          'readByUids': <String>[],
        });
      });

      // Surface error to UI if the line item was removed while proposal
      // was pending (race condition between shopkeeper and customer).
      if (lineItemNotFound) {
        _log.warning('acceptPriceProposal: surfacing lineItemNotFound to UI');
        throw Exception('lineItemNotFound:$targetLineItemId');
      }

      // CR #8: invalidate draft controller so isAccepted updates.
      ref.invalidate(draftControllerProvider);

      _log.info('price proposal accepted: messageId=$messageId');
    } catch (e) {
      // CR #1: log the error. The Accept button remains enabled so the user
      // can retry. Emit a warning-level log for Crashlytics breadcrumbs.
      _log.warning('acceptPriceProposal failed: $e');
      Observability.crashlytics.log('acceptPriceProposal failed: $e');
    } finally {
      _acceptingProposal = false;
    }
  }

  /// Load older messages (pagination â€” infinite scroll upward).
  Future<void> loadOlderMessages() async {
    final current = state.valueOrNull;
    if (current == null ||
        current.isLoadingOlder ||
        !current.hasOlderMessages) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingOlder: true));

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    final oldestMessage =
        current.messages.isNotEmpty ? current.messages.first : null;

    Query<Map<String, dynamic>> query = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20);

    if (oldestMessage != null) {
      query = query.startAfter([oldestMessage.sentAt.toIso8601String()]);
    }

    final snap = await query.get();
    final olderMessages = snap.docs.map((doc) {
      return Message.fromJson(<String, dynamic>{
        ...doc.data(),
        'messageId': doc.id,
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    final merged = [...olderMessages, ...current.messages];

    state = AsyncData(current.copyWith(
      messages: merged,
      isLoadingOlder: false,
      hasOlderMessages: snap.docs.length >= 20,
    ));
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<List<Message>> _fetchMessages(
    FirebaseFirestore firestore,
    String shopId,
  ) async {
    final snap = await firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20)
        .get();

    final messages = snap.docs.map((doc) {
      return Message.fromJson(<String, dynamic>{
        ...doc.data(),
        'messageId': doc.id,
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    return messages;
  }

  void _startMessageListener(
    FirebaseFirestore firestore,
    String shopId,
  ) {
    _messagesSub?.cancel();
    _messagesSub = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt')
        .limitToLast(20)
        .snapshots()
        .listen((snap) {
      final messages = snap.docs.map((doc) {
        return Message.fromJson(<String, dynamic>{
          ...doc.data(),
          'messageId': doc.id,
        });
      }).toList();

      final current = state.valueOrNull;
      if (current == null) return;

      // Reconcile: keep older messages from pagination, update recent 20.
      final olderMessages = current.messages
          .where((m) =>
              !messages.any((rm) => rm.messageId == m.messageId) &&
              !current.pendingMessageIds.contains(m.messageId))
          .toList();

      // Remove confirmed messages from pending set.
      final confirmedIds = messages.map((m) => m.messageId).toSet();
      final newPending = current.pendingMessageIds
          .where((id) => !confirmedIds.contains(id))
          .toSet();

      // Keep pending optimistic messages that haven't been confirmed yet.
      final pendingMessages = current.messages
          .where((m) => newPending.contains(m.messageId))
          .toList();

      final merged = [...olderMessages, ...messages, ...pendingMessages];

      state = AsyncData(current.copyWith(
        messages: merged,
        pendingMessageIds: newPending,
      ));
    });
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Force; Get-ChildItem -Path tools -Force; Get-Content tools\\package.json" in C:\Alok\Business Projects\Almira-Project
 succeeded in 504ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
d--h--          5/1/2026   7:49 PM                .git                                                                 
d-----         4/11/2026  12:45 PM                .github                                                              
d-----         4/30/2026   3:19 PM                .idea                                                                
d-----         4/29/2026  10:33 PM                .remember                                                            
d-----         4/26/2026  11:51 PM                .serena                                                              
d-----          5/1/2026   6:46 PM                .tmp-xdg                                                             
d-----         4/12/2026   7:32 AM                apps                                                                 
d-----         4/12/2026   1:35 PM                assets                                                               
d-----          5/1/2026   1:10 AM                docs                                                                 
d-----         4/28/2026   9:27 PM                functions                                                            
d-----         4/11/2026   9:21 AM                packages                                                             
d-----          5/1/2026   7:42 PM                tools                                                                
d-----         4/10/2026   9:31 PM                _bmad                                                                
d-----         4/10/2026   9:31 PM                _bmad-output                                                         
-a----         4/28/2026   8:21 PM            671 .codex-review-passed                                                 
-a----         4/29/2026   4:35 PM            675 .firebaserc                                                          
-a----         4/28/2026   8:42 PM           1879 .gitignore                                                           
-a----         4/11/2026   9:20 AM           1841 analysis_options.yaml                                                
-a----         4/26/2026  10:00 PM          11434 CLAUDE.md                                                            
-a----         4/11/2026   7:09 PM           9246 CONTRIBUTING.md                                                      
-a----         4/29/2026   4:35 PM           1580 firebase.json                                                        
-a----          5/1/2026   7:48 PM         256708 firestore-debug.log                                                  
-a----         4/12/2026   8:42 PM           1578 firestore.indexes.json                                               
-a----          5/1/2026   7:46 PM          47770 firestore.rules                                                      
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
-a----         4/13/2026  11:32 AM        1134686 snap_cards.png                                                       
-a----         4/13/2026  11:45 AM         524914 snap_cards2.png                                                      
-a----         4/13/2026   9:55 AM          51748 snap_clean_data.png                                                  
-a----         4/13/2026   9:54 AM         277550 snap_collections.png                                                 
-a----         4/12/2026   8:47 PM         108814 snap_current.png                                                     
-a----         4/12/2026   9:52 PM          73513 snap_current_1080x1920.png                                           
-a----         4/12/2026   9:59 PM         138512 snap_current_store.jpg                                               
-a----         4/12/2026   9:54 PM         145993 snap_current_store.png                                               
-a----         4/12/2026   9:59 PM          74234 snap_current_store_v2.png                                            
-a----         4/12/2026   5:57 PM        2168777 snap_debug.png                                                       
-a----         4/13/2026  11:46 AM          84099 snap_final.png                                                       
-a----         4/12/2026   5:51 PM         469061 snap_fixed_layout.png                                                
-a----         4/13/2026  11:25 AM         553451 snap_godrej.png                                                      
-a----         4/13/2026  11:25 AM        1055031 snap_godrej2.png                                                     
-a----         4/12/2026   6:38 PM          66216 snap_inline.png                                                      
-a----         4/12/2026   7:35 PM          53083 snap_inline2.png                                                     
-a----         4/13/2026  11:50 AM         918504 snap_issue.png                                                       
-a----         4/13/2026  11:05 AM         180737 snap_landing.png                                                     
-a----         4/13/2026  11:15 AM        1219973 snap_landing2.png                                                    
-a----         4/12/2026   5:53 PM         180623 snap_latest.png                                                      
-a----         4/13/2026  11:44 AM          98856 snap_new.png                                                         
-a----         4/12/2026   9:59 PM         322197 snap_new_package.png                                                 
-a----         4/12/2026   8:52 PM         166512 snap_now.png                                                         
-a----         4/13/2026  11:46 AM          84099 snap_now2.png                                                        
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
-a----          5/1/2026   6:09 PM           2463 storage.rules                                                        


    Directory: C:\Alok\Business Projects\Almira-Project\tools


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----          5/1/2026   6:54 PM                .tmp-config                                                          
d-----         4/30/2026   4:53 PM                dist                                                                 
d-----          5/1/2026   6:10 PM                node_modules                                                         
d-----          5/1/2026   7:47 PM                src                                                                  
-a----          5/1/2026   1:09 AM           3077 audit_phase3_doc_drift.sh                                            
-a----         4/30/2026  11:25 PM           5235 audit_project_patch_imports.sh                                       
-a----         4/11/2026   6:53 PM           9514 generate_devanagari_subset.sh                                        
-a----         4/30/2026   5:02 PM            578 jest.config.js                                                       
-a----          5/1/2026   6:13 PM         265245 package-lock.json                                                    
-a----          5/1/2026   6:13 PM            784 package.json                                                         
-a----         4/11/2026   9:27 AM            545 tsconfig.json                                                        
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



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1635ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run test:rules -- --runInBand' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-01T23:51:09.594220Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 4 seconds
Total output lines: 3674
Output:

> yugma-dukaan-tools@0.1.0 test:rules
> tsc && jest --config jest.config.js --runInBand

FAIL src/cross_tenant_integrity.test.ts
  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/udhaarLedger (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/feedback (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/projects (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customers (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customer_memory (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/chatThreads (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/decision_circles (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/telemetry (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/today_tasks (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/operators (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/theme (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/featureFlags (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/inventory (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/voiceNotes (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0 doc (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot create a doc in shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot update shop_0/theme/current

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_mo…34162 tokens truncated…zeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate paymentMethod

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → cancelled SUCCEEDS with state-only write

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid REJECTED if amountReceivedByShop != totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid SUCCEEDS with matched Triple Zero

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid from awaiting_verification succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 51 |[39m
     [90m 52 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 53 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 54 |[39m })[33m;[39m
     [90m 55 |[39m
     [90m 56 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_integrity.test.ts:53:17)

FAIL src/cross_tenant_storage.test.ts
  ● Storage rules — voice_notes › shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › customer (phone sign-in) cannot upload voice note (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload with wrong content type is rejected (must be audio/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › same-shop operator can upload valid voice note (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › shop_1 operator cannot upload branding to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › customer (phone sign-in) cannot upload branding (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload with wrong content type is rejected (must be image/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › same-shop operator can upload valid branding image (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › unauthenticated upload is rejected

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › path outside /shops/* is denied

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › branding read is public (marketing site path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 69 |[39m
     [90m 70 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 71 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 72 |[39m })[33m;[39m
     [90m 73 |[39m
     [90m 74 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_storage.test.ts:71:17)

Test Suites: 2 failed, 2 total
Tests:       173 failed, 173 total
Snapshots:   0 total
Time:        2.033 s, estimated 23 s
Ran all test suites.

 exited 1 in 3962ms:

> yugma-dukaan-tools@0.1.0 test:rules
> tsc && jest --config jest.config.js --runInBand

FAIL src/cross_tenant_integrity.test.ts
  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/udhaarLedger (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/feedback (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/projects (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customers (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customer_memory (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/chatThreads (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/decision_circles (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/telemetry (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/today_tasks (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/operators (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/theme (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/featureFlags (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/inventory (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/voiceNotes (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0 doc (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot create a doc in shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot update shop_0/theme/current

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1/theme/current

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: interest

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: interestRate

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: overdueFee

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: dueDate

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: lendingTerms

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: borrowerObligation

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: defaultStatus

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: collectionAttempt

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › allows udhaar write with only permitted fields

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › catch-all default deny › unknown top-level collection is denied for any user

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › catch-all default deny › unauthenticated user cannot read any shop

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=purge_scheduled rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=purged rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=active allows operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating rejects theme/current writes

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating still allows reads (DPDP retention window)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › udhaar forbidden-field write is rejected at rule layer even from authenticated operator (PRD I6.12 AC #6 + ADR-010)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › udhaar operator write with only allowed fields succeeds (no false positives)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › customer cannot write to udhaarLedger at all (ADR-010 shopkeeper-initiated only)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › theme/current writes are operator-only (customer partition rejection)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close with matched Triple Zero succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close with mismatched amounts is REJECTED

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close where mismatch is repaired in same write succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › non-close state transitions still allow transient mismatch

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › shop_1 operator cannot read shop_0 feedback (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › shop_1 operator can read own shop_1 feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer can create own customer_nps feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer cannot create shopkeeper_burnout_self_report (wrong role)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer cannot spoof authorUid as another user

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › feedback is immutable after create (no update)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › feedback is not deletable

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_1 operator can read /shops/shop_1/chatThreads (own shop — no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.3 — /system/* reads restricted to isYugmaAdmin › shop_1 operator cannot read /system/audit_results (bhaiya claim, not yugmaAdmin)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.3 — /system/* reads restricted to isYugmaAdmin › anonymous customer cannot read /system/audit_results

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.4 — multiTenantAudit missing-shopId detection › doc without shopId field is flagged by the fixed audit condition

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.4 — multiTenantAudit missing-shopId detection › old broken condition silently misses docs with no shopId field

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/projects

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/customers

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/customer_memory

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/chatThreads

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/decision_circles

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/telemetry

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/today_tasks

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/operators

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/projects

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/customers

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/customer_memory

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/chatThreads

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/decision_circles

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/telemetry

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/today_tasks

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/operators

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator can read own /shops/shop_2 doc (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › shop_1 operator cannot create project under shop_0 (missing callerShopId check)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › operator cannot mutate shopId on own project (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › operator cannot mutate customerUid on own project (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects customerId mismatch

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects amountReceivedByShop != 0

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects pre-set paidAt

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r2 (Codex r1 #1) — phone-OTP user without shopId claim cannot create project (locks down null-claim bypass)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r3 (Codex r2 #1) — anonymous user cannot create project when shop is deactivating

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r4 (Codex r3 #1) — anonymous user cannot commit own draft (Five Truths #2 OTP-at-commit gate)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › shop_1 operator cannot create chatThread under shop_0 (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread create requires customerUid to match caller uid

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread create is frozen when shop is deactivating

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update cannot mutate shopId (field allowlist)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update cannot mutate customerUid (field allowlist)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update is frozen when shop is deactivating

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update of allowed field succeeds (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › shop_1 operator cannot create message in shop_0 thread (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › non-member (wrong uid, same shop) cannot send message in a thread they do not own

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › thread owner can send message (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer cannot mutate own shopId field

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer cannot mutate own customerId field

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer can update own allowed profile fields (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › shop_1 authenticated user cannot create DC in shop_0 (callerShopId mismatch)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › same-shop customer can create DC (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update cannot mutate creatorUid (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update cannot mutate shopId (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update of personas succeeds (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › shop_1 operator cannot update readByUids on shop_0 message (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › same-shop stranger (not thread owner, not operator) cannot update readByUids

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › thread owner (customerUid) can update readByUids (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › same-shop operator can update readByUids (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer cannot self-set isPhoneVerified (CF-only field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer cannot self-mutate previousProjectIds (CF-only field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer can update displayName and updatedAt (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › operator can update customer displayName (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer can update lineItems and totalAmount on own draft project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own committed project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own paid project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own delivering project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator cannot mutate projectId (identity field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator cannot mutate customerId (identity field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator CAN write lastMessagePreview (transitional — Phase 3 CF target)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator CAN write lastMessageAt (transitional — Phase 3 CF target)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can update state + paidAt + updatedAt (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can revert committed project to draft (ProjectOperatorRevertPatch)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=paid via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=delivering via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=closed via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot move awaiting_verification → paid via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate amountReceivedByShop via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate paidAt via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer CAN move committed → awaiting_verification (UPI claim)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD: paymentMethod-only update succeeds while in committed

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD: paymentMethod="upi" same-state write is REJECTED

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD same-state write REJECTED on paid project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: draft → negotiating succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: negotiating → negotiating (re-propose) succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: committed → negotiating REJECTED

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate customerVpa same-state on paid project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate customerVpa same-state on committed project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification cannot mutate lineItems

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification cannot mutate totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification SUCCEEDS with paymentMethod + customerVpa only

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification REJECTED if paymentMethod is cod

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate paymentMethod

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate customerVpa

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate lineItems (server-authoritative on commit)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed SUCCEEDS with the commit-branch allowlist exactly

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate lineItems

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate paymentMethod

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → cancelled SUCCEEDS with state-only write

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid REJECTED if amountReceivedByShop != totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid SUCCEEDS with matched Triple Zero

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid from awaiting_verification succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 51 |[39m
     [90m 52 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 53 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 54 |[39m })[33m;[39m
     [90m 55 |[39m
     [90m 56 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_integrity.test.ts:53:17)

FAIL src/cross_tenant_storage.test.ts
  ● Storage rules — voice_notes › shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › customer (phone sign-in) cannot upload voice note (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload with wrong content type is rejected (must be audio/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › same-shop operator can upload valid voice note (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › shop_1 operator cannot upload branding to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › customer (phone sign-in) cannot upload branding (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload with wrong content type is rejected (must be image/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › same-shop operator can upload valid branding image (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › unauthenticated upload is rejected

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › path outside /shops/* is denied

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › branding read is public (marketing site path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 69 |[39m
     [90m 70 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 71 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 72 |[39m })[33m;[39m
     [90m 73 |[39m
     [90m 74 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_storage.test.ts:71:17)

Test Suites: 2 failed, 2 total
Tests:       173 failed, 173 total
Snapshots:   0 total
Time:        2.033 s, estimated 23 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --unified=0 c813a32453633c2625564cc97cd4287d98e4e090 -- firestore.rules tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 360ms:
diff --git a/firestore.rules b/firestore.rules
index 937ca06..b7ee513 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -35,0 +36,9 @@ service cloud.firestore {
+    // Phase 5B: defensive read of the shopId custom claim.
+    //
+    // Firestore rules `Map.foo` member-access THROWS when the key is absent
+    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
+    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
+    // /projects create rule is documented as allowing them. Returning null
+    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
+    // anonymous users instead of erroring and forcing the rule into deny.
+    // No behavior change for authenticated callers (operator + phone-OTP).
@@ -37 +46 @@ service cloud.firestore {
-      return request.auth.token.shopId;
+      return request.auth.token.get('shopId', null);
@@ -44,3 +53,10 @@ service cloud.firestore {
-    // True when the caller either has no shopId claim (anonymous pre-OTP) or
-    // their claim matches the target shopId. Prevents authenticated users from
-    // a different shop writing into this shop's namespace.
+    // True when the caller's shopId claim matches the target shopId, OR the
+    // caller is *anonymous and* has no shopId claim (the pre-OTP customer
+    // path documented by PRD P2.1).
+    //
+    // Phase 5B r2 (Codex r1 #1): the previous form `callerShopId() == null`
+    // also passed for non-anonymous signed-in users whose token had not yet
+    // received a shopId claim (phone-OTP or Google operator pre-claim-issue),
+    // opening a cross-tenant pollution path on /projects, /chatThreads, and
+    // /decision_circles. The null-claim bypass is now gated on isAnonymous(),
+    // so non-anonymous users without a shopId claim are rejected.
@@ -48 +64,2 @@ service cloud.firestore {
-      return callerShopId() == null || callerShopId() == shopId;
+      return callerShopId() == shopId
+          || (isAnonymous() && callerShopId() == null);
@@ -402,2 +419,23 @@ service cloud.firestore {
-        // shopIsWritable intentionally omitted to avoid an extra read that
-        // can fail for anonymous users who lack the shopId claim.
+        //
+        // Phase 5B hardening (PR #4):
+        //   1. customerId == auth.uid   — closes the customerUid/customerId
+        //      mismatch attack via REST API where one identity field bypassed
+        //      the partition check while the other tagged the doc to a victim.
+        //   2. keys().hasOnly([...])    — exact-keys allowlist. Settlement
+        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
+        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
+        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
+        //      upiTransactionId cannot be pre-set at create — they belong to
+        //      operator-update or system-patch flows.
+        //   3. amountReceivedByShop IS allowed at create but constrained to
+        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
+        //      non-zero value at create is money-state pre-pollution and is
+        //      rejected; the Triple Zero invariant remains enforced at the
+        //      paid/closed state transitions in `allow update` below.
+        //   4. shopIsWritable(shopId) — Phase 5B r3 (Codex r2 #1).
+        //      Honours the ADR-013 lifecycle freeze for anonymous callers
+        //      too. Previously omitted on the (incorrect) premise that
+        //      shopIsWritable's internal get() required the caller's
+        //      shopId claim — it does not. Without this gate, an anonymous
+        //      caller could create projects in a missing or deactivated
+        //      shop, bypassing the documented write-freeze.
@@ -406,0 +445 @@ service cloud.firestore {
+                      && shopIsWritable(shopId)
@@ -408 +447,14 @@ service cloud.firestore {
-                      && request.resource.data.state == 'draft';
+                      && request.resource.data.customerId == request.auth.uid
+                      && request.resource.data.state == 'draft'
+                      && (
+                        !('amountReceivedByShop' in request.resource.data)
+                        || request.resource.data.amountReceivedByShop == 0
+                      )
+                      && request.resource.data.keys().hasOnly([
+                           'projectId', 'shopId', 'customerUid', 'customerId',
+                           'state', 'totalAmount', 'amountReceivedByShop',
+                           'lineItems', 'lineItemsCount',
+                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
+                           'occasion', 'customerDisplayName', 'customerPhone',
+                           'createdAt', 'updatedAt'
+                         ]);
@@ -497,0 +550,11 @@ service cloud.firestore {
+                           //
+                           //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
+                           //     is the OTP-at-commit gate (Five Truths #2 —
+                           //     "Anon → Phone OTP at commit → silent
+                           //     forever"). Without it, an anonymous caller
+                           //     who created a draft via the Phase 5B path
+                           //     could immediately commit it via REST,
+                           //     bypassing the OTP requirement that the Dart
+                           //     applyCustomerCommitPatch enforces
+                           //     client-side. The check is defensive against
+                           //     REST clients that bypass Dart.
@@ -498,0 +562 @@ service cloud.firestore {
+                            && isPhoneVerified()
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index f3d88f8..2598e00 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1172,0 +1173,239 @@ describe('Cross-tenant integrity (rules.test)', () => {
+
+    // -------------------------------------------------------------------------
+    // Phase 5B — /projects create identity + money-state allowlist
+    //
+    // Adds three negative tests (customerId mismatch, amountReceivedByShop
+    // pre-pollution, settlement-field pre-set) and two green-path tests
+    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
+    // body — guards against the rule accidentally rejecting the live customer
+    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
+    // -------------------------------------------------------------------------
+
+    test('Phase 5B — project create rejects customerId mismatch', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p1').set({
+          projectId: 'p1',
+          shopId: 'shop_1',
+          customerUid: 'alice', // matches caller
+          customerId: 'mallory', // does NOT match caller — should be rejected
+          state: 'draft',
+          totalAmount: 0,
+          lineItems: [],
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
+      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
+      // (it is part of the existing ProjectRepo.createDraft body) but
+      // constrains the value to == 0. Any non-zero value at create is
+      // money-state pre-pollution.
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p2').set({
+          projectId: 'p2',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 99999, // non-zero pre-pollution — rejected
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
+      // Guards against accidentally tightening the rule to exclude
+      // amountReceivedByShop entirely, which would break the existing
+      // ProjectRepo.createDraft body (which writes 0).
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/p2b').set({
+          projectId: 'p2b',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0, // explicitly 0 — must be allowed
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create rejects pre-set paidAt', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p3').set({
+          projectId: 'p3',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          paidAt: new Date(), // settlement field — should be rejected at create
+          lineItems: [],
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B r2 (Codex r1 #1) — phone-OTP user without shopId claim cannot create project (locks down null-claim bypass)', async () => {
+      // Regression test for the over-broad helper fix. The pre-r2 form
+      // `callerShopId() == null` returned true for ANY missing claim,
+      // which let phone-OTP or Google users without a shopId claim
+      // (e.g. during claim refresh windows) create projects in arbitrary
+      // shops. Post-r2 the null-claim bypass is gated on isAnonymous(),
+      // so this caller is rejected.
+      const ctx = testEnv.authenticatedContext('phone-no-claim', {
+        firebase: { sign_in_provider: 'phone' },
+        // Intentionally NO shopId claim — simulates the pre-claim window.
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p-noclaim').set({
+          projectId: 'p-noclaim',
+          shopId: 'shop_1',
+          customerUid: 'phone-no-claim',
+          customerId: 'phone-no-claim',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B r3 (Codex r2 #1) — anonymous user cannot create project when shop is deactivating', async () => {
+      // Regression test for the shopIsWritable() gate. Without it an
+      // anonymous caller could create /projects under a shop whose
+      // shopLifecycle != 'active', bypassing the ADR-013 write-freeze
+      // that the rest of the rule set honours. This test sets shop_2 to
+      // 'deactivating' and verifies the create is denied for an anon
+      // user even though every other Phase 5B condition is satisfied.
+      await setShopLifecycle('shop_2', 'deactivating');
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_2/projects/p-frozen').set({
+          projectId: 'p-frozen',
+          shopId: 'shop_2',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B r4 (Codex r3 #1) — anonymous user cannot commit own draft (Five Truths #2 OTP-at-commit gate)', async () => {
+      // Regression test for the OTP-at-commit gate. Phase 5B r1 enabled
+      // anonymous /projects create; without the isPhoneVerified() gate
+      // on the commit transition, the same anonymous caller could move
+      // draft -> committed via REST and bypass the OTP step that
+      // applyCustomerCommitPatch enforces client-side. Five Truths #2:
+      // "Anon -> Phone OTP at commit -> silent forever".
+      //
+      // Seed a draft project owned by anon uid 'alice', then have anon
+      // 'alice' try to commit it. Rule must reject because the caller is
+      // not phone-verified.
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .doc('shops/shop_1/projects/p-anon-commit')
+          .set({
+            projectId: 'p-anon-commit',
+            shopId: 'shop_1',
+            customerUid: 'alice',
+            customerId: 'alice',
+            state: 'draft',
+            totalAmount: 0,
+            amountReceivedByShop: 0,
+            lineItemsCount: 0,
+            lineItems: [],
+            unreadCountForCustomer: 0,
+            unreadCountForShopkeeper: 0,
+            createdAt: new Date(),
+            updatedAt: new Date(),
+          });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p-anon-commit').update({
+          state: 'committed',
+          committedAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
+      // Mirrors the EXACT body that ProjectRepo.createDraft writes
+      // (apps/customer_app + packages/lib_core project_repo.dart). If this
+      // test fails, customer draft creation is broken in production.
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/p4').set({
+          projectId: 'p4',
+          shopId: 'shop_1',
+          customerId: 'alice',
+          customerUid: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItemsCount: 0,
+          lineItems: [],
+          unreadCountForCustomer: 0,
+          unreadCountForShopkeeper: 0,
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -First 180" in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern 'function setShopLifecycle|const setShopLifecycle|setShopLifecycle' -Context 2,5" in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:

  tools\src\cross_tenant_integrity.test.ts:319:}
  tools\src\cross_tenant_integrity.test.ts:320:
> tools\src\cross_tenant_integrity.test.ts:321:async function setShopLifecycle(
  tools\src\cross_tenant_integrity.test.ts:322:  shopId: string,
  tools\src\cross_tenant_integrity.test.ts:323:  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
  tools\src\cross_tenant_integrity.test.ts:324:): Promise<void> {
  tools\src\cross_tenant_integrity.test.ts:325:  await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:326:    await ctx
  tools\src\cross_tenant_integrity.test.ts:538:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
  tools\src\cross_tenant_integrity.test.ts:539:      async (lifecycle) => {
> tools\src\cross_tenant_integrity.test.ts:540:        await setShopLifecycle('shop_1', lifecycle);
  tools\src\cross_tenant_integrity.test.ts:541:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:542:
  tools\src\cross_tenant_integrity.test.ts:543:        await assertFails(
  tools\src\cross_tenant_integrity.test.ts:544:          db
  tools\src\cross_tenant_integrity.test.ts:545:            .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:574:
  tools\src\cross_tenant_integrity.test.ts:575:    test('shopLifecycle=deactivating rejects theme/current writes', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:576:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:577:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:578:
  tools\src\cross_tenant_integrity.test.ts:579:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:580:        db
  tools\src\cross_tenant_integrity.test.ts:581:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:588:
  tools\src\cross_tenant_integrity.test.ts:589:    test('shopLifecycle=deactivating still allows reads (DPDP retention 
window)', async () => {
> tools\src\cross_tenant_integrity.test.ts:590:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:591:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:592:
  tools\src\cross_tenant_integrity.test.ts:593:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
  tools\src\cross_tenant_integrity.test.ts:594:    });
  tools\src\cross_tenant_integrity.test.ts:595:  });
  tools\src\cross_tenant_integrity.test.ts:1316:      // 'deactivating' and verifies the create is denied for an anon
  tools\src\cross_tenant_integrity.test.ts:1317:      // user even though every other Phase 5B condition is satisfied.
> tools\src\cross_tenant_integrity.test.ts:1318:      await setShopLifecycle('shop_2', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:1319:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1320:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1321:      });
  tools\src\cross_tenant_integrity.test.ts:1322:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1323:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1438:
  tools\src\cross_tenant_integrity.test.ts:1439:    test('chatThread create is frozen when shop is deactivating', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:1440:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:1441:      const db = ctxAsCustomer('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1442:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1443:        
db.collection('shops').doc('shop_1').collection('chatThreads').add({
  tools\src\cross_tenant_integrity.test.ts:1444:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1445:          customerUid: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:1475:
  tools\src\cross_tenant_integrity.test.ts:1476:    test('chatThread update is frozen when shop is deactivating', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:1477:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:1478:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1479:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1480:        db
  tools\src\cross_tenant_integrity.test.ts:1481:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1482:          .doc('shop_1')



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Skip 300 -First 40" in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
// -----------------------------------------------------------------------------
// Helpers
// -----------------------------------------------------------------------------

function ctxAsShopOperator(shopId: string) {
  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
    shopId,
    // Canonical role per Dart enum + rule helper (drift Â§15.2.C).
    role: 'bhaiya',
    firebase: { sign_in_provider: 'google.com' },
  });
}

function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
  return testEnv.authenticatedContext(uid, {
    shopId,
    firebase: { sign_in_provider: 'phone' },
  });
}

async function setShopLifecycle(
  shopId: string,
  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
): Promise<void> {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await ctx
      .firestore()
      .collection('shops')
      .doc(shopId)
      .update({ shopLifecycle: lifecycle });
  });
}

// Sub-collections under /shops/{shopId} that contain PII / shop-private
// data and must NOT be readable across tenants.
// WS5.5: expanded from 4 to 10 â€” covers all shop-scoped subcollections
// whose read rules gate on isShopOperator/isShopMember/isCustomerOf rather
// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
// golden_hour_photos all use isSignedIn() and are intentionally public.
const PRIVATE_SUB_COLLECTIONS = [

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\customer_app\\lib\\features\\project\\draft_controller.dart | Select-Object -Skip 240 -First 170" in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final projectRepo = ProjectRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(shopId),
    );

    await projectRepo.applyCustomerCancelPatch(
      current.project!.projectId,
      const ProjectCustomerCancelPatch(),
    );

    // Reset draft state.
    state = const AsyncData(DraftState(project: null, lineItems: []));
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _createDraftProject(List<LineItem> items) async {
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    final projectId = _generateId();
    final now = DateTime.now();

    // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.
    final totalAmount = items.fold<int>(
      0,
      (sum, item) => sum + item.lineTotalInr,
    );
    final projectData = <String, dynamic>{
      'projectId': projectId,
      'shopId': shopId,
      'customerId': user.uid,
      'customerUid': user.uid,
      'state': 'draft',
      'totalAmount': totalAmount,
      'amountReceivedByShop': 0,
      'lineItemsCount': items.length,
      'lineItems': items.map((e) => e.toJson()).toList(),
      'unreadCountForCustomer': 0,
      'unreadCountForShopkeeper': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await firestore
        .collection('shops')
        .doc(shopId)
        .collection('projects')
        .doc(projectId)
        .set(projectData);

    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
    // decisionCircleEnabled is a Remote Config flag (default: true).
    // Check via FirebaseRemoteConfig.instance.
    final dcEnabled = FirebaseRemoteConfig.instance
        .getBool(FeatureFlags.decisionCircleEnabled);
    if (dcEnabled) {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('decision_circles')
          .doc(projectId)
          .set(<String, dynamic>{
        'projectId': projectId,
        'shopId': shopId,
        'primaryCustomerUid': user.uid,
        'participants': [
          {
            'sessionId': user.uid,
            'personaLabel': 'à¤®à¥ˆà¤‚',
            'lastSeenAt': FieldValue.serverTimestamp(),
          },
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final project = Project(
      projectId: projectId,
      shopId: shopId,
      customerId: user.uid,
      customerUid: user.uid,
      state: ProjectState.draft,
      lineItems: items,
      createdAt: now,
    );

    state = AsyncData(DraftState(project: project, lineItems: items));
  }

  Future<void> _updateDraftLineItems(
    String projectId,
    List<LineItem> items,
  ) async {
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    // Line items are operator-owned per the partition table. However, in the
    // draft state, the customer is building their list. The security rules
    // allow customer writes to lineItems when state == 'draft'. We write
    // directly because ProjectCustomerPatch does not include lineItems
    // (correct partition discipline). The security rule gates this.
    //
    // C3.2 AC #3: recompute lineItemsCount + totalAmount on every edit.
    final totalAmount = items.fold<int>(
      0,
      (sum, item) => sum + item.lineTotalInr,
    );
    await firestore
        .collection('shops')
        .doc(shopId)
        .collection('projects')
        .doc(projectId)
        .update({
      'lineItems': items.map((e) => e.toJson()).toList(),
      'lineItemsCount': items.length,
      'totalAmount': totalAmount,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final current = state.valueOrNull;
    if (current != null && current.project != null) {
      state = AsyncData(current.copyWith(lineItems: items));
    }
  }

  /// C3.2 AC #5: delete the Project document when the last line item is
  /// removed. The security rule allows customer delete when state == 'draft'.
  Future<void> _deleteProject(String projectId) async {
    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    await firestore
        .collection('shops')
        .doc(shopId)
        .collection('projects')
        .doc(projectId)
        .delete();
  }

  /// Generate a Firestore-friendly unique ID.
  static String _generateId() {
    return FirebaseFirestore.instance.collection('_').doc().id;
  }

  /// Normalize Firestore Timestamp â†’ ISO8601 string for Freezed fromJson.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern \"committed|applyCustomerCommit|draft.*committed|customer.*commit|state: 'committed'\" -Context 2,4 | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 466ms:

  tools\src\cross_tenant_integrity.test.ts:1344:      // anonymous /projects create; without the isPhoneVerified() gate
  tools\src\cross_tenant_integrity.test.ts:1345:      // on the commit transition, the same anonymous caller could move
> tools\src\cross_tenant_integrity.test.ts:1346:      // draft -> committed via REST and bypass the OTP step that
> tools\src\cross_tenant_integrity.test.ts:1347:      // applyCustomerCommitPatch enforces client-side. Five Truths #2:
  tools\src\cross_tenant_integrity.test.ts:1348:      // "Anon -> Phone OTP at commit -> silent forever".
  tools\src\cross_tenant_integrity.test.ts:1349:      //
  tools\src\cross_tenant_integrity.test.ts:1350:      // Seed a draft project owned by anon uid 'alice', then have anon
  tools\src\cross_tenant_integrity.test.ts:1351:      // 'alice' try to commit it. Rule must reject because the caller 
is
  tools\src\cross_tenant_integrity.test.ts:1377:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1378:        db.doc('shops/shop_1/projects/p-anon-commit').update({
> tools\src\cross_tenant_integrity.test.ts:1379:          state: 'committed',
> tools\src\cross_tenant_integrity.test.ts:1380:          committedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1381:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1382:        }),
  tools\src\cross_tenant_integrity.test.ts:1383:      );
  tools\src\cross_tenant_integrity.test.ts:1384:    });
  tools\src\cross_tenant_integrity.test.ts:1832:  // Phase 2 — customer same-state lineItems gate: draft-only
  tools\src\cross_tenant_integrity.test.ts:1833:  // lineItems and totalAmount must only be customer-writable in draft 
state.
> tools\src\cross_tenant_integrity.test.ts:1834:  // Committed/paid/delivering projects must not accept customer 
line-item edits
  tools\src\cross_tenant_integrity.test.ts:1835:  // even when the customer matches and state does not change.
  tools\src\cross_tenant_integrity.test.ts:1836:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1837:
  tools\src\cross_tenant_integrity.test.ts:1838:  describe('Phase 2 — customer lineItems/totalAmount: draft-only 
gate', () => {
  tools\src\cross_tenant_integrity.test.ts:1882:    });
  tools\src\cross_tenant_integrity.test.ts:1883:
> tools\src\cross_tenant_integrity.test.ts:1884:    test('customer cannot update lineItems/totalAmount on own 
committed project', async () => {
  tools\src\cross_tenant_integrity.test.ts:1885:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:1886:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:1887:      await seedCustomerProject(shopId, 'p-li-committed', 'committed');
  tools\src\cross_tenant_integrity.test.ts:1888:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:1889:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1890:        db
  tools\src\cross_tenant_integrity.test.ts:1891:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1892:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:1893:          .collection('projects')
> tools\src\cross_tenant_integrity.test.ts:1894:          .doc('p-li-committed')
  tools\src\cross_tenant_integrity.test.ts:1895:          .update({
  tools\src\cross_tenant_integrity.test.ts:1896:            lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1897:            totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1898:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1942:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1943:  // Phase 2 — operator allowlist: identity immutability + 
system-field fence
> tools\src\cross_tenant_integrity.test.ts:1944:  // + committed→draft revert transition
  tools\src\cross_tenant_integrity.test.ts:1945:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1946:
  tools\src\cross_tenant_integrity.test.ts:1947:  describe('Phase 2 — operator branch: identity + allowlist + revert', 
() => {
  tools\src\cross_tenant_integrity.test.ts:1948:    test('operator cannot mutate projectId (identity field)', async () 
=> {
  tools\src\cross_tenant_integrity.test.ts:2004:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2005:          .collection('projects')
> tools\src\cross_tenant_integrity.test.ts:2006:          .doc('p2-committed')
  tools\src\cross_tenant_integrity.test.ts:2007:          .set({
  tools\src\cross_tenant_integrity.test.ts:2008:            shopId: 'shop_1',
> tools\src\cross_tenant_integrity.test.ts:2009:            projectId: 'p2-committed',
  tools\src\cross_tenant_integrity.test.ts:2010:            customerId: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:2011:            customerUid: 'cust-shop_1-uid',
> tools\src\cross_tenant_integrity.test.ts:2012:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2013:            totalAmount: 15000,
  tools\src\cross_tenant_integrity.test.ts:2014:            amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:2015:            lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:2016:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2023:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2024:          .collection('projects')
> tools\src\cross_tenant_integrity.test.ts:2025:          .doc('p2-committed')
  tools\src\cross_tenant_integrity.test.ts:2026:          .update({ state: 'paid', paidAt: new Date(), updatedAt: new 
Date() }),
  tools\src\cross_tenant_integrity.test.ts:2027:      );
  tools\src\cross_tenant_integrity.test.ts:2028:    });
  tools\src\cross_tenant_integrity.test.ts:2029:
> tools\src\cross_tenant_integrity.test.ts:2030:    test('operator can revert committed project to draft 
(ProjectOperatorRevertPatch)', async () => {
  tools\src\cross_tenant_integrity.test.ts:2031:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:2032:        await ctx
  tools\src\cross_tenant_integrity.test.ts:2033:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:2034:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2041:            customerId: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:2042:            customerUid: 'cust-shop_1-uid',
> tools\src\cross_tenant_integrity.test.ts:2043:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2044:            totalAmount: 15000,
  tools\src\cross_tenant_integrity.test.ts:2045:            amountReceivedByShop: 15000,
> tools\src\cross_tenant_integrity.test.ts:2046:            committedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2047:            lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:2048:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2049:          });
  tools\src\cross_tenant_integrity.test.ts:2050:      });
  tools\src\cross_tenant_integrity.test.ts:2058:          .update({
  tools\src\cross_tenant_integrity.test.ts:2059:            state: 'draft',
> tools\src\cross_tenant_integrity.test.ts:2060:            committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:2061:            paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:2062:            deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:2063:            closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:2064:            amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:2110:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2111:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2112:      await seedCustomerProject(shopId, 'p3-paid', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2113:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2114:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2115:        db
  tools\src\cross_tenant_integrity.test.ts:2116:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2125:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2126:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2127:      await seedCustomerProject(shopId, 'p3-deliver', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2128:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2129:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2130:        db
  tools\src\cross_tenant_integrity.test.ts:2131:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2140:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2141:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2142:      await seedCustomerProject(shopId, 'p3-close', 'committed', {
  tools\src\cross_tenant_integrity.test.ts:2143:        amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:2144:      });
  tools\src\cross_tenant_integrity.test.ts:2145:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2146:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2176:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2177:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2178:      await seedCustomerProject(shopId, 'p3-arc', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2179:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2180:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2181:        db
  tools\src\cross_tenant_integrity.test.ts:2182:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2191:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2192:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2193:      await seedCustomerProject(shopId, 'p3-pa', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2194:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2195:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2196:        db
  tools\src\cross_tenant_integrity.test.ts:2197:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2203:    });
  tools\src\cross_tenant_integrity.test.ts:2204:
> tools\src\cross_tenant_integrity.test.ts:2205:    test('customer CAN move committed → awaiting_verification (UPI 
claim)',
  tools\src\cross_tenant_integrity.test.ts:2206:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2207:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2208:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2209:      await seedCustomerProject(shopId, 'p3-upi', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2210:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2211:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2212:        db
  tools\src\cross_tenant_integrity.test.ts:2213:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2224:    });
  tools\src\cross_tenant_integrity.test.ts:2225:
> tools\src\cross_tenant_integrity.test.ts:2226:    test('customer COD: paymentMethod-only update succeeds while in 
committed',
  tools\src\cross_tenant_integrity.test.ts:2227:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2228:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2229:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2230:      await seedCustomerProject(shopId, 'p3-cod', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2231:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2232:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2233:        db
  tools\src\cross_tenant_integrity.test.ts:2234:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2244:      // The same-state COD branch only allows paymentMethod == 'cod'. 
A
  tools\src\cross_tenant_integrity.test.ts:2245:      // customer cannot self-tag UPI without going through the
> tools\src\cross_tenant_integrity.test.ts:2246:      // committed → awaiting_verification transition.
  tools\src\cross_tenant_integrity.test.ts:2247:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2248:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2249:      await seedCustomerProject(shopId, 'p3-cod-upi', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2250:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2251:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2252:        db
  tools\src\cross_tenant_integrity.test.ts:2253:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2324:    });
  tools\src\cross_tenant_integrity.test.ts:2325:
> tools\src\cross_tenant_integrity.test.ts:2326:    test('customer price acceptance: committed → negotiating 
REJECTED', async () => {
  tools\src\cross_tenant_integrity.test.ts:2327:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2328:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2329:      await seedCustomerProject(shopId, 'p3-price-committed', 
'committed');
  tools\src\cross_tenant_integrity.test.ts:2330:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2331:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2332:        db
  tools\src\cross_tenant_integrity.test.ts:2333:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2334:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:2335:          .collection('projects')
> tools\src\cross_tenant_integrity.test.ts:2336:          .doc('p3-price-committed')
  tools\src\cross_tenant_integrity.test.ts:2337:          .update({
  tools\src\cross_tenant_integrity.test.ts:2338:            state: 'negotiating',
  tools\src\cross_tenant_integrity.test.ts:2339:            lineItems: [
  tools\src\cross_tenant_integrity.test.ts:2340:              { lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, 
unitPriceInr: 1000 },
  tools\src\cross_tenant_integrity.test.ts:2367:    });
  tools\src\cross_tenant_integrity.test.ts:2368:
> tools\src\cross_tenant_integrity.test.ts:2369:    test('customer cannot mutate customerVpa same-state on committed 
project',
  tools\src\cross_tenant_integrity.test.ts:2370:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2371:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2372:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2373:      await seedCustomerProject(shopId, 'p3-vpa-committed', 
'committed');
  tools\src\cross_tenant_integrity.test.ts:2374:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2375:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2376:        db
  tools\src\cross_tenant_integrity.test.ts:2377:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2378:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:2379:          .collection('projects')
> tools\src\cross_tenant_integrity.test.ts:2380:          .doc('p3-vpa-committed')
  tools\src\cross_tenant_integrity.test.ts:2381:          .update({ customerVpa: 'sunita@okicici', updatedAt: new 
Date() }),
  tools\src\cross_tenant_integrity.test.ts:2382:      );
  tools\src\cross_tenant_integrity.test.ts:2383:    });
  tools\src\cross_tenant_integrity.test.ts:2384:
  tools\src\cross_tenant_integrity.test.ts:2385:    // ----- Branch-isolation: each target's allowlist is narrow -----
  tools\src\cross_tenant_integrity.test.ts:2386:
> tools\src\cross_tenant_integrity.test.ts:2387:    test('committed → awaiting_verification cannot mutate lineItems', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:2388:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2389:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2390:      await seedCustomerProject(shopId, 'p3-av-li', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2391:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2392:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2393:        db
  tools\src\cross_tenant_integrity.test.ts:2394:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2407:    });
  tools\src\cross_tenant_integrity.test.ts:2408:
> tools\src\cross_tenant_integrity.test.ts:2409:    test('committed → awaiting_verification cannot mutate 
totalAmount', async () => {
  tools\src\cross_tenant_integrity.test.ts:2410:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2411:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2412:      await seedCustomerProject(shopId, 'p3-av-total', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2413:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2414:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2415:        db
  tools\src\cross_tenant_integrity.test.ts:2416:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2427:    });
  tools\src\cross_tenant_integrity.test.ts:2428:
> tools\src\cross_tenant_integrity.test.ts:2429:    test('committed → awaiting_verification SUCCEEDS with 
paymentMethod + customerVpa only',
  tools\src\cross_tenant_integrity.test.ts:2430:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2431:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2432:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2433:      await seedCustomerProject(shopId, 'p3-av-min', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2434:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2435:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2436:        db
  tools\src\cross_tenant_integrity.test.ts:2437:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2448:    });
  tools\src\cross_tenant_integrity.test.ts:2449:
> tools\src\cross_tenant_integrity.test.ts:2450:    test('committed → awaiting_verification REJECTED if paymentMethod 
is cod',
  tools\src\cross_tenant_integrity.test.ts:2451:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2452:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2453:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2454:      await seedCustomerProject(shopId, 'p3-av-cod', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2455:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2456:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2457:        db
  tools\src\cross_tenant_integrity.test.ts:2458:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2468:    });
  tools\src\cross_tenant_integrity.test.ts:2469:
> tools\src\cross_tenant_integrity.test.ts:2470:    test('draft → committed cannot mutate paymentMethod', async () => {
  tools\src\cross_tenant_integrity.test.ts:2471:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2472:      const uid = `cust-${shopId}-uid`;
  tools\src\cross_tenant_integrity.test.ts:2473:      await seedCustomerProject(shopId, 'p3-c-pm', 'draft');
  tools\src\cross_tenant_integrity.test.ts:2474:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2480:          .doc('p3-c-pm')
  tools\src\cross_tenant_integrity.test.ts:2481:          .update({
> tools\src\cross_tenant_integrity.test.ts:2482:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2483:            totalAmount: 15000,
  tools\src\cross_tenant_integrity.test.ts:2484:            customerPhone: '+919876543210',
  tools\src\cross_tenant_integrity.test.ts:2485:            paymentMethod: 'upi', // smuggled — not in commit branch 
allowlist
  tools\src\cross_tenant_integrity.test.ts:2486:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2489:    });
  tools\src\cross_tenant_integrity.test.ts:2490:
> tools\src\cross_tenant_integrity.test.ts:2491:    test('draft → committed cannot mutate customerVpa', async () => {
  tools\src\cross_tenant_integrity.test.ts:2492:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2493:      const uid = `cust-${shopId}-uid`;
  tools\src\cross_tenant_integrity.test.ts:2494:      await seedCustomerProject(shopId, 'p3-c-vpa', 'draft');
  tools\src\cross_tenant_integrity.test.ts:2495:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2501:          .doc('p3-c-vpa')
  tools\src\cross_tenant_integrity.test.ts:2502:          .update({
> tools\src\cross_tenant_integrity.test.ts:2503:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2504:            totalAmount: 15000,
  tools\src\cross_tenant_integrity.test.ts:2505:            customerVpa: 'sunita@okicici', // smuggled
  tools\src\cross_tenant_integrity.test.ts:2506:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2507:          }),
  tools\src\cross_tenant_integrity.test.ts:2509:    });
  tools\src\cross_tenant_integrity.test.ts:2510:
> tools\src\cross_tenant_integrity.test.ts:2511:    test('draft → committed cannot mutate lineItems 
(server-authoritative on commit)',
  tools\src\cross_tenant_integrity.test.ts:2512:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2513:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2514:      const uid = `cust-${shopId}-uid`;
  tools\src\cross_tenant_integrity.test.ts:2515:      await seedCustomerProject(shopId, 'p3-c-li', 'draft');
  tools\src\cross_tenant_integrity.test.ts:2522:          .doc('p3-c-li')
  tools\src\cross_tenant_integrity.test.ts:2523:          .update({
> tools\src\cross_tenant_integrity.test.ts:2524:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2525:            lineItems: [{ lineItemId: 'l1', skuId: 's1', quantity: 1, 
unitPriceInr: 1 }],
  tools\src\cross_tenant_integrity.test.ts:2526:            totalAmount: 1,
  tools\src\cross_tenant_integrity.test.ts:2527:            customerPhone: '+919876543210',
  tools\src\cross_tenant_integrity.test.ts:2528:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2531:    });
  tools\src\cross_tenant_integrity.test.ts:2532:
> tools\src\cross_tenant_integrity.test.ts:2533:    test('draft → committed SUCCEEDS with the commit-branch allowlist 
exactly',
  tools\src\cross_tenant_integrity.test.ts:2534:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2535:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2536:      const uid = `cust-${shopId}-uid`;
  tools\src\cross_tenant_integrity.test.ts:2537:      await seedCustomerProject(shopId, 'p3-c-ok', 'draft');
  tools\src\cross_tenant_integrity.test.ts:2544:          .doc('p3-c-ok')
  tools\src\cross_tenant_integrity.test.ts:2545:          .update({
> tools\src\cross_tenant_integrity.test.ts:2546:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2547:            totalAmount: 15000,
  tools\src\cross_tenant_integrity.test.ts:2548:            customerPhone: '+919876543210',
  tools\src\cross_tenant_integrity.test.ts:2549:            customerDisplayName: 'Sunita',
> tools\src\cross_tenant_integrity.test.ts:2550:            committedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2551:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2552:          }),
  tools\src\cross_tenant_integrity.test.ts:2553:      );
  tools\src\cross_tenant_integrity.test.ts:2554:    });
  tools\src\cross_tenant_integrity.test.ts:2555:
> tools\src\cross_tenant_integrity.test.ts:2556:    test('committed → cancelled cannot mutate lineItems', async () => {
  tools\src\cross_tenant_integrity.test.ts:2557:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2558:      const uid = `cust-${shopId}-uid`;
  tools\src\cross_tenant_integrity.test.ts:2559:      // Seed a non-empty lineItems so the smuggled update is a real 
diff.
> tools\src\cross_tenant_integrity.test.ts:2560:      await seedCustomerProject(shopId, 'p3-x-li', 'committed', {
  tools\src\cross_tenant_integrity.test.ts:2561:        lineItems: [{ lineItemId: 'l0', skuId: 's0', quantity: 1, 
unitPriceInr: 1000 }],
  tools\src\cross_tenant_integrity.test.ts:2562:      });
  tools\src\cross_tenant_integrity.test.ts:2563:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2564:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2576:    });
  tools\src\cross_tenant_integrity.test.ts:2577:
> tools\src\cross_tenant_integrity.test.ts:2578:    test('committed → cancelled cannot mutate totalAmount', async () 
=> {
  tools\src\cross_tenant_integrity.test.ts:2579:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2580:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2581:      await seedCustomerProject(shopId, 'p3-x-total', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2582:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2583:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2584:        db
  tools\src\cross_tenant_integrity.test.ts:2585:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2595:    });
  tools\src\cross_tenant_integrity.test.ts:2596:
> tools\src\cross_tenant_integrity.test.ts:2597:    test('committed → cancelled cannot mutate paymentMethod', async () 
=> {
  tools\src\cross_tenant_integrity.test.ts:2598:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:2599:      const uid = `cust-${shopId}-uid`;
> tools\src\cross_tenant_integrity.test.ts:2600:      await seedCustomerProject(shopId, 'p3-x-pm', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2601:      const db = ctxAsCustomer(shopId, uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2602:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2603:        db
  tools\src\cross_tenant_integrity.test.ts:2604:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2637:        async () => {
  tools\src\cross_tenant_integrity.test.ts:2638:      const shopId = 'shop_1';
> tools\src\cross_tenant_integrity.test.ts:2639:      await seedCustomerProject(shopId, 'p3-op-paid-bad', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2640:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:2641:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2642:        db
  tools\src\cross_tenant_integrity.test.ts:2643:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2657:    test('operator mark-paid SUCCEEDS with matched Triple Zero', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:2658:      const shopId = 'shop_1';
> tools\src\cross_tenant_integrity.test.ts:2659:      await seedCustomerProject(shopId, 'p3-op-paid-ok', 'committed');
  tools\src\cross_tenant_integrity.test.ts:2660:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:2661:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2662:        db
  tools\src\cross_tenant_integrity.test.ts:2663:          .collection('shops')



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\models\\project_patch.dart | Select-Object -First 180" in C:\Alok\Business Projects\Almira-Project
 succeeded in 428ms:
// =============================================================================
// Project patches â€” the three partition-scoped patch types for Project writes.
//
// This file is the compile-time enforcement of PRD Standing Rule 11 and
// SAD v1.0.4 Â§9 field-partition discipline.
//
// **Critical design note â€” why three SEPARATE classes, not one sealed union:**
//
// If these were variants of a single sealed `ProjectPatch` class, a customer_app
// import of `ProjectPatch` would let the compiler accept `ProjectPatch.operator(...)`
// calls â€” which is exactly the bug we're trying to prevent. By making them three
// independent classes, the Dart import graph becomes the enforcement mechanism:
//
//   - `customer_app` imports ONLY `ProjectCustomerPatch` + `ProjectCustomerCancelPatch`
//   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
//   - Cloud Functions import ONLY `ProjectSystemPatch`
//
// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI
// (PRD I6.12 AC #3) and by the negative compilation test at
// `test/fails_to_compile/customer_app_constructs_operator_patch.dart`.
//
// The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` and
// `udhaar_ledger_patch.dart` follow the identical pattern.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

import 'line_item.dart';
import 'project.dart';

part 'project_patch.freezed.dart';

// -----------------------------------------------------------------------------
// Customer-owned patches
// -----------------------------------------------------------------------------

/// Fields the customer_app is allowed to mutate on a Project document.
///
/// Partition per SAD Â§9 v1.0.4: customer-owned = `occasion` (at creation only),
/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
@freezed
class ProjectCustomerPatch with _$ProjectCustomerPatch {
  const factory ProjectCustomerPatch({
    /// Write-once at Project creation. Attempting to change after the Project
    /// is no longer in `draft` state is rejected by the security rule.
    String? occasion,

    /// Reset to 0 by customer on project open. Monotonic â€” cannot increase
    /// from customer side (the incrementing happens via new-message Cloud
    /// Function writing to the operator's unread field, not the customer's).
    int? unreadCountForCustomer,
  }) = _ProjectCustomerPatch;

  const ProjectCustomerPatch._();

  /// Converts to a Firestore-ready map with only the non-null fields set.
  Map<String, Object?> toFirestoreMap() {
    final out = <String, Object?>{};
    if (occasion != null) out['occasion'] = occasion;
    if (unreadCountForCustomer != null) {
      out['unreadCountForCustomer'] = unreadCountForCustomer;
    }
    return out;
  }
}

/// The one cross-partition customer mutation: cancelling a draft Project.
/// Gated by a security rule that checks `resource.data.state == 'draft'`
/// (PRD I6.12 edge case #1). If the Project has advanced past draft, this
/// patch is rejected at the rule layer.
@freezed
class ProjectCustomerCancelPatch with _$ProjectCustomerCancelPatch {
  const factory ProjectCustomerCancelPatch({
    @Default(ProjectState.cancelled) ProjectState state,
  }) = _ProjectCustomerCancelPatch;

  const ProjectCustomerCancelPatch._();

  Map<String, Object?> toFirestoreMap() => <String, Object?>{
        'state': 'cancelled',
      };
}

/// The second cross-partition customer mutation: committing a draft Project.
///
/// This is the PRD C3.4 "promote-to-operator-patch" â€” the customer_app writes
/// operator-partition fields (`state`, `totalAmount`, `committedAt`,
/// `customerPhone`, `customerDisplayName`) for this ONE gated transition.
///
/// Security rule gate: `state in ['draft', 'negotiating'] &&
/// request.auth.uid == resource.data.customerUid`.
///
/// **Phase 3 (2026-04-30):** the customer commit no longer pre-sets
/// `amountReceivedByShop`. That field stays at 0 from creation through
/// commit; it only becomes nonzero when the operator confirms cash/UPI/
/// transfer received via `applyOperatorMarkPaidPatch`. Pre-setting it here
/// would disarm the Triple Zero invariant on every later checkpoint.
@freezed
class ProjectCustomerCommitPatch with _$ProjectCustomerCommitPatch {
  const factory ProjectCustomerCommitPatch({
    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
    String? customerPhone,

    /// Display name captured during the OTP flow (null if unavailable).
    String? customerDisplayName,
  }) = _ProjectCustomerCommitPatch;

  const ProjectCustomerCommitPatch._();

  /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)
  /// supplies `totalAmount` computed from line items â€” this patch does not
  /// carry it because the repo transaction reads the authoritative line items
  /// from the server snapshot, not from client state.
  Map<String, Object?> toFirestoreMap({
    required int totalAmount,
  }) {
    return <String, Object?>{
      'state': 'committed',
      // Phase 3: totalAmount is set at commit; amountReceivedByShop stays at
      // 0 until the operator confirms cash/UPI/transfer received. Setting it
      // here would disarm the Triple Zero invariant downstream.
      'totalAmount': totalAmount,
      if (customerPhone != null) 'customerPhone': customerPhone,
      if (customerDisplayName != null)
        'customerDisplayName': customerDisplayName,
    };
  }
}

/// The third cross-partition customer mutation: recording a UPI payment claim.
///
/// **Phase 3 (2026-04-30):** customer self-attestation cannot move a project to
/// `paid` without an operator confirmation or a verified PSP webhook (future).
/// The claim parks the project in `awaiting_verification`; the operator then
/// verifies and runs `applyOperatorMarkPaidPatch` to advance to `paid`.
///
/// Security rule gate (D.2 branch (3)): source state == 'committed', target
/// state == 'awaiting_verification', paymentMethod âˆˆ {upi, bank_transfer},
/// affectedKeys âŠ† {state, paymentMethod, customerVpa, updatedAt}.
@freezed
class ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {
  const factory ProjectCustomerPaymentPatch({
    /// UPI VPA the customer used (captured from the UPI intent return).
    String? customerVpa,
  }) = _ProjectCustomerPaymentPatch;

  const ProjectCustomerPaymentPatch._();

  Map<String, Object?> toFirestoreMap() {
    // Phase 3: customer self-attestation parks at awaiting_verification.
    // Operator's typed mark-paid is the only path to `paid`.
    return <String, Object?>{
      'state': 'awaiting_verification',
      'paymentMethod': 'upi',
      if (customerVpa != null) 'customerVpa': customerVpa,
    };
  }
}

/// Customer self-tags COD on a committed project.
///
/// **Phase 3 (2026-04-30):** COD is a payment-method tag only â€” state stays
/// `committed`. The project sits in the operator's queue with a "à¤¨à¤•à¤¦ â€”
/// à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤ªà¤°" badge; the operator marks paid (and increments
/// amountReceivedByShop) when cash is collected at handoff via
/// `applyOperatorMarkPaidPatch`.
///
/// Security rule gate (D.1 same-state COD branch): source state == 'committed',
/// target state == 'committed', paymentMethod == 'cod', affectedKeys âŠ†
/// {paymentMethod, updatedAt}.
@freezed
class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {
  const factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;

  const ProjectCustomerCodPatch._();

  Map<String, Object?> toFirestoreMap() {
    // Phase 3: paymentMethod-only; no state change.
    return <String, Object?>{

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -Skip 390 -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 401ms:
  /// The transaction:
  ///   1. Reads the current Project snapshot
  ///   2. Asserts state is 'draft' or 'negotiating'
  ///   3. Computes totalAmount from sum(lineItems[].quantity * unitPriceInr)
  ///   4. Sets state = 'committed' + committedAt + customerPhone/DisplayName
  ///
  /// **Phase 3 (2026-04-30):** the commit deliberately does NOT set
  /// `amountReceivedByShop`. The field stays at 0 from creation through
  /// commit; only `applyOperatorMarkPaidPatch` (run by an authenticated
  /// operator) flips it to `totalAmount`. Pre-setting here would disarm
  /// the Triple Zero invariant on every later checkpoint â€” do not
  /// reintroduce. See `docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`
  /// audit finding F1.
  ///
  /// Throws [ProjectRepoException] if the precondition fails.
  Future<void> applyCustomerCommitPatch(
    String projectId,
    ProjectCustomerCommitPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException(
          'not-found',
          'Project does not exist',
        );
      }
      final data = snap.data()!;
      final currentState = data['state'] as String?;
      if (currentState != 'draft' && currentState != 'negotiating') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot commit Project in state $currentState â€” '
              'only draft or negotiating can transition to committed',
        );
      }

      // Compute totalAmount from server-side line items (authoritative).
      final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
      if (rawItems.isEmpty) {
        throw const ProjectRepoException(
          'empty-cart',
          'Cannot commit a Project with no line items',
        );
      }
      var totalAmount = 0;
      for (final raw in rawItems) {
        final item = raw as Map<String, dynamic>;
        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
        final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;
        totalAmount += qty * price;
      }
      if (totalAmount <= 0) {
        throw ProjectRepoException(
          'zero-amount',
          'Cannot commit a Project with totalAmount=$totalAmount',
        );
      }

      final map = patch.toFirestoreMap(totalAmount: totalAmount);
      map['committedAt'] = FieldValue.serverTimestamp();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer commit patch applied: projectId=$projectId');
  }

  // ---------------------------------------------------------------------------
  // Phase 2 new methods â€” all callsites that were previously direct writes.
  // ---------------------------------------------------------------------------

  /// Creates a new draft Project document.
  ///
  /// Called only from customer_app via DraftController._createDraftProject.
  /// Returns the generated projectId (also stored as a field in the document).
  Future<String> createDraft({
    required String customerUid,
    required List<LineItem> items,
  }) async {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 352ms:
 M .remember/remember.md
 M snap_now2.png
?? .remember/ai-workflow.md
?? .remember/product-journeys.md
?? .remember/project-map.md
?? .remember/recovery-status.md
?? .remember/ui-quality-bar.md
?? .tmp-xdg/
?? CLAUDE.md
?? apps/customer_app/pubspec_overrides.yaml
?? apps/shopkeeper_app/pubspec_overrides.yaml
?? docs/reviews/.codex-phase-5a-prompt.txt
?? docs/reviews/.phase-5b-dart-cross-tenant.log
?? docs/reviews/.phase-5b-dart-test.log
?? docs/reviews/.phase-5b-full-rules.log
?? docs/reviews/.phase-5b-r2-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r2-full-rules.log
?? docs/reviews/.phase-5b-r2-verify.log
?? docs/reviews/.phase-5b-r3-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r3-full-rules.log
?? docs/reviews/.phase-5b-r3-verify.log
?? docs/reviews/.phase-5b-r4-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r4-dart-test.log
?? docs/reviews/.phase-5b-r4-full-rules.log
?? docs/reviews/.phase-5b-r4-verify.log
?? docs/reviews/.phase-5b-tdd-green.log
?? docs/reviews/.phase-5b-tdd-red.log
?? docs/reviews/codex-phase-5a-r1.md
?? docs/reviews/codex-phase-5a-r2.md
?? docs/reviews/codex-phase-5a-r3.md
?? docs/reviews/codex-phase-5b-r1.md
?? docs/reviews/codex-phase-5b-r2.md
?? docs/reviews/codex-phase-5b-r3.md
?? docs/reviews/codex-phase-5b-r4.md
?? docs/reviews/enterprise-hardening-baseline.md
?? docs/reviews/enterprise-hardening-phase-0-1-functions-lint.md
?? docs/reviews/enterprise-hardening-phase-1-security.md
?? docs/superpowers/
?? packages/lib_core/pubspec_overrides.yaml
?? snap_cards.png
?? snap_cards2.png
?? snap_clean_data.png
?? snap_final.png
?? snap_godrej.png
?? snap_godrej2.png
?? snap_issue.png
?? snap_landing.png
?? snap_landing2.png
?? snap_new.png
?? tools/.tmp-config/
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "if (Get-Command firebase -ErrorAction SilentlyContinue) { firebase --version } else { Write-Output 'no firebase cli' }" in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:52:37.316096Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1 seconds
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

 exited 1 in 1013ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path '"'.tmp-xdg').Path; firebase --version" in C:\Alok\Business Projects\Almira-Project
 succeeded in 838ms:
15.8.0

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path '"'.tmp-xdg').Path; firebase emulators:exec --only firestore \"cd tools && npm run test:rules -- --runInBand src/cross_tenant_integrity.test.ts\"" in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:52:48.324668Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.7 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:26220) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2674ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:26220) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path docs\\reviews\\.phase-5b-r4-full-rules.log -ErrorAction SilentlyContinue | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
(node:42092) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)
[36m[1mi  emulators:[22m[39m Starting emulators: firestore, storage
[36m[1mi  firestore:[22m[39m Firestore Emulator logging to [1mfirestore-debug.log[22m
[32m[1m+  firestore:[22m[39m Firestore Emulator UI websocket is running on 9150.
[36m[1mi [22m[39m Running script: [1mcd tools && npm run test:rules[22m

> yugma-dukaan-tools@0.1.0 test:rules
> tsc && jest --config jest.config.js

PASS src/cross_tenant_storage.test.ts
  Storage rules â€” voice_notes
    âˆš shop_1 operator cannot upload voice note to shop_0 path (cross-tenant) (798 ms)
    âˆš customer (phone sign-in) cannot upload voice note (operator-only path) (105 ms)
    âˆš upload to deactivated shop is rejected (lifecycle freeze) (229 ms)
    âˆš upload with wrong content type is rejected (must be audio/*) (80 ms)
    âˆš same-shop operator can upload valid voice note (no false positive) (122 ms)
  Storage rules â€” branding
    âˆš shop_1 operator cannot upload branding to shop_0 path (cross-tenant) (69 ms)
    âˆš customer (phone sign-in) cannot upload branding (operator-only path) (82 ms)
    âˆš upload to deactivated shop is rejected (lifecycle freeze) (110 ms)
    âˆš upload with wrong content type is rejected (must be image/*) (69 ms)
    âˆš same-shop operator can upload valid branding image (no false positive) (77 ms)
  Storage rules â€” unauthenticated and catch-all
    âˆš unauthenticated upload is rejected (65 ms)
    âˆš path outside /shops/* is denied (88 ms)
    âˆš branding read is public (marketing site path) (76 ms)

  console.warn
    [2026-05-01T23:48:13.374Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195546b error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:13.609Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195546d error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'update' @ L164, false for 'update' @ L187

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:13.970Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x51955473 error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:14.073Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x51955475 error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:14.166Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x51955477 error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:14.257Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x51955479 error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:14.370Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195547b error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:14.453Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195547d error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:14.553Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195547f error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:14.640Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x51955481 error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:15.093Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195548a error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, evaluation error at L326:26 for 'create' @ L326, false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:15.192Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195548d error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, evaluation error at L326:26 for 'create' @ L326, false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:15.306Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x51955490 error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, evaluation error at L326:26 for 'create' @ L326, false for 'create' @ L164, false for 'create' @ L326

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:15.490Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x51955495 error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'update' @ L164, evaluation error at L187:25 for 'update' @ L187, false for 'update' @ L164, false for 'update' @ L187

      at Logger.defaultLogHandler [as _logHandler] (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:115:57)
      at Logger.warn (../node_modules/@firebase/firestore/node_modules/@firebase/logger/src/logger.ts:206:10)
      at logWarn (../node_modules/@firebase/firestore/src/util/log.ts:69:15)
      at ClientDuplexStreamImpl.<anonymous> (../node_modules/@firebase/firestore/src/platform/node/grpc_connection.ts:310:9)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client.ts:705:18)
      at Object.onReceiveStatus (../node_modules/@grpc/grpc-js/src/client-interceptors.ts:419:48)
      at ../node_modules/@grpc/grpc-js/src/resolving-call.ts:132:24

  console.warn
    [2026-05-01T23:48:15.676Z]  @firebase/firestore: Firestore (11.10.0): GrpcConnection RPC 'Write' stream 0x5195549a error. Code: 7 Message: 7 PERMISSION_DENIED: 
    false for 'create' @ L164, false for 'create' @ L326


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs\\reviews\\.phase-5b-r4-full-rules.log -Pattern 'FAIL|PASS src/cross_tenant_integrity|Tests:' -Context 0,2 | Select-Object -Last 20" in C:\Alok\Business Projects\Almira-Project
 succeeded in 409ms:

> docs\reviews\.phase-5b-r4-full-rules.log:1001:PASS src/cross_tenant_integrity.test.ts (17.535 s)
  docs\reviews\.phase-5b-r4-full-rules.log:1002:  Cross-tenant integrity (rules.test)
  docs\reviews\.phase-5b-r4-full-rules.log:1003:    shop_1 operator → shop_0 reads
> docs\reviews\.phase-5b-r4-full-rules.log:1189:Tests:       173 passed, 173 total
  docs\reviews\.phase-5b-r4-full-rules.log:1190:Snapshots:   0 total
  docs\reviews\.phase-5b-r4-full-rules.log:1191:Time:        22.635 s



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path docs\\reviews\\codex-phase-5b-r4.md -ErrorAction SilentlyContinue | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 403ms:
OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5f2-548d-75f0-b4a1-e650cb314b90
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 382ms:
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
diff --git a/firestore.rules b/firestore.rules
index 937ca06..b7ee513 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -33,19 +33,36 @@ service cloud.firestore {
       return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
     }
 
+    // Phase 5B: defensive read of the shopId custom claim.
+    //
+    // Firestore rules `Map.foo` member-access THROWS when the key is absent
+    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
+    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
+    // /projects create rule is documented as allowing them. Returning null
+    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
+    // anonymous users instead of erroring and forcing the rule into deny.
+    // No behavior change for authenticated callers (operator + phone-OTP).
     function callerShopId() {
-      return request.auth.token.shopId;
+      return request.auth.token.get('shopId', null);
     }
 
     function callerRole() {
       return request.auth.token.role;
     }
 
-    // True when the caller either has no shopId claim (anonymous pre-OTP) or
-    // their claim matches the target shopId. Prevents authenticated users from
-    // a different shop writing into this shop's namespace.
+    // True when the caller's shopId claim matches the target shopId, OR the
+    // caller is *anonymous and* has no shopId claim (the pre-OTP customer
+    // path documented by PRD P2.1).
+    //
+    // Phase 5B r2 (Codex r1 #1): the previous form `callerShopId() == null`
+    // also passed for non-anonymous signed-in users whose token had not yet
+    // received a shopId claim (phone-OTP or Google operator pre-claim-issue),
+    // opening a cross-tenant pollution path on /projects, /chatThreads, and
+    // /decision_circles. The null-claim bypass is now gated on isAnonymous(),
+    // so non-anonymous users without a shopId claim are rejected.
     function callerShopMatchesOrUnset(shopId) {
-      return callerShopId() == null || callerShopId() == shopId;
+      return callerShopId() == shopId
+          || (isAnonymous() && callerShopId() == null);
     }
 
     function isShopMember(shopId) {
@@ -399,13 +416,48 @@ service cloud.firestore {
         // Create: customer creates draft. Anonymous or phone-verified.
         // callerShopMatchesOrUnset: anonymous users (no claim) may create;
         // authenticated users from another shop are blocked.
-        // shopIsWritable intentionally omitted to avoid an extra read that
-        // can fail for anonymous users who lack the shopId claim.
+        //
+        // Phase 5B hardening (PR #4):
+        //   1. customerId == auth.uid   â€” closes the customerUid/customerId
+        //      mismatch attack via REST API where one identity field bypassed
+        //      the partition check while the other tagged the doc to a victim.
+        //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
+        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
+        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
+        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
+        //      upiTransactionId cannot be pre-set at create â€” they belong to
+        //      operator-update or system-patch flows.
+        //   3. amountReceivedByShop IS allowed at create but constrained to
+        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
+        //      non-zero value at create is money-state pre-pollution and is
+        //      rejected; the Triple Zero invariant remains enforced at the
+        //      paid/closed state transitions in `allow update` below.
+        //   4. shopIsWritable(shopId) â€” Phase 5B r3 (Codex r2 #1).
+        //      Honours the ADR-013 lifecycle freeze for anonymous callers
+        //      too. Previously omitted on the (incorrect) premise that
+        //      shopIsWritable's internal get() required the caller's
+        //      shopId claim â€” it does not. Without this gate, an anonymous
+        //      caller could create projects in a missing or deactivated
+        //      shop, bypassing the documented write-freeze.
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && callerShopMatchesOrUnset(shopId)
+                      && shopIsWritable(shopId)
                       && request.resource.data.customerUid == request.auth.uid
-                      && request.resource.data.state == 'draft';
+                      && request.resource.data.customerId == request.auth.uid
+                      && request.resource.data.state == 'draft'
+                      && (
+                        !('amountReceivedByShop' in request.resource.data)
+                        || request.resource.data.amountReceivedByShop == 0
+                      )
+                      && request.resource.data.keys().hasOnly([
+                           'projectId', 'shopId', 'customerUid', 'customerId',
+                           'state', 'totalAmount', 'amountReceivedByShop',
+                           'lineItems', 'lineItemsCount',
+                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
+                           'occasion', 'customerDisplayName', 'customerPhone',
+                           'createdAt', 'updatedAt'
+                         ]);
 
         // Update: partitioned by identity + state machine + field restriction.
         // SEC004 fix: customer updates are now field-restricted via
@@ -495,7 +547,19 @@ service cloud.firestore {
                            //     Excludes lineItems (server-authoritative),
                            //     paymentMethod, customerVpa,
                            //     amountReceivedByShop, paidAt.
+                           //
+                           //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
+                           //     is the OTP-at-commit gate (Five Truths #2 â€”
+                           //     "Anon â†’ Phone OTP at commit â†’ silent
+                           //     forever"). Without it, an anonymous caller
+                           //     who created a draft via the Phase 5B path
+                           //     could immediately commit it via REST,
+                           //     bypassing the OTP requirement that the Dart
+                           //     applyCustomerCommitPatch enforces
+                           //     client-side. The check is defensive against
+                           //     REST clients that bypass Dart.
                            (request.resource.data.state == 'committed'
+                            && isPhoneVerified()
                             && isValidProjectStateTransition(
                                  resource.data.state,
                                  request.resource.data.state
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index f3d88f8..2598e00 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1170,6 +1170,245 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
       );
     });
+
+    // -------------------------------------------------------------------------
+    // Phase 5B â€” /projects create identity + money-state allowlist
+    //
+    // Adds three negative tests (customerId mismatch, amountReceivedByShop
+    // pre-pollution, settlement-field pre-set) and two green-path tests
+    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
+    // body â€” guards against the rule accidentally rejecting the live customer
+    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
+    // -------------------------------------------------------------------------
+
+    test('Phase 5B â€” project create rejects customerId mismatch', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p1').set({
+          projectId: 'p1',
+          shopId: 'shop_1',
+          customerUid: 'alice', // matches caller
+          customerId: 'mallory', // does NOT match caller â€” should be rejected
+          state: 'draft',
+          totalAmount: 0,
+          lineItems: [],
+          createdAt: new Date(),
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5B â€” project create rejects amountReceivedByShop != 0', async () => {
+      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs\\reviews\\codex-phase-5b-r4.md -Pattern 'findings|overall_correctness|P1|P2|incorrect|correct' -Context 0,3 | Select-Object -Last 40" in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:

> docs\reviews\codex-phase-5b-r4.md:2970:        // Fixed in response to Sprint 2.1 code review findings C1 + C2.
  docs\reviews\codex-phase-5b-r4.md:2971:        // Original implementation threw and let the coordinator re-call
  docs\reviews\codex-phase-5b-r4.md:2972:        // confirmPhoneVerification, but Firebase consumes the verification
  docs\reviews\codex-phase-5b-r4.md:2973:        // code on first use â€” a second call would fail with
> docs\reviews\codex-phase-5b-r4.md:2974:        // invalid-verification-code. The correct pattern is to extract
  docs\reviews\codex-phase-5b-r4.md:2975:        // e.credential (the already-validated PhoneAuthCredential) and
  docs\reviews\codex-phase-5b-r4.md:2976:        // call signInWithCredential with it, which signs into the
  docs\reviews\codex-phase-5b-r4.md:2977:        // existing phone-verified UID without consuming a new OTP.
> docs\reviews\codex-phase-5b-r4.md:3274://   2. Listen to real-time Firestore message stream (P2.4 AC #8)
> docs\reviews\codex-phase-5b-r4.md:3275://   3. Send text messages with optimistic UI (P2.5 AC #2, #3)
> docs\reviews\codex-phase-5b-r4.md:3276://   4. Paginate older messages â€” limit(20), infinite scroll (P2.4 AC #4)
  docs\reviews\codex-phase-5b-r4.md:3277://
  docs\reviews\codex-phase-5b-r4.md:3278:// Per Standing Rule 11:
  docs\reviews\codex-phase-5b-r4.md:3279://   - ChatThread writes via ChatThreadParticipantPatch ONLY
> docs\reviews\codex-phase-5b-r4.md:3282:// Per P2.5 AC #4:
  docs\reviews\codex-phase-5b-r4.md:3283://   - Updates Project.lastMessagePreview + lastMessageAt + 
unreadCountForShopkeeper
  docs\reviews\codex-phase-5b-r4.md:3284://   - These are system-owned fields â€” in v1 the Cloud Function handles 
them.
  docs\reviews\codex-phase-5b-r4.md:3285://     The controller writes the Message only; the Cloud Function triggers
> docs\reviews\codex-phase-5b-r4.md:7184:  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: 
update requires thread membership › shop_1 operator cannot update readByUids on shop_0 message (cross-tenant)
  docs\reviews\codex-phase-5b-r4.md:7185:
  docs\reviews\codex-phase-5b-r4.md:7186:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7187:
> docs\reviews\codex-phase-5b-r4.md:7205:  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: 
update requires thread membership › same-shop stranger (not thread owner, not operator) cannot update readByUids
  docs\reviews\codex-phase-5b-r4.md:7206:
  docs\reviews\codex-phase-5b-r4.md:7207:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7208:
> docs\reviews\codex-phase-5b-r4.md:7226:  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: 
update requires thread membership › thread owner (customerUid) can update readByUids (no false positive)
  docs\reviews\codex-phase-5b-r4.md:7227:
  docs\reviews\codex-phase-5b-r4.md:7228:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7229:
> docs\reviews\codex-phase-5b-r4.md:7247:  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: 
update requires thread membership › same-shop operator can update readByUids (no false positive)
  docs\reviews\codex-phase-5b-r4.md:7248:
  docs\reviews\codex-phase-5b-r4.md:7249:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7250:
> docs\reviews\codex-phase-5b-r4.md:7268:  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: 
field allowlist enforcement › customer cannot self-set isPhoneVerified (CF-only field)
  docs\reviews\codex-phase-5b-r4.md:7269:
  docs\reviews\codex-phase-5b-r4.md:7270:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7271:
> docs\reviews\codex-phase-5b-r4.md:7289:  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: 
field allowlist enforcement › customer cannot self-mutate previousProjectIds (CF-only field)
  docs\reviews\codex-phase-5b-r4.md:7290:
  docs\reviews\codex-phase-5b-r4.md:7291:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7292:
> docs\reviews\codex-phase-5b-r4.md:7310:  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: 
field allowlist enforcement › customer can update displayName and updatedAt (no false positive)
  docs\reviews\codex-phase-5b-r4.md:7311:
  docs\reviews\codex-phase-5b-r4.md:7312:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7313:
> docs\reviews\codex-phase-5b-r4.md:7331:  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: 
field allowlist enforcement › operator can update customer displayName (no false positive)
  docs\reviews\codex-phase-5b-r4.md:7332:
  docs\reviews\codex-phase-5b-r4.md:7333:    TypeError: fetch failed
  docs\reviews\codex-phase-5b-r4.md:7334:
> docs\reviews\codex-phase-5b-r4.md:8528:+    // path documented by PRD P2.1).
  docs\reviews\codex-phase-5b-r4.md:8529:+    //
  docs\reviews\codex-phase-5b-r4.md:8530:+    // Phase 5B r2 (Codex r1 #1): the previous form `callerShopId() == null`
  docs\reviews\codex-phase-5b-r4.md:8531:+    // also passed for non-anonymous signed-in users whose token had not yet
> docs\reviews\codex-phase-5b-r4.md:8561:+        //      too. Previously omitted on the (incorrect) premise that
  docs\reviews\codex-phase-5b-r4.md:8562:+        //      shopIsWritable's internal get() required the caller's
  docs\reviews\codex-phase-5b-r4.md:8563:+        //      shopId claim — it does not. Without this gate, an anonymous
  docs\reviews\codex-phase-5b-r4.md:8564:+        //      caller could create projects in a missing or deactivated
> docs\reviews\codex-phase-5b-r4.md:8620:+        db.doc('shops/shop_1/projects/p1').set({
> docs\reviews\codex-phase-5b-r4.md:8621:+          projectId: 'p1',
  docs\reviews\codex-phase-5b-r4.md:8622:+          shopId: 'shop_1',
  docs\reviews\codex-phase-5b-r4.md:8623:+          customerUid: 'alice', // matches caller
  docs\reviews\codex-phase-5b-r4.md:8624:+          customerId: 'mallory', // does NOT match caller — should be 
rejected
> docs\reviews\codex-phase-5b-r4.md:8644:+        db.doc('shops/shop_1/projects/p2').set({
> docs\reviews\codex-phase-5b-r4.md:8645:+          projectId: 'p2',
  docs\reviews\codex-phase-5b-r4.md:8646:+          shopId: 'shop_1',
  docs\reviews\codex-phase-5b-r4.md:8647:+          customerUid: 'alice',
  docs\reviews\codex-phase-5b-r4.md:8648:+          customerId: 'alice',
> docs\reviews\codex-phase-5b-r4.md:8671:+        db.doc('shops/shop_1/projects/p2b').set({
> docs\reviews\codex-phase-5b-r4.md:8672:+          projectId: 'p2b',
  docs\reviews\codex-phase-5b-r4.md:8673:+          shopId: 'shop_1',
  docs\reviews\codex-phase-5b-r4.md:8674:+          customerUid: 'alice',
  docs\reviews\codex-phase-5b-r4.md:8675:+          customerId: 'alice',
> docs\reviews\codex-phase-5b-r4.md:8859://   5. Anonymous users are scoped correctly
  docs\reviews\codex-phase-5b-r4.md:8860://
  docs\reviews\codex-phase-5b-r4.md:8861:// NOTE on the Dart counterpart 
(packages/lib_core/test/cross_tenant_integrity_test.dart):
  docs\reviews\codex-phase-5b-r4.md:8862://   The SAD Â§6 pseudo-code samples a Dart test using FakeFirebaseFirestore.
> docs\reviews\codex-phase-5b-r4.md:8974:        .doc('thread-p1')
  docs\reviews\codex-phase-5b-r4.md:8975:        .set({
  docs\reviews\codex-phase-5b-r4.md:8976:          shopId,
> docs\reviews\codex-phase-5b-r4.md:8977:          threadId: 'thread-p1',
  docs\reviews\codex-phase-5b-r4.md:8978:          customerUid: `cust-${shopId}-uid`,
  docs\reviews\codex-phase-5b-r4.md:8979:          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
  docs\reviews\codex-phase-5b-r4.md:8980:          unreadCountForCustomer: 0,
> docs\reviews\codex-phase-5b-r4.md:8991:        .doc('dc-p1')
  docs\reviews\codex-phase-5b-r4.md:8992:        .set({
  docs\reviews\codex-phase-5b-r4.md:8993:          shopId,
> docs\reviews\codex-phase-5b-r4.md:8994:          dcId: 'dc-p1',
  docs\reviews\codex-phase-5b-r4.md:8995:          creatorUid: `cust-${shopId}-uid`,
  docs\reviews\codex-phase-5b-r4.md:8996:          personas: [],
  docs\reviews\codex-phase-5b-r4.md:8997:          createdAt: new Date(),
> docs\reviews\codex-phase-5b-r4.md:9202:    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
  docs\reviews\codex-phase-5b-r4.md:9203:    // decisionCircleEnabled is a Remote Config flag (default: true).
  docs\reviews\codex-phase-5b-r4.md:9204:    // Check via FirebaseRemoteConfig.instance.
  docs\reviews\codex-phase-5b-r4.md:9205:    final dcEnabled = FirebaseRemoteConfig.instance
> docs\reviews\codex-phase-5b-r4.md:9252:    // (correct partition discipline). The security rule gates this.
  docs\reviews\codex-phase-5b-r4.md:9253:    //
  docs\reviews\codex-phase-5b-r4.md:9254:    // C3.2 AC #3: recompute lineItemsCount + totalAmount on every edit.
  docs\reviews\codex-phase-5b-r4.md:9255:    final totalAmount = items.fold<int>(
> docs\reviews\codex-phase-5b-r4.md:9369:> tools\src\cross_tenant_integrity.test.ts:2006:          .doc('p2-committed')
  docs\reviews\codex-phase-5b-r4.md:9370:  tools\src\cross_tenant_integrity.test.ts:2007:          .set({
  docs\reviews\codex-phase-5b-r4.md:9371:  tools\src\cross_tenant_integrity.test.ts:2008:            shopId: 'shop_1',
> docs\reviews\codex-phase-5b-r4.md:9372:> tools\src\cross_tenant_integrity.test.ts:2009:            projectId: 
'p2-committed',
  docs\reviews\codex-phase-5b-r4.md:9373:  tools\src\cross_tenant_integrity.test.ts:2010:            customerId: 
'cust-shop_1-uid',
  docs\reviews\codex-phase-5b-r4.md:9374:  tools\src\cross_tenant_integrity.test.ts:2011:            customerUid: 
'cust-shop_1-uid',
  docs\reviews\codex-phase-5b-r4.md:9375:> tools\src\cross_tenant_integrity.test.ts:2012:            state: 
'committed',
> docs\reviews\codex-phase-5b-r4.md:9382:> tools\src\cross_tenant_integrity.test.ts:2025:          .doc('p2-committed')
  docs\reviews\codex-phase-5b-r4.md:9383:  tools\src\cross_tenant_integrity.test.ts:2026:          .update({ state: 
'paid', paidAt: new Date(), updatedAt: new 
  docs\reviews\codex-phase-5b-r4.md:9384:Date() }),
  docs\reviews\codex-phase-5b-r4.md:9385:  tools\src\cross_tenant_integrity.test.ts:2027:      );
> docs\reviews\codex-phase-5b-r4.md:9882:  /// reintroduce. See 
`docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`
  docs\reviews\codex-phase-5b-r4.md:9883:  /// audit finding F1.
  docs\reviews\codex-phase-5b-r4.md:9884:  ///
  docs\reviews\codex-phase-5b-r4.md:9885:  /// Throws [ProjectRepoException] if the precondition fails.
> docs\reviews\codex-phase-5b-r4.md:10071:[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not 
work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
  docs\reviews\codex-phase-5b-r4.md:10072:[36m[1mi  emulators:[22m[39m Shutting down emulators.
  docs\reviews\codex-phase-5b-r4.md:10073:
  docs\reviews\codex-phase-5b-r4.md:10074:[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed 
and on your system PATH.
> docs\reviews\codex-phase-5b-r4.md:10080:[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not 
work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
  docs\reviews\codex-phase-5b-r4.md:10081:[36m[1mi  emulators:[22m[39m Shutting down emulators.
  docs\reviews\codex-phase-5b-r4.md:10082:
  docs\reviews\codex-phase-5b-r4.md:10083:[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed 
and on your system PATH.
> docs\reviews\codex-phase-5b-r4.md:10376:+    // path documented by PRD P2.1).
  docs\reviews\codex-phase-5b-r4.md:10377:+    //
  docs\reviews\codex-phase-5b-r4.md:10378:+    // Phase 5B r2 (Codex r1 #1): the previous form `callerShopId() == null`
  docs\reviews\codex-phase-5b-r4.md:10379:+    // also passed for non-anonymous signed-in users whose token had not yet
> docs\reviews\codex-phase-5b-r4.md:10415:+        //      too. Previously omitted on the (incorrect) premise that
  docs\reviews\codex-phase-5b-r4.md:10416:+        //      shopIsWritable's internal get() required the caller's
  docs\reviews\codex-phase-5b-r4.md:10417:+        //      shopId claim â€” it does not. Without this gate, an 
anonymous
  docs\reviews\codex-phase-5b-r4.md:10418:+        //      caller could create projects in a missing or deactivated
> docs\reviews\codex-phase-5b-r4.md:10491:+        db.doc('shops/shop_1/projects/p1').set({
> docs\reviews\codex-phase-5b-r4.md:10492:+          projectId: 'p1',
  docs\reviews\codex-phase-5b-r4.md:10493:+          shopId: 'shop_1',
  docs\reviews\codex-phase-5b-r4.md:10494:+          customerUid: 'alice', // matches caller
  docs\reviews\codex-phase-5b-r4.md:10495:+          customerId: 'mallory', // does NOT match caller â€” should be 
rejected
> docs\reviews\codex-phase-5b-r4.md:10509:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"Select-String -Path docs\\reviews\\codex-phase-5b-r4.md -Pattern 
'findings|overall_correctness|P1|P2|incorrect|correct' -Context 0,3 | Select-Object -Last 40" in C:\Alok\Business 
Projects\Almira-Project



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 380ms:
 .remember/remember.md                    |  14 ++
 firestore.rules                          |  80 +++++++++--
 snap_now2.png                            | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts | 239 +++++++++++++++++++++++++++++++
 4 files changed, 325 insertions(+), 8 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Skip 1080 -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:
      const shopId = 'shop_1';

      const brokenCondition =
        data.shopId !== undefined && data.shopId !== shopId;
      const fixedCondition = data.shopId !== shopId;

      expect(brokenCondition).toBe(false); // bug: violation silently missed
      expect(fixedCondition).toBe(true);   // fix: violation correctly detected
    });
  });

  // -------------------------------------------------------------------------
  // WS5.5 â€” 3-way isolation (shop_2 operator cannot read shop_0 or shop_1)
  // Verifies that cross-tenant denial is not a 2-shop coincidence but holds
  // for any N-th tenant. shop_2 is seeded identically to shop_0/shop_1 in
  // beforeEach so all private subcollections have at least one document.
  // -------------------------------------------------------------------------

  describe('WS5.5 â€” 3-way isolation (shop_2 â†’ shop_0 and shop_1)', () => {
    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_2 operator cannot read /shops/shop_0/%s',
      async (collection) => {
        const db = ctxAsShopOperator('shop_2').firestore();
        await assertFails(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_2 operator cannot read /shops/shop_1/%s',
      async (collection) => {
        const db = ctxAsShopOperator('shop_2').firestore();
        await assertFails(
          db.collection('shops').doc('shop_1').collection(collection).get(),
        );
      },
    );

    test('shop_2 operator can read own /shops/shop_2 doc (no false positive)', async () => {
      const db = ctxAsShopOperator('shop_2').firestore();
      await assertSucceeds(db.collection('shops').doc('shop_2').get());
    });
  });

  // -------------------------------------------------------------------------
  // Phase 1 â€” cross-tenant write hardening
  // These tests are RED against the pre-Phase-1 rules. Each asserts a write
  // that must be denied but was previously allowed due to missing guards.
  // -------------------------------------------------------------------------

  describe('Phase 1 â€” projects: cross-tenant create + ownership immutability', () => {
    test('shop_1 operator cannot create project under shop_0 (missing callerShopId check)', async () => {
      // shop_1 op has shopId:'shop_1' claim â€” they must not be able to write
      // into another shop's projects namespace even by setting shopId in data.
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(
        db.collection('shops').doc('shop_0').collection('projects').add({
          shopId: 'shop_0',
          customerUid: 'op-shop_1-owner',
          state: 'draft',
          totalAmount: 0,
          amountReceivedByShop: 0,
          lineItems: [],
          createdAt: new Date(),
        }),
      );
    });

    test('operator cannot mutate shopId on own project (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ shopId: 'shop_1', updatedAt: new Date() }),
      );
    });

    test('operator cannot mutate customerUid on own project (ownership immutability)', async () => {
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertFails(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
      );
    });

    // -------------------------------------------------------------------------
    // Phase 5B â€” /projects create identity + money-state allowlist
    //
    // Adds three negative tests (customerId mismatch, amountReceivedByShop
    // pre-pollution, settlement-field pre-set) and two green-path tests
    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
    // body â€” guards against the rule accidentally rejecting the live customer
    // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
    // -------------------------------------------------------------------------

    test('Phase 5B â€” project create rejects customerId mismatch', async () => {
      const ctx = testEnv.authenticatedContext('alice', {
        firebase: { sign_in_provider: 'anonymous' },
      });
      const db = ctx.firestore();
      await assertFails(
        db.doc('shops/shop_1/projects/p1').set({
          projectId: 'p1',
          shopId: 'shop_1',
          customerUid: 'alice', // matches caller
          customerId: 'mallory', // does NOT match caller â€” should be rejected
          state: 'draft',
          totalAmount: 0,
          lineItems: [],
          createdAt: new Date(),
          updatedAt: new Date(),
        }),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path docs packages apps functions -Recurse -File -Include *.md,*.dart,*.ts | Select-String -Pattern 'sign_in_provider|isPhoneVerified|phoneVerified|anonymous.*phone|Phone OTP|OTP-at-commit|linkWithCredential' | Select-Object -First 200 | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:53:30.520002Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
Get-ChildItem : A positional parameter cannot be found that accepts argument 'apps'.
At line:2 char:1
+ Get-ChildItem -Path docs packages apps functions -Recurse -File -Incl ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Get-ChildItem], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.GetChildItemCommand
 

 exited 1 in 467ms:
Get-ChildItem : A positional parameter cannot be found that accepts argument 'apps'.
At line:2 char:1
+ Get-ChildItem -Path docs packages apps functions -Recurse -File -Incl ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Get-ChildItem], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.GetChildItemCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path docs,packages,apps,functions -Recurse -File -Include *.md,*.dart,*.ts | Select-String -Pattern 'sign_in_provider|isPhoneVerified|phoneVerified|anonymous.*phone|Phone OTP|OTP-at-commit|linkWithCredential' | Select-Object -First 200 | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 578ms:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:366:+2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:387:+    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:428:+| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:447:+        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:458:+        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:778:+        bool isPhoneVerified
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:913:+- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1047:+### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1063:+    PUC->>FB: linkWithCredential(phoneCredential)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1069:+        FB-->>PUC: phoneVerified User (same UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1078:+    FB-->>SessionBootstrap: phoneVerified user (refresh token valid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1249:+    negotiating --> committed: C3.4 commit + Phone OTP
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1287:+| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1292:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1630:+| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1703:+| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2217:+Firebase Auth Phone OTP gives 10,000 free SMS per month on the Blaze plan (per Brief §10 + ADR-002). At one-shop scale this is plenty. As the platform grows past shop #33 (per the SAD §10 cost ceiling table) the quota becomes the **first economic ceiling** — the moment Triple Zero "ops cost = ₹0" stops being viable for phone OTP at signup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2246:+| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2268:+4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2287:+3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3773:     firebase: { sign_in_provider: 'google.com' },
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5435:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5438:    function isPhoneVerified() {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5439:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5443:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5513:          && (isAnonymous() || isPhoneVerified());
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5792:        // Create: customer creates draft. Anonymous or phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5930:      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6953:docs\reviews\codex-20260428-1806.md:1292:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7040:docs\architecture-source-of-truth.md:1026:**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7126:// PhoneUpgradeCoordinator â€” orchestrates the anonymous â†’ phone upgrade flow.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7139://   1. anonymous user tries linkWithCredential with phone credential
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7168:/// from the abandoned anonymous UID to the existing phone-verified UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7284:  /// Clean linkWithCredential. Anonymous UID is preserved.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7309:  /// Upgrade the currently-signed-in anonymous user to phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7312:  ///   1. Confirm the phone OTP via AuthProvider. If the current session
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7313:  ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7315:  ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7330:  /// `markPhoneVerified` fails after `confirmPhoneVerification` succeeds,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7339:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7348:        'upgradeAnonymousToPhone called with no signed-in user',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7353:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7359:      // Happy path: linkWithCredential preserves the UID (SAD Â§4 Flow 1).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7366:      await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7407:      await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:8306:  When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this Callable with only `sourceUid`, `destUid`, and `shopId` from `HttpsCallableStateMigrationCaller` in `packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart`. Requiring `joinToken` here makes every collision merger fail with `invalid-argument`, so affected users can no longer upgrade an anonymous session to an existing phone UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:8315:  When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this Callable with only `sourceUid`, `destUid`, and `shopId` from `HttpsCallableStateMigrationCaller` in `packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart`. Requiring `joinToken` here makes every collision merger fail with `invalid-argument`, so affected users can no longer upgrade an anonymous session to an existing phone UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:366:+2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:387:+    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:428:+| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:447:+        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:458:+        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:778:+        bool isPhoneVerified
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:913:+- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1047:+### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1063:+    PUC->>FB: linkWithCredential(phoneCredential)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1069:+        FB-->>PUC: phoneVerified User (same UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1078:+    FB-->>SessionBootstrap: phoneVerified user (refresh token valid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1249:+    negotiating --> committed: C3.4 commit + Phone OTP
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1287:+| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1292:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1630:+| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1703:+| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2217:+Firebase Auth Phone OTP gives 10,000 free SMS per month on the Blaze plan (per Brief §10 + ADR-002). At one-shop scale this is plenty. As the platform grows past shop #33 (per the SAD §10 cost ceiling table) the quota becomes the **first economic ceiling** — the moment Triple Zero "ops cost = ₹0" stops being viable for phone OTP at signup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2246:+| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2268:+4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2287:+3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:4085:     firebase: { sign_in_provider: 'google.com' },
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:8301:382-        // Create: customer creates draft. Anonymous or phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:8399:520-      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:9014:    /// Operator-owned. Set when customer enters phone OTP at commit.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:9126:_bmad-output/planning-artifacts/solution-architecture.md-656-1. **Husband does NOT need to verify his phone.** Anonymous Auth is sufficient for participation. He only needs to phone-verify if HE personally commits to a separate Project of his own. His participation in the wife's Project is read+write but not commit-authoritative — only the original `customerUid` (uid_A) can transition the Project to `committed` state. The wife is the contractual customer of record; the husband is a participating viewer/discusser.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:9144:_bmad-output/planning-artifacts/solution-architecture.md-768-- `customers/{customerUid}` — Customer profiles (anonymous + phone-verified)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:9320:_bmad-output/planning-artifacts/solution-architecture.md-3065-| Phone OTP commit ceremony | AuthProvider | If swapped to UPI-only, the OTP screen disappears entirely |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:9329:_bmad-output/planning-artifacts/solution-architecture.md-3074-- **Phone OTP at commit** (`otpAtCommitEnabled`) — R12 mitigation
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:366:+2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:387:+    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:428:+| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:447:+        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:458:+        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:778:+        bool isPhoneVerified
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:913:+- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1047:+### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1063:+    PUC->>FB: linkWithCredential(phoneCredential)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1069:+        FB-->>PUC: phoneVerified User (same UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1078:+    FB-->>SessionBootstrap: phoneVerified user (refresh token valid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1249:+    negotiating --> committed: C3.4 commit + Phone OTP
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1287:+| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1292:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1630:+| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:1703:+| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:2217:+Firebase Auth Phone OTP gives 10,000 free SMS per month on the Blaze plan (per Brief §10 + ADR-002). At one-shop scale this is plenty. As the platform grows past shop #33 (per the SAD §10 cost ceiling table) the quota becomes the **first economic ceiling** — the moment Triple Zero "ops cost = ₹0" stops being viable for phone OTP at signup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:2246:+| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:2268:+4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:2287:+3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:4111:     firebase: { sign_in_provider: 'google.com' },
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:4923:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:4926:    function isPhoneVerified() {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:4927:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:4931:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:5001:          && (isAnonymous() || isPhoneVerified());
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:5280:        // Create: customer creates draft. Anonymous or phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1919-final.md:5418:      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:370:+2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:391:+    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:432:+| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:451:+        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:462:+        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:782:+        bool isPhoneVerified
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:917:+- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1051:+### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1067:+    PUC->>FB: linkWithCredential(phoneCredential)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1073:+        FB-->>PUC: phoneVerified User (same UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1082:+    FB-->>SessionBootstrap: phoneVerified user (refresh token valid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1253:+    negotiating --> committed: C3.4 commit + Phone OTP
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1291:+| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1296:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1634:+| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:1707:+| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:2221:+Firebase Auth Phone OTP gives 10,000 free SMS per month on the Blaze plan (per Brief §10 + ADR-002). At one-shop scale this is plenty. As the platform grows past shop #33 (per the SAD §10 cost ceiling table) the quota becomes the **first economic ceiling** — the moment Triple Zero "ops cost = ₹0" stops being viable for phone OTP at signup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:2250:+| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:2272:+4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:2291:+3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:4143:     firebase: { sign_in_provider: 'google.com' },
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:6728:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:6731:    function isPhoneVerified() {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:6732:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:6736:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1933-clean.md:6806:          && (isAnonymous() || isPhoneVerified());
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:375:+2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:396:+    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:437:+| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:456:+        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:467:+        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:787:+        bool isPhoneVerified
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:922:+- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1056:+### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1072:+    PUC->>FB: linkWithCredential(phoneCredential)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1078:+        FB-->>PUC: phoneVerified User (same UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1087:+    FB-->>SessionBootstrap: phoneVerified user (refresh token valid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1258:+    negotiating --> committed: C3.4 commit + Phone OTP
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1296:+| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1301:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1639:+| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:1712:+| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:2226:+Firebase Auth Phone OTP gives 10,000 free SMS per month on the Blaze plan (per Brief §10 + ADR-002). At one-shop scale this is plenty. As the platform grows past shop #33 (per the SAD §10 cost ceiling table) the quota becomes the **first economic ceiling** — the moment Triple Zero "ops cost = ₹0" stops being viable for phone OTP at signup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:2255:+| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:2277:+4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:2296:+3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:4159:     firebase: { sign_in_provider: 'google.com' },
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:5806:     firebase: { sign_in_provider: 'google.com' },
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:6928:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:6931:    function isPhoneVerified() {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:6932:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:6936:      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:7006:          && (isAnonymous() || isPhoneVerified());
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:7285:        // Create: customer creates draft. Anonymous or phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:7423:      // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9218:// PhoneUpgradeCoordinator â€” orchestrates the anonymous â†’ phone upgrade flow.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9231://   1. anonymous user tries linkWithCredential with phone credential
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9260:/// from the abandoned anonymous UID to the existing phone-verified UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9376:  /// Clean linkWithCredential. Anonymous UID is preserved.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9401:  /// Upgrade the currently-signed-in anonymous user to phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9404:  ///   1. Confirm the phone OTP via AuthProvider. If the current session
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9405:  ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9407:  ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9422:  /// `markPhoneVerified` fails after `confirmPhoneVerification` succeeds,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9431:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9440:        'upgradeAnonymousToPhone called with no signed-in user',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9445:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9451:      // Happy path: linkWithCredential preserves the UID (SAD Â§4 Flow 1).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9458:      await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1937-pass.md:9499:      await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:375:+2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:396:+    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:437:+| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:456:+        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:467:+        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:787:+        bool isPhoneVerified
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:922:+- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1056:+### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1072:+    PUC->>FB: linkWithCredential(phoneCredential)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1078:+        FB-->>PUC: phoneVerified User (same UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1087:+    FB-->>SessionBootstrap: phoneVerified user (refresh token valid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1258:+    negotiating --> committed: C3.4 commit + Phone OTP
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1296:+| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1301:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1639:+| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:1712:+| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:2226:+Firebase Auth Phone OTP gives 10,000 free SMS per month on the Blaze plan (per Brief §10 + ADR-002). At one-shop scale this is plenty. As the platform grows past shop #33 (per the SAD §10 cost ceiling table) the quota becomes the **first economic ceiling** — the moment Triple Zero "ops cost = ₹0" stops being viable for phone OTP at signup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:2255:+| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:2277:+4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:2296:+3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:4165:     firebase: { sign_in_provider: 'google.com' },
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:6623:// PhoneUpgradeCoordinator â€” orchestrates the anonymous â†’ phone upgrade flow.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:6636://   1. anonymous user tries linkWithCredential with phone credential
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:6665:/// from the abandoned anonymous UID to the existing phone-verified UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:6781:  /// Clean linkWithCredential. Anonymous UID is preserved.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:6806:  /// Upgrade the currently-signed-in anonymous user to phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1942-p3.md:6809:  ///   1. Confirm the phone OTP via AuthProvider. If the current session

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path . -Recurse -File -Include *.md,*.html,*.txt,*.js,*.ts | Select-String -Pattern 'Map.get\\(|rules.Map|member-access|missing.*field|absent.*field' | Select-Object -First 100 | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line)" }' in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:54:41.124639Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 4.1 seconds
Output:
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\references\quality-scan-sanctum-architecture.md:38:- Capability files missing frontmatter fields
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-module-builder\references\validate-module.md:26:This checks: module structure (setup skill or standalone), module.yaml completeness, CSV integrity (missing entries, orphans, duplicate menu codes, broken before/after references, missing required fields). For standalone modules, it also verifies the presence of module-setup.md and merge scripts.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-sprint-status\workflow.md:232:<template-output>error = "Missing required field(s): {{missing_fields}}"</template-output>
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-sprint-status\workflow.md:233:<template-output>suggestion = "Re-run sprint-planning or add missing fields manually"</template-output>
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:13782:    34:40:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> k
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:13801:    133:136:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> k
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:21338:    290:293:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:21584:    26:29:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> g
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:26018:    18:21:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> accept
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:28834:    14:17:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> e
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42516:    1:2:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):191:191 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42517:    3:8:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):192:192 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42518:    9:16:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):194:194 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42520:    17:19:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):194 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42521:    20:26:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):196:196 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:49096:    4:7:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:49101:    20:23:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:156416:    50:50:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> inflate
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:158043:    5:11:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:158051:    2:8:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> c
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:158060:    5:11:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> d
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:176514:    91:94:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> j
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:179855:    72:75:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> e
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:185156:    25:30:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:185167:    42:47:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191588:    10:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191592:    27:30:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191661:    273:276:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191706:    9:12:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218617:    10:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218621:    27:30:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218709:    273:276:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218776:    9:12:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:224757:    16:19:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> registerOnMeasurementEventListener
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225489:    60:66:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> run
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225508:    96:101:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> run
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225552:    213:216:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> run
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225702:    612:615:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225989:    234:234:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:226013:    300:300:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:226031:    12:15:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> w
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:229118:    40:43:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> u
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:233999:    14:19:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> D
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234005:    8:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> E
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234462:    51:56:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> G
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234473:    35:40:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> H
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234481:    8:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> I
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234489:    7:16:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> J
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234492:    17:20:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> J
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234495:    32:35:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> J
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234500:    7:15:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234503:    16:19:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234519:    7:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234545:    10:18:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> x
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246540:    12:18:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246553:    35:40:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246557:    41:44:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246562:    55:58:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246582:    118:123:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246586:    124:127:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246600:    158:163:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246604:    164:167:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246632:    275:280:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246636:    281:284:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246879:    68:74:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> y
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246895:    103:108:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> y
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248537:    6:6:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> <init>
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248558:    59:62:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248566:    99:102:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248602:    82:85:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248618:    168:171:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:267006:    11:14:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> e
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:267025:    15:18:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> f
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:317248:    23:23:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> then
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:320978:    7:15:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354929:    1:2:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):207:207 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354930:    3:8:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):208:208 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354931:    9:16:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):210:210 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354933:    17:19:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):210 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354934:    20:26:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):212:212 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:417250:    1:9:java.lang.Object com.google.common.collect.ForwardingMap.get(java.lang.Object):104:104 -> g
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:417251:    15:22:java.util.List androidx.media3.datasource.DefaultHttpDataSource$NullFilteringHeadersMap.get(java.lang.Object):871:871 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:417252:    15:22:java.lang.Object androidx.media3.datasource.DefaultHttpDataSource$NullFilteringHeadersMap.get(java.lang.Object):850 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\seeds.txt:5903:com.google.firestore.v1.BatchGetDocumentsResponse: int MISSING_FIELD_NUMBER
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\seeds.txt:6123:com.google.firestore.v1.DocumentTransform$FieldTransform: int APPEND_MISSING_ELEMENTS_FIELD_NUMBER
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:8619:    public java.util.List getMissingFields()
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:13833:androidx.media3.exoplayer.smoothstreaming.manifest.SsManifestParser$MissingFieldException
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:33127:    public java.util.List getMissingFields()
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:47727:    public final java.util.List missingFields
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:65131:    public final java.util.List missingFields
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@astrojs\markdown-remark\dist\rehype-images.js:12:          const index = imageOccurrenceMap.get(node.properties.src) || 0;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@astrojs\prism\dist\highlighter.js:16:    ensureLoaded(languageMap.get(lang));
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\config\config-chain.js:386:      let nameMap = map.get(fnKey);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\config\config-chain.js:391:      let desc = nameMap.get(item.name);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\config\config-descriptors.js:176:    let nameMap = map.get(item.value);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\transformation\file\file.js:103:    return this._map.get(key);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\transformation\plugin-pass.js:27:    return this._map.get(key);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\generator\lib\node\index.js:30:    _nodes.generatorInfosMap.get(type)[2] = func;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\generator\lib\buffer.js:59:        const resultMap = _map.get();
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\generator\lib\printer.js:363:    const nodeInfo = _nodes.generatorInfosMap.get(type);
Select-String : The file C:\Alok\Business 
Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html cannot be read: Access to the 
path 'C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html' is 
denied.
At line:2 char:77
+ ... *.js,*.ts | Select-String -Pattern 'Map.get\(|rules.Map|member-access ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 4086ms:
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-agent-builder\references\quality-scan-sanctum-architecture.md:38:- Capability files missing frontmatter fields
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-module-builder\references\validate-module.md:26:This checks: module structure (setup skill or standalone), module.yaml completeness, CSV integrity (missing entries, orphans, duplicate menu codes, broken before/after references, missing required fields). For standalone modules, it also verifies the presence of module-setup.md and merge scripts.
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-sprint-status\workflow.md:232:<template-output>error = "Missing required field(s): {{missing_fields}}"</template-output>
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-sprint-status\workflow.md:233:<template-output>suggestion = "Re-run sprint-planning or add missing fields manually"</template-output>
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:13782:    34:40:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> k
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:13801:    133:136:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> k
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:21338:    290:293:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:21584:    26:29:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> g
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:26018:    18:21:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> accept
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:28834:    14:17:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> e
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42516:    1:2:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):191:191 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42517:    3:8:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):192:192 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42518:    9:16:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):194:194 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42520:    17:19:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):194 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:42521:    20:26:java.lang.Object androidx.datastore.preferences.protobuf.SmallSortedMap.get(java.lang.Object):196:196 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:49096:    4:7:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:49101:    20:23:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:156416:    50:50:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> inflate
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:158043:    5:11:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:158051:    2:8:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> c
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:158060:    5:11:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> d
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:176514:    91:94:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> j
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:179855:    72:75:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> e
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:185156:    25:30:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:185167:    42:47:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191588:    10:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191592:    27:30:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191661:    273:276:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:191706:    9:12:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218617:    10:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218621:    27:30:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218709:    273:276:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:218776:    9:12:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:224757:    16:19:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> registerOnMeasurementEventListener
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225489:    60:66:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> run
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225508:    96:101:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> run
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225552:    213:216:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> run
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225702:    612:615:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:225989:    234:234:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:226013:    300:300:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:226031:    12:15:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> w
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:229118:    40:43:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> u
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:233999:    14:19:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> D
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234005:    8:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> E
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234462:    51:56:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> G
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234473:    35:40:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> H
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234481:    8:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> I
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234489:    7:16:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> J
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234492:    17:20:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> J
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234495:    32:35:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> J
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234500:    7:15:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234503:    16:19:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> K
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234519:    7:13:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:234545:    10:18:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> x
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246540:    12:18:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246553:    35:40:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246557:    41:44:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246562:    55:58:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246582:    118:123:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246586:    124:127:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246600:    158:163:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246604:    164:167:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246632:    275:280:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246636:    281:284:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> v
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246879:    68:74:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> y
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:246895:    103:108:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> y
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248537:    6:6:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> <init>
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248558:    59:62:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248566:    99:102:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> a
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248602:    82:85:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:248618:    168:171:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> b
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:267006:    11:14:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> e
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:267025:    15:18:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> f
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:317248:    23:23:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> then
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:320978:    7:15:java.lang.Object androidx.collection.SimpleArrayMap.get(java.lang.Object):369:369 -> zza
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354929:    1:2:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):207:207 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354930:    3:8:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):208:208 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354931:    9:16:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):210:210 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354933:    17:19:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):210 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:354934:    20:26:java.lang.Object com.google.protobuf.SmallSortedMap.get(java.lang.Object):212:212 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:417250:    1:9:java.lang.Object com.google.common.collect.ForwardingMap.get(java.lang.Object):104:104 -> g
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:417251:    15:22:java.util.List androidx.media3.datasource.DefaultHttpDataSource$NullFilteringHeadersMap.get(java.lang.Object):871:871 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\mapping.txt:417252:    15:22:java.lang.Object androidx.media3.datasource.DefaultHttpDataSource$NullFilteringHeadersMap.get(java.lang.Object):850 -> get
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\seeds.txt:5903:com.google.firestore.v1.BatchGetDocumentsResponse: int MISSING_FIELD_NUMBER
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\seeds.txt:6123:com.google.firestore.v1.DocumentTransform$FieldTransform: int APPEND_MISSING_ELEMENTS_FIELD_NUMBER
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:8619:    public java.util.List getMissingFields()
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:13833:androidx.media3.exoplayer.smoothstreaming.manifest.SsManifestParser$MissingFieldException
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:33127:    public java.util.List getMissingFields()
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:47727:    public final java.util.List missingFields
C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\app\outputs\mapping\release\usage.txt:65131:    public final java.util.List missingFields
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@astrojs\markdown-remark\dist\rehype-images.js:12:          const index = imageOccurrenceMap.get(node.properties.src) || 0;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@astrojs\prism\dist\highlighter.js:16:    ensureLoaded(languageMap.get(lang));
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\config\config-chain.js:386:      let nameMap = map.get(fnKey);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\config\config-chain.js:391:      let desc = nameMap.get(item.name);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\config\config-descriptors.js:176:    let nameMap = map.get(item.value);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\transformation\file\file.js:103:    return this._map.get(key);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\core\lib\transformation\plugin-pass.js:27:    return this._map.get(key);
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\generator\lib\node\index.js:30:    _nodes.generatorInfosMap.get(type)[2] = func;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\generator\lib\buffer.js:59:        const resultMap = _map.get();
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\@babel\generator\lib\printer.js:363:    const nodeInfo = _nodes.generatorInfosMap.get(type);
Select-String : The file C:\Alok\Business 
Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html cannot be read: Access to the 
path 'C:\Alok\Business Projects\Almira-Project\apps\customer_app\build\reports\problems\problems-report.html' is 
denied.
At line:2 char:77
+ ... *.js,*.ts | Select-String -Pattern 'Map.get\(|rules.Map|member-access ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ArgumentException
    + FullyQualifiedErrorId : ProcessingFile,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path docs\\architecture-source-of-truth.md -ErrorAction SilentlyContinue | Select-Object -Skip 900 -First 160" in C:\Alok\Business Projects\Almira-Project
 succeeded in 422ms:
    end
```

### 8.7 Shop deactivation sweep (DPDP â€” ADR-013)

```mermaid
sequenceDiagram
    participant Bhaiya as Sunil-bhaiya
    participant SApp as shopkeeper_app
    participant FS as Firestore
    participant Sweep as shopDeactivationSweep CF (daily 02:00 IST)

    Bhaiya->>SApp: 3-tap deactivation flow (S4.19)
    SApp->>FS: write /shops/{shopId} shopLifecycle='deactivating'
    Note over FS: shopIsWritable() now returns false<br/>All app writes frozen
    
    Note right of Sweep: Day +1 (24h grace per code,<br/>SAD says 30 days â€” drift Â§15.1.D)
    Sweep->>FS: query shops where shopLifecycle='deactivating'
    Sweep->>FS: update shopLifecycle='purgeScheduled', purgeScheduledAt=now
    
    Note right of Sweep: Day +180 (DPDP retention)
    Sweep->>FS: query shops where shopLifecycle='purgeScheduled' AND now > purgeScheduledAt+180d
    Sweep->>FS: anonymize 7 PII fields (shopName, ownerName, â€¦) â†’ '[purged]'
    Sweep->>FS: shopLifecycle='purged'
    Sweep->>FS: audit /system/deactivation_sweeps/history/{auto}
    Note over Sweep: SAD says path is system/dpdp_purge_audit â€” drift Â§15.2.G<br/>NO bilingual FCM notification â€” drift Â§15.1.E
```

### 8.8 Udhaar reminder cycle (S4.10 + ADR-010 RBI guardrails)

```mermaid
sequenceDiagram
    participant Bhaiya as Sunil-bhaiya
    participant SApp as shopkeeper_app
    participant FS as Firestore
    participant Rem as sendUdhaarReminder CF (daily 09:00 IST)
    participant FCM as FCM

    Bhaiya->>SApp: Open udhaarLedger entry, toggle "à¤¯à¤¾à¤¦ à¤¦à¤¿à¤²à¤¾à¤Šà¤?"
    SApp->>FS: UdhaarLedgerOperatorPatch{<br/>reminderOptInByBhaiya=true,<br/>reminderCadenceDays=14<br/>}
    Note over FS: Rule layer asserts cadence in [7,30],<br/>countLifetime â‰¤ 3
    
    Rem->>FS: query udhaarLedger where reminderOptInByBhaiya=true AND closedAt=null
    loop per ledger
        Rem->>Rem: lastSentAt + cadenceDays > now? skip
        Rem->>Rem: countLifetime >= 3? skip
        Rem->>FCM: send Hindi reminder
        Note over Rem,FCM: Currently Romanized "udhaar baaki hai"<br/>NOT Devanagari â€” drift Â§15.2.H
        Rem->>FS: increment reminderCountLifetime, update lastSentAt
        Rem->>FS: audit /system/udhaar_reminders/history/{auto}
    end
```

### 8.9 Marketing site rebuild

```mermaid
flowchart LR
    Theme["theme/current write<br/>(bhaiya edit)"]
    Trigger["triggerMarketingRebuild CF"]
    Debounce["debounce<br/>system/marketing_builds"]
    Dispatch["GitHub workflow_dispatch<br/>(GITHUB_PAT secret)"]
    CIM["ci-marketing.yml"]
    Validate["Validate shop_id regex<br/>^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$"]
    Build["astro build<br/>+ build-time Firestore fetch"]
    Size["size check<br/>warn if >100KB"]
    Deploy["FirebaseExtended/<br/>action-hosting-deploy"]
    Live["sunil-trading-company.<br/>yugmalabs.ai"]

    Theme --> Trigger --> Debounce --> Dispatch --> CIM
    CIM --> Validate --> Build --> Size --> Deploy --> Live

    Cron["Cron 02:00 IST<br/>30 20 * * *"] --> CIM
    PR["PR / push<br/>apps/marketing_site/**"] --> CIM
```

### 8.10 Project state machine

```mermaid
stateDiagram-v2
    [*] --> draft: Customer adds first SKU
    draft --> draft: edit lineItems
    draft --> negotiating: Customer / bhaiya msg
    negotiating --> committed: C3.4 commit + Phone OTP
    committed --> paid: C3.5 UPI / COD / bank / udhaar
    paid --> delivering: bhaiya marks dispatched
    delivering --> closed: Customer confirms delivery
    delivering --> awaitingVerification: udhaar partial pay
    awaitingVerification --> closed
    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
    negotiating --> cancelled: bhaiya
    committed --> cancelled: bhaiya only
    
    note right of committed: Phase 3: amountReceivedByShop = 0<br/>flips to totalAmount inside<br/>applyOperatorMarkPaidPatch (operator)
```

### 8.11 Shop lifecycle

```mermaid
stateDiagram-v2
    [*] --> active: Shop created
    active --> deactivating: bhaiya 3-tap deactivation (S4.19)
    deactivating --> purgeScheduled: sweep CF, +24h grace
    purgeScheduled --> purged: sweep CF, +180d retention, PII anonymized
    purged --> [*]
    
    note right of active: shopIsWritable() == true<br/>(only state where writes allowed)
    note left of deactivating: SAD vocabulary differs:<br/>active|deactivating|deactivated|<br/>retained_for_dpdp|purge_scheduled<br/>(drift Â§15.2.F)
```

---

## 9. Cross-cutting concerns

### 9.1 Authentication & authorization

**Three-tier model** (ADR-002):

| Tier | Provider | Used by | Persistence |
|---|---|---|---|
| 0 â€” Anonymous | Firebase Anonymous | Customer browse + DC | Refresh token |
| 1 â€” Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
| 2 â€” Google | Google Sign-In | Shopkeeper ops | Google session |

**Custom claims** issued by the `signupNewOperator` Cloud Function â€” **which does not exist yet**. Operators are seeded manually via Firebase Auth console; this is a v1 ops gap (Â§15.2.L).

**Anonymous â†’ Phone UID merger (I6.2)** â€” `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** â€” preserves adapter swap option.

**Crashlytics user identifier** is the UID, never the phone (DPDP minimization at `session_bootstrap.dart:135`).

### 9.2 Multi-tenancy isolation â€” the crown jewel

The cross-tenant integrity test runs on **every PR with no path filter** (`ci-cross-tenant-test.yml` â€” ADR-012). It is the only workflow with this property. Three jobs:

1. **TS rules test** (`tools/src/cross_tenant_integrity.test.ts`) against Firebase emulator with the real `firestore.rules` loaded. Asserts `shop_1` operator cannot read/write across to `shop_0` (4 collection types each), all 8 forbidden udhaar fields rejected, default-deny verified, lifecycle freeze verified across `deactivating|purge_scheduled|purged`, feedback partition verified.
2. **Dart shape test** (`packages/lib_core/test/cross_tenant_integrity_test.dart`) against `FakeFirebaseFirestore`. Asserts every model carries `shopId`, `Shop.isWritable` only `'active'`, `Project.zeroCommissionSatisfied` invariant, the 3 patch classes emit only their owned fields, RBI guardrails on UdhaarLedger.
3. **`tools/audit_project_patch_imports.sh`** asserts customer_app imports nothing that constructs operator/system patches (Standing Rule 11).

**Synthetic shop_0 seeder (`tools/src/seed_synthetic_shop_0.ts`) is NOT invoked in CI** â€” the TS test uses inline `beforeEach` seeding instead. Two seed paths exist; refactor deferred (drift Â§15.3.A).

**`multiTenantAudit` Cloud Function** runs weekly Sunday 03:00 IST and flags `shopId_mismatch | shop_0_missing | shop_0_mutated` to `system/audit_results/{date}/summary`. **No paging â€” just dashboard signal.**

### 9.3 Feature flags (Remote Config + Firestore real-time)

Per ADR-007 v1.0.4, flags are split across two stores:

**Remote Config (slow-changing, cosmetic â€” 12h cache acceptable):**
`auth_provider_strategy`, `comms_channel_strategy`, `media_store_strategy`, `default_locale`, `decision_circle_enabled`, `otp_at_commit_enabled`, `in_app_chat_enabled`, `elder_tier_enabled`, `golden_hour_photo_enabled`, `join_decision_circle_enabled`, `kill_switch_active`, `cloudinary_uploads_blocked`, `firestore_writes_blocked`, `cloudinary_cloud_name`. Defaults registered in `RemoteConfigLoader._defaults`; refresh `minimumFetchInterval: 1h`, `fetchTimeout: 10s`.

**Firestore real-time at `/shops/{shopId}/featureFlags/runtime` (billable / safety-critical â€” <5s propagation):**
`killSwitchActive`, `cloudinaryUploadsBlocked`, `firestoreWritesBlocked`, `authProviderStrategy`, `commsChannelStrategy`, `mediaStoreStrategy`, `otpAtCommitEnabled`, plus `updatedAt` and `updatedByUid` for audit. Watched by `KillSwitchListener` via `onSnapshot` with documented fail-open-on-transient-error posture.

**Two flags are duplicated across both stores** (`commsChannelStrategy`, `otpAtCommitEnabled`) without codified precedence. **`guest_mode_enabled` is consumed at `apps/customer_app/lib/features/pariwar/persona_toggle.dart:131,297` but is NOT declared in the canonical `FeatureFlags` constants registry** â€” easy to typo (drift Â§15.2.I).

### 9.4 Observability

**Stack: Firebase suite only.** Sentry, OpenTelemetry, PostHog, GrowthBook are all absent (the agency-floor stack is not present here â€” and is not appropriate for the free-features-only constraint anyway).

`Observability.initialize()` in `lib_core/observability/observability.dart` wires:
- Crashlytics: `FlutterError.onError`, `PlatformDispatcher.instance.onError`, background `Isolate.current.addErrorListener`
- Performance + Analytics + Crashlytics collection toggled OFF in `kDebugMode`

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\customer_repo.dart | Select-Object -First 260" in C:\Alok\Business Projects\Almira-Project
 succeeded in 423ms:
// =============================================================================
// CustomerRepo â€” Firestore access for /shops/{shopId}/customers/{customerId}.
//
// Sprint 2.1 scope: the minimum write surface needed by the phone-upgrade
// coordinator (I6.2). Full customer-owned / operator-owned partition
// discipline consistent with Standing Rule 11 lands in Sprint 4 when
// customer-written fields (occasion, preferences) start appearing.
//
// For Sprint 2, this repo exposes only the system-owned writes that the
// upgrade flow needs:
//   - createAnonymous(uid) â€” first-time anonymous customer doc creation
//   - markPhoneVerified(uid, phoneE164) â€” upgrade stamp per PRD I6.2 AC #3
//   - markForCleanup(uid) â€” orphan marker for PRD I6.2 AC #4 collision path
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/customer.dart';
import '../shop_id_provider.dart';

class CustomerRepoException implements Exception {
  const CustomerRepoException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'CustomerRepoException($code): $message';
}

class CustomerRepo {
  CustomerRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  static final Logger _log = Logger('CustomerRepo');

  CollectionReference<Map<String, dynamic>> _collection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('customers');

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  Future<Customer?> getByUid(String uid) async {
    final snap = await _collection().doc(uid).get();
    if (!snap.exists) return null;
    return Customer.fromJson(<String, dynamic>{
      ...snap.data()!,
      'customerId': uid,
    });
  }

  Stream<Customer?> watchByUid(String uid) =>
      _collection().doc(uid).snapshots().map((snap) {
        if (!snap.exists) return null;
        return Customer.fromJson(<String, dynamic>{
          ...snap.data()!,
          'customerId': uid,
        });
      });

  // ---------------------------------------------------------------------------
  // System writes (upgrade flow only â€” not user-initiated)
  // ---------------------------------------------------------------------------

  /// Create a minimal customer document on first anonymous sign-in.
  ///
  /// Truly idempotent â€” wraps the write in a Firestore transaction that
  /// first checks if the document exists. If it exists, no write happens
  /// at all. If it doesn't exist, the fields below are written with
  /// server timestamp `createdAt`.
  ///
  /// **Why a transaction:** a naive `set(..., merge: true)` with
  /// `FieldValue.serverTimestamp()` would overwrite `createdAt` on every
  /// retry because Firestore regenerates the timestamp on every merge
  /// regardless of field existence. This was flagged as finding B3 in
  /// the Sprint 2.1 code review.
  Future<void> createAnonymous(String uid) async {
    final ref = _collection().doc(uid);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (snap.exists) {
        // Already created â€” do nothing. createdAt is preserved verbatim.
        return;
      }
      txn.set(ref, <String, Object?>{
        'customerId': uid,
        'shopId': _shopIdProvider.shopId,
        'isPhoneVerified': false,
        'previousProjectIds': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
    _log.info('createAnonymous uid=$uid');
  }

  /// Mark a customer as phone-verified with E.164 phone number.
  ///
  /// Called by PhoneUpgradeCoordinator after a successful
  /// `linkWithCredential` on the Firebase Auth side per PRD I6.2 AC #3.
  /// Uses server timestamp for `phoneVerifiedAt` so the value is
  /// authoritative regardless of clock skew.
  Future<void> markPhoneVerified(String uid, String phoneE164) async {
    await _collection().doc(uid).set(
      <String, Object?>{
        'isPhoneVerified': true,
        'phoneNumber': phoneE164,
        'phoneVerifiedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
  }

  /// Mark an anonymous customer document as orphaned after a phone-upgrade
  /// collision. The `cleanupAfter` timestamp is written so a periodic
  /// Cloud Function sweep can hard-delete it after a safe retention window.
  ///
  /// Per PRD I6.2 AC #4: when `linkWithCredential` fails with
  /// `credential-already-in-use`, the caller signs into the existing
  /// phone-verified UID, migrates state via a one-shot Cloud Function,
  /// and calls this method on the orphaned anonymous UID.
  Future<void> markForCleanup(String uid) async {
    await _collection().doc(uid).set(
      <String, Object?>{
        'isAbandoned': true,
        'abandonedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    _log.info('markForCleanup uid=$uid');
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if ($i -ge 56 -and $i -le 66) { '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:
  56:     //
  57:     // Phase 5B r2 (Codex r1 #1): the previous form `callerShopId() == null`
  58:     // also passed for non-anonymous signed-in users whose token had not yet
  59:     // received a shopId claim (phone-OTP or Google operator pre-claim-issue),
  60:     // opening a cross-tenant pollution path on /projects, /chatThreads, and
  61:     // /decision_circles. The null-claim bypass is now gated on isAnonymous(),
  62:     // so non-anonymous users without a shopId claim are rejected.
  63:     function callerShopMatchesOrUnset(shopId) {
  64:       return callerShopId() == shopId
  65:           || (isAnonymous() && callerShopId() == null);
  66:     }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path tools\\src -File | Select-String -Pattern 'shopLifecycle' -Context 2,2; Get-ChildItem -Path functions\\src -Recurse -File -Include *.ts | Select-String -Pattern 'shopLifecycle' -Context 2,2" in C:\Alok\Business Projects\Almira-Project
 succeeded in 536ms:

  tools\src\cross_tenant_integrity.test.ts:63:
  tools\src\cross_tenant_integrity.test.ts:64:    for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
> tools\src\cross_tenant_integrity.test.ts:65:      // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default 
state.
  tools\src\cross_tenant_integrity.test.ts:66:      await db.collection('shops').doc(shopId).set({
  tools\src\cross_tenant_integrity.test.ts:67:        shopId,
  tools\src\cross_tenant_integrity.test.ts:68:        brandName: `Synthetic Shop ${shopId}`,
  tools\src\cross_tenant_integrity.test.ts:69:        ownerUid: `op-${shopId}-owner`,
> tools\src\cross_tenant_integrity.test.ts:70:        shopLifecycle: 'active',
> tools\src\cross_tenant_integrity.test.ts:71:        shopLifecycleChangedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:72:      });
  tools\src\cross_tenant_integrity.test.ts:73:
  tools\src\cross_tenant_integrity.test.ts:319:}
  tools\src\cross_tenant_integrity.test.ts:320:
> tools\src\cross_tenant_integrity.test.ts:321:async function setShopLifecycle(
  tools\src\cross_tenant_integrity.test.ts:322:  shopId: string,
  tools\src\cross_tenant_integrity.test.ts:323:  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
  tools\src\cross_tenant_integrity.test.ts:328:      .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:329:      .doc(shopId)
> tools\src\cross_tenant_integrity.test.ts:330:      .update({ shopLifecycle: lifecycle });
  tools\src\cross_tenant_integrity.test.ts:331:  });
  tools\src\cross_tenant_integrity.test.ts:332:}
  tools\src\cross_tenant_integrity.test.ts:536:  describe('shop lifecycle write-freeze (ADR-013)', () => {
  tools\src\cross_tenant_integrity.test.ts:537:    test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
> tools\src\cross_tenant_integrity.test.ts:538:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
  tools\src\cross_tenant_integrity.test.ts:539:      async (lifecycle) => {
> tools\src\cross_tenant_integrity.test.ts:540:        await setShopLifecycle('shop_1', lifecycle);
  tools\src\cross_tenant_integrity.test.ts:541:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:542:
  tools\src\cross_tenant_integrity.test.ts:556:    );
  tools\src\cross_tenant_integrity.test.ts:557:
> tools\src\cross_tenant_integrity.test.ts:558:    test('shopLifecycle=active allows operator writes to udhaarLedger', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:559:      // Sanity: with active state, same write succeeds (no false 
positive)
  tools\src\cross_tenant_integrity.test.ts:560:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:573:    });
  tools\src\cross_tenant_integrity.test.ts:574:
> tools\src\cross_tenant_integrity.test.ts:575:    test('shopLifecycle=deactivating rejects theme/current writes', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:576:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:577:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:578:
  tools\src\cross_tenant_integrity.test.ts:587:    });
  tools\src\cross_tenant_integrity.test.ts:588:
> tools\src\cross_tenant_integrity.test.ts:589:    test('shopLifecycle=deactivating still allows reads (DPDP retention 
window)', async () => {
> tools\src\cross_tenant_integrity.test.ts:590:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:591:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:592:
  tools\src\cross_tenant_integrity.test.ts:1312:      // Regression test for the shopIsWritable() gate. Without it an
  tools\src\cross_tenant_integrity.test.ts:1313:      // anonymous caller could create /projects under a shop whose
> tools\src\cross_tenant_integrity.test.ts:1314:      // shopLifecycle != 'active', bypassing the ADR-013 write-freeze
  tools\src\cross_tenant_integrity.test.ts:1315:      // that the rest of the rule set honours. This test sets shop_2 
to
  tools\src\cross_tenant_integrity.test.ts:1316:      // 'deactivating' and verifies the create is denied for an anon
  tools\src\cross_tenant_integrity.test.ts:1317:      // user even though every other Phase 5B condition is satisfied.
> tools\src\cross_tenant_integrity.test.ts:1318:      await setShopLifecycle('shop_2', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:1319:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1320:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1438:
  tools\src\cross_tenant_integrity.test.ts:1439:    test('chatThread create is frozen when shop is deactivating', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:1440:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:1441:      const db = ctxAsCustomer('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1442:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1475:
  tools\src\cross_tenant_integrity.test.ts:1476:    test('chatThread update is frozen when shop is deactivating', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:1477:      await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_integrity.test.ts:1478:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1479:      await assertFails(
  tools\src\cross_tenant_storage.test.ts:82:      await db.collection('shops').doc(shopId).set({
  tools\src\cross_tenant_storage.test.ts:83:        shopId,
> tools\src\cross_tenant_storage.test.ts:84:        shopLifecycle: 'active',
  tools\src\cross_tenant_storage.test.ts:85:        brandName: `Synthetic Shop ${shopId}`,
  tools\src\cross_tenant_storage.test.ts:86:      });
  tools\src\cross_tenant_storage.test.ts:106:}
  tools\src\cross_tenant_storage.test.ts:107:
> tools\src\cross_tenant_storage.test.ts:108:async function setShopLifecycle(
  tools\src\cross_tenant_storage.test.ts:109:  shopId: string,
  tools\src\cross_tenant_storage.test.ts:110:  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
  tools\src\cross_tenant_storage.test.ts:111:): Promise<void> {
  tools\src\cross_tenant_storage.test.ts:112:  await testEnv.withSecurityRulesDisabled(async (ctx) => {
> tools\src\cross_tenant_storage.test.ts:113:    await ctx.firestore().collection('shops').doc(shopId).update({ 
shopLifecycle: lifecycle });
  tools\src\cross_tenant_storage.test.ts:114:  });
  tools\src\cross_tenant_storage.test.ts:115:}
  tools\src\cross_tenant_storage.test.ts:133:
  tools\src\cross_tenant_storage.test.ts:134:  test('upload to deactivated shop is rejected (lifecycle freeze)', async 
() => {
> tools\src\cross_tenant_storage.test.ts:135:    await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_storage.test.ts:136:    const storage = ctxAsOperator('shop_1').storage();
  tools\src\cross_tenant_storage.test.ts:137:    const fileRef = 
storage.ref('shops/shop_1/voice_notes/post-deactivate.aac');
  tools\src\cross_tenant_storage.test.ts:170:
  tools\src\cross_tenant_storage.test.ts:171:  test('upload to deactivated shop is rejected (lifecycle freeze)', async 
() => {
> tools\src\cross_tenant_storage.test.ts:172:    await setShopLifecycle('shop_1', 'deactivating');
  tools\src\cross_tenant_storage.test.ts:173:    const storage = ctxAsOperator('shop_1').storage();
  tools\src\cross_tenant_storage.test.ts:174:    const fileRef = 
storage.ref('shops/shop_1/branding/post-deactivate.png');
  functions\src\provision_new_shop.ts:112:      ownerUid,
  functions\src\provision_new_shop.ts:113:      ownerEmail,
> functions\src\provision_new_shop.ts:114:      shopLifecycle: 'active',
  functions\src\provision_new_shop.ts:115:      createdAt: admin.firestore.FieldValue.serverTimestamp(),
  functions\src\provision_new_shop.ts:116:    });
  functions\src\shop_deactivation_sweep.ts:13://   2. purgeScheduled → purged (after dpdpRetentionUntil expires)
  functions\src\shop_deactivation_sweep.ts:14://      - Anonymizes PII fields
> functions\src\shop_deactivation_sweep.ts:15://      - Sets shopLifecycle to 'purged'
  functions\src\shop_deactivation_sweep.ts:16://      - Sends final bilingual FCM "data has been removed".
  functions\src\shop_deactivation_sweep.ts:17://
  functions\src\shop_deactivation_sweep.ts:218:      const deactivatingSnap = await db
  functions\src\shop_deactivation_sweep.ts:219:        .collection('shops')
> functions\src\shop_deactivation_sweep.ts:220:        .where('shopLifecycle', '==', 'deactivating')
  functions\src\shop_deactivation_sweep.ts:221:        .get();
  functions\src\shop_deactivation_sweep.ts:222:
  functions\src\shop_deactivation_sweep.ts:227:        try {
  functions\src\shop_deactivation_sweep.ts:228:          // Check 24h grace period.
> functions\src\shop_deactivation_sweep.ts:229:          const changedAt = data.shopLifecycleChangedAt;
  functions\src\shop_deactivation_sweep.ts:230:          if (!changedAt) {
> functions\src\shop_deactivation_sweep.ts:231:            logger.warn('Shop missing shopLifecycleChangedAt', { shopId 
});
  functions\src\shop_deactivation_sweep.ts:232:            continue;
  functions\src\shop_deactivation_sweep.ts:233:          }
  functions\src\shop_deactivation_sweep.ts:309:          // Transition shop to purgeScheduled.
  functions\src\shop_deactivation_sweep.ts:310:          await shopDoc.ref.update({
> functions\src\shop_deactivation_sweep.ts:311:            shopLifecycle: 'purgeScheduled',
> functions\src\shop_deactivation_sweep.ts:312:            shopLifecycleChangedAt:
  functions\src\shop_deactivation_sweep.ts:313:              admin.firestore.FieldValue.serverTimestamp(),
  functions\src\shop_deactivation_sweep.ts:314:            dpdpRetentionUntil: admin.firestore.Timestamp.fromMillis(
  functions\src\shop_deactivation_sweep.ts:357:      const purgeSnap = await db
  functions\src\shop_deactivation_sweep.ts:358:        .collection('shops')
> functions\src\shop_deactivation_sweep.ts:359:        .where('shopLifecycle', '==', 'purgeScheduled')
  functions\src\shop_deactivation_sweep.ts:360:        .get();
  functions\src\shop_deactivation_sweep.ts:361:
  functions\src\shop_deactivation_sweep.ts:391:          // Anonymize PII.
  functions\src\shop_deactivation_sweep.ts:392:          await shopDoc.ref.update({
> functions\src\shop_deactivation_sweep.ts:393:            shopLifecycle: 'purged',
> functions\src\shop_deactivation_sweep.ts:394:            shopLifecycleChangedAt:
  functions\src\shop_deactivation_sweep.ts:395:              admin.firestore.FieldValue.serverTimestamp(),
  functions\src\shop_deactivation_sweep.ts:396:            shopName: '[purged]',



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path functions\\src\\provision_new_shop.ts | Select-Object -First 170" in C:\Alok\Business Projects\Almira-Project
 succeeded in 533ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path docs\\reviews\\codex-phase-5b-r1.md -ErrorAction SilentlyContinue | Select-String -Pattern 'phone.*claim|callerShopMatchesOrUnset|shopId claim|findings|P1|P2' -Context 2,3 | Select-Object -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 524ms:

  +    // Firestore rules `Map.foo` member-access THROWS when the key is absent
  +    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
> +    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
  +    // /projects create rule is documented as allowing them. Returning null
> +    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  +    // anonymous users instead of erroring and forcing the rule into deny.
  +    // No behavior change for authenticated callers (operator + phone-OTP).
       function callerShopId() {
           // authenticated users from another shop are blocked.
           // shopIsWritable intentionally omitted to avoid an extra read that
>          // can fail for anonymous users who lack the shopId claim.
  +        //
  +        // Phase 5B hardening (PR #4):
  +        //   1. customerId == auth.uid   â€” closes the customerUid/customerId
           allow create: if isSignedIn()
                         && shopIdMatches(shopId)
>                        && callerShopMatchesOrUnset(shopId)
                         && request.resource.data.customerUid == request.auth.uid
  -                      && request.resource.data.state == 'draft';
  +                      && request.resource.data.customerId == request.auth.uid
  +      const db = ctx.firestore();
  +      await assertFails(
> +        db.doc('shops/shop_1/projects/p1').set({
> +          projectId: 'p1',
  +          shopId: 'shop_1',
  +          customerUid: 'alice', // matches caller
  +          customerId: 'mallory', // does NOT match caller â€” should be rejected
  +      const db = ctx.firestore();
  +      await assertFails(
> +        db.doc('shops/shop_1/projects/p2').set({
> +          projectId: 'p2',
  +          shopId: 'shop_1',
  +          customerUid: 'alice',
  +          customerId: 'alice',
  +      const db = ctx.firestore();
  +      await assertSucceeds(
> +        db.doc('shops/shop_1/projects/p2b').set({
> +          projectId: 'p2b',
  +          shopId: 'shop_1',
  +          customerUid: 'alice',
  +          customerId: 'alice',
  38	    // Firestore rules `Map.foo` member-access THROWS when the key is absent
  39	    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
> 40	    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
  41	    // /projects create rule is documented as allowing them. Returning null
> 42	    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  43	    // anonymous users instead of erroring and forcing the rule into deny.
  44	    // No behavior change for authenticated callers (operator + phone-OTP).
  45	    function callerShopId() {
  51	    }
  52	
> 53	    // True when the caller either has no shopId claim (anonymous pre-OTP) or
  54	    // their claim matches the target shopId. Prevents authenticated users from
  55	    // a different shop writing into this shop's namespace.
> 56	    function callerShopMatchesOrUnset(shopId) {
  57	      return callerShopId() == null || callerShopId() == shopId;
  58	    }
  59	
  407	
  408	        // Create: customer creates draft. Anonymous or phone-verified.
> 409	        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
  410	        // authenticated users from another shop are blocked.
  411	        // shopIsWritable intentionally omitted to avoid an extra read that
> 412	        // can fail for anonymous users who lack the shopId claim.
  413	        //
  414	        // Phase 5B hardening (PR #4):
  415	        //   1. customerId == auth.uid   Ã¢â‚¬â€ closes the customerUid/customerId
  429	        allow create: if isSignedIn()
  430	                      && shopIdMatches(shopId)
> 431	                      && callerShopMatchesOrUnset(shopId)
  432	                      && request.resource.data.customerUid == request.auth.uid
  433	                      && request.resource.data.customerId == request.auth.uid
  434	                      && request.resource.data.state == 'draft'
  622	
  623	      // ---------------------------------------------------------------------
> 624	      // /shops/{shopId}/chatThreads/{threadId} Ã¢â‚¬â€ per PRD P2.4, SAD Ã‚Â§5
  625	      // 1:1 chat per project (threadId == projectId).
  626	      // Metadata doc: participantUids, unread counts, last message preview.
  627	      // ---------------------------------------------------------------------
  629	      match /chatThreads/{threadId} {
  630	        // Read: customer reads their own thread via customerUid match (works for
> 631	        // anonymous users who have no shopId claim); operators read all threads
  632	        // in their shop via isShopOperator (which checks the shopId token claim).
  633	        // WS5.1: replaced bare isSignedIn() Ã¢â‚¬â€ any signed-in user of shop B was
  634	        // able to read shop A's threads before this fix.
  638	
  639	        // Create: thread owner must be the caller; cross-shop callers blocked.
> 640	        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
  641	        allow create: if isSignedIn()
  642	                      && shopIdMatches(shopId)
  643	                      && shopIsWritable(shopId)
  644	                      && request.resource.data.customerUid == request.auth.uid
> 645	                      && callerShopMatchesOrUnset(shopId);
  646	
  647	        // Update: participants may update metadata fields only.
  648	        // shopId/customerUid/threadId are ownership fields Ã¢â‚¬â€ not in allowlist.
  660	        // -----------------------------------------------------------------
  661	        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
> 662	        // Per PRD P2.5, P2.6, P2.7 + SAD Ã‚Â§6 immutability rule.
  663	        // Messages are immutable after create Ã¢â‚¬â€ only readByUids can update.
  664	        // -----------------------------------------------------------------
  665	
  666	        match /messages/{messageId} {
  667	          // Read: look up the parent thread's customerUid to allow the thread
> 668	          // owner (including anonymous users who have no shopId claim) and
  669	          // shop operators. WS5.1: was bare isSignedIn() Ã¢â‚¬â€ now tenant-scoped.
  670	          allow read: if isSignedIn()
  671	                      && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
  761	
  762	      // ---------------------------------------------------------------------
> 763	      // /shops/{shopId}/decision_circles/{dcId} Ã¢â‚¬â€ per PRD P2.1, SAD Ã‚Â§5
  764	      // Optional (feature-flagged). Auto-created on first draft if enabled.
> 765	      // Removable without affecting Project (PRD P2.1 design note).
  766	      // ---------------------------------------------------------------------
  767	
  768	      match /decision_circles/{dcId} {
  769	        // Read: any member of this shop (shopId token claim must match).
> 770	        // DCs are a post-OTP feature; anonymous users (no shopId claim) do
  771	        // not need DC reads. isShopMember covers both phone-verified customers
  772	        // and operators, while blocking cross-tenant reads.
  773	        // WS5.2: replaced bare isSignedIn() Ã¢â‚¬â€ any signed-in user of shop B
  775	        allow read: if isShopMember(shopId);
  776	
> 777	        // Create: authenticated users whose shopId claim matches (or is unset
  778	        // for anonymous pre-OTP customers who haven't received a claim yet).
  779	        allow create: if isSignedIn()
  780	                      && shopIdMatches(shopId)
  781	                      && shopIsWritable(shopId)
> 782	                      && callerShopMatchesOrUnset(shopId);
  783	
  784	        // Update: post-OTP shop members only (isShopMember checks claim).
  785	        // shopId/creatorUid/dcId are ownership fields Ã¢â‚¬â€ not in allowlist.
  398	
  399	        // Create: customer creates draft. Anonymous or phone-verified.
> 400	        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
  401	        // authenticated users from another shop are blocked.
  402	        // shopIsWritable intentionally omitted to avoid an extra read that
> 403	        // can fail for anonymous users who lack the shopId claim.
  404	        allow create: if isSignedIn()
  405	                      && shopIdMatches(shopId)
> 406	                      && callerShopMatchesOrUnset(shopId)
  407	                      && request.resource.data.customerUid == request.auth.uid
  408	                      && request.resource.data.state == 'draft';
  409	
  398	
  399	        // Create: customer creates draft. Anonymous or phone-verified.
> 400	        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
  401	        // authenticated users from another shop are blocked.
  402	        // shopIsWritable intentionally omitted to avoid an extra read that
> 403	        // can fail for anonymous users who lack the shopId claim.
  404	        allow create: if isSignedIn()
  405	                      && shopIdMatches(shopId)
> 406	                      && callerShopMatchesOrUnset(shopId)
  407	                      && request.resource.data.customerUid == request.auth.uid
  408	                      && request.resource.data.state == 'draft';
  409	
  298	        .set(projectData);
  299	
> 300	    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
  301	    // decisionCircleEnabled is a Remote Config flag (default: true).
  302	    // Check via FirebaseRemoteConfig.instance.
  303	    final dcEnabled = FirebaseRemoteConfig.instance
  
  exec
> "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "callerShopMatchesOrUnset" -- 
firestore.rules docs tools apps packages functions' in C:\Alok\Business Projects\Almira-Project
   succeeded in 378ms:
> firestore.rules:42:    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
> firestore.rules:56:    function callerShopMatchesOrUnset(shopId) {
> firestore.rules:409:        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
> firestore.rules:431:                      && callerShopMatchesOrUnset(shopId)
> firestore.rules:640:        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
> firestore.rules:645:                      && callerShopMatchesOrUnset(shopId);
> firestore.rules:782:                      && callerShopMatchesOrUnset(shopId);
  
  exec
  "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path 
tools\\src\\cross_tenant_integrity.test.ts | Select-Object -First 220 | ForEach-Object -Begin {"'$i=1} -Process {"$i	
$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
  126	        .doc(shopId)
  127	        .collection('chatThreads')
> 128	        .doc('thread-p1')
  129	        .set({
  130	          shopId,
> 131	          threadId: 'thread-p1',
  132	          customerUid: `cust-${shopId}-uid`,
  133	          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
  134	          unreadCountForCustomer: 0,
  143	        .doc(shopId)
  144	        .collection('decision_circles')
> 145	        .doc('dc-p1')
  146	        .set({
  147	          shopId,
> 148	          dcId: 'dc-p1',
  149	          creatorUid: `cust-${shopId}-uid`,
  150	          personas: [],
  151	          createdAt: new Date(),
  1188	      const db = ctx.firestore();
  1189	      await assertFails(
> 1190	        db.doc('shops/shop_1/projects/p1').set({
  
  codex
> The patch fixes anonymous missing-claim reads but broadens the missing-shopId path to every signed-in provider. That 
creates a cross-tenant write/pollution path for non-anonymous users without a shopId claim.
  
  Review comment:
  
> - [P1] Restrict missing shopId claims to anonymous callers â€” C:\Alok\Business 
Projects\Almira-Project\firestore.rules:46-46
>   When a signed-in non-anonymous token lacks the `shopId` custom claim (for example before claims are 
issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as allowed. That lets such 
users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by setting the document `shopId` 
to the path; the unset-claim bypass should be limited to `sign_in_provider == 'anonymous'` if it is only for pre-OTP 
customers.
  2026-05-01T23:25:55.176313Z ERROR codex_core::session: failed to record rollout items: thread 
019de5d7-fc7c-7120-bae1-bda2f7053245 not found
  2026-05-01T23:25:55.233844Z ERROR codex_core::session: failed to record rollout items: thread 
019de5d7-fbe4-7e73-9743-e2a6652886d8 not found
> The patch fixes anonymous missing-claim reads but broadens the missing-shopId path to every signed-in provider. That 
creates a cross-tenant write/pollution path for non-anonymous users without a shopId claim.
  
  Review comment:
  
> - [P1] Restrict missing shopId claims to anonymous callers â€” C:\Alok\Business 
Projects\Almira-Project\firestore.rules:46-46
>   When a signed-in non-anonymous token lacks the `shopId` custom claim (for example before claims are 
issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as allowed. That lets such 
users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by setting the document `shopId` 
to the path; the unset-claim bypass should be limited to `sign_in_provider == 'anonymous'` if it is only for pre-OTP 
customers.



codex
The rules now block a documented returning phone-customer flow because customer accounts do not receive the shopId claim required by the new helper logic.

Review comment:

- [P1] Allow phone-verified customers without shop claims — C:\Alok\Business Projects\Almira-Project\firestore.rules:65-65
  When a customer returns after OTP with the persisted phone session, the current auth flow only links the phone credential and updates the customer doc; it never issues a `shopId` custom claim for customer UIDs. This anonymous-only null-claim branch makes `callerShopMatchesOrUnset()` false for those normal phone-verified customers, so creating a new draft project/chat thread/decision circle under the resolved shop starts failing with permission-denied unless a separate customer claim issuance + token refresh path is added.
2026-05-01T23:55:59.507813Z ERROR codex_core::session: failed to record rollout items: thread 019de5f2-5526-7400-a3bb-4224a5a7048f not found
2026-05-01T23:55:59.574851Z ERROR codex_core::session: failed to record rollout items: thread 019de5f2-548d-75f0-b4a1-e650cb314b90 not found
The rules now block a documented returning phone-customer flow because customer accounts do not receive the shopId claim required by the new helper logic.

Review comment:

- [P1] Allow phone-verified customers without shop claims — C:\Alok\Business Projects\Almira-Project\firestore.rules:65-65
  When a customer returns after OTP with the persisted phone session, the current auth flow only links the phone credential and updates the customer doc; it never issues a `shopId` custom claim for customer UIDs. This anonymous-only null-claim branch makes `callerShopMatchesOrUnset()` false for those normal phone-verified customers, so creating a new draft project/chat thread/decision circle under the resolved shop starts failing with permission-denied unless a separate customer claim issuance + token refresh path is added.
