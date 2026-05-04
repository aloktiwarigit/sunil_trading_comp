OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de5fb-c2e5-7e02-aeaf-5a987d3c4c6a
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090 --stat; git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
 .remember/remember.md                    |  14 ++
 firestore.rules                          |  91 +++++++++-
 snap_now2.png                            | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts | 280 +++++++++++++++++++++++++++++++
 4 files changed, 377 insertions(+), 8 deletions(-)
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
index 937ca06..9805d49 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -33,19 +33,47 @@ service cloud.firestore {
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
+    // caller is a customer (anonymous OR phone-verified) without a shopId
+    // claim. Customers are the documented missing-claim path: only operators
+    // (bhaiya/beta/munshi) receive a shopId custom claim — issued by
+    // provisionNewShop / signupNewOperator. Customers — both anonymous
+    // pre-OTP (PRD P2.1) and returning phone-verified — never get a claim;
+    // they identify themselves via `customerUid == auth.uid` on the document
+    // itself, enforced by the per-collection rules above this layer.
+    //
+    // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
+    // gate the null-claim branch on isAnonymous(), closing the cross-tenant
+    // pollution path for non-anonymous-non-customer signed-in users.
+    //
+    // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
+    // without a claim. A returning customer who completed phone-OTP has
+    // sign_in_provider='phone' but still no shopId claim (no auth-flow
+    // code path issues one for customer UIDs); without this branch they
+    // were blocked from creating new drafts, chat threads, and decision
+    // circles. Google-signed callers without a shopId claim remain
+    // rejected — operators must have their claim provisioned before they
+    // reach a write rule.
     function callerShopMatchesOrUnset(shopId) {
-      return callerShopId() == null || callerShopId() == shopId;
+      return callerShopId() == shopId
+          || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
     }
 
     function isShopMember(shopId) {
@@ -399,13 +427,48 @@ service cloud.firestore {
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
@@ -495,7 +558,19 @@ service cloud.firestore {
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
index f3d88f8..281ffe5 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -1170,6 +1170,286 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
+    test('Phase 5B r2/r4 (Codex r1 #1, narrowed by r4) — Google-signed user without shopId claim cannot create project (operator pre-claim window)', async () => {
+      // Regression test for the null-claim bypass. The original r1 form
+      // `callerShopId() == null` allowed any missing-claim caller through;
+      // r2 narrowed to isAnonymous() only; r4 widened to also include
+      // isPhoneVerified() (returning customer flow — see the Phase 5B r5
+      // test below). What MUST remain rejected after r4 is the
+      // Google-signed caller without a shopId claim — that's the
+      // operator pre-claim window, where setCustomUserClaims has not yet
+      // been issued or the token has not refreshed. Letting this caller
+      // through would re-open the cross-tenant pollution path on
+      // /projects, /chatThreads, /decision_circles.
+      const ctx = testEnv.authenticatedContext('google-no-claim', {
+        firebase: { sign_in_provider: 'google.com' },
+        // Intentionally NO shopId claim — simulates a Google-signed
+        // operator before provisionNewShop / signupNewOperator finishes
+        // issuing their claim, or a random Google user trying to write.
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/p-noclaim').set({
+          projectId: 'p-noclaim',
+          shopId: 'shop_1',
+          customerUid: 'google-no-claim',
+          customerId: 'google-no-claim',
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
+    test('Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT shopId claim can create draft (returning customer flow)', async () => {
+      // Regression test for the r4 customerShopMatchesOrUnset widening.
+      // Customer UIDs (anonymous or phone-verified) never receive a shopId
+      // custom claim — only operators do (provisionNewShop / signupNewOperator).
+      // The Phase 5B r2 form gated null-claim solely on isAnonymous(),
+      // breaking the returning-customer flow: post-OTP the sign_in_provider
+      // changes from 'anonymous' to 'phone' but the shopId claim never
+      // arrives, so create operations would 401. r4 widens the gate to
+      // (isAnonymous() OR isPhoneVerified()) without a claim.
+      const ctx = testEnv.authenticatedContext('returning-customer', {
+        firebase: { sign_in_provider: 'phone' },
+        // Intentionally NO shopId claim — auth flow does not issue one
+        // for customer UIDs. This is the production state for any
+        // customer who signed in via OTP after browsing anonymously.
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/p-returning').set({
+          projectId: 'p-returning',
+          shopId: 'shop_1',
+          customerUid: 'returning-customer',
+          customerId: 'returning-customer',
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules -Raw' in C:\Alok\Business Projects\Almira-Project
 succeeded in 381ms:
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
    // caller is a customer (anonymous OR phone-verified) without a shopId
    // claim. Customers are the documented missing-claim path: only operators
    // (bhaiya/beta/munshi) receive a shopId custom claim â€” issued by
    // provisionNewShop / signupNewOperator. Customers â€” both anonymous
    // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
    // they identify themselves via `customerUid == auth.uid` on the document
    // itself, enforced by the per-collection rules above this layer.
    //
    // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
    // gate the null-claim branch on isAnonymous(), closing the cross-tenant
    // pollution path for non-anonymous-non-customer signed-in users.
    //
    // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
    // without a claim. A returning customer who completed phone-OTP has
    // sign_in_provider='phone' but still no shopId claim (no auth-flow
    // code path issues one for customer UIDs); without this branch they
    // were blocked from creating new drafts, chat threads, and decision
    // circles. Google-signed callers without a shopId claim remain
    // rejected â€” operators must have their claim provisioned before they
    // reach a write rule.
    function callerShopMatchesOrUnset(shopId) {
      return callerShopId() == shopId
          || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 1 -and $i -le 90){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 350 -and $i -le 590){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 476ms:
 350:                       && (!('reminderCountLifetime' in request.resource.data)
 351:                           || request.resource.data.reminderCountLifetime <= 3)
 352:                       && (!('reminderCadenceDays' in request.resource.data)
 353:                           || (request.resource.data.reminderCadenceDays >= 7
 354:                               && request.resource.data.reminderCadenceDays <= 30));
 355:         allow delete: if false;
 356:       }
 357: 
 358:       // ---------------------------------------------------------------------
 359:       // v1.0.4 patch â€” feedback sub-collection (SAD Â§6 + S4.17 NPS + burnout)
 360:       // ---------------------------------------------------------------------
 361:       // Customers create their own customer_nps / customer_csat documents.
 362:       // Operators create their own shopkeeper_burnout_self_report /
 363:       // shopkeeper_usage_sample documents. All feedback is immutable after
 364:       // create â€” no update, no delete. Reads: operators see everything in
 365:       // their shop; customers see only their own submissions.
 366: 
 367:       match /feedback/{feedbackId} {
 368:         allow read: if isSignedIn()
 369:                     && (isShopOperator(shopId)
 370:                         || (resource.data.authorUid == request.auth.uid
 371:                             && resource.data.authorRole == 'customer'));
 372:         // Uses shopIdMatches() helper for consistency with udhaarLedger
 373:         // rule. Sprint 2.3 cleanup per code review finding Agent A ðŸŸ¡ #1.
 374:         allow create: if isSignedIn()
 375:                       && shopIdMatches(shopId)
 376:                       && request.resource.data.authorUid == request.auth.uid
 377:                       && shopIsWritable(shopId)
 378:                       && (
 379:                            (request.resource.data.type in ['customer_nps', 'customer_csat']
 380:                             && isCustomerOf(shopId))
 381:                            ||
 382:                            (request.resource.data.type in ['shopkeeper_burnout_self_report', 'shopkeeper_usage_sample']
 383:                             && isOperatorOf(shopId))
 384:                          );
 385:         allow update, delete: if false;
 386:       }
 387: 
 388:       // =====================================================================
 389:       // Sprint A â€” 5 missing collection rules (per deep architecture review)
 390:       // Without these, all Project, Chat, Customer, Memory, and Decision
 391:       // Circle writes fall through to the catch-all deny and fail with
 392:       // permission-denied at runtime.
 393:       // =====================================================================
 394: 
 395:       // ---------------------------------------------------------------------
 396:       // State-machine helper for Project transitions (SAD Â§9 + PRD C3.x)
 397:       // ---------------------------------------------------------------------
 398: 
 399:       function isValidProjectStateTransition(fromState, toState) {
 400:         return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
 401:             || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
 402:             || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled', 'draft'])
 403:             || (fromState == 'paid' && toState in ['delivering', 'closed'])
 404:             || (fromState == 'delivering' && toState in ['closed'])
 405:             || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
 406:       }
 407: 
 408:       // ---------------------------------------------------------------------
 409:       // /shops/{shopId}/projects/{projectId} â€” per PRD C3.1â€“C3.12, SAD Â§9
 410:       // Core commerce collection: project lifecycle from draft to closed.
 411:       // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
 412:       // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
 413:       // classes + CI import audit. At the rule layer we enforce:
 414:       //   1. Identity: who is writing (customer vs operator)
 415:       //   2. State machine: which transitions are valid for each role
 416:       //   3. shopId scoping + lifecycle freeze
 417:       // ---------------------------------------------------------------------
 418: 
 419:       match /projects/{projectId} {
 420:         // Read: customer sees only own projects; operator sees all.
 421:         // BE002 fix: restrict customer reads to their own projects to
 422:         // prevent PII leakage (phone, VPA, name) of other customers.
 423:         allow read: if isSignedIn()
 424:                     && (resource.data.customerUid == request.auth.uid
 425:                         || isShopOperator(shopId));
 426: 
 427:         // Create: customer creates draft. Anonymous or phone-verified.
 428:         // callerShopMatchesOrUnset: anonymous users (no claim) may create;
 429:         // authenticated users from another shop are blocked.
 430:         //
 431:         // Phase 5B hardening (PR #4):
 432:         //   1. customerId == auth.uid   â€” closes the customerUid/customerId
 433:         //      mismatch attack via REST API where one identity field bypassed
 434:         //      the partition check while the other tagged the doc to a victim.
 435:         //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
 436:         //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
 437:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
 438:         //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
 439:         //      upiTransactionId cannot be pre-set at create â€” they belong to
 440:         //      operator-update or system-patch flows.
 441:         //   3. amountReceivedByShop IS allowed at create but constrained to
 442:         //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
 443:         //      non-zero value at create is money-state pre-pollution and is
 444:         //      rejected; the Triple Zero invariant remains enforced at the
 445:         //      paid/closed state transitions in `allow update` below.
 446:         //   4. shopIsWritable(shopId) â€” Phase 5B r3 (Codex r2 #1).
 447:         //      Honours the ADR-013 lifecycle freeze for anonymous callers
 448:         //      too. Previously omitted on the (incorrect) premise that
 449:         //      shopIsWritable's internal get() required the caller's
 450:         //      shopId claim â€” it does not. Without this gate, an anonymous
 451:         //      caller could create projects in a missing or deactivated
 452:         //      shop, bypassing the documented write-freeze.
 453:         allow create: if isSignedIn()
 454:                       && shopIdMatches(shopId)
 455:                       && callerShopMatchesOrUnset(shopId)
 456:                       && shopIsWritable(shopId)
 457:                       && request.resource.data.customerUid == request.auth.uid
 458:                       && request.resource.data.customerId == request.auth.uid
 459:                       && request.resource.data.state == 'draft'
 460:                       && (
 461:                         !('amountReceivedByShop' in request.resource.data)
 462:                         || request.resource.data.amountReceivedByShop == 0
 463:                       )
 464:                       && request.resource.data.keys().hasOnly([
 465:                            'projectId', 'shopId', 'customerUid', 'customerId',
 466:                            'state', 'totalAmount', 'amountReceivedByShop',
 467:                            'lineItems', 'lineItemsCount',
 468:                            'unreadCountForCustomer', 'unreadCountForShopkeeper',
 469:                            'occasion', 'customerDisplayName', 'customerPhone',
 470:                            'createdAt', 'updatedAt'
 471:                          ]);
 472: 
 473:         // Update: partitioned by identity + state machine + field restriction.
 474:         // SEC004 fix: customer updates are now field-restricted via
 475:         // affectedKeys().hasOnly() to prevent REST API bypass of Dart
 476:         // typed-patch classes. Without this, a malicious client could set
 477:         // totalAmount: 0 via the Firebase REST API.
 478:         //
 479:         // Â§15.1.B Triple Zero invariant â€” the close-state predicate.
 480:         // Whenever a project transitions into (or remains in) `closed`,
 481:         // amountReceivedByShop MUST equal totalAmount. The Dart typed
 482:         // patches enforce this client-side; this rule blocks REST clients
 483:         // that bypass them. Earlier states (draft, negotiating) are
 484:         // allowed to have the values diverge transiently.
 485:         // Â§15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
 486:         // Whenever a project transitions into (or remains in) `paid` or
 487:         // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
 488:         // typed patches enforce this client-side; this rule blocks REST
 489:         // clients that bypass them. Earlier states (draft, negotiating,
 490:         // committed, awaiting_verification) are allowed to have the values
 491:         // diverge transiently.
 492:         allow update: if isSignedIn()
 493:                       && shopIsWritable(shopId)
 494:                       && (
 495:                         !(request.resource.data.state in ['paid', 'closed'])
 496:                         || request.resource.data.amountReceivedByShop
 497:                              == request.resource.data.totalAmount
 498:                       )
 499:                       && (
 500:                         // --- Customer updates ---
 501:                         // Customer can update ONLY customer-partition fields.
 502:                         // Field allowlist enforces the partition discipline at
 503:                         // the security-rule layer, not just the Dart layer.
 504:                         (resource.data.customerUid == request.auth.uid
 505:                          && (
 506:                            // Customer same-state writes â€” three sub-branches.
 507:                            (request.resource.data.state == resource.data.state
 508:                             && (
 509:                               // (a) General metadata: allowed in any state.
 510:                               //     customerVpa is NOT here â€” it travels with
 511:                               //     the awaiting_verification UPI claim only.
 512:                               request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 513:                                 'occasion', 'unreadCountForCustomer',
 514:                                 'updatedAt', 'customerDisplayName',
 515:                                 'customerPhone'
 516:                               ])
 517:                               ||
 518:                               // (b) Draft-only commerce fields: lineItems + totalAmount.
 519:                               (resource.data.state == 'draft'
 520:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 521:                                     'lineItems', 'totalAmount', 'updatedAt'
 522:                                   ]))
 523:                               ||
 524:                               // (c) Phase 3 COD same-state branch: customer
 525:                               //     self-tags COD on a committed project.
 526:                               //     Stays in committed; only paymentMethod
 527:                               //     flips, and only to 'cod'. Mirrors the
 528:                               //     Dart applyCustomerCodPatch surface.
 529:                               (resource.data.state == 'committed'
 530:                                && request.resource.data.paymentMethod == 'cod'
 531:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 532:                                     'paymentMethod', 'updatedAt'
 533:                                   ]))
 534:                             ))
 535:                            ||
 536:                            // State transitions: each target gets its own branch
 537:                            // with a narrow hasOnly allowlist mirroring the
 538:                            // corresponding Dart typed patch. Phase 3: customer
 539:                            // can NEVER write paid, delivering, or closed.
 540: 
 541:                            // (1) Price acceptance â€” draft|negotiating â†’
 542:                            //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
 543:                            //     which writes state='negotiating' from EITHER
 544:                            //     draft OR negotiating (subsequent re-propose).
 545:                            //     Uses an explicit source-state check rather
 546:                            //     than the global state-machine helper, because
 547:                            //     the helper intentionally does not include
 548:                            //     negotiating â†’ negotiating.
 549:                            (request.resource.data.state == 'negotiating'
 550:                             && resource.data.state in ['draft', 'negotiating']
 551:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 552:                                  'state', 'lineItems', 'totalAmount', 'updatedAt'
 553:                                ]))
 554:                            ||
 555:                            // (2) Commit â€” draft|negotiating â†’ committed.
 556:                            //     Mirrors applyCustomerCommitPatch (computes
 557:                            //     totalAmount from server-side line items).
 558:                            //     Excludes lineItems (server-authoritative),
 559:                            //     paymentMethod, customerVpa,
 560:                            //     amountReceivedByShop, paidAt.
 561:                            //
 562:                            //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
 563:                            //     is the OTP-at-commit gate (Five Truths #2 â€”
 564:                            //     "Anon â†’ Phone OTP at commit â†’ silent
 565:                            //     forever"). Without it, an anonymous caller
 566:                            //     who created a draft via the Phase 5B path
 567:                            //     could immediately commit it via REST,
 568:                            //     bypassing the OTP requirement that the Dart
 569:                            //     applyCustomerCommitPatch enforces
 570:                            //     client-side. The check is defensive against
 571:                            //     REST clients that bypass Dart.
 572:                            (request.resource.data.state == 'committed'
 573:                             && isPhoneVerified()
 574:                             && isValidProjectStateTransition(
 575:                                  resource.data.state,
 576:                                  request.resource.data.state
 577:                                )
 578:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 579:                                  'state', 'totalAmount',
 580:                                  'customerPhone', 'committedAt',
 581:                                  'customerDisplayName', 'updatedAt'
 582:                                ]))
 583:                            ||
 584:                            // (3) UPI / bank-transfer claim â€” committed â†’
 585:                            //     awaiting_verification. Mirrors
 586:                            //     applyCustomerPaymentPatch (UPI) +
 587:                            //     applyCustomerBankTransferPatch.
 588:                            //     paymentMethod must be in {upi,bank_transfer};
 589:                            //     cod has its own same-state branch above.
 590:                            (request.resource.data.state == 'awaiting_verification'

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 590 -and $i -le 760){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 399ms:
 590:                            (request.resource.data.state == 'awaiting_verification'
 591:                             && isValidProjectStateTransition(
 592:                                  resource.data.state,
 593:                                  request.resource.data.state
 594:                                )
 595:                             && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
 596:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 597:                                  'state', 'paymentMethod', 'customerVpa', 'updatedAt'
 598:                                ]))
 599:                            ||
 600:                            // (4) Cancel â€” anything reachable â†’ cancelled.
 601:                            //     Mirrors applyCustomerCancelPatch.
 602:                            //     Dart writes only {state: 'cancelled'} + repo
 603:                            //     adds updatedAt. No audit fields today.
 604:                            (request.resource.data.state == 'cancelled'
 605:                             && isValidProjectStateTransition(
 606:                                  resource.data.state,
 607:                                  request.resource.data.state
 608:                                )
 609:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 610:                                  'state', 'updatedAt'
 611:                                ]))
 612:                          ))
 613:                         ||
 614:                         // --- Operator updates ---
 615:                         // Allowed fields: ProjectOperatorPatch + revert fields +
 616:                         // transitional last-message-preview fields (Phase 3 CF target).
 617:                         // Identity fields (projectId, customerId, shopId, customerUid) frozen.
 618:                         //
 619:                         // lastMessagePreview / lastMessageAt: written client-side by
 620:                         // shopkeeper_chat_screen.dart after voice-note send until Phase 3
 621:                         // routes this to a Cloud Function.
 622:                         //
 623:                         // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
 624:                         // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
 625:                         (isShopOperator(shopId)
 626:                          && request.resource.data.shopId == resource.data.shopId
 627:                          && request.resource.data.customerUid == resource.data.customerUid
 628:                          && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
 629:                          && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
 630:                          && (
 631:                            request.resource.data.state == resource.data.state
 632:                            || isValidProjectStateTransition(
 633:                                 resource.data.state,
 634:                                 request.resource.data.state
 635:                               )
 636:                          )
 637:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 638:                               // ProjectOperatorPatch fields
 639:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
 640:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
 641:                               'customerDisplayName', 'customerPhone', 'customerVpa',
 642:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
 643:                               'unreadCountForShopkeeper',
 644:                               // ProjectOperatorRevertPatch audit fields
 645:                               'revertedByUid', 'revertReason',
 646:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
 647:                               'updatedAt',
 648:                               // Phase 3 migration targets: voice-note preview written client-side
 649:                               'lastMessagePreview', 'lastMessageAt'
 650:                             ]))
 651:                       );
 652: 
 653:         // Customers can delete their own DRAFT projects (removing last item).
 654:         // Non-draft projects are never deleted (audit trail requirement).
 655:         allow delete: if isSignedIn()
 656:                       && resource.data.customerUid == request.auth.uid
 657:                       && resource.data.state == 'draft';
 658:       }
 659: 
 660:       // ---------------------------------------------------------------------
 661:       // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
 662:       // 1:1 chat per project (threadId == projectId).
 663:       // Metadata doc: participantUids, unread counts, last message preview.
 664:       // ---------------------------------------------------------------------
 665: 
 666:       match /chatThreads/{threadId} {
 667:         // Read: customer reads their own thread via customerUid match (works for
 668:         // anonymous users who have no shopId claim); operators read all threads
 669:         // in their shop via isShopOperator (which checks the shopId token claim).
 670:         // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
 671:         // able to read shop A's threads before this fix.
 672:         allow read: if isSignedIn()
 673:                     && (resource.data.customerUid == request.auth.uid
 674:                         || isShopOperator(shopId));
 675: 
 676:         // Create: thread owner must be the caller; cross-shop callers blocked.
 677:         // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
 678:         allow create: if isSignedIn()
 679:                       && shopIdMatches(shopId)
 680:                       && shopIsWritable(shopId)
 681:                       && request.resource.data.customerUid == request.auth.uid
 682:                       && callerShopMatchesOrUnset(shopId);
 683: 
 684:         // Update: participants may update metadata fields only.
 685:         // shopId/customerUid/threadId are ownership fields â€” not in allowlist.
 686:         allow update: if isSignedIn()
 687:                       && shopIsWritable(shopId)
 688:                       && (resource.data.customerUid == request.auth.uid
 689:                           || isShopOperator(shopId))
 690:                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 691:                            'unreadCountForCustomer', 'unreadCountForOperator',
 692:                            'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 693:                          ]);
 694: 
 695:         allow delete: if false;
 696: 
 697:         // -----------------------------------------------------------------
 698:         // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
 699:         // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
 700:         // Messages are immutable after create â€” only readByUids can update.
 701:         // -----------------------------------------------------------------
 702: 
 703:         match /messages/{messageId} {
 704:           // Read: look up the parent thread's customerUid to allow the thread
 705:           // owner (including anonymous users who have no shopId claim) and
 706:           // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
 707:           allow read: if isSignedIn()
 708:                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 709:                           || isShopOperator(shopId));
 710: 
 711:           // Create: only the thread's customerUid or a shop operator may post.
 712:           // authorUid must match the caller. shopIsWritable prevents writes
 713:           // into deactivated shops. The get() on the parent thread verifies
 714:           // membership without a separate collection lookup.
 715:           allow create: if isSignedIn()
 716:                         && shopIsWritable(shopId)
 717:                         && request.resource.data.authorUid == request.auth.uid
 718:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 719:                             || isShopOperator(shopId));
 720: 
 721:           // Update: ONLY readByUids (read-tracking). Caller must be the thread
 722:           // owner or a shop operator â€” same membership check as create.
 723:           allow update: if isSignedIn()
 724:                         && shopIsWritable(shopId)
 725:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 726:                             || isShopOperator(shopId))
 727:                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
 728: 
 729:           // Messages are immutable â€” never delete.
 730:           allow delete: if false;
 731:         }
 732:       }
 733: 
 734:       // ---------------------------------------------------------------------
 735:       // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
 736:       // Customer profile doc created during anonymous auth, upgraded on
 737:       // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
 738:       // ---------------------------------------------------------------------
 739: 
 740:       match /customers/{customerId} {
 741:         // Read: self (customer reads own doc) OR operator (for customer info
 742:         // display in project detail, memory, etc.).
 743:         allow read: if isSignedIn()
 744:                     && (request.auth.uid == customerId
 745:                         || isShopOperator(shopId));
 746: 
 747:         // Create: customer creates own doc during onboarding.
 748:         // CustomerRepo.createAnonymous() is idempotent via transaction.
 749:         allow create: if isSignedIn()
 750:                       && shopIdMatches(shopId)
 751:                       && request.resource.data.customerId == request.auth.uid
 752:                       && shopIsWritable(shopId);
 753: 
 754:         // Update: partitioned into customer-self and operator branches.
 755:         // shopId and customerId are ownership fields â€” immutable after create.
 756:         // isPhoneVerified and previousProjectIds are CF-only fields: they must
 757:         // never be set by clients (Admin SDK from Cloud Functions is the only
 758:         // authorised writer for those fields).
 759:         allow update: if isSignedIn()
 760:                       && shopIsWritable(shopId)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Where-Object { $_.Name -match '"'project.*repo|project_repo|ProjectRepo|project_repo.dart' } | Select-Object -ExpandProperty FullName" in C:\Alok\Business Projects\Almira-Project
 succeeded in 4418ms:
C:\Alok\Business Projects\Almira-Project\.claude\skills\bmad-document-project\templates\project-scan-report-schema.json
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages'"\\lib_core\\lib\\src\\repositories\\project_repo.dart | ForEach-Object { if("'$i -ge 1 -and $i -le 220){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 407ms:
   1: // =============================================================================
   2: // ProjectRepo â€” the ONLY way to write to the /shops/{shopId}/projects/* path.
   3: //
   4: // Per PRD I6.12 AC #2 and Standing Rule 11: this repository exposes
   5: // partition-scoped typed write methods â€” there is no generic
   6: // `updateProject(Map<String, dynamic>)` method. Static analysis enforces
   7: // that nowhere in the codebase does a Firestore `.update({...})` call target
   8: // the `projects` path.
   9: //
  10: // Typed partition-write methods:
  11: //   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   â€” customer_app
  12: //   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   â€” shopkeeper_app
  13: //   3. applySystemPatch(projectId, ProjectSystemPatch)       â€” Cloud Functions
  14: //
  15: // Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):
  16: //   4. applyCustomerCancelPatch(projectId, ProjectCustomerCancelPatch)
  17: //      â€” the one customer cross-partition mutation: draft â†’ cancelled.
  18: //      Gated by a security rule on `resource.data.state == 'draft'`.
  19: //      Wrapped in a Firestore transaction that re-verifies server-side.
  20: //
  21: // **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly
  22: // three write methods". The spirit of the rule is "no generic Map-based
  23: // update method that defeats partition enforcement" â€” and that spirit is
  24: // fully preserved here (every method takes a typed patch, no Maps). The
  25: // 4th method covers the explicit PRD edge case #1 and is itself typed.
  26: // The count discrepancy is acknowledged as a Sprint 2.1 code-review
  27: // clarification â€” see queued PRD patch note to bump AC #2 wording from
  28: // "exactly three" to "exactly three partition writes + one typed
  29: // cross-partition cancel for edge case #1".
  30: //
  31: // Partition enforcement:
  32: //   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch
  33: //   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
  34: //   Cloud Functions import only ProjectSystemPatch
  35: //
  36: // Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI.
  37: // =============================================================================
  38: 
  39: import 'package:cloud_firestore/cloud_firestore.dart';
  40: import 'package:logging/logging.dart';
  41: 
  42: import '../models/line_item.dart';
  43: import '../models/project.dart';
  44: import '../models/project_patch.dart';
  45: import '../services/read_budget_meter.dart';
  46: import '../shop_id_provider.dart';
  47: 
  48: /// Exceptions thrown when a patch violates a runtime invariant that the type
  49: /// system couldn't catch (e.g. transaction failure, cross-partition attempt
  50: /// from a reflection-based code path, forbidden state transition).
  51: class ProjectRepoException implements Exception {
  52:   const ProjectRepoException(this.code, this.message);
  53:   final String code;
  54:   final String message;
  55:   @override
  56:   String toString() => 'ProjectRepoException($code): $message';
  57: }
  58: 
  59: /// The Project repository.
  60: ///
  61: /// Construct with a [FirebaseFirestore] + [ShopIdProvider] pair. The
  62: /// `shopId` is resolved from the provider at every write so there is no
  63: /// risk of a repository instance leaking between tenants in the test suite.
  64: class ProjectRepo {
  65:   ProjectRepo({
  66:     required FirebaseFirestore firestore,
  67:     required ShopIdProvider shopIdProvider,
  68:     ReadBudgetMeter? meter,
  69:   })  : _firestore = firestore,
  70:         _shopIdProvider = shopIdProvider,
  71:         _meter = meter;
  72: 
  73:   final FirebaseFirestore _firestore;
  74:   final ShopIdProvider _shopIdProvider;
  75:   final ReadBudgetMeter? _meter;
  76:   static final Logger _log = Logger('ProjectRepo');
  77: 
  78:   CollectionReference<Map<String, dynamic>> _projectsCollection() => _firestore
  79:       .collection('shops')
  80:       .doc(_shopIdProvider.shopId)
  81:       .collection('projects');
  82: 
  83:   /// Read a single Project document.
  84:   Future<Project?> getById(String projectId) async {
  85:     _meter?.trackRead();
  86:     final snap = await _projectsCollection().doc(projectId).get();
  87:     if (!snap.exists) return null;
  88:     return Project.fromJson(<String, dynamic>{
  89:       ...snap.data()!,
  90:       'projectId': projectId,
  91:     });
  92:   }
  93: 
  94:   /// Stream a Project document for reactive reads.
  95:   Stream<Project?> watchById(String projectId) =>
  96:       _projectsCollection().doc(projectId).snapshots().map((snap) {
  97:         if (!snap.exists) return null;
  98:         return Project.fromJson(<String, dynamic>{
  99:           ...snap.data()!,
 100:           'projectId': projectId,
 101:         });
 102:       });
 103: 
 104:   // ---------------------------------------------------------------------------
 105:   // The three â€” and only three â€” write methods.
 106:   // ---------------------------------------------------------------------------
 107: 
 108:   /// Customer-owned field writes. Called only from `customer_app`.
 109:   Future<void> applyCustomerPatch(
 110:     String projectId,
 111:     ProjectCustomerPatch patch,
 112:   ) async {
 113:     final map = patch.toFirestoreMap();
 114:     if (map.isEmpty) {
 115:       _log.fine(
 116:           'applyCustomerPatch(projectId=$projectId) with empty patch â€” skipping');
 117:       return;
 118:     }
 119:     map['updatedAt'] = FieldValue.serverTimestamp();
 120:     await _projectsCollection()
 121:         .doc(projectId)
 122:         .set(map, SetOptions(merge: true));
 123:     _log.info(
 124:         'customer patch applied: projectId=$projectId fields=${map.keys.toList()}');
 125:   }
 126: 
 127:   /// Operator-owned field writes. Called only from `shopkeeper_app`.
 128:   Future<void> applyOperatorPatch(
 129:     String projectId,
 130:     ProjectOperatorPatch patch,
 131:   ) async {
 132:     // Phase 3 (2026-04-30): state-transitions to `paid` and `closed` must go
 133:     // through the typed transactional patches that enforce Triple Zero
 134:     // atomically. The generic patch is for non-money state moves (e.g.
 135:     // paid â†’ delivering), customer-info fields, the revert path, and the
 136:     // Phase 2 transitional last-message-preview write.
 137:     if (patch.state == ProjectState.paid ||
 138:         patch.state == ProjectState.closed) {
 139:       throw ProjectRepoException(
 140:         'use-typed-method',
 141:         'state=${patch.state!.name} requires '
 142:             'applyOperatorMarkPaidPatch / applyOperatorClosePatch',
 143:       );
 144:     }
 145:     // Phase 3: settlement fields can only be written atomically by the
 146:     // typed mark-paid / close transactions. Catching them here closes the
 147:     // attack vector where a generic patch silently sets paidAt or
 148:     // amountReceivedByShop without the matching state move + Triple Zero
 149:     // re-check. The typed methods build their Firestore maps directly via
 150:     // txn.set(...), so they bypass this guard by construction.
 151:     if (patch.amountReceivedByShop != null ||
 152:         patch.paidAt != null ||
 153:         patch.closedAt != null ||
 154:         patch.paymentMethod != null) {
 155:       throw const ProjectRepoException(
 156:         'use-typed-method',
 157:         'settlement fields (amountReceivedByShop, paidAt, closedAt, '
 158:             'paymentMethod) require applyOperatorMarkPaidPatch / '
 159:             'applyOperatorClosePatch',
 160:       );
 161:     }
 162:     final map = patch.toFirestoreMap();
 163:     if (map.isEmpty) {
 164:       _log.fine(
 165:           'applyOperatorPatch(projectId=$projectId) with empty patch â€” skipping');
 166:       return;
 167:     }
 168:     map['updatedAt'] = FieldValue.serverTimestamp();
 169:     await _projectsCollection()
 170:         .doc(projectId)
 171:         .set(map, SetOptions(merge: true));
 172:     _log.info(
 173:         'operator patch applied: projectId=$projectId fields=${map.keys.toList()}');
 174:   }
 175: 
 176:   /// System-owned field writes. Called only from Cloud Functions.
 177:   Future<void> applySystemPatch(
 178:     String projectId,
 179:     ProjectSystemPatch patch,
 180:   ) async {
 181:     final map = patch.toFirestoreMap();
 182:     if (map.isEmpty) return;
 183:     map['updatedAt'] = FieldValue.serverTimestamp();
 184:     await _projectsCollection()
 185:         .doc(projectId)
 186:         .set(map, SetOptions(merge: true));
 187:   }
 188: 
 189:   /// Operator's typed payment confirmation. Phase 3 (2026-04-30): the only
 190:   /// repo path that can move a project to `paid`. Atomically writes
 191:   /// state=paid, amountReceivedByShop=totalAmount, paidAt=server,
 192:   /// paymentMethod=arg.
 193:   ///
 194:   /// Throws ProjectRepoException with codes:
 195:   ///   - 'not-found': project does not exist
 196:   ///   - 'invalid-state-transition': source state â‰  committed/awaiting_verification
 197:   ///   - 'invalid-payment-method': method not in {cash, upi, cod, bank_transfer}
 198:   ///   - 'zero-amount': totalAmount â‰¤ 0
 199:   Future<void> applyOperatorMarkPaidPatch(
 200:     String projectId,
 201:     ProjectOperatorMarkPaidPatch patch,
 202:   ) async {
 203:     if (!patch.hasValidMethod) {
 204:       throw ProjectRepoException(
 205:         'invalid-payment-method',
 206:         'paymentMethod=${patch.paymentMethod} is not in '
 207:             '{cash, upi, cod, bank_transfer}',
 208:       );
 209:     }
 210:     final ref = _projectsCollection().doc(projectId);
 211:     await _firestore.runTransaction((txn) async {
 212:       final snap = await txn.get(ref);
 213:       if (!snap.exists) {
 214:         throw const ProjectRepoException(
 215:           'not-found',
 216:           'Project does not exist',
 217:         );
 218:       }
 219:       final data = snap.data()!;
 220:       final currentState = data['state'] as String?;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages'"\\lib_core\\lib\\src\\repositories\\project_repo.dart | ForEach-Object { if("'$i -ge 220 -and $i -le 520){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:
 220:       final currentState = data['state'] as String?;
 221:       if (currentState != 'committed' &&
 222:           currentState != 'awaiting_verification') {
 223:         throw ProjectRepoException(
 224:           'invalid-state-transition',
 225:           'Cannot mark paid in state $currentState â€” '
 226:               'only committed or awaiting_verification allowed',
 227:         );
 228:       }
 229:       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
 230:       if (totalAmount <= 0) {
 231:         throw ProjectRepoException(
 232:           'zero-amount',
 233:           'Cannot mark paid with totalAmount=$totalAmount',
 234:         );
 235:       }
 236:       final map = patch.toFirestoreMap(totalAmount: totalAmount);
 237:       map['paidAt'] = FieldValue.serverTimestamp();
 238:       map['updatedAt'] = FieldValue.serverTimestamp();
 239:       txn.set(ref, map, SetOptions(merge: true));
 240:     });
 241:     _log.info('operator mark-paid: projectId=$projectId '
 242:         'method=${patch.paymentMethod}');
 243:   }
 244: 
 245:   /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
 246:   /// Triple Zero invariant transactionally before writing closedAt. Replaces
 247:   /// the generic applyOperatorPatch(state: closed) callsite.
 248:   ///
 249:   /// Throws ProjectRepoException with codes:
 250:   ///   - 'not-found': project does not exist
 251:   ///   - 'invalid-state-transition': source state â‰  paid/delivering
 252:   ///   - 'triple-zero-violation': amountReceivedByShop â‰  totalAmount
 253:   Future<void> applyOperatorClosePatch(
 254:     String projectId,
 255:     ProjectOperatorClosePatch patch,
 256:   ) async {
 257:     final ref = _projectsCollection().doc(projectId);
 258:     await _firestore.runTransaction((txn) async {
 259:       final snap = await txn.get(ref);
 260:       if (!snap.exists) {
 261:         throw const ProjectRepoException('not-found', 'Project does not exist');
 262:       }
 263:       final data = snap.data()!;
 264:       final currentState = data['state'] as String?;
 265:       if (currentState != 'paid' && currentState != 'delivering') {
 266:         throw ProjectRepoException(
 267:           'invalid-state-transition',
 268:           'Cannot close in state $currentState â€” '
 269:               'only paid or delivering allowed',
 270:         );
 271:       }
 272:       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
 273:       final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
 274:       if (received != totalAmount) {
 275:         throw ProjectRepoException(
 276:           'triple-zero-violation',
 277:           'Cannot close: amountReceivedByShop ($received) '
 278:               '!= totalAmount ($totalAmount)',
 279:         );
 280:       }
 281:       final map = patch.toFirestoreMap();
 282:       map['closedAt'] = FieldValue.serverTimestamp();
 283:       // Back-fill deliveredAt if the operator closed a paid (not delivering)
 284:       // project â€” i.e. the customer picked up at the shop without a
 285:       // separate delivery leg.
 286:       if (data['deliveredAt'] == null) {
 287:         map['deliveredAt'] = FieldValue.serverTimestamp();
 288:       }
 289:       map['updatedAt'] = FieldValue.serverTimestamp();
 290:       txn.set(ref, map, SetOptions(merge: true));
 291:     });
 292:     _log.info('operator close: projectId=$projectId');
 293:   }
 294: 
 295:   /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
 296:   /// `committed`; the operator advances state when cash is collected at
 297:   /// delivery via `applyOperatorMarkPaidPatch` (committed â†’ paid).
 298:   Future<void> applyCustomerCodPatch(
 299:     String projectId,
 300:     ProjectCustomerCodPatch patch,
 301:   ) async {
 302:     final ref = _projectsCollection().doc(projectId);
 303:     await _firestore.runTransaction((txn) async {
 304:       final snap = await txn.get(ref);
 305:       if (!snap.exists) {
 306:         throw const ProjectRepoException('not-found', 'Project does not exist');
 307:       }
 308:       final currentState = snap.data()!['state'] as String?;
 309:       if (currentState != 'committed') {
 310:         throw ProjectRepoException(
 311:           'invalid-state-transition',
 312:           'Cannot select COD in state $currentState â€” only committed allowed',
 313:         );
 314:       }
 315:       final map = patch.toFirestoreMap();
 316:       map['updatedAt'] = FieldValue.serverTimestamp();
 317:       txn.set(ref, map, SetOptions(merge: true));
 318:     });
 319:     _log.info('customer COD tag applied (state stays committed): $projectId');
 320:   }
 321: 
 322:   /// Typed customer cross-partition bank transfer â€” committed â†’ awaiting_verification
 323:   /// per C3.7. The shopkeeper must manually verify and move to `paid`.
 324:   Future<void> applyCustomerBankTransferPatch(
 325:     String projectId,
 326:     ProjectCustomerBankTransferPatch patch,
 327:   ) async {
 328:     final ref = _projectsCollection().doc(projectId);
 329:     await _firestore.runTransaction((txn) async {
 330:       final snap = await txn.get(ref);
 331:       if (!snap.exists) {
 332:         throw const ProjectRepoException('not-found', 'Project does not exist');
 333:       }
 334:       final currentState = snap.data()!['state'] as String?;
 335:       if (currentState != 'committed') {
 336:         throw ProjectRepoException(
 337:           'invalid-state-transition',
 338:           'Cannot select bank transfer in state $currentState â€” only committed',
 339:         );
 340:       }
 341:       final map = patch.toFirestoreMap();
 342:       map['updatedAt'] = FieldValue.serverTimestamp();
 343:       txn.set(ref, map, SetOptions(merge: true));
 344:     });
 345:     _log.info('customer bank transfer patch applied: projectId=$projectId');
 346:   }
 347: 
 348:   /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
 349:   /// transitions `committed â†’ awaiting_verification` (NOT paid). The operator
 350:   /// must confirm the payment via `applyOperatorMarkPaidPatch` before the
 351:   /// project moves to `paid`.
 352:   ///
 353:   /// Future PSP path: a Cloud Function with App Check + signed receipt
 354:   /// verification will write `state: paid` via `applySystemPatch`. That path
 355:   /// does not exist yet; until it does, every customer claim is just a claim.
 356:   Future<void> applyCustomerPaymentPatch(
 357:     String projectId,
 358:     ProjectCustomerPaymentPatch patch,
 359:   ) async {
 360:     final ref = _projectsCollection().doc(projectId);
 361:     await _firestore.runTransaction((txn) async {
 362:       final snap = await txn.get(ref);
 363:       if (!snap.exists) {
 364:         throw const ProjectRepoException(
 365:           'not-found',
 366:           'Project does not exist',
 367:         );
 368:       }
 369:       final currentState = snap.data()!['state'] as String?;
 370:       if (currentState != 'committed') {
 371:         throw ProjectRepoException(
 372:           'invalid-state-transition',
 373:           'Cannot claim UPI payment in state $currentState â€” '
 374:               'only committed can transition to awaiting_verification',
 375:         );
 376:       }
 377:       final map = patch.toFirestoreMap();
 378:       map['updatedAt'] = FieldValue.serverTimestamp();
 379:       // Note: NO paidAt write here â€” payment is not confirmed yet.
 380:       txn.set(ref, map, SetOptions(merge: true));
 381:     });
 382:     _log.info('customer UPI claim recorded (awaiting_verification): $projectId');
 383:   }
 384: 
 385:   /// Typed customer cross-partition commit â€” the draft/negotiating â†’ committed
 386:   /// transition per PRD C3.4. This is the "promote-to-operator-patch" path:
 387:   /// the customer writes operator-partition fields for this one gated
 388:   /// transition. Security rules enforce `state in ['draft', 'negotiating']
 389:   /// && request.auth.uid == resource.data.customerUid`.
 390:   ///
 391:   /// The transaction:
 392:   ///   1. Reads the current Project snapshot
 393:   ///   2. Asserts state is 'draft' or 'negotiating'
 394:   ///   3. Computes totalAmount from sum(lineItems[].quantity * unitPriceInr)
 395:   ///   4. Sets state = 'committed' + committedAt + customerPhone/DisplayName
 396:   ///
 397:   /// **Phase 3 (2026-04-30):** the commit deliberately does NOT set
 398:   /// `amountReceivedByShop`. The field stays at 0 from creation through
 399:   /// commit; only `applyOperatorMarkPaidPatch` (run by an authenticated
 400:   /// operator) flips it to `totalAmount`. Pre-setting here would disarm
 401:   /// the Triple Zero invariant on every later checkpoint â€” do not
 402:   /// reintroduce. See `docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`
 403:   /// audit finding F1.
 404:   ///
 405:   /// Throws [ProjectRepoException] if the precondition fails.
 406:   Future<void> applyCustomerCommitPatch(
 407:     String projectId,
 408:     ProjectCustomerCommitPatch patch,
 409:   ) async {
 410:     final ref = _projectsCollection().doc(projectId);
 411:     await _firestore.runTransaction((txn) async {
 412:       final snap = await txn.get(ref);
 413:       if (!snap.exists) {
 414:         throw const ProjectRepoException(
 415:           'not-found',
 416:           'Project does not exist',
 417:         );
 418:       }
 419:       final data = snap.data()!;
 420:       final currentState = data['state'] as String?;
 421:       if (currentState != 'draft' && currentState != 'negotiating') {
 422:         throw ProjectRepoException(
 423:           'invalid-state-transition',
 424:           'Cannot commit Project in state $currentState â€” '
 425:               'only draft or negotiating can transition to committed',
 426:         );
 427:       }
 428: 
 429:       // Compute totalAmount from server-side line items (authoritative).
 430:       final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
 431:       if (rawItems.isEmpty) {
 432:         throw const ProjectRepoException(
 433:           'empty-cart',
 434:           'Cannot commit a Project with no line items',
 435:         );
 436:       }
 437:       var totalAmount = 0;
 438:       for (final raw in rawItems) {
 439:         final item = raw as Map<String, dynamic>;
 440:         final qty = (item['quantity'] as num?)?.toInt() ?? 1;
 441:         final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;
 442:         totalAmount += qty * price;
 443:       }
 444:       if (totalAmount <= 0) {
 445:         throw ProjectRepoException(
 446:           'zero-amount',
 447:           'Cannot commit a Project with totalAmount=$totalAmount',
 448:         );
 449:       }
 450: 
 451:       final map = patch.toFirestoreMap(totalAmount: totalAmount);
 452:       map['committedAt'] = FieldValue.serverTimestamp();
 453:       map['updatedAt'] = FieldValue.serverTimestamp();
 454:       txn.set(ref, map, SetOptions(merge: true));
 455:     });
 456:     _log.info('customer commit patch applied: projectId=$projectId');
 457:   }
 458: 
 459:   // ---------------------------------------------------------------------------
 460:   // Phase 2 new methods â€” all callsites that were previously direct writes.
 461:   // ---------------------------------------------------------------------------
 462: 
 463:   /// Creates a new draft Project document.
 464:   ///
 465:   /// Called only from customer_app via DraftController._createDraftProject.
 466:   /// Returns the generated projectId (also stored as a field in the document).
 467:   Future<String> createDraft({
 468:     required String customerUid,
 469:     required List<LineItem> items,
 470:   }) async {
 471:     final projectId = _firestore.collection('_').doc().id;
 472:     final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
 473:     final data = <String, dynamic>{
 474:       'projectId': projectId,
 475:       'shopId': _shopIdProvider.shopId,
 476:       'customerId': customerUid,
 477:       'customerUid': customerUid,
 478:       'state': 'draft',
 479:       'totalAmount': totalAmount,
 480:       'amountReceivedByShop': 0,
 481:       'lineItemsCount': items.length,
 482:       'lineItems': items.map((e) => e.toJson()).toList(),
 483:       'unreadCountForCustomer': 0,
 484:       'unreadCountForShopkeeper': 0,
 485:       'createdAt': FieldValue.serverTimestamp(),
 486:       'updatedAt': FieldValue.serverTimestamp(),
 487:     };
 488:     await _projectsCollection().doc(projectId).set(data);
 489:     _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
 490:     return projectId;
 491:   }
 492: 
 493:   /// Updates lineItems and totalAmount on a draft Project.
 494:   ///
 495:   /// Transaction-backed: verifies the document exists and state == 'draft'
 496:   /// before writing. Throws [ProjectRepoException] if missing or non-draft.
 497:   /// Does NOT write lineItemsCount (not in the customer update allowlist).
 498:   Future<void> applyCustomerDraftLineItemPatch(
 499:     String projectId,
 500:     List<LineItem> items,
 501:   ) async {
 502:     final ref = _projectsCollection().doc(projectId);
 503:     await _firestore.runTransaction((txn) async {
 504:       final snap = await txn.get(ref);
 505:       if (!snap.exists) {
 506:         throw const ProjectRepoException('not-found', 'Project does not exist');
 507:       }
 508:       final currentState = snap.data()!['state'] as String?;
 509:       if (currentState != 'draft') {
 510:         throw ProjectRepoException(
 511:           'invalid-state',
 512:           'applyCustomerDraftLineItemPatch requires draft, got $currentState',
 513:         );
 514:       }
 515:       final totalAmount = items.fold<int>(0, (s, i) => s + i.lineTotalInr);
 516:       txn.update(ref, <String, dynamic>{
 517:         'lineItems': items.map((e) => e.toJson()).toList(),
 518:         'totalAmount': totalAmount,
 519:         'updatedAt': FieldValue.serverTimestamp(),
 520:       });

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show c813a32453633c2625564cc97cd4287d98e4e090:firestore.rules | Select-Object -First 120 | ForEach-Object -Begin {$i=1} -Process { '"'{0,4}: {1}' -f "'$i,$_ ; $i++ }' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:00:34.015961Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
   1: rules_version = '2';
   2: 
   3: // =============================================================================
   4: // Yugma Dukaan — Firestore Security Rules
   5: // Per-shop scoping enforced on every read and write.
   6: // Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
   7: // against this file on every PR — see ADR-012, R9.
   8: //
   9: // Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
  10: // Per-collection rules expand as Sprints 2–6 ship the corresponding stories.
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
  63:     // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD §5
  64:     // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
  65:     // to `shopkeeper / son / munshi` — now aligned. The `signupNewOperator`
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
  82:     // Console (Project Settings → App Check); the rule layer additionally
  83:     // gates writes via the shopId token claim issued through auth flows.
  84: 
  85:     // -------------------------------------------------------------------------
  86:     // Shop lifecycle write-freeze helper (SAD §6 v1.0.4 + ADR-013 + R16/DPDP)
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
 101:     // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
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
 113:     // Yugma Labs platform admin — issued only via Admin SDK to Yugma engineers.
 114:     // Never issued to shop-level operators (bhaiya/beta/munshi).
 115:     // Required for cross-shop audit reads at /system/*.
 116:     function isYugmaAdmin() {
 117:       return isSignedIn() && request.auth.token.yugmaAdmin == true;
 118:     }
 119: 
 120:     // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule

 exited 1 in 420ms:
   1: rules_version = '2';
   2: 
   3: // =============================================================================
   4: // Yugma Dukaan — Firestore Security Rules
   5: // Per-shop scoping enforced on every read and write.
   6: // Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
   7: // against this file on every PR — see ADR-012, R9.
   8: //
   9: // Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
  10: // Per-collection rules expand as Sprints 2–6 ship the corresponding stories.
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
  63:     // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD §5
  64:     // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
  65:     // to `shopkeeper / son / munshi` — now aligned. The `signupNewOperator`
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
  82:     // Console (Project Settings → App Check); the rule layer additionally
  83:     // gates writes via the shopId token claim issued through auth flows.
  84: 
  85:     // -------------------------------------------------------------------------
  86:     // Shop lifecycle write-freeze helper (SAD §6 v1.0.4 + ADR-013 + R16/DPDP)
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
 101:     // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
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
 113:     // Yugma Labs platform admin — issued only via Admin SDK to Yugma engineers.
 114:     // Never issued to shop-level operators (bhaiya/beta/munshi).
 115:     // Required for cross-shop audit reads at /system/*.
 116:     function isYugmaAdmin() {
 117:       return isSignedIn() && request.auth.token.yugmaAdmin == true;
 118:     }
 119: 
 120:     // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show c813a32453633c2625564cc97cd4287d98e4e090:firestore.rules | ForEach-Object -Begin {$i=1} -Process { if($i -ge 395 -and $i -le 590){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 401ms:
 395:         allow read: if isSignedIn()
 396:                     && (resource.data.customerUid == request.auth.uid
 397:                         || isShopOperator(shopId));
 398: 
 399:         // Create: customer creates draft. Anonymous or phone-verified.
 400:         // callerShopMatchesOrUnset: anonymous users (no claim) may create;
 401:         // authenticated users from another shop are blocked.
 402:         // shopIsWritable intentionally omitted to avoid an extra read that
 403:         // can fail for anonymous users who lack the shopId claim.
 404:         allow create: if isSignedIn()
 405:                       && shopIdMatches(shopId)
 406:                       && callerShopMatchesOrUnset(shopId)
 407:                       && request.resource.data.customerUid == request.auth.uid
 408:                       && request.resource.data.state == 'draft';
 409: 
 410:         // Update: partitioned by identity + state machine + field restriction.
 411:         // SEC004 fix: customer updates are now field-restricted via
 412:         // affectedKeys().hasOnly() to prevent REST API bypass of Dart
 413:         // typed-patch classes. Without this, a malicious client could set
 414:         // totalAmount: 0 via the Firebase REST API.
 415:         //
 416:         // §15.1.B Triple Zero invariant — the close-state predicate.
 417:         // Whenever a project transitions into (or remains in) `closed`,
 418:         // amountReceivedByShop MUST equal totalAmount. The Dart typed
 419:         // patches enforce this client-side; this rule blocks REST clients
 420:         // that bypass them. Earlier states (draft, negotiating) are
 421:         // allowed to have the values diverge transiently.
 422:         // §15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
 423:         // Whenever a project transitions into (or remains in) `paid` or
 424:         // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
 425:         // typed patches enforce this client-side; this rule blocks REST
 426:         // clients that bypass them. Earlier states (draft, negotiating,
 427:         // committed, awaiting_verification) are allowed to have the values
 428:         // diverge transiently.
 429:         allow update: if isSignedIn()
 430:                       && shopIsWritable(shopId)
 431:                       && (
 432:                         !(request.resource.data.state in ['paid', 'closed'])
 433:                         || request.resource.data.amountReceivedByShop
 434:                              == request.resource.data.totalAmount
 435:                       )
 436:                       && (
 437:                         // --- Customer updates ---
 438:                         // Customer can update ONLY customer-partition fields.
 439:                         // Field allowlist enforces the partition discipline at
 440:                         // the security-rule layer, not just the Dart layer.
 441:                         (resource.data.customerUid == request.auth.uid
 442:                          && (
 443:                            // Customer same-state writes — three sub-branches.
 444:                            (request.resource.data.state == resource.data.state
 445:                             && (
 446:                               // (a) General metadata: allowed in any state.
 447:                               //     customerVpa is NOT here — it travels with
 448:                               //     the awaiting_verification UPI claim only.
 449:                               request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 450:                                 'occasion', 'unreadCountForCustomer',
 451:                                 'updatedAt', 'customerDisplayName',
 452:                                 'customerPhone'
 453:                               ])
 454:                               ||
 455:                               // (b) Draft-only commerce fields: lineItems + totalAmount.
 456:                               (resource.data.state == 'draft'
 457:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 458:                                     'lineItems', 'totalAmount', 'updatedAt'
 459:                                   ]))
 460:                               ||
 461:                               // (c) Phase 3 COD same-state branch: customer
 462:                               //     self-tags COD on a committed project.
 463:                               //     Stays in committed; only paymentMethod
 464:                               //     flips, and only to 'cod'. Mirrors the
 465:                               //     Dart applyCustomerCodPatch surface.
 466:                               (resource.data.state == 'committed'
 467:                                && request.resource.data.paymentMethod == 'cod'
 468:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 469:                                     'paymentMethod', 'updatedAt'
 470:                                   ]))
 471:                             ))
 472:                            ||
 473:                            // State transitions: each target gets its own branch
 474:                            // with a narrow hasOnly allowlist mirroring the
 475:                            // corresponding Dart typed patch. Phase 3: customer
 476:                            // can NEVER write paid, delivering, or closed.
 477: 
 478:                            // (1) Price acceptance — draft|negotiating →
 479:                            //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
 480:                            //     which writes state='negotiating' from EITHER
 481:                            //     draft OR negotiating (subsequent re-propose).
 482:                            //     Uses an explicit source-state check rather
 483:                            //     than the global state-machine helper, because
 484:                            //     the helper intentionally does not include
 485:                            //     negotiating → negotiating.
 486:                            (request.resource.data.state == 'negotiating'
 487:                             && resource.data.state in ['draft', 'negotiating']
 488:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 489:                                  'state', 'lineItems', 'totalAmount', 'updatedAt'
 490:                                ]))
 491:                            ||
 492:                            // (2) Commit — draft|negotiating → committed.
 493:                            //     Mirrors applyCustomerCommitPatch (computes
 494:                            //     totalAmount from server-side line items).
 495:                            //     Excludes lineItems (server-authoritative),
 496:                            //     paymentMethod, customerVpa,
 497:                            //     amountReceivedByShop, paidAt.
 498:                            (request.resource.data.state == 'committed'
 499:                             && isValidProjectStateTransition(
 500:                                  resource.data.state,
 501:                                  request.resource.data.state
 502:                                )
 503:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 504:                                  'state', 'totalAmount',
 505:                                  'customerPhone', 'committedAt',
 506:                                  'customerDisplayName', 'updatedAt'
 507:                                ]))
 508:                            ||
 509:                            // (3) UPI / bank-transfer claim — committed →
 510:                            //     awaiting_verification. Mirrors
 511:                            //     applyCustomerPaymentPatch (UPI) +
 512:                            //     applyCustomerBankTransferPatch.
 513:                            //     paymentMethod must be in {upi,bank_transfer};
 514:                            //     cod has its own same-state branch above.
 515:                            (request.resource.data.state == 'awaiting_verification'
 516:                             && isValidProjectStateTransition(
 517:                                  resource.data.state,
 518:                                  request.resource.data.state
 519:                                )
 520:                             && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
 521:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 522:                                  'state', 'paymentMethod', 'customerVpa', 'updatedAt'
 523:                                ]))
 524:                            ||
 525:                            // (4) Cancel — anything reachable → cancelled.
 526:                            //     Mirrors applyCustomerCancelPatch.
 527:                            //     Dart writes only {state: 'cancelled'} + repo
 528:                            //     adds updatedAt. No audit fields today.
 529:                            (request.resource.data.state == 'cancelled'
 530:                             && isValidProjectStateTransition(
 531:                                  resource.data.state,
 532:                                  request.resource.data.state
 533:                                )
 534:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 535:                                  'state', 'updatedAt'
 536:                                ]))
 537:                          ))
 538:                         ||
 539:                         // --- Operator updates ---
 540:                         // Allowed fields: ProjectOperatorPatch + revert fields +
 541:                         // transitional last-message-preview fields (Phase 3 CF target).
 542:                         // Identity fields (projectId, customerId, shopId, customerUid) frozen.
 543:                         //
 544:                         // lastMessagePreview / lastMessageAt: written client-side by
 545:                         // shopkeeper_chat_screen.dart after voice-note send until Phase 3
 546:                         // routes this to a Cloud Function.
 547:                         //
 548:                         // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
 549:                         // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
 550:                         (isShopOperator(shopId)
 551:                          && request.resource.data.shopId == resource.data.shopId
 552:                          && request.resource.data.customerUid == resource.data.customerUid
 553:                          && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
 554:                          && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
 555:                          && (
 556:                            request.resource.data.state == resource.data.state
 557:                            || isValidProjectStateTransition(
 558:                                 resource.data.state,
 559:                                 request.resource.data.state
 560:                               )
 561:                          )
 562:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 563:                               // ProjectOperatorPatch fields
 564:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
 565:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
 566:                               'customerDisplayName', 'customerPhone', 'customerVpa',
 567:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
 568:                               'unreadCountForShopkeeper',
 569:                               // ProjectOperatorRevertPatch audit fields
 570:                               'revertedByUid', 'revertReason',
 571:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
 572:                               'updatedAt',
 573:                               // Phase 3 migration targets: voice-note preview written client-side
 574:                               'lastMessagePreview', 'lastMessageAt'
 575:                             ]))
 576:                       );
 577: 
 578:         // Customers can delete their own DRAFT projects (removing last item).
 579:         // Non-draft projects are never deleted (audit trail requirement).
 580:         allow delete: if isSignedIn()
 581:                       && resource.data.customerUid == request.auth.uid
 582:                       && resource.data.state == 'draft';
 583:       }
 584: 
 585:       // ---------------------------------------------------------------------
 586:       // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
 587:       // 1:1 chat per project (threadId == projectId).
 588:       // Metadata doc: participantUids, unread counts, last message preview.
 589:       // ---------------------------------------------------------------------
 590: 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path firestore.rules -Pattern \"callerShopMatchesOrUnset|callerShopId\\(|isShopMember\\(|isShopOperator\\(\" -Context 0,0 | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 429ms:
