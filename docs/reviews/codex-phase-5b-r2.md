OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5df-c135-7400-a56a-44bcb572e54d
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 361ms:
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
index 937ca06..367d983 100644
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
@@ -401,11 +418,40 @@ service cloud.firestore {
         // authenticated users from another shop are blocked.
         // shopIsWritable intentionally omitted to avoid an extra read that
         // can fail for anonymous users who lack the shopId claim.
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
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && callerShopMatchesOrUnset(shopId)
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
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index f3d88f8..dd83a3b 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1170,6 +1170,170 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules -TotalCount 520' in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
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
        // shopIsWritable intentionally omitted to avoid an extra read that
        // can fail for anonymous users who lack the shopId claim.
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
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && callerShopMatchesOrUnset(shopId)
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Skip 520 -First 520' in C:\Alok\Business Projects\Almira-Project
 succeeded in 468ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "createDraft|amountReceivedByShop|ProjectRepo" -n .' in C:\Alok\Business Projects\Almira-Project
 succeeded in 377ms:
.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\firestore.rules:432:        //   3. amountReceivedByShop IS allowed at create but constrained to
.\firestore.rules:433:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
.\firestore.rules:444:                        !('amountReceivedByShop' in request.resource.data)
.\firestore.rules:445:                        || request.resource.data.amountReceivedByShop == 0
.\firestore.rules:449:                           'state', 'totalAmount', 'amountReceivedByShop',
.\firestore.rules:464:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\firestore.rules:470:        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
.\firestore.rules:479:                        || request.resource.data.amountReceivedByShop
.\firestore.rules:543:                           //     amountReceivedByShop, paidAt.
.\firestore.rules:594:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
.\firestore.rules:610:                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
.\firestore.rules:617:                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
.\CLAUDE.md:95:amountReceivedByShop == totalAmount
.\packages\lib_core\test\cross_tenant_integrity_test.dart:15://     Project has the `amountReceivedByShop` invariant, and the three
.\packages\lib_core\test\cross_tenant_integrity_test.dart:141:    // Project Triple Zero invariant (amountReceivedByShop == totalAmount)
.\packages\lib_core\test\cross_tenant_integrity_test.dart:148:          amountReceivedByShop: 0,
.\packages\lib_core\test\cross_tenant_integrity_test.dart:153:      test('amountReceivedByShop == totalAmount satisfies', () {
.\packages\lib_core\test\cross_tenant_integrity_test.dart:156:          amountReceivedByShop: 25000,
.\packages\lib_core\test\cross_tenant_integrity_test.dart:161:      test('amountReceivedByShop < totalAmount VIOLATES', () {
.\packages\lib_core\test\cross_tenant_integrity_test.dart:164:          amountReceivedByShop: 24000, // commission-like leakage
.\packages\lib_core\test\cross_tenant_integrity_test.dart:206:        expect(map.keys, isNot(contains('amountReceivedByShop')));
.\packages\lib_core\test\cross_tenant_integrity_test.dart:211:          'ProjectOperatorPatch.toFirestoreMap() can emit amountReceivedByShop',
.\packages\lib_core\test\cross_tenant_integrity_test.dart:216:          amountReceivedByShop: 25000,
.\packages\lib_core\test\cross_tenant_integrity_test.dart:219:        expect(map['amountReceivedByShop'], equals(25000));
.\packages\lib_core\test\cross_tenant_integrity_test.dart:280:    // ProjectRepo partition enforcement — fake_cloud_firestore shape test
.\packages\lib_core\test\cross_tenant_integrity_test.dart:283:    group('ProjectRepo enforces partition at write time', () {
.\packages\lib_core\test\cross_tenant_integrity_test.dart:285:      late ProjectRepo repo;
.\packages\lib_core\test\cross_tenant_integrity_test.dart:289:        repo = ProjectRepo(
.\packages\lib_core\test\cross_tenant_integrity_test.dart:307:          'amountReceivedByShop': 0,
.\packages\lib_core\test\cross_tenant_integrity_test.dart:328:        expect(snap.data()!['amountReceivedByShop'], equals(0));
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:7:**Goal:** Close the three Phase 3 follow-up gaps captured in [issue #2](https://github.com/aloktiwarigit/sunil_trading_comp/issues/2) — stale `amountReceivedByShop` docs, misleading `PaymentFlowStage.paid` enum value, and the predicate-only shopkeeper visibility test that should exercise the real button → callback → repo path.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:21:| **G1** | Stale `amountReceivedByShop` / "Triple Zero at commit" prose in canonical docs | None (docs-only). Add a CI grep guard that fails on the legacy phrase `amountReceivedByShop = totalAmount` outside historical artifacts. | No rule changes. No production code changes. Edit `docs/architecture-source-of-truth.md` (primary), `_bmad-output/planning-artifacts/solution-architecture.md` and `prd.md` spot-fixes (secondary). Add `tools/audit_phase3_doc_drift.sh`. | Grep guard exits 0 against canonical docs; existing test suites untouched and green. | **Zero.** Pure prose. Worst case: a phrase reading inaccurately for one release; revert is `git revert` of the doc commit. |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:23:| **G3** | Predicate-only shopkeeper visibility test does not exercise the real button → callback → repo path | New widget test `apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart`. Pumps `ProjectDetailScreen('p1')` inside `ProviderScope` with `firestoreProvider` overridden to a `FakeFirebaseFirestore` seeded with a `state: 'awaiting_verification', paymentMethod: 'upi'` project. Taps "भुगतान मिला". Reads back the doc and asserts `state == 'paid'`, `amountReceivedByShop == totalAmount`, `paymentMethod == 'upi'`, `paidAt != null`. | New: `firestoreProvider` and `projectRepoProvider` in `packages/lib_core/lib/src/firestore_provider.dart` (new file). Refactor in `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart`: 3 stream-provider Firestore reads (lines 50, 77, 100) AND exactly 3 inline `ProjectRepo(firestore: FirebaseFirestore.instance, ...)` constructions: `_confirmStartDelivery` (~line 724), `_confirmMarkPaid` (~line 792), `_confirmDelivery` (~line 867). The `_showRecordPaymentDialog` callback (~line 1066) constructs a `UdhaarLedgerRepo` and the `_MemoryEditSheet` (~line 1401) constructs a `CustomerMemoryRepo` — both **stay untouched** in Phase 4 (out of scope). 20 other files in shopkeeper_app are also out of scope. | `flutter analyze apps/shopkeeper_app/lib` → 0 errors. `flutter test` in shopkeeper_app → all pass, including the new widget test. Manual smoke: seed an awaiting_verification project in the emulator, tap "भुगतान मिला" in shopkeeper_app, observe project advances to `paid` via the same path. | **Low–Medium.** Provider extraction touches one screen but the providers default to `FirebaseFirestore.instance` and `ProjectRepo(firestore: …, shopIdProvider: …)` so production behaviour is identical. Revert is one commit per task. |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:61:- `projectRepoProvider` — `Provider<ProjectRepo>` reading `firestoreProvider` and `shopIdProviderProvider`. Override in tests if the test wants a fake repo; in practice, overriding `firestoreProvider` to a fake firestore is enough for almost every test.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:63:The Phase 3-era inline `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ShopIdProvider(shopId))` construction inside `project_detail_screen.dart` is replaced with `ref.read(projectRepoProvider)` at exactly **three** callsites: `_confirmStartDelivery`, `_confirmMarkPaid`, `_confirmDelivery`. The `_showRecordPaymentDialog` callback (which constructs a `UdhaarLedgerRepo`, not a `ProjectRepo`) and the `_MemoryEditSheet` (`CustomerMemoryRepo`) are intentionally untouched — Phase 4 only refactors the `ProjectRepo` path. The 20 other shopkeeper_app files also keep their inline constructions until their own next refactor — Phase 4 explicitly does NOT do a global sweep.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:88:| 1 | `ProjectCustomerCommitPatch.*amountReceivedByShop\s*=?\s*totalAmount` | Prose like "the customer commit patch sets `amountReceivedByShop = totalAmount`" — directly contradicts Phase 3 audit finding F1 |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:90:| 3 | `Triple Zero set:.*amountReceivedByShop\s*=\s*totalAmount` | The existing stale line in the state-diagram annotation: `note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)` |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:91:| 4 | `amountReceivedByShop set at commit` | Catches alternative phrasings of (1) without the type name |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:93:**Deliberately NOT banned:** the bare phrase `amountReceivedByShop = totalAmount`. Operator-mark-paid prose, the Phase 3 patch footnote, and the close-state Triple Zero rule passage all legitimately describe that assignment — banning it broadly would force false workarounds. The patterns above bind the assignment to its illegitimate *contexts* (the commit patch, the client-side framing, the state diagram).
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:108:| `docs/architecture-source-of-truth.md` | Modify (multiple sections — see G1 task) | Update lines 50, 521, 673, 805–806, 993, 1153 to reflect the Phase 3 contract: amountReceivedByShop set in `applyOperatorMarkPaidPatch`; Triple Zero asserted at any transition into paid OR closed |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:109:| `_bmad-output/planning-artifacts/solution-architecture.md` | Modify (line ~876 + a new §9 patch note) | Patch the example seed annotation; add a Phase 3 cross-reference note on `amountReceivedByShop` |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:110:| `_bmad-output/planning-artifacts/prd.md` | Modify (lines around C3.4 AC #4 + C3.5 AC #8) | Update wording — C3.4 AC #4 "amountReceivedByShop set at commit" no longer holds; C3.5 AC #8 now covers awaiting_verification claim |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:114:| `packages/lib_core/lib/src/firestore_provider.dart` | **Create** | `firestoreProvider` (Provider\<FirebaseFirestore\>) + `projectRepoProvider` (Provider\<ProjectRepo\>) |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:116:| `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` | Modify (3 stream providers at lines 50, 77, 100; **exactly 3** `ProjectRepo` callsites at lines 724, 792, 867 — `_confirmStartDelivery`, `_confirmMarkPaid`, `_confirmDelivery`) | Stream providers read `ref.watch(firestoreProvider)`; the 3 inline `ProjectRepo(...)` constructions replaced with `ref.read(projectRepoProvider)`. `_showRecordPaymentDialog` (UdhaarLedgerRepo, ~line 1066) and `_MemoryEditSheet` (CustomerMemoryRepo, ~line 1401) are **out of scope** and remain unchanged. |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:171:# Verifies that the Phase 3 contract (amountReceivedByShop set inside
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:178:# banning the bare assignment `amountReceivedByShop = totalAmount` (which
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:200:# Forbidden regex patterns. Each binds the "amountReceivedByShop set at
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:202:# phrase `amountReceivedByShop = totalAmount` is intentionally NOT banned —
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:206:  # Prose: "the customer commit patch sets amountReceivedByShop = totalAmount"
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:207:  'ProjectCustomerCommitPatch.*amountReceivedByShop[[:space:]]*=?[[:space:]]*totalAmount'
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:210:  # State-diagram annotation: `Triple Zero set: ... amountReceivedByShop = totalAmount`
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:211:  'Triple Zero set:.*amountReceivedByShop[[:space:]]*=[[:space:]]*totalAmount'
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:213:  'amountReceivedByShop set at commit'
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:256:Expected: at least the third regex (`Triple Zero set:.*amountReceivedByShop[[:space:]]*=[[:space:]]*totalAmount`) hits the existing line in `docs/architecture-source-of-truth.md` (around line 993) that reads `note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)`. Other regex hits may also fire on `architecture-source-of-truth.md` lines 50, 521, 673, 805–806, 1153 depending on exact phrasing. Exit 1.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:269:1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:275:1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every project that reaches `paid` or `closed`. The field is set ONLY inside `applyOperatorMarkPaidPatch` (Phase 3, 2026-04-30); customer-driven paths leave it at `0`. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:283:        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:289:        int amountReceivedByShop "Triple Zero == totalAmount on paid|closed (set in applyOperatorMarkPaidPatch)"
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:297:**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:303:**The Triple Zero invariant is now enforced at the rule layer (Phase 3, 2026-04-30).** `firestore.rules` (post-Phase-3) gates every transition into `paid` or `closed` on `request.resource.data.amountReceivedByShop == request.resource.data.totalAmount`. Customer rules cannot write `state ∈ {paid, delivering, closed}` and cannot write `amountReceivedByShop` or `paidAt` at all. The field is set client-side by `ProjectRepo.applyOperatorMarkPaidPatch` (operator-only typed transactional patch) which atomically writes `state=paid`, `amountReceivedByShop=totalAmount`, `paidAt=server`, and `paymentMethod=arg`. The earlier rule-layer gap noted in §15.1.B was closed by Phase 3 task D.3. The Dart shape test at `cross_tenant_integrity_test.dart` remains for defense-in-depth.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:311:    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:319:    Note over PUC,FS: Phase 3: amountReceivedByShop stays 0 at commit
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:327:    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:333:    note right of committed: Phase 3: amountReceivedByShop = 0<br/>flips to totalAmount inside<br/>applyOperatorMarkPaidPatch (operator)
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:347:- `ProjectCustomerCommitPatch` — customer_app only — sets `state='committed'` and `totalAmount` (Phase 3: does NOT set amountReceivedByShop)
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:348:- `ProjectOperatorMarkPaidPatch` — shopkeeper_app only — atomically sets `state='paid'`, `amountReceivedByShop=totalAmount`, `paidAt`, `paymentMethod` (Phase 3 operator's-only path to paid)
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:365:  amountReceivedByShop: 22000,              // INR, denormalized; invariant: == totalAmount
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:371:  amountReceivedByShop: 22000,              // INR, denormalized; invariant: == totalAmount AT paid|closed (Phase 3, 2026-04-30)
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:384:The `amountReceivedByShop` field semantics tightened in Phase 3:
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:387:- Triple Zero invariant (`amountReceivedByShop == totalAmount`) asserted at the rule layer for any transition into `state ∈ {paid, closed}`. Earlier states allow transient mismatch.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:388:- Customer rules cannot write `state ∈ {paid, delivering, closed}` or mutate `amountReceivedByShop` / `paidAt` — closes the REST-bypass attack vector noted in §15.1.B (now resolved).
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:390:Any v1.0.x SAD passage that says "amountReceivedByShop set at commit" or "Triple Zero invariant set client-side at commit" predates Phase 3 and is contradicted by `firestore.rules` + `packages/lib_core/lib/src/repositories/project_repo.dart:applyOperatorMarkPaidPatch`. Update on next SAD revision (v1.0.5 candidate).
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:397:Search for `Gap 9 (zero-commission math invariant)` or `C3.4 AC #4`. Find the wording that says `amountReceivedByShop == totalAmount` is tested in CI.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:402:  - *Gap 9 (zero-commission math invariant) → closed by **C3.4 AC #4 + C3.5 AC #8** (`amountReceivedByShop == totalAmount` tested in CI)*
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:408:  - *Gap 9 (zero-commission math invariant) → closed by **C3.4 + operator mark-paid (Phase 3, 2026-04-30)**: `amountReceivedByShop` stays 0 through commit, flips to `totalAmount` only inside `applyOperatorMarkPaidPatch`; rule layer asserts equality at every transition into `paid|closed`. Tested in CI (`cross_tenant_integrity.test.ts` Phase 3 describe block, 30 tests).*
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:416:grep -nE "C3\.4.*AC.*4|AC #4.*amountReceivedByShop" _bmad-output/planning-artifacts/prd.md | head
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:419:If C3.4 AC #4 is written as something like "amountReceivedByShop = totalAmount set at commit", change it to: "amountReceivedByShop is NOT written at commit. The operator-only `applyOperatorMarkPaidPatch` is the sole path that writes the field; this AC verifies that the customer commit patch leaves it at 0." If no separate section exists (the AC may live only in the gap-mapping table), G1.4.1 is sufficient.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:461:Sweeps stale 'Triple Zero set at commit' / 'amountReceivedByShop set
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:648:- Modify: `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` (**exactly 3** inline ProjectRepo constructions + 3 stream provider Firestore reads). The `_showRecordPaymentDialog` callback (UdhaarLedgerRepo, ~line 1066) and the `_MemoryEditSheet` (CustomerMemoryRepo, ~line 1401) are **out of scope** in Phase 4 and remain unchanged.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:666:// `projectRepoProvider` constructs a ProjectRepo from `firestoreProvider`
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:668:// `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ...)`
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:691:/// Riverpod provider for a ProjectRepo wired to the active firestore +
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:697:final projectRepoProvider = Provider<ProjectRepo>((ref) {
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:698:  return ProjectRepo(
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:721:**Exactly three** `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ShopIdProvider(shopId))` constructions are migrated:
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:727:- `_showRecordPaymentDialog` (around line 1066) — constructs a `UdhaarLedgerRepo`, not a `ProjectRepo`. Phase 4 does not migrate udhaar callsites.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:766:- [ ] **Step G3.2.4: Refactor `_confirmStartDelivery`'s ProjectRepo construction (line 724)**
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:772:                final projectRepo = ProjectRepo(
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:800:- [ ] **Step G3.2.7: Verify all 3 ProjectRepo constructions migrated**
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:805:grep -nE 'ProjectRepo\(|UdhaarLedgerRepo\(|CustomerMemoryRepo\(' apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:809:- Zero `ProjectRepo(` matches (all three inline constructions migrated to `ref.read(projectRepoProvider)`).
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:813:If `ProjectRepo(` returns any matches, a callsite was missed; locate and migrate it (one of the 3 mentioned above), then re-run.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:869://      amountReceivedByShop=totalAmount, paidAt non-null.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:909:    'amountReceivedByShop': 0,
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:973:      expect(data['amountReceivedByShop'], 18000,
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:974:          reason: 'Triple Zero: amountReceivedByShop = totalAmount');
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1028:  amountReceivedByShop=totalAmount, paidAt is non-null.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1033:`ProjectRepo(...)` constructions migrate (_confirmStartDelivery,
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1037:CustomerMemoryRepo, not ProjectRepo, and are out of scope. Production
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1107:4. Shopkeeper flow: open the awaiting_verification project. Confirm "भुगतान मिला" button is present. Tap. Confirm. Project doc moves to `state: 'paid'` with `amountReceivedByShop = totalAmount`.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1117:| Item 1: stale `amountReceivedByShop` docs/comments | G1 — 6 spot-fixes in `architecture-source-of-truth.md`, 1 spot + footnote in `solution-architecture.md`, 2 spot-fixes in `prd.md`, plus a new CI grep guard at `tools/audit_phase3_doc_drift.sh`. |
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1135:**r1 → r2 (Codex pass 1):** 2 blockers resolved — audit script switched from fixed-string to extended-regex with four context-bound patterns (so it actually catches the existing stale state-diagram line and stops false-positiving on legitimate operator-mark-paid prose); G3 corrected from "4 inline ProjectRepo constructions" to "exactly 3" with explicit out-of-scope notes for `_showRecordPaymentDialog` (UdhaarLedgerRepo) and `_MemoryEditSheet` (CustomerMemoryRepo).
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1141:| 1 | r2 missed one stale "4 inline ProjectRepo constructions" reference in the Task G3 Files block. | The Task G3 `Files:` bullet now reads "**exactly 3** inline ProjectRepo constructions + 3 stream provider Firestore reads" with the explicit out-of-scope note for `_showRecordPaymentDialog` and `_MemoryEditSheet`. |
.\docs\reviews\codex-20260428-1942-p3.md:325:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1942-p3.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1942-p3.md:796:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1942-p3.md:948:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1942-p3.md:1080:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1942-p3.md:1268:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1942-p3.md:1384:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1942-p3.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1942-p3.md:1437:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1942-p3.md:1525:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1942-p3.md:1546:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1942-p3.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1942-p3.md:2506:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1942-p3.md:2514:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1942-p3.md:4249:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1942-p3.md:4264:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1942-p3.md:4305:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1942-p3.md:4315:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1942-p3.md:4323:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1942-p3.md:4416:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1942-p3.md:4424:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1942-p3.md:7080:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n -C 4 \"ProjectState\\.closed|amountReceivedByShop|zeroCommissionSatisfied\" apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart packages/lib_core/lib/src/models/project.dart packages/lib_core/lib/src/repositories" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-20260428-1942-p3.md:7106:packages/lib_core/lib/src/models/project.dart:49:///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\docs\reviews\codex-20260428-1942-p3.md:7116:packages/lib_core/lib/src/models/project.dart:92:    @Default(0) int amountReceivedByShop,
.\docs\reviews\codex-20260428-1942-p3.md:7126:packages/lib_core/lib/src/models/project.dart:143:  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
.\docs\reviews\codex-20260428-1942-p3.md:7128:packages/lib_core/lib/src/models/project.dart:145:  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
.\docs\reviews\codex-20260428-1942-p3.md:7135:packages/lib_core/lib/src/repositories\project_repo.dart:209:  /// `amountReceivedByShop == totalAmount` must hold (set at commit by C3.4).
.\docs\reviews\codex-20260428-1942-p3.md:7137:packages/lib_core/lib/src/repositories\project_repo.dart-211-  /// Throws [ProjectRepoException] if the precondition fails or if the
.\docs\reviews\codex-20260428-1942-p3.md:7145:packages/lib_core/lib/src/repositories\project_repo.dart:238:      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
.\docs\reviews\codex-20260428-1942-p3.md:7147:packages/lib_core/lib/src/repositories\project_repo.dart-240-        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1942-p3.md:7149:packages/lib_core/lib/src/repositories\project_repo.dart:242:          'amountReceivedByShop ($received) != totalAmount ($totalAmount) — '
.\docs\reviews\codex-20260428-1942-p3.md:7159:packages/lib_core/lib/src/repositories\project_repo.dart:265:  ///   4. Sets amountReceivedByShop = totalAmount (Triple Zero invariant)
.\docs\reviews\codex-20260428-1942-p3.md:7162:packages/lib_core/lib/src/repositories\project_repo.dart-268-  /// Throws [ProjectRepoException] if the precondition fails.
.\docs\reviews\codex-20260428-1942-p3.md:7739:packages/lib_core/lib/src/models\project.dart-49-///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\docs\reviews\codex-20260428-1942-p3.md:7889:        _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:27:> - **Phase 5B file table (§4):** Updated from "4 new tests" to "5 new tests" to match the r2 test list (3 negative + 2 green path: a minimal accept and the full createDraft-body accept).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:31:> - **Phase 5B (D3 + Step 5B.3):** Allowlist now includes `amountReceivedByShop` constrained to `== 0` at create. Without this, the existing `ProjectRepo.createDraft` (which writes `amountReceivedByShop: 0`) would be rejected by the new rule, breaking every customer flow.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:57:- **Phase 2** (commit `cdfb9c6`-ish range): `ProjectRepo.createDraft / applyCustomerDraftLineItemPatch / deleteDraft / applyCustomerPriceAcceptancePatch`. All app-layer direct writes to `/projects` are routed through repo methods *except* the documented `lastMessagePreview` voice-note exception in `apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:263-272`.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:58:- **Phase 3** (commits `091752b` → `91b220b`): Triple Zero invariant hardened. `ProjectRepo.applyOperatorMarkPaidPatch` and `applyOperatorClosePatch` are the only paths to `paid` / `closed`. `applyOperatorPatch` rejects settlement-field writes at runtime (`packages/lib_core/lib/src/repositories/project_repo.dart:137-161`). `firestore.rules` rejects `state in ['paid','closed'] && amountReceivedByShop != totalAmount` (lines 429-435).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:92:| 2 | Project create identity constraints (`customerId` mismatch + money-state pre-pollution) | **5B** | Data quality — anonymous attacker can create draft with `customerId: 'someone-else'` while keeping `customerUid: their-own-uid` (mismatch); can pre-pollute `amountReceivedByShop = 99999` in draft state | `firestore.rules` (`/projects` create), `tools/src/cross_tenant_integrity.test.ts` | No client-side enum changes. No new repo methods. Existing `ProjectRepo.createDraft` already writes `customerId == customerUid`, so no production behavior change. |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:94:| 4 | Typed operator revert path | **6** | Defense-in-depth gap — `ProjectOperatorRevertPatch` typed class exists at `packages/lib_core/lib/src/models/project_patch.dart:330-358` with audit fields, but no `ProjectRepo.applyOperatorRevertPatch()` method exists. The operator allowlist in `firestore.rules:569-570` permits `revertedByUid` + `revertReason`, so a malicious operator could reach the REST API and write a state-revert with arbitrary timestamps **without** the typed class's null-everything-downstream discipline | `packages/lib_core/lib/src/repositories/project_repo.dart`, `packages/lib_core/test/repositories/project_repo_test.dart`, `firestore.rules` (operator branch — narrow the revert sub-branch), `tools/src/cross_tenant_integrity.test.ts` | No customer-app changes. No new revert UI surface in shopkeeper_app — the typed method is merely added; an actual "Revert" button is a future story. |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:121:Today `firestore.rules:404-408` already enforces `customerUid == request.auth.uid` and `state == 'draft'` on `/projects` create. It does NOT enforce `customerId == request.auth.uid`. The Dart `ProjectRepo.createDraft` (`packages/lib_core/lib/src/repositories/project_repo.dart:467-491`) writes `customerId: customerUid` so client-side reality is already aligned. The fix is one rule clause: `&& request.resource.data.customerId == request.auth.uid`. Zero production behavior change. Closes a REST-API bypass.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:125:Today, an anonymous client posting to `/projects` create with `amountReceivedByShop: 99999999, totalAmount: 99999999, state: 'draft'` succeeds. The Triple Zero invariant only kicks in at `state in ['paid','closed']` (rule line 432). While in `draft` / `committed` / `awaiting_verification`, the bogus value persists. The operator's `applyOperatorMarkPaidPatch` re-derives `amountReceivedByShop` from `totalAmount` and overwrites it on transition to `paid`, so financial correctness is preserved — but the data is dirty in the meantime, and any UI that surfaces `amountReceivedByShop` before `paid` shows lies.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:127:**Decision:** add a create-time `affectedKeys` allowlist. The allowlist **includes `amountReceivedByShop`** but pairs it with `request.resource.data.amountReceivedByShop == 0` so the field can only be set to zero at create. **Why include it instead of excluding it:** the existing `ProjectRepo.createDraft` (`packages/lib_core/lib/src/repositories/project_repo.dart:467-491`) writes `'amountReceivedByShop': 0` as part of the document body. If the allowlist excludes the field outright, every customer draft creation breaks — which is exactly what Codex r1 caught. Keeping it in the allowlist with an `== 0` constraint preserves the existing client write while still defending against pre-pollution (any value other than 0 is rejected at create).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:167:- A **cooperating** operator who uses `ProjectRepo.applyOperatorRevertPatch` will produce both the project state change and the audit row atomically.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:220:5. CF runs Firestore transaction: read project, assert `state in ['committed', 'awaiting_verification']`, assert `payload.amount == totalAmount * 100` (paise), write `applySystemPatch({ state: 'paid', amountReceivedByShop: totalAmount, paidAt: serverTimestamp, paymentMethod: 'upi', upiTransactionId: payload.id })`.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:239:| 5B | `tools/src/cross_tenant_integrity.test.ts` | M | 5 new tests (customerId mismatch denied, `amountReceivedByShop != 0` denied, paidAt-pre-set denied, `amountReceivedByShop == 0` accepted, full `ProjectRepo.createDraft` body accepted). |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:247:| 6 | `packages/lib_core/test/cross_tenant_integrity_test.dart` | M | Add ProjectRepo.applyOperatorRevertPatch shape test. |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:448:- Modify: `tools/src/cross_tenant_integrity.test.ts` (5 new tests: customerId mismatch denied, `amountReceivedByShop != 0` denied, `paidAt` pre-set denied, `amountReceivedByShop == 0` accepted, full `ProjectRepo.createDraft` body accepted).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:473:test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:474:  // r2: rule allows amountReceivedByShop in the keys allowlist (it's part
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:475:  // of the existing ProjectRepo.createDraft body), but constrains the
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:487:      amountReceivedByShop: 99999,    // non-zero pre-pollution — should be rejected
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:498:test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:500:  // exclude amountReceivedByShop entirely, which would break the
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:501:  // existing ProjectRepo.createDraft body (which writes 0).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:512:      amountReceivedByShop: 0,        // explicitly 0 — must be allowed
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:542:test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:543:  // r2: this test mirrors the EXACT body that ProjectRepo.createDraft
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:556:      amountReceivedByShop: 0,        // r2: required by createDraft
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:574:Expected (r2): 3 failures (the negative tests for customerId-mismatch, non-zero amountReceivedByShop, paidAt-pre-set), 2 passes (the `amountReceivedByShop == 0` accept test and the full createDraft-body green-path test). This confirms the gap exists.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:587:              // r2: amountReceivedByShop is in the allowlist (matches
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:588:              // ProjectRepo.createDraft which writes 0) but constrained to
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:592:                !('amountReceivedByShop' in request.resource.data)
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:593:                || request.resource.data.amountReceivedByShop == 0
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:597:                   'state', 'totalAmount', 'amountReceivedByShop',
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:608:- `amountReceivedByShop == 0` constraint on the value when the field is present (D3 r2 fix — money-state pre-pollution defense without breaking `ProjectRepo.createDraft` which writes 0).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:628:- [ ] **Step 5B.6: Verify Dart cross_tenant_integrity_test.dart and ProjectRepo tests still pass — including createDraft-against-emulator smoke**
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:635:Expected: 21 cross-tenant + 424 unit tests still pass. The existing `ProjectRepo.createDraft` writes `amountReceivedByShop: 0` (project_repo.dart:480) which the r2 rule explicitly allows — no Dart code change is needed. **r2 verification step:** `cross_tenant_integrity_test.dart` already includes a `ProjectRepo.createDraft` end-to-end test against the emulator; if that test fails after the rule change, the allowlist is wrong and STOP — do not commit.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:650:- amountReceivedByShop IS allowed at create but constrained to == 0
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:651:  (matches the body of ProjectRepo.createDraft); any non-zero value
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:654:  path — one minimal, one mirrors createDraft body exactly).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:664:**Verification gate (Phase 5B):** All 143 rules tests pass (r2). Dart cross-tenant and unit tests still 21/21 + 424/424 green. Customer app draft creation works end-to-end on the emulator (smoke test) — specifically, `ProjectRepo.createDraft`'s emulator integration test must remain green.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:709:      amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:736:      amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:767:      amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:793:      amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:819:      amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:907:1. `repo.createDraft(...)` → creates `/projects/{projectId}` with `customerUid == user.uid`.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:979:> **r2 honesty note:** The audit subcollection added in this phase is **best-effort, append-only telemetry / defense-in-depth — NOT authoritative regulatory audit.** A cooperating operator who calls `ProjectRepo.applyOperatorRevertPatch` produces both the project state change and the audit row atomically. A hostile or buggy operator who reaches the Firestore REST API directly can write the project state change without writing the audit row, because no rule can force creation of a sibling document. Append-only protections (`update, delete: if false`) make tampering with existing rows impossible, but cannot enforce that rows exist. If authoritative audit is required, a Firestore-trigger Cloud Function on `/projects` `onDocumentUpdated` that detects revert transitions and writes audit rows server-side is the correct mechanism — that is queued as Phase 9+ and explicitly NOT in this slice.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:988:- [ ] **Step 6.1: Write failing unit tests for ProjectRepo.applyOperatorRevertPatch**
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:997:    final repo = ProjectRepo(firestore: firestore, shopIdProvider: shopIdProvider);
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1010:          'amountReceivedByShop': 1000,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1030:    expect(data['amountReceivedByShop'], 0);
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1037:    final repo = ProjectRepo(firestore: firestore, shopIdProvider: ShopIdProvider('shop_1'));
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1045:      'amountReceivedByShop': 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1066:  test('throws ProjectRepoException(\'not-found\') when project does not exist', () async {
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1067:    final repo = ProjectRepo(firestore: FakeFirebaseFirestore(), shopIdProvider: ShopIdProvider('shop_1'));
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1073:      throwsA(isA<ProjectRepoException>().having((e) => e.code, 'code', 'not-found')),
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1077:  test('throws ProjectRepoException(\'invalid-state-transition\') when project is already in draft', () async {
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1079:    final repo = ProjectRepo(firestore: firestore, shopIdProvider: ShopIdProvider('shop_1'));
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1093:      throwsA(isA<ProjectRepoException>().having((e) => e.code, 'code', 'invalid-state-transition')),
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1118:  /// Throws [ProjectRepoException] with codes:
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1137:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1142:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1159:        'previousAmountReceivedByShop': (data['amountReceivedByShop'] as num?)?.toInt() ?? 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1183:// by ProjectRepo.applyOperatorRevertPatch in the same transaction as the
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1222:  //           amountReceivedByShop == 0.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1227:   && request.resource.data.amountReceivedByShop == 0
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1245:        state: 'paid', totalAmount: 100, amountReceivedByShop: 100,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1253:        amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1275:In `packages/lib_core/test/cross_tenant_integrity_test.dart`, add a test that verifies `ProjectRepo.applyOperatorRevertPatch` exists and returns the right shape (similar to the existing tests for `applyOperatorMarkPaidPatch`). r3 reordering: this step runs BEFORE the full verification step so that the verification can legitimately assert "all 22 cross-tenant tests pass." Adding the test only after the verification step (as r2 had it) would mean the verification step ran with 21 tests, then a new test was added without a re-run — Codex r2 flagged this as incoherent.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1277:- [ ] **Step 6.9: Run all rules tests + ProjectRepo unit tests + cross-tenant integrity test**
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1298:- Add ProjectRepo.applyOperatorRevertPatch — transaction nulls
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1303:  + nulled timestamps + amountReceivedByShop == 0.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1307:- 4 ProjectRepo unit tests + 5 rules tests + 1 cross-tenant shape test.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1325:**Verification gate (Phase 6):** 154 rules + 428 unit + 22 cross-tenant tests all green (r3). ProjectRepo.applyOperatorRevertPatch is reachable from shopkeeper_app imports. **Audit scope check:** The PR description and commit message both explicitly call out that the audit is best-effort, NOT authoritative — Codex r3 will flag a missing disclosure.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1629:      state: 'committed', totalAmount: 100, amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1742:        amountReceivedByShop: totalAmount,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1788:*r2 deltas vs r1:* +1 rules test in 5B (the `amountReceivedByShop == 0` accept test added to prove `createDraft` still works); +3 CF unit tests in 7 (authorRole bhaiya/beta/munshi cases now explicit, plus unknown-role defensive test).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1815:- [x] **Codex r1 #1 (Phase 5B allowlist breaks createDraft):** D3 + Step 5B.1 + Step 5B.3 + Step 5B.6 updated. Allowlist now includes `amountReceivedByShop` constrained to `== 0`. New green-path test mirrors the exact `ProjectRepo.createDraft` body (project_repo.dart:472-487). 5B count is now 5 tests (not 4).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1832:- [x] **Codex r3 #3 (Phase 5B Files-list test count):** The Phase 5B section's `**Files:**` list at line 432 still said `(4 new tests)`. Updated to `(5 new tests: customerId mismatch denied, amountReceivedByShop != 0 denied, paidAt pre-set denied, amountReceivedByShop == 0 accepted, full ProjectRepo.createDraft body accepted)` — matches §4 file table and Step 5B.1 verbatim.
.\packages\lib_core\test\invoice\invoice_template_test.dart:53:      amountReceivedByShop: 45000,
.\docs\reviews\codex-20260428-1937-pass.md:325:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1937-pass.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1937-pass.md:796:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1937-pass.md:948:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1937-pass.md:1080:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1937-pass.md:1268:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1937-pass.md:1384:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1937-pass.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1937-pass.md:1437:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1937-pass.md:1525:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1937-pass.md:1546:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1937-pass.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1937-pass.md:2506:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1937-pass.md:2514:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1937-pass.md:4243:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1937-pass.md:4258:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1937-pass.md:4299:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1937-pass.md:4309:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1937-pass.md:4317:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1937-pass.md:5768:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1937-pass.md:5776:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1937-pass.md:5890:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1937-pass.md:5905:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1937-pass.md:5946:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1937-pass.md:5956:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1937-pass.md:5964:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1937-pass.md:7301:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1937-pass.md:7309:                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1937-pass.md:7342:                                 'amountReceivedByShop', 'paidAt',
.\docs\reviews\codex-20260428-1937-pass.md:8563:packages/lib_core/lib/src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-1959-p0final.md:325:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1959-p0final.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1959-p0final.md:796:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1959-p0final.md:948:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1959-p0final.md:1080:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1959-p0final.md:1268:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1959-p0final.md:1384:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1959-p0final.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1959-p0final.md:1437:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1959-p0final.md:1525:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1959-p0final.md:1546:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1959-p0final.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1959-p0final.md:2506:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1959-p0final.md:2514:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1959-p0final.md:4406:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1959-p0final.md:4421:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1959-p0final.md:4462:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1959-p0final.md:4472:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1959-p0final.md:4480:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1959-p0final.md:4650:has no whatsappNumber configureddisplayNameEnglishtotalAmountamountReceivedByShoplineItemsCountlineItemslengthshopDispl
.\docs\reviews\codex-20260428-1959-p0final.md:4818:ctRepoExceptionProjectRepoException(ProjectRepo_projectsCollectionprojectsapplyCustomerPatchapplyCustomerPatch(projectI
.\docs\reviews\codex-20260428-1959-p0final.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 272667)
.\apps\customer_app\test\features\project\payment_controller_test.dart:7:// (ProjectRepo on a fake Firestore) and verify the Phase 3 contract:
.\apps\customer_app\test\features\project\payment_controller_test.dart:12://   4. None of these write amountReceivedByShop or paidAt
.\apps\customer_app\test\features\project\payment_controller_test.dart:25:  late ProjectRepo repo;
.\apps\customer_app\test\features\project\payment_controller_test.dart:30:    repo = ProjectRepo(
.\apps\customer_app\test\features\project\payment_controller_test.dart:47:      'amountReceivedByShop': 0,
.\apps\customer_app\test\features\project\payment_controller_test.dart:64:    expect((data['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
.\apps\customer_app\test\features\project\payment_controller_test.dart:83:    expect((data['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
.\apps\customer_app\test\features\project\payment_controller_test.dart:96:    expect((data['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:9:**Architecture:** Today the customer's "I paid" tap and the COD button can both move state past `committed` without any operator confirmation, and `amountReceivedByShop` is set to `totalAmount` at *commit* time — so the Triple Zero invariant `amountReceivedByShop == totalAmount` is *always* trivially satisfied at every later checkpoint. This plan splits payment intent (customer's claim) from payment confirmation (operator's verification). Customer UPI/bank transfer transition `committed → awaiting_verification`; COD stays in `committed` and only sets `paymentMethod`. Operator mark-paid becomes a typed transactional patch that atomically sets `state=paid`, `amountReceivedByShop=totalAmount`, `paidAt`, and `paymentMethod`. Close becomes a typed patch that re-asserts Triple Zero. Rules block customer writes of `state ∈ {paid, delivering, closed}` and customer mutations of `amountReceivedByShop` / `paidAt`. No PSP integration is added — that path stays open for a future system-only `applySystemPatch` write.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:21:| F1 | `applyCustomerCommitPatch` sets `amountReceivedByShop = totalAmount` at commit | `project_patch.dart:118-120`, `project_repo.dart:319` | Triple Zero invariant becomes always-true on every later checkpoint | Money has not been received at commit; setting the field then is a lie that disarms every downstream check |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:24:| F4 | Customer rule allowlist permits `state`, `amountReceivedByShop`, `paidAt` | `firestore.rules:461-477` | A REST client bypassing Dart typed patches can write `state: paid` directly from `committed` (valid transition) and self-write `amountReceivedByShop`+`paidAt` | Typed patches are compile-time only; rules are the runtime gate and are too permissive |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:26:| F6 | Generic `applyOperatorPatch(state: paid, paidAt: now)` has no precondition | `project_repo.dart:128-144`, called from `project_detail_screen.dart:768-774` | Operator marks paid without writing `amountReceivedByShop` or `paymentMethod` | Money-state mutation is untyped at the repo layer; relies entirely on rule layer to catch missing fields, but rule does not require Triple Zero at `paid` (only at `closed`) |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:36:### D1. `amountReceivedByShop` becomes "money the operator has actually received"
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:40:**Migration impact:** existing in-flight projects with `amountReceivedByShop == totalAmount && state == committed` are stale-but-harmless. The new rules only enforce the invariant on *new* transitions. No data migration job is needed; the synthetic shop_0 seeder updates to the new shape. Existing test fixtures in `tools/src/cross_tenant_integrity.test.ts` that pre-set `amountReceivedByShop` need to be updated where they assert behavior on the commit→paid path.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:50:`applyCustomerCodPatch` no longer transitions state. It writes `paymentMethod = 'cod'` only and stays in `committed`. The shopkeeper sees a "नकद — डिलीवरी पर" badge on the project list. The operator, at handoff time, runs the typed mark-paid patch which transitions `committed → paid` and sets `amountReceivedByShop = totalAmount`. Then `paid → delivering → closed` follows the normal operator state machine.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:56:New `ProjectOperatorMarkPaidPatch` + `ProjectRepo.applyOperatorMarkPaidPatch`. Source state must be `committed` or `awaiting_verification`. The repo transaction reads the snapshot, asserts state precondition, and writes `state=paid`, `amountReceivedByShop=totalAmount` (computed from server snapshot), `paidAt=serverTimestamp`, `paymentMethod=<arg>` atomically. Rejects with typed exception codes on failure. The generic `applyOperatorPatch` adds a runtime guard that throws if a caller attempts `state ∈ {paid, closed}` OR a direct write of any settlement field (`amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod`) — defense-in-depth that points callers at the typed methods.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:60:New `ProjectOperatorClosePatch` + `ProjectRepo.applyOperatorClosePatch`. Source state must be `paid` or `delivering`. The repo transaction reads the snapshot, asserts `amountReceivedByShop == totalAmount` (Triple Zero), and writes `state=closed`, `closedAt=serverTimestamp`, and (if not already set) `deliveredAt=serverTimestamp`. The existing rule-layer Triple Zero check at close stays — defense-in-depth. The `applyOperatorPatch(state: closed)` callsite is removed.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:62:### D6. Rules: customer cannot write `state ∈ {paid, delivering, closed}` and cannot mutate `amountReceivedByShop` / `paidAt`
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:64:The customer transition allowlist is reduced to `state ∈ {committed, awaiting_verification, cancelled}`. The customer field allowlist drops `amountReceivedByShop` and `paidAt`. Shadow fields (F7) are also removed from the allowlist. Operator allowlist is unchanged except for explicit Triple Zero gating on `state == paid`.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:68:Currently the rule checks Triple Zero only at `state == 'closed'`. Phase 3 extends this to: `state ∈ {paid, closed}` requires `amountReceivedByShop == totalAmount`. This catches REST-bypass attempts that try to write `state: paid` without the matching money-field update.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:79:- The Phase 2 ProjectRepo write-boundary contract is preserved — every callsite keeps using the typed patches.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:88:| `packages/lib_core/lib/src/models/project_patch.dart` | Modify `ProjectCustomerCommitPatch` (drop `amountReceivedByShop`); modify `ProjectCustomerPaymentPatch` (target `awaiting_verification`); modify `ProjectCustomerCodPatch` (no state); add `ProjectOperatorMarkPaidPatch`; add `ProjectOperatorClosePatch` |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:89:| `packages/lib_core/lib/src/repositories/project_repo.dart` | Modify `applyCustomerCommitPatch` (remove `amountReceivedByShop` set); modify `applyCustomerPaymentPatch` (target awaiting_verification); modify `applyCustomerCodPatch` (no state transition; committed-state assertion retained); add `applyOperatorMarkPaidPatch`; add `applyOperatorClosePatch`; add runtime guard in `applyOperatorPatch` |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:101:| `tools/src/seed_synthetic_shop_0.ts` | Update if it currently seeds `amountReceivedByShop` at commit (no change to invariant; just align fixture) |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:135:### A.1 — `ProjectCustomerCommitPatch` no longer sets `amountReceivedByShop`
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:143:      expect(data['amountReceivedByShop'], data['totalAmount']);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:144:      expect(data['amountReceivedByShop'], 18000);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:151:      // Phase 3: amountReceivedByShop stays 0 at commit. The Triple Zero
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:154:      expect(data['amountReceivedByShop'], 0);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:162:      expect(snap.data()!['amountReceivedByShop'], 0); // was 30000
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:173:Edit `packages/lib_core/lib/src/models/project_patch.dart` lines 112-124. Remove the `amountReceivedByShop` write:
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:181:      // Phase 3: totalAmount is set at commit; amountReceivedByShop stays
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:212:git commit -m "feat(phase3-A1): commit no longer pre-sets amountReceivedByShop
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:237:      // Critically, the customer cannot self-write amountReceivedByShop.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:238:      expect(snap.data()!['amountReceivedByShop'], 0);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:255:        'amountReceivedByShop': 5000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:265:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:274:Also update the seed helper `seedCommittedProject` (line 237) to set `amountReceivedByShop: 0` instead of `totalAmount`.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:310:- [ ] **Step A.2.4: Patch `ProjectRepo.applyCustomerPaymentPatch`**
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:330:        throw const ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:337:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:392:        'amountReceivedByShop': 0,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:412:      expect(snap.data()!['amountReceivedByShop'], 0);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:424:        'amountReceivedByShop': 0,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:434:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:464:    // badge. The operator marks paid (and increments amountReceivedByShop)
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:473:- [ ] **Step A.3.4: Patch `ProjectRepo.applyCustomerCodPatch`**
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:489:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:493:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:551:      int amountReceivedByShop = 0,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:561:        'amountReceivedByShop': amountReceivedByShop,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:568:    test('committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:580:      expect(data['amountReceivedByShop'], 18000); // == totalAmount
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:595:      expect(data['amountReceivedByShop'], 18000);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:605:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:616:        amountReceivedByShop: 18000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:623:        throwsA(isA<ProjectRepoException>()),
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:634:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:648:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:672:///   4. Writes state=paid, amountReceivedByShop=totalAmount, paidAt=server,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:698:      'amountReceivedByShop': totalAmount,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:705:- [ ] **Step B.1.4: Add `applyOperatorMarkPaidPatch` to ProjectRepo**
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:712:  /// amountReceivedByShop=totalAmount, paidAt=server, paymentMethod=arg.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:714:  /// Throws ProjectRepoException with codes:
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:723:      throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:733:        throw const ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:742:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:750:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:783:amountReceivedByShop, paidAt, paymentMethod. Resolves audit finding F6."
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:801:      int amountReceivedByShop = 18000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:812:        'amountReceivedByShop': amountReceivedByShop,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:858:        amountReceivedByShop: 17000, // mismatch
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:866:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:877:        amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:884:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:919:- [ ] **Step B.2.4: Add `applyOperatorClosePatch` to ProjectRepo**
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:935:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:940:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:947:      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:949:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:951:          'Cannot close: amountReceivedByShop ($received) '
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:988:rejects close when amountReceivedByShop != totalAmount."
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:993:The guard rejects two attack vectors on the generic patch: (a) state transitions to `paid`/`closed` (must go through typed mark-paid / close), and (b) any direct write of money-settlement fields — `amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod` — outside the typed methods. Settlement fields are only legitimately written atomically with the typed paid/close transactions; allowing the generic patch to set them silently re-opens audit-trail gaps. The generic patch retains: state transitions to `delivering`, customer-info fields (`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), the `lineItems`/`totalAmount` revert paths, and `committedAt`/`deliveredAt` timestamps used outside the typed methods, plus the Phase 2 `lastMessagePreview`/`lastMessageAt` transitional write (which goes through `applyOperatorPatch`-equivalent set, not through this method directly).
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1010:        'amountReceivedByShop': rec,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1025:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1038:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1044:    test('rejects amountReceivedByShop write via generic operator patch',
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1050:          const ProjectOperatorPatch(amountReceivedByShop: 1000),
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1052:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1065:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1078:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1091:        throwsA(isA<ProjectRepoException>().having(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1141:      throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1150:    // amountReceivedByShop without the matching state move + Triple Zero
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1153:    if (patch.amountReceivedByShop != null ||
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1157:      throw const ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1159:        'settlement fields (amountReceivedByShop, paidAt, closedAt, '
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1173:> **Implementer note on the revert path:** `ProjectOperatorRevertPatch` (`project_patch.dart:269`) writes `amountReceivedByShop: 0`, `paidAt: null`, `closedAt: null` as part of resetting a project to draft. Today there is no `applyOperatorRevertPatch` repo method; the revert flow is on the deferred backlog. If/when it ships, it must use a dedicated typed method (mirroring mark-paid / close) — NOT route through `applyOperatorPatch` — exactly because of this guard. Document this with an inline comment in `project_patch.dart` so the future implementer of revert sees the constraint.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1187:write of amountReceivedByShop, paidAt, closedAt, or paymentMethod. These
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1209:                final projectRepo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1214:                // amountReceivedByShop, and paymentMethod.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1234:                final projectRepo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1387:                           //     paymentMethod, customerVpa, amountReceivedByShop,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1432:Removed from any customer allowlist: `amountReceivedByShop`, `paidAt`, `paymentConfirmedByCustomer`, `cancelledAt`, `cancelledByRole`, `codConfirmedAt`, `bankTransferMarkedAt`. (Confirmed unused via grep.) `paymentMethod` and `customerVpa` survive only inside branch (3); `lineItems` survives only inside branch (1); `committedAt` survives only inside branch (2).
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1447:                        || request.resource.data.amountReceivedByShop
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1453:This catches a REST client that tries to write `state: paid` without also writing `amountReceivedByShop = totalAmount`.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1470:- Customer cannot mutate amountReceivedByShop or paidAt
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1483:### E.1 — Update existing seeds that pre-set `amountReceivedByShop` at commit
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1487:Search the test file for `state: 'committed'` seeds that set `amountReceivedByShop: 15000` — those reflect the old behavior. Update them to `amountReceivedByShop: 0` (the Phase 3 baseline). Specifically: lines 1619, 1775, 1806 already in cross_tenant_integrity.test.ts. The line 1619 seed for committed/paid/delivering uses ternary `state === 'draft' ? 0 : 15000` — change to `state === 'paid' ? 15000 : 0` (only paid has money received).
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1489:- [ ] **Step E.1.2: The `paid` seeds keep amountReceivedByShop = totalAmount**
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1491:Lines 755, 768, 786 (Triple Zero invariant tests) seed `state: 'delivering'`. The new rule fires Triple Zero on `paid` AND `closed`. The `delivering` state is OK to have any amountReceivedByShop value pre-write — only the post-write state matters. But the `assertSucceeds` for `state: 'closed'` needs the post-write amountReceivedByShop to == totalAmount, which they already enforce. No change needed.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1500:  // closed, cannot mutate amountReceivedByShop or paidAt; operator paid/closed
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1525:            amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1567:        amountReceivedByShop: 15000, // even pre-fixed, customer is blocked
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1596:            amountReceivedByShop: 15000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1602:    test('customer cannot mutate amountReceivedByShop via REST', async () => {
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1613:          .update({ amountReceivedByShop: 15000, updatedAt: new Date() }),
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1697:        amountReceivedByShop: 15000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1792:        amountReceivedByShop: 15000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2081:    test('operator mark-paid REJECTED if amountReceivedByShop != totalAmount',
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2094:            amountReceivedByShop: 14000, // != totalAmount 15000
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2114:            amountReceivedByShop: 15000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2134:            amountReceivedByShop: 15000,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2158:- customer amountReceivedByShop / paidAt mutations blocked
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2194://   4. None of these write amountReceivedByShop or paidAt
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2240:      'amountReceivedByShop': 0,
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2250:    final repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2267:    expect(data['amountReceivedByShop'], 0);
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2273:    final repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2294:    final repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2315:> **Note for the implementing agent:** verify the actual Riverpod wiring of `PaymentController` and `FirebaseFirestore` in `apps/customer_app/lib/main.dart`. If `FirebaseFirestore.instance` is used directly inside the controller (as it is today, see `payment_controller.dart:240`), drive the test through `ProjectRepo` directly as shown — that exercises the same repo path the controller uses. If a Firestore provider exists, override it on the container instead.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2499:- [ ] **Step H.1.1: Inspect the seeder for hardcoded `amountReceivedByShop` at commit/post-commit states**
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2501:Current state (per audit): seeder sets `amountReceivedByShop: 0` for draft projects (correct under Phase 3). Search for any seed entries with `state: 'committed'` and `amountReceivedByShop: <totalAmount>`. If found, change to 0 to match the new post-Phase-3 expectation. (Verified at line 194 — currently correct.)
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2553:1. UPI tap → expect "shopkeeper will verify" copy. Project doc shows `state: awaiting_verification, paymentMethod: upi, amountReceivedByShop: 0`.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2554:2. COD tap → expect "नकद — डिलीवरी पर" copy. Project doc shows `state: committed, paymentMethod: cod, amountReceivedByShop: 0`.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2559:4. For the awaiting_verification project, tap "भुगतान मिला" → project becomes `state: paid, amountReceivedByShop: totalAmount, paidAt: <ts>, paymentMethod: upi`.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2585:| closed requires `amountReceivedByShop == totalAmount` | Task B.2 (repo) + Task D.3 (rule) — both layers |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2586:| customer cannot mutate `amountReceivedByShop` | Task D.1 + D.2 (rule allowlist) + Task E.2 (test) |
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2588:| Repo transaction tests | Task A test updates + B.1/B.2/B.3 new tests (B.3 covers paid/closed/amountReceivedByShop/paidAt/closedAt/paymentMethod) |
.\docs\reviews\codex-20260428-1933-clean.md:320:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1933-clean.md:558:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1933-clean.md:791:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1933-clean.md:943:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1933-clean.md:1075:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1933-clean.md:1263:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1933-clean.md:1379:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1933-clean.md:1424:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1933-clean.md:1432:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1933-clean.md:1520:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1933-clean.md:1541:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1933-clean.md:1660:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1933-clean.md:2501:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1933-clean.md:2509:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1933-clean.md:4227:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1933-clean.md:4242:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1933-clean.md:4283:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1933-clean.md:4293:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1933-clean.md:4301:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1933-clean.md:4427:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1933-clean.md:4435:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1933-clean.md:6402:packages\lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-1933-clean.md:6435:packages\lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\packages\lib_core\test\repositories\project_repo_test.dart:2:// ProjectRepo tests â€” commit transaction + Triple Zero invariant (C3.4 AC #4).
.\packages\lib_core\test\repositories\project_repo_test.dart:6://   2. Triple Zero invariant: amountReceivedByShop == totalAmount
.\packages\lib_core\test\repositories\project_repo_test.dart:24:  late ProjectRepo repo;
.\packages\lib_core\test\repositories\project_repo_test.dart:29:    repo = ProjectRepo(
.\packages\lib_core\test\repositories\project_repo_test.dart:50:      'amountReceivedByShop': 0,
.\packages\lib_core\test\repositories\project_repo_test.dart:105:    test('Triple Zero invariant: amountReceivedByShop == totalAmount at commit',
.\packages\lib_core\test\repositories\project_repo_test.dart:127:      // Phase 3: amountReceivedByShop is NOT set by the commit patch. The
.\packages\lib_core\test\repositories\project_repo_test.dart:128:      // field stays at whatever createDraft seeded (0). The Triple Zero
.\packages\lib_core\test\repositories\project_repo_test.dart:133:      expect((data['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
.\packages\lib_core\test\repositories\project_repo_test.dart:136:      expect(data['amountReceivedByShop'], isNot(equals(data['totalAmount'])));
.\packages\lib_core\test\repositories\project_repo_test.dart:158:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:177:        throwsA(isA<ProjectRepoException>()),
.\packages\lib_core\test\repositories\project_repo_test.dart:204:      expect((snap.data()!['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
.\packages\lib_core\test\repositories\project_repo_test.dart:213:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:229:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:243:    /// Helper: seed a committed project. Phase 3: amountReceivedByShop = 0
.\packages\lib_core\test\repositories\project_repo_test.dart:247:      int amountReceivedByShop = 0,
.\packages\lib_core\test\repositories\project_repo_test.dart:257:        'amountReceivedByShop': amountReceivedByShop,
.\packages\lib_core\test\repositories\project_repo_test.dart:278:      // Critically, the customer cannot self-write amountReceivedByShop; it
.\packages\lib_core\test\repositories\project_repo_test.dart:280:      expect((snap.data()!['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
.\packages\lib_core\test\repositories\project_repo_test.dart:293:        'amountReceivedByShop': 5000,
.\packages\lib_core\test\repositories\project_repo_test.dart:303:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:319:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:342:        'amountReceivedByShop': 0,
.\packages\lib_core\test\repositories\project_repo_test.dart:373:      // amountReceivedByShop must remain 0 — no money has changed hands.
.\packages\lib_core\test\repositories\project_repo_test.dart:374:      expect((snap.data()!['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
.\packages\lib_core\test\repositories\project_repo_test.dart:386:        'amountReceivedByShop': 0,
.\packages\lib_core\test\repositories\project_repo_test.dart:396:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:413:      int amountReceivedByShop = 0,
.\packages\lib_core\test\repositories\project_repo_test.dart:423:        'amountReceivedByShop': amountReceivedByShop,
.\packages\lib_core\test\repositories\project_repo_test.dart:430:    test('committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
.\packages\lib_core\test\repositories\project_repo_test.dart:442:      expect(data['amountReceivedByShop'], 18000); // == totalAmount
.\packages\lib_core\test\repositories\project_repo_test.dart:457:      expect(data['amountReceivedByShop'], 18000);
.\packages\lib_core\test\repositories\project_repo_test.dart:467:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:478:        amountReceivedByShop: 18000,
.\packages\lib_core\test\repositories\project_repo_test.dart:485:        throwsA(isA<ProjectRepoException>()),
.\packages\lib_core\test\repositories\project_repo_test.dart:496:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:510:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:527:      int amountReceivedByShop = 18000,
.\packages\lib_core\test\repositories\project_repo_test.dart:538:        'amountReceivedByShop': amountReceivedByShop,
.\packages\lib_core\test\repositories\project_repo_test.dart:588:        amountReceivedByShop: 17000, // mismatch
.\packages\lib_core\test\repositories\project_repo_test.dart:596:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:607:        amountReceivedByShop: 0,
.\packages\lib_core\test\repositories\project_repo_test.dart:614:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:637:        'amountReceivedByShop': rec,
.\packages\lib_core\test\repositories\project_repo_test.dart:652:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:665:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:671:    test('rejects amountReceivedByShop write via generic operator patch',
.\packages\lib_core\test\repositories\project_repo_test.dart:677:          const ProjectOperatorPatch(amountReceivedByShop: 1000),
.\packages\lib_core\test\repositories\project_repo_test.dart:679:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:692:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:705:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:718:        throwsA(isA<ProjectRepoException>().having(
.\packages\lib_core\test\repositories\project_repo_test.dart:748:  // Phase 2 new methods: createDraft, applyCustomerDraftLineItemPatch,
.\packages\lib_core\test\repositories\project_repo_test.dart:766:    // createDraft
.\packages\lib_core\test\repositories\project_repo_test.dart:769:    test('createDraft stores document with correct fields', () async {
.\packages\lib_core\test\repositories\project_repo_test.dart:770:      final id = await repo.createDraft(
.\packages\lib_core\test\repositories\project_repo_test.dart:782:      expect(data['amountReceivedByShop'], equals(0));
.\packages\lib_core\test\repositories\project_repo_test.dart:793:      final id = await repo.createDraft(
.\packages\lib_core\test\repositories\project_repo_test.dart:834:        throwsA(isA<ProjectRepoException>()),
.\packages\lib_core\test\repositories\project_repo_test.dart:847:        throwsA(isA<ProjectRepoException>()),
.\packages\lib_core\test\repositories\project_repo_test.dart:856:      final id = await repo.createDraft(
.\packages\lib_core\test\repositories\project_repo_test.dart:874:        throwsA(isA<ProjectRepoException>()),
.\packages\lib_core\test\repositories\project_repo_test.dart:887:        throwsA(isA<ProjectRepoException>()),
.\packages\lib_core\test\repositories\project_repo_test.dart:902:        'amountReceivedByShop': 0,
.\packages\lib_core\test\repositories\project_repo_test.dart:934:        throwsA(isA<ProjectRepoException>()),
.\packages\lib_core\test\repositories\project_repo_test.dart:957:        throwsA(isA<ProjectRepoException>()),
.\docs\reviews\codex-20260428-1956-p0only.md:325:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1956-p0only.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1956-p0only.md:796:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1956-p0only.md:948:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1956-p0only.md:1080:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1956-p0only.md:1268:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1956-p0only.md:1384:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1956-p0only.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1956-p0only.md:1437:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1956-p0only.md:1525:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1956-p0only.md:1546:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1956-p0only.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1956-p0only.md:2506:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1956-p0only.md:2514:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1956-p0only.md:4336:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1956-p0only.md:4351:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1956-p0only.md:4392:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1956-p0only.md:4402:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1956-p0only.md:4410:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1956-p0only.md:4502:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1956-p0only.md:4510:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1956-p0only.md:6546:///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\docs\reviews\codex-20260428-1956-p0only.md:6589:    @Default(0) int amountReceivedByShop,
.\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:19://      amountReceivedByShop=totalAmount, paidAt non-null.
.\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:59:    'amountReceivedByShop': 0,
.\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:126:      expect(data['amountReceivedByShop'], 18000,
.\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:127:          reason: 'Triple Zero: amountReceivedByShop = totalAmount');
.\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:68:      // amountReceivedByShop is set before close.
.\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:75:      // skip the typed mark-paid path and end up with amountReceivedByShop
.\docs\reviews\codex-20260428-1949-final2.md:371:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1949-final2.md:609:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1949-final2.md:842:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1949-final2.md:994:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1949-final2.md:1126:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1949-final2.md:1314:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1949-final2.md:1430:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1949-final2.md:1475:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1949-final2.md:1483:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1949-final2.md:1571:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1949-final2.md:1592:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1949-final2.md:1711:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1949-final2.md:2552:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1949-final2.md:2560:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1949-final2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 297122)
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:5:**Goal:** Replace every direct `FirebaseFirestore.instance.collection('projects').doc(...).set/update/delete` call in the app layer with a typed `ProjectRepo` method, add missing repo methods where none exist, and then tighten `firestore.rules` to match the audited write model.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:7:**Architecture:** `ProjectRepo` (in `packages/lib_core`) is the single authorised write path for the `projects` collection. Today several app controllers bypass it. This plan adds four missing repo methods, routes all **seven** direct-write callsites through the repo, and then hardens the Firestore rules to enforce the audited partition. The eighth callsite (`shopkeeper_chat_screen.dart` lastMessagePreview) is a documented transitional exception deferred to Phase 3 — only a comment is added there. No new collections, no schema changes, no Cloud Function changes.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:17:`ProjectRepo.applyOperatorPatch()` and all other repo write methods already inject `updatedAt = FieldValue.serverTimestamp()` unconditionally (see `project_repo.dart:137`). Removing `updatedAt` from the operator allowlist in rules would silently break every operator write. **Decision: keep `updatedAt` in the operator allowlist.** Document that a future slice should make `updatedAt` truly system-owned by removing it from `applyOperatorPatch` and routing it to `applySystemPatch` only.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:31:### `ProjectRepo` instantiation pattern
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:35:final projectRepo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:48:| `apps/customer_app/lib/features/project/draft_controller.dart` | `_createDraftProject()` | Project create | New `ProjectRepo.createDraft()` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:49:| `apps/customer_app/lib/features/project/draft_controller.dart` | `_updateDraftLineItems()` | Draft line item update | New `ProjectRepo.applyCustomerDraftLineItemPatch()` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:50:| `apps/customer_app/lib/features/project/draft_controller.dart` | `_deleteProject()` | Draft delete | New `ProjectRepo.deleteDraft()` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:51:| `apps/customer_app/lib/features/chat/chat_controller.dart` | `acceptPriceProposal()` | Price negotiation transaction | New `ProjectRepo.applyCustomerPriceAcceptancePatch()` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:52:| `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` | `_confirmMarkDelivering()` | State: paid → delivering | Use `ProjectRepo.applyOperatorPatch()` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:53:| `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` | `_confirmMarkPaid()` | State: committed → paid | Use `ProjectRepo.applyOperatorPatch()` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:54:| `apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart` | `_confirmDelivery()` | State: delivering → closed | Use `ProjectRepo.applyOperatorPatch()` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:65:| `packages/lib_core/lib/src/repositories/project_repo.dart` | Add 4 new methods: `createDraft`, `applyCustomerDraftLineItemPatch`, `deleteDraft`, `applyCustomerPriceAcceptancePatch` |
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:76:## Task B: Add missing `ProjectRepo` methods
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:83:- [ ] **Step B.2: Add `createDraft` method**
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:89:  /// customer_app via DraftController._createDraftProject.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:94:  Future<String> createDraft({
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:107:      'amountReceivedByShop': 0,
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:116:    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:123:  /// and that state == 'draft' before writing. Throws [ProjectRepoException]
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:137:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:141:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:162:  /// and that state == 'draft' before deleting. Throws [ProjectRepoException]
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:170:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:174:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:190:  /// Throws [ProjectRepoException] if the project doesn't exist, the state
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:201:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:206:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:228:        throw ProjectRepoException(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:266:- [ ] **Step C.1: `draft_controller.dart` — replace `_createDraftProject`**
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:268:Find `_createDraftProject` (currently constructs a raw `projectData` map and calls `firestore.collection('projects').doc(projectId).set(projectData)`).
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:270:Replace the entire `_createDraftProject` method body with:
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:273:  Future<void> _createDraftProject(List<LineItem> items) async {
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:279:    final repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:284:    final projectId = await repo.createDraft(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:336:    final repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:356:    final repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:373:    final repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:395:    } on ProjectRepoException catch (e) {
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:428:final projectRepo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:459:final projectRepo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:494:final projectRepo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:545:  group('ProjectRepo new methods (Phase 2)', () {
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:547:    late ProjectRepo repo;
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:553:      repo = ProjectRepo(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:569:    test('createDraft returns a non-empty projectId and stores the document',
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:580:      final id = await repo.createDraft(customerUid: customerUid, items: items);
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:590:      expect(data['amountReceivedByShop'], equals(0));
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:595:      // createDraft seeds lineItemsCount=1 (one item). After updating with
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:599:      final projectId = await repo.createDraft(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:611:      // lineItemsCount == 1 at this point (set by createDraft).
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:643:      final projectId = await repo.createDraft(
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:685:        throwsA(isA<ProjectRepoException>()),
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:703:        throwsA(isA<ProjectRepoException>()),
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:722:        'amountReceivedByShop': 0,
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:760:        throwsA(isA<ProjectRepoException>()),
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:870:            amountReceivedByShop: 15000,
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:901:            amountReceivedByShop: 15000,
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:920:            amountReceivedByShop: 0,
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:981:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:997:                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1004:                              // updatedAt: ProjectRepo.applyOperatorPatch() injects this.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1071:- Add ProjectRepo.createDraft, applyCustomerDraftLineItemPatch,
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1098:- [x] **Task B (add repo methods)** — 5 new methods added to `ProjectRepo`; all accept typed inputs, no `Map<String, dynamic>` parameters.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1108:**`lineItemsCount` gap fixed (Option B)** — `applyCustomerDraftLineItemPatch` does not write `lineItemsCount`. `createDraft` still writes it at creation time. Test verifies that after an update the value remains at the original create-time count (1), not the new item count (2), proving the update path is clean. `data.containsKey('lineItemsCount')` is no longer tested (the field exists from create time).
.\docs\reviews\codex-20260428-1919-final.md:316:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1919-final.md:554:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1919-final.md:787:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1919-final.md:939:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1919-final.md:1071:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1919-final.md:1259:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1919-final.md:1375:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1919-final.md:1420:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1919-final.md:1428:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1919-final.md:1516:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1919-final.md:1537:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1919-final.md:1656:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1919-final.md:2497:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1919-final.md:2505:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1919-final.md:4195:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1919-final.md:4210:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1919-final.md:4251:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1919-final.md:4261:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1919-final.md:4269:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1919-final.md:5296:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1919-final.md:5304:                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1919-final.md:5337:                                 'amountReceivedByShop', 'paidAt',
.\docs\reviews\codex-20260428-1919-final.md:6033:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1919-final.md:6041:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1919-final.md:7400:packages/lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-1919-final.md:7874:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"unreadCountForCustomer|amountReceivedByShop|state: 'closed'|closedAt|paymentConfirmedByCustomer|updatedAt\" apps packages/lib_core | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-20260428-1919-final.md:7876:packages/lib_core\test\cross_tenant_integrity_test.dart:15://     Project has the `amountReceivedByShop` invariant, and the three
.\docs\reviews\codex-20260428-1919-final.md:7877:packages/lib_core\test\cross_tenant_integrity_test.dart:142:    // Project Triple Zero invariant (amountReceivedByShop == totalAmount)
.\docs\reviews\codex-20260428-1919-final.md:7878:packages/lib_core\test\cross_tenant_integrity_test.dart:149:          amountReceivedByShop: 0,
.\docs\reviews\codex-20260428-1919-final.md:7879:packages/lib_core\test\cross_tenant_integrity_test.dart:154:      test('amountReceivedByShop == totalAmount satisfies', () {
.\docs\reviews\codex-20260428-1919-final.md:7880:packages/lib_core\test\cross_tenant_integrity_test.dart:157:          amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1919-final.md:7881:packages/lib_core\test\cross_tenant_integrity_test.dart:162:      test('amountReceivedByShop < totalAmount VIOLATES', () {
.\docs\reviews\codex-20260428-1919-final.md:7882:packages/lib_core\test\cross_tenant_integrity_test.dart:165:          amountReceivedByShop: 24000, // commission-like leakage
.\docs\reviews\codex-20260428-1919-final.md:7885:packages/lib_core\test\cross_tenant_integrity_test.dart:207:        expect(map.keys, isNot(contains('amountReceivedByShop')));
.\docs\reviews\codex-20260428-1919-final.md:7886:packages/lib_core\test\cross_tenant_integrity_test.dart:211:      test('ProjectOperatorPatch.toFirestoreMap() can emit amountReceivedByShop',
.\docs\reviews\codex-20260428-1919-final.md:7887:packages/lib_core\test\cross_tenant_integrity_test.dart:216:          amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1919-final.md:7888:packages/lib_core\test\cross_tenant_integrity_test.dart:219:        expect(map['amountReceivedByShop'], equals(25000));
.\docs\reviews\codex-20260428-1919-final.md:7889:packages/lib_core\test\cross_tenant_integrity_test.dart:307:          'amountReceivedByShop': 0,
.\docs\reviews\codex-20260428-1919-final.md:7891:packages/lib_core\test\cross_tenant_integrity_test.dart:328:        expect(snap.data()!['amountReceivedByShop'], equals(0));
.\docs\reviews\codex-20260428-1919-final.md:7892:packages/lib_core\test\invoice\invoice_template_test.dart:53:      amountReceivedByShop: 45000,
.\docs\reviews\codex-20260428-1919-final.md:7893:packages/lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:54:  //   amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1919-final.md:7900:packages/lib_core\test\repositories\project_repo_test.dart:6://   2. Triple Zero invariant: amountReceivedByShop == totalAmount
.\docs\reviews\codex-20260428-1919-final.md:7901:packages/lib_core\test\repositories\project_repo_test.dart:49:      'amountReceivedByShop': 0,
.\docs\reviews\codex-20260428-1919-final.md:7903:packages/lib_core\test\repositories\project_repo_test.dart:104:    test('Triple Zero invariant: amountReceivedByShop == totalAmount at commit',
.\docs\reviews\codex-20260428-1919-final.md:7904:packages/lib_core\test\repositories\project_repo_test.dart:127:      expect(data['amountReceivedByShop'], data['totalAmount']);
.\docs\reviews\codex-20260428-1919-final.md:7905:packages/lib_core\test\repositories\project_repo_test.dart:128:      expect(data['amountReceivedByShop'], 18000);
.\docs\reviews\codex-20260428-1919-final.md:7906:packages/lib_core\test\repositories\project_repo_test.dart:196:      expect(snap.data()!['amountReceivedByShop'], 30000);
.\docs\reviews\codex-20260428-1919-final.md:7907:packages/lib_core\test\repositories\project_repo_test.dart:238:      int? amountReceivedByShop,
.\docs\reviews\codex-20260428-1919-final.md:7908:packages/lib_core\test\repositories\project_repo_test.dart:248:        'amountReceivedByShop': amountReceivedByShop ?? totalAmount,
.\docs\reviews\codex-20260428-1919-final.md:7910:packages/lib_core\test\repositories\project_repo_test.dart:273:      // The transaction internally asserts amountReceivedByShop == totalAmount
.\docs\reviews\codex-20260428-1919-final.md:7911:packages/lib_core\test\repositories\project_repo_test.dart:290:        amountReceivedByShop: 21000, // != totalAmount — violation
.\docs\reviews\codex-20260428-1919-final.md:7912:packages/lib_core\test\repositories\project_repo_test.dart:331:        'amountReceivedByShop': 5000,
.\docs\reviews\codex-20260428-1919-final.md:7925:packages/lib_core\lib\src\repositories\project_repo.dart:209:  /// `amountReceivedByShop == totalAmount` must hold (set at commit by C3.4).
.\docs\reviews\codex-20260428-1919-final.md:7926:packages/lib_core\lib\src\repositories\project_repo.dart:238:      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
.\docs\reviews\codex-20260428-1919-final.md:7927:packages/lib_core\lib\src\repositories\project_repo.dart:242:          'amountReceivedByShop ($received) != totalAmount ($totalAmount) — '
.\docs\reviews\codex-20260428-1919-final.md:7929:packages/lib_core\lib\src\repositories\project_repo.dart:265:  ///   4. Sets amountReceivedByShop = totalAmount (Triple Zero invariant)
.\docs\reviews\codex-20260428-1919-final.md:7971:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:237:    // Udhaar total — use unpaid balance (totalAmount - amountReceivedByShop)
.\docs\reviews\codex-20260428-1919-final.md:7972:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:242:        .fold<int>(0, (sum, p) => sum + (p.totalAmount - p.amountReceivedByShop));
.\docs\reviews\codex-20260428-1919-final.md:7978:apps\customer_app\lib\features\project\draft_controller.dart:284:      'amountReceivedByShop': 0,
.\docs\reviews\codex-20260428-1919-final.md:7999:packages/lib_core\lib\src\adapters\comms_channel_whatsapp.dart:127:        _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
.\docs\reviews\codex-20260428-1919-final.md:8005:packages/lib_core\lib\src\models\project_patch.dart:88:/// operator-partition fields (`state`, `committedAt`, `amountReceivedByShop`,
.\docs\reviews\codex-20260428-1919-final.md:8006:packages/lib_core\lib\src\models\project_patch.dart:95:/// Triple Zero invariant (`amountReceivedByShop == totalAmount`) at write time.
.\docs\reviews\codex-20260428-1919-final.md:8007:packages/lib_core\lib\src\models\project_patch.dart:119:      'amountReceivedByShop': totalAmount,
.\docs\reviews\codex-20260428-1919-final.md:8008:packages/lib_core\lib\src\models\project_patch.dart:135:/// `amountReceivedByShop == totalAmount` (set at commit time by C3.4)
.\docs\reviews\codex-20260428-1919-final.md:8009:packages/lib_core\lib\src\models\project_patch.dart:202:/// `amountReceivedByShop` which customer code paths MUST NOT write.
.\docs\reviews\codex-20260428-1919-final.md:8010:packages/lib_core\lib\src\models\project_patch.dart:211:    int? amountReceivedByShop,
.\docs\reviews\codex-20260428-1919-final.md:8012:packages/lib_core\lib\src\models\project_patch.dart:233:    if (amountReceivedByShop != null) {
.\docs\reviews\codex-20260428-1919-final.md:8013:packages/lib_core\lib\src\models\project_patch.dart:234:      out['amountReceivedByShop'] = amountReceivedByShop;
.\docs\reviews\codex-20260428-1919-final.md:8015:packages/lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-1919-final.md:8018:packages/lib_core\lib\src\models\project_patch.dart:288:        // to draft must not carry a non-zero amountReceivedByShop because
.\docs\reviews\codex-20260428-1919-final.md:8019:packages/lib_core\lib\src\models\project_patch.dart:291:        'amountReceivedByShop': 0,
.\docs\reviews\codex-20260428-1919-final.md:8028:packages/lib_core\lib\src\models\project.dart:49:///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\docs\reviews\codex-20260428-1919-final.md:8032:packages/lib_core\lib\src\models\project.dart:92:    @Default(0) int amountReceivedByShop,
.\docs\reviews\codex-20260428-1919-final.md:8035:packages/lib_core\lib\src\models\project.dart:143:  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
.\docs\reviews\codex-20260428-1919-final.md:8036:packages/lib_core\lib\src\models\project.dart:145:  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
.\docs\reviews\codex-20260428-1919-final.md:8042:// ProjectRepo â€” the ONLY way to write to the /shops/{shopId}/projects/* path.
.\docs\reviews\codex-20260428-1919-final.md:8090:class ProjectRepoException implements Exception {
.\docs\reviews\codex-20260428-1919-final.md:8091:  const ProjectRepoException(this.code, this.message);
.\docs\reviews\codex-20260428-1919-final.md:8095:  String toString() => 'ProjectRepoException($code): $message';
.\docs\reviews\codex-20260428-1919-final.md:8103:class ProjectRepo {
.\docs\reviews\codex-20260428-1919-final.md:8104:  ProjectRepo({
.\docs\reviews\codex-20260428-1919-final.md:8115:  static final Logger _log = Logger('ProjectRepo');
.\docs\reviews\codex-20260428-1919-final.md:8205:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\reviews\codex-20260428-1919-final.md:8209:        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8231:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\reviews\codex-20260428-1919-final.md:8235:        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8249:  /// `amountReceivedByShop == totalAmount` must hold (set at commit by C3.4).
.\docs\reviews\codex-20260428-1919-final.md:8251:  /// Throws [ProjectRepoException] if the precondition fails or if the
.\docs\reviews\codex-20260428-1919-final.md:8261:        throw const ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8269:        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8278:      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
.\docs\reviews\codex-20260428-1919-final.md:8280:        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8282:          'amountReceivedByShop ($received) != totalAmount ($totalAmount) â€” '
.\docs\reviews\codex-20260428-1919-final.md:8305:  ///   4. Sets amountReceivedByShop = totalAmount (Triple Zero invariant)
.\docs\reviews\codex-20260428-1919-final.md:8308:  /// Throws [ProjectRepoException] if the precondition fails.
.\docs\reviews\codex-20260428-1919-final.md:8317:        throw const ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8325:        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8335:        throw const ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8348:        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8382:        throw const ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:8389:        throw ProjectRepoException(
.\docs\reviews\codex-20260428-1919-final.md:9102:      await _createDraftProject(updatedItems);
.\docs\reviews\codex-20260428-1919-final.md:9184:      await _createDraftProject(updatedItems);
.\docs\reviews\codex-20260428-1919-final.md:9196:    final projectRepo = ProjectRepo(
.\docs\reviews\codex-20260428-1919-final.md:9214:  Future<void> _createDraftProject(List<LineItem> items) async {
.\docs\reviews\codex-20260428-1919-final.md:9237:      'amountReceivedByShop': 0,
.\packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:53:  //   amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1857-rerun.md:316:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1857-rerun.md:554:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1857-rerun.md:787:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1857-rerun.md:939:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1857-rerun.md:1071:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1857-rerun.md:1259:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1857-rerun.md:1375:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1857-rerun.md:1420:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1857-rerun.md:1428:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1857-rerun.md:1516:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1857-rerun.md:1537:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1857-rerun.md:1656:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1857-rerun.md:2497:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1857-rerun.md:2505:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1857-rerun.md:4169:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1857-rerun.md:4184:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1857-rerun.md:4225:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1857-rerun.md:4235:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1857-rerun.md:4243:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1857-rerun.md:4434:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1857-rerun.md:4442:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1857-rerun.md:8317:398-        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1857-rerun.md:8325:406-                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1857-rerun.md:8966:///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\docs\reviews\codex-20260428-1857-rerun.md:9009:    @Default(0) int amountReceivedByShop,
.\docs\reviews\codex-20260428-1857-rerun.md:9060:  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
.\docs\reviews\codex-20260428-1857-rerun.md:9062:  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
.\docs\reviews\codex-20260428-1857-rerun.md:9285:_bmad-output/planning-artifacts/solution-architecture.md-2642-| `totalAmount`, `amountReceivedByShop`, `lineItemsCount` | Operator | Ops app (price negotiation, line-item edits) |
.\docs\reviews\codex-20260428-1857-rerun.md:9711:        _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
.\packages\lib_core\README.md:102:**Every repo normalizes Firebase errors** to a typed exception (`ProjectRepoException`, `CommsChannelException`, `MediaStoreException`, etc.) with a stable `code` string. Callers route on the code, not on `FirebaseException`.
.\docs\reviews\codex-phase-5a-r2.md:1028:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-phase-5a-r2.md:1034:        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
.\docs\reviews\codex-phase-5a-r2.md:1043:                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-phase-5a-r2.md:1107:                           //     amountReceivedByShop, paidAt.
.\docs\reviews\codex-phase-5a-r2.md:1158:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
.\docs\reviews\codex-phase-5a-r2.md:1174:                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
.\docs\reviews\codex-phase-5a-r2.md:1181:                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
.\docs\reviews\codex-phase-5a-r2.md:2082:          amountReceivedByShop: 0,
.\docs\reviews\codex-phase-5a-r2.md:2377:    test('operator mark-paid REJECTED if amountReceivedByShop != totalAmount',
.\docs\reviews\codex-phase-5a-r2.md:2390:            amountReceivedByShop: 14000, // != totalAmount 15000
.\docs\reviews\codex-phase-5a-r2.md:2410:            amountReceivedByShop: 15000,
.\docs\reviews\codex-phase-5a-r2.md:2430:            amountReceivedByShop: 15000,
.\docs\reviews\codex-20260428-1806.md:316:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-1806.md:554:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-1806.md:787:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-1806.md:939:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-1806.md:1071:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-1806.md:1259:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-1806.md:1375:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-1806.md:1420:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-1806.md:1428:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-1806.md:1516:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-1806.md:1537:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-1806.md:1656:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-1806.md:2497:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1806.md:2505:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1806.md:3857:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-1806.md:3872:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-1806.md:3913:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-1806.md:3923:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-1806.md:3931:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-1806.md:4365:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1806.md:4373:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1806.md:5808:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-1806.md:5816:                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-1806.md:5849:                                 'amountReceivedByShop', 'paidAt',
.\docs\reviews\codex-20260428-1806.md:7550:packages/lib_core\test\cross_tenant_integrity_test.dart:211:      test('ProjectOperatorPatch.toFirestoreMap() can emit amountReceivedByShop',
.\docs\reviews\codex-20260428-1806.md:7736:        _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
.\docs\reviews\enterprise-hardening-baseline.md:156:- Project zero-commission invariant (`amountReceivedByShop == totalAmount`)
.\docs\reviews\enterprise-hardening-baseline.md:159:- ProjectRepo write-time partition enforcement
.\docs\architecture-source-of-truth.md:50:1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every project that reaches `paid` or `closed`. The field is set ONLY inside `applyOperatorMarkPaidPatch` (Phase 3, 2026-04-30); customer-driven paths leave it at `0`. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\architecture-source-of-truth.md:288:        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\architecture-source-of-truth.md:521:        int amountReceivedByShop "Triple Zero == totalAmount on paid|closed (set in applyOperatorMarkPaidPatch)"
.\docs\architecture-source-of-truth.md:673:**The Triple Zero invariant is now enforced at the rule layer (Phase 3, 2026-04-30).** `firestore.rules` (post-Phase-3) gates every transition into `paid` or `closed` on `request.resource.data.amountReceivedByShop == request.resource.data.totalAmount`. Customer rules cannot write `state ∈ {paid, delivering, closed}` and cannot write `amountReceivedByShop` or `paidAt` at all. The field is set client-side by `ProjectRepo.applyOperatorMarkPaidPatch` (operator-only typed transactional patch) which atomically writes `state=paid`, `amountReceivedByShop=totalAmount`, `paidAt=server`, and `paymentMethod=arg`. The earlier rule-layer gap noted in §15.1.B was closed by Phase 3 task D.3. The Dart shape test at `cross_tenant_integrity_test.dart` remains for defense-in-depth.
.\docs\architecture-source-of-truth.md:806:    Note over PUC,FS: Phase 3: amountReceivedByShop stays 0 at commit
.\docs\architecture-source-of-truth.md:993:    note right of committed: Phase 3: amountReceivedByShop = 0<br/>flips to totalAmount inside<br/>applyOperatorMarkPaidPatch (operator)
.\docs\architecture-source-of-truth.md:1109:**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\architecture-source-of-truth.md:1153:- `ProjectCustomerCommitPatch` — customer_app only — sets `state='committed'` and `totalAmount` (Phase 3: does NOT set amountReceivedByShop)
.\docs\architecture-source-of-truth.md:1155:- `ProjectOperatorMarkPaidPatch` — shopkeeper_app only — atomically sets `state='paid'`, `amountReceivedByShop=totalAmount`, `paidAt`, `paymentMethod` (Phase 3 operator's-only path to paid)
.\docs\architecture-source-of-truth.md:1164:4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\architecture-source-of-truth.md:1252:2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\architecture-source-of-truth.md:1273:| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\architecture-source-of-truth.md:1392:| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-phase-5b-r2.md:100:+        //   3. amountReceivedByShop IS allowed at create but constrained to
.\docs\reviews\codex-phase-5b-r2.md:101:+        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
.\docs\reviews\codex-phase-5b-r2.md:113:+                        !('amountReceivedByShop' in request.resource.data)
.\docs\reviews\codex-phase-5b-r2.md:114:+                        || request.resource.data.amountReceivedByShop == 0
.\docs\reviews\codex-phase-5b-r2.md:118:+                           'state', 'totalAmount', 'amountReceivedByShop',
.\docs\reviews\codex-phase-5b-r2.md:142:+    // Adds three negative tests (customerId mismatch, amountReceivedByShop
.\docs\reviews\codex-phase-5b-r2.md:144:+    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
.\docs\reviews\codex-phase-5b-r2.md:169:+    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
.\docs\reviews\codex-phase-5b-r2.md:170:+      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
.\docs\reviews\codex-phase-5b-r2.md:171:+      // (it is part of the existing ProjectRepo.createDraft body) but
.\docs\reviews\codex-phase-5b-r2.md:186:+          amountReceivedByShop: 99999, // non-zero pre-pollution — rejected
.\docs\reviews\codex-phase-5b-r2.md:197:+    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
.\docs\reviews\codex-phase-5b-r2.md:199:+      // amountReceivedByShop entirely, which would break the existing
.\docs\reviews\codex-phase-5b-r2.md:200:+      // ProjectRepo.createDraft body (which writes 0).
.\docs\reviews\codex-phase-5b-r2.md:213:+          amountReceivedByShop: 0, // explicitly 0 — must be allowed
.\docs\reviews\codex-phase-5b-r2.md:265:+          amountReceivedByShop: 0,
.\docs\reviews\codex-phase-5b-r2.md:276:+    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
.\docs\reviews\codex-phase-5b-r2.md:277:+      // Mirrors the EXACT body that ProjectRepo.createDraft writes
.\docs\reviews\codex-phase-5b-r2.md:292:+          amountReceivedByShop: 0,
.\docs\reviews\codex-phase-5b-r2.md:742:        //   3. amountReceivedByShop IS allowed at create but constrained to
.\docs\reviews\codex-phase-5b-r2.md:743:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
.\docs\reviews\codex-phase-5b-r2.md:754:                        !('amountReceivedByShop' in request.resource.data)
.\docs\reviews\codex-phase-5b-r2.md:755:                        || request.resource.data.amountReceivedByShop == 0
.\docs\reviews\codex-phase-5b-r2.md:759:                           'state', 'totalAmount', 'amountReceivedByShop',
.\docs\reviews\codex-phase-5b-r2.md:774:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-phase-5b-r2.md:780:        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
.\docs\reviews\codex-phase-5b-r2.md:789:                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-phase-5b-r2.md:857:                           //     amountReceivedByShop, paidAt.
.\docs\reviews\codex-phase-5b-r2.md:908:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
.\docs\reviews\codex-phase-5b-r2.md:924:                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
.\docs\reviews\codex-phase-5b-r2.md:931:                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
.\docs\reviews\codex-phase-5b-r2.md:1184:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "createDraft|amountReceivedByShop|ProjectRepo" -n .' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r1.md:77:+        //   3. amountReceivedByShop IS allowed at create but constrained to
.\docs\reviews\codex-phase-5b-r1.md:78:+        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
.\docs\reviews\codex-phase-5b-r1.md:90:+                        !('amountReceivedByShop' in request.resource.data)
.\docs\reviews\codex-phase-5b-r1.md:91:+                        || request.resource.data.amountReceivedByShop == 0
.\docs\reviews\codex-phase-5b-r1.md:95:+                           'state', 'totalAmount', 'amountReceivedByShop',
.\docs\reviews\codex-phase-5b-r1.md:119:+    // Adds three negative tests (customerId mismatch, amountReceivedByShop
.\docs\reviews\codex-phase-5b-r1.md:121:+    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
.\docs\reviews\codex-phase-5b-r1.md:146:+    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
.\docs\reviews\codex-phase-5b-r1.md:147:+      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
.\docs\reviews\codex-phase-5b-r1.md:148:+      // (it is part of the existing ProjectRepo.createDraft body) but
.\docs\reviews\codex-phase-5b-r1.md:163:+          amountReceivedByShop: 99999, // non-zero pre-pollution — rejected
.\docs\reviews\codex-phase-5b-r1.md:174:+    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
.\docs\reviews\codex-phase-5b-r1.md:176:+      // amountReceivedByShop entirely, which would break the existing
.\docs\reviews\codex-phase-5b-r1.md:177:+      // ProjectRepo.createDraft body (which writes 0).
.\docs\reviews\codex-phase-5b-r1.md:190:+          amountReceivedByShop: 0, // explicitly 0 — must be allowed
.\docs\reviews\codex-phase-5b-r1.md:222:+    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
.\docs\reviews\codex-phase-5b-r1.md:223:+      // Mirrors the EXACT body that ProjectRepo.createDraft writes
.\docs\reviews\codex-phase-5b-r1.md:238:+          amountReceivedByShop: 0,
.\docs\reviews\codex-phase-5b-r1.md:680:424	        //   3. amountReceivedByShop IS allowed at create but constrained to
.\docs\reviews\codex-phase-5b-r1.md:681:425	        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
.\docs\reviews\codex-phase-5b-r1.md:692:436	                        !('amountReceivedByShop' in request.resource.data)
.\docs\reviews\codex-phase-5b-r1.md:693:437	                        || request.resource.data.amountReceivedByShop == 0
.\docs\reviews\codex-phase-5b-r1.md:697:441	                           'state', 'totalAmount', 'amountReceivedByShop',
.\docs\reviews\codex-phase-5b-r1.md:712:456	        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-phase-5b-r1.md:718:462	        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
.\docs\reviews\codex-phase-5b-r1.md:727:471	                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-phase-5b-r1.md:795:535	                           //     amountReceivedByShop, paidAt.
.\docs\reviews\codex-phase-5b-r1.md:846:586	                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
.\docs\reviews\codex-phase-5b-r1.md:862:602	                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
.\docs\reviews\codex-phase-5b-r1.md:869:609	                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
.\docs\reviews\codex-phase-5b-r1.md:1153:418	        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-phase-5b-r1.md:1159:424	        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
.\docs\reviews\codex-phase-5b-r1.md:1168:433	                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-phase-5b-r1.md:1235:418	        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-phase-5b-r1.md:1241:424	        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
.\docs\reviews\codex-phase-5b-r1.md:1250:433	                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-phase-5b-r1.md:1299:2	// ProjectRepo â€” the ONLY way to write to the /shops/{shopId}/projects/* path.
.\docs\reviews\codex-phase-5b-r1.md:1348:51	class ProjectRepoException implements Exception {
.\docs\reviews\codex-phase-5b-r1.md:1349:52	  const ProjectRepoException(this.code, this.message);
.\docs\reviews\codex-phase-5b-r1.md:1353:56	  String toString() => 'ProjectRepoException($code): $message';
.\docs\reviews\codex-phase-5b-r1.md:1361:64	class ProjectRepo {
.\docs\reviews\codex-phase-5b-r1.md:1362:65	  ProjectRepo({
.\docs\reviews\codex-phase-5b-r1.md:1373:76	  static final Logger _log = Logger('ProjectRepo');
.\docs\reviews\codex-phase-5b-r1.md:1436:139	      throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1445:148	    // amountReceivedByShop without the matching state move + Triple Zero
.\docs\reviews\codex-phase-5b-r1.md:1448:151	    if (patch.amountReceivedByShop != null ||
.\docs\reviews\codex-phase-5b-r1.md:1452:155	      throw const ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1454:157	        'settlement fields (amountReceivedByShop, paidAt, closedAt, '
.\docs\reviews\codex-phase-5b-r1.md:1488:191	  /// state=paid, amountReceivedByShop=totalAmount, paidAt=server,
.\docs\reviews\codex-phase-5b-r1.md:1491:194	  /// Throws ProjectRepoException with codes:
.\docs\reviews\codex-phase-5b-r1.md:1501:204	      throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1511:214	        throw const ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1520:223	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1528:231	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1550:249	  /// Throws ProjectRepoException with codes:
.\docs\reviews\codex-phase-5b-r1.md:1553:252	  ///   - 'triple-zero-violation': amountReceivedByShop â‰  totalAmount
.\docs\reviews\codex-phase-5b-r1.md:1562:261	        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\reviews\codex-phase-5b-r1.md:1567:266	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1574:273	      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
.\docs\reviews\codex-phase-5b-r1.md:1576:275	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1578:277	          'Cannot close: amountReceivedByShop ($received) '
.\docs\reviews\codex-phase-5b-r1.md:1607:306	        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\reviews\codex-phase-5b-r1.md:1611:310	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1633:332	        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\reviews\codex-phase-5b-r1.md:1637:336	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1665:364	        throw const ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1672:371	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1699:398	  /// `amountReceivedByShop`. The field stays at 0 from creation through
.\docs\reviews\codex-phase-5b-r1.md:1706:405	  /// Throws [ProjectRepoException] if the precondition fails.
.\docs\reviews\codex-phase-5b-r1.md:1715:414	        throw const ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1723:422	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1733:432	        throw const ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1746:445	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1766:465	  /// Called only from customer_app via DraftController._createDraftProject.
.\docs\reviews\codex-phase-5b-r1.md:1768:467	  Future<String> createDraft({
.\docs\reviews\codex-phase-5b-r1.md:1781:480	      'amountReceivedByShop': 0,
.\docs\reviews\codex-phase-5b-r1.md:1793:480	      'amountReceivedByShop': 0,
.\docs\reviews\codex-phase-5b-r1.md:1802:489	    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
.\docs\reviews\codex-phase-5b-r1.md:1809:496	  /// before writing. Throws [ProjectRepoException] if missing or non-draft.
.\docs\reviews\codex-phase-5b-r1.md:1819:506	        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\reviews\codex-phase-5b-r1.md:1823:510	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1844:531	  /// before deleting. Throws [ProjectRepoException] if missing or non-draft.
.\docs\reviews\codex-phase-5b-r1.md:1850:537	        throw const ProjectRepoException('not-found', 'Project does not exist');
.\docs\reviews\codex-phase-5b-r1.md:1854:541	        throw ProjectRepoException(
.\docs\reviews\codex-phase-5b-r1.md:1918:49	///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\docs\reviews\codex-phase-5b-r1.md:1961:92	    @Default(0) int amountReceivedByShop,
.\docs\reviews\codex-phase-5b-r1.md:2012:143	  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
.\docs\reviews\codex-phase-5b-r1.md:2014:145	  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
.\docs\reviews\codex-phase-5b-r1.md:2018:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"projects[/']|collection\\('projects'|collection\\(\\\"projects\\\"|ProjectRepo\\(|createDraft\\(\" -n ." in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r1.md:2034:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"collection\\(['\\\"]projects['\\\"]\\)|createDraft\\(\" -n" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r1.md:2050:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg 'collection\\([\"'']projects[\"'']\\)|createDraft\\(' -n" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r1.md:2057:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "createDraft" -n' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r1.md:2064:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Location; Get-ChildItem -Name | Select-Object -First 20; Select-String -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart -Pattern createDraft" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r1.md:2093:Line       :   /// Called only from customer_app via DraftController._createDraftProject.
.\docs\reviews\codex-phase-5b-r1.md:2096:Pattern    : createDraft
.\docs\reviews\codex-phase-5b-r1.md:2103:Line       :   Future<String> createDraft({
.\docs\reviews\codex-phase-5b-r1.md:2106:Pattern    : createDraft
.\docs\reviews\codex-phase-5b-r1.md:2113:Line       :     _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
.\docs\reviews\codex-phase-5b-r1.md:2116:Pattern    : createDraft
.\docs\reviews\codex-phase-5b-r1.md:2124:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "createDraft"' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r1.md:2126:apps/customer_app/lib/features/project/draft_controller.dart:149:      await _createDraftProject(updatedItems);
.\docs\reviews\codex-phase-5b-r1.md:2127:apps/customer_app/lib/features/project/draft_controller.dart:231:      await _createDraftProject(updatedItems);
.\docs\reviews\codex-phase-5b-r1.md:2128:apps/customer_app/lib/features/project/draft_controller.dart:261:  Future<void> _createDraftProject(List<LineItem> items) async {
.\docs\reviews\codex-phase-5b-r1.md:2129:docs/reviews/codex-20260428-1919-final.md:9102:      await _createDraftProject(updatedItems);
.\docs\reviews\codex-phase-5b-r1.md:2130:docs/reviews/codex-20260428-1919-final.md:9184:      await _createDraftProject(updatedItems);
.\docs\reviews\codex-phase-5b-r1.md:2131:docs/reviews/codex-20260428-1919-final.md:9214:  Future<void> _createDraftProject(List<LineItem> items) async {
.\docs\reviews\codex-phase-5b-r1.md:2132:firestore.rules:425:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
.\docs\reviews\codex-phase-5b-r1.md:2133:packages/lib_core/lib/src/repositories/project_repo.dart:465:  /// Called only from customer_app via DraftController._createDraftProject.
.\docs\reviews\codex-phase-5b-r1.md:2134:packages/lib_core/lib/src/repositories/project_repo.dart:467:  Future<String> createDraft({
.\docs\reviews\codex-phase-5b-r1.md:2135:packages/lib_core/lib/src/repositories/project_repo.dart:489:    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
.\docs\reviews\codex-phase-5b-r1.md:2136:packages/lib_core/test/repositories/project_repo_test.dart:128:      // field stays at whatever createDraft seeded (0). The Triple Zero
.\docs\reviews\codex-phase-5b-r1.md:2137:packages/lib_core/test/repositories/project_repo_test.dart:748:  // Phase 2 new methods: createDraft, applyCustomerDraftLineItemPatch,
.\docs\reviews\codex-phase-5b-r1.md:2138:packages/lib_core/test/repositories/project_repo_test.dart:766:    // createDraft
.\docs\reviews\codex-phase-5b-r1.md:2139:packages/lib_core/test/repositories/project_repo_test.dart:769:    test('createDraft stores document with correct fields', () async {
.\docs\reviews\codex-phase-5b-r1.md:2140:packages/lib_core/test/repositories/project_repo_test.dart:770:      final id = await repo.createDraft(
.\docs\reviews\codex-phase-5b-r1.md:2141:packages/lib_core/test/repositories/project_repo_test.dart:793:      final id = await repo.createDraft(
.\docs\reviews\codex-phase-5b-r1.md:2142:packages/lib_core/test/repositories/project_repo_test.dart:856:      final id = await repo.createDraft(
.\docs\reviews\codex-phase-5b-r1.md:2143:tools/src/cross_tenant_integrity.test.ts:1179:    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
.\docs\reviews\codex-phase-5b-r1.md:2144:tools/src/cross_tenant_integrity.test.ts:1206:      // (it is part of the existing ProjectRepo.createDraft body) but
.\docs\reviews\codex-phase-5b-r1.md:2145:tools/src/cross_tenant_integrity.test.ts:1232:    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
.\docs\reviews\codex-phase-5b-r1.md:2146:tools/src/cross_tenant_integrity.test.ts:1235:      // ProjectRepo.createDraft body (which writes 0).
.\docs\reviews\codex-phase-5b-r1.md:2147:tools/src/cross_tenant_integrity.test.ts:1280:    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
.\docs\reviews\codex-phase-5b-r1.md:2148:tools/src/cross_tenant_integrity.test.ts:1281:      // Mirrors the EXACT body that ProjectRepo.createDraft writes
.\docs\reviews\codex-phase-5b-r1.md:2155:243	    final projectRepo = ProjectRepo(
.\docs\reviews\codex-phase-5b-r1.md:2173:261	  Future<void> _createDraftProject(List<LineItem> items) async {
.\docs\reviews\codex-phase-5b-r1.md:2196:284	      'amountReceivedByShop': 0,
.\docs\reviews\codex-phase-5b-r1.md:2499:168	          amountReceivedByShop: 0,
.\docs\reviews\codex-phase-5b-r1.md:3442:731	      amountReceivedByShop: number,
.\docs\reviews\codex-phase-5b-r1.md:3458:747	            amountReceivedByShop,
.\docs\reviews\codex-phase-5b-r1.md:3499:788	      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-phase-5b-r1.md:3509:798	            amountReceivedByShop: 25000,
.\docs\reviews\codex-phase-5b-r1.md:3517:806	      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-phase-5b-r1.md:3578:1143	          amountReceivedByShop: 0,
.\docs\reviews\codex-phase-5b-r1.md:3612:1177	    // Adds three negative tests (customerId mismatch, amountReceivedByShop
.\docs\reviews\codex-phase-5b-r1.md:3614:1179	    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
.\docs\reviews\codex-20260428-2010-p0final3.md:325:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-2010-p0final3.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-2010-p0final3.md:796:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-2010-p0final3.md:948:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-2010-p0final3.md:1080:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-2010-p0final3.md:1268:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-2010-p0final3.md:1384:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-2010-p0final3.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-2010-p0final3.md:1437:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-2010-p0final3.md:1525:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-2010-p0final3.md:1546:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-2010-p0final3.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-2010-p0final3.md:2506:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2010-p0final3.md:2514:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2010-p0final3.md:4471:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-2010-p0final3.md:4486:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-2010-p0final3.md:4527:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-2010-p0final3.md:4537:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-2010-p0final3.md:4545:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-2010-p0final3.md:4633:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2010-p0final3.md:4641:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2010-p0final3.md:6901:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2010-p0final3.md:7098:.\docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2010-p0final3.md:7500:.\docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\docs\reviews\codex-20260428-2010-p0final3.md:7503:.\docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\docs\reviews\codex-20260428-2010-p0final3.md:7523:.\docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\docs\reviews\codex-20260428-2010-p0final3.md:7854:.\_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\docs\reviews\codex-20260428-2010-p0final3.md:7857:.\_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\docs\reviews\codex-20260428-2010-p0final3.md:7884:.\_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\docs\reviews\codex-20260428-2010-p0final3.md:7892:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n -C 6 "amountReceivedByShop|state != '"'closed'|projects/\\{projectId\\}\" firestore.rules" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-20260428-2010-p0final3.md:7924:398:        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2010-p0final3.md:7932:406:                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2010-p0final3.md:7946:439:                                 'amountReceivedByShop', 'paidAt',
.\docs\reviews\codex-20260428-2010-p0final3.md:9720:docs/reviews\codex-20260428-2010-p0final3.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-2010-p0final3.md:9790:docs/reviews\codex-20260428-1937-pass.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-2010-p0final3.md:9822:docs/reviews\codex-20260428-2010-p0final3.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-2010-p0final3.md:9892:docs/reviews\codex-20260428-1937-pass.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-2006-p0final2.md:325:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-2006-p0final2.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-2006-p0final2.md:796:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-2006-p0final2.md:948:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-2006-p0final2.md:1080:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-2006-p0final2.md:1268:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-2006-p0final2.md:1384:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-2006-p0final2.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-2006-p0final2.md:1437:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-2006-p0final2.md:1525:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-2006-p0final2.md:1546:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-2006-p0final2.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-2006-p0final2.md:2506:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2006-p0final2.md:2514:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2006-p0final2.md:4451:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-2006-p0final2.md:4466:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-2006-p0final2.md:4507:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-2006-p0final2.md:4517:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-2006-p0final2.md:4525:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-2006-p0final2.md:5225:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-2006-p0final2.md:5240:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-2006-p0final2.md:5281:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-2006-p0final2.md:5291:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-2006-p0final2.md:5299:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-2006-p0final2.md:5346:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2006-p0final2.md:5354:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\docs\reviews\codex-20260428-2006-p0final2.md:10468:398-        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2006-p0final2.md:10476:406-                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2016-p0final4.md:325:+1. **Triple Zero** — `amountReceivedByShop == totalAmount` on every closed Project. Zero commission, zero customer fees, zero ops cost (operationally, through ~shop #10–33).
.\docs\reviews\codex-20260428-2016-p0final4.md:563:+        PR["ProjectRepo<br/>(typed-patch only,<br/>NO generic update)"]
.\docs\reviews\codex-20260428-2016-p0final4.md:796:+        int amountReceivedByShop "Triple Zero == totalAmount on close"
.\docs\reviews\codex-20260428-2016-p0final4.md:948:+**The Triple Zero invariant is NOT enforced at the rule layer.** The string `amountReceivedByShop` only appears in the customer-update field allowlist (line 424); there is no `==` predicate against `totalAmount`. A REST client bypassing the typed Dart patches could close a project with mismatched values. The invariant lives only in the Dart shape test (`cross_tenant_integrity_test.dart:145–169`). See §15.1.B.
.\docs\reviews\codex-20260428-2016-p0final4.md:1080:+    PUC->>FS: ProjectCustomerCommitPatch{state:'committed', amountReceivedByShop=totalAmount}
.\docs\reviews\codex-20260428-2016-p0final4.md:1268:+    note right of committed: Triple Zero set:<br/>amountReceivedByShop = totalAmount<br/>(client-only — not in rules — §15.1.B)
.\docs\reviews\codex-20260428-2016-p0final4.md:1384:+**Read budget (Truth #3) — instrumented but no dev overlay.** `ReadBudgetMeter` (`lib_core/services/read_budget_meter.dart`) — `maxReads=30`, `warningThreshold=25`. Throws `ReadBudgetExceededException` on overrun, fires `read_budget_warning` / `read_budget_exceeded` events. Currently consumed only by `ProjectRepo`. Drift §15.3.D — no in-app counter visible to devs.
.\docs\reviews\codex-20260428-2016-p0final4.md:1429:+- `ProjectOperatorPatch` — shopkeeper_app only — `state`, `totalAmount`, `amountReceivedByShop`, `lineItems`, etc.
.\docs\reviews\codex-20260428-2016-p0final4.md:1437:+4. Repository pattern — `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).
.\docs\reviews\codex-20260428-2016-p0final4.md:1525:+2. **Dart shape test** — every model carries `shopId`; `Shop.isWritable` only `'active'`; `Project.zeroCommissionSatisfied` true at `25000/25000` and false at `24000/25000`; the 3 patch classes emit only their owned fields; UdhaarLedger reminder caps `[7,30]` and `≤3`; `ProjectRepo.applyCustomerPatch` writes only customer-owned fields.
.\docs\reviews\codex-20260428-2016-p0final4.md:1546:+| **Tampering** Project.amountReceivedByShop | REST API | Dart typed-patch | NOT enforced in rule — §15.1.B |
.\docs\reviews\codex-20260428-2016-p0final4.md:1665:+| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
.\docs\reviews\codex-20260428-2016-p0final4.md:2506:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2016-p0final4.md:2514:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2016-p0final4.md:4492:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-2016-p0final4.md:4507:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-2016-p0final4.md:4548:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-2016-p0final4.md:4558:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-2016-p0final4.md:4566:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-2016-p0final4.md:4655:+        // amountReceivedByShop MUST equal totalAmount. The Dart typed
.\docs\reviews\codex-20260428-2016-p0final4.md:4663:+                        || request.resource.data.amountReceivedByShop
.\docs\reviews\codex-20260428-2016-p0final4.md:6428:+      amountReceivedByShop: number,
.\docs\reviews\codex-20260428-2016-p0final4.md:6443:+            amountReceivedByShop,
.\docs\reviews\codex-20260428-2016-p0final4.md:6484:+      // Same write that closes also corrects amountReceivedByShop to
.\docs\reviews\codex-20260428-2016-p0final4.md:6494:+            amountReceivedByShop: 25000,
.\docs\reviews\codex-20260428-2016-p0final4.md:6502:+      // amountReceivedByShop != totalAmount. The invariant is only
.\docs\reviews\codex-20260428-2016-p0final4.md:8763:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2016-p0final4.md:8833:packages\lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:8872:.\docs\reviews\codex-20260428-1937-pass.md:8563:packages/lib_core/lib/src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:9046:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2016-p0final4.md:9116:packages\lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:9204:.\_bmad-output\planning-artifacts\solution-architecture.md:3111:**Status:** v1.0.4 patch applied — Advanced Elicitation + Party Mode back-fill round completed against the full SAD. Three new ADRs (013–015), two new Cloud Functions (7 `mediaCostMonitor`, 8 `shopDeactivationSweep`), Cloud Functions inventory now 8 functions. Schema strengthened for Triple Zero testability (`amountReceivedByShop` invariant), DPDP compliance (`shopLifecycle` state machine), NPS + burnout telemetry (`feedback` sub-collection), and repeat-customer tracking (`previousProjectIds`). RBI-defensive reminder guardrails added to Function 3 reinforcing ADR-010. Offline conflict-resolution policy made concrete via Project field-partition table (§9). Kill-switch real-time propagation invariant documented in ADR-007 clarification. Constraint 15 English-first fallback architecturally validated in ADR-008 clarification. Ready for Phase 2 PRD Advanced Elicitation round.
.\docs\reviews\codex-20260428-2016-p0final4.md:9208:.\_bmad-output\planning-artifacts\solution-architecture.md:3182:2. **Schema fields need story touchpoints.** `amountReceivedByShop` should appear as an acceptance criterion on C3.4 (commit Project) and C3.5 (UPI payment). `shopLifecycle` should drive a new S4.x story for shopkeeper-initiated deactivation. `previousProjectIds` should drive a new analytics story. `feedback` collection drives new S4.17 and potentially a customer-side NPS story in E1.
.\docs\reviews\codex-20260428-2016-p0final4.md:9217:.\_bmad-output\planning-artifacts\prd.md:12:  - solution-architecture.md (v1.0.4 — advanced elicitation back-fill with ADRs 013/014/015, Functions 7/8, §9 field-partition table, `feedback` sub-collection, `shopLifecycle` state machine, `amountReceivedByShop` invariant, `previousProjectIds`, `defaultLocale` flag)
.\docs\reviews\codex-20260428-2016-p0final4.md:9220:.\_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\docs\reviews\codex-20260428-2016-p0final4.md:9221:.\_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\docs\reviews\codex-20260428-2016-p0final4.md:9252:.\_bmad-output\planning-artifacts\implementation-readiness-report.md:628:- [ ] **Synthetic `shop_0` tenant seeded** via `tools/seed_synthetic_shop_0.ts` — must include the new v1.0.4 schema fields: `shopLifecycle: "active"`, `dpdpRetentionUntil: null`, `previousProjectIds` (empty array on customer docs), `amountReceivedByShop` (on test project docs), `feedback` sub-collection (empty)
.\docs\reviews\codex-20260428-2016-p0final4.md:9320:.\packages\lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:9380:.\_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\docs\reviews\codex-20260428-2016-p0final4.md:9606:.\docs\reviews\codex-20260428-2010-p0final3.md:6901:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2016-p0final4.md:9610:.\docs\reviews\codex-20260428-2010-p0final3.md:7098:.\docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2016-p0final4.md:9620:.\docs\reviews\codex-20260428-2010-p0final3.md:7500:.\docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\docs\reviews\codex-20260428-2016-p0final4.md:9621:.\docs\reviews\codex-20260428-2010-p0final3.md:7503:.\docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\docs\reviews\codex-20260428-2016-p0final4.md:9622:.\docs\reviews\codex-20260428-2010-p0final3.md:7523:.\docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\docs\reviews\codex-20260428-2016-p0final4.md:9630:.\docs\reviews\codex-20260428-2010-p0final3.md:7854:.\_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\docs\reviews\codex-20260428-2016-p0final4.md:9631:.\docs\reviews\codex-20260428-2010-p0final3.md:7857:.\_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\docs\reviews\codex-20260428-2016-p0final4.md:9632:.\docs\reviews\codex-20260428-2010-p0final3.md:7884:.\_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\docs\reviews\codex-20260428-2016-p0final4.md:9797:.\docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
.\docs\reviews\codex-20260428-2016-p0final4.md:9824:.\docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\docs\reviews\codex-20260428-2016-p0final4.md:9825:.\docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\docs\reviews\codex-20260428-2016-p0final4.md:9826:.\docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\docs\reviews\codex-20260428-2016-p0final4.md:9936:.\docs\reviews\codex-20260428-1933-clean.md:6402:packages\lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:9966:.\docs\reviews\codex-20260428-1933-clean.md:6435:packages\lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:10615:.\docs\reviews\codex-20260428-1919-final.md:7400:packages/lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:10644:.\docs\reviews\codex-20260428-1919-final.md:7874:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"unreadCountForCustomer|amountReceivedByShop|state: 'closed'|closedAt|paymentConfirmedByCustomer|updatedAt\" apps packages/lib_core | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-20260428-2016-p0final4.md:10665:.\docs\reviews\codex-20260428-1919-final.md:8015:packages/lib_core\lib\src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:10913:.\docs\reviews\codex-20260428-1937-pass.md:8563:packages/lib_core/lib/src\models\project_patch.dart:268:/// closedAt == null AND amountReceivedByShop == 0`.
.\docs\reviews\codex-20260428-2016-p0final4.md:11858:///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\docs\reviews\codex-20260428-2016-p0final4.md:11901:    @Default(0) int amountReceivedByShop,
.\docs\reviews\codex-20260428-2016-p0final4.md:11952:  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
.\docs\reviews\codex-20260428-2016-p0final4.md:11954:  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
.\docs\reviews\codex-20260428-2016-p0final4.md:14867:.\_bmad-output\planning-artifacts\implementation-readiness-report.md:842:5. SAD v1.0.4 §3 (monorepo structure), §4 (auth flows 1–5 including Decision Circle join), §5 (Firestore schema — especially Shop lifecycle fields, Project.amountReceivedByShop, Customer.previousProjectIds, feedback sub-collection), §6 (security rules including shopIsWritable), §7 (all 8 Cloud Functions), §9 (field-partition table + offline replay invariants) — 45 min
.\packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:126:        _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
.\apps\customer_app\lib\features\project\payment_controller.dart:112:    final projectRepo = ProjectRepo(
.\apps\customer_app\lib\features\project\payment_controller.dart:187:    final projectRepo = ProjectRepo(
.\apps\customer_app\lib\features\project\payment_controller.dart:203:    } on ProjectRepoException catch (e) {
.\apps\customer_app\lib\features\project\payment_controller.dart:228:    final projectRepo = ProjectRepo(
.\apps\customer_app\lib\features\project\payment_controller.dart:244:    } on ProjectRepoException catch (e) {
.\apps\customer_app\lib\features\project\payment_controller.dart:269:    final projectRepo = ProjectRepo(
.\apps\customer_app\lib\features\project\payment_controller.dart:289:    } on ProjectRepoException catch (e) {
.\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:148:/// must pay first so amountReceivedByShop is set, otherwise the typed close
.\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:616:        // sets paymentMethod=cod + amountReceivedByShop=totalAmount), then
.\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:796:                // patch atomically sets state, paidAt, amountReceivedByShop,
.\apps\customer_app\lib\features\project\draft_controller.dart:149:      await _createDraftProject(updatedItems);
.\apps\customer_app\lib\features\project\draft_controller.dart:231:      await _createDraftProject(updatedItems);
.\apps\customer_app\lib\features\project\draft_controller.dart:243:    final projectRepo = ProjectRepo(
.\apps\customer_app\lib\features\project\draft_controller.dart:261:  Future<void> _createDraftProject(List<LineItem> items) async {
.\apps\customer_app\lib\features\project\draft_controller.dart:284:      'amountReceivedByShop': 0,
.\apps\customer_app\lib\features\project\commit_controller.dart:223:  /// Execute the Firestore commit transaction via ProjectRepo.
.\apps\customer_app\lib\features\project\commit_controller.dart:236:    final projectRepo = ProjectRepo(
.\apps\customer_app\lib\features\project\commit_controller.dart:267:    } on ProjectRepoException catch (e) {
.\packages\lib_core\lib\src\firestore_provider.dart:9:// `projectRepoProvider` constructs a ProjectRepo from `firestoreProvider`
.\packages\lib_core\lib\src\firestore_provider.dart:11:// `ProjectRepo(firestore: FirebaseFirestore.instance, shopIdProvider: ...)`
.\packages\lib_core\lib\src\firestore_provider.dart:34:/// Riverpod provider for a ProjectRepo wired to the active firestore +
.\packages\lib_core\lib\src\firestore_provider.dart:40:final projectRepoProvider = Provider<ProjectRepo>((ref) {
.\packages\lib_core\lib\src\firestore_provider.dart:41:  return ProjectRepo(
.\packages\lib_core\lib\src\repositories\chat_thread_repo.dart:2:// ChatThreadRepo — same partition discipline as ProjectRepo.
.\packages\lib_core\lib\src\repositories\shop_repo.dart:5:// (ProjectRepo, CustomerRepo, etc.) this repo reads from the top-level
.\packages\lib_core\lib\src\repositories\project_repo.dart:2:// ProjectRepo — the ONLY way to write to the /shops/{shopId}/projects/* path.
.\packages\lib_core\lib\src\repositories\project_repo.dart:51:class ProjectRepoException implements Exception {
.\packages\lib_core\lib\src\repositories\project_repo.dart:52:  const ProjectRepoException(this.code, this.message);
.\packages\lib_core\lib\src\repositories\project_repo.dart:56:  String toString() => 'ProjectRepoException($code): $message';
.\packages\lib_core\lib\src\repositories\project_repo.dart:64:class ProjectRepo {
.\packages\lib_core\lib\src\repositories\project_repo.dart:65:  ProjectRepo({
.\packages\lib_core\lib\src\repositories\project_repo.dart:76:  static final Logger _log = Logger('ProjectRepo');
.\packages\lib_core\lib\src\repositories\project_repo.dart:139:      throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:148:    // amountReceivedByShop without the matching state move + Triple Zero
.\packages\lib_core\lib\src\repositories\project_repo.dart:151:    if (patch.amountReceivedByShop != null ||
.\packages\lib_core\lib\src\repositories\project_repo.dart:155:      throw const ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:157:        'settlement fields (amountReceivedByShop, paidAt, closedAt, '
.\packages\lib_core\lib\src\repositories\project_repo.dart:191:  /// state=paid, amountReceivedByShop=totalAmount, paidAt=server,
.\packages\lib_core\lib\src\repositories\project_repo.dart:194:  /// Throws ProjectRepoException with codes:
.\packages\lib_core\lib\src\repositories\project_repo.dart:204:      throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:214:        throw const ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:223:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:231:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:249:  /// Throws ProjectRepoException with codes:
.\packages\lib_core\lib\src\repositories\project_repo.dart:252:  ///   - 'triple-zero-violation': amountReceivedByShop ≠ totalAmount
.\packages\lib_core\lib\src\repositories\project_repo.dart:261:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\packages\lib_core\lib\src\repositories\project_repo.dart:266:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:273:      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
.\packages\lib_core\lib\src\repositories\project_repo.dart:275:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:277:          'Cannot close: amountReceivedByShop ($received) '
.\packages\lib_core\lib\src\repositories\project_repo.dart:306:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\packages\lib_core\lib\src\repositories\project_repo.dart:310:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:332:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\packages\lib_core\lib\src\repositories\project_repo.dart:336:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:364:        throw const ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:371:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:398:  /// `amountReceivedByShop`. The field stays at 0 from creation through
.\packages\lib_core\lib\src\repositories\project_repo.dart:405:  /// Throws [ProjectRepoException] if the precondition fails.
.\packages\lib_core\lib\src\repositories\project_repo.dart:414:        throw const ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:422:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:432:        throw const ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:445:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:465:  /// Called only from customer_app via DraftController._createDraftProject.
.\packages\lib_core\lib\src\repositories\project_repo.dart:467:  Future<String> createDraft({
.\packages\lib_core\lib\src\repositories\project_repo.dart:480:      'amountReceivedByShop': 0,
.\packages\lib_core\lib\src\repositories\project_repo.dart:489:    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
.\packages\lib_core\lib\src\repositories\project_repo.dart:496:  /// before writing. Throws [ProjectRepoException] if missing or non-draft.
.\packages\lib_core\lib\src\repositories\project_repo.dart:506:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\packages\lib_core\lib\src\repositories\project_repo.dart:510:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:531:  /// before deleting. Throws [ProjectRepoException] if missing or non-draft.
.\packages\lib_core\lib\src\repositories\project_repo.dart:537:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\packages\lib_core\lib\src\repositories\project_repo.dart:541:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:557:  /// Throws [ProjectRepoException] if the project is missing, state is
.\packages\lib_core\lib\src\repositories\project_repo.dart:568:        throw const ProjectRepoException('not-found', 'Project does not exist');
.\packages\lib_core\lib\src\repositories\project_repo.dart:572:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:595:        throw ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:633:        throw const ProjectRepoException(
.\packages\lib_core\lib\src\repositories\project_repo.dart:640:        throw ProjectRepoException(
.\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:237:    // Udhaar total — use unpaid balance (totalAmount - amountReceivedByShop)
.\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:244:            0, (sum, p) => sum + (p.totalAmount - p.amountReceivedByShop));
.\_bmad-output\planning-artifacts\solution-architecture.md:870:  // amountReceivedByShop MUST equal totalAmount for every closed Project.
.\_bmad-output\planning-artifacts\solution-architecture.md:873:  // `amountReceivedByShop == totalAmount` on every closed project, which
.\_bmad-output\planning-artifacts\solution-architecture.md:876:  amountReceivedByShop: 22000,              // INR, denormalized; invariant: == totalAmount AT paid|closed (Phase 3, 2026-04-30)
.\_bmad-output\planning-artifacts\solution-architecture.md:2642:| `totalAmount`, `amountReceivedByShop`, `lineItemsCount` | Operator | Ops app (price negotiation, line-item edits) |
.\_bmad-output\planning-artifacts\solution-architecture.md:2658:4. `amountReceivedByShop` cannot be written by the customer at all, so the Triple Zero invariant from §5 is immune to offline replay attacks.
.\_bmad-output\planning-artifacts\solution-architecture.md:3111:**Status:** v1.0.4 patch applied — Advanced Elicitation + Party Mode back-fill round completed against the full SAD. Three new ADRs (013–015), two new Cloud Functions (7 `mediaCostMonitor`, 8 `shopDeactivationSweep`), Cloud Functions inventory now 8 functions. Schema strengthened for Triple Zero testability (`amountReceivedByShop` invariant), DPDP compliance (`shopLifecycle` state machine), NPS + burnout telemetry (`feedback` sub-collection), and repeat-customer tracking (`previousProjectIds`). RBI-defensive reminder guardrails added to Function 3 reinforcing ADR-010. Offline conflict-resolution policy made concrete via Project field-partition table (§9). Kill-switch real-time propagation invariant documented in ADR-007 clarification. Constraint 15 English-first fallback architecturally validated in ADR-008 clarification. Ready for Phase 2 PRD Advanced Elicitation round.
.\_bmad-output\planning-artifacts\solution-architecture.md:3147:| F3 | Zero-commission math not schema-testable (Differentiator #1, audit gap #9) | 🔴 | §5 Project schema `amountReceivedByShop` invariant |
.\_bmad-output\planning-artifacts\solution-architecture.md:3176:| #9 Zero-commission math validation (Differentiator #1) | 🔴 | YES — §5 Project `amountReceivedByShop` invariant |
.\_bmad-output\planning-artifacts\solution-architecture.md:3182:2. **Schema fields need story touchpoints.** `amountReceivedByShop` should appear as an acceptance criterion on C3.4 (commit Project) and C3.5 (UPI payment). `shopLifecycle` should drive a new S4.x story for shopkeeper-initiated deactivation. `previousProjectIds` should drive a new analytics story. `feedback` collection drives new S4.17 and potentially a customer-side NPS story in E1.
.\_bmad-output\planning-artifacts\solution-architecture.md:3203:The `amountReceivedByShop` field semantics tightened in Phase 3:
.\_bmad-output\planning-artifacts\solution-architecture.md:3206:- Triple Zero invariant (`amountReceivedByShop == totalAmount`) asserted at the rule layer for any transition into `state ∈ {paid, closed}`. Earlier states allow transient mismatch.
.\_bmad-output\planning-artifacts\solution-architecture.md:3207:- Customer rules cannot write `state ∈ {paid, delivering, closed}` or mutate `amountReceivedByShop` / `paidAt` — closes the REST-bypass attack vector noted in §15.1.B (now resolved).
.\_bmad-output\planning-artifacts\session-handoff-ws-complete.md:156:- `CommitController` and `PaymentController` create `ProjectRepo` inline with `FirebaseFirestore.instance` — code review deferred this (D3: provider refactor is not WS scope). Address when wiring KillSwitchListener.
.\_bmad-output\planning-artifacts\session-handoff-sprint-6-complete.md:72:- `applyCustomerCodPatch` + `applyCustomerBankTransferPatch` in ProjectRepo
.\tools\src\seed_synthetic_shop_0.ts:185:  // SAD v1.0.4 §5 Project schema: amountReceivedByShop invariant (Triple Zero,
.\tools\src\seed_synthetic_shop_0.ts:194:    amountReceivedByShop: 0, // zero until commit+payment; must == totalAmount at paid state
.\tools\audit_phase3_doc_drift.sh:5:# Verifies that the Phase 3 contract (amountReceivedByShop set inside
.\tools\audit_phase3_doc_drift.sh:12:# banning the bare assignment `amountReceivedByShop = totalAmount` (which
.\tools\audit_phase3_doc_drift.sh:34:# Forbidden regex patterns. Each binds the "amountReceivedByShop set at
.\tools\audit_phase3_doc_drift.sh:36:# phrase `amountReceivedByShop = totalAmount` is intentionally NOT banned —
.\tools\audit_phase3_doc_drift.sh:40:  # Prose: "the customer commit patch sets amountReceivedByShop = totalAmount"
.\tools\audit_phase3_doc_drift.sh:41:  'ProjectCustomerCommitPatch.*amountReceivedByShop[[:space:]]*=?[[:space:]]*totalAmount'
.\tools\audit_phase3_doc_drift.sh:44:  # State-diagram annotation: `Triple Zero set: ... amountReceivedByShop = totalAmount`
.\tools\audit_phase3_doc_drift.sh:45:  'Triple Zero set:.*amountReceivedByShop[[:space:]]*=[[:space:]]*totalAmount'
.\tools\audit_phase3_doc_drift.sh:47:  'amountReceivedByShop set at commit'
.\_bmad-output\planning-artifacts\session-handoff-sprint-2-complete.md:153:9. **Triple Zero invariant** — at `Project.state == 'paid'`, `amountReceivedByShop` must equal `totalAmount` exactly. No commission, no MDR, no interposition. Verified by CI integrity test (when it exists) and by the ProjectOperatorRevertPatch resetting it to 0 on revert.
.\_bmad-output\planning-artifacts\session-handoff-sprint-2-complete.md:229:- **ProjectRepo has 4 write methods** — `applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`, `applyCustomerCancelPatch`. The 4th is the typed exception for PRD I6.12 edge case #1. The spirit of AC #2 (no generic Map update) is preserved. Do not consolidate.
.\tools\src\cross_tenant_integrity.test.ts:168:          amountReceivedByShop: 0,
.\tools\src\cross_tenant_integrity.test.ts:731:      amountReceivedByShop: number,
.\tools\src\cross_tenant_integrity.test.ts:747:            amountReceivedByShop,
.\tools\src\cross_tenant_integrity.test.ts:788:      // Same write that closes also corrects amountReceivedByShop to
.\tools\src\cross_tenant_integrity.test.ts:798:            amountReceivedByShop: 25000,
.\tools\src\cross_tenant_integrity.test.ts:806:      // amountReceivedByShop != totalAmount. The invariant is only
.\tools\src\cross_tenant_integrity.test.ts:1143:          amountReceivedByShop: 0,
.\tools\src\cross_tenant_integrity.test.ts:1177:    // Adds three negative tests (customerId mismatch, amountReceivedByShop
.\tools\src\cross_tenant_integrity.test.ts:1179:    // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
.\tools\src\cross_tenant_integrity.test.ts:1204:    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
.\tools\src\cross_tenant_integrity.test.ts:1205:      // The Phase 5B rule allows amountReceivedByShop in the keys allowlist
.\tools\src\cross_tenant_integrity.test.ts:1206:      // (it is part of the existing ProjectRepo.createDraft body) but
.\tools\src\cross_tenant_integrity.test.ts:1221:          amountReceivedByShop: 99999, // non-zero pre-pollution — rejected
.\tools\src\cross_tenant_integrity.test.ts:1232:    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
.\tools\src\cross_tenant_integrity.test.ts:1234:      // amountReceivedByShop entirely, which would break the existing
.\tools\src\cross_tenant_integrity.test.ts:1235:      // ProjectRepo.createDraft body (which writes 0).
.\tools\src\cross_tenant_integrity.test.ts:1248:          amountReceivedByShop: 0, // explicitly 0 — must be allowed
.\tools\src\cross_tenant_integrity.test.ts:1300:          amountReceivedByShop: 0,
.\tools\src\cross_tenant_integrity.test.ts:1311:    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
.\tools\src\cross_tenant_integrity.test.ts:1312:      // Mirrors the EXACT body that ProjectRepo.createDraft writes
.\tools\src\cross_tenant_integrity.test.ts:1327:          amountReceivedByShop: 0,
.\tools\src\cross_tenant_integrity.test.ts:1783:            amountReceivedByShop: state === 'draft' ? 0 : 15000,
.\tools\src\cross_tenant_integrity.test.ts:1939:            amountReceivedByShop: 15000,
.\tools\src\cross_tenant_integrity.test.ts:1970:            amountReceivedByShop: 15000,
.\tools\src\cross_tenant_integrity.test.ts:1989:            amountReceivedByShop: 0,
.\tools\src\cross_tenant_integrity.test.ts:2000:  // closed, cannot mutate amountReceivedByShop or paidAt; operator paid/closed
.\tools\src\cross_tenant_integrity.test.ts:2026:            amountReceivedByShop: 0,
.\tools\src\cross_tenant_integrity.test.ts:2068:        amountReceivedByShop: 15000,
.\tools\src\cross_tenant_integrity.test.ts:2094:            amountReceivedByShop: 15000,
.\tools\src\cross_tenant_integrity.test.ts:2100:    test('customer cannot mutate amountReceivedByShop via REST', async () => {
.\tools\src\cross_tenant_integrity.test.ts:2111:          .update({ amountReceivedByShop: 15000, updatedAt: new Date() }),
.\tools\src\cross_tenant_integrity.test.ts:2190:        amountReceivedByShop: 15000,
.\tools\src\cross_tenant_integrity.test.ts:2280:        amountReceivedByShop: 15000,
.\tools\src\cross_tenant_integrity.test.ts:2561:    test('operator mark-paid REJECTED if amountReceivedByShop != totalAmount',
.\tools\src\cross_tenant_integrity.test.ts:2574:            amountReceivedByShop: 14000, // != totalAmount 15000
.\tools\src\cross_tenant_integrity.test.ts:2594:            amountReceivedByShop: 15000,
.\tools\src\cross_tenant_integrity.test.ts:2614:            amountReceivedByShop: 15000,
.\_bmad-output\planning-artifacts\session-handoff-phase-2-ready.md:267:12. **Triple Zero invariant** — `amountReceivedByShop == totalAmount` exactly at `Project.state == 'paid'`.
.\_bmad-output\planning-artifacts\session-handoff-phase-2-ready.md:388:- **`ProjectRepo.applyCustomerCancelPatch` uses a Firestore transaction** — not a direct set. This verifies `state == 'draft'` server-side to prevent offline-replay past-draft cancellation.
.\packages\lib_core\lib\src\models\project_patch.dart:95:/// `amountReceivedByShop`. That field stays at 0 from creation through
.\packages\lib_core\lib\src\models\project_patch.dart:111:  /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)
.\packages\lib_core\lib\src\models\project_patch.dart:120:      // Phase 3: totalAmount is set at commit; amountReceivedByShop stays at
.\packages\lib_core\lib\src\models\project_patch.dart:166:/// amountReceivedByShop) when cash is collected at handoff via
.\packages\lib_core\lib\src\models\project_patch.dart:214:/// `amountReceivedByShop` which customer code paths MUST NOT write.
.\packages\lib_core\lib\src\models\project_patch.dart:223:    int? amountReceivedByShop,
.\packages\lib_core\lib\src\models\project_patch.dart:244:    if (amountReceivedByShop != null) {
.\packages\lib_core\lib\src\models\project_patch.dart:245:      out['amountReceivedByShop'] = amountReceivedByShop;
.\packages\lib_core\lib\src\models\project_patch.dart:274:///   4. Writes state=paid, amountReceivedByShop=totalAmount, paidAt=server,
.\packages\lib_core\lib\src\models\project_patch.dart:299:      'amountReceivedByShop': totalAmount,
.\packages\lib_core\lib\src\models\project_patch.dart:329:/// closedAt == null AND amountReceivedByShop == 0`.
.\packages\lib_core\lib\src\models\project_patch.dart:349:        // to draft must not carry a non-zero amountReceivedByShop because
.\packages\lib_core\lib\src\models\project_patch.dart:352:        'amountReceivedByShop': 0,
.\_bmad-output\planning-artifacts\session-handoff-phase-2-1-complete.md:120:- `amountReceivedByShop == totalAmount` at `Project.state == 'paid'`
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:250:| #9 Zero-commission math | §5 Project.amountReceivedByShop + PRD C3.4 AC #4 + C3.5 AC #8 |
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:265:- F3 (Zero-commission math) → §5 Project `amountReceivedByShop` → **reflected in PRD** as C3.4 AC #4 + C3.5 AC #8 ✅
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:359:**Gate 5 — Triple Zero (`amountReceivedByShop == totalAmount`):** No commission, no fees, no reduction.
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:364:| SAD §5 Project schema (v1.0.4 F3 patch) | ✅ `amountReceivedByShop` field added as invariant-enforceable |
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:365:| PRD C3.4 AC #4 | ✅ Triple Zero invariant: `amountReceivedByShop == totalAmount` enforced in commit transaction |
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:628:- [ ] **Synthetic `shop_0` tenant seeded** via `tools/seed_synthetic_shop_0.ts` — must include the new v1.0.4 schema fields: `shopLifecycle: "active"`, `dpdpRetentionUntil: null`, `previousProjectIds` (empty array on customer docs), `amountReceivedByShop` (on test project docs), `feedback` sub-collection (empty)
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:696:| **#9** Zero-commission math | 🔴 | §3 Triple Zero + Differentiator #1 | §5 Project.amountReceivedByShop invariant | **C3.4 AC #4** (`amountReceivedByShop == totalAmount`) + **C3.5 AC #8** (UPI URI invariant) | §6 E3 C3.4 + C3.5 rows with SAD F3 refs | §4.9 commit flow (no commission UX affordance) | `UpiPayButton` uses `am={totalAmount}` literally per adapter contract | ✅ CLOSED at every layer |
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:730:- **Gate 5 — Triple Zero (`amountReceivedByShop == totalAmount`):** ✅ every layer
.\_bmad-output\planning-artifacts\implementation-readiness-report.md:842:5. SAD v1.0.4 §3 (monorepo structure), §4 (auth flows 1–5 including Decision Circle join), §5 (Firestore schema — especially Shop lifecycle fields, Project.amountReceivedByShop, Customer.previousProjectIds, feedback sub-collection), §6 (security rules including shopIsWritable), §7 (all 8 Cloud Functions), §9 (field-partition table + offline replay invariants) — 45 min
.\_bmad-output\planning-artifacts\prd.md:12:  - solution-architecture.md (v1.0.4 — advanced elicitation back-fill with ADRs 013/014/015, Functions 7/8, §9 field-partition table, `feedback` sub-collection, `shopLifecycle` state machine, `amountReceivedByShop` invariant, `previousProjectIds`, `defaultLocale` flag)
.\_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
.\_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
.\_bmad-output\planning-artifacts\prd.md:469:2. `ProjectRepo` exposes exactly three write methods: `applyCustomerPatch(projectId, ProjectCustomerPatch)`, `applyOperatorPatch(projectId, ProjectOperatorPatch)`, `applySystemPatch(projectId, ProjectSystemPatch)`. There is no generic `updateProject(Map<String, dynamic>)` method. Static analysis (the custom lint rule added in the same story) flags any direct `Firestore.doc(...).update({...})` call against a `projects` path.
.\_bmad-output\planning-artifacts\prd.md:473:6. Multi-day offline replay invariants documented in SAD v1.0.4 §9 are verified: (a) 3-day-offline customer cannot revert operator state, (b) 3-day-offline operator cannot overwrite customer unread counts or chat messages, (c) `lastMessageAt` advances monotonically via Cloud Function + transactional get, (d) `amountReceivedByShop` cannot be written by customer at all.
.\_bmad-output\planning-artifacts\prd.md:1276:4. **Triple Zero invariant (v1.0.5 patch per SAD v1.0.4 §5 Project schema + finding F3).** The same commit transaction MUST set `amountReceivedByShop == totalAmount` — no commission, no platform fee, no interception. This is not a display field; it is an architectural invariant on every closed Project. The cross-tenant integrity test enforces this on every CI build: for any Project where `state in ['committed', 'paid', 'delivering', 'closed']`, the test asserts `amountReceivedByShop == totalAmount`. An acceptance-level unit test in `project_repo_test.dart` must assert the invariant at commit-time, not just display-time. If the math ever diverges, CI fails loudly. This makes the zero-commission promise machine-verifiable rather than a marketing claim.
.\_bmad-output\planning-artifacts\prd.md:1280:8. **Standing Rule 11 compliance (v1.0.5 patch).** The commit transaction is the canonical example of a Project state transition and MUST be written as a `ProjectOperatorPatch` (from the customer app this is a special-cased "promote-to-operator-patch" path that the security rules allow only for the `state: draft → committed` transition when `request.auth.uid == resource.data.customerUid`). No `ProjectCustomerPatch` may mutate `state`, `committedAt`, `amountReceivedByShop`, or `totalAmount` outside this one transition.
.\_bmad-output\planning-artifacts\prd.md:1316:8. **Triple Zero UPI invariant (v1.0.5 patch per SAD v1.0.4 §5 Project schema + finding F3).** The `am=` parameter in the UPI deep link MUST equal `totalAmount` EXACTLY — no service fee, no convenience charge, no rounding, no platform margin interposed. The `pa=` parameter MUST equal `shop.upiVpa` directly (the shopkeeper's VPA), never a Yugma-Labs-owned intermediate account. Unit test: parse the generated UPI URI and assert (a) `am=` integer equals `project.totalAmount`, (b) `pa=` equals `shop.upiVpa`, (c) no other numeric `fee` / `charge` / `mdr` parameter exists in the URI. The same `amountReceivedByShop == totalAmount` invariant from C3.4 is re-verified at the transition `committed → paid`: the Firestore transaction that writes `state: "paid"` MUST also assert `amountReceivedByShop == totalAmount` and fail the transition if violated. Cross-tenant integrity test covers the invariant post-transition.
.\_bmad-output\planning-artifacts\prd.md:2401:  - **Updated stories:** I6.7 (AC #7 kill-switch flag split Firestore-real-time vs Remote Config per SAD ADR-007 v1.0.4 clarification; AC #8 adapter consumer discipline), C3.4 (AC #4 Triple Zero `amountReceivedByShop == totalAmount` invariant — Phase 3, 2026-04-30 patch: the field is NOT set at commit; it stays 0 until the operator runs `applyOperatorMarkPaidPatch`. The invariant is asserted at the rule layer for any transition into `paid|closed`. AC #8 Standing Rule 11 compliance note), C3.5 (AC #8 UPI URI invariant — `am=` equals `totalAmount`, `pa=` equals `shop.upiVpa`, no commission. Phase 3 patch: the customer's "I paid" tap parks the project at `awaiting_verification`; operator runs `applyOperatorMarkPaidPatch` to advance to `paid`), S4.10 (AC #7/#8/#9 RBI guardrails: `reminderOptInByBhaiya`, `reminderCountLifetime` capped at 3, `reminderCadenceDays` 7-30 shopkeeper-controlled).
.\_bmad-output\planning-artifacts\prd.md:2422:  - *Gap 9 (zero-commission math invariant) → closed by **C3.4 + operator mark-paid (Phase 3, 2026-04-30)**: `amountReceivedByShop` stays 0 through commit, flips to `totalAmount` only inside `applyOperatorMarkPaidPatch`; rule layer asserts equality at every transition into `paid|closed`. Tested in CI (`cross_tenant_integrity.test.ts` Phase 3 describe block, 30 tests).*
.\packages\lib_core\lib\src\models\project.dart:49:///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
.\packages\lib_core\lib\src\models\project.dart:92:    @Default(0) int amountReceivedByShop,
.\packages\lib_core\lib\src\models\project.dart:143:  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
.\packages\lib_core\lib\src\models\project.dart:145:  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
.\_bmad-output\planning-artifacts\epics-and-stories.md:352:| **C3.4** *(v1.0.5 updated)* | 🦴 | As Sunita-ji's son, I want to "place the order" once family agrees, with Phone OTP at commit. **AC #4 Triple Zero invariant:** `amountReceivedByShop == totalAmount` enforced in the commit transaction. **AC #8 Standing Rule 11:** commit is a `ProjectOperatorPatch` with a special-cased customer-path exception for `draft → committed` only | anon→phone | AuthProvider | `otpAtCommitEnabled` | 1 | Y | I6.2, I6.7, **I6.12**, C3.1, C3.2 | XL | SAD §4 Flow 1, ADR-002, ADR-009, R12, SAD v1.0.4 §5 Project schema finding F3 |
.\_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
.\_bmad-output\planning-artifacts\epics-and-stories.md:668:- **C3.4** (§6) — AC #4 Triple Zero invariant `amountReceivedByShop == totalAmount`; AC #8 Standing Rule 11 compliance; dependency +I6.12.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"Future<.*createDraft|createDraft\\(\" packages apps -n" in C:\Alok\Business Projects\Almira-Project
 succeeded in 1366ms:
packages\lib_core\lib\src\repositories\project_repo.dart:467:  Future<String> createDraft({
packages\lib_core\test\repositories\project_repo_test.dart:770:      final id = await repo.createDraft(
packages\lib_core\test\repositories\project_repo_test.dart:793:      final id = await repo.createDraft(
packages\lib_core\test\repositories\project_repo_test.dart:856:      final id = await repo.createDraft(
apps\customer_app\lib\features\project\draft_controller.dart:261:  Future<void> _createDraftProject(List<LineItem> items) async {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -Skip 430 -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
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
    });
    _log.info(
      'applyCustomerDraftLineItemPatch: projectId=$projectId '
      'items=${items.length}',
    );
  }

  /// Deletes a draft Project (state must be 'draft').
  ///
  /// Transaction-backed: verifies the document exists and state == 'draft'
  /// before deleting. Throws [ProjectRepoException] if missing or non-draft.
  Future<void> deleteDraft(String projectId) async {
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
          'deleteDraft requires draft, got $currentState',
        );
      }
      txn.delete(ref);
    });
    _log.info('deleteDraft: projectId=$projectId');
  }


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts -TotalCount 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Skip 220 -First 180" in C:\Alok\Business Projects\Almira-Project
 succeeded in 419ms:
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
          updatedAt: new Date(),
        });

      await db
        .collection('shops')
        .doc(shopId)
        .collection('today_tasks')
        .doc('task-seed')
        .set({
          shopId,
          taskId: 'task-seed',
          operatorUid: `op-${shopId}-owner`,
          completed: false,
          createdAt: new Date(),
        });

      // /shops/{shopId}/operators â€” shop-scoped subcollection (distinct from
      // the top-level /operators/{uid} collection seeded above).
      await db
        .collection('shops')
        .doc(shopId)
        .collection('operators')
        .doc(`op-${shopId}-owner`)
        .set({
          uid: `op-${shopId}-owner`,
          shopId,
          role: 'bhaiya',
        });
    }

    // WS5.3 seed â€” global system doc. Written via Admin SDK (rules-disabled)
    // to mirror how Cloud Functions write it. Client reads are gated by
    // isYugmaAdmin() â€” shop operators and customers must never reach this.
    await db.collection('system').doc('audit_results').set({
      createdAt: new Date(),
      summary: { flagged: 0, checked: 0 },
    });
  });
});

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
  'udhaarLedger',
  'feedback',
  'projects',
  'customers',
  'customer_memory',
  'chatThreads',
  'decision_circles',
  'telemetry',
  'today_tasks',
  'operators',
];

// Sub-collections that are intentionally readable by any signed-in user
// (the marketing site + customer apps need them for branding, catalog
// browsing, and runtime flags). Cross-tenant read here is DESIGN, not a leak.
// WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
// â€” all use `allow read: if isSignedIn()`.
const PUBLIC_SUB_COLLECTIONS = [
  'theme',
  'featureFlags',
  'inventory',
  'voiceNotes',
  'curatedShortlists',
  'golden_hour_photos',
];

// -----------------------------------------------------------------------------
// Test cases â€” PRD I6.4 ACs #5â€“#7
// -----------------------------------------------------------------------------

describe('Cross-tenant integrity (rules.test)', () => {
  // ---- AC #5: cross-tenant READ rejection ----

  describe('shop_1 operator â†’ shop_0 reads', () => {
    test.each(PRIVATE_SUB_COLLECTIONS)(
      'shop_1 operator cannot read /shops/shop_0/%s (private)',
      async (collection) => {
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertFails(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test.each(PUBLIC_SUB_COLLECTIONS)(
      'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
      async (collection) => {
        // Theme + feature-flag mirrors are intentionally signed-in-readable
        // so the marketing site and customer apps can render any shop's
        // branding without per-shop auth. Cross-tenant READ here is design,
        // not a leak â€” write paths remain shop-scoped (see operator write
        // rejection tests below).
        const db = ctxAsShopOperator('shop_1').firestore();
        await assertSucceeds(
          db.collection('shops').doc('shop_0').collection(collection).get(),
        );
      },
    );

    test('shop_1 operator CAN read /shops/shop_0 doc (public by design)',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\models\\project.dart -TotalCount 210" in C:\Alok\Business Projects\Almira-Project
 succeeded in 368ms:
// =============================================================================
// Project â€” Freezed model for /shops/{shopId}/projects/{projectId}.
//
// Schema per SAD v1.0.4 Â§5, Project section, with Â§9 v1.0.4 field-partition
// table annotations. Every field is tagged with its partition owner in the
// doc comment so the sealed-union patches in `project_patch.dart` stay in
// sync without drift.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

import 'line_item.dart';

part 'project.freezed.dart';
part 'project.g.dart';

/// Project state machine â€” owned by operator (cannot be written by customer
/// except for the special `draft â†’ cancelled` transition, gated by rule).
enum ProjectState {
  @JsonValue('draft')
  draft,

  @JsonValue('negotiating')
  negotiating,

  @JsonValue('committed')
  committed,

  @JsonValue('paid')
  paid,

  @JsonValue('delivering')
  delivering,

  @JsonValue('closed')
  closed,

  @JsonValue('awaiting_verification')
  awaitingVerification,

  @JsonValue('cancelled')
  cancelled,
}

/// The Project document.
///
/// Field partition (SAD Â§9 v1.0.4):
///   Customer-owned: `occasion`, `unreadCountForCustomer`
///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,
///                   `closedAt`, `customerDisplayName`, `customerPhone`,
///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
///                   `unreadCountForShopkeeper`
///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
///                   (Cloud Function writes only)
///
/// Enforcement is at compile-time via the three sealed-union patch classes
/// in `project_patch.dart`. Repository methods accept ONLY typed patches,
/// never `Map<String, dynamic>`. See PRD Standing Rule 11.
@freezed
class Project with _$Project {
  const factory Project({
    // ---- Identity ----
    required String projectId,
    required String shopId,
    required String customerId,
    required String customerUid,

    // ---- Customer-owned fields (SAD Â§9 partition) ----

    /// Customer-owned. Set at Project creation, immutable thereafter.
    /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.
    String? occasion,

    /// Customer-owned. Reset to 0 on open by the customer.
    @Default(0) int unreadCountForCustomer,

    // ---- Operator-owned fields (SAD Â§9 partition) ----

    /// Operator-owned. State machine transitions are gated by security rules
    /// (special-cased `draft â†’ cancelled` by customer is allowed via
    /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
    @Default(ProjectState.draft) ProjectState state,

    /// Operator-owned. Negotiated total in INR (paise omitted for v1 â€”
    /// almirah prices are round rupees at this scale).
    @Default(0) int totalAmount,

    /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**
    /// must equal `totalAmount` at the `paid` state. Customer cannot write.
    /// Enforced at CI by cross-tenant integrity test.
    @Default(0) int amountReceivedByShop,

    /// Operator-owned. Denormalized line items for offline reads.
    @Default(<LineItem>[]) List<LineItem> lineItems,

    /// Operator-owned. Set when customer enters phone OTP at commit.
    DateTime? committedAt,
    DateTime? paidAt,
    DateTime? deliveredAt,
    DateTime? closedAt,

    /// Operator-owned. Read from customer_memory or UPI intent return.
    String? customerDisplayName,
    String? customerPhone,
    String? customerVpa,

    /// Operator-owned. Links to the Pariwar pillar (feature-flagged).
    String? decisionCircleId,

    /// Operator-owned. Payment method chosen by customer at checkout.
    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
    String? paymentMethod,

    /// Operator-owned. Links to the ADR-010 accounting mirror.
    String? udhaarLedgerId,

    /// Operator-owned. Reset to 0 on open by any operator.
    @Default(0) int unreadCountForShopkeeper,

    // ---- System-owned fields (Cloud Function writes only) ----

    /// System-owned. Short preview of the most recent chat message for
    /// Project list rendering without an extra read.
    String? lastMessagePreview,

    /// System-owned. Monotonically advances via transactional get + set in
    /// the new-message Cloud Function (SAD Â§9 invariant #3).
    DateTime? lastMessageAt,

    /// System-owned. Server timestamp on every write regardless of actor.
    DateTime? updatedAt,

    // ---- Timestamps (immutable after create) ----
    required DateTime createdAt,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  const Project._();

  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
  /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).
  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\package.json" in C:\Alok\Business Projects\Almira-Project
 succeeded in 349ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --unified=40 c813a32453633c2625564cc97cd4287d98e4e090 -- firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 359ms:
diff --git a/firestore.rules b/firestore.rules
index 937ca06..367d983 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -1,88 +1,105 @@
 rules_version = '2';
 
 // =============================================================================
 // Yugma Dukaan — Firestore Security Rules
 // Per-shop scoping enforced on every read and write.
 // Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
 // against this file on every PR — see ADR-012, R9.
 //
 // Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
 // Per-collection rules expand as Sprints 2–6 ship the corresponding stories.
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
       return isSignedIn() && callerShopId() == shopId;
     }
 
     function isShopOperator(shopId) {
       return isShopMember(shopId) && isGoogleSignedIn() &&
         (callerRole() == 'bhaiya'
          || callerRole() == 'beta'
          || callerRole() == 'munshi');
     }
 
     // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
     // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD §5
     // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
     // to `shopkeeper / son / munshi` — now aligned. The `signupNewOperator`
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
     // Console (Project Settings → App Check); the rule layer additionally
     // gates writes via the shopId token claim issued through auth flows.
 
     // -------------------------------------------------------------------------
     // Shop lifecycle write-freeze helper (SAD §6 v1.0.4 + ADR-013 + R16/DPDP)
     // -------------------------------------------------------------------------
     // Freezes ALL client writes as soon as shopLifecycle leaves "active".
@@ -364,85 +381,114 @@ service cloud.firestore {
       // permission-denied at runtime.
       // =====================================================================
 
       // ---------------------------------------------------------------------
       // State-machine helper for Project transitions (SAD §9 + PRD C3.x)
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
       // /shops/{shopId}/projects/{projectId} — per PRD C3.1–C3.12, SAD §9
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
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && callerShopMatchesOrUnset(shopId)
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
         // affectedKeys().hasOnly() to prevent REST API bypass of Dart
         // typed-patch classes. Without this, a malicious client could set
         // totalAmount: 0 via the Firebase REST API.
         //
         // §15.1.B Triple Zero invariant — the close-state predicate.
         // Whenever a project transitions into (or remains in) `closed`,
         // amountReceivedByShop MUST equal totalAmount. The Dart typed
         // patches enforce this client-side; this rule blocks REST clients
         // that bypass them. Earlier states (draft, negotiating) are
         // allowed to have the values diverge transiently.
         // §15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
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
                            // Customer same-state writes — three sub-branches.
                            (request.resource.data.state == resource.data.state
                             && (
                               // (a) General metadata: allowed in any state.
                               //     customerVpa is NOT here — it travels with
                               //     the awaiting_verification UPI claim only.
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\customer_app\\lib\\features\\project\\draft_controller.dart | Select-Object -Skip 220 -First 90" in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
    final current = state.valueOrNull;
    if (current == null) return;

    final updatedItems = [...current.lineItems, item];

    // Optimistic update.
    state = AsyncData(current.copyWith(lineItems: updatedItems));

    if (current.project == null) {
      // The project was deleted (AC #5 triggered) â€” re-create it.
      await _createDraftProject(updatedItems);
    } else {
      await _updateDraftLineItems(current.project!.projectId, updatedItems);
    }
  }

  /// Cancel the draft project entirely (draft -> cancelled).
  Future<void> cancelDraft() async {
    final current = state.valueOrNull;
    if (current == null || current.project == null) return;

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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path apps\\customer_app\\lib\\features\\project\\draft_controller.dart | Select-Object -Skip 310 -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show c813a32453633c2625564cc97cd4287d98e4e090:firestore.rules | Select-String -Pattern "Draft-only commerce" -Context 0,10' in C:\Alok\Business Projects\Almira-Project
 succeeded in 498ms:

>                               // (b) Draft-only commerce fields: lineItems + totalAmount.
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



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "setCustomUserClaims|shopId.*claim|custom claim|claims" functions packages apps tools -n' in C:\Alok\Business Projects\Almira-Project
 succeeded in 366ms:
functions\test\provision_new_shop.test.ts:8://   4. Success path writes all 3 collections and sets custom claims
functions\test\provision_new_shop.test.ts:86:  auth: jest.fn(() => ({ setCustomUserClaims: mockSetCustomUserClaims })),
functions\test\provision_new_shop.test.ts:171:  test('success path writes all 3 collections and sets custom claims', async () => {
functions\test\provision_new_shop.test.ts:211:    // Custom claims set with correct payload.
tools\src\seed_synthetic_shop_0.ts:117:  // 1. Create the operator user in Firebase Auth with custom claims.
tools\src\seed_synthetic_shop_0.ts:132:  await auth.setCustomUserClaims(shop.ownerUid, {
tools\src\cross_tenant_integrity.test.ts:945:    test('shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)', async () => {
tools\src\cross_tenant_integrity.test.ts:952:          // Intentionally no shopId claim — anonymous users don't have it.
tools\src\cross_tenant_integrity.test.ts:969:  // isShopMember(shopId), which checks the shopId token claim.
tools\src\cross_tenant_integrity.test.ts:1000:  // yugmaAdmin custom claim. Now only Yugma Labs admins (claim yugmaAdmin==true)
tools\src\cross_tenant_integrity.test.ts:1134:      // shop_1 op has shopId:'shop_1' claim — they must not be able to write
tools\src\cross_tenant_integrity.test.ts:1280:    test('Phase 5B r2 (Codex r1 #1) — phone-OTP user without shopId claim cannot create project (locks down null-claim bypass)', async () => {
tools\src\cross_tenant_integrity.test.ts:1283:      // which let phone-OTP or Google users without a shopId claim
tools\src\cross_tenant_integrity.test.ts:1289:        // Intentionally NO shopId claim — simulates the pre-claim window.
tools\src\cross_tenant_integrity.test.ts:1446:      // stranger-uid has shopId:'shop_1' claim but is NOT thread-p1's customerUid
tools\src\cross_tenant_integrity.test.ts:1533:      // phone-verified shop_1 customer has shopId:'shop_1' claim — must not
tools\src\cross_tenant_integrity.test.ts:1646:      // stranger-uid has shopId:'shop_1' claim but is not thread-p1's customerUid
functions\src\provision_new_shop.ts:17://   (d) Custom claims: { shopId: slug, role: 'bhaiya' } on ownerUid
functions\src\provision_new_shop.ts:141:    // (d) Custom claims
functions\src\provision_new_shop.ts:142:    await admin.auth().setCustomUserClaims(ownerUid, {
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:311:        // claims to have built. No lossy encoding, no mangled conjuncts.
apps\shopkeeper_app\lib\main.dart:5://   - shopId is resolved from the Google operator's custom claim after
apps\shopkeeper_app\lib\main.dart:70:            // the real shopId comes from the operator's custom claim.
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:6://      (so operators can confirm UPI / bank-transfer claims).
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:34:      // claims park projects at awaiting_verification. The operator must be
packages\lib_core\lib\src\shop_id_provider.dart:42:///                 operator's `shopId` claim is read.
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:346:  // Token claims
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:356:    return result.claims ?? {};
packages\lib_core\lib\src\adapters\auth_provider.dart:291:  /// Returns the current user's ID token claims, force-refreshing when
packages\lib_core\lib\src\adapters\auth_provider.dart:293:  /// Ops app uses this to read the `role` custom claim set by the backend
apps\customer_app\lib\features\project\payment_screen.dart:9://          the path: UPI / bank-transfer claims park at
apps\customer_app\lib\features\project\payment_screen.dart:13://          project state via _successHeadline — never claims "paid"
apps\customer_app\lib\features\project\payment_controller.dart:10://          UPI / bank-transfer claims; COD self-tag remains in committed.
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:123:  /// Role is resolved from ID-token claims (matching Firestore rule layer);
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:134:    // Resolve role from token claims — this is what Firestore security rules
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:136:    final claims = await authProvider.getTokenClaims(forceRefresh: true);
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:137:    final roleStr = claims['role'] as String? ?? '';
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:161:        'operator resolved: uid=${user.uid} role=${role.name} (from claims)',
apps\shopkeeper_app\lib\features\auth\auth_controller.dart:173:        // Role from token claims; rest (displayName, email, joinedAt,
packages\lib_core\lib\src\models\inventory_sku.dart:46:/// Material type. Affects durability claims + price positioning.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\shop_id_provider.dart -TotalCount 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
// =============================================================================
// ShopIdProvider â€” current tenant identifier.
//
// Every Firestore read/write in lib_core must scope by this value. The
// cross-tenant integrity test (cross_tenant_integrity_test.dart) asserts
// that a `shop_1` operator cannot read or write `shop_0` documents.
//
// Per SAD Â§5: shopId is a human-readable slug (e.g. `sunil-trading-company`),
// NOT a UUID. Validated unique at onboarding.
//
// PRD I6.4 â€” this is the foundation of multi-tenant scoping.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Currently-active shop ID.
///
/// In v1 the customer_app is built per-shop (shop #1 = `sunil-trading-company`)
/// so the value is compile-time. From shop #2 onwards, the shopId is read
/// from the marketing-site subdomain or a deep link param.
///
/// The shopkeeper_app reads its shopId from the operator's Firebase custom
/// claim (`request.auth.token.shopId`).
class ShopIdProvider {
  const ShopIdProvider(this.shopId);

  /// Active shop slug. Empty string is forbidden (will fail security rules).
  final String shopId;

  /// The synthetic tenant used by the cross-tenant integrity test.
  /// Documents in this shop must NEVER be readable by any other shop.
  static const String syntheticShopId = 'shop_0';

  /// The flagship shop for v1.
  static const String flagshipShopId = 'sunil-trading-company';
}

/// Riverpod provider â€” overridden in main.dart per app target.
///
/// Customer app: overridden with the slug from build config.
/// Shopkeeper app: overridden after Google Sign-In completes and the
///                 operator's `shopId` claim is read.
final shopIdProviderProvider = Provider<ShopIdProvider>((ref) {
  throw UnimplementedError(
    'shopIdProviderProvider must be overridden in main.dart with a real shopId',
  );
});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "previousProjectIds|isPhoneVerified|phone" functions apps packages -n | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
packages\lib_core\test\services\session_bootstrap_test.dart:11://   - Phone-verified user → outcome = sessionRestored, tier=phoneVerified
packages\lib_core\test\services\session_bootstrap_test.dart:53:      expect(result.restoredUser!.isPhoneVerified, isFalse);
packages\lib_core\test\services\session_bootstrap_test.dart:56:    test('phone-verified user → sessionRestored (tier=phoneVerified)',
packages\lib_core\test\services\session_bootstrap_test.dart:62:          uid: 'phone-1',
packages\lib_core\test\services\session_bootstrap_test.dart:63:          phoneNumber: '+919876543210',
packages\lib_core\test\services\session_bootstrap_test.dart:74:      expect(result.restoredUser!.tier, AuthTier.phoneVerified);
packages\lib_core\test\services\session_bootstrap_test.dart:75:      expect(result.restoredUser!.isPhoneVerified, isTrue);
packages\lib_core\test\services\session_bootstrap_test.dart:76:      expect(result.restoredUser!.phoneNumber, equals('+919876543210'));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:5:// "anonymous → DC join → Project draft → phone upgrade → assert all 3
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:14://   - Anonymous sign-in → phone upgrade preserves the UID
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:15://   - Customer doc gets phoneVerifiedAt + phoneNumber + isPhoneVerified:true
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:21://   - Destination customer doc marked phone-verified
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:33:import 'package:lib_core/src/services/phone_upgrade_coordinator.dart';
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:81:                        : AuthTier.phoneVerified,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:83:                    isPhoneVerified: !u.isAnonymous,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:84:                    phoneNumber: u.phoneNumber,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:98:      isPhoneVerified: false,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:105:          String phoneE164) async =>
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:122:      tier: AuthTier.phoneVerified,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:124:      isPhoneVerified: true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:125:      phoneNumber: '+919876543210',
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:153:/// linkWithCredential succeeds, UID preserved, user becomes phone-verified.
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:157:/// the mock doesn't handle the anonymous→phone-verified state transition.
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:176:      isPhoneVerified: false,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:183:          String phoneE164) async =>
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:195:      tier: AuthTier.phoneVerified,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:197:      isPhoneVerified: true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:198:      phoneNumber: '+919876543210',
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:217:  const phoneE164 = '+919876543210';
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:218:  const destUid = 'phone-verified-existing-uid';
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:243:    test('linkWithCredential preserves UID and marks phone-verified', () async {
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:249:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:254:      expect(result.user.isPhoneVerified, isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:257:      expect(result.user.phoneNumber, equals(phoneE164));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:259:      // PRD I6.2 AC #3: Customer doc updated with phoneVerifiedAt + phoneNumber
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:267:      expect(custDoc.data()!['isPhoneVerified'], isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:268:      expect(custDoc.data()!['phoneNumber'], equals(phoneE164));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:269:      expect(custDoc.data()!['phoneVerifiedAt'], isNotNull);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:313:        'isPhoneVerified': true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:314:        'phoneNumber': phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:315:        'previousProjectIds': <String>[],
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:335:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:341:      expect(result.user.isPhoneVerified, isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:349:    test('destination customer doc has phone stamp after collision merger',
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:354:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:364:      expect(destDoc.data()!['isPhoneVerified'], isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:365:      expect(destDoc.data()!['phoneNumber'], equals(phoneE164));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:366:      expect(destDoc.data()!['phoneVerifiedAt'], isNotNull);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:373:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:395:          phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:404:      // doc must not get a stale phoneVerifiedAt.
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:428:        'isPhoneVerified': true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:429:        'phoneNumber': phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:430:        'phoneVerifiedAt': originalDestTimestamp,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:431:        'previousProjectIds': <String>[],
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:440:          phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:445:      // Verify dest doc's phoneVerifiedAt is unchanged — if markPhoneVerified
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:456:        destDoc.data()!['phoneVerifiedAt'],
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:482:          phoneE164: phoneE164,
apps\shopkeeper_app\test\widget_test.dart:54:          isPhoneVerified: false,
apps\shopkeeper_app\test\widget_test.dart:498:                      isPhoneVerified: false,
functions\test\phone_auth_quota_monitor.test.ts:2:// phoneAuthQuotaMonitor tests — WS6.2 per-shop graduated response.
functions\test\phone_auth_quota_monitor.test.ts:61:          if (docId === 'phone_auth_quota') {
functions\test\phone_auth_quota_monitor.test.ts:118:import './../src/phone_auth_quota_monitor';
functions\test\phone_auth_quota_monitor.test.ts:137:describe('phoneAuthQuotaMonitor (per-shop WS6.2)', () => {
functions\test\phone_auth_quota_monitor.test.ts:150:      'phoneAuthQuotaMonitor: check complete',
functions\test\phone_auth_quota_monitor.test.ts:190:        updatedByUid: 'system_phone_auth_quota_monitor',
functions\test\phone_auth_quota_monitor.test.ts:278:      'Failed to write phone auth quota audit entry',
apps\shopkeeper_app\test\inventory_test.dart:655:                      isPhoneVerified: false,
apps\shopkeeper_app\test\inventory_test.dart:706:                      isPhoneVerified: false,
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:84:          reason: 'phone should be digits-only, +91 and spaces stripped',
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:292:    // characters on the receiving phone.
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:317:              'the same message on the receiving phone as we authored',
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:362:        // WhatsApp's URL parser on the receiving phone).
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:6://   - confirmPhoneVerification (anonymous → phone upgrade preserves UID)
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:41:        expect(user.isPhoneVerified, isFalse);
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:104:    // confirmPhoneVerification — anonymous → phone upgrade preserves UID
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:109:        'plain phone sign-in (no anonymous session) returns phoneVerified user',
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:111:          // MockFirebaseAuth ships a stubbed phone-credential flow.
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:115:              uid: 'phone-uid-1',
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:116:              phoneNumber: '+919876543210',
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:126:          expect(user.tier, AuthTier.phoneVerified);
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:127:          expect(user.isPhoneVerified, isTrue);
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:128:          expect(user.phoneNumber, '+919876543210');
packages\lib_core\test\adapters\auth_provider_firebase_test.dart:160:      test('rejects malformed phone numbers', () async {
packages\lib_core\test\adapters\auth_provider_stubs_test.dart:5://   1. Throw UnimplementedError on the phone-verification path (they are stubs)
packages\lib_core\test\adapters\auth_provider_stubs_test.dart:97:        'phone path throws UnimplementedError (use email magic link instead)', // skip: platform plugin not available in CI test env
packages\lib_core\test\adapters\auth_provider_stubs_test.dart:139:        'phone path throws UnimplementedError (UI must skip OTP screen)', // skip: platform plugin not available in CI test env
packages\lib_core\README.md:53:    │   ├── phone_upgrade_coordinator.dart  # Anonymous → Phone UID merger
functions\test\aggregate_cost_attribution.test.ts:70:          if (docId === 'phone_auth_quota') {
packages\lib_core\lib\lib_core.dart:110:export 'src/services/phone_upgrade_coordinator.dart';
packages\lib_core\lib\src\adapters\auth_provider.dart:25:  /// Tier 1 — phone-verified. Required at the commit moment per C3.4.
packages\lib_core\lib\src\adapters\auth_provider.dart:26:  /// Maps to PRD `phoneVerified`.
packages\lib_core\lib\src\adapters\auth_provider.dart:27:  phoneVerified,
packages\lib_core\lib\src\adapters\auth_provider.dart:45:    required this.isPhoneVerified,
packages\lib_core\lib\src\adapters\auth_provider.dart:46:    this.phoneNumber,
packages\lib_core\lib\src\adapters\auth_provider.dart:49:    this.phoneVerifiedAt,
packages\lib_core\lib\src\adapters\auth_provider.dart:52:  /// Stable Firebase UID. Survives the anonymous → phone-verified upgrade
packages\lib_core\lib\src\adapters\auth_provider.dart:59:  /// E.164 phone number, present once tier == phoneVerified.
packages\lib_core\lib\src\adapters\auth_provider.dart:60:  final String? phoneNumber;
packages\lib_core\lib\src\adapters\auth_provider.dart:69:  /// Note: an upgraded user has isAnonymous == false AND isPhoneVerified == true.
packages\lib_core\lib\src\adapters\auth_provider.dart:72:  /// True once a phone OTP has been confirmed.
packages\lib_core\lib\src\adapters\auth_provider.dart:73:  final bool isPhoneVerified;
packages\lib_core\lib\src\adapters\auth_provider.dart:76:  final DateTime? phoneVerifiedAt;
packages\lib_core\lib\src\adapters\auth_provider.dart:85:          phoneNumber == other.phoneNumber &&
packages\lib_core\lib\src\adapters\auth_provider.dart:88:          isPhoneVerified == other.isPhoneVerified;
packages\lib_core\lib\src\adapters\auth_provider.dart:94:        phoneNumber,
packages\lib_core\lib\src\adapters\auth_provider.dart:97:        isPhoneVerified,
packages\lib_core\lib\src\adapters\auth_provider.dart:102:      'AppUser(uid: $uid, tier: $tier, phone: $phoneNumber, anon: $isAnonymous)';
packages\lib_core\lib\src\adapters\auth_provider.dart:105:/// Result of a phone verification request — opaque handle the caller must
packages\lib_core\lib\src\adapters\auth_provider.dart:148:  /// Account-already-in-use during anonymous → phone upgrade
packages\lib_core\lib\src\adapters\auth_provider.dart:152:  /// Provider is already linked to the current user — e.g., a phone-verified
packages\lib_core\lib\src\adapters\auth_provider.dart:182:/// phone-verified UID using the same already-validated credential.
packages\lib_core\lib\src\adapters\auth_provider.dart:185:/// phone-verified account. Callers (PhoneUpgradeCoordinator) should:
packages\lib_core\lib\src\adapters\auth_provider.dart:218:  /// The existing phone-verified AppUser the provider signed into as
packages\lib_core\lib\src\adapters\auth_provider.dart:249:  /// Currently authenticated user (anonymous, phone-verified, or Google).
packages\lib_core\lib\src\adapters\auth_provider.dart:260:  /// Tier 1, step 1 of 2: send the OTP code to the user's phone.
packages\lib_core\lib\src\adapters\auth_provider.dart:269:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164);
packages\lib_core\lib\src\adapters\auth_provider.dart:272:  /// session to phone-verified.
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:34:  /// The phone path becomes a no-op — UI must skip the phone step entirely
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:37:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:39:      'AuthProviderEmailMagicLink does not support phone verification. '
packages\lib_core\test\observability\observability_smoke_test.dart:24:      'auth_phone_otp_requested',
packages\lib_core\test\observability\observability_smoke_test.dart:25:      'auth_phone_verified',
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:6:// phone OTP flow against MSG91's HTTP API at ~₹0.20/SMS.
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:47:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:49:    //   - body: {mobile: phoneE164.substring(1), authkey: msg91AuthKey, ...}
packages\lib_core\lib\src\services\session_bootstrap.dart:114:      'tier=${user.tier} phoneVerified=${user.isPhoneVerified}',
packages\lib_core\lib\src\services\session_bootstrap.dart:127:            'is_phone_verified': user.isPhoneVerified ? 1 : 0,
packages\lib_core\lib\src\services\session_bootstrap.dart:134:    // this UID without exposing phone number (which would violate
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:26:  /// fire-and-forget increment to `system/phone_auth_quota/shops/{shopId}` so
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:82:  // Tier 1 — Phone OTP (with anonymous → phone upgrade preserving UID)
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:87:    String phoneE164,
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:89:    if (!_isE164(phoneE164)) {
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:92:        'Phone number "$phoneE164" is not in E.164 format',
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:123:        phoneNumber: phoneE164,
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:197:        // existing phone-verified UID without consuming a new OTP.
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:203:            // shouldn't happen for phone auth but we handle it defensively.
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:242:    // ---- Plain phone sign-in (no anonymous session) ----
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:363:  /// Fire-and-forget increment of `system/phone_auth_quota/shops/{shopId}`
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:377:        .doc('phone_auth_quota')
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:403:  // expected customer has an Indian phone number.
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:408:  // the input AND the caller passes an explicit non-IN phone number in a
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:413:  /// Validate an E.164 phone number. Indian numbers (+91) are validated
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:418:  static bool _isE164(String phone) {
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:419:    if (phone.startsWith('+91')) {
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:420:      return _indiaMobilePattern.hasMatch(phone);
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:422:    return _e164FallbackPattern.hasMatch(phone);
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:433:      isPhoneVerified: user.phoneNumber != null && user.phoneNumber!.isNotEmpty,
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:434:      phoneNumber: user.phoneNumber,
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:437:      phoneVerifiedAt: user.metadata.lastSignInTime,
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:446:    if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:447:      return AuthTier.phoneVerified;
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:462:      case 'invalid-phone-number':
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:2:// PhoneUpgradeCoordinator — orchestrates the anonymous → phone upgrade flow.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:15://   1. anonymous user tries linkWithCredential with phone credential
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:17://      phone-verified that number with a different UID)
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:44:/// from the abandoned anonymous UID to the existing phone-verified UID.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:164:  /// credential-already-in-use collision. Existing phone-verified UID
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:185:  /// Upgrade the currently-signed-in anonymous user to phone-verified.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:188:  ///   1. Confirm the phone OTP via AuthProvider. If the current session
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:191:  ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:195:  ///      by signing into the existing phone-verified UID via the
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:207:  /// the user is phone-verified in Firebase Auth but the Customer Firestore
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:212:  /// and surface "phone verified but profile not saved — please retry" to
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:218:    required String phoneE164,
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:242:      await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:245:        'phone upgrade happy path: uid=${linkedUser.uid} phone=$phoneE164',
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:271:      // inspect and repair. We also do NOT mark the dest phone-verified
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:279:      // Step 2: write phone stamp to the destination customer doc. Per
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:283:      await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:291:        'phone upgrade collision merger complete: sourceUid=$sourceUid '
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:292:        'destUid=${destUser.uid} phone=$phoneE164',
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:308:/// `auth_phone_verified` which IS in the canonical set. The caller fires
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:6:// asks for a phone number; payment proceeds directly via UPI intent, which
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:37:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:39:      'AuthProviderUpiOnly does not collect phone numbers at commit. '
packages\lib_core\lib\src\models\project_patch.dart:102:    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages\lib_core\lib\src\models\project.dart:97:    /// Operator-owned. Set when customer enters phone OTP at commit.
packages\lib_core\lib\src\models\customer.dart:18:    String? phoneNumber,
packages\lib_core\lib\src\models\customer.dart:19:    @Default(false) bool isPhoneVerified,
packages\lib_core\lib\src\models\customer.dart:20:    DateTime? phoneVerifiedAt,
packages\lib_core\lib\src\models\customer.dart:26:    @Default(<String>[]) List<String> previousProjectIds,
packages\lib_core\lib\src\models\customer.dart:37:  bool get isRepeatCustomer => previousProjectIds.isNotEmpty;
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:115:    final phoneDigits = whatsappRaw.replaceAll(RegExp(r'[^0-9]'), '');
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:116:    if (phoneDigits.isEmpty) {
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:142:        Uri.parse('https://wa.me/$phoneDigits?text=$encodedMessage');
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:146:      'phone=$phoneDigits',
functions\src\phone_auth_quota_monitor.ts:2:// phoneAuthQuotaMonitor — Sprint 5 R8 + WS6.2 per-shop observability.
functions\src\phone_auth_quota_monitor.ts:5://   system/phone_auth_quota/shops/{shopId}
functions\src\phone_auth_quota_monitor.ts:15:// Audit summary written to system/phone_auth_quota/{YYYY-MM}/checks/{auto-id}.
functions\src\phone_auth_quota_monitor.ts:23:const SYSTEM_UID = 'system_phone_auth_quota_monitor';
functions\src\phone_auth_quota_monitor.ts:41:export const phoneAuthQuotaMonitor = onSchedule(
functions\src\phone_auth_quota_monitor.ts:53:    logger.info('phoneAuthQuotaMonitor: check started');
functions\src\phone_auth_quota_monitor.ts:62:      .doc('phone_auth_quota')
functions\src\phone_auth_quota_monitor.ts:119:        .doc('phone_auth_quota')
functions\src\phone_auth_quota_monitor.ts:134:      logger.error('Failed to write phone auth quota audit entry', {
functions\src\phone_auth_quota_monitor.ts:139:    logger.info('phoneAuthQuotaMonitor: check complete', {
packages\lib_core\lib\src\locale\strings_hi.dart:227:  String get phoneInputLabel => 'अपना फ़ोन नंबर दीजिए';
packages\lib_core\test\cross_tenant_integrity_test.dart:65:        expect(cust.previousProjectIds, isEmpty);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem snap_now2.png | Select-Object FullName,Length,LastWriteTime; git ls-tree c813a32453633c2625564cc97cd4287d98e4e090 snap_now2.png' in C:\Alok\Business Projects\Almira-Project
 succeeded in 433ms:

100644 blob 66e9badbd8ad42a30b5337cf086583d7000f39dc	snap_now2.png
FullName                                               Length LastWriteTime        
--------                                               ------ -------------        
C:\Alok\Business Projects\Almira-Project\snap_now2.png  84099 4/13/2026 11:46:34 AM



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git cat-file -s 66e9badbd8ad42a30b5337cf086583d7000f39dc; git hash-object snap_now2.png; git cat-file -s $(git hash-object snap_now2.png)' in C:\Alok\Business Projects\Almira-Project
2026-05-01T23:31:15.378725Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
63154
986fdf7e0d3c650747f9d4ff4cc5fc2eff4b19d6
fatal: git cat-file: could not get object info

 exited 1 in 426ms:
63154
986fdf7e0d3c650747f9d4ff4cc5fc2eff4b19d6
fatal: git cat-file: could not get object info

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 373ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 438 -and $i -le 456){ '"'{0,4}: {1}' -f "'$i, $_}; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 427ms:
 438:                       && shopIdMatches(shopId)
 439:                       && callerShopMatchesOrUnset(shopId)
 440:                       && request.resource.data.customerUid == request.auth.uid
 441:                       && request.resource.data.customerId == request.auth.uid
 442:                       && request.resource.data.state == 'draft'
 443:                       && (
 444:                         !('amountReceivedByShop' in request.resource.data)
 445:                         || request.resource.data.amountReceivedByShop == 0
 446:                       )
 447:                       && request.resource.data.keys().hasOnly([
 448:                            'projectId', 'shopId', 'customerUid', 'customerId',
 449:                            'state', 'totalAmount', 'amountReceivedByShop',
 450:                            'lineItems', 'lineItemsCount',
 451:                            'unreadCountForCustomer', 'unreadCountForShopkeeper',
 452:                            'occasion', 'customerDisplayName', 'customerPhone',
 453:                            'createdAt', 'updatedAt'
 454:                          ]);
 455: 
 456:         // Update: partitioned by identity + state machine + field restriction.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 434 -and $i -le 440){ '"'{0,4}: {1}' -f "'$i, $_}; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 391ms:
 434:         //      non-zero value at create is money-state pre-pollution and is
 435:         //      rejected; the Triple Zero invariant remains enforced at the
 436:         //      paid/closed state transitions in `allow update` below.
 437:         allow create: if isSignedIn()
 438:                       && shopIdMatches(shopId)
 439:                       && callerShopMatchesOrUnset(shopId)
 440:                       && request.resource.data.customerUid == request.auth.uid

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\services\\phone_upgrade_coordinator.dart | Select-Object -Skip 150 -First 180" in C:\Alok\Business Projects\Almira-Project
 succeeded in 418ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"markPhoneVerified|markForCleanup\" -n packages\\lib_core\\lib\\src\\repositories" in C:\Alok\Business Projects\Almira-Project
 succeeded in 352ms:
packages\lib_core\lib\src\repositories\customer_repo.dart:12://   - markPhoneVerified(uid, phoneE164) — upgrade stamp per PRD I6.2 AC #3
packages\lib_core\lib\src\repositories\customer_repo.dart:13://   - markForCleanup(uid) — orphan marker for PRD I6.2 AC #4 collision path
packages\lib_core\lib\src\repositories\customer_repo.dart:109:  Future<void> markPhoneVerified(String uid, String phoneE164) async {
packages\lib_core\lib\src\repositories\customer_repo.dart:119:    _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
packages\lib_core\lib\src\repositories\customer_repo.dart:130:  Future<void> markForCleanup(String uid) async {
packages\lib_core\lib\src\repositories\customer_repo.dart:138:    _log.info('markForCleanup uid=$uid');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\repositories\\customer_repo.dart | Select-Object -Skip 80 -First 70" in C:\Alok\Business Projects\Almira-Project
 succeeded in 392ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 357ms:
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
?? docs/reviews/.phase-5b-tdd-green.log
?? docs/reviews/.phase-5b-tdd-red.log
?? docs/reviews/codex-phase-5a-r1.md
?? docs/reviews/codex-phase-5a-r2.md
?? docs/reviews/codex-phase-5a-r3.md
?? docs/reviews/codex-phase-5b-r1.md
?? docs/reviews/codex-phase-5b-r2.md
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\reviews\\codex-phase-5b-r1.md -ErrorAction SilentlyContinue | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5d7-fbe4-7e73-9743-e2a6652886d8
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 375ms:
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
index 937ca06..6db7902 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -33,8 +33,17 @@ service cloud.firestore {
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
@@ -401,11 +410,40 @@ service cloud.firestore {
         // authenticated users from another shop are blocked.
         // shopIsWritable intentionally omitted to avoid an extra read that
         // can fail for anonymous users who lack the shopId claim.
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
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && callerShopMatchesOrUnset(shopId)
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
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index f3d88f8..bf579b0 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1170,6 +1170,139 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
       );
     });
+
+    // -------------------------------------------------------------------------
+    // Phase 5B â€” /projects create identity + money-state allowlist
+    //
+    // Adds three negative tests (customerId mismatch, amountReceivedByShop
+    // pre-pollution, settlement-field pre-set) and two green-path tests

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs\\reviews\\codex-phase-5b-r1.md -Pattern 'findings|P1|P2|overall|callerShop' -Context 0,3 | Select-Object -First 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 460ms:

> docs\reviews\codex-phase-5b-r1.md:53:+    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  docs\reviews\codex-phase-5b-r1.md:54:+    // anonymous users instead of erroring and forcing the rule into deny.
  docs\reviews\codex-phase-5b-r1.md:55:+    // No behavior change for authenticated callers (operator + phone-OTP).
> docs\reviews\codex-phase-5b-r1.md:56:     function callerShopId() {
  docs\reviews\codex-phase-5b-r1.md:57:-      return request.auth.token.shopId;
  docs\reviews\codex-phase-5b-r1.md:58:+      return request.auth.token.get('shopId', null);
  docs\reviews\codex-phase-5b-r1.md:59:     }
> docs\reviews\codex-phase-5b-r1.md:84:                       && callerShopMatchesOrUnset(shopId)
  docs\reviews\codex-phase-5b-r1.md:85:                       && request.resource.data.customerUid == request.auth.uid
  docs\reviews\codex-phase-5b-r1.md:86:-                      && request.resource.data.state == 'draft';
  docs\reviews\codex-phase-5b-r1.md:87:+                      && request.resource.data.customerId == request.auth.uid
> docs\reviews\codex-phase-5b-r1.md:132:+        db.doc('shops/shop_1/projects/p1').set({
> docs\reviews\codex-phase-5b-r1.md:133:+          projectId: 'p1',
  docs\reviews\codex-phase-5b-r1.md:134:+          shopId: 'shop_1',
  docs\reviews\codex-phase-5b-r1.md:135:+          customerUid: 'alice', // matches caller
  docs\reviews\codex-phase-5b-r1.md:136:+          customerId: 'mallory', // does NOT match caller — should be rejected
> docs\reviews\codex-phase-5b-r1.md:156:+        db.doc('shops/shop_1/projects/p2').set({
> docs\reviews\codex-phase-5b-r1.md:157:+          projectId: 'p2',
  docs\reviews\codex-phase-5b-r1.md:158:+          shopId: 'shop_1',
  docs\reviews\codex-phase-5b-r1.md:159:+          customerUid: 'alice',
  docs\reviews\codex-phase-5b-r1.md:160:+          customerId: 'alice',
> docs\reviews\codex-phase-5b-r1.md:183:+        db.doc('shops/shop_1/projects/p2b').set({
> docs\reviews\codex-phase-5b-r1.md:184:+          projectId: 'p2b',
  docs\reviews\codex-phase-5b-r1.md:185:+          shopId: 'shop_1',
  docs\reviews\codex-phase-5b-r1.md:186:+          customerUid: 'alice',
  docs\reviews\codex-phase-5b-r1.md:187:+          customerId: 'alice',
> docs\reviews\codex-phase-5b-r1.md:298:42	    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  docs\reviews\codex-phase-5b-r1.md:299:43	    // anonymous users instead of erroring and forcing the rule into deny.
  docs\reviews\codex-phase-5b-r1.md:300:44	    // No behavior change for authenticated callers (operator + phone-OTP).
> docs\reviews\codex-phase-5b-r1.md:301:45	    function callerShopId() {
  docs\reviews\codex-phase-5b-r1.md:302:46	      return request.auth.token.get('shopId', null);
  docs\reviews\codex-phase-5b-r1.md:303:47	    }
  docs\reviews\codex-phase-5b-r1.md:304:48	
> docs\reviews\codex-phase-5b-r1.md:312:56	    function callerShopMatchesOrUnset(shopId) {
> docs\reviews\codex-phase-5b-r1.md:313:57	      return callerShopId() == null || callerShopId() == shopId;
  docs\reviews\codex-phase-5b-r1.md:314:58	    }
  docs\reviews\codex-phase-5b-r1.md:315:59	
  docs\reviews\codex-phase-5b-r1.md:316:60	    function isShopMember(shopId) {
> docs\reviews\codex-phase-5b-r1.md:317:61	      return isSignedIn() && callerShopId() == shopId;
  docs\reviews\codex-phase-5b-r1.md:318:62	    }
  docs\reviews\codex-phase-5b-r1.md:319:63	
  docs\reviews\codex-phase-5b-r1.md:320:64	    function isShopOperator(shopId) {
> docs\reviews\codex-phase-5b-r1.md:665:409	        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
  docs\reviews\codex-phase-5b-r1.md:666:410	        // authenticated users from another shop are blocked.
  docs\reviews\codex-phase-5b-r1.md:667:411	        // shopIsWritable intentionally omitted to avoid an extra read that
  docs\reviews\codex-phase-5b-r1.md:668:412	        // can fail for anonymous users who lack the shopId claim.
> docs\reviews\codex-phase-5b-r1.md:687:431	                      && callerShopMatchesOrUnset(shopId)
  docs\reviews\codex-phase-5b-r1.md:688:432	                      && request.resource.data.customerUid == 
request.auth.uid
  docs\reviews\codex-phase-5b-r1.md:689:433	                      && request.resource.data.customerId == 
request.auth.uid
  docs\reviews\codex-phase-5b-r1.md:690:434	                      && request.resource.data.state == 'draft'
> docs\reviews\codex-phase-5b-r1.md:884:624	      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
  docs\reviews\codex-phase-5b-r1.md:885:625	      // 1:1 chat per project (threadId == projectId).
  docs\reviews\codex-phase-5b-r1.md:886:626	      // Metadata doc: participantUids, unread counts, last message 
preview.
  docs\reviews\codex-phase-5b-r1.md:887:627	      // 
---------------------------------------------------------------------
> docs\reviews\codex-phase-5b-r1.md:900:640	        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no 
claim).
  docs\reviews\codex-phase-5b-r1.md:901:641	        allow create: if isSignedIn()
  docs\reviews\codex-phase-5b-r1.md:902:642	                      && shopIdMatches(shopId)
  docs\reviews\codex-phase-5b-r1.md:903:643	                      && shopIsWritable(shopId)
> docs\reviews\codex-phase-5b-r1.md:905:645	                      && callerShopMatchesOrUnset(shopId);
  docs\reviews\codex-phase-5b-r1.md:906:646	
  docs\reviews\codex-phase-5b-r1.md:907:647	        // Update: participants may update metadata fields only.
  docs\reviews\codex-phase-5b-r1.md:908:648	        // shopId/customerUid/threadId are ownership fields â€” not in 
allowlist.
> docs\reviews\codex-phase-5b-r1.md:922:662	        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
  docs\reviews\codex-phase-5b-r1.md:923:663	        // Messages are immutable after create â€” only readByUids can 
update.
  docs\reviews\codex-phase-5b-r1.md:924:664	        // 
-----------------------------------------------------------------
  docs\reviews\codex-phase-5b-r1.md:925:665	
> docs\reviews\codex-phase-5b-r1.md:1023:763	      // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
  docs\reviews\codex-phase-5b-r1.md:1024:764	      // Optional (feature-flagged). Auto-created on first draft if 
enabled.
> docs\reviews\codex-phase-5b-r1.md:1025:765	      // Removable without affecting Project (PRD P2.1 design note).
  docs\reviews\codex-phase-5b-r1.md:1026:766	      // 
---------------------------------------------------------------------
  docs\reviews\codex-phase-5b-r1.md:1027:767	
  docs\reviews\codex-phase-5b-r1.md:1028:768	      match /decision_circles/{dcId} {
> docs\reviews\codex-phase-5b-r1.md:1042:782	                      && callerShopMatchesOrUnset(shopId);
  docs\reviews\codex-phase-5b-r1.md:1043:783	
  docs\reviews\codex-phase-5b-r1.md:1044:784	        // Update: post-OTP shop members only (isShopMember checks claim).
  docs\reviews\codex-phase-5b-r1.md:1045:785	        // shopId/creatorUid/dcId are ownership fields â€” not in 
allowlist.
> docs\reviews\codex-phase-5b-r1.md:1135:400	        // callerShopMatchesOrUnset: anonymous users (no claim) may 
create;
  docs\reviews\codex-phase-5b-r1.md:1136:401	        // authenticated users from another shop are blocked.
  docs\reviews\codex-phase-5b-r1.md:1137:402	        // shopIsWritable intentionally omitted to avoid an extra read 
that
  docs\reviews\codex-phase-5b-r1.md:1138:403	        // can fail for anonymous users who lack the shopId claim.
> docs\reviews\codex-phase-5b-r1.md:1141:406	                      && callerShopMatchesOrUnset(shopId)
  docs\reviews\codex-phase-5b-r1.md:1142:407	                      && request.resource.data.customerUid == 
request.auth.uid
  docs\reviews\codex-phase-5b-r1.md:1143:408	                      && request.resource.data.state == 'draft';
  docs\reviews\codex-phase-5b-r1.md:1144:409	
> docs\reviews\codex-phase-5b-r1.md:1217:400	        // callerShopMatchesOrUnset: anonymous users (no claim) may 
create;
  docs\reviews\codex-phase-5b-r1.md:1218:401	        // authenticated users from another shop are blocked.
  docs\reviews\codex-phase-5b-r1.md:1219:402	        // shopIsWritable intentionally omitted to avoid an extra read 
that
  docs\reviews\codex-phase-5b-r1.md:1220:403	        // can fail for anonymous users who lack the shopId claim.
> docs\reviews\codex-phase-5b-r1.md:1223:406	                      && callerShopMatchesOrUnset(shopId)
  docs\reviews\codex-phase-5b-r1.md:1224:407	                      && request.resource.data.customerUid == 
request.auth.uid
  docs\reviews\codex-phase-5b-r1.md:1225:408	                      && request.resource.data.state == 'draft';
  docs\reviews\codex-phase-5b-r1.md:1226:409	
> docs\reviews\codex-phase-5b-r1.md:2212:300	    // P2.1 AC #1: auto-create DecisionCircle when feature flag is 
enabled.
  docs\reviews\codex-phase-5b-r1.md:2213:301	    // decisionCircleEnabled is a Remote Config flag (default: true).
  docs\reviews\codex-phase-5b-r1.md:2214:302	    // Check via FirebaseRemoteConfig.instance.
  docs\reviews\codex-phase-5b-r1.md:2215:303	    final dcEnabled = FirebaseRemoteConfig.instance
> docs\reviews\codex-phase-5b-r1.md:2319:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
'git grep -n "callerShopMatchesOrUnset" -- firestore.rules docs tools apps packages functions' in C:\Alok\Business 
Projects\Almira-Project
  docs\reviews\codex-phase-5b-r1.md:2320: succeeded in 378ms:
> docs\reviews\codex-phase-5b-r1.md:2321:firestore.rules:42:    // here keeps `callerShopMatchesOrUnset(shopId)` 
evaluating cleanly for
> docs\reviews\codex-phase-5b-r1.md:2322:firestore.rules:56:    function callerShopMatchesOrUnset(shopId) {
> docs\reviews\codex-phase-5b-r1.md:2323:firestore.rules:409:        // callerShopMatchesOrUnset: anonymous users (no 
claim) may create;
> docs\reviews\codex-phase-5b-r1.md:2324:firestore.rules:431:                      && callerShopMatchesOrUnset(shopId)
> docs\reviews\codex-phase-5b-r1.md:2325:firestore.rules:640:        // callerShopMatchesOrUnset allows anonymous 
pre-OTP customers (no claim).
> docs\reviews\codex-phase-5b-r1.md:2326:firestore.rules:645:                      && callerShopMatchesOrUnset(shopId);
> docs\reviews\codex-phase-5b-r1.md:2327:firestore.rules:782:                      && callerShopMatchesOrUnset(shopId);
  docs\reviews\codex-phase-5b-r1.md:2328:
  docs\reviews\codex-phase-5b-r1.md:2329:exec
  docs\reviews\codex-phase-5b-r1.md:2330:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -First 220 | ForEach-Object -Begin 
{"'$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
> docs\reviews\codex-phase-5b-r1.md:2459:128	        .doc('thread-p1')
  docs\reviews\codex-phase-5b-r1.md:2460:129	        .set({
  docs\reviews\codex-phase-5b-r1.md:2461:130	          shopId,
> docs\reviews\codex-phase-5b-r1.md:2462:131	          threadId: 'thread-p1',
  docs\reviews\codex-phase-5b-r1.md:2463:132	          customerUid: `cust-${shopId}-uid`,
  docs\reviews\codex-phase-5b-r1.md:2464:133	          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
  docs\reviews\codex-phase-5b-r1.md:2465:134	          unreadCountForCustomer: 0,
> docs\reviews\codex-phase-5b-r1.md:2476:145	        .doc('dc-p1')
  docs\reviews\codex-phase-5b-r1.md:2477:146	        .set({
  docs\reviews\codex-phase-5b-r1.md:2478:147	          shopId,
> docs\reviews\codex-phase-5b-r1.md:2479:148	          dcId: 'dc-p1',
  docs\reviews\codex-phase-5b-r1.md:2480:149	          creatorUid: `cust-${shopId}-uid`,
  docs\reviews\codex-phase-5b-r1.md:2481:150	          personas: [],
  docs\reviews\codex-phase-5b-r1.md:2482:151	          createdAt: new Date(),
> docs\reviews\codex-phase-5b-r1.md:3568:1133	    test('shop_1 operator cannot create project under shop_0 (missing 
callerShopId check)', async () => {
  docs\reviews\codex-phase-5b-r1.md:3569:1134	      // shop_1 op has shopId:'shop_1' claim â€” they must not be able 
to write
  docs\reviews\codex-phase-5b-r1.md:3570:1135	      // into another shop's projects namespace even by setting shopId 
in data.
  docs\reviews\codex-phase-5b-r1.md:3571:1136	      const db = ctxAsShopOperator('shop_1').firestore();
> docs\reviews\codex-phase-5b-r1.md:3625:1190	        db.doc('shops/shop_1/projects/p1').set({
  docs\reviews\codex-phase-5b-r1.md:3626:
  docs\reviews\codex-phase-5b-r1.md:3627:codex
  docs\reviews\codex-phase-5b-r1.md:3628:The patch fixes anonymous missing-claim reads but broadens the missing-shopId 
path to every signed-in provider. That creates a cross-tenant write/pollution path for non-anonymous users without a 
shopId claim.
> docs\reviews\codex-phase-5b-r1.md:3632:- [P1] Restrict missing shopId claims to anonymous callers — C:\Alok\Business 
Projects\Almira-Project\firestore.rules:46-46
> docs\reviews\codex-phase-5b-r1.md:3633:  When a signed-in non-anonymous token lacks the `shopId` custom claim (for 
example before claims are issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as 
allowed. That lets such users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by 
setting the document `shopId` to the path; the unset-claim bypass should be limited to `sign_in_provider == 
'anonymous'` if it is only for pre-OTP customers.
  docs\reviews\codex-phase-5b-r1.md:3634:2026-05-01T23:25:55.176313Z ERROR codex_core::session: failed to record 
rollout items: thread 019de5d7-fc7c-7120-bae1-bda2f7053245 not found
  docs\reviews\codex-phase-5b-r1.md:3635:2026-05-01T23:25:55.233844Z ERROR codex_core::session: failed to record 
rollout items: thread 019de5d7-fbe4-7e73-9743-e2a6652886d8 not found
  docs\reviews\codex-phase-5b-r1.md:3636:The patch fixes anonymous missing-claim reads but broadens the missing-shopId 
path to every signed-in provider. That creates a cross-tenant write/pollution path for non-anonymous users without a 
shopId claim.
> docs\reviews\codex-phase-5b-r1.md:3640:- [P1] Restrict missing shopId claims to anonymous callers — C:\Alok\Business 
Projects\Almira-Project\firestore.rules:46-46
> docs\reviews\codex-phase-5b-r1.md:3641:  When a signed-in non-anonymous token lacks the `shopId` custom claim (for 
example before claims are issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as 
allowed. That lets such users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by 
setting the document `shopId` to the path; the unset-claim bypass should be limited to `sign_in_provider == 
'anonymous'` if it is only for pre-OTP customers.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\reviews\\codex-phase-5b-r2.md -ErrorAction SilentlyContinue | Select-Object -Last 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 430ms:
request.auth.uid
  docs\reviews\codex-phase-5b-r1.md:1225:408	                      && request.resource.data.state == 'draft';
  docs\reviews\codex-phase-5b-r1.md:1226:409	
> docs\reviews\codex-phase-5b-r1.md:2212:300	    // P2.1 AC #1: auto-create DecisionCircle when feature flag is 
enabled.
  docs\reviews\codex-phase-5b-r1.md:2213:301	    // decisionCircleEnabled is a Remote Config flag (default: true).
  docs\reviews\codex-phase-5b-r1.md:2214:302	    // Check via FirebaseRemoteConfig.instance.
  docs\reviews\codex-phase-5b-r1.md:2215:303	    final dcEnabled = FirebaseRemoteConfig.instance
> docs\reviews\codex-phase-5b-r1.md:2319:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
'git grep -n "callerShopMatchesOrUnset" -- firestore.rules docs tools apps packages functions' in C:\Alok\Business 
Projects\Almira-Project
  docs\reviews\codex-phase-5b-r1.md:2320: succeeded in 378ms:
> docs\reviews\codex-phase-5b-r1.md:2321:firestore.rules:42:    // here keeps `callerShopMatchesOrUnset(shopId)` 
evaluating cleanly for
> docs\reviews\codex-phase-5b-r1.md:2322:firestore.rules:56:    function callerShopMatchesOrUnset(shopId) {
> docs\reviews\codex-phase-5b-r1.md:2323:firestore.rules:409:        // callerShopMatchesOrUnset: anonymous users (no 
claim) may create;
> docs\reviews\codex-phase-5b-r1.md:2324:firestore.rules:431:                      && callerShopMatchesOrUnset(shopId)
> docs\reviews\codex-phase-5b-r1.md:2325:firestore.rules:640:        // callerShopMatchesOrUnset allows anonymous 
pre-OTP customers (no claim).
> docs\reviews\codex-phase-5b-r1.md:2326:firestore.rules:645:                      && callerShopMatchesOrUnset(shopId);
> docs\reviews\codex-phase-5b-r1.md:2327:firestore.rules:782:                      && callerShopMatchesOrUnset(shopId);
  docs\reviews\codex-phase-5b-r1.md:2328:
  docs\reviews\codex-phase-5b-r1.md:2329:exec
  docs\reviews\codex-phase-5b-r1.md:2330:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -First 220 | ForEach-Object -Begin 
{"'$i=1} -Process {"$i	$_"; $i++}' in C:\Alok\Business Projects\Almira-Project
> docs\reviews\codex-phase-5b-r1.md:2459:128	        .doc('thread-p1')
  docs\reviews\codex-phase-5b-r1.md:2460:129	        .set({
  docs\reviews\codex-phase-5b-r1.md:2461:130	          shopId,
> docs\reviews\codex-phase-5b-r1.md:2462:131	          threadId: 'thread-p1',
  docs\reviews\codex-phase-5b-r1.md:2463:132	          customerUid: `cust-${shopId}-uid`,
  docs\reviews\codex-phase-5b-r1.md:2464:133	          participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
  docs\reviews\codex-phase-5b-r1.md:2465:134	          unreadCountForCustomer: 0,
> docs\reviews\codex-phase-5b-r1.md:2476:145	        .doc('dc-p1')
  docs\reviews\codex-phase-5b-r1.md:2477:146	        .set({
  docs\reviews\codex-phase-5b-r1.md:2478:147	          shopId,
> docs\reviews\codex-phase-5b-r1.md:2479:148	          dcId: 'dc-p1',
  docs\reviews\codex-phase-5b-r1.md:2480:149	          creatorUid: `cust-${shopId}-uid`,
  docs\reviews\codex-phase-5b-r1.md:2481:150	          personas: [],
  docs\reviews\codex-phase-5b-r1.md:2482:151	          createdAt: new Date(),
> docs\reviews\codex-phase-5b-r1.md:3568:1133	    test('shop_1 operator cannot create project under shop_0 (missing 
callerShopId check)', async () => {
  docs\reviews\codex-phase-5b-r1.md:3569:1134	      // shop_1 op has shopId:'shop_1' claim Ã¢â‚¬â€ they must not be able 
to write
  docs\reviews\codex-phase-5b-r1.md:3570:1135	      // into another shop's projects namespace even by setting shopId 
in data.
  docs\reviews\codex-phase-5b-r1.md:3571:1136	      const db = ctxAsShopOperator('shop_1').firestore();
> docs\reviews\codex-phase-5b-r1.md:3625:1190	        db.doc('shops/shop_1/projects/p1').set({
  docs\reviews\codex-phase-5b-r1.md:3626:
  docs\reviews\codex-phase-5b-r1.md:3627:codex
  docs\reviews\codex-phase-5b-r1.md:3628:The patch fixes anonymous missing-claim reads but broadens the missing-shopId 
path to every signed-in provider. That creates a cross-tenant write/pollution path for non-anonymous users without a 
shopId claim.
> docs\reviews\codex-phase-5b-r1.md:3632:- [P1] Restrict missing shopId claims to anonymous callers â€” C:\Alok\Business 
Projects\Almira-Project\firestore.rules:46-46
> docs\reviews\codex-phase-5b-r1.md:3633:  When a signed-in non-anonymous token lacks the `shopId` custom claim (for 
example before claims are issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as 
allowed. That lets such users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by 
setting the document `shopId` to the path; the unset-claim bypass should be limited to `sign_in_provider == 
'anonymous'` if it is only for pre-OTP customers.
  docs\reviews\codex-phase-5b-r1.md:3634:2026-05-01T23:25:55.176313Z ERROR codex_core::session: failed to record 
rollout items: thread 019de5d7-fc7c-7120-bae1-bda2f7053245 not found
  docs\reviews\codex-phase-5b-r1.md:3635:2026-05-01T23:25:55.233844Z ERROR codex_core::session: failed to record 
rollout items: thread 019de5d7-fbe4-7e73-9743-e2a6652886d8 not found
  docs\reviews\codex-phase-5b-r1.md:3636:The patch fixes anonymous missing-claim reads but broadens the missing-shopId 
path to every signed-in provider. That creates a cross-tenant write/pollution path for non-anonymous users without a 
shopId claim.
> docs\reviews\codex-phase-5b-r1.md:3640:- [P1] Restrict missing shopId claims to anonymous callers â€” C:\Alok\Business 
Projects\Almira-Project\firestore.rules:46-46
> docs\reviews\codex-phase-5b-r1.md:3641:  When a signed-in non-anonymous token lacks the `shopId` custom claim (for 
example before claims are issued/refreshed), this now returns `null`, and `callerShopMatchesOrUnset()` treats that as 
allowed. That lets such users create `/projects`, `/chatThreads`, and `/decision_circles` in arbitrary shops by 
setting the document `shopId` to the path; the unset-claim bypass should be limited to `sign_in_provider == 
'anonymous'` if it is only for pre-OTP customers.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\reviews\\codex-phase-5b-r2.md -ErrorAction SilentlyContinue | Select-Object -Last 80" in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"shopLifecycle|deactivating|project create\" tools\\src\\cross_tenant_integrity.test.ts -n" in C:\Alok\Business Projects\Almira-Project
 succeeded in 376ms:
65:      // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
70:        shopLifecycle: 'active',
71:        shopLifecycleChangedAt: new Date(),
323:  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
330:      .update({ shopLifecycle: lifecycle });
537:    test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
538:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
558:    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
575:    test('shopLifecycle=deactivating rejects theme/current writes', async () => {
576:      await setShopLifecycle('shop_1', 'deactivating');
589:    test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
590:      await setShopLifecycle('shop_1', 'deactivating');
1184:    test('Phase 5B — project create rejects customerId mismatch', async () => {
1204:    test('Phase 5B — project create rejects amountReceivedByShop != 0', async () => {
1232:    test('Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)', async () => {
1259:    test('Phase 5B — project create rejects pre-set paidAt', async () => {
1311:    test('Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)', async () => {
1364:    test('chatThread create is frozen when shop is deactivating', async () => {
1365:      await setShopLifecycle('shop_1', 'deactivating');
1401:    test('chatThread update is frozen when shop is deactivating', async () => {
1402:      await setShopLifecycle('shop_1', 'deactivating');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Skip 520 -First 90" in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:
    test('unknown top-level collection is denied for any user', async () => {
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertFails(db.collection('martian_data').doc('any').get());
    });

    test('unauthenticated user cannot read any shop', async () => {
      const db = testEnv.unauthenticatedContext().firestore();
      await assertFails(db.collection('shops').doc('shop_1').get());
    });
  });

  // -------------------------------------------------------------------------
  // SAD v1.0.4 ADR-013 â€” Shop lifecycle write-freeze (R16 / DPDP Act)
  // -------------------------------------------------------------------------

  describe('shop lifecycle write-freeze (ADR-013)', () => {
    test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
      'shopLifecycle=%s rejects operator writes to udhaarLedger',
      async (lifecycle) => {
        await setShopLifecycle('shop_1', lifecycle);
        const db = ctxAsShopOperator('shop_1').firestore();

        await assertFails(
          db
            .collection('shops')
            .doc('shop_1')
            .collection('udhaarLedger')
            .add({
              shopId: 'shop_1',
              customerId: 'cust-1',
              recordedAmount: 5000,
              runningBalance: 5000,
            }),
        );
      },
    );

    test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
      // Sanity: with active state, same write succeeds (no false positive)
      const db = ctxAsShopOperator('shop_1').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('udhaarLedger')
          .add({
            shopId: 'shop_1',
            customerId: 'cust-1',
            recordedAmount: 5000,
            runningBalance: 5000,
          }),
      );
    });

    test('shopLifecycle=deactivating rejects theme/current writes', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsShopOperator('shop_1').firestore();

      await assertFails(
        db
          .collection('shops')
          .doc('shop_1')
          .collection('theme')
          .doc('current')
          .update({ primaryColor: '#FF0000' }),
      );
    });

    test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
      await setShopLifecycle('shop_1', 'deactivating');
      const db = ctxAsShopOperator('shop_1').firestore();

      await assertSucceeds(db.collection('shops').doc('shop_1').get());
    });
  });

  // -------------------------------------------------------------------------
  // PRD I6.12 AC #5(b) + #5(c) + #6 â€” partition-discipline rule enforcement
  // -------------------------------------------------------------------------
  //
  // These tests verify that the Firestore security rule layer (not just the
  // Dart type system) rejects cross-partition writes. This is critical
  // because a malicious customer_app build could bypass the Dart sealed-union
  // partition and write raw Maps directly to Firestore â€” the rule layer is
  // the last line of defense.
  //
  // Added in Sprint 2.3 cleanup per code review finding Agent B ðŸŸ¡ #4.
  // Note: the v1 firestore.rules does NOT yet have Project/ChatThread/
  // UdhaarLedger sub-collection rules because those stories land in Sprint
  // 4+ (C3.1, P2.4, P2.5). These tests use the existing `udhaarLedger`

codex
The patch hardens project creation fields, but it also enables anonymous project creation while leaving that path outside the shop lifecycle freeze. This permits writes into missing or deactivated shop namespaces.

Review comment:

- [P1] Gate project creates on shop lifecycle — C:\Alok\Business Projects\Almira-Project\firestore.rules:437-441
  With the new null-safe `callerShopId()`, this create branch now succeeds for anonymous users without a `shopId` claim, but it still does not check `shopIsWritable(shopId)`. When the target shop document is missing or has `shopLifecycle != 'active'`, an anonymous caller can still create `/shops/{shopId}/projects/*`, bypassing the documented write-freeze; the internal `get()` used by `shopIsWritable` does not require the caller to have a shopId claim.
2026-05-01T23:33:59.258868Z ERROR codex_core::session: failed to record rollout items: thread 019de5df-c1d4-7eb0-a058-95a8ba1dbe66 not found
2026-05-01T23:33:59.325586Z ERROR codex_core::session: failed to record rollout items: thread 019de5df-c135-7400-a56a-44bcb572e54d not found
The patch hardens project creation fields, but it also enables anonymous project creation while leaving that path outside the shop lifecycle freeze. This permits writes into missing or deactivated shop namespaces.

Review comment:

- [P1] Gate project creates on shop lifecycle — C:\Alok\Business Projects\Almira-Project\firestore.rules:437-441
  With the new null-safe `callerShopId()`, this create branch now succeeds for anonymous users without a `shopId` claim, but it still does not check `shopIsWritable(shopId)`. When the target shop document is missing or has `shopLifecycle != 'active'`, an anonymous caller can still create `/shops/{shopId}/projects/*`, bypassing the documented write-freeze; the internal `get()` used by `shopIsWritable` does not require the caller to have a shopId claim.