C:\Alok\Business Projects\Almira-Project\firestore.rules:42: // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
C:\Alok\Business Projects\Almira-Project\firestore.rules:45: function callerShopId() {
C:\Alok\Business Projects\Almira-Project\firestore.rules:62: // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
C:\Alok\Business Projects\Almira-Project\firestore.rules:74: function callerShopMatchesOrUnset(shopId) {
C:\Alok\Business Projects\Almira-Project\firestore.rules:75: return callerShopId() == shopId
C:\Alok\Business Projects\Almira-Project\firestore.rules:76: || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
C:\Alok\Business Projects\Almira-Project\firestore.rules:79: function isShopMember(shopId) {
C:\Alok\Business Projects\Almira-Project\firestore.rules:80: return isSignedIn() && callerShopId() == shopId;
C:\Alok\Business Projects\Almira-Project\firestore.rules:83: function isShopOperator(shopId) {
C:\Alok\Business Projects\Almira-Project\firestore.rules:84: return isShopMember(shopId) && isGoogleSignedIn() &&
C:\Alok\Business Projects\Almira-Project\firestore.rules:133: return isShopOperator(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:137: return isShopMember(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:188: allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:198: allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:235: allow read: if isShopOperator(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:236: allow create, update: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:243: allow delete: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:263: allow create, update: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:284: allow create, update: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:309: allow create, update: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:325: allow read: if isShopOperator(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:335: && (isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:337: allow create: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:346: allow update: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:369: && (isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:425: || isShopOperator(shopId));
C:\Alok\Business Projects\Almira-Project\firestore.rules:428: // callerShopMatchesOrUnset: anonymous users (no claim) may create;
C:\Alok\Business Projects\Almira-Project\firestore.rules:455: && callerShopMatchesOrUnset(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:625: (isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:674: || isShopOperator(shopId));
C:\Alok\Business Projects\Almira-Project\firestore.rules:677: // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
C:\Alok\Business Projects\Almira-Project\firestore.rules:682: && callerShopMatchesOrUnset(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:689: || isShopOperator(shopId))
C:\Alok\Business Projects\Almira-Project\firestore.rules:709: || isShopOperator(shopId));
C:\Alok\Business Projects\Almira-Project\firestore.rules:719: || isShopOperator(shopId));
C:\Alok\Business Projects\Almira-Project\firestore.rules:726: || isShopOperator(shopId))
C:\Alok\Business Projects\Almira-Project\firestore.rules:745: || isShopOperator(shopId));
C:\Alok\Business Projects\Almira-Project\firestore.rules:771: (isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:788: allow read: if isShopOperator(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:792: allow create, update: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:812: allow read: if isShopMember(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:819: && callerShopMatchesOrUnset(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:826: && isShopMember(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:841: allow create, update: if isShopOperator(shopId)
C:\Alok\Business Projects\Almira-Project\firestore.rules:853: allow read: if isShopOperator(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:854: allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:863: allow read: if isShopOperator(shopId);
C:\Alok\Business Projects\Almira-Project\firestore.rules:864: allow create, update: if isShopOperator(shopId)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { if("'$i -ge 1 -and $i -le 180){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern \"sign_in_provider|shopId|role\" | Select-Object -First 80 | ForEach-Object { '{0}: {1}' -f "'$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 395ms:
21: //   (every model has a shopId field) — complementary, not duplicate.
64: for (const shopId of ['shop_0', 'shop_1', 'shop_2']) {
66: await db.collection('shops').doc(shopId).set({
67: shopId,
68: brandName: `Synthetic Shop ${shopId}`,
69: ownerUid: `op-${shopId}-owner`,
76: .doc(shopId)
79: .set({ shopId, primaryColor: '#000', version: 1 });
83: .doc(shopId)
87: shopId,
100: .doc(shopId)
105: shopId,
107: authorUid: `cust-${shopId}-uid`,
108: authorRole: 'customer',
113: await db.collection('operators').doc(`op-${shopId}-owner`).set({
114: uid: `op-${shopId}-owner`,
115: shopId,
116: // Canonical role per Dart enum (bhaiya/beta/munshi). The
120: role: 'bhaiya',
126: .doc(shopId)
130: shopId,
132: customerUid: `cust-${shopId}-uid`,
133: participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
143: .doc(shopId)
147: shopId,
149: creatorUid: `cust-${shopId}-uid`,
158: .doc(shopId)
162: shopId,
164: customerId: `cust-${shopId}-uid`,
165: customerUid: `cust-${shopId}-uid`,
175: .doc(shopId)
177: .doc(`cust-${shopId}-uid`)
179: shopId,
180: customerId: `cust-${shopId}-uid`,
188: .doc(shopId)
190: .doc(`cust-${shopId}-uid`)
192: shopId,
193: uid: `cust-${shopId}-uid`,
200: .doc(shopId)
204: shopId,
213: .doc(shopId)
217: shopId,
219: authorUid: `op-${shopId}-owner`,
220: storageRef: `gs://placeholder/${shopId}/vn-seed.m4a`,
226: .doc(shopId)
230: shopId,
240: .doc(shopId)
244: shopId,
246: operatorUid: `op-${shopId}-owner`,
247: cloudinaryUrl: `https://res.cloudinary.com/placeholder/${shopId}/gh-seed.jpg`,
253: .doc(shopId)
257: shopId,
266: .doc(shopId)
270: shopId,
272: operatorUid: `op-${shopId}-owner`,
277: // /shops/{shopId}/operators — shop-scoped subcollection (distinct from
281: .doc(shopId)
283: .doc(`op-${shopId}-owner`)
285: uid: `op-${shopId}-owner`,
286: shopId,
287: role: 'bhaiya',
305: function ctxAsShopOperator(shopId: string) {
306: return testEnv.authenticatedContext(`op-${shopId}-owner`, {
307: shopId,
308: // Canonical role per Dart enum + rule helper (drift §15.2.C).
309: role: 'bhaiya',
310: firebase: { sign_in_provider: 'google.com' },
314: function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
316: shopId,
317: firebase: { sign_in_provider: 'phone' },
322: shopId: string,
329: .doc(shopId)
334: // Sub-collections under /shops/{shopId} that contain PII / shop-private
423: shopId: 'shop_0',
489: shopId: 'shop_1',
507: shopId: 'shop_1',
549: shopId: 'shop_1',
567: shopId: 'shop_1',
645: shopId: 'shop_1',
667: shopId: 'shop_1',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { if("'$i -ge 290 -and $i -le 340){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 416ms:
 290: 
 291:     // WS5.3 seed â€” global system doc. Written via Admin SDK (rules-disabled)
 292:     // to mirror how Cloud Functions write it. Client reads are gated by
 293:     // isYugmaAdmin() â€” shop operators and customers must never reach this.
 294:     await db.collection('system').doc('audit_results').set({
 295:       createdAt: new Date(),
 296:       summary: { flagged: 0, checked: 0 },
 297:     });
 298:   });
 299: });
 300: 
 301: // -----------------------------------------------------------------------------
 302: // Helpers
 303: // -----------------------------------------------------------------------------
 304: 
 305: function ctxAsShopOperator(shopId: string) {
 306:   return testEnv.authenticatedContext(`op-${shopId}-owner`, {
 307:     shopId,
 308:     // Canonical role per Dart enum + rule helper (drift Â§15.2.C).
 309:     role: 'bhaiya',
 310:     firebase: { sign_in_provider: 'google.com' },
 311:   });
 312: }
 313: 
 314: function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
 315:   return testEnv.authenticatedContext(uid, {
 316:     shopId,
 317:     firebase: { sign_in_provider: 'phone' },
 318:   });
 319: }
 320: 
 321: async function setShopLifecycle(
 322:   shopId: string,
 323:   lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
 324: ): Promise<void> {
 325:   await testEnv.withSecurityRulesDisabled(async (ctx) => {
 326:     await ctx
 327:       .firestore()
 328:       .collection('shops')
 329:       .doc(shopId)
 330:       .update({ shopLifecycle: lifecycle });
 331:   });
 332: }
 333: 
 334: // Sub-collections under /shops/{shopId} that contain PII / shop-private
 335: // data and must NOT be readable across tenants.
 336: // WS5.5: expanded from 4 to 10 â€” covers all shop-scoped subcollections
 337: // whose read rules gate on isShopOperator/isShopMember/isCustomerOf rather
 338: // than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
 339: // golden_hour_photos all use isSignedIn() and are intentionally public.
 340: const PRIVATE_SUB_COLLECTIONS = [

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem tools; Get-Content tools\\package.json -Raw" in C:\Alok\Business Projects\Almira-Project
 succeeded in 428ms:


    Directory: C:\Alok\Business Projects\Almira-Project\tools


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----          5/1/2026   6:54 PM                .tmp-config                                                          
d-----         4/30/2026   4:53 PM                dist                                                                 
d-----          5/1/2026   6:10 PM                node_modules                                                         
d-----          5/1/2026   7:57 PM                src                                                                  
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
 succeeded in 1557ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages'"\\lib_core\\lib\\src\\models\\project.dart | ForEach-Object { if("'$i -ge 1 -and $i -le 260){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 383ms:
   1: // =============================================================================
   2: // Project â€” Freezed model for /shops/{shopId}/projects/{projectId}.
   3: //
   4: // Schema per SAD v1.0.4 Â§5, Project section, with Â§9 v1.0.4 field-partition
   5: // table annotations. Every field is tagged with its partition owner in the
   6: // doc comment so the sealed-union patches in `project_patch.dart` stay in
   7: // sync without drift.
   8: // =============================================================================
   9: 
  10: import 'package:freezed_annotation/freezed_annotation.dart';
  11: 
  12: import 'line_item.dart';
  13: 
  14: part 'project.freezed.dart';
  15: part 'project.g.dart';
  16: 
  17: /// Project state machine â€” owned by operator (cannot be written by customer
  18: /// except for the special `draft â†’ cancelled` transition, gated by rule).
  19: enum ProjectState {
  20:   @JsonValue('draft')
  21:   draft,
  22: 
  23:   @JsonValue('negotiating')
  24:   negotiating,
  25: 
  26:   @JsonValue('committed')
  27:   committed,
  28: 
  29:   @JsonValue('paid')
  30:   paid,
  31: 
  32:   @JsonValue('delivering')
  33:   delivering,
  34: 
  35:   @JsonValue('closed')
  36:   closed,
  37: 
  38:   @JsonValue('awaiting_verification')
  39:   awaitingVerification,
  40: 
  41:   @JsonValue('cancelled')
  42:   cancelled,
  43: }
  44: 
  45: /// The Project document.
  46: ///
  47: /// Field partition (SAD Â§9 v1.0.4):
  48: ///   Customer-owned: `occasion`, `unreadCountForCustomer`
  49: ///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
  50: ///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,
  51: ///                   `closedAt`, `customerDisplayName`, `customerPhone`,
  52: ///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
  53: ///                   `unreadCountForShopkeeper`
  54: ///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
  55: ///                   (Cloud Function writes only)
  56: ///
  57: /// Enforcement is at compile-time via the three sealed-union patch classes
  58: /// in `project_patch.dart`. Repository methods accept ONLY typed patches,
  59: /// never `Map<String, dynamic>`. See PRD Standing Rule 11.
  60: @freezed
  61: class Project with _$Project {
  62:   const factory Project({
  63:     // ---- Identity ----
  64:     required String projectId,
  65:     required String shopId,
  66:     required String customerId,
  67:     required String customerUid,
  68: 
  69:     // ---- Customer-owned fields (SAD Â§9 partition) ----
  70: 
  71:     /// Customer-owned. Set at Project creation, immutable thereafter.
  72:     /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.
  73:     String? occasion,
  74: 
  75:     /// Customer-owned. Reset to 0 on open by the customer.
  76:     @Default(0) int unreadCountForCustomer,
  77: 
  78:     // ---- Operator-owned fields (SAD Â§9 partition) ----
  79: 
  80:     /// Operator-owned. State machine transitions are gated by security rules
  81:     /// (special-cased `draft â†’ cancelled` by customer is allowed via
  82:     /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  83:     @Default(ProjectState.draft) ProjectState state,
  84: 
  85:     /// Operator-owned. Negotiated total in INR (paise omitted for v1 â€”
  86:     /// almirah prices are round rupees at this scale).
  87:     @Default(0) int totalAmount,
  88: 
  89:     /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**
  90:     /// must equal `totalAmount` at the `paid` state. Customer cannot write.
  91:     /// Enforced at CI by cross-tenant integrity test.
  92:     @Default(0) int amountReceivedByShop,
  93: 
  94:     /// Operator-owned. Denormalized line items for offline reads.
  95:     @Default(<LineItem>[]) List<LineItem> lineItems,
  96: 
  97:     /// Operator-owned. Set when customer enters phone OTP at commit.
  98:     DateTime? committedAt,
  99:     DateTime? paidAt,
 100:     DateTime? deliveredAt,
 101:     DateTime? closedAt,
 102: 
 103:     /// Operator-owned. Read from customer_memory or UPI intent return.
 104:     String? customerDisplayName,
 105:     String? customerPhone,
 106:     String? customerVpa,
 107: 
 108:     /// Operator-owned. Links to the Pariwar pillar (feature-flagged).
 109:     String? decisionCircleId,
 110: 
 111:     /// Operator-owned. Payment method chosen by customer at checkout.
 112:     /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
 113:     String? paymentMethod,
 114: 
 115:     /// Operator-owned. Links to the ADR-010 accounting mirror.
 116:     String? udhaarLedgerId,
 117: 
 118:     /// Operator-owned. Reset to 0 on open by any operator.
 119:     @Default(0) int unreadCountForShopkeeper,
 120: 
 121:     // ---- System-owned fields (Cloud Function writes only) ----
 122: 
 123:     /// System-owned. Short preview of the most recent chat message for
 124:     /// Project list rendering without an extra read.
 125:     String? lastMessagePreview,
 126: 
 127:     /// System-owned. Monotonically advances via transactional get + set in
 128:     /// the new-message Cloud Function (SAD Â§9 invariant #3).
 129:     DateTime? lastMessageAt,
 130: 
 131:     /// System-owned. Server timestamp on every write regardless of actor.
 132:     DateTime? updatedAt,
 133: 
 134:     // ---- Timestamps (immutable after create) ----
 135:     required DateTime createdAt,
 136:   }) = _Project;
 137: 
 138:   factory Project.fromJson(Map<String, dynamic> json) =>
 139:       _$ProjectFromJson(json);
 140: 
 141:   const Project._();
 142: 
 143:   /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
 144:   /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).
 145:   bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
 146: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern \"authenticatedContext\" | ForEach-Object { '{0}: {1}' -f "'$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 403ms:
306: return testEnv.authenticatedContext(`op-${shopId}-owner`, {
315: return testEnv.authenticatedContext(uid, {
527: const db = testEnv.unauthenticatedContext().firestore();
950: .authenticatedContext(uid, {
1014: .authenticatedContext('anon-cust-1', {
1185: const ctx = testEnv.authenticatedContext('alice', {
1209: const ctx = testEnv.authenticatedContext('alice', {
1236: const ctx = testEnv.authenticatedContext('alice', {
1260: const ctx = testEnv.authenticatedContext('alice', {
1291: const ctx = testEnv.authenticatedContext('google-no-claim', {
1325: const ctx = testEnv.authenticatedContext('alice', {
1379: const ctx = testEnv.authenticatedContext('alice', {
1401: const ctx = testEnv.authenticatedContext('returning-customer', {
1431: const ctx = testEnv.authenticatedContext('alice', {
1565: .authenticatedContext('stranger-uid', {
1765: .authenticatedContext('stranger-uid', {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { if(("'$i -ge 920 -and $i -le 1035) -or ($i -ge 1540 -and $i -le 1585) -or ($i -ge 1740 -and $i -le 1785)){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 423ms:
 920:       );
 921:     });
 922:   });
 923: 
 924:   // -------------------------------------------------------------------------
 925:   // WS5.1 â€” chatThreads cross-tenant isolation (PR gate for shop #2)
 926:   // Verifies that the bare `isSignedIn()` read rule has been replaced with
 927:   // a tenant-scoped predicate (customerUid match OR isShopOperator(shopId)).
 928:   // -------------------------------------------------------------------------
 929: 
 930:   describe('WS5.1 â€” chatThreads cross-tenant isolation', () => {
 931:     test('shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)', async () => {
 932:       const db = ctxAsShopOperator('shop_1').firestore();
 933:       await assertFails(
 934:         db.collection('shops').doc('shop_0').collection('chatThreads').get(),
 935:       );
 936:     });
 937: 
 938:     test('shop_1 operator can read /shops/shop_1/chatThreads (own shop â€” no false positive)', async () => {
 939:       const db = ctxAsShopOperator('shop_1').firestore();
 940:       await assertSucceeds(
 941:         db.collection('shops').doc('shop_1').collection('chatThreads').get(),
 942:       );
 943:     });
 944: 
 945:     test('shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)', async () => {
 946:       // Simulates an anonymous customer (pre-OTP) who has no shopId token
 947:       // claim but whose UID matches the customerUid stored on the thread.
 948:       const uid = 'cust-shop_0-uid';
 949:       const db = testEnv
 950:         .authenticatedContext(uid, {
 951:           firebase: { sign_in_provider: 'anonymous' },
 952:           // Intentionally no shopId claim â€” anonymous users don't have it.
 953:         })
 954:         .firestore();
 955:       await assertSucceeds(
 956:         db
 957:           .collection('shops')
 958:           .doc('shop_0')
 959:           .collection('chatThreads')
 960:           .doc('thread-p1')
 961:           .get(),
 962:       );
 963:     });
 964:   });
 965: 
 966:   // -------------------------------------------------------------------------
 967:   // WS5.2 â€” decision_circles cross-tenant isolation (PR gate for shop #2)
 968:   // Verifies that the bare `isSignedIn()` read rule has been replaced with
 969:   // isShopMember(shopId), which checks the shopId token claim.
 970:   // -------------------------------------------------------------------------
 971: 
 972:   describe('WS5.2 â€” decision_circles cross-tenant isolation', () => {
 973:     test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
 974:       const db = ctxAsShopOperator('shop_1').firestore();
 975:       await assertFails(
 976:         db
 977:           .collection('shops')
 978:           .doc('shop_0')
 979:           .collection('decision_circles')
 980:           .get(),
 981:       );
 982:     });
 983: 
 984:     test('shop_1 operator can read /shops/shop_1/decision_circles (own shop â€” no false positive)', async () => {
 985:       const db = ctxAsShopOperator('shop_1').firestore();
 986:       await assertSucceeds(
 987:         db
 988:           .collection('shops')
 989:           .doc('shop_1')
 990:           .collection('decision_circles')
 991:           .get(),
 992:       );
 993:     });
 994:   });
 995: 
 996:   // -------------------------------------------------------------------------
 997:   // WS5.3 â€” /system/* reads restricted to isYugmaAdmin (PR gate for shop #2)
 998:   // Any bhaiya from any shop could previously read all of /system/* because
 999:   // the rule checked `callerRole() == 'bhaiya'` without requiring the
1000:   // yugmaAdmin custom claim. Now only Yugma Labs admins (claim yugmaAdmin==true)
1001:   // may client-read these docs. Cloud Functions use Admin SDK and are unaffected.
1002:   // -------------------------------------------------------------------------
1003: 
1004:   describe('WS5.3 â€” /system/* reads restricted to isYugmaAdmin', () => {
1005:     test('shop_1 operator cannot read /system/audit_results (bhaiya claim, not yugmaAdmin)', async () => {
1006:       const db = ctxAsShopOperator('shop_1').firestore();
1007:       await assertFails(
1008:         db.collection('system').doc('audit_results').get(),
1009:       );
1010:     });
1011: 
1012:     test('anonymous customer cannot read /system/audit_results', async () => {
1013:       const db = testEnv
1014:         .authenticatedContext('anon-cust-1', {
1015:           firebase: { sign_in_provider: 'anonymous' },
1016:           // No shopId, no yugmaAdmin â€” anonymous customers have neither.
1017:         })
1018:         .firestore();
1019:       await assertFails(
1020:         db.collection('system').doc('audit_results').get(),
1021:       );
1022:     });
1023:   });
1024: 
1025:   // -------------------------------------------------------------------------
1026:   // WS5.4 â€” multiTenantAudit missing-shopId detection
1027:   // The CF's violation-detection condition must flag docs whose shopId field
1028:   // is entirely absent (undefined), not only docs with a wrong shopId value.
1029:   // The scheduled CF is not directly invocable from the emulator context, so
1030:   // we verify the condition logic: once by running it against a seeded doc,
1031:   // once as a pure-logic regression to document the old-vs-new behaviour.
1032:   // -------------------------------------------------------------------------
1033: 
1034:   describe('WS5.4 â€” multiTenantAudit missing-shopId detection', () => {
1035:     test('doc without shopId field is flagged by the fixed audit condition', async () => {
1540:     });
1541:   });
1542: 
1543:   describe('Phase 1 â€” messages: cross-tenant create + thread membership', () => {
1544:     test('shop_1 operator cannot create message in shop_0 thread (cross-tenant)', async () => {
1545:       const db = ctxAsShopOperator('shop_1').firestore();
1546:       await assertFails(
1547:         db
1548:           .collection('shops')
1549:           .doc('shop_0')
1550:           .collection('chatThreads')
1551:           .doc('thread-p1')
1552:           .collection('messages')
1553:           .add({
1554:             authorUid: 'op-shop_1-owner',
1555:             text: 'Intruder message',
1556:             createdAt: new Date(),
1557:           }),
1558:       );
1559:     });
1560: 
1561:     test('non-member (wrong uid, same shop) cannot send message in a thread they do not own', async () => {
1562:       // stranger-uid has shopId:'shop_1' claim but is NOT thread-p1's customerUid
1563:       // and is not an operator (phone sign-in). Must be denied.
1564:       const db = testEnv
1565:         .authenticatedContext('stranger-uid', {
1566:           shopId: 'shop_1',
1567:           firebase: { sign_in_provider: 'phone' },
1568:         })
1569:         .firestore();
1570:       await assertFails(
1571:         db
1572:           .collection('shops')
1573:           .doc('shop_1')
1574:           .collection('chatThreads')
1575:           .doc('thread-p1')
1576:           .collection('messages')
1577:           .add({
1578:             authorUid: 'stranger-uid',
1579:             text: 'Sneaking in',
1580:             createdAt: new Date(),
1581:           }),
1582:       );
1583:     });
1584: 
1585:     test('thread owner can send message (no false positive)', async () => {
1740:               readByUids: [],
1741:               createdAt: new Date(),
1742:             });
1743:         }
1744:       });
1745:     });
1746: 
1747:     test('shop_1 operator cannot update readByUids on shop_0 message (cross-tenant)', async () => {
1748:       const db = ctxAsShopOperator('shop_1').firestore();
1749:       await assertFails(
1750:         db
1751:           .collection('shops')
1752:           .doc('shop_0')
1753:           .collection('chatThreads')
1754:           .doc('thread-p1')
1755:           .collection('messages')
1756:           .doc(MESSAGE_ID)
1757:           .update({ readByUids: ['op-shop_1-owner'] }),
1758:       );
1759:     });
1760: 
1761:     test('same-shop stranger (not thread owner, not operator) cannot update readByUids', async () => {
1762:       // stranger-uid has shopId:'shop_1' claim but is not thread-p1's customerUid
1763:       // and is not a shop operator (phone sign-in).
1764:       const db = testEnv
1765:         .authenticatedContext('stranger-uid', {
1766:           shopId: 'shop_1',
1767:           firebase: { sign_in_provider: 'phone' },
1768:         })
1769:         .firestore();
1770:       await assertFails(
1771:         db
1772:           .collection('shops')
1773:           .doc('shop_1')
1774:           .collection('chatThreads')
1775:           .doc('thread-p1')
1776:           .collection('messages')
1777:           .doc(MESSAGE_ID)
1778:           .update({ readByUids: ['stranger-uid'] }),
1779:       );
1780:     });
1781: 
1782:     test('thread owner (customerUid) can update readByUids (no false positive)', async () => {
1783:       const uid = 'cust-shop_1-uid';
1784:       const db = ctxAsCustomer('shop_1', uid).firestore();
1785:       await assertSucceeds(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path (Get-ChildItem -Recurse -File -Include *.dart,*.ts,*.tsx,*.js | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\build\\\\|\\\\dist\\\\|\\\\\\.dart_tool\\\\' } | Select-Object -ExpandProperty FullName) -Pattern \"applyCustomerCommitPatch|signInWithCredential|linkWithCredential|verifyPhone|PhoneAuth|phone\" | Select-Object -First 200 | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 10783ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:46: /// The authenticated user (anonymous or phone-verified).
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:4: // State machine: idle → enteringPhone → awaitingOtp → committing →
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:31: /// Customer is entering their phone number for OTP.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:32: enteringPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:37: /// Phone verified (or OTP skipped), now writing the commit transaction.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:52: this.phoneE164,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:60: /// Held between requestPhoneVerification → confirmPhoneVerification.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:63: /// Phone number the customer entered (E.164).
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:64: final String? phoneE164;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:75: String? phoneE164,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:82: phoneE164: phoneE164 ?? this.phoneE164,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:115: /// transitions to enteringPhone. Otherwise skips to committing.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:135: stage: CommitFlowStage.enteringPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:138: // Already phone-verified or OTP disabled — skip to commit.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:140: customerPhone: user.phoneNumber,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:146: /// Customer entered their phone number. Send the OTP.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:147: Future<void> sendOtp(String phoneE164) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:153: final result = await authProvider.requestPhoneVerification(phoneE164);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:158: phoneE164: phoneE164,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:165: phoneE164: phoneE164,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:170: /// Customer entered the OTP code. Verify via PhoneUpgradeCoordinator,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:176: current.phoneE164 == null) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:189: final coordinator = PhoneUpgradeCoordinator(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:195: final result = await coordinator.upgradeAnonymousToPhone(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:198: phoneE164: current.phoneE164!,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:203: name: AnalyticsEvents.authPhoneVerified,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:204: parameters: PhoneUpgradeAnalyticsParams.forResult(result),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:209: customerPhone: current.phoneE164,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:218: phoneE164: current.phoneE164,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:225: String? customerPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:232: phoneE164: current?.phoneE164 ?? customerPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:242: await projectRepo.applyCustomerCommitPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:245: customerPhone: customerPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:264: phoneE164: customerPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:272: phoneE164: customerPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:279: phoneE164: customerPhone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:313: AuthErrorCode.invalidPhoneNumber => 'invalidPhoneNumber',
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:41: final _phoneController = TextEditingController();
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:43: final _phoneFormKey = GlobalKey<FormState>();
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:48: _phoneController.dispose();
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:80: CommitFlowStage.enteringPhone => _buildPhoneInput(context, theme),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:231: // Stage: enteringPhone — Phone number input with bhaiya framing
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:234: Widget _buildPhoneInput(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:254: // Phone number field
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:256: key: _phoneFormKey,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:258: controller: _phoneController,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:259: keyboardType: TextInputType.phone,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:276: labelText: widget.strings.phoneInputLabel,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:311: if (!(_phoneFormKey.currentState?.validate() ?? false))
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:313: var raw = _phoneController.text.trim();
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:323: final phoneE164 = '+91$raw';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:324: controller.sendOtp(phoneE164);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:449: onPressed: isCoolingDown || flowState?.phoneE164 == null
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:451: : () => controller.sendOtp(flowState!.phoneE164!),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:98: /// Matches against customerDisplayName, customerPhone, or totalAmount.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:109: final phone = (p.customerPhone ?? '').toLowerCase();
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:112: phone.contains(query) ||
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:298: project.customerPhone ??
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:367: project.customerPhone ??
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:418: if (project.customerPhone != null) ...[
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:421: project.customerPhone!,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:128: keyboardType: TextInputType.phone),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\inventory_test.dart:655: isPhoneVerified: false,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\inventory_test.dart:706: isPhoneVerified: false,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\widget_test.dart:54: isPhoneVerified: false,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\widget_test.dart:498: isPhoneVerified: false,
C:\Alok\Business Projects\Almira-Project\functions\lib\aggregate_cost_attribution.js:8: //   - SMS usage: reads system/phone_auth_quota/shops/{shopId}
C:\Alok\Business Projects\Almira-Project\functions\lib\aggregate_cost_attribution.js:99: .doc('phone_auth_quota')
C:\Alok\Business Projects\Almira-Project\functions\lib\generate_wa_me_link.js:69: // phone number disclosure via unattested clients.
C:\Alok\Business Projects\Almira-Project\functions\lib\generate_wa_me_link.js:90: // Prevents cross-tenant phone number disclosure.
C:\Alok\Business Projects\Almira-Project\functions\lib\generate_wa_me_link.js:112: const phone = whatsappNumberE164.replace(/^\+/, '');
C:\Alok\Business Projects\Almira-Project\functions\lib\generate_wa_me_link.js:136: const url = `https://wa.me/${phone}?text=${encodeURIComponent(messageText)}`;
C:\Alok\Business Projects\Almira-Project\functions\lib\index.d.ts:5: export { phoneAuthQuotaMonitor } from './phone_auth_quota_monitor';
C:\Alok\Business Projects\Almira-Project\functions\lib\index.js:16: //   - phoneAuthQuotaMonitor (Sprint 5 R8 + WS6.2 per-shop — scheduled daily 10:00 IST)
C:\Alok\Business Projects\Almira-Project\functions\lib\index.js:58: exports.aggregateCostAttribution = exports.provisionNewShop = exports.generateWaMeLink = exports.mediaCostMonitor = exports.joinDecisionCircle = exports.multiTenantAudit = exports.phoneAuthQuotaMonitor = exports.shopDeactivationSweep = exports.sendUdhaarReminder = exports.triggerMarketingRebuild = exports.killSwitchOnBudgetAlert = void 0;
C:\Alok\Business Projects\Almira-Project\functions\lib\index.js:75: var phone_auth_quota_monitor_1 = require("./phone_auth_quota_monitor");
C:\Alok\Business Projects\Almira-Project\functions\lib\index.js:76: Object.defineProperty(exports, "phoneAuthQuotaMonitor", { enumerable: true, get: function () { return phone_auth_quota_monitor_1.phoneAuthQuotaMonitor; } });
C:\Alok\Business Projects\Almira-Project\functions\lib\join_decision_circle.js:184: // Legacy path (phone collision, no token): full account merge —
C:\Alok\Business Projects\Almira-Project\functions\lib\join_decision_circle.js:219: // Legacy path (phone collision, no token): full reassignment.
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.d.ts:1: export declare const phoneAuthQuotaMonitor: import("firebase-functions/v2/scheduler").ScheduleFunction;
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:3: // phoneAuthQuotaMonitor — Sprint 5 R8 + WS6.2 per-shop observability.
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:6: //   system/phone_auth_quota/shops/{shopId}
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:8: // successful confirmPhoneVerification call).
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:16: // Audit summary written to system/phone_auth_quota/{YYYY-MM}/checks/{auto-id}.
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:53: exports.phoneAuthQuotaMonitor = void 0;
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:57: const SYSTEM_UID = 'system_phone_auth_quota_monitor';
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:59: /// Firebase Phone Auth free tier cap per account per month.
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:65: exports.phoneAuthQuotaMonitor = (0, scheduler_1.onSchedule)({
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:74: v2_1.logger.info('phoneAuthQuotaMonitor: check started');
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:81: .doc('phone_auth_quota')
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:132: .doc('phone_auth_quota')
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:148: v2_1.logger.error('Failed to write phone auth quota audit entry', {
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:152: v2_1.logger.info('phoneAuthQuotaMonitor: check complete', {
C:\Alok\Business Projects\Almira-Project\functions\lib\phone_auth_quota_monitor.js:184: //# sourceMappingURL=phone_auth_quota_monitor.js.map
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:361: ownerPhone: '[purged]',
C:\Alok\Business Projects\Almira-Project\functions\src\aggregate_cost_attribution.ts:7: //   - SMS usage: reads system/phone_auth_quota/shops/{shopId}
C:\Alok\Business Projects\Almira-Project\functions\src\aggregate_cost_attribution.ts:88: .doc('phone_auth_quota')
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts:53: // phone number disclosure via unattested clients.
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts:79: // Prevents cross-tenant phone number disclosure.
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts:116: const phone = whatsappNumberE164.replace(/^\+/, '');
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts:145: const url = `https://wa.me/${phone}?text=${encodeURIComponent(messageText)}`;
C:\Alok\Business Projects\Almira-Project\functions\src\index.ts:15: //   - phoneAuthQuotaMonitor (Sprint 5 R8 + WS6.2 per-shop — scheduled daily 10:00 IST)
C:\Alok\Business Projects\Almira-Project\functions\src\index.ts:38: export { phoneAuthQuotaMonitor } from './phone_auth_quota_monitor';
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:205: // Legacy path (phone collision, no token): full account merge —
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:244: // Legacy path (phone collision, no token): full reassignment.
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:2: // phoneAuthQuotaMonitor — Sprint 5 R8 + WS6.2 per-shop observability.
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:5: //   system/phone_auth_quota/shops/{shopId}
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:7: // successful confirmPhoneVerification call).
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:15: // Audit summary written to system/phone_auth_quota/{YYYY-MM}/checks/{auto-id}.
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:23: const SYSTEM_UID = 'system_phone_auth_quota_monitor';
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:26: /// Firebase Phone Auth free tier cap per account per month.
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:41: export const phoneAuthQuotaMonitor = onSchedule(
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:53: logger.info('phoneAuthQuotaMonitor: check started');
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:62: .doc('phone_auth_quota')
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:119: .doc('phone_auth_quota')
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:134: logger.error('Failed to write phone auth quota audit entry', {
C:\Alok\Business Projects\Almira-Project\functions\src\phone_auth_quota_monitor.ts:139: logger.info('phoneAuthQuotaMonitor: check complete', {
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:398: ownerPhone: '[purged]',
C:\Alok\Business Projects\Almira-Project\functions\test\aggregate_cost_attribution.test.ts:70: if (docId === 'phone_auth_quota') {
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts:2: // phoneAuthQuotaMonitor tests — WS6.2 per-shop graduated response.
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts:61: if (docId === 'phone_auth_quota') {
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts:118: import './../src/phone_auth_quota_monitor';
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts:137: describe('phoneAuthQuotaMonitor (per-shop WS6.2)', () => {
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts:150: 'phoneAuthQuotaMonitor: check complete',
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts:190: updatedByUid: 'system_phone_auth_quota_monitor',
C:\Alok\Business Projects\Almira-Project\functions\test\phone_auth_quota_monitor.test.ts:278: 'Failed to write phone auth quota audit entry',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:25: /// Tier 1 — phone-verified. Required at the commit moment per C3.4.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:26: /// Maps to PRD `phoneVerified`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:27: phoneVerified,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:45: required this.isPhoneVerified,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:46: this.phoneNumber,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:49: this.phoneVerifiedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:52: /// Stable Firebase UID. Survives the anonymous → phone-verified upgrade
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:53: /// per SAD §4 Flow 1 (linkWithCredential preserves the UID).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:59: /// E.164 phone number, present once tier == phoneVerified.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:60: final String? phoneNumber;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:69: /// Note: an upgraded user has isAnonymous == false AND isPhoneVerified == true.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:72: /// True once a phone OTP has been confirmed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:73: final bool isPhoneVerified;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:76: final DateTime? phoneVerifiedAt;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:85: phoneNumber == other.phoneNumber &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:88: isPhoneVerified == other.isPhoneVerified;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:94: phoneNumber,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:97: isPhoneVerified,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:102: 'AppUser(uid: $uid, tier: $tier, phone: $phoneNumber, anon: $isAnonymous)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:105: /// Result of a phone verification request — opaque handle the caller must
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:106: /// pass back to [AuthProvider.confirmPhoneVerification] together with the
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:109: class PhoneVerificationResult {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:110: const PhoneVerificationResult({
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:122: /// Optional resend token (Firebase Phone Auth supports this).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:139: /// Phone number was malformed (failed E.164 check).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:140: invalidPhoneNumber,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:142: /// Phone-auth daily quota exhausted (Firebase 10k/mo or MSG91 budget cap).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:148: /// Account-already-in-use during anonymous → phone upgrade
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:152: /// Provider is already linked to the current user — e.g., a phone-verified
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:153: /// user calling `confirmPhoneVerification` again, or any duplicate linking
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:179: /// [AuthProvider.confirmPhoneVerification] when the underlying Firebase
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:182: /// phone-verified UID using the same already-validated credential.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:185: /// phone-verified account. Callers (PhoneUpgradeCoordinator) should:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:195: /// `linkWithCredential` call DID fail. The coordinator needs to know both
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:197: /// Returning a non-null result from `confirmPhoneVerification` would hide
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:203: /// implementation re-called `confirmPhoneVerification` on collision,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:206: /// the failed-link exception and call `signInWithCredential` with it —
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:218: /// The existing phone-verified AppUser the provider signed into as
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:242: ///   3. [requestPhoneVerification] never blocks longer than 30s without
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:244: ///   4. [confirmPhoneVerification] preserves the existing UID via
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:245: ///      linkWithCredential when called on an anonymous session.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:249: /// Currently authenticated user (anonymous, phone-verified, or Google).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:260: /// Tier 1, step 1 of 2: send the OTP code to the user's phone.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:262: /// Returns a [PhoneVerificationResult] the caller must hold and pass back
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:263: /// to [confirmPhoneVerification] together with the code the user types.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:266: ///   - [AuthErrorCode.invalidPhoneNumber]
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:269: Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:272: /// session to phone-verified.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:275: /// via `linkWithCredential` so the customer's draft Project, Decision
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:283: Future<AppUser> confirmPhoneVerification(String verificationId, String code);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:33: /// Email path uses [requestEmailMagicLink] not [requestPhoneVerification].
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:34: /// The phone path becomes a no-op — UI must skip the phone step entirely
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:37: Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:39: 'AuthProviderEmailMagicLink does not support phone verification. '
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:46: Future<AppUser> confirmPhoneVerification(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:51: 'AuthProviderEmailMagicLink.confirmPhoneVerification — see '
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:52: 'requestPhoneVerification comment. UI must use the email path.',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_factory.dart:25: /// Default — Firebase Phone Auth + Anonymous + Google.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:4: // Wraps `firebase_auth` and `google_sign_in`. Anonymous + Phone + Google are
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:25: /// [shopId]: when provided, a successful [confirmPhoneVerification] writes a
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:26: /// fire-and-forget increment to `system/phone_auth_quota/shops/{shopId}` so
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:82: // Tier 1 — Phone OTP (with anonymous → phone upgrade preserving UID)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:86: Future<PhoneVerificationResult> requestPhoneVerification(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:87: String phoneE164,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:89: if (!_isE164(phoneE164)) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:91: AuthErrorCode.invalidPhoneNumber,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:92: 'Phone number "$phoneE164" is not in E.164 format',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:96: final completer = Completer<PhoneVerificationResult>();
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:109: void safeComplete(PhoneVerificationResult result) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:122: await _auth.verifyPhoneNumber(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:123: phoneNumber: phoneE164,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:128: verificationCompleted: (fb.PhoneAuthCredential credential) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:140: PhoneVerificationResult(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:160: Future<AppUser> confirmPhoneVerification(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages'"\\lib_core\\lib\\src\\adapters\\auth_provider_firebase.dart | ForEach-Object { if("'$i -ge 1 -and $i -le 260){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }; $j=1; Get-Content apps'"\\customer_app\\lib\\features\\project\\commit_controller.dart | ForEach-Object { if("'$j -ge 100 -and $j -le 270){ '"'{0,4}: {1}' -f "'$j,$_ }; $j++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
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
 100: 
 101:   /// Remaining seconds before OTP can be re-sent. Zero means ready.
 102:   int get otpCooldownSeconds => _otpCooldownSeconds;
 103: 
 104:   @override
 105:   Future<CommitFlowState> build(String arg) async {
 106:     ref.onDispose(() {
 107:       _cooldownTimer?.cancel();
 108:     });
 109:     return const CommitFlowState(stage: CommitFlowStage.idle);
 110:   }
 111: 
 112:   String get _projectId => arg;
 113: 
 114:   /// Start the commit flow. If the customer is anonymous and OTP is enabled,
 115:   /// transitions to enteringPhone. Otherwise skips to committing.
 116:   Future<void> startCommit() async {
 117:     final authProvider = ref.read(authProviderInstanceProvider);
 118:     final user = authProvider.currentUser;
 119: 
 120:     if (user == null) {
 121:       state = AsyncData(const CommitFlowState(
 122:         stage: CommitFlowStage.error,
 123:         errorMessage: 'Not signed in',
 124:       ));
 125:       return;
 126:     }
 127: 
 128:     // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
 129:     // For Walking Skeleton, otpAtCommitEnabled defaults to true via
 130:     // RuntimeFeatureFlags.safeDefaults (no KillSwitchListener wired yet).
 131:     final needsOtp = user.isAnonymous;
 132: 
 133:     if (needsOtp) {
 134:       state = AsyncData(const CommitFlowState(
 135:         stage: CommitFlowStage.enteringPhone,
 136:       ));
 137:     } else {
 138:       // Already phone-verified or OTP disabled â€” skip to commit.
 139:       await _executeCommit(
 140:         customerPhone: user.phoneNumber,
 141:         customerDisplayName: user.displayName,
 142:       );
 143:     }
 144:   }
 145: 
 146:   /// Customer entered their phone number. Send the OTP.
 147:   Future<void> sendOtp(String phoneE164) async {
 148:     if (_otpCooldownSeconds > 0) return;
 149: 
 150:     final authProvider = ref.read(authProviderInstanceProvider);
 151: 
 152:     try {
 153:       final result = await authProvider.requestPhoneVerification(phoneE164);
 154:       _startCooldown();
 155:       state = AsyncData(CommitFlowState(
 156:         stage: CommitFlowStage.awaitingOtp,
 157:         verificationId: result.verificationId,
 158:         phoneE164: phoneE164,
 159:       ));
 160:     } on AuthException catch (e) {
 161:       _log.warning('OTP send failed: $e');
 162:       state = AsyncData(CommitFlowState(
 163:         stage: CommitFlowStage.error,
 164:         errorMessage: _mapAuthError(e),
 165:         phoneE164: phoneE164,
 166:       ));
 167:     }
 168:   }
 169: 
 170:   /// Customer entered the OTP code. Verify via PhoneUpgradeCoordinator,
 171:   /// then execute the commit transaction.
 172:   Future<void> verifyOtpAndCommit(String otpCode) async {
 173:     final current = state.valueOrNull;
 174:     if (current == null ||
 175:         current.verificationId == null ||
 176:         current.phoneE164 == null) {
 177:       return;
 178:     }
 179: 
 180:     state = AsyncData(current.copyWith(stage: CommitFlowStage.committing));
 181: 
 182:     final authProvider = ref.read(authProviderInstanceProvider);
 183:     final shopId = ref.read(shopIdProviderProvider).shopId;
 184:     final customerRepo = CustomerRepo(
 185:       firestore: FirebaseFirestore.instance,
 186:       shopIdProvider: ShopIdProvider(shopId),
 187:     );
 188: 
 189:     final coordinator = PhoneUpgradeCoordinator(
 190:       authProvider: authProvider,
 191:       customerRepo: customerRepo,
 192:     );
 193: 
 194:     try {
 195:       final result = await coordinator.upgradeAnonymousToPhone(
 196:         verificationId: current.verificationId!,
 197:         otpCode: otpCode,
 198:         phoneE164: current.phoneE164!,
 199:       );
 200: 
 201:       // Log analytics for the upgrade path.
 202:       Observability.analytics.logEvent(
 203:         name: AnalyticsEvents.authPhoneVerified,
 204:         parameters: PhoneUpgradeAnalyticsParams.forResult(result),
 205:       );
 206: 
 207:       // Now execute the commit transaction.
 208:       await _executeCommit(
 209:         customerPhone: current.phoneE164,
 210:         customerDisplayName: result.user.displayName,
 211:       );
 212:     } on AuthException catch (e) {
 213:       _log.warning('OTP verify failed: $e');
 214:       state = AsyncData(CommitFlowState(
 215:         stage: CommitFlowStage.error,
 216:         errorMessage: _mapAuthError(e),
 217:         verificationId: current.verificationId,
 218:         phoneE164: current.phoneE164,
 219:       ));
 220:     }
 221:   }
 222: 
 223:   /// Execute the Firestore commit transaction via ProjectRepo.
 224:   Future<void> _executeCommit({
 225:     String? customerPhone,
 226:     String? customerDisplayName,
 227:   }) async {
 228:     final current = state.valueOrNull;
 229:     state = AsyncData(CommitFlowState(
 230:       stage: CommitFlowStage.committing,
 231:       verificationId: current?.verificationId,
 232:       phoneE164: current?.phoneE164 ?? customerPhone,
 233:     ));
 234: 
 235:     final shopId = ref.read(shopIdProviderProvider).shopId;
 236:     final projectRepo = ProjectRepo(
 237:       firestore: FirebaseFirestore.instance,
 238:       shopIdProvider: ShopIdProvider(shopId),
 239:     );
 240: 
 241:     try {
 242:       await projectRepo.applyCustomerCommitPatch(
 243:         _projectId,
 244:         ProjectCustomerCommitPatch(
 245:           customerPhone: customerPhone,
 246:           customerDisplayName: customerDisplayName,
 247:         ),
 248:       );
 249: 
 250:       // Read the committed project for the confirmation screen.
 251:       // If this read fails, the commit still succeeded â€” show confirmation
 252:       // with whatever data we have.
 253:       Project? committed;
 254:       try {
 255:         committed = await projectRepo.getById(_projectId);
 256:       } on Exception catch (e) {
 257:         _log.warning('post-commit read failed (commit succeeded): $e');
 258:       }
 259: 
 260:       _log.info('project committed: $_projectId');
 261: 
 262:       state = AsyncData(CommitFlowState(
 263:         stage: CommitFlowStage.committed,
 264:         phoneE164: customerPhone,
 265:         committedProject: committed,
 266:       ));
 267:     } on ProjectRepoException catch (e) {
 268:       _log.warning('commit transaction failed: $e');
 269:       state = AsyncData(CommitFlowState(
 270:         stage: CommitFlowStage.error,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages'"\\lib_core\\lib\\src\\adapters\\auth_provider_firebase.dart | ForEach-Object { if("'$i -ge 260 -and $i -le 420){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 413ms:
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
 361:   // ---------------------------------------------------------------------------
 362: 
 363:   /// Fire-and-forget increment of `system/phone_auth_quota/shops/{shopId}`
 364:   /// field `smsCount_{YYYY-MM}`. Called after every successful OTP verification.
 365:   /// Errors are logged but never rethrow â€” the auth flow must not fail due to
 366:   /// an observability write.
 367:   void _incrementPerShopSmsCounter() {
 368:     final db = _firestore;
 369:     final shopId = _shopId;
 370:     if (db == null || shopId == null || shopId.isEmpty) return;
 371: 
 372:     final now = DateTime.now().toUtc();
 373:     final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
 374: 
 375:     db
 376:         .collection('system')
 377:         .doc('phone_auth_quota')
 378:         .collection('shops')
 379:         .doc(shopId)
 380:         .set(
 381:       {
 382:         'smsCount_$monthKey': FieldValue.increment(1),
 383:         'shopId': shopId,
 384:         'lastUpdatedAt': FieldValue.serverTimestamp(),
 385:       },
 386:       SetOptions(merge: true),
 387:     ).then((_) {
 388:       _log.fine('Per-shop SMS counter incremented: $shopId/$monthKey');
 389:     }).catchError((Object err) {
 390:       _log.warning(
 391:         'Failed to increment per-shop SMS counter for $shopId: $err',
 392:       );
 393:     });
 394:   }
 395: 
 396:   // ---------------------------------------------------------------------------
 397:   // Helpers
 398:   // ---------------------------------------------------------------------------
 399: 
 400:   // India-primary pattern: +91 followed by a 10-digit mobile starting with
 401:   // 6/7/8/9 (India's mobile number block per TRAI numbering plan). This is
 402:   // the v1 target market â€” Sunil Trading Company is in Ayodhya and every
 403:   // expected customer has an Indian phone number.
 404:   static final RegExp _indiaMobilePattern = RegExp(r'^\+91[6-9]\d{9}$');
 405: 
 406:   // Permissive fallback for E.164 globally. Accepts 7-15 total digits after
 407:   // the + per the E.164 standard. Used only if `_indiaMobilePattern` rejects
 408:   // the input AND the caller passes an explicit non-IN phone number in a
 409:   // future multi-country v1.5+ scenario. For Sprint 2 the India pattern
 410:   // is what matters.
 411:   static final RegExp _e164FallbackPattern = RegExp(r'^\+[1-9]\d{6,14}$');
 412: 
 413:   /// Validate an E.164 phone number. Indian numbers (+91) are validated
 414:   /// strictly against the TRAI mobile block (10 digits starting with
 415:   /// 6/7/8/9). Other countries fall back to the general E.164 shape.
 416:   /// Tightened per Sprint 2.1 code review finding C5 (was permissive E.164
 417:   /// only, which accepted malformed Indian numbers like `+919`).
 418:   static bool _isE164(String phone) {
 419:     if (phone.startsWith('+91')) {
 420:       return _indiaMobilePattern.hasMatch(phone);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages'"\\lib_core\\lib\\src\\adapters\\auth_provider_firebase.dart | ForEach-Object { if("'$i -ge 420 -and $i -le 520){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 394ms:
 420:       return _indiaMobilePattern.hasMatch(phone);
 421:     }
 422:     return _e164FallbackPattern.hasMatch(phone);
 423:   }
 424: 
 425:   AppUser? _toAppUser(fb.User? user) {
 426:     if (user == null) return null;
 427: 
 428:     final tier = _resolveTier(user);
 429:     return AppUser(
 430:       uid: user.uid,
 431:       tier: tier,
 432:       isAnonymous: user.isAnonymous,
 433:       isPhoneVerified: user.phoneNumber != null && user.phoneNumber!.isNotEmpty,
 434:       phoneNumber: user.phoneNumber,
 435:       email: user.email,
 436:       displayName: user.displayName,
 437:       phoneVerifiedAt: user.metadata.lastSignInTime,
 438:     );
 439:   }
 440: 
 441:   AuthTier _resolveTier(fb.User user) {
 442:     if (user.providerData
 443:         .any((p) => p.providerId == fb.GoogleAuthProvider.PROVIDER_ID)) {
 444:       return AuthTier.googleOperator;
 445:     }
 446:     if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
 447:       return AuthTier.phoneVerified;
 448:     }
 449:     if (user.isAnonymous) {
 450:       return AuthTier.anonymous;
 451:     }
 452:     return AuthTier.signedOut;
 453:   }
 454: 
 455:   AuthException _normalize(fb.FirebaseAuthException e) {
 456:     switch (e.code) {
 457:       case 'invalid-verification-code':
 458:         return AuthException(AuthErrorCode.invalidCode, e.message ?? '', e);
 459:       case 'session-expired':
 460:       case 'expired-action-code':
 461:         return AuthException(AuthErrorCode.codeExpired, e.message ?? '', e);
 462:       case 'invalid-phone-number':
 463:         return AuthException(
 464:             AuthErrorCode.invalidPhoneNumber, e.message ?? '', e);
 465:       case 'quota-exceeded':
 466:       case 'too-many-requests':
 467:         return AuthException(AuthErrorCode.quotaExhausted, e.message ?? '', e);
 468:       case 'network-request-failed':
 469:         return AuthException(AuthErrorCode.network, e.message ?? '', e);
 470:       case 'credential-already-in-use':
 471:       case 'account-exists-with-different-credential':
 472:         return AuthException(
 473:             AuthErrorCode.credentialAlreadyInUse, e.message ?? '', e);
 474:       // Sprint 2.1 code review finding C12: distinguish benign duplicate
 475:       // linking (same user already has this provider) from the real
 476:       // collision merger path (different user has this credential).
 477:       case 'provider-already-linked':
 478:         return AuthException(
 479:             AuthErrorCode.providerAlreadyLinked, e.message ?? '', e);
 480:       default:
 481:         _log.warning(
 482:             'Unmapped FirebaseAuthException: ${e.code} â€” ${e.message}');
 483:         return AuthException(AuthErrorCode.unknown, e.message ?? e.code, e);
 484:     }
 485:   }
 486: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { if("'$i -ge 1040 -and $i -le 1185){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:
1040:           .doc('shop_1')
1041:           .collection('udhaarLedger')
1042:           .doc('udh-missing-shopid')
1043:           .set({
1044:             customerId: 'cust-x',
1045:             recordedAmount: 5000,
1046:             runningBalance: 5000,
1047:             // shopId intentionally omitted â€” the silent-bug scenario
1048:           });
1049:       });
1050: 
1051:       const violations: string[] = [];
1052:       await testEnv.withSecurityRulesDisabled(async (ctx) => {
1053:         const snap = await ctx
1054:           .firestore()
1055:           .collection('shops')
1056:           .doc('shop_1')
1057:           .collection('udhaarLedger')
1058:           .get();
1059: 
1060:         const shopId = 'shop_1';
1061:         for (const doc of snap.docs) {
1062:           const data = doc.data();
1063:           // Fixed condition: undefined !== shopId â†’ violation flagged
1064:           if (data.shopId !== shopId) {
1065:             violations.push(doc.id);
1066:           }
1067:         }
1068:       });
1069: 
1070:       expect(violations).toContain('udh-missing-shopid');
1071:     });
1072: 
1073:     test('old broken condition silently misses docs with no shopId field', () => {
1074:       // Pure logic regression â€” no emulator I/O needed.
1075:       const data: Record<string, unknown> = {
1076:         customerId: 'cust-x',
1077:         recordedAmount: 5000,
1078:         runningBalance: 5000,
1079:         // shopId absent â†’ data.shopId === undefined
1080:       };
1081:       const shopId = 'shop_1';
1082: 
1083:       const brokenCondition =
1084:         data.shopId !== undefined && data.shopId !== shopId;
1085:       const fixedCondition = data.shopId !== shopId;
1086: 
1087:       expect(brokenCondition).toBe(false); // bug: violation silently missed
1088:       expect(fixedCondition).toBe(true);   // fix: violation correctly detected
1089:     });
1090:   });
1091: 
1092:   // -------------------------------------------------------------------------
1093:   // WS5.5 â€” 3-way isolation (shop_2 operator cannot read shop_0 or shop_1)
1094:   // Verifies that cross-tenant denial is not a 2-shop coincidence but holds
1095:   // for any N-th tenant. shop_2 is seeded identically to shop_0/shop_1 in
1096:   // beforeEach so all private subcollections have at least one document.
1097:   // -------------------------------------------------------------------------
1098: 
1099:   describe('WS5.5 â€” 3-way isolation (shop_2 â†’ shop_0 and shop_1)', () => {
1100:     test.each(PRIVATE_SUB_COLLECTIONS)(
1101:       'shop_2 operator cannot read /shops/shop_0/%s',
1102:       async (collection) => {
1103:         const db = ctxAsShopOperator('shop_2').firestore();
1104:         await assertFails(
1105:           db.collection('shops').doc('shop_0').collection(collection).get(),
1106:         );
1107:       },
1108:     );
1109: 
1110:     test.each(PRIVATE_SUB_COLLECTIONS)(
1111:       'shop_2 operator cannot read /shops/shop_1/%s',
1112:       async (collection) => {
1113:         const db = ctxAsShopOperator('shop_2').firestore();
1114:         await assertFails(
1115:           db.collection('shops').doc('shop_1').collection(collection).get(),
1116:         );
1117:       },
1118:     );
1119: 
1120:     test('shop_2 operator can read own /shops/shop_2 doc (no false positive)', async () => {
1121:       const db = ctxAsShopOperator('shop_2').firestore();
1122:       await assertSucceeds(db.collection('shops').doc('shop_2').get());
1123:     });
1124:   });
1125: 
1126:   // -------------------------------------------------------------------------
1127:   // Phase 1 â€” cross-tenant write hardening
1128:   // These tests are RED against the pre-Phase-1 rules. Each asserts a write
1129:   // that must be denied but was previously allowed due to missing guards.
1130:   // -------------------------------------------------------------------------
1131: 
1132:   describe('Phase 1 â€” projects: cross-tenant create + ownership immutability', () => {
1133:     test('shop_1 operator cannot create project under shop_0 (missing callerShopId check)', async () => {
1134:       // shop_1 op has shopId:'shop_1' claim â€” they must not be able to write
1135:       // into another shop's projects namespace even by setting shopId in data.
1136:       const db = ctxAsShopOperator('shop_1').firestore();
1137:       await assertFails(
1138:         db.collection('shops').doc('shop_0').collection('projects').add({
1139:           shopId: 'shop_0',
1140:           customerUid: 'op-shop_1-owner',
1141:           state: 'draft',
1142:           totalAmount: 0,
1143:           amountReceivedByShop: 0,
1144:           lineItems: [],
1145:           createdAt: new Date(),
1146:         }),
1147:       );
1148:     });
1149: 
1150:     test('operator cannot mutate shopId on own project (ownership immutability)', async () => {
1151:       const db = ctxAsShopOperator('shop_0').firestore();
1152:       await assertFails(
1153:         db
1154:           .collection('shops')
1155:           .doc('shop_0')
1156:           .collection('projects')
1157:           .doc('proj-seed')
1158:           .update({ shopId: 'shop_1', updatedAt: new Date() }),
1159:       );
1160:     });
1161: 
1162:     test('operator cannot mutate customerUid on own project (ownership immutability)', async () => {
1163:       const db = ctxAsShopOperator('shop_0').firestore();
1164:       await assertFails(
1165:         db
1166:           .collection('shops')
1167:           .doc('shop_0')
1168:           .collection('projects')
1169:           .doc('proj-seed')
1170:           .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
1171:       );
1172:     });
1173: 
1174:     // -------------------------------------------------------------------------
1175:     // Phase 5B â€” /projects create identity + money-state allowlist
1176:     //
1177:     // Adds three negative tests (customerId mismatch, amountReceivedByShop
1178:     // pre-pollution, settlement-field pre-set) and two green-path tests
1179:     // (amountReceivedByShop == 0 minimal body, full ProjectRepo.createDraft
1180:     // body â€” guards against the rule accidentally rejecting the live customer
1181:     // flow). See docs/superpowers/plans/2026-05-01-enterprise-hardening-...
1182:     // -------------------------------------------------------------------------
1183: 
1184:     test('Phase 5B â€” project create rejects customerId mismatch', async () => {
1185:       const ctx = testEnv.authenticatedContext('alice', {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern \"cannot create.*project|create project\" | ForEach-Object { '{0}: {1}' -f "'$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 376ms:
1133: test('shop_1 operator cannot create project under shop_0 (missing callerShopId check)', async () => {
1280: test('Phase 5B r2/r4 (Codex r1 #1, narrowed by r4) — Google-signed user without shopId claim cannot create project (operator pre-claim window)', async () => {
1317: test('Phase 5B r3 (Codex r2 #1) — anonymous user cannot create project when shop is deactivating', async () => {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'firebase --version' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:03:17.905247Z ERROR codex_core::tools::router: error=Exit code: 1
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

 exited 1 in 764ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path .).Path + '"'\\.tmp-config'; firebase --version" in C:\Alok\Business Projects\Almira-Project
 succeeded in 825ms:
15.8.0

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Name firebase.json,.firebaserc,firestore.indexes.json 2>$null; if(Test-Path firebase.json){Get-Content firebase.json -Raw}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 375ms:
firebase.json
.firebaserc
firestore.indexes.json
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Resolve-Path .).Path + '"'\\.tmp-config'; firebase emulators:exec --only firestore \"cd tools && npm run test:rules\"" in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:03:34.146026Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.4 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:3480) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2405ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:3480) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path (Get-ChildItem -Recurse -File -Include *.dart,*.ts,*.tsx,*.js | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\build\\\\|\\\\dist\\\\|\\\\lib\\\\|\\\\generated\\\\' } | Select-Object -ExpandProperty FullName) -Pattern \"collection\\('projects'\\)|collection\\(\\\"projects\\\"\\)|/projects|projects'\\)\" | Select-Object -First 300 | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:03:52.820735Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 9.9 seconds
Output:
Select-String : A positional parameter cannot be found that accepts argument 'projects\\)|/projects|projects'\)'.
At line:2 char:1
+ Select-String -Path (Get-ChildItem -Recurse -File -Include *.dart,*.t ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 9851ms:
Select-String : A positional parameter cannot be found that accepts argument 'projects\\)|/projects|projects'\)'.
At line:2 char:1
+ Select-String -Path (Get-ChildItem -Recurse -File -Include *.dart,*.t ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$files = Get-ChildItem -Recurse -File -Include *.dart,*.ts,*.tsx,*.js | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\build\\\\|\\\\dist\\\\|\\\\lib\\\\|\\\\generated\\\\|\\.g\\.dart"'$|'"\\.freezed\\.dart"'$'"' } | Select-Object -ExpandProperty FullName; Select-String -Path "'$files -Pattern "collection'"\\(['\\\"]projects['\\\"]\\)|projects/|/projects|collectionGroup\\(['\\\"]projects['\\\"]\\)\" | Select-Object -First 300 | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:03:58.410683Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
At line:2 char:368
+ ... ]\)|projects/|/projects|collectionGroup\(['\"]projects['\"]\)" | Sele ...
+                                                                 ~
Unexpected token ')' in expression or statement.
At line:2 char:369
+ ... jects['\"]\)" | Select-Object -First 300 | ForEach-Object { '{0}:{1}: ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
The string is missing the terminator: ".
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : UnexpectedToken
 

 exited 1 in 397ms:
At line:2 char:368
+ ... ]\)|projects/|/projects|collectionGroup\(['\"]projects['\"]\)" | Sele ...
+                                                                 ~
Unexpected token ')' in expression or statement.
At line:2 char:369
+ ... jects['\"]\)" | Select-Object -First 300 | ForEach-Object { '{0}:{1}: ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
The string is missing the terminator: ".
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : UnexpectedToken
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$files = Get-ChildItem -Recurse -File -Include *.dart,*.ts,*.tsx,*.js | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\build\\\\|\\\\dist\\\\|\\\\lib\\\\|\\\\generated\\\\|\\.g\\.dart"'$|'"\\.freezed\\.dart"'$'"' } | Select-Object -ExpandProperty FullName
"'$pattern = '"'collection\\([''\\\"]projects[''\\\"]\\)|projects/|/projects|collectionGroup\\([''\\\"]projects[''\\\"]\\)'
Select-String -Path "'$files -Pattern $pattern | Select-Object -First 300 | ForEach-Object { '"'{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 9892ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:35: firestore.collection('shops').doc(_shopId).collection('projects');
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:50: .collection('projects')
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:118: .collection('projects')
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:249: .collection('projects')
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:251: .collection('projects')
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:51: await firestore.doc('shops/$shopId/projects/$projectId').set(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:170: await firestore.doc('shops/$shopId/projects/$longProjectId').set(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:34: firestore.collection('shops').doc(shopId).collection('projects');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:300: .collection('projects')
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:321: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:159: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:738: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:761: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:779: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:794: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:814: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1138: db.collection('shops').doc('shop_0').collection('projects').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1156: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1168: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1175: // Phase 5B — /projects create identity + money-state allowlist
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1190: db.doc('shops/shop_1/projects/p1').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1214: db.doc('shops/shop_1/projects/p2').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1241: db.doc('shops/shop_1/projects/p2b').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1265: db.doc('shops/shop_1/projects/p3').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1290: // /projects, /chatThreads, /decision_circles.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1299: db.doc('shops/shop_1/projects/p-noclaim').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1319: // anonymous caller could create /projects under a shop whose
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1330: db.doc('shops/shop_2/projects/p-frozen').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1350: // anonymous /projects create; without the isPhoneVerified() gate
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1362: .doc('shops/shop_1/projects/p-anon-commit')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1384: db.doc('shops/shop_1/projects/p-anon-commit').update({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1409: db.doc('shops/shop_1/projects/p-returning').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1436: db.doc('shops/shop_1/projects/p4').set({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1890: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1915: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1934: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1953: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1972: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1995: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2007: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2022: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2034: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2046: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2065: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2077: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2097: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2133: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2159: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2174: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2191: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2206: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2225: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2240: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2256: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2277: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2296: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2314: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2331: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2354: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2376: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2404: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2420: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2437: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2459: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2480: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2501: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2520: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2541: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2562: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2584: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2609: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2628: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2647: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2666: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2686: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2706: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2726: .collection('projects')
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:184: // 6. /shops/{shopId}/projects/{projId}
C:\Alok\Business Projects\Almira-Project\tools\src\seed_synthetic_shop_0.ts:187: batch.set(shopRef.collection('projects').doc('proj-1'), {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern \"committed|committedAt|state: 'committed'|state: \\\"committed\\\"\" | ForEach-Object { '{0}: {1}' -f "'$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:04:32.425764Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
Select-String : A positional parameter cannot be found that accepts argument 'committed\'.
At line:2 char:1
+ Select-String -Path tools\src\cross_tenant_integrity.test.ts -Pattern ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 433ms:
Select-String : A positional parameter cannot be found that accepts argument 'committed\'.
At line:2 char:1
+ Select-String -Path tools\src\cross_tenant_integrity.test.ts -Pattern ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern 'committed|committedAt' | Select-Object -First 200 | ForEach-Object { '{0}: {1}' -f "'$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 403ms:
1352: // draft -> committed via REST and bypass the OTP step that
1385: state: 'committed',
1386: committedAt: new Date(),
1875: // Committed/paid/delivering projects must not accept customer line-item edits
1925: test('customer cannot update lineItems/totalAmount on own committed project', async () => {
1928: await seedCustomerProject(shopId, 'p-li-committed', 'committed');
1935: .doc('p-li-committed')
1985: // + committed→draft revert transition
2047: .doc('p2-committed')
2050: projectId: 'p2-committed',
2053: state: 'committed',
2066: .doc('p2-committed')
2071: test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
2084: state: 'committed',
2087: committedAt: new Date(),
2101: committedAt: null,
2153: await seedCustomerProject(shopId, 'p3-paid', 'committed');
2168: await seedCustomerProject(shopId, 'p3-deliver', 'committed');
2183: await seedCustomerProject(shopId, 'p3-close', 'committed', {
2219: await seedCustomerProject(shopId, 'p3-arc', 'committed');
2234: await seedCustomerProject(shopId, 'p3-pa', 'committed');
2246: test('customer CAN move committed → awaiting_verification (UPI claim)',
2250: await seedCustomerProject(shopId, 'p3-upi', 'committed');
2267: test('customer COD: paymentMethod-only update succeeds while in committed',
2271: await seedCustomerProject(shopId, 'p3-cod', 'committed');
2287: // committed → awaiting_verification transition.
2290: await seedCustomerProject(shopId, 'p3-cod-upi', 'committed');
2367: test('customer price acceptance: committed → negotiating REJECTED', async () => {
2370: await seedCustomerProject(shopId, 'p3-price-committed', 'committed');
2377: .doc('p3-price-committed')
2410: test('customer cannot mutate customerVpa same-state on committed project',
2414: await seedCustomerProject(shopId, 'p3-vpa-committed', 'committed');
2421: .doc('p3-vpa-committed')
2428: test('committed → awaiting_verification cannot mutate lineItems', async () => {
2431: await seedCustomerProject(shopId, 'p3-av-li', 'committed');
2450: test('committed → awaiting_verification cannot mutate totalAmount', async () => {
2453: await seedCustomerProject(shopId, 'p3-av-total', 'committed');
2470: test('committed → awaiting_verification SUCCEEDS with paymentMethod + customerVpa only',
2474: await seedCustomerProject(shopId, 'p3-av-min', 'committed');
2491: test('committed → awaiting_verification REJECTED if paymentMethod is cod',
2495: await seedCustomerProject(shopId, 'p3-av-cod', 'committed');
2511: test('draft → committed cannot mutate paymentMethod', async () => {
2523: state: 'committed',
2532: test('draft → committed cannot mutate customerVpa', async () => {
2544: state: 'committed',
2552: test('draft → committed cannot mutate lineItems (server-authoritative on commit)',
2565: state: 'committed',
2574: test('draft → committed SUCCEEDS with the commit-branch allowlist exactly',
2587: state: 'committed',
2591: committedAt: new Date(),
2597: test('committed → cancelled cannot mutate lineItems', async () => {
2601: await seedCustomerProject(shopId, 'p3-x-li', 'committed', {
2619: test('committed → cancelled cannot mutate totalAmount', async () => {
2622: await seedCustomerProject(shopId, 'p3-x-total', 'committed');
2638: test('committed → cancelled cannot mutate paymentMethod', async () => {
2641: await seedCustomerProject(shopId, 'p3-x-pm', 'committed');
2680: await seedCustomerProject(shopId, 'p3-op-paid-bad', 'committed');
2700: await seedCustomerProject(shopId, 'p3-op-paid-ok', 'committed');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { if("'$i -ge 2500 -and $i -le 2600){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 401ms:
2500:           .doc(shopId)
2501:           .collection('projects')
2502:           .doc('p3-av-cod')
2503:           .update({
2504:             state: 'awaiting_verification',
2505:             paymentMethod: 'cod',
2506:             updatedAt: new Date(),
2507:           }),
2508:       );
2509:     });
2510: 
2511:     test('draft â†’ committed cannot mutate paymentMethod', async () => {
2512:       const shopId = 'shop_1';
2513:       const uid = `cust-${shopId}-uid`;
2514:       await seedCustomerProject(shopId, 'p3-c-pm', 'draft');
2515:       const db = ctxAsCustomer(shopId, uid).firestore();
2516:       await assertFails(
2517:         db
2518:           .collection('shops')
2519:           .doc(shopId)
2520:           .collection('projects')
2521:           .doc('p3-c-pm')
2522:           .update({
2523:             state: 'committed',
2524:             totalAmount: 15000,
2525:             customerPhone: '+919876543210',
2526:             paymentMethod: 'upi', // smuggled â€” not in commit branch allowlist
2527:             updatedAt: new Date(),
2528:           }),
2529:       );
2530:     });
2531: 
2532:     test('draft â†’ committed cannot mutate customerVpa', async () => {
2533:       const shopId = 'shop_1';
2534:       const uid = `cust-${shopId}-uid`;
2535:       await seedCustomerProject(shopId, 'p3-c-vpa', 'draft');
2536:       const db = ctxAsCustomer(shopId, uid).firestore();
2537:       await assertFails(
2538:         db
2539:           .collection('shops')
2540:           .doc(shopId)
2541:           .collection('projects')
2542:           .doc('p3-c-vpa')
2543:           .update({
2544:             state: 'committed',
2545:             totalAmount: 15000,
2546:             customerVpa: 'sunita@okicici', // smuggled
2547:             updatedAt: new Date(),
2548:           }),
2549:       );
2550:     });
2551: 
2552:     test('draft â†’ committed cannot mutate lineItems (server-authoritative on commit)',
2553:         async () => {
2554:       const shopId = 'shop_1';
2555:       const uid = `cust-${shopId}-uid`;
2556:       await seedCustomerProject(shopId, 'p3-c-li', 'draft');
2557:       const db = ctxAsCustomer(shopId, uid).firestore();
2558:       await assertFails(
2559:         db
2560:           .collection('shops')
2561:           .doc(shopId)
2562:           .collection('projects')
2563:           .doc('p3-c-li')
2564:           .update({
2565:             state: 'committed',
2566:             lineItems: [{ lineItemId: 'l1', skuId: 's1', quantity: 1, unitPriceInr: 1 }],
2567:             totalAmount: 1,
2568:             customerPhone: '+919876543210',
2569:             updatedAt: new Date(),
2570:           }),
2571:       );
2572:     });
2573: 
2574:     test('draft â†’ committed SUCCEEDS with the commit-branch allowlist exactly',
2575:         async () => {
2576:       const shopId = 'shop_1';
2577:       const uid = `cust-${shopId}-uid`;
2578:       await seedCustomerProject(shopId, 'p3-c-ok', 'draft');
2579:       const db = ctxAsCustomer(shopId, uid).firestore();
2580:       await assertSucceeds(
2581:         db
2582:           .collection('shops')
2583:           .doc(shopId)
2584:           .collection('projects')
2585:           .doc('p3-c-ok')
2586:           .update({
2587:             state: 'committed',
2588:             totalAmount: 15000,
2589:             customerPhone: '+919876543210',
2590:             customerDisplayName: 'Sunita',
2591:             committedAt: new Date(),
2592:             updatedAt: new Date(),
2593:           }),
2594:       );
2595:     });
2596: 
2597:     test('committed â†’ cancelled cannot mutate lineItems', async () => {
2598:       const shopId = 'shop_1';
2599:       const uid = `cust-${shopId}-uid`;
2600:       // Seed a non-empty lineItems so the smuggled update is a real diff.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content functions'"\\src\\join_decision_circle.ts | ForEach-Object { if("'$i -ge 1 -and $i -le 320){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:
   1: // =============================================================================
   2: // joinDecisionCircle â€” Sprint 4, multi-device Decision Circle merge.
   3: //
   4: // HTTPS Callable (onCall). Migrates a customer from one Decision Circle
   5: // identity to another within a shop. This covers the scenario where a
   6: // family member (e.g. bhabhi) who was browsing on a separate device wants
   7: // to merge into an existing customer's Decision Circle.
   8: //
   9: // Input: { sourceUid, destUid, shopId }
  10: // Auth: caller must be sourceUid or an operator.
  11: // Behavior: Firestore transaction to atomically:
  12: //   1. Migrate Decision Circle membership document
  13: //   2. Reassign Project.customerUid from source â†’ dest
  14: //   3. Update ChatThread.participantUids arrays
  15: // Returns: { success: true }
  16: // =============================================================================
  17: 
  18: import * as admin from 'firebase-admin';
  19: import { onCall, HttpsError } from 'firebase-functions/v2/https';
  20: import { logger } from 'firebase-functions/v2';
  21: 
  22: import { verifyJoinToken, JoinTokenPayload } from './lib/hmac_join_token';
  23: 
  24: /// Audit trail constants.
  25: const AUDIT_COLLECTION = 'system';
  26: const AUDIT_DOC_ID = 'decision_circle_joins';
  27: const AUDIT_HISTORY_SUBCOLLECTION = 'history';
  28: const SYSTEM_UID = 'system_join_decision_circle';
  29: 
  30: /// Firestore batch size limit.
  31: const BATCH_SIZE = 500;
  32: 
  33: interface JoinDecisionCircleRequest {
  34:   sourceUid: string;
  35:   destUid: string;
  36:   shopId: string;
  37:   /**
  38:    * Optional (Â§15.1.A / ADR-009 v1.0.3 + Codex P1-1 backwards-compat).
  39:    * HMAC-SHA256 token minted by `generateWaMeLink`. When present and valid,
  40:    * the token-verified path runs (existing behavior). When absent, falls back
  41:    * to legacy SEC001 caller-uid-or-role check with a structured warning.
  42:    * Will be required once `joinDecisionCircle_enabled` ships in Sprint 5-6.
  43:    */
  44:   joinToken?: string;
  45: }
  46: 
  47: export const joinDecisionCircle = onCall(
  48:   {
  49:     region: 'asia-south1',
  50:     memory: '256MiB',
  51:     timeoutSeconds: 30,
  52:     // Â§15.1.C â€” server-side App Check enforcement. Rejects calls that
  53:     // arrive without a valid App Check token; pairs with the client-side
  54:     // FirebaseAppCheck.activate() in customer_app/shopkeeper_app main.dart.
  55:     // Debug provider tokens are accepted in non-release builds.
  56:     enforceAppCheck: true,
  57:     // Â§15.1.A â€” HMAC join token verification. Wired via Firebase Secret
  58:     // Manager: set with `firebase functions:secrets:set
  59:     // JOIN_TOKEN_HMAC_SECRET` per docs/runbook/staging-setup.md.
  60:     secrets: ['JOIN_TOKEN_HMAC_SECRET'],
  61:   },
  62:   async (request) => {
  63:     // â”€â”€ Auth check â”€â”€
  64:     if (!request.auth) {
  65:       throw new HttpsError('unauthenticated', 'Authentication required.');
  66:     }
  67: 
  68:     const data = request.data as JoinDecisionCircleRequest;
  69: 
  70:     // â”€â”€ Input validation â”€â”€
  71:     if (!data.sourceUid || typeof data.sourceUid !== 'string') {
  72:       throw new HttpsError('invalid-argument', 'sourceUid is required.');
  73:     }
  74:     if (!data.destUid || typeof data.destUid !== 'string') {
  75:       throw new HttpsError('invalid-argument', 'destUid is required.');
  76:     }
  77:     if (!data.shopId || typeof data.shopId !== 'string') {
  78:       throw new HttpsError('invalid-argument', 'shopId is required.');
  79:     }
  80:     if (data.sourceUid === data.destUid) {
  81:       throw new HttpsError(
  82:         'invalid-argument',
  83:         'sourceUid and destUid must be different.',
  84:       );
  85:     }
  86:     const { sourceUid, destUid, shopId } = data;
  87:     const callerUid = request.auth.uid;
  88: 
  89:     // Normalise joinToken â€” empty string counts as absent (Codex P1-1).
  90:     const joinToken: string | undefined =
  91:       typeof data.joinToken === 'string' && data.joinToken
  92:         ? data.joinToken
  93:         : undefined;
  94: 
  95:     // Hoisted so Phases 2 + 3 can scope queries to the token's projectId (Codex P1-2).
  96:     let tokenPayload: JoinTokenPayload | undefined;
  97: 
  98:     if (joinToken) {
  99:       // Â§15.1.A â€” Token-verified path. HMAC token verification + payload
 100:       // binding check proves the token is unforged + unexpired, and that
 101:       // it was minted FOR this specific request (matching shopId +
 102:       // originalCustomerUid).
 103:       const verifyResult = verifyJoinToken(joinToken);
 104:       if (!verifyResult.ok) {
 105:         logger.warn('joinDecisionCircle: token verification failed', {
 106:           callerUid,
 107:           shopId,
 108:           sourceUid,
 109:           destUid,
 110:           error: verifyResult.error,
 111:         });
 112:         throw new HttpsError(
 113:           'permission-denied',
 114:           `Invalid join token (${verifyResult.error}).`,
 115:         );
 116:       }
 117:       tokenPayload = verifyResult.payload!;
 118:       if (tokenPayload.shopId !== shopId) {
 119:         throw new HttpsError(
 120:           'permission-denied',
 121:           'Token shopId does not match request shopId.',
 122:         );
 123:       }
 124:       if (tokenPayload.originalCustomerUid !== sourceUid) {
 125:         throw new HttpsError(
 126:           'permission-denied',
 127:           'Token originalCustomerUid does not match request sourceUid.',
 128:         );
 129:       }
 130:     } else {
 131:       // Legacy fallback (Codex P1-1 backwards-compat) â€” joinToken absent.
 132:       // HttpsCallableStateMigrationCaller calls without a token; this path
 133:       // keeps mergers working until Sprint 5-6 when the flag flips on and
 134:       // the client starts minting tokens. SEC001 + SEC002 guards still apply.
 135:       logger.warn(
 136:         'joinDecisionCircle: joinToken absent â€” falling back to legacy auth. ' +
 137:           'Will require token when join_decision_circle_enabled flag ships in Sprint 5-6.',
 138:         { callerUid, shopId, sourceUid, destUid },
 139:       );
 140:     }
 141: 
 142:     // SEC002: caller's shop claim must match the request shopId. Applies in
 143:     // both token and legacy paths â€” ensures the caller's session is bound to
 144:     // this shop even when the HMAC token isn't present to enforce it.
 145:     const callerShopId = request.auth.token?.shopId;
 146:     if (callerShopId !== shopId) {
 147:       throw new HttpsError(
 148:         'permission-denied',
 149:         'Shop mismatch: caller does not belong to this shop.',
 150:       );
 151:     }
 152: 
 153:     const callerRole = request.auth.token?.role;
 154:     const isOperator =
 155:       callerRole === 'bhaiya' ||
 156:       callerRole === 'beta' ||
 157:       callerRole === 'munshi';
 158: 
 159:     if (joinToken) {
 160:       // Token path: caller must be destUid (the joiner) or an operator.
 161:       // The verified token is the primary authorization; this is defense in depth.
 162:       if (callerUid !== destUid && !isOperator) {
 163:         throw new HttpsError(
 164:           'permission-denied',
 165:           'Caller must be destUid (the joiner) or an operator.',
 166:         );
 167:       }
 168:     } else {
 169:       // Legacy path (SEC001): caller must be sourceUid or an operator.
 170:       if (callerUid !== sourceUid && !isOperator) {
 171:         throw new HttpsError(
 172:           'permission-denied',
 173:           'Caller must be sourceUid or an operator (legacy auth â€” joinToken absent).',
 174:         );
 175:       }
 176:     }
 177: 
 178:     const db = admin.firestore();
 179:     const shopRef = db.collection('shops').doc(shopId);
 180: 
 181:     logger.info('joinDecisionCircle: starting merge', {
 182:       sourceUid,
 183:       destUid,
 184:       shopId,
 185:       callerUid,
 186:     });
 187: 
 188:     try {
 189:       await db.runTransaction(async (txn) => {
 190:         // Verify shop exists.
 191:         const shopSnap = await txn.get(shopRef);
 192:         if (!shopSnap.exists) {
 193:           throw new HttpsError('not-found', `Shop '${shopId}' not found.`);
 194:         }
 195: 
 196:         // â”€â”€ 1. Migrate Decision Circle membership â”€â”€
 197:         // Token path (wa.me DC join): this is a PARTICIPANT ADD, not a full
 198:         // account merger. sourceUid is NOT being deprecated â€” they are still a
 199:         // valid customer with their own DC memberships and projects. Deleting
 200:         // sourceMemberRef unconditionally would orphan other projects in the
 201:         // same shop that weren't part of the shared link. Skip DC migration
 202:         // entirely; the project + chatThread participant updates in Phases 2
 203:         // and 3 are sufficient for the wa.me join use case.
 204:         //
 205:         // Legacy path (phone collision, no token): full account merge â€”
 206:         // sourceUid is being deprecated. Move DC membership to destUid.
 207:         if (!tokenPayload) {
 208:           const sourceMemberRef = shopRef
 209:             .collection('decisionCircle')
 210:             .doc(sourceUid);
 211:           const destMemberRef = shopRef
 212:             .collection('decisionCircle')
 213:             .doc(destUid);
 214: 
 215:           const sourceMemberSnap = await txn.get(sourceMemberRef);
 216:           if (sourceMemberSnap.exists) {
 217:             const memberData = sourceMemberSnap.data() ?? {};
 218:             const destMemberSnap = await txn.get(destMemberRef);
 219:             const existingDestData = destMemberSnap.exists
 220:               ? destMemberSnap.data() ?? {}
 221:               : {};
 222: 
 223:             txn.set(destMemberRef, {
 224:               ...existingDestData,
 225:               ...memberData,
 226:               uid: destUid,
 227:               mergedFrom: sourceUid,
 228:               mergedAt: admin.firestore.FieldValue.serverTimestamp(),
 229:               updatedByUid: SYSTEM_UID,
 230:             });
 231: 
 232:             txn.delete(sourceMemberRef);
 233:           }
 234:         }
 235:       });
 236: 
 237:       // â”€â”€ 2. Reassign Project.customerUid â”€â”€
 238:       // Token path (wa.me DC join): SKIP. The token path is a participant
 239:       // add â€” sourceUid remains the customer of record for their project.
 240:       // Reassigning customerUid to destUid would break the `firestore.rules`
 241:       // gate `resource.data.customerUid == request.auth.uid` for sourceUid,
 242:       // locking the original customer out of their own order.
 243:       //
 244:       // Legacy path (phone collision, no token): full reassignment.
 245:       // SEC003 fix: sequential batches, merged arrayRemove+arrayUnion.
 246:       let projectsSnap: admin.firestore.QuerySnapshot | null = null;
 247:       if (!tokenPayload) {
 248:         const projectsQuery = shopRef
 249:           .collection('projects')
 250:           .where('customerUid', '==', sourceUid);
 251:         projectsSnap = await projectsQuery.get();
 252:       }
 253: 
 254:       if (projectsSnap && !projectsSnap.empty) {
 255:         const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
 256:         for (let i = 0; i < projectsSnap.docs.length; i += BATCH_SIZE) {
 257:           chunks.push(projectsSnap.docs.slice(i, i + BATCH_SIZE));
 258:         }
 259: 
 260:         for (const chunk of chunks) {
 261:           const batch = db.batch();
 262:           for (const projDoc of chunk) {
 263:             batch.update(projDoc.ref, {
 264:               customerUid: destUid,
 265:               previousCustomerUid: sourceUid,
 266:               updatedAt: admin.firestore.FieldValue.serverTimestamp(),
 267:               updatedByUid: SYSTEM_UID,
 268:             });
 269:           }
 270:           await batch.commit();
 271:         }
 272:       }
 273: 
 274:       // â”€â”€ 3. Update ChatThread.participantUids â”€â”€
 275:       // Codex P1-2: when a token is present, the thread to update is the one
 276:       // whose threadId == tokenPayload.projectId. Since threadId == projectId
 277:       // (architecture Â§6.1 â€” chatThread document ID == project document ID),
 278:       // we fetch it directly by doc ID â€” no compound query, no index needed.
 279:       // Legacy path (no token) still queries by participantUids array-contains.
 280:       // updateThread helper â€” `replaceSource` controls whether sourceUid is
 281:       // removed before destUid is added.
 282:       //   Token path (participant add): replaceSource=false â†’ sourceUid stays,
 283:       //     destUid is added. The original customer keeps chat access.
 284:       //   Legacy path (account merge): replaceSource=true â†’ sourceUid removed,
 285:       //     destUid takes over (existing behaviour).
 286:       const updateThread = async (
 287:         threadRef: admin.firestore.DocumentReference,
 288:         threadData: admin.firestore.DocumentData,
 289:         replaceSource: boolean,
 290:       ): Promise<void> => {
 291:         const currentParticipants: string[] = threadData.participantUids ?? [];
 292:         const filtered = replaceSource
 293:           ? currentParticipants.filter((uid: string) => uid !== sourceUid)
 294:           : currentParticipants;
 295:         const uniqueParticipants = [...new Set([...filtered, destUid])];
 296:         const batch = db.batch();
 297:         batch.update(threadRef, {
 298:           participantUids: uniqueParticipants,
 299:           updatedAt: admin.firestore.FieldValue.serverTimestamp(),
 300:           updatedByUid: SYSTEM_UID,
 301:         });
 302:         await batch.commit();
 303:       };
 304: 
 305:       let threadsUpdated = 0;
 306:       if (tokenPayload) {
 307:         // Token path: direct fetch by projectId (no index required).
 308:         const threadSnap = await shopRef
 309:           .collection('chatThreads')
 310:           .doc(tokenPayload.projectId)
 311:           .get();
 312:         if (!threadSnap.exists) {
 313:           // A valid token whose projectId has no matching chatThread means the
 314:           // project was deleted or the thread was never created. Surface an
 315:           // explicit error rather than silently returning { success: true }.
 316:           throw new HttpsError(
 317:             'not-found',
 318:             `chatThread for project '${tokenPayload.projectId}' not found.`,
 319:           );
 320:         }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\adapters\\auth_provider_email_magic_link.dart -Raw" in C:\Alok\Business Projects\Almira-Project
 succeeded in 411ms:
// =============================================================================
// AuthProviderEmailMagicLink â€” last-resort R8 fallback stub.
//
// If Firebase Auth itself becomes unavailable in India (regulatory or service
// change), this stub kicks in. Email is structurally weaker for this market
// but exists as the most disruptive of the three swap paths.
//
// PRD I6.1 AC #3 â€” this is one of the three required stubs.
//
// Status: SCAFFOLDING.
// =============================================================================

import 'auth_provider.dart';
import 'auth_provider_firebase.dart';

/// Email magic-link fallback. Held in reserve.
class AuthProviderEmailMagicLink implements AuthProvider {
  AuthProviderEmailMagicLink({
    required AuthProviderFirebase firebaseDelegate,
  }) : _firebase = firebaseDelegate;

  final AuthProviderFirebase _firebase;

  @override
  Stream<AppUser?> get authStateChanges => _firebase.authStateChanges;

  @override
  AppUser? get currentUser => _firebase.currentUser;

  @override
  Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();

  /// Email path uses [requestEmailMagicLink] not [requestPhoneVerification].
  /// The phone path becomes a no-op â€” UI must skip the phone step entirely
  /// when this strategy is active.
  @override
  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
    throw UnimplementedError(
      'AuthProviderEmailMagicLink does not support phone verification. '
      'UI must call requestEmailMagicLink(email) instead when this strategy '
      'is active. The customer journey switches to the email-link flow.',
    );
  }

  @override
  Future<AppUser> confirmPhoneVerification(
    String verificationId,
    String code,
  ) {
    throw UnimplementedError(
      'AuthProviderEmailMagicLink.confirmPhoneVerification â€” see '
      'requestPhoneVerification comment. UI must use the email path.',
    );
  }

  /// Parallel path exposed only on this implementation â€” UI checks for it
  /// via `runtimeType` when `auth_provider_strategy == 'email'`.
  Future<void> requestEmailMagicLink(String email) {
    // TODO(R8-last-resort): use FirebaseAuth.sendSignInLinkToEmail
    throw UnimplementedError('requestEmailMagicLink â€” stub');
  }

  @override
  Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();

  @override
  Future<void> signOut() => _firebase.signOut();

  @override
  Future<Map<String, dynamic>> getTokenClaims({bool forceRefresh = false}) =>
      _firebase.getTokenClaims(forceRefresh: forceRefresh);
}


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path (Get-ChildItem -Recurse -File -Include *.dart,*.ts,*.md | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\build\\\\|\\\\dist\\\\|\\.git\\\\' } | Select-Object -ExpandProperty FullName) -Pattern \"otpAtCommit|OTP disabled|otp.*commit|Phone OTP at commit|Anon\" | Select-Object -First 200 | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 9547ms:
C:\Alok\Business Projects\Almira-Project\.remember\product-journeys.md:14: | Commit with OTP | C3.4 | `CommitScreen` | `commit_controller.dart` |
C:\Alok\Business Projects\Almira-Project\.remember\project-map.md:16: _bmad-output/            BMAD planning artifacts (canonical source)
C:\Alok\Business Projects\Almira-Project\.remember\project-map.md:29: | Auth | Anon → Phone OTP (FirebaseAuth adapter) |
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:4: //   1. Anonymous auth (if not already signed in from a persisted session)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:46: /// The authenticated user (anonymous or phone-verified).
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:72: // Step 1: Ensure anonymous auth (B1.1 AC #3 — silent, before splash ends)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:79: user = await authProvider.signInAnonymous();
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\splash_screen.dart:4: // B1.1 AC #3: "Anonymous Auth completes silently before splash finishes"
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\splash_screen.dart:15: /// anonymous auth + ShopThemeTokens load in parallel.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:4: // State machine: idle → enteringPhone → awaitingOtp → committing →
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:9: //   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:37: /// Phone verified (or OTP skipped), now writing the commit transaction.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:114: /// Start the commit flow. If the customer is anonymous and OTP is enabled,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:128: // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:129: // For Walking Skeleton, otpAtCommitEnabled defaults to true via
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:131: final needsOtp = user.isAnonymous;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:138: // Already phone-verified or OTP disabled — skip to commit.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:172: Future<void> verifyOtpAndCommit(String otpCode) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:195: final result = await coordinator.upgradeAnonymousToPhone(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:419: .verifyOtpAndCommit(code);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\auth\auth_controller.dart:88: currentUser.isAnonymous) {
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:163: _featureFlagInfo('OTP at Commit', true),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:8: //   - Auth flow is Google Sign-In (AuthTier.googleOperator), NOT anonymous.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\inventory_test.dart:654: isAnonymous: false,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\inventory_test.dart:705: isAnonymous: false,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\widget_test.dart:53: isAnonymous: false,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\widget_test.dart:497: isAnonymous: false,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\widget_test.dart:535: test('roles use canonical bhaiya/beta/munshi naming', () {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:273: +| **Status** | v1.0 — initial canonical synthesis |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:366: +2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:387: +    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:428: +| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:447: +        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:458: +        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:566: +        PUC["PhoneUpgradeCoordinator<br/>(anon → phone UID merge)"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:641: +| `onboarding/` | B1.1 anon auth + Shop fetch + theme + locale | `onboardingControllerProvider` (`AsyncNotifier<OnboardingState>`) |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:645: +| `project/` | C3.1 draft → C3.4 commit (OTP) → C3.5 UPI payment | `draftControllerProvider`, `commitControllerProvider`, `paymentControllerProvider` |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:889: +        bool otpAtCommitEnabled
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:913: +- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1002: +| `shopDeactivationSweep` | `0 2 * * *` IST | DPDP state machine: `deactivating → purgeScheduled` (24h grace), `purgeScheduled → purged` (180-day retention; PII anonymization on 7 fields) |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1025: +    participant U as Customer (anonymous)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1039: +    Core->>FB: signInAnonymously()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1040: +    FB-->>Core: anonymous UID
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1047: +### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1051: +    participant U as Customer (anon UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1065: +        FB-->>PUC: AuthCollisionException(destUser, sourceAnonUid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1086: +    participant Bahu as Bahu (device A, anon)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1189: +    Sweep->>FS: anonymize 7 PII fields (shopName, ownerName, …) → '[purged]'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1269: +    purgeScheduled --> purged: sweep CF, +180d retention, PII anonymized
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1286: +| 0 — Anonymous | Firebase Anonymous | Customer browse + DC | Refresh token |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1287: +| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1292: +**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1313: +`auth_provider_strategy`, `comms_channel_strategy`, `media_store_strategy`, `default_locale`, `decision_circle_enabled`, `otp_at_commit_enabled`, `in_app_chat_enabled`, `elder_tier_enabled`, `golden_hour_photo_enabled`, `join_decision_circle_enabled`, `kill_switch_active`, `cloudinary_uploads_blocked`, `firestore_writes_blocked`, `cloudinary_cloud_name`. Defaults registered in `RemoteConfigLoader._defaults`; refresh `minimumFetchInterval: 1h`, `fetchTimeout: 10s`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1316: +`killSwitchActive`, `cloudinaryUploadsBlocked`, `firestoreWritesBlocked`, `authProviderStrategy`, `commsChannelStrategy`, `mediaStoreStrategy`, `otpAtCommitEnabled`, plus `updatedAt` and `updatedByUid` for audit. Watched by `KillSwitchListener` via `onSnapshot` with documented fail-open-on-transient-error posture.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1318: +**Two flags are duplicated across both stores** (`commsChannelStrategy`, `otpAtCommitEnabled`) without codified precedence. **`guest_mode_enabled` is consumed at `apps/customer_app/lib/features/pariwar/persona_toggle.dart:131,297` but is NOT declared in the canonical `FeatureFlags` constants registry** — easy to typo (drift §15.2.I).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1330: +1. `auth_anonymous_signed_in`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1347: +**Hindi is source-of-truth** (ADR-008). `strings_hi.dart` is canonical; `strings_en.dart` is a derived translation. There is no `intl` ARB file system — by deliberate choice (header in `strings_base.dart` says "no ICU MessageFormat, no intl_utils code generation"). Strings are pure Dart const classes for compile-time safety + Devanagari readability in source.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1513: +The canonical PR-blocker. Three jobs:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1558: +| PII anonymization on purge | 7 fields → `'[purged]'` (line 202–214) | ✅ |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1630: +| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1656: +| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1670: +| **C** | ⚠️ **PARTIALLY RESOLVED** — `firestore.rules:48-52` already uses canonical `bhaiya/beta/munshi` (the doc claim that rules used `shopkeeper/son/munshi` was stale). `cross_tenant_integrity.test.ts` operator seed + `ctxAsShopOperator` helper updated from stale `'shopkeeper'` to `'bhaiya'` as part of P0-B. Still pending: `signupNewOperator` Cloud Function (drift §15.2.L) must issue custom claims with `bhaiya/beta/munshi` when implemented. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1673: +| **F** | **Shop lifecycle vocabulary fragmentation** — code uses `deactivating | purgeScheduled | purged`; SAD uses `active | deactivating | deactivated | retained_for_dpdp | purge_scheduled`. Rule freeze still works (`!= 'active'`) but operators looking up runbooks find non-matching states. | Pick the canonical 5-state model; align code, SAD, runbooks. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1676: +| **I** | **`guest_mode_enabled` flag undeclared** in canonical `FeatureFlags` constants but consumed at `apps/customer_app/lib/features/pariwar/persona_toggle.dart:131,297`. Easy to typo-rot. | Declare in `feature_flags.dart` + register default in `RemoteConfigLoader._defaults`. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1677: +| **J** | **`/users/{uid}` undefined in rules** — SAD lists it as a top-level collection; rules have no match block. Either remove from SAD or add a rule. | Decide canonical state; update rule or SAD. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1703: +| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:1839: +*End of canonical architecture source-of-truth, v1.0. Changelog should be tracked at the top.*
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2222: +- At **95%** of cap: flips `otpAtCommitEnabled` runtime flag to `false`. Customers can browse but cannot OTP-verify at commit.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2246: +| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2266: +2. **Set `otpAtCommitEnabled = false`** at every active shop's `/shops/{shopId}/featureFlags/runtime`. Apps will hide the OTP step on next snapshot.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2268: +4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2287: +3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2323: +4. **Reset `otpAtCommitEnabled = true`** in `/shops/{shopId}/featureFlags/runtime` once new defenses are deployed.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2341: +| **Sunil-bhaiya / shopkeepers** | When `otpAtCommitEnabled = false` is in effect | wa.me | "Bhaiya, OTP service abhi 1-2 din ke liye band hai. Customer browse kar sakte hain, lekin payment month-end tak rukega." |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2342: +| **Customers (in-app)** | At 95% + flag flip | App banner via `RuntimeFeatureFlags.otpAtCommitEnabled` | "OTP service abhi unavailable hai — agle hafte try kijiye." |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2375: -**Known pre-existing drift (flagged Phase 1.2):** `firestore.rules` lines 50-52 use `'shopkeeper' / 'son' / 'munshi'` for `callerRole()` whereas SAD §5 + PRD canonical use `'bhaiya' / 'beta' / 'munshi'`. This drift will propagate to staging on deploy. Fix is queued for Sprint 4 P2.4 when chat rules extend to cover the `operators` collection with role-specific checks.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2376: +**Drift §15.2.C — RESOLVED:** the rule layer (lines 48-52) now uses canonical `'bhaiya' / 'beta' / 'munshi'` to match the Dart enum. This was confirmed during P0-B; the test seed + helper were the stale piece, and that has been corrected. The remaining piece (drift §15.2.L) is the `signupNewOperator` Cloud Function — when it lands, it must issue custom claims with these canonical role names, not the old `'shopkeeper'/'son'`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:2976: //      - Anonymizes PII fields
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3016: +// Devanagari source (per ADR-008 — Hindi is canonical) + concatenated
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3189: +          // anonymization update destroys them.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3194: // Anonymize PII.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3203: +          // after PII anonymization is committed. Same best-effort caveat
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3758: +        // Canonical role per Dart enum (bhaiya/beta/munshi). The
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:3771: +    // Canonical role per Dart enum + rule helper (drift §15.2.C).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4243: -**Known pre-existing drift (flagged Phase 1.2):** `firestore.rules` lines 50-52 use `'shopkeeper' / 'son' / 'munshi'` for `callerRole()` whereas SAD §5 + PRD canonical use `'bhaiya' / 'beta' / 'munshi'`. This drift will propagate to staging on deploy. Fix is queued for Sprint 4 P2.4 when chat rules extend to cover the `operators` collection with role-specific checks.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4244: +**Drift §15.2.C — RESOLVED:** the rule layer (lines 48-52) now uses canonical `'bhaiya' / 'beta' / 'munshi'` to match the Dart enum. This was confirmed during P0-B; the test seed + helper were the stale piece, and that has been corrected. The remaining piece (drift §15.2.L) is the `signupNewOperator` Cloud Function — when it lands, it must issue custom claims with these canonical role names, not the old `'shopkeeper'/'son'`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4828: //      - Anonymizes PII fields
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:4868: +// Devanagari source (per ADR-008 — Hindi is canonical) + concatenated
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5041: +          // anonymization update destroys them.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5046: // Anonymize PII.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5055: +          // after PII anonymization is committed. Same best-effort caveat
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5434: function isAnonymous() {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5435: return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5466: // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5470: // with the same canonical names.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5513: && (isAnonymous() || isPhoneVerified());
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5548: // Read: any signed-in user (including anonymous customers).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5549: // Anonymous users don't have shopId custom claims, but they need read
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5792: // Create: customer creates draft. Anonymous or phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5794: // extra Firestore read that can fail for anonymous users.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5929: // Customer profile doc created during anonymous auth, upgraded on
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:5941: // CustomerRepo.createAnonymous() is idempotent via transaction.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6461: _bmad-output\planning-artifacts\epics-and-stories.md:267:| **B1.4** | 🦴 | As Sunita-ji's son, I want to see Sunil-bhaiya's curated picks for weddings/new homes/dahej, so I don't browse 200 SKUs | anonymous | MediaStore | none | 5 | Y | I6.4, I6.6, B1.2 | L | Brief §3, SAD §5 CuratedShortlist, locked PQ5 |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6462: _bmad-output\planning-artifacts\session-handoff-phase-2-ready.md:82:| 1.5 | Sprint 3 shared models + repos | `Operator` + `InventorySku` + `CuratedShortlist` + `VoiceNote` Freezed models (all with `@JsonValue` canonical naming — `bhaiya/beta/munshi`, `shaadi/naya_ghar/dahej/...`) + 4 repositories with shop-scoping + 39 tests + `build.yaml` with `explicit_to_json: true` |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:6953: docs\reviews\codex-20260428-1806.md:1292:+**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7040: docs\architecture-source-of-truth.md:1026:**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7086: _bmad-output\planning-artifacts\solution-architecture.md:660:3. **The `joinDecisionCircle` Cloud Function** (added to SAD §7 inventory as Function #6 — see below) is an HTTPS callable that takes the join token + the joining user's anonymous UID, validates the token, and atomically writes to both the chat thread's `participantUids` array and the Decision Circle document's `participants` array (if Decision Circle is enabled per the `decisionCircleEnabled` Remote Config flag).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7088: _bmad-output\planning-artifacts\solution-architecture.md:1004:**Adding participants to a chat thread:** the customer who originally created the Project (and thus the chat thread) can add additional anonymous UIDs to `participantUids` via a `joinDecisionCircle()` Cloud Function call, triggered when another family member opens a `wa.me` deep link the original customer shared. The Cloud Function validates that the joining session has read access to the deep link's referenced Project, then appends the joining UID. This is the canonical "Decision Circle multi-device join" auth flow that SAD §4 originally did not specify — added in v1.0.2 patch per Sally and frontend-design plugin pushback.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7126: // PhoneUpgradeCoordinator â€” orchestrates the anonymous â†’ phone upgrade flow.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7139: //   1. anonymous user tries linkWithCredential with phone credential
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7146: //   5. coordinator marks the orphaned anonymous Customer doc for cleanup
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7168: /// from the abandoned anonymous UID to the existing phone-verified UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7269: this.orphanedAnonymousUid,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7279: /// anonymous session that was orphaned and marked for cleanup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7280: final String? orphanedAnonymousUid;
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7284: /// Clean linkWithCredential. Anonymous UID is preserved.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7289: /// signed into. Anonymous state migrated via Cloud Function. Orphan
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7309: /// Upgrade the currently-signed-in anonymous user to phone-verified.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7313: ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7339: Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7348: 'upgradeAnonymousToPhone called with no signed-in user',
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7351: if (!sourceUser.isAnonymous) {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7353: 'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7379: // resolved destination user + the original anonymous source UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7381: 'collision detected: source=${collision.sourceAnonymousUid} '
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7385: final sourceUid = collision.sourceAnonymousUid;
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7409: // Step 3: mark the orphaned anonymous customer doc for cleanup.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7422: orphanedAnonymousUid: sourceUid,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7432: /// `auth_phone_verified` which IS in the canonical set. The caller fires
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7433: /// the canonical event + this as a parameter.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7448: if (result.orphanedAnonymousUid != null)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7449: 'orphaned_uid': result.orphanedAnonymousUid!,
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7465: packages\lib_core\test\repositories\sprint3_repos_test.dart:69:    test('uses canonical shop-scoped path shops/{shopId}/operators', () async {
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:7643: // See SAD Â§7 Function 2 for the canonical message body template.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:8306: When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this Callable with only `sourceUid`, `destUid`, and `shopId` from `HttpsCallableStateMigrationCaller` in `packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart`. Requiring `joinToken` here makes every collision merger fail with `invalid-argument`, so affected users can no longer upgrade an anonymous session to an existing phone UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1806.md:8315: When the `joinDecisionCircle_enabled` flag is on, the phone-number collision path still calls this Callable with only `sourceUid`, `destUid`, and `shopId` from `HttpsCallableStateMigrationCaller` in `packages/lib_core/lib/src/services/phone_upgrade_coordinator.dart`. Requiring `joinToken` here makes every collision merger fail with `invalid-argument`, so affected users can no longer upgrade an anonymous session to an existing phone UID.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:273: +| **Status** | v1.0 — initial canonical synthesis |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:366: +2. **Auth is layered, persistent, and behind a swappable adapter.** Tier 0 anonymous (browse/DC) → Tier 1 phone OTP at commit with refresh-token persistence (one OTP per install, silent sign-in afterwards) → Tier 2 Google Sign-In on shopkeeper ops side. All behind a single `AuthProvider` interface (ADR-002).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:387: +    Customer["Customer<br/>(Sunita-ji's son holds the phone)<br/>Anonymous → Phone OTP at commit"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:428: +| Firebase Auth Phone OTP | Free up to 10k SMS/mo | Quota exhausted → cannot OTP-at-commit | `AuthProvider` adapter swaps to MSG91 / email / UPI-only |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:447: +        CApp["customer_app<br/>v0.2.0+2<br/>Anonymous + Phone OTP"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:458: +        Auth["Firebase Auth<br/>Anonymous + Phone + Google"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:566: +        PUC["PhoneUpgradeCoordinator<br/>(anon → phone UID merge)"]
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:641: +| `onboarding/` | B1.1 anon auth + Shop fetch + theme + locale | `onboardingControllerProvider` (`AsyncNotifier<OnboardingState>`) |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:645: +| `project/` | C3.1 draft → C3.4 commit (OTP) → C3.5 UPI payment | `draftControllerProvider`, `commitControllerProvider`, `paymentControllerProvider` |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:889: +        bool otpAtCommitEnabled
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:913: +- `isSignedIn`, `isAnonymous`, `isPhoneVerified`, `isGoogleSignedIn` (provider distinction via `request.auth.token.firebase.sign_in_provider`)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1002: +| `shopDeactivationSweep` | `0 2 * * *` IST | DPDP state machine: `deactivating → purgeScheduled` (24h grace), `purgeScheduled → purged` (180-day retention; PII anonymization on 7 fields) |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1025: +    participant U as Customer (anonymous)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1039: +    Core->>FB: signInAnonymously()
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1040: +    FB-->>Core: anonymous UID
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1047: +### 8.2 OTP-at-commit (C3.4) and silent restore on next launch
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1051: +    participant U as Customer (anon UID)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1065: +        FB-->>PUC: AuthCollisionException(destUser, sourceAnonUid)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1086: +    participant Bahu as Bahu (device A, anon)
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1189: +    Sweep->>FS: anonymize 7 PII fields (shopName, ownerName, …) → '[purged]'
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1269: +    purgeScheduled --> purged: sweep CF, +180d retention, PII anonymized
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1286: +| 0 — Anonymous | Firebase Anonymous | Customer browse + DC | Refresh token |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1287: +| 1 — Phone | Firebase Phone OTP | Customer commit | Refresh token; **silent sign-in forever** after one OTP per install |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1292: +**Anonymous → Phone UID merger (I6.2)** — `PhoneUpgradeCoordinator` orchestrates `linkWithCredential`. If the phone is already linked elsewhere (`AuthCollisionException`), DC + draft Project + chat history migrate to the destination UID via `joinDecisionCircle` Cloud Function. `AppUser` (the framework-neutral wrapper) **never exposes `firebase_auth.User`** — preserves adapter swap option.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1313: +`auth_provider_strategy`, `comms_channel_strategy`, `media_store_strategy`, `default_locale`, `decision_circle_enabled`, `otp_at_commit_enabled`, `in_app_chat_enabled`, `elder_tier_enabled`, `golden_hour_photo_enabled`, `join_decision_circle_enabled`, `kill_switch_active`, `cloudinary_uploads_blocked`, `firestore_writes_blocked`, `cloudinary_cloud_name`. Defaults registered in `RemoteConfigLoader._defaults`; refresh `minimumFetchInterval: 1h`, `fetchTimeout: 10s`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1316: +`killSwitchActive`, `cloudinaryUploadsBlocked`, `firestoreWritesBlocked`, `authProviderStrategy`, `commsChannelStrategy`, `mediaStoreStrategy`, `otpAtCommitEnabled`, plus `updatedAt` and `updatedByUid` for audit. Watched by `KillSwitchListener` via `onSnapshot` with documented fail-open-on-transient-error posture.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1318: +**Two flags are duplicated across both stores** (`commsChannelStrategy`, `otpAtCommitEnabled`) without codified precedence. **`guest_mode_enabled` is consumed at `apps/customer_app/lib/features/pariwar/persona_toggle.dart:131,297` but is NOT declared in the canonical `FeatureFlags` constants registry** — easy to typo (drift §15.2.I).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1330: +1. `auth_anonymous_signed_in`
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1347: +**Hindi is source-of-truth** (ADR-008). `strings_hi.dart` is canonical; `strings_en.dart` is a derived translation. There is no `intl` ARB file system — by deliberate choice (header in `strings_base.dart` says "no ICU MessageFormat, no intl_utils code generation"). Strings are pure Dart const classes for compile-time safety + Devanagari readability in source.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1513: +The canonical PR-blocker. Three jobs:
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1558: +| PII anonymization on purge | 7 fields → `'[purged]'` (line 202–214) | ✅ |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1630: +| ADR-002 | Layered Anonymous + Phone Auth + AuthProvider adapter | Accepted | Tier 0/1/2 (Anon, Phone OTP, Google) behind one adapter; `auth_provider_strategy` flag |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1656: +| **B** | ✅ **RESOLVED** — Triple Zero predicate added to `firestore.rules` project update block (line ~399): updates ending with `state == 'closed'` must satisfy `amountReceivedByShop == totalAmount`. Earlier states allow transient mismatch (draft has 0/totalAmount). 4 new tests in `cross_tenant_integrity.test.ts`: matched-close succeeds, mismatched-close rejected, mismatch-repaired-in-same-write succeeds, non-close transient mismatch allowed. Adjacent: bumped operator role seed/auth from stale `'shopkeeper'` to canonical `'bhaiya'` (drift §15.2.C — closed 4+ pre-existing failures and split `ALL_SUB_COLLECTIONS` into `PRIVATE_*` (udhaar/feedback) and `PUBLIC_*` (themeTokens/featureFlags) so cross-tenant denial tests no longer falsely fire on public-by-design collections). | (resolved) | (resolved) |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1670: +| **C** | ⚠️ **PARTIALLY RESOLVED** — `firestore.rules:48-52` already uses canonical `bhaiya/beta/munshi` (the doc claim that rules used `shopkeeper/son/munshi` was stale). `cross_tenant_integrity.test.ts` operator seed + `ctxAsShopOperator` helper updated from stale `'shopkeeper'` to `'bhaiya'` as part of P0-B. Still pending: `signupNewOperator` Cloud Function (drift §15.2.L) must issue custom claims with `bhaiya/beta/munshi` when implemented. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1673: +| **F** | **Shop lifecycle vocabulary fragmentation** — code uses `deactivating | purgeScheduled | purged`; SAD uses `active | deactivating | deactivated | retained_for_dpdp | purge_scheduled`. Rule freeze still works (`!= 'active'`) but operators looking up runbooks find non-matching states. | Pick the canonical 5-state model; align code, SAD, runbooks. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1676: +| **I** | **`guest_mode_enabled` flag undeclared** in canonical `FeatureFlags` constants but consumed at `apps/customer_app/lib/features/pariwar/persona_toggle.dart:131,297`. Easy to typo-rot. | Declare in `feature_flags.dart` + register default in `RemoteConfigLoader._defaults`. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1677: +| **J** | **`/users/{uid}` undefined in rules** — SAD lists it as a top-level collection; rules have no match block. Either remove from SAD or add a rule. | Decide canonical state; update rule or SAD. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1703: +| **G** | Zero E2E tests (Playwright). | Author baseline E2E covering: anonymous → phone OTP at commit → UPI intent → invoice share. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:1839: +*End of canonical architecture source-of-truth, v1.0. Changelog should be tracked at the top.*
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2222: +- At **95%** of cap: flips `otpAtCommitEnabled` runtime flag to `false`. Customers can browse but cannot OTP-verify at commit.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2246: +| **P1** | Legitimate growth has us at 95%+. OTP-at-commit is disabled, customers can't pay. |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2266: +2. **Set `otpAtCommitEnabled = false`** at every active shop's `/shops/{shopId}/featureFlags/runtime`. Apps will hide the OTP step on next snapshot.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2268: +4. **Open Firebase Auth Console → Users** and look at recent sign-ins. If many anonymous-to-phone upgrades from a small range of phone numbers, those are the attack vector.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2287: +3. **Customer-facing notice** — if OTP-at-commit is disabled (95% reached), shop should display "OTP service temporarily unavailable" copy. Customers can still browse and DC, but cannot pay until next month or until the cap resets.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2323: +4. **Reset `otpAtCommitEnabled = true`** in `/shops/{shopId}/featureFlags/runtime` once new defenses are deployed.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2341: +| **Sunil-bhaiya / shopkeepers** | When `otpAtCommitEnabled = false` is in effect | wa.me | "Bhaiya, OTP service abhi 1-2 din ke liye band hai. Customer browse kar sakte hain, lekin payment month-end tak rukega." |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2342: +| **Customers (in-app)** | At 95% + flag flip | App banner via `RuntimeFeatureFlags.otpAtCommitEnabled` | "OTP service abhi unavailable hai — agle hafte try kijiye." |
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2375: -**Known pre-existing drift (flagged Phase 1.2):** `firestore.rules` lines 50-52 use `'shopkeeper' / 'son' / 'munshi'` for `callerRole()` whereas SAD §5 + PRD canonical use `'bhaiya' / 'beta' / 'munshi'`. This drift will propagate to staging on deploy. Fix is queued for Sprint 4 P2.4 when chat rules extend to cover the `operators` collection with role-specific checks.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:2376: +**Drift §15.2.C — RESOLVED:** the rule layer (lines 48-52) now uses canonical `'bhaiya' / 'beta' / 'munshi'` to match the Dart enum. This was confirmed during P0-B; the test seed + helper were the stale piece, and that has been corrected. The remaining piece (drift §15.2.L) is the `signupNewOperator` Cloud Function — when it lands, it must issue custom claims with these canonical role names, not the old `'shopkeeper'/'son'`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:3044: //      - Anonymizes PII fields
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:3084: +// Devanagari source (per ADR-008 — Hindi is canonical) + concatenated
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:3257: +          // anonymization update destroys them.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:3262: // Anonymize PII.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:3271: +          // after PII anonymization is committed. Same best-effort caveat
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:4070: +        // Canonical role per Dart enum (bhaiya/beta/munshi). The
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:4083: +    // Canonical role per Dart enum + rule helper (drift §15.2.C).
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:4312: -**Known pre-existing drift (flagged Phase 1.2):** `firestore.rules` lines 50-52 use `'shopkeeper' / 'son' / 'munshi'` for `callerRole()` whereas SAD §5 + PRD canonical use `'bhaiya' / 'beta' / 'munshi'`. This drift will propagate to staging on deploy. Fix is queued for Sprint 4 P2.4 when chat rules extend to cover the `operators` collection with role-specific checks.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:4313: +**Drift §15.2.C — RESOLVED:** the rule layer (lines 48-52) now uses canonical `'bhaiya' / 'beta' / 'munshi'` to match the Dart enum. This was confirmed during P0-B; the test seed + helper were the stale piece, and that has been corrected. The remaining piece (drift §15.2.L) is the `signupNewOperator` Cloud Function — when it lands, it must issue custom claims with these canonical role names, not the old `'shopkeeper'/'son'`.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:4965: //      - Anonymizes PII fields
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:5005: +// Devanagari source (per ADR-008 — Hindi is canonical) + concatenated
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:5178: +          // anonymization update destroys them.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:5183: // Anonymize PII.
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:5192: +          // after PII anonymization is committed. Same best-effort caveat
C:\Alok\Business Projects\Almira-Project\docs\reviews\codex-20260428-1857-rerun.md:6912: //      - Anonymizes PII fields

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path (Get-ChildItem -Recurse -File -Include *.dart,*.ts | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\build\\\\|\\\\dist\\\\|\\.g\\.dart"'$|'"\\.freezed\\.dart"'$'"' } | Select-Object -ExpandProperty FullName) -Pattern \"decision_circles|decisionCircle|DecisionCircle|creatorUid\" | Select-Object -First 300 | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 9404ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart:9: // AC #6: updates DecisionCircle.currentActivePersona in Firestore
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart:107: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:300: // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:301: // decisionCircleEnabled is a Remote Config flag (default: true).
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:304: .getBool(FeatureFlags.decisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:309: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:161: _featureFlagInfo(strings.settingsDecisionCircle, true),
C:\Alok\Business Projects\Almira-Project\functions\lib\index.d.ts:7: export { joinDecisionCircle } from './join_decision_circle';
C:\Alok\Business Projects\Almira-Project\functions\lib\join_decision_circle.d.ts:1: export declare const joinDecisionCircle: import("firebase-functions/v2/https").CallableFunction<any, Promise<{
C:\Alok\Business Projects\Almira-Project\functions\src\lib\hmac_join_token.ts:5: // permission to call `joinDecisionCircle` for a specific shop/project on
C:\Alok\Business Projects\Almira-Project\functions\src\generate_wa_me_link.ts:127: // by `joinDecisionCircle` before the actual merge. The caller's
C:\Alok\Business Projects\Almira-Project\functions\src\index.ts:17: //   - joinDecisionCircle (Sprint 4, multi-device — HTTPS Callable)
C:\Alok\Business Projects\Almira-Project\functions\src\index.ts:40: export { joinDecisionCircle } from './join_decision_circle';
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:2: // joinDecisionCircle — Sprint 4, multi-device Decision Circle merge.
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:33: interface JoinDecisionCircleRequest {
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:42: * Will be required once `joinDecisionCircle_enabled` ships in Sprint 5-6.
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:47: export const joinDecisionCircle = onCall(
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:68: const data = request.data as JoinDecisionCircleRequest;
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:105: logger.warn('joinDecisionCircle: token verification failed', {
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:136: 'joinDecisionCircle: joinToken absent — falling back to legacy auth. ' +
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:181: logger.info('joinDecisionCircle: starting merge', {
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:209: .collection('decisionCircle')
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:212: .collection('decisionCircle')
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:378: logger.info('joinDecisionCircle: merge complete', {
C:\Alok\Business Projects\Almira-Project\functions\src\join_decision_circle.ts:391: logger.error('joinDecisionCircle: transaction failed', {
C:\Alok\Business Projects\Almira-Project\functions\test\join_decision_circle.test.ts:4: // Validates that joinDecisionCircle accepts calls without a joinToken via the
C:\Alok\Business Projects\Almira-Project\functions\test\join_decision_circle.test.ts:75: if (sub === 'decisionCircle') {
C:\Alok\Business Projects\Almira-Project\functions\test\join_decision_circle.test.ts:162: describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () => {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flags.dart:31: static const String decisionCircleEnabled = 'decision_circle_enabled';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flags.dart:49: /// C-6: joinDecisionCircle Cloud Function — gates the real UID merger.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flags.dart:51: static const String joinDecisionCircleEnabled =
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:34: bool get decisionCircleEnabled =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:35: _remoteConfig.getBool(FeatureFlags.decisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:44: bool get joinDecisionCircleEnabled =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:45: _remoteConfig.getBool(FeatureFlags.joinDecisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:67: this.decisionCircleEnabled = false,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:72: this.joinDecisionCircleEnabled = false,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:88: bool decisionCircleEnabled;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:98: bool joinDecisionCircleEnabled;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\remote_config_loader.dart:37: FeatureFlags.decisionCircleEnabled: false,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:19: // Slow-changing cosmetic flags (`decisionCircleEnabled`, `guestModeEnabled`,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:406: String get emptyDecisionCircle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:963: String get settingsDecisionCircle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:356: String get emptyDecisionCircle =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:881: String get settingsDecisionCircle => 'Decision Circle (Family)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:360: String get emptyDecisionCircle =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:884: String get settingsDecisionCircle => 'Decision Circle (परिवार)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:2: // DecisionCircle — Freezed model for
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:3: //   /shops/{shopId}/decision_circles/{projectId}.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:5: // Per SAD §5 DecisionCircle (optional schema) + ADR-009.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:6: // Feature-flagged via `decisionCircleEnabled`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:8: // The DecisionCircle is the Pariwar pillar's core primitive — it tracks
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:21: class DecisionCircleParticipant with _$DecisionCircleParticipant {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:22: const factory DecisionCircleParticipant({
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:27: }) = _DecisionCircleParticipant;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:29: factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:30: _$DecisionCircleParticipantFromJson(json);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:33: /// The DecisionCircle document.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:35: class DecisionCircle with _$DecisionCircle {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:36: const factory DecisionCircle({
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:43: @Default(<DecisionCircleParticipant>[])
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:44: List<DecisionCircleParticipant> participants,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:51: }) = _DecisionCircle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:53: factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart:54: _$DecisionCircleFromJson(json);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:52: ///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:109: String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:232: String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:259: if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\observability\analytics_events.dart:22: static const String decisionCirclePersonaSwitched =
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:19: //   4. coordinator calls joinDecisionCircle (Cloud Function, SAD §7 Fn 6)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:26: // joinDecisionCircle Cloud Function ships in Sprint 5-6 per the Cloud
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:40: /// Stub interface for the `joinDecisionCircle` Cloud Function (SAD §7 Fn 6).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:48: /// Sprint 5+ this issues an HTTPS callable to `joinDecisionCircle` which
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:62: /// Sprint 5–6 when joinDecisionCircle deploys to dev.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:81: /// C-6: Real HTTPS Callable implementation that calls the `joinDecisionCircle`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:102: 'Calling joinDecisionCircle: sourceUid=$sourceUid destUid=$destUid '
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:106: final callable = _functions.httpsCallable('joinDecisionCircle');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:114: 'joinDecisionCircle returned: ${result.data}',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:122: /// Gate: `joinDecisionCircle_enabled` Remote Config flag. Returns Noop
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:132: remoteConfig.getBool(FeatureFlags.joinDecisionCircleEnabled);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:265: // chat thread participation via the joinDecisionCircle Cloud
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\locale\strings_test.dart:113: 'emptyDecisionCircle': s.emptyDecisionCircle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\observability\observability_smoke_test.dart:41: AnalyticsEvents.decisionCirclePersonaSwitched,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\observability\observability_smoke_test.dart:81: AnalyticsEvents.decisionCirclePersonaSwitched,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\observability\observability_smoke_test.dart:105: AnalyticsEvents.decisionCirclePersonaSwitched,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\observability\observability_smoke_test.dart:121: AnalyticsEvents.decisionCirclePersonaSwitched,
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:144: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:149: creatorUid: `cust-${shopId}-uid`,
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:347: 'decision_circles',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:967: // WS5.2 — decision_circles cross-tenant isolation (PR gate for shop #2)
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:972: describe('WS5.2 — decision_circles cross-tenant isolation', () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:973: test('shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:979: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:984: test('shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:990: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1290: // /projects, /chatThreads, /decision_circles.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1647: describe('Phase 1 — decision_circles: cross-tenant create + field allowlist', () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1650: // be able to pollute shop_0's decision_circles namespace.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1653: db.collection('shops').doc('shop_0').collection('decision_circles').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1655: creatorUid: 'cust-shop_1-uid',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1666: db.collection('shops').doc('shop_1').collection('decision_circles').add({
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1668: creatorUid: uid,
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1675: test('DC update cannot mutate creatorUid (ownership immutability)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1681: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1683: .update({ creatorUid: 'attacker', shopId: 'shop_0' }),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1693: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1706: .collection('decision_circles')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps'"\\customer_app\\lib\\features\\project\\draft_controller.dart | ForEach-Object { if("'$i -ge 260 -and $i -le 340){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }; $j=1; Get-Content packages'"\\lib_core\\lib\\src\\models\\decision_circle.dart | ForEach-Object { if("'$j -ge 1 -and $j -le 100){ '"'{0,4}: {1}' -f "'$j,$_ }; $j++ }; $k=1; Get-Content apps'"\\customer_app\\lib\\features\\pariwar\\persona_toggle.dart | ForEach-Object { if("'$k -ge 90 -and $k -le 130){ '"'{0,4}: {1}' -f "'$k,$_ }; $k++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 444ms:
 260: 
 261:   Future<void> _createDraftProject(List<LineItem> items) async {
 262:     final authProvider = ref.read(authProviderInstanceProvider);
 263:     final user = authProvider.currentUser;
 264:     if (user == null) return;
 265: 
 266:     final shopId = ref.read(shopIdProviderProvider).shopId;
 267:     final firestore = FirebaseFirestore.instance;
 268: 
 269:     final projectId = _generateId();
 270:     final now = DateTime.now();
 271: 
 272:     // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.
 273:     final totalAmount = items.fold<int>(
 274:       0,
 275:       (sum, item) => sum + item.lineTotalInr,
 276:     );
 277:     final projectData = <String, dynamic>{
 278:       'projectId': projectId,
 279:       'shopId': shopId,
 280:       'customerId': user.uid,
 281:       'customerUid': user.uid,
 282:       'state': 'draft',
 283:       'totalAmount': totalAmount,
 284:       'amountReceivedByShop': 0,
 285:       'lineItemsCount': items.length,
 286:       'lineItems': items.map((e) => e.toJson()).toList(),
 287:       'unreadCountForCustomer': 0,
 288:       'unreadCountForShopkeeper': 0,
 289:       'createdAt': FieldValue.serverTimestamp(),
 290:       'updatedAt': FieldValue.serverTimestamp(),
 291:     };
 292: 
 293:     await firestore
 294:         .collection('shops')
 295:         .doc(shopId)
 296:         .collection('projects')
 297:         .doc(projectId)
 298:         .set(projectData);
 299: 
 300:     // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.
 301:     // decisionCircleEnabled is a Remote Config flag (default: true).
 302:     // Check via FirebaseRemoteConfig.instance.
 303:     final dcEnabled = FirebaseRemoteConfig.instance
 304:         .getBool(FeatureFlags.decisionCircleEnabled);
 305:     if (dcEnabled) {
 306:       await firestore
 307:           .collection('shops')
 308:           .doc(shopId)
 309:           .collection('decision_circles')
 310:           .doc(projectId)
 311:           .set(<String, dynamic>{
 312:         'projectId': projectId,
 313:         'shopId': shopId,
 314:         'primaryCustomerUid': user.uid,
 315:         'participants': [
 316:           {
 317:             'sessionId': user.uid,
 318:             'personaLabel': 'à¤®à¥ˆà¤‚',
 319:             'lastSeenAt': FieldValue.serverTimestamp(),
 320:           },
 321:         ],
 322:         'createdAt': FieldValue.serverTimestamp(),
 323:       });
 324:     }
 325: 
 326:     final project = Project(
 327:       projectId: projectId,
 328:       shopId: shopId,
 329:       customerId: user.uid,
 330:       customerUid: user.uid,
 331:       state: ProjectState.draft,
 332:       lineItems: items,
 333:       createdAt: now,
 334:     );
 335: 
 336:     state = AsyncData(DraftState(project: project, lineItems: items));
 337:   }
 338: 
 339:   Future<void> _updateDraftLineItems(
 340:     String projectId,
   1: // =============================================================================
   2: // DecisionCircle â€” Freezed model for
   3: //   /shops/{shopId}/decision_circles/{projectId}.
   4: //
   5: // Per SAD Â§5 DecisionCircle (optional schema) + ADR-009.
   6: // Feature-flagged via `decisionCircleEnabled`.
   7: //
   8: // The DecisionCircle is the Pariwar pillar's core primitive â€” it tracks
   9: // which family member is currently looking at the phone and maintains a
  10: // participant history. It is OPTIONAL: deleting it does not affect the
  11: // Project (per ADR-009 AC #5).
  12: // =============================================================================
  13: 
  14: import 'package:freezed_annotation/freezed_annotation.dart';
  15: 
  16: part 'decision_circle.freezed.dart';
  17: part 'decision_circle.g.dart';
  18: 
  19: /// A participant session in the decision circle.
  20: @freezed
  21: class DecisionCircleParticipant with _$DecisionCircleParticipant {
  22:   const factory DecisionCircleParticipant({
  23:     required String sessionId,
  24:     required String personaLabel,
  25:     String? deviceId,
  26:     DateTime? lastSeenAt,
  27:   }) = _DecisionCircleParticipant;
  28: 
  29:   factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>
  30:       _$DecisionCircleParticipantFromJson(json);
  31: }
  32: 
  33: /// The DecisionCircle document.
  34: @freezed
  35: class DecisionCircle with _$DecisionCircle {
  36:   const factory DecisionCircle({
  37:     required String projectId,
  38:     required String shopId,
  39:     required String primaryCustomerUid,
  40: 
  41:     /// Participant sessions â€” each one represents a persona who has
  42:     /// looked at this project on this device.
  43:     @Default(<DecisionCircleParticipant>[])
  44:     List<DecisionCircleParticipant> participants,
  45: 
  46:     /// The currently active persona label â€” updated when the device-holder
  47:     /// switches personas via P2.2 toggle. Shopkeeper sees this in the
  48:     /// project detail to know who is currently looking.
  49:     String? currentActivePersona,
  50:     required DateTime createdAt,
  51:   }) = _DecisionCircle;
  52: 
  53:   factory DecisionCircle.fromJson(Map<String, dynamic> json) =>
  54:       _$DecisionCircleFromJson(json);
  55: }
  90:     state = PersonaState(persona: persona, customLabel: customLabel);
  91:     final prefs = await SharedPreferences.getInstance();
  92:     await prefs.setInt('persona_index', persona.index);
  93:     if (customLabel != null) {
  94:       await prefs.setString('persona_custom_label', customLabel);
  95:     } else {
  96:       await prefs.remove('persona_custom_label');
  97:     }
  98: 
  99:     // Write to Firestore for shopkeeper visibility.
 100:     try {
 101:       final shopId = prefs.getString('current_shop_id');
 102:       final uid = prefs.getString('current_user_uid');
 103:       if (shopId != null && uid != null) {
 104:         await FirebaseFirestore.instance
 105:             .collection('shops')
 106:             .doc(shopId)
 107:             .collection('decision_circles')
 108:             .doc(uid)
 109:             .set(<String, dynamic>{
 110:           'currentActivePersona': persona.name,
 111:           'personaDisplayLabel': customLabel ?? persona.label,
 112:           'isElderTier': persona.isElder,
 113:           'updatedAt': FieldValue.serverTimestamp(),
 114:         }, SetOptions(merge: true));
 115:       }
 116:     } catch (_) {
 117:       // Firestore write is best-effort â€” don't block the local persona change.
 118:     }
 119:   }
 120: }
 121: 
 122: /// P2.2 AC #1: floating persona toggle button.
 123: /// Place this in a Stack at the bottom-right of every customer screen.
 124: class PersonaToggleButton extends ConsumerWidget {
 125:   const PersonaToggleButton({super.key});
 126: 
 127:   @override
 128:   Widget build(BuildContext context, WidgetRef ref) {
 129:     // AC #7: hidden when guestModeEnabled is false.
 130:     final guestModeEnabled =

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { if("'$i -ge 1640 -and $i -le 1720){ '"'{0,4}: {1}' -f "'$i,$_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
1640:           .collection('customers')
1641:           .doc(uid)
1642:           .update({ displayName: 'Ramesh Kumar', updatedAt: new Date() }),
1643:       );
1644:     });
1645:   });
1646: 
1647:   describe('Phase 1 â€” decision_circles: cross-tenant create + field allowlist', () => {
1648:     test('shop_1 authenticated user cannot create DC in shop_0 (callerShopId mismatch)', async () => {
1649:       // phone-verified shop_1 customer has shopId:'shop_1' claim â€” must not
1650:       // be able to pollute shop_0's decision_circles namespace.
1651:       const db = ctxAsCustomer('shop_1').firestore();
1652:       await assertFails(
1653:         db.collection('shops').doc('shop_0').collection('decision_circles').add({
1654:           shopId: 'shop_0',
1655:           creatorUid: 'cust-shop_1-uid',
1656:           personas: [],
1657:           createdAt: new Date(),
1658:         }),
1659:       );
1660:     });
1661: 
1662:     test('same-shop customer can create DC (no false positive)', async () => {
1663:       const uid = 'cust-shop_1-uid';
1664:       const db = ctxAsCustomer('shop_1', uid).firestore();
1665:       await assertSucceeds(
1666:         db.collection('shops').doc('shop_1').collection('decision_circles').add({
1667:           shopId: 'shop_1',
1668:           creatorUid: uid,
1669:           personas: [],
1670:           createdAt: new Date(),
1671:         }),
1672:       );
1673:     });
1674: 
1675:     test('DC update cannot mutate creatorUid (ownership immutability)', async () => {
1676:       const db = ctxAsShopOperator('shop_0').firestore();
1677:       await assertFails(
1678:         db
1679:           .collection('shops')
1680:           .doc('shop_0')
1681:           .collection('decision_circles')
1682:           .doc('dc-p1')
1683:           .update({ creatorUid: 'attacker', shopId: 'shop_0' }),
1684:       );
1685:     });
1686: 
1687:     test('DC update cannot mutate shopId (ownership immutability)', async () => {
1688:       const db = ctxAsShopOperator('shop_0').firestore();
1689:       await assertFails(
1690:         db
1691:           .collection('shops')
1692:           .doc('shop_0')
1693:           .collection('decision_circles')
1694:           .doc('dc-p1')
1695:           .update({ shopId: 'shop_1', personas: [] }),
1696:       );
1697:     });
1698: 
1699:     test('DC update of personas succeeds (no false positive)', async () => {
1700:       const uid = 'cust-shop_1-uid';
1701:       const db = ctxAsCustomer('shop_1', uid).firestore();
1702:       await assertSucceeds(
1703:         db
1704:           .collection('shops')
1705:           .doc('shop_1')
1706:           .collection('decision_circles')
1707:           .doc('dc-p1')
1708:           .update({ personas: [{ role: 'mummy-ji', uid }], updatedAt: new Date() }),
1709:       );
1710:     });
1711:   });
1712: 
1713:   // -------------------------------------------------------------------------
1714:   // Phase 1 correction A â€” messages: update must verify thread membership
1715:   // The original message update rule only checked isSignedIn + shopIsWritable
1716:   // + readByUids allowlist. Any signed-in user who knew a message path could
1717:   // update readByUids cross-tenant.
1718:   // -------------------------------------------------------------------------
1719: 
1720:   describe('Phase 1 correction A â€” messages: update requires thread membership', () => {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path (Get-ChildItem -Recurse -File -Include *.ts,*.dart,*.js | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\build\\\\|\\\\dist\\\\|\\.g\\.dart"'$|'"\\.freezed\\.dart"'$'"' } | Select-Object -ExpandProperty FullName) -Pattern \"shopLifecycle\" | ForEach-Object { '{0}:{1}: {2}' -f "'$_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 9897ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:97: 'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\onboarding\onboarding_controller.dart:98: _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:7: // AC #1: shopLifecycle "deactivating" → banner with retention days.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:8: // AC #6: shopLifecycle "purge_scheduled" → updated banner with days to purge.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:18: /// Displayed when [shopLifecycle] is `deactivating` or `purgeScheduled`.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:23: required this.shopLifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:30: final ShopLifecycle shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:38: if (shopLifecycle == ShopLifecycle.active ||
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:39: shopLifecycle == ShopLifecycle.purged) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\shop\deactivation_banner.dart:49: final bannerText = shopLifecycle == ShopLifecycle.purgeScheduled
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:137: final lifecycle = data.shop.shopLifecycle;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:139: if (lifecycle != ShopLifecycle.active) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:141: shopLifecycle: lifecycle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:183: shopLifecycle: lifecycle.name,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:5: //   1. Hidden when shopLifecycle == active
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:8: //   4. Hidden when shopLifecycle == purged
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:26: test('hidden when shopLifecycle is active', () {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:29: expect(ShopLifecycle.active, equals(ShopLifecycle.active));
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:39: shopLifecycle: ShopLifecycle.deactivating,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:63: shopLifecycle: ShopLifecycle.purgeScheduled,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:75: testWidgets('hidden when shopLifecycle is purged', (tester) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:78: shopLifecycle: ShopLifecycle.purged,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\shop\deactivation_banner_test.dart:96: shopLifecycle: ShopLifecycle.deactivating,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:303: 'shopLifecycle': 'deactivating',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:304: 'shopLifecycleChangedAt': FieldValue.serverTimestamp(),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:305: 'shopLifecycleReason': _selectedReason,
C:\Alok\Business Projects\Almira-Project\functions\lib\provision_new_shop.js:120: shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:16: //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:215: .where('shopLifecycle', '==', 'deactivating')
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:222: const changedAt = data.shopLifecycleChangedAt;
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:224: v2_1.logger.warn('Shop missing shopLifecycleChangedAt', { shopId });
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:293: shopLifecycle: 'purgeScheduled',
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:294: shopLifecycleChangedAt: admin.firestore.FieldValue.serverTimestamp(),
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:330: .where('shopLifecycle', '==', 'purgeScheduled')
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:357: shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\functions\lib\shop_deactivation_sweep.js:358: shopLifecycleChangedAt: admin.firestore.FieldValue.serverTimestamp(),
C:\Alok\Business Projects\Almira-Project\functions\src\provision_new_shop.ts:114: shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:15: //      - Sets shopLifecycle to 'purged'
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:220: .where('shopLifecycle', '==', 'deactivating')
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:229: const changedAt = data.shopLifecycleChangedAt;
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:231: logger.warn('Shop missing shopLifecycleChangedAt', { shopId });
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:311: shopLifecycle: 'purgeScheduled',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:312: shopLifecycleChangedAt:
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:359: .where('shopLifecycle', '==', 'purgeScheduled')
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:393: shopLifecycle: 'purged',
C:\Alok\Business Projects\Almira-Project\functions\src\shop_deactivation_sweep.ts:394: shopLifecycleChangedAt:
C:\Alok\Business Projects\Almira-Project\functions\test\provision_new_shop.test.ts:190: shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\comms_channel.dart:104: /// shopLifecycle != 'active', etc.).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:60: final String? shopLifecycle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\bharosa_landing.dart:86: this.shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:22: enum ShopLifecycle {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:55: @Default(ShopLifecycle.active) ShopLifecycle shopLifecycle,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:57: /// Server timestamp recorded when `shopLifecycle` last changed.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:58: DateTime? shopLifecycleChangedAt,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:61: /// (dropdown enum from S4.19). Null when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:62: String? shopLifecycleReason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:66: /// when `shopLifecycle == active`.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\shop.dart:76: bool get isWritable => shopLifecycle == ShopLifecycle.active;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:53: 'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:54: _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:75: 'shopLifecycleChangedAt':
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart:76: _normalizeTimestamp(raw['shopLifecycleChangedAt']),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:43: 'shopLifecycle': 'active',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:120: final shop = _minimalShop(lifecycle: ShopLifecycle.active);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:125: final shop = _minimalShop(lifecycle: ShopLifecycle.deactivating);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:130: final shop = _minimalShop(lifecycle: ShopLifecycle.purgeScheduled);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:135: final shop = _minimalShop(lifecycle: ShopLifecycle.purged);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:339: Shop _minimalShop({ShopLifecycle lifecycle = ShopLifecycle.active}) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:349: shopLifecycle: lifecycle,
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:41: shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:42: shopLifecycleChangedAt: new Date(),
C:\Alok\Business Projects\Almira-Project\tools\src\lib\seed_shop_doc.ts:43: shopLifecycleReason: null,
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:65: // SAD v1.0.4 ADR-013: shopLifecycle = 'active' is the default state.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:70: shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:71: shopLifecycleChangedAt: new Date(),
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:321: async function setShopLifecycle(
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:330: .update({ shopLifecycle: lifecycle });
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:538: 'shopLifecycle=%s rejects operator writes to udhaarLedger',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:540: await setShopLifecycle('shop_1', lifecycle);
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:558: test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:575: test('shopLifecycle=deactivating rejects theme/current writes', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:576: await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:589: test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:590: await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1320: // shopLifecycle != 'active', bypassing the ADR-013 write-freeze
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1324: await setShopLifecycle('shop_2', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1481: await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1518: await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:84: shopLifecycle: 'active',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:108: async function setShopLifecycle(
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:113: await ctx.firestore().collection('shops').doc(shopId).update({ shopLifecycle: lifecycle });
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:135: await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_storage.test.ts:172: await setShopLifecycle('shop_1', 'deactivating');
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:744: final bool isFrozenByShopLifecycle;
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:770: this.isFrozenByShopLifecycle = false,
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:876: if (!isClosed && !isFrozenByShopLifecycle) ...[
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:897: if (isFrozenByShopLifecycle) ...[
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1870: //     Shop.shopLifecycle — that field is operator-owned + system-owned.
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1872: enum ShopLifecycleState { active, deactivating, purgeScheduled, purged }
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1875: final ShopLifecycleState lifecycle;
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1902: if (lifecycle == ShopLifecycleState.active) {
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1909: final bgColor = lifecycle == ShopLifecycleState.deactivating
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1947: if (lifecycle == ShopLifecycleState.purgeScheduled &&
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1984: case ShopLifecycleState.deactivating:
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1992: case ShopLifecycleState.purgeScheduled:
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1995: case ShopLifecycleState.purged:
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:1998: case ShopLifecycleState.active:
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:2023: final ShopLifecycleState lifecycle;
C:\Alok\Business Projects\Almira-Project\_bmad-output\planning-artifacts\frontend-design-bundle\lib_core\components\components_library.dart:2460: // UX Spec §5.5 #44 notes these map 1:1 to SAD v1.0.4 shopLifecycleReason.

codex
The rules change opens a cross-tenant write path for decision circle documents through the shared no-claim helper. This should be fixed before considering the patch correct.

Review comment:

- [P1] Restrict no-claim callers on shared create helper — C:\Alok\Business Projects\Almira-Project\firestore.rules:75-76
  When a phone-verified or anonymous user has no `shopId` claim, this helper now returns true for any `shopId`. It is also used by `/shops/{shopId}/decision_circles` create, which has no `creatorUid`/`primaryCustomerUid == request.auth.uid` ownership check, so any returning customer can create arbitrary decision-circle docs in any active shop. Please add an ownership/field guard there or avoid using the no-claim bypass for that collection.
2026-05-02T00:07:59.024347Z ERROR codex_core::session: failed to record rollout items: thread 019de5fb-c37a-75e3-908d-1ea1f5a43a92 not found
2026-05-02T00:07:59.078592Z ERROR codex_core::session: failed to record rollout items: thread 019de5fb-c2e5-7e02-aeaf-5a987d3c4c6a not found
The rules change opens a cross-tenant write path for decision circle documents through the shared no-claim helper. This should be fixed before considering the patch correct.

Review comment:

- [P1] Restrict no-claim callers on shared create helper — C:\Alok\Business Projects\Almira-Project\firestore.rules:75-76
  When a phone-verified or anonymous user has no `shopId` claim, this helper now returns true for any `shopId`. It is also used by `/shops/{shopId}/decision_circles` create, which has no `creatorUid`/`primaryCustomerUid == request.auth.uid` ownership check, so any returning customer can create arbitrary decision-circle docs in any active shop. Please add an ownership/field guard there or avoid using the no-claim bypass for that collection.
