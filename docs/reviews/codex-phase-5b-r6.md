OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de608-0393-7f51-80ed-b9b9bfe97c38
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090 --stat; git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:
 .remember/remember.md                    |  14 +
 firestore.rules                          | 125 +++++++-
 snap_now2.png                            | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts | 481 ++++++++++++++++++++++++++++++-
 4 files changed, 606 insertions(+), 14 deletions(-)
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
index 937ca06..13f48b9 100644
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
@@ -736,12 +811,40 @@ service cloud.firestore {
         // was able to read shop A's decision circles before this fix.
         allow read: if isShopMember(shopId);
 
-        // Create: authenticated users whose shopId claim matches (or is unset
-        // for anonymous pre-OTP customers who haven't received a claim yet).
+        // Create: authenticated users whose shopId claim matches (or is
+        // unset for anonymous / phone-verified customers who don't receive
+        // a claim — see callerShopMatchesOrUnset for the policy).
+        //
+        // Phase 5C (Codex r5 #1, bundled into PR #4): path + body binding.
+        //   Path: dcId must equal an existing project in this shop, and that
+        //         project must be owned by the caller. Closes orphan
+        //         (no project) and cross-customer (other-uid project) DC
+        //         creation.
+        //   Body: projectId / shopId / primaryCustomerUid match path + caller,
+        //         and keys().hasOnly([...]) restricts to the 5 fields the
+        //         actual create body writes (draft_controller.dart:312-323).
+        //         Closes the variant where path is bound but the body
+        //         internally claims a different identity.
+        //
+        // Cost: one rule get() per DC create — once-per-draft under PRD P2.1
+        // auto-create-on-first-draft, well within 30-read budget.
+        //
+        // OUT OF SCOPE — full anonymous-write-surface closure remains a
+        // Phase 9+ App Check + CF migration concern. This phase only closes
+        // the DC-specific orphan / cross-customer sub-surface.
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && shopIsWritable(shopId)
-                      && callerShopMatchesOrUnset(shopId);
+                      && callerShopMatchesOrUnset(shopId)
+                      && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId))
+                      && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId)).data.customerUid == request.auth.uid
+                      && request.resource.data.projectId == dcId
+                      && request.resource.data.shopId == shopId
+                      && request.resource.data.primaryCustomerUid == request.auth.uid
+                      && request.resource.data.keys().hasOnly([
+                           'projectId', 'shopId', 'primaryCustomerUid',
+                           'participants', 'createdAt'
+                         ]);
 
         // Update: post-OTP shop members only (isShopMember checks claim).
         // shopId/creatorUid/dcId are ownership fields — not in allowlist.
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index f3d88f8..a9f718b 100644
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
@@ -1380,14 +1660,209 @@ describe('Cross-tenant integrity (rules.test)', () => {
     });
 
     test('same-shop customer can create DC (no false positive)', async () => {
+      // Phase 5C r1 (Codex r5 #1) — updated to match the new path+body
+      // binding rule: dcId must equal an existing project owned by caller,
+      // and body must use the production schema (projectId / shopId /
+      // primaryCustomerUid / participants / createdAt — exactly 5 fields,
+      // matching draft_controller.dart:312-323). The previous form used
+      // legacy `creatorUid` / `personas` field names that did not match
+      // the production flow.
       const uid = 'cust-shop_1-uid';
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .doc('shops/shop_1/projects/dc-greenpath')
+          .set({
+            projectId: 'dc-greenpath',
+            shopId: 'shop_1',
+            customerUid: uid,
+            customerId: uid,
+            state: 'draft',
+            totalAmount: 0,
+            amountReceivedByShop: 0,
+            lineItems: [],
+          });
+      });
       const db = ctxAsCustomer('shop_1', uid).firestore();
       await assertSucceeds(
-        db.collection('shops').doc('shop_1').collection('decision_circles').add({
+        db.doc('shops/shop_1/decision_circles/dc-greenpath').set({
+          projectId: 'dc-greenpath',
           shopId: 'shop_1',
-          creatorUid: uid,
-          personas: [],
+          primaryCustomerUid: uid,
+          participants: [],
+          createdAt: new Date(),
+        }),
+      );
+    });
+
+    // -------------------------------------------------------------------------
+    // Phase 5C — DC create path + body binding (Codex r5 #1 bundle)
+    //
+    // Bundled into Phase 5B's PR #4 because Phase 5B's null-claim widening
+    // for phone-verified customers exposed this surface (Codex r5 finding).
+    // Closes orphan/cross-customer DC creation. Anonymous project + matching
+    // DC remains allowed by PRD P2.1; full anonymous-write-surface closure
+    // is Phase 9+ App Check + CF migration.
+    // -------------------------------------------------------------------------
+
+    test('Phase 5C — anon DC create denied when no project owns the dcId', async () => {
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      // No /projects/proj-1 exists. DC create with dcId == 'proj-1' must be denied.
+      await assertFails(
+        db.doc('shops/shop_1/decision_circles/proj-1').set({
+          projectId: 'proj-1',
+          shopId: 'shop_1',
+          primaryCustomerUid: 'alice',
+          participants: [],
+          createdAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5C — anon DC create denied when project is owned by a different uid', async () => {
+      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
+        await admCtx.firestore().doc('shops/shop_1/projects/proj-2').set({
+          projectId: 'proj-2',
+          shopId: 'shop_1',
+          customerUid: 'bob',
+          customerId: 'bob',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItems: [],
+        });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      // Project owned by bob; alice tries to create DC for it. Denied.
+      await assertFails(
+        db.doc('shops/shop_1/decision_circles/proj-2').set({
+          projectId: 'proj-2',
+          shopId: 'shop_1',
+          primaryCustomerUid: 'alice',
+          participants: [],
+          createdAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5C — anon DC create succeeds when caller owns the matching project (no false positive)', async () => {
+      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
+        await admCtx.firestore().doc('shops/shop_1/projects/proj-3').set({
+          projectId: 'proj-3',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItems: [],
+        });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/decision_circles/proj-3').set({
+          projectId: 'proj-3',
+          shopId: 'shop_1',
+          primaryCustomerUid: 'alice',
+          participants: [],
+          createdAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5C r3 — DC body projectId mismatch denied (path bound, body lies)', async () => {
+      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
+        await admCtx.firestore().doc('shops/shop_1/projects/proj-r3a').set({
+          projectId: 'proj-r3a',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItems: [],
+        });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
+          projectId: 'someone-elses-project', // body lies about projectId
+          shopId: 'shop_1',
+          primaryCustomerUid: 'alice',
+          participants: [],
+          createdAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5C r3 — DC body primaryCustomerUid != caller denied', async () => {
+      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
+        await admCtx.firestore().doc('shops/shop_1/projects/proj-r3b').set({
+          projectId: 'proj-r3b',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItems: [],
+        });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
+          projectId: 'proj-r3b',
+          shopId: 'shop_1',
+          primaryCustomerUid: 'mallory', // body claims a different primary
+          participants: [],
+          createdAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 5C r3 — DC create with extra unexpected field denied', async () => {
+      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
+        await admCtx.firestore().doc('shops/shop_1/projects/proj-r3c').set({
+          projectId: 'proj-r3c',
+          shopId: 'shop_1',
+          customerUid: 'alice',
+          customerId: 'alice',
+          state: 'draft',
+          totalAmount: 0,
+          amountReceivedByShop: 0,
+          lineItems: [],
+        });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
+          projectId: 'proj-r3c',
+          shopId: 'shop_1',
+          primaryCustomerUid: 'alice',
+          participants: [],
           createdAt: new Date(),
+          // Extra fields not in the create allowlist (these are update-only
+          // fields per the rule above) — keys().hasOnly() must reject.
+          personas: ['somePersona'],
+          inviteState: 'open',
         }),
       );
     });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules | Select-Object -First 220 | % { $script:i=0 } { }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -le 220){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:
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
 144:     function isYugmaAdmin() {
 145:       return isSignedIn() && request.auth.token.yugmaAdmin == true;
 146:     }
 147: 
 148:     // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule
 149:     // actually needs to distinguish bhaiya from other operator roles
 150:     // (currently isShopOperator covers all 3 roles uniformly). Add in
 151:     // Sprint 3+ when S4.19 shop deactivation introduces bhaiya-only access.
 152: 
 153:     // -------------------------------------------------------------------------
 154:     // Forbidden vocabulary on Udhaar Ledger (ADR-010, RBI-defensive)
 155:     // -------------------------------------------------------------------------
 156: 
 157:     function hasForbiddenUdhaarFields(data) {
 158:       return data.keys().hasAny([
 159:         'interest',
 160:         'interestRate',
 161:         'overdueFee',
 162:         'dueDate',
 163:         'lendingTerms',
 164:         'borrowerObligation',
 165:         'defaultStatus',
 166:         'collectionAttempt'
 167:       ]);
 168:     }
 169: 
 170:     // -------------------------------------------------------------------------
 171:     // Catch-all default deny (REQUIRED â€” every collection must be explicit)
 172:     // -------------------------------------------------------------------------
 173: 
 174:     match /{document=**} {
 175:       allow read, write: if false;
 176:     }
 177: 
 178:     // -------------------------------------------------------------------------
 179:     // /shops/{shopId} â€” Shop document
 180:     // Read: any signed-in user (including anonymous customers).
 181:     // Anonymous users don't have shopId custom claims, but they need read
 182:     // access for onboarding (B1.1) and browsing (B1.4/B1.5).
 183:     // -------------------------------------------------------------------------
 184: 
 185:     match /shops/{shopId} {
 186:       allow read: if isSignedIn();
 187:       allow create: if false; // shops are created server-side via admin SDK
 188:       allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
 189:       allow delete: if false;
 190: 
 191:       // ---------------------------------------------------------------------
 192:       // /shops/{shopId}/theme/{docId} â€” ShopThemeTokens current doc
 193:       // Read by customer app at onboarding, written by shopkeeper settings.
 194:       // ---------------------------------------------------------------------
 195: 
 196:       match /theme/{themeDocId} {
 197:         allow read: if isSignedIn();
 198:         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
 199:       }
 200: 
 201:       // ---------------------------------------------------------------------
 202:       // /shops/{shopId}/featureFlags/{flagId} â€” Remote Config mirror
 203:       // ---------------------------------------------------------------------
 204: 
 205:       match /featureFlags/{flagId} {
 206:         allow read: if isSignedIn();
 207:         allow write: if false; // managed via Remote Config console only
 208:       }
 209: 
 210:       // ---------------------------------------------------------------------
 211:       // Sub-collections expand in Sprints 2â€“6 as stories ship:
 212:       //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
 213:       //
 214:       // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
 215:       // shared models repos target these four sub-collections:
 216:       //   inventory/, operators/, voiceNotes/, curatedShortlists/
 217:       // Each needs an explicit match clause â€” otherwise they fall through
 218:       // to the catch-all `allow read, write: if false` at line 122-124 and
 219:       // every repo call fails with permission-denied at runtime. Baseline
 220:       // rules below honor the documented access model; per-story stories

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -ge 220 -and $i -le 620){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 398ms:
 220:       // rules below honor the documented access model; per-story stories
 221:       // (B1.4, B1.5, B1.6, B1.12, S4.1, S4.3, S4.4, S4.5) may refine.
 222:       // ---------------------------------------------------------------------
 223: 
 224:       // ---------------------------------------------------------------------
 225:       // /shops/{shopId}/operators/{uid} â€” per PRD S4.1 + S4.2.
 226:       // Phase 1.9 add.
 227:       // ---------------------------------------------------------------------
 228:       // Read: any signed-in operator of the shop (they may need to see
 229:       //       other operators' roles for the S4.12 Settings list).
 230:       // Create/update/delete: bhaiya-only (PRD S4.2 AC + SAD Â§5 permissions).
 231:       // The `signupNewOperator` Cloud Function bypasses rules via admin SDK
 232:       // for the very first operator (PRD PQ-C locked answer).
 233: 
 234:       match /operators/{operatorUid} {
 235:         allow read: if isShopOperator(shopId);
 236:         allow create, update: if isShopOperator(shopId)
 237:                               && callerRole() == 'bhaiya'
 238:                               && shopIdMatches(shopId)
 239:                               && shopIsWritable(shopId);
 240:         // Self-delete forbidden â€” enforces the "can't remove yourself as
 241:         // bhaiya" posture in SAD Â§6 rule table. Bhaiya can delete OTHER
 242:         // operators but not their own doc.
 243:         allow delete: if isShopOperator(shopId)
 244:                       && callerRole() == 'bhaiya'
 245:                       && request.auth.uid != operatorUid
 246:                       && shopIsWritable(shopId);
 247:       }
 248: 
 249:       // ---------------------------------------------------------------------
 250:       // /shops/{shopId}/inventory/{skuId} â€” per PRD B1.4/B1.5/S4.3/S4.4/S4.5.
 251:       // Phase 1.9 add.
 252:       // ---------------------------------------------------------------------
 253:       // Read: public to any shop member (customer + operator) â€” SKUs are
 254:       //       the catalog and must be visible to the customer app without
 255:       //       extra auth gates.
 256:       // Write: operator-only. B1.5 AC #7 notes `negotiableDownTo` is
 257:       //       operator-only â€” the rule permits the field (the model has
 258:       //       it) but customer reads never surface it in UI because the
 259:       //       customer_app layer filters at render time.
 260: 
 261:       match /inventory/{skuId} {
 262:         allow read: if isSignedIn();
 263:         allow create, update: if isShopOperator(shopId)
 264:                               && shopIdMatches(shopId)
 265:                               && shopIsWritable(shopId);
 266:         // Soft-delete only per PRD PQ-D â€” `isActive: false` via update.
 267:         // Hard-delete forbidden in v1.
 268:         allow delete: if false;
 269:       }
 270: 
 271:       // ---------------------------------------------------------------------
 272:       // /shops/{shopId}/voiceNotes/{voiceNoteId} â€” per PRD B1.6/B1.7/B1.8/B1.10.
 273:       // Phase 1.9 add.
 274:       // ---------------------------------------------------------------------
 275:       // Read: public to any shop member â€” customers hear voice notes
 276:       //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
 277:       //       B1.10 away banner. The audio file itself is in Cloud Storage
 278:       //       and is governed by storage.rules (Sprint 3+ delta).
 279:       // Write: operator-only. Only bhaiya + beta record voice notes per
 280:       //       VoiceNoteAuthorRole enum. Munshi cannot.
 281: 
 282:       match /voiceNotes/{voiceNoteId} {
 283:         allow read: if isSignedIn();
 284:         allow create, update: if isShopOperator(shopId)
 285:                               && callerRole() != 'munshi'
 286:                               && shopIdMatches(shopId)
 287:                               && shopIsWritable(shopId);
 288:         // Voice notes are append-only per SAD Â§5 â€” no delete path.
 289:         allow delete: if false;
 290:       }
 291: 
 292:       // ---------------------------------------------------------------------
 293:       // /shops/{shopId}/curatedShortlists/{shortlistId} â€” per PRD B1.4/B1.12.
 294:       // Phase 1.9 add.
 295:       // ---------------------------------------------------------------------
 296:       // Read: public to any shop member â€” customers browse shortlists on
 297:       //       B1.4.
 298:       // Write: operator-only (bhaiya + beta can curate; munshi cannot).
 299:       //       Finite cap of 6 per UX Spec Â§4.3 is enforced in the Dart
 300:       //       CuratedShortlistRepo, not here â€” the rule layer doesn't know
 301:       //       about the SKU count invariant (would require a list-length
 302:       //       check on `request.resource.data.skuIdsInOrder` which is
 303:       //       possible but adds rule complexity). Defense-in-depth via
 304:       //       repo + security rule would require a future `hasAtMost(6)`
 305:       //       helper; queued as Phase 2+ refinement.
 306: 
 307:       match /curatedShortlists/{shortlistId} {
 308:         allow read: if isSignedIn();
 309:         allow create, update: if isShopOperator(shopId)
 310:                               && callerRole() != 'munshi'
 311:                               && shopIdMatches(shopId)
 312:                               && shopIsWritable(shopId);
 313:         // Soft-delete via `isActive: false` update â€” hard delete forbidden.
 314:         allow delete: if false;
 315:       }
 316: 
 317:       // ---------------------------------------------------------------------
 318:       // /shops/{shopId}/cost_attribution/{month} â€” WS6.3 MediaSpendTile source
 319:       // Written daily by aggregateCostAttribution Cloud Function (admin SDK).
 320:       // Read: operator only â€” cost data is internal to the shop.
 321:       // Write: Cloud Function only (admin SDK bypasses rules).
 322:       // ---------------------------------------------------------------------
 323: 
 324:       match /cost_attribution/{month} {
 325:         allow read: if isShopOperator(shopId);
 326:         allow write: if false;
 327:       }
 328: 
 329:       // Sprint 1 stub for udhaarLedger â€” present so the cross-tenant test
 330:       // can assert the forbidden-field guard works from day one. Writes
 331:       // freeze automatically when shopLifecycle != 'active' per ADR-013.
 332:       match /udhaarLedger/{ledgerId} {
 333:         // Read: operator sees all; customer sees only own ledgers.
 334:         allow read: if isSignedIn()
 335:                     && (isShopOperator(shopId)
 336:                         || resource.data.customerId == request.auth.uid);
 337:         allow create: if isShopOperator(shopId)
 338:                       && shopIdMatches(shopId)
 339:                       && !hasForbiddenUdhaarFields(request.resource.data)
 340:                       && shopIsWritable(shopId);
 341:         // Update: operator only + forbidden vocabulary + RBI reminder caps.
 342:         // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
 343:         // reminderCadenceDays must be 7â€“30 per PRD S4.10 AC #9.
 344:         // DI005 fix: guard checks with field existence to avoid null comparison
 345:         // failures on ledgers created without these optional fields.
 346:         allow update: if isShopOperator(shopId)
 347:                       && shopIdMatches(shopId)
 348:                       && !hasForbiddenUdhaarFields(request.resource.data)
 349:                       && shopIsWritable(shopId)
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -ge 620 -and $i -le 920){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 404ms:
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
 761:                       && request.resource.data.shopId == resource.data.shopId
 762:                       && request.resource.data.customerId == resource.data.customerId
 763:                       && (
 764:                         // Customer self-update: safe profile fields only
 765:                         (request.auth.uid == customerId
 766:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 767:                               'displayName', 'updatedAt'
 768:                             ]))
 769:                         ||
 770:                         // Operator update: display name + timestamp
 771:                         (isShopOperator(shopId)
 772:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 773:                               'displayName', 'updatedAt'
 774:                             ]))
 775:                       );
 776: 
 777:         allow delete: if false;
 778:       }
 779: 
 780:       // ---------------------------------------------------------------------
 781:       // /shops/{shopId}/customer_memory/{uid} â€” per PRD B1.11, S4.9
 782:       // Private shopkeeper notes about each customer. NEVER readable by
 783:       // the customer â€” this is the shopkeeper's private relationship context.
 784:       // ---------------------------------------------------------------------
 785: 
 786:       match /customer_memory/{uid} {
 787:         // Read: operator ONLY. Customer must never see these notes.
 788:         allow read: if isShopOperator(shopId);
 789: 
 790:         // Write: operator only (bhaiya + beta can write; munshi can read
 791:         // via isShopOperator but the UI role-gates write to bhaiya/beta).
 792:         allow create, update: if isShopOperator(shopId)
 793:                               && shopIdMatches(shopId)
 794:                               && shopIsWritable(shopId);
 795: 
 796:         allow delete: if false;
 797:       }
 798: 
 799:       // ---------------------------------------------------------------------
 800:       // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
 801:       // Optional (feature-flagged). Auto-created on first draft if enabled.
 802:       // Removable without affecting Project (PRD P2.1 design note).
 803:       // ---------------------------------------------------------------------
 804: 
 805:       match /decision_circles/{dcId} {
 806:         // Read: any member of this shop (shopId token claim must match).
 807:         // DCs are a post-OTP feature; anonymous users (no shopId claim) do
 808:         // not need DC reads. isShopMember covers both phone-verified customers
 809:         // and operators, while blocking cross-tenant reads.
 810:         // WS5.2: replaced bare isSignedIn() â€” any signed-in user of shop B
 811:         // was able to read shop A's decision circles before this fix.
 812:         allow read: if isShopMember(shopId);
 813: 
 814:         // Create: authenticated users whose shopId claim matches (or is
 815:         // unset for anonymous / phone-verified customers who don't receive
 816:         // a claim â€” see callerShopMatchesOrUnset for the policy).
 817:         //
 818:         // Phase 5C (Codex r5 #1, bundled into PR #4): path + body binding.
 819:         //   Path: dcId must equal an existing project in this shop, and that
 820:         //         project must be owned by the caller. Closes orphan
 821:         //         (no project) and cross-customer (other-uid project) DC
 822:         //         creation.
 823:         //   Body: projectId / shopId / primaryCustomerUid match path + caller,
 824:         //         and keys().hasOnly([...]) restricts to the 5 fields the
 825:         //         actual create body writes (draft_controller.dart:312-323).
 826:         //         Closes the variant where path is bound but the body
 827:         //         internally claims a different identity.
 828:         //
 829:         // Cost: one rule get() per DC create â€” once-per-draft under PRD P2.1
 830:         // auto-create-on-first-draft, well within 30-read budget.
 831:         //
 832:         // OUT OF SCOPE â€” full anonymous-write-surface closure remains a
 833:         // Phase 9+ App Check + CF migration concern. This phase only closes
 834:         // the DC-specific orphan / cross-customer sub-surface.
 835:         allow create: if isSignedIn()
 836:                       && shopIdMatches(shopId)
 837:                       && shopIsWritable(shopId)
 838:                       && callerShopMatchesOrUnset(shopId)
 839:                       && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId))
 840:                       && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId)).data.customerUid == request.auth.uid
 841:                       && request.resource.data.projectId == dcId
 842:                       && request.resource.data.shopId == shopId
 843:                       && request.resource.data.primaryCustomerUid == request.auth.uid
 844:                       && request.resource.data.keys().hasOnly([
 845:                            'projectId', 'shopId', 'primaryCustomerUid',
 846:                            'participants', 'createdAt'
 847:                          ]);
 848: 
 849:         // Update: post-OTP shop members only (isShopMember checks claim).
 850:         // shopId/creatorUid/dcId are ownership fields â€” not in allowlist.
 851:         allow update: if isSignedIn()
 852:                       && shopIdMatches(shopId)
 853:                       && shopIsWritable(shopId)
 854:                       && isShopMember(shopId)
 855:                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 856:                            'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
 857:                          ]);
 858: 
 859:         allow delete: if false;
 860:       }
 861: 
 862:       // ---------------------------------------------------------------------
 863:       // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
 864:       // Metadata for Golden Hour photo captures. Actual files in Cloudinary.
 865:       // ---------------------------------------------------------------------
 866: 
 867:       match /golden_hour_photos/{photoId} {
 868:         allow read: if isSignedIn();
 869:         allow create, update: if isShopOperator(shopId)
 870:                               && shopIdMatches(shopId)
 871:                               && shopIsWritable(shopId);
 872:         allow delete: if false;
 873:       }
 874: 
 875:       // ---------------------------------------------------------------------
 876:       // /shops/{shopId}/telemetry/{docId} â€” per PRD S4.16
 877:       // Media spend counters, usage metrics. Written by adapter + Cloud Fn.
 878:       // ---------------------------------------------------------------------
 879: 
 880:       match /telemetry/{docId} {
 881:         allow read: if isShopOperator(shopId);
 882:         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
 883:       }
 884: 
 885:       // ---------------------------------------------------------------------
 886:       // /shops/{shopId}/today_tasks/{taskId} â€” per PRD S4.13
 887:       // Per-operator daily task completion tracking.
 888:       // ---------------------------------------------------------------------
 889: 
 890:       match /today_tasks/{taskId} {
 891:         allow read: if isShopOperator(shopId);
 892:         allow create, update: if isShopOperator(shopId)
 893:                               && shopIsWritable(shopId);
 894:         allow delete: if false;
 895:       }
 896:     }
 897: 
 898:     // -------------------------------------------------------------------------
 899:     // /system/{docId} â€” Audit trail and system state (SEC006 fix)
 900:     // Written exclusively by Cloud Functions via Admin SDK.
 901:     // Readable by bhaiya for operational visibility (admin dashboard).
 902:     // -------------------------------------------------------------------------
 903: 
 904:     match /system/{docId} {
 905:       allow read: if isYugmaAdmin();
 906:       allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
 907: 
 908:       match /{subcollection=**} {
 909:         allow read: if isYugmaAdmin();
 910:         allow write: if false;
 911:       }
 912:     }
 913: 
 914:     // -------------------------------------------------------------------------
 915:     // /operators/{uid} â€” Shopkeeper / son / munshi mapping
 916:     // Created by signupNewOperator Cloud Function only.
 917:     // -------------------------------------------------------------------------
 918: 
 919:     match /operators/{uid} {
 920:       allow read: if isSignedIn() && request.auth.uid == uid;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if($i -ge 920 -and $i -le 1040){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 417ms:
 920:       allow read: if isSignedIn() && request.auth.uid == uid;
 921:       allow write: if false;
 922:     }
 923:   }
 924: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content tools/src/cross_tenant_integrity.test.ts | ForEach-Object { $i++; if($i -le 180){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content tools/src/cross_tenant_integrity.test.ts | ForEach-Object { $i++; if($i -ge 180 -and $i -le 380){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 416ms:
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
 241:         .collection('golden_hour_photos')
 242:         .doc('gh-seed')
 243:         .set({
 244:           shopId,
 245:           photoId: 'gh-seed',
 246:           operatorUid: `op-${shopId}-owner`,
 247:           cloudinaryUrl: `https://res.cloudinary.com/placeholder/${shopId}/gh-seed.jpg`,
 248:           createdAt: new Date(),
 249:         });
 250: 
 251:       await db
 252:         .collection('shops')
 253:         .doc(shopId)
 254:         .collection('telemetry')
 255:         .doc('media-seed')
 256:         .set({
 257:           shopId,
 258:           period: '2026-04',
 259:           voiceNoteMinutes: 0,
 260:           imageCount: 0,
 261:           updatedAt: new Date(),
 262:         });
 263: 
 264:       await db
 265:         .collection('shops')
 266:         .doc(shopId)
 267:         .collection('today_tasks')
 268:         .doc('task-seed')
 269:         .set({
 270:           shopId,
 271:           taskId: 'task-seed',
 272:           operatorUid: `op-${shopId}-owner`,
 273:           completed: false,
 274:           createdAt: new Date(),
 275:         });
 276: 
 277:       // /shops/{shopId}/operators â€” shop-scoped subcollection (distinct from
 278:       // the top-level /operators/{uid} collection seeded above).
 279:       await db
 280:         .collection('shops')
 281:         .doc(shopId)
 282:         .collection('operators')
 283:         .doc(`op-${shopId}-owner`)
 284:         .set({
 285:           uid: `op-${shopId}-owner`,
 286:           shopId,
 287:           role: 'bhaiya',
 288:         });
 289:     }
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
 341:   'udhaarLedger',
 342:   'feedback',
 343:   'projects',
 344:   'customers',
 345:   'customer_memory',
 346:   'chatThreads',
 347:   'decision_circles',
 348:   'telemetry',
 349:   'today_tasks',
 350:   'operators',
 351: ];
 352: 
 353: // Sub-collections that are intentionally readable by any signed-in user
 354: // (the marketing site + customer apps need them for branding, catalog
 355: // browsing, and runtime flags). Cross-tenant read here is DESIGN, not a leak.
 356: // WS5.5: expanded with inventory/voiceNotes/curatedShortlists/golden_hour_photos
 357: // â€” all use `allow read: if isSignedIn()`.
 358: const PUBLIC_SUB_COLLECTIONS = [
 359:   'theme',
 360:   'featureFlags',
 361:   'inventory',
 362:   'voiceNotes',
 363:   'curatedShortlists',
 364:   'golden_hour_photos',
 365: ];
 366: 
 367: // -----------------------------------------------------------------------------
 368: // Test cases â€” PRD I6.4 ACs #5â€“#7
 369: // -----------------------------------------------------------------------------
 370: 
 371: describe('Cross-tenant integrity (rules.test)', () => {
 372:   // ---- AC #5: cross-tenant READ rejection ----
 373: 
 374:   describe('shop_1 operator â†’ shop_0 reads', () => {
 375:     test.each(PRIVATE_SUB_COLLECTIONS)(
 376:       'shop_1 operator cannot read /shops/shop_0/%s (private)',
 377:       async (collection) => {
 378:         const db = ctxAsShopOperator('shop_1').firestore();
 379:         await assertFails(
 380:           db.collection('shops').doc('shop_0').collection(collection).get(),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "createDraft|ProjectRepo|amountReceivedByShop|decision_circles|decisionCircles|primaryCustomerUid" -CaseSensitive:$false | Select-Object -First 200 | ForEach-Object { "{0}:{1}: {2}" -f $_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 4398ms:
C:\Alok\Business Projects\Almira-Project\CLAUDE.md:95: amountReceivedByShop == totalAmount
C:\Alok\Business Projects\Almira-Project\CONTRIBUTING.md:38: - `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
C:\Alok\Business Projects\Almira-Project\firestore.rules:212: //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
C:\Alok\Business Projects\Almira-Project\firestore.rules:441: //   3. amountReceivedByShop IS allowed at create but constrained to
C:\Alok\Business Projects\Almira-Project\firestore.rules:442: //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
C:\Alok\Business Projects\Almira-Project\firestore.rules:461: !('amountReceivedByShop' in request.resource.data)
C:\Alok\Business Projects\Almira-Project\firestore.rules:462: || request.resource.data.amountReceivedByShop == 0
C:\Alok\Business Projects\Almira-Project\firestore.rules:466: 'state', 'totalAmount', 'amountReceivedByShop',
C:\Alok\Business Projects\Almira-Project\firestore.rules:481: // amountReceivedByShop MUST equal totalAmount. The Dart typed
C:\Alok\Business Projects\Almira-Project\firestore.rules:487: // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
C:\Alok\Business Projects\Almira-Project\firestore.rules:496: || request.resource.data.amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\firestore.rules:560: //     amountReceivedByShop, paidAt.
C:\Alok\Business Projects\Almira-Project\firestore.rules:623: // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
C:\Alok\Business Projects\Almira-Project\firestore.rules:639: 'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
C:\Alok\Business Projects\Almira-Project\firestore.rules:646: // updatedAt: injected by ProjectRepo.applyOperatorPatch()
C:\Alok\Business Projects\Almira-Project\firestore.rules:800: // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
C:\Alok\Business Projects\Almira-Project\firestore.rules:805: match /decision_circles/{dcId} {
C:\Alok\Business Projects\Almira-Project\firestore.rules:823: //   Body: projectId / shopId / primaryCustomerUid match path + caller,
C:\Alok\Business Projects\Almira-Project\firestore.rules:843: && request.resource.data.primaryCustomerUid == request.auth.uid
C:\Alok\Business Projects\Almira-Project\firestore.rules:845: 'projectId', 'shopId', 'primaryCustomerUid',
C:\Alok\Business Projects\Almira-Project\.remember\ai-workflow.md:102: - `amountReceivedByShop == totalAmount` (Triple Zero)
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:44: ),��        actions: [��          TextButton(��5            onPressed: () => Navigator.of(ctx).pop(),��4            child: Text(strings.draftQtyHighCancel),��          ),��          ElevatedButton(��!            onPressed: () async {��&              Navigator.of(ctx).pop();�h?�'              final repo = ProjectRepo(��6                firestore: FirebaseFirestore.instance,��/                shopIdProvider: ShopIdProvider(��:                  ref.read(shopIdProviderProvider).shopId,��                ),��              );�h?�              try {��E                // CR F1+F3: use server timestamps, include closedAt.��<                final patchMap = const ProjectOperatorPatch(��-                  state: ProjectState.closed,��#                ).toFirestoreMap();��G                patchMap['deliveredAt'] = FieldValue.serverTimestamp();��D                patchMap['closedAt'] = FieldValue.serverTimestamp();��E                patchMap['updatedAt'] = FieldValue.serverTimestamp();�h?�0                await FirebaseFirestore.instance��(                    .collection('shops')��A                    .doc(ref.read(shopIdProviderProvider).shopId)��+                    .collection('projects')��+                    .doc(project.projectId)��<                    .set(patchMap, SetOptions(merge: true));��&                if (context.mounted) {��=                  ScaffoldMessenger.of(context).showSnackBar(��                    SnackBar(��?                      content: Text(strings.deliveryConfirmed),��                    ),��                  );��                }��              } catch (e) {��&                if (context.mounted) {��=                  ScaffoldMessenger.of(context).showSnackBar(��:                    SnackBar(content: Text(e.toString())),��                  );��                }��              }��            },��,            style: ElevatedButton.styleFrom(��3              backgroundColor: YugmaColors.primary,��9              foregroundColor: YugmaColors.textOnPrimary,��            ),��5            child: Text(strings.draftQtyHighConfirm),��          ),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:692: ],��      ),��    );��  }�h?�   _MonthMetrics _computeMetrics(��    List<Project> projects,��    DateTime monthStart,��    DateTime monthEnd,��  ) {��.    final monthProjects = projects.where((p) {��0      final date = p.committedAt ?? p.createdAt;��(      return date.isAfter(monthStart) &&��?          date.isBefore(monthEnd.add(const Duration(days: 1)));��    }).toList();�h?�(    final committedCount = monthProjects��        .where((p) =>��,            p.state != ProjectState.draft &&��.            p.state != ProjectState.cancelled)��        .length;�h?�!    final revenue = monthProjects��        .where((p) =>��K            p.state == ProjectState.paid || p.state == ProjectState.closed)��7        .fold<int>(0, (sum, p) => sum + p.totalAmount);�h?�    final openOrders = projects��        .where((p) =>��,            p.state != ProjectState.draft &&��-            p.state != ProjectState.closed &&��.            p.state != ProjectState.cancelled)��        .length;�h?�O    // Udhaar total — use unpaid balance (totalAmount - amountReceivedByShop)��N    // as a conservative estimate. TODO: read runningBalance from udhaarLedger��E    // collection for exact figures once ledger stream is wired here.��$    final openUdhaarTotal = projects��Q        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)��R        .fold<int>(0, (sum, p) => sum + (p.totalAmount - p.amountReceivedByShop));�h?�N    // New customers — those whose first-ever order falls within this month.��7    final allCustomerFirstDates = <String, DateTime>{};��    for (final p in projects) {��0      final date = p.committedAt ?? p.createdAt;��       final uid = p.customerUid;��4      if (!allCustomerFirstDates.containsKey(uid) ||��7          date.isBefore(allCustomerFirstDates[uid]!)) {��*        allCustomerFirstDates[uid] = date;��      }��    }��9    final uniqueCustomers = allCustomerFirstDates.entries��        .where((e) =>��*            e.value.isAfter(monthStart) &&��D            e.value.isBefore(monthEnd.add(const Duration(days: 1))))��        .length;�h?�    return _MonthMetrics(��%      committedCount: committedCount,��      revenue: revenue,��      openOrders: openOrders,��'      openUdhaarTotal: openUdhaarTotal,��$      newCustomers: uniqueCustomers,��    );��  }�h?�D  List<int> _last7DaysOrders(List<Project> projects, DateTime now) {��    final result = <int>[];��"    for (var i = 6; i >= 0; i--) {��=      final day = DateTime(now.year, now.month, now.day - i);��7      final nextDay = day.add(const Duration(days: 1));��(      final count = projects.where((p) {��2        final date = p.committedAt ?? p.createdAt;��;        return date.isAfter(day) && date.isBefore(nextDay);��      }).length;��      result.add(count);��    }��    return result;��  }�hNh?�(/// Single metric tile with delta arrow.��+class _MetricTile extends StatelessWidget {��  const _MetricTile({��    required this.label,��    required this.value,��    required this.delta,��    this.isRupee = false,��    this.onTap,��  });�h?�  final String label;��  final int value;��  final int delta;��  final bool isRupee;��  final VoidCallback? onTap;�h?�  @override��&  Widget build(BuildContext context) {��%    final theme = context.yugmaTheme;��G    final displayValue = isRupee ? '₹${formatInr(value)}' : '$value';��     final deltaColor = delta > 0��        ? theme.shopPrimary��        : delta < 0��            ? theme.shopCommit��"            : theme.shopTextMuted;��    final deltaIcon = delta > 0��        ? Icons.arrow_upward��        : delta < 0��"            ? Icons.arrow_downward��            : null;�h?�    return InkWell(��      onTap: onTap,��:      borderRadius: BorderRadius.circular(YugmaRadius.lg),��      child: Container(��7        padding: const EdgeInsets.all(YugmaSpacing.s4),��"        decoration: BoxDecoration(��#          color: theme.shopSurface,��>          borderRadius: BorderRadius.circular(YugmaRadius.lg),��'          boxShadow: YugmaShadows.card,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1215: �name��me��range�}�(�end�}�(�	character�K�line�Ku�start�}�(j�j  Kj�j  Kuu�selectionRange�}�(j�j  }�(j�j  Kj�j  Kuj�j  }�(j�j  Kj�j  Kuuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/persona_toggle.dart�h&j�j  h'�cC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart�h)�:apps\customer_app\lib\features\pariwar\persona_toggle.dart�uh*h,)��}�(h/]�(�P// =============================================================================��4// PersonaToggle — P2.2 Guest Mode persona toggle.��//��F// AC #1: persistent button bottom-right, labeled with current persona��2// AC #2: tapping opens sheet with persona options��1// AC #3: selecting a persona changes the UI tier��.// AC #4: current persona displayed in top bar��8// AC #5: stored in SharedPreferences, survives restarts��B// AC #6: updates DecisionCircle.currentActivePersona in Firestore��/// AC #7: hidden when guestModeEnabled is false��=// Edge #2: "Someone else" allows custom label (max 20 chars)��P// =============================================================================�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��Dimport 'package:firebase_remote_config/firebase_remote_config.dart';��'import 'package:flutter/material.dart';��'import 'package:flutter/services.dart';��8import 'package:flutter_riverpod/flutter_riverpod.dart';��(import 'package:lib_core/lib_core.dart';��<import 'package:shared_preferences/shared_preferences.dart';�h?�7/// Persona options — domain-grounded per P2.2 AC #2.��enum Persona {��  me('मैं'),��$  mummyJi('मम्मी जी'),��   papaJi('पापा जी'),��  bhabhi('भाभी'),��  dadi('दादी'),��"  chachaJi('चाचा जी'),��  other('कोई और');�h?�  const Persona(this.label);��  final String label;�h?�=  /// Whether this persona triggers the elder UI tier (P2.3).��%  bool get isElder => switch (this) {��        Persona.me => false,��         Persona.mummyJi => true,��        Persona.papaJi => true,��         Persona.bhabhi => false,��        Persona.dadi => true,��!        Persona.chachaJi => true,��        Persona.other => false,��      };�hNh?�:/// Current persona state — stored in SharedPreferences.��class PersonaState {��  const PersonaState({��    required this.persona,��    this.customLabel,��  });�h?�  final Persona persona;��  final String? customLabel;�h?�  String get displayLabel =>��5      persona == Persona.other && customLabel != null��          ? customLabel!��          : persona.label;�h?�&  bool get isElder => persona.isElder;�hNh?�K/// Provider for the current persona. Reads from SharedPreferences on init.��final personaProvider =��@    StateNotifierProvider<PersonaNotifier, PersonaState>((ref) {��  return PersonaNotifier();��});�h?�;class PersonaNotifier extends StateNotifier<PersonaState> {��F  PersonaNotifier() : super(const PersonaState(persona: Persona.me)) {��    _load();��  }�h?�  Future<void> _load() async {��8    final prefs = await SharedPreferences.getInstance();��5    final index = prefs.getInt('persona_index') ?? 0;��@    final customLabel = prefs.getString('persona_custom_label');��6    if (index >= 0 && index < Persona.values.length) {��      state = PersonaState(��'        persona: Persona.values[index],��!        customLabel: customLabel,��      );��    }��  }�h?�E  // F001 fix: write persona to Firestore (P2.2 AC #6) in addition to��K  // SharedPreferences, so the shopkeeper can see who is actively browsing.��I  Future<void> setPersona(Persona persona, {String? customLabel}) async {��E    state = PersonaState(persona: persona, customLabel: customLabel);��8    final prefs = await SharedPreferences.getInstance();��7    await prefs.setInt('persona_index', persona.index);��    if (customLabel != null) {��A      await prefs.setString('persona_custom_label', customLabel);��    } else {��1      await prefs.remove('persona_custom_label');��    }�h?�4    // Write to Firestore for shopkeeper visibility.��	    try {��8      final shopId = prefs.getString('current_shop_id');��6      final uid = prefs.getString('current_user_uid');��*      if (shopId != null && uid != null) {��(        await FirebaseFirestore.instance��             .collection('shops')��            .doc(shopId)��+            .collection('decision_circles')��            .doc(uid)��#            .set(<String, dynamic>{��/          'currentActivePersona': persona.name,��>          'personaDisplayLabel': customLabel ?? persona.label,��)          'isElderTier': persona.isElder,��4          'updatedAt': FieldValue.serverTimestamp(),��$        }, SetOptions(merge: true));��      }��    } catch (_) {��Q      // Firestore write is best-effort — don't block the local persona change.��    }��  }�hNh?�//// P2.2 AC #1: floating persona toggle button.��G/// Place this in a Stack at the bottom-right of every customer screen.��2class PersonaToggleButton extends ConsumerWidget {��)  const PersonaToggleButton({super.key});�h?�  @override��5  Widget build(BuildContext context, WidgetRef ref) {��4    // AC #7: hidden when guestModeEnabled is false.��Y    final guestModeEnabled = FirebaseRemoteConfig.instance.getBool('guest_mode_enabled');��:    if (!guestModeEnabled) return const SizedBox.shrink();�h?�4    final personaState = ref.watch(personaProvider);�h?�S    // F002 fix: removed hardcoded Positioned — parent screen controls placement.��    return Material(��"        color: Colors.transparent,��        child: InkWell(��7          onTap: () => _showPersonaSheet(context, ref),��>          borderRadius: BorderRadius.circular(YugmaRadius.lg),��          child: Container(��0            padding: const EdgeInsets.symmetric(��*              horizontal: YugmaSpacing.s3,��(              vertical: YugmaSpacing.s2,��            ),��&            decoration: BoxDecoration(��)              color: YugmaColors.surface,��B              borderRadius: BorderRadius.circular(YugmaRadius.lg),��+              boxShadow: YugmaShadows.card,��!              border: Border.all(��+                color: personaState.isElder��(                    ? YugmaColors.accent��*                    : YugmaColors.divider,��              ),��            ),��            child: Row(��-              mainAxisSize: MainAxisSize.min,��              children: [��                Icon(��'                  Icons.people_outline,��                  size: 16,��-                  color: YugmaColors.primary,��                ),��7                const SizedBox(width: YugmaSpacing.s1),��                Text(��,                  personaState.displayLabel,��#                  style: TextStyle(��4                    fontFamily: YugmaFonts.devaBody,��5                    fontSize: YugmaTypeScale.caption,��0                    fontWeight: FontWeight.w600,��3                    color: YugmaColors.textPrimary,��                  ),��                ),��              ],��            ),��          ),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1237: return;��    }�h?�K    state = AsyncData(current.copyWith(stage: CommitFlowStage.committing));�h?�@    final authProvider = ref.read(authProviderInstanceProvider);��;    final shopId = ref.read(shopIdProviderProvider).shopId;��&    final customerRepo = CustomerRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�0    final coordinator = PhoneUpgradeCoordinator(��!      authProvider: authProvider,��!      customerRepo: customerRepo,��    );�h?�	    try {��?      final result = await coordinator.upgradeAnonymousToPhone(��0        verificationId: current.verificationId!,��        otpCode: otpCode,��&        phoneE164: current.phoneE164!,��      );�h?�,      // Log analytics for the upgrade path.��'      Observability.analytics.logEvent(��0        name: AnalyticsEvents.authPhoneVerified,��B        parameters: PhoneUpgradeAnalyticsParams.forResult(result),��      );�h?�,      // Now execute the commit transaction.��      await _executeCommit(��)        customerPhone: current.phoneE164,��5        customerDisplayName: result.user.displayName,��      );��"    } on AuthException catch (e) {��,      _log.warning('OTP verify failed: $e');��(      state = AsyncData(CommitFlowState(��%        stage: CommitFlowStage.error,��'        errorMessage: _mapAuthError(e),��/        verificationId: current.verificationId,��%        phoneE164: current.phoneE164,��	      ));��    }��  }�h?�?  /// Execute the Firestore commit transaction via ProjectRepo.��  Future<void> _executeCommit({��    String? customerPhone,��     String? customerDisplayName,��  }) async {��&    final current = state.valueOrNull;��&    state = AsyncData(CommitFlowState(��(      stage: CommitFlowStage.committing,��.      verificationId: current?.verificationId,��5      phoneE164: current?.phoneE164 ?? customerPhone,��    ));�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�	    try {��1      await projectRepo.applyCustomerCommitPatch(��        _projectId,��#        ProjectCustomerCommitPatch(��'          customerPhone: customerPhone,��3          customerDisplayName: customerDisplayName,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1238: ),��      );�h?�@      // Read the committed project for the confirmation screen.��M      // If this read fails, the commit still succeeded — show confirmation��$      // with whatever data we have.��      Project? committed;��      try {��:        committed = await projectRepo.getById(_projectId);��       } on Exception catch (e) {��G        _log.warning('post-commit read failed (commit succeeded): $e');��      }�h?�2      _log.info('project committed: $_projectId');�h?�(      state = AsyncData(CommitFlowState(��)        stage: CommitFlowStage.committed,��!        phoneE164: customerPhone,��$        committedProject: committed,��	      ));��)    } on ProjectRepoException catch (e) {��4      _log.warning('commit transaction failed: $e');��(      state = AsyncData(CommitFlowState(��%        stage: CommitFlowStage.error,��         errorMessage: e.message,��!        phoneE164: customerPhone,��	      ));��    } on Exception catch (e) {��:      _log.warning('commit failed (network/unknown): $e');��(      state = AsyncData(CommitFlowState(��%        stage: CommitFlowStage.error,��         errorMessage: 'unknown',��!        phoneE164: customerPhone,��	      ));��    }��  }�h?�.  /// Reset to idle so the customer can retry.��  void retry() {��J    state = const AsyncData(CommitFlowState(stage: CommitFlowStage.idle));��  }�h?�9  /// Start a 60-second cooldown preventing OTP re-sends.��  void _startCooldown() {��    _otpCooldownSeconds = 60;��    _cooldownTimer?.cancel();��I    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {��      _otpCooldownSeconds--;��%      if (_otpCooldownSeconds <= 0) {��        timer.cancel();��         _otpCooldownSeconds = 0;��      }��@      // Trigger state rebuild so the UI reflects the countdown.��(      final current = state.valueOrNull;��      if (current != null) {��#        state = AsyncData(current);��      }��    });��  }�h?�8  /// Map AuthException codes to user-facing error keys.��.  /// The caller renders these via AppStrings.��0  static String _mapAuthError(AuthException e) {��    return switch (e.code) {��4      AuthErrorCode.invalidCode => 'otpInvalidCode',��4      AuthErrorCode.codeExpired => 'otpCodeExpired',��?      AuthErrorCode.invalidPhoneNumber => 'invalidPhoneNumber',��)      AuthErrorCode.network => 'network',��7      AuthErrorCode.quotaExhausted => 'quotaExhausted',��      _ => 'unknown',��    };��  }�hNh?ehtKhuKhvKhwKubhxj{m  hy]�u}�(jm  �j�m  K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1272: DraftState��range�}�(�end�}�(�	character�K�line�K!u�start�}�(jt  Kjt  Kuu�selectionRange�}�(jt  }�(jt  Kjt  Kujt  }�(jt  Kjt  Kuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&jt  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)�<apps\customer_app\lib\features\project\draft_controller.dart�uh*h,)��}�(h/]�(�P// =============================================================================��I// DraftController — Riverpod controller managing project draft state +��// Firestore writes.��//��// Per C3.1:��J//   AC #1: From SKU detail, tapping "add to list" creates a Project draft��K//   AC #2: Project doc at shops/sunil-trading-company/projects/{projectId}��//          with state="draft"��.//   AC #3: Line items added from selected SKU��M//   AC #4: Customer can add more items by browsing and tapping "add to list"��@//   AC #5: Draft is visible in a "My List" section from landing��//��F// Per Standing Rule 11: Project writes via ProjectCustomerPatch ONLY.��J// The draft creation uses a direct Firestore set (creating the document),��H// which is permitted because the customer is the author of a new draft.��7// Subsequent field mutations use ProjectCustomerPatch.��P// =============================================================================�h?�import 'dart:async';�h?�)import 'package:flutter/foundation.dart';��6import 'package:cloud_firestore/cloud_firestore.dart';��Dimport 'package:firebase_remote_config/firebase_remote_config.dart';��8import 'package:flutter_riverpod/flutter_riverpod.dart';��(import 'package:lib_core/lib_core.dart';�h?�(import 'package:customer_app/main.dart';�h?�'/// State for the active draft project.��class DraftState {��  const DraftState({��    required this.project,��    required this.lineItems,��  });�h?�K  /// The underlying Project document (may be null if no draft exists yet).��  final Project? project;�h?�J  /// Current line items in the draft. Kept in sync with Project.lineItems��I  /// but also serves as the source-of-truth for optimistic UI before the��  /// Firestore write lands.��!  final List<LineItem> lineItems;�h?�"  /// True if no draft exists yet.��;  bool get isEmpty => project == null && lineItems.isEmpty;�h?�0  /// The draft project ID, or null if no draft.��.  String? get projectId => project?.projectId;�h?�  DraftState copyWith({��    Project? project,��    List<LineItem>? lineItems,��  }) {��    return DraftState(��'      project: project ?? this.project,��-      lineItems: lineItems ?? this.lineItems,��    );��  }�hNh?�&/// Provider for the draft controller.��final draftControllerProvider =��7    AsyncNotifierProvider<DraftController, DraftState>(��  DraftController.new,��);�h?�9class DraftController extends AsyncNotifier<DraftState> {��  @override��$  Future<DraftState> build() async {��F    // On build, check if there's an existing draft for this customer.��@    final authProvider = ref.read(authProviderInstanceProvider);��*    final user = authProvider.currentUser;��    if (user == null) {��<      return const DraftState(project: null, lineItems: []);��    }�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��1    final firestore = FirebaseFirestore.instance;�h?�:    // Query for existing draft projects by this customer.��N    debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');��9    late final QuerySnapshot<Map<String, dynamic>> query;��	    try {��      query = await firestore��          .collection('shops')��          .doc(shopId)��!          .collection('projects')��4          .where('customerUid', isEqualTo: user.uid)��-          .where('state', isEqualTo: 'draft')��1          .orderBy('createdAt', descending: true)��          .limit(1)��          .get();��G      debugPrint('[DRAFT] query succeeded, docs=${query.docs.length}');��    } catch (e, st) {��-      debugPrint('[DRAFT] query FAILED: $e');��'      debugPrint('[DRAFT] stack: $st');��      rethrow;��    }�h?�     if (query.docs.isNotEmpty) {��#      final doc = query.docs.first;��      final raw = doc.data();��9      final project = Project.fromJson(<String, dynamic>{��        ...raw,��        'projectId': doc.id,��;        'createdAt': _normalizeTimestamp(raw['createdAt']),��;        'updatedAt': _normalizeTimestamp(raw['updatedAt']),��?        'committedAt': _normalizeTimestamp(raw['committedAt']),��5        'paidAt': _normalizeTimestamp(raw['paidAt']),��?        'deliveredAt': _normalizeTimestamp(raw['deliveredAt']),��	      });��      return DraftState(��        project: project,��%        lineItems: project.lineItems,��      );��    }�h?�:    return const DraftState(project: null, lineItems: []);��  }�h?�H  /// Add a SKU to the draft. Creates the Project document if it doesn't��O  /// exist yet. Returns true if the item was added (false if already present).��  ///��K  /// C3.2 Edge #1: optimistic UI — state updates before Firestore write.��/  Future<bool> addSku(InventorySku sku) async {��&    final current = state.valueOrNull;��&    if (current == null) return false;�h?�,    // Check if SKU is already in the draft.��    final alreadyExists =��A        current.lineItems.any((item) => item.skuId == sku.skuId);��$    if (alreadyExists) return false;�h?�    final newItem = LineItem(��       lineItemId: _generateId(),��      skuId: sku.skuId,��"      skuName: sku.nameDevanagari,��      quantity: 1,��"      unitPriceInr: sku.basePrice,��    );�h?�9    final updatedItems = [...current.lineItems, newItem];�h?�8    // Optimistic update: show the new item immediately.��A    state = AsyncData(current.copyWith(lineItems: updatedItems));�h?�"    if (current.project == null) {��$      // Create a new draft project.��.      await _createDraftProject(updatedItems);��    } else {��:      // Update the existing draft with the new line item.��L      await _updateDraftLineItems(current.project!.projectId, updatedItems);��    }�h?�    return true;��  }�h?�6  /// Remove a line item from the draft by lineItemId.��  ///��H  /// C3.2 AC #5: removing the last line item deletes the entire Project��&  /// document and resets draft state.��8  Future<void> removeLineItem(String lineItemId) async {��&    final current = state.valueOrNull;��;    if (current == null || current.project == null) return;�h?�    final updatedItems =��L        current.lineItems.where((i) => i.lineItemId != lineItemId).toList();�h?�    if (updatedItems.isEmpty) {��E      // AC #5 — last item removed: delete entire Project document.��F      // CR #4: delete first, then reset state. If delete fails, state��J      // stays intact so the user doesn't end up with an orphaned project.��      try {��9        await _deleteProject(current.project!.projectId);��J        state = const AsyncData(DraftState(project: null, lineItems: []));��      } catch (_) {��N        // Delete failed — restore the original state so the user can retry.��#        state = AsyncData(current);��      }��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1274: );��      }��      return item;��    }).toList();�h?�    // Optimistic update.��A    state = AsyncData(current.copyWith(lineItems: updatedItems));�h?�J    await _updateDraftLineItems(current.project!.projectId, updatedItems);��  }�h?�P  /// Re-insert a previously removed line item (undo action from swipe dismiss).��  ///��H  /// C3.2 AC #2: supports the undo snackbar. If the project was deleted��=  /// (last-item removal), this re-creates the draft project.��8  Future<void> undoRemoveLineItem(LineItem item) async {��&    final current = state.valueOrNull;��     if (current == null) return;�h?�6    final updatedItems = [...current.lineItems, item];�h?�    // Optimistic update.��A    state = AsyncData(current.copyWith(lineItems: updatedItems));�h?�"    if (current.project == null) {��D      // The project was deleted (AC #5 triggered) — re-create it.��.      await _createDraftProject(updatedItems);��    } else {��L      await _updateDraftLineItems(current.project!.projectId, updatedItems);��    }��  }�h?�=  /// Cancel the draft project entirely (draft -> cancelled).��$  Future<void> cancelDraft() async {��&    final current = state.valueOrNull;��;    if (current == null || current.project == null) return;�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�/    await projectRepo.applyCustomerCancelPatch(��!      current.project!.projectId,��)      const ProjectCustomerCancelPatch(),��    );�h?�    // Reset draft state.��F    state = const AsyncData(DraftState(project: null, lineItems: []));��  }�h?�P  // ---------------------------------------------------------------------------��  // Private helpers��P  // ---------------------------------------------------------------------------�h?�@  Future<void> _createDraftProject(List<LineItem> items) async {��@    final authProvider = ref.read(authProviderInstanceProvider);��*    final user = authProvider.currentUser;��    if (user == null) return;�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��1    final firestore = FirebaseFirestore.instance;�h?�$    final projectId = _generateId();��    final now = DateTime.now();�h?�H    // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.��(    final totalAmount = items.fold<int>(��      0,��-      (sum, item) => sum + item.lineTotalInr,��    );��*    final projectData = <String, dynamic>{��      'projectId': projectId,��      'shopId': shopId,��      'customerId': user.uid,��      'customerUid': user.uid,��      'state': 'draft',��!      'totalAmount': totalAmount,��       'amountReceivedByShop': 0,��%      'lineItemsCount': items.length,��9      'lineItems': items.map((e) => e.toJson()).toList(),��"      'unreadCountForCustomer': 0,��$      'unreadCountForShopkeeper': 0,��0      'createdAt': FieldValue.serverTimestamp(),��0      'updatedAt': FieldValue.serverTimestamp(),��    };�h?�    await firestore��        .collection('shops')��        .doc(shopId)��        .collection('projects')��        .doc(projectId)��        .set(projectData);�h?�K    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.��E    // decisionCircleEnabled is a Remote Config flag (default: true).��/    // Check via FirebaseRemoteConfig.instance.��3    final dcEnabled = FirebaseRemoteConfig.instance��5        .getBool(FeatureFlags.decisionCircleEnabled);��    if (dcEnabled) {��      await firestore��          .collection('shops')��          .doc(shopId)��)          .collection('decision_circles')��          .doc(projectId)��!          .set(<String, dynamic>{��        'projectId': projectId,��        'shopId': shopId,��'        'primaryCustomerUid': user.uid,��        'participants': [��          {��"            'sessionId': user.uid,��(            'personaLabel': 'मैं',��7            'lastSeenAt': FieldValue.serverTimestamp(),��          },��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1278: jt  �draftControllerProvider�jt  }�(jt  }�(jt  Kjt  K@ujt  }�(jt  Kjt  K=uuj t  }�(jt  }�(jt  Kjt  K=ujt  }�(jt  Kjt  K=uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&j�u  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htK=huKhvK@hwKubhxjt  hy]�u}�(jt  ]�(}�(jt  �jt  �()�jt  Kjt  �build�jt  }�(jt  }�(jt  Kjt  Kvujt  }�(jt  Kjt  KDuuj t  }�(jt  }�(jt  Kjt  KDujt  }�(jt  Kjt  KDuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&j�u  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htKDhuKhvKvhwKubhxj�u  hy]�u}�(jt  �jt  �(InventorySku sku)�jt  Kjt  �addSku�jt  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K|uuj t  }�(jt  }�(jt  Kjt  K|ujt  }�(jt  Kjt  K|uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&j�u  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htK|huKhvK�hwKubhxj�u  hy]�u}�(jt  �jt  �(String lineItemId)�jt  Kjt  �removeLineItem�jt  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K�uuj t  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K�uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&jv  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htK�huKhvK�hwKubhxj�u  hy]�u}�(jt  �jt  �$(String lineItemId, int newQuantity)�jt  Kjt  �updateQuantity�jt  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K�uuj t  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K�uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&jv  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htK�huKhvK�hwKubhxj�u  hy]�u}�(jt  �jt  �(LineItem item)�jt  Kjt  �undoRemoveLineItem�jt  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K�uuj t  }�(jt  }�(jt  K!jt  K�ujt  }�(jt  Kjt  K�uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&j&v  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htK�huKhvK�hwKubhxj�u  hy]�u}�(jt  �jt  �()�jt  Kjt  �cancelDraft�jt  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K�uuj t  }�(jt  }�(jt  Kjt  K�ujt  }�(jt  Kjt  K�uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&j5v  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htK�huKhvK�hwKubhxj�u  hy]�u}�(jt  �jt  �(List<LineItem> items)�jt  Kjt  �_createDraftProject�jt  }�(jt  }�(jt  Kjt  MPujt  }�(jt  Kjt  Muuj t  }�(jt  }�(jt  K"jt  Mujt  }�(jt  Kjt  Muuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&jDv  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htMhuKhvMPhwKubhxj�u  hy]�u}�(jt  �jt  �((String projectId, List<LineItem> items)�jt  Kjt  �_updateDraftLineItems�jt  }�(jt  }�(jt  Kjt  Mtujt  }�(jt  Kjt  MRuuj t  }�(jt  }�(jt  K$jt  MRujt  }�(jt  Kjt  MRuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&jSv  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htMRhuKhvMthwKubhxj�u  hy]�u}�(jt  �jt  �(String projectId)�jt  Kjt  �_deleteProject�jt  }�(jt  }�(jt  Kjt  M�ujt  }�(jt  Kjt  Mxuuj t  }�(jt  }�(jt  Kjt  Mxujt  }�(jt  Kjt  Mxuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&jbv  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htMxhuKhvM�hwKubhxj�u  hy]�u}�(jt  �jt  �()�jt  Kjt  �_generateId�jt  }�(jt  }�(jt  Kjt  M�ujt  }�(jt  Kjt  M�uuj t  }�(jt  }�(jt  Kjt  M�ujt  }�(jt  Kjt  M�uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&jqv  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htM�huKhvM�hwKubhxj�u  hy]�u}�(jt  �jt  �(Object? value)�jt  Kjt  �_normalizeTimestamp�jt  }�(jt  }�(jt  Kjt  M�ujt  }�(jt  Kjt  M�uuj t  }�(jt  }�(jt  K$jt  M�ujt  }�(jt  Kjt  M�uuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&j�v  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htM�huKhvM�hwKubhxj�u  hy]�uejt  �jt  Kjt  �DraftController�jt  }�(jt  }�(jt  Kjt  M�ujt  }�(jt  K jt  KBuuj t  }�(jt  }�(jt  Kjt  KBujt  }�(jt  Kjt  KBuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_controller.dart�h&j�v  h'�eC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart�h)j't  uh*h,)��}�(h/j*t  htKBhuK hvM�hwKubhxjt  uehxjgm  u}�(j5  �draft_list_screen�j7  j<  h&}�(j>  }�(j@  K jA  K ujB  }�(j@  M�jA  K uujD  j�v  h"}�(h$�pfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_list_screen.dart�h&j�v  h'�fC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart�h)�=apps\customer_app\lib\features\project\draft_list_screen.dart�uhy]�(}�(�children�]�(}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1292: �name��idle��range�}�(�end�}�(�	character�K�line�Ku�start�}�(jz  Kjz  Kuu�selectionRange�}�(jz  }�(jz  Kjz  Kujz  }�(jz  Kjz  Kuuh"}�(h$�qfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/payment_controller.dart�h&jz  h'�gC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart�h)�>apps\customer_app\lib\features\project\payment_controller.dart�uh*h,)��}�(h/]�(�P// =============================================================================��P// PaymentController — Riverpod controller managing the C3.5 UPI payment flow.��//��V// State machine: idle → launching → awaitingReturn → recording → paid | error��//��// Per C3.5:��9//   AC #1: UPI primary CTA + "other ways" secondary link��*//   AC #2: UPI deep link via url_launcher��N//   AC #5: committed → paid Firestore transaction (Triple Zero re-verified)��N//   AC #8: Triple Zero UPI invariant (am= == totalAmount, pa= == shop.upiVpa)��P// =============================================================================�h?�import 'dart:async';�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��8import 'package:flutter_riverpod/flutter_riverpod.dart';��(import 'package:lib_core/lib_core.dart';��&import 'package:logging/logging.dart';��0import 'package:url_launcher/url_launcher.dart';�h?�(import 'package:customer_app/main.dart';�h?�/// Stages of the payment flow.��enum PaymentFlowStage {��#  /// Ready — UPI button visible.��  idle,�h?�  /// UPI intent launching.��  launching,�h?�<  /// UPI app opened — waiting for the customer to return.��  awaitingReturn,�h?�%  /// Recording payment in Firestore.��  recording,�h?�0  /// Payment succeeded — Project is now paid.��  paid,�h?�  /// Something failed.��  error,�hNh?�)/// Immutable state for the payment flow.��class PaymentFlowState {��  const PaymentFlowState({��    required this.stage,��    this.project,��    this.errorMessage,��  });�h?�  final PaymentFlowStage stage;��  final Project? project;��  final String? errorMessage;�h?�  PaymentFlowState copyWith({��    PaymentFlowStage? stage,��    Project? project,��    String? errorMessage,��  }) {��    return PaymentFlowState(��!      stage: stage ?? this.stage,��'      project: project ?? this.project,��6      errorMessage: errorMessage ?? this.errorMessage,��    );��  }�hNh?�F/// Provider for the payment controller, scoped to a specific project.��?final paymentControllerProvider = AsyncNotifierProvider.family<��1    PaymentController, PaymentFlowState, String>(��  PaymentController.new,��);�h?�Oclass PaymentController extends FamilyAsyncNotifier<PaymentFlowState, String> {��9  static final Logger _log = Logger('PaymentController');�h?�  @override��4  Future<PaymentFlowState> build(String arg) async {��"    // Load the committed project.��;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );��3    final project = await projectRepo.getById(arg);�h?�    return PaymentFlowState(��#      stage: PaymentFlowStage.idle,��      project: project,��    );��  }�h?�  String get _projectId => arg;�h?�I  /// Launch UPI intent. Constructs the deep link per C3.5 AC #2 + AC #8.��!  Future<void> launchUpiPayment({��    required String shopVpa,��    required String shopName,��    required int totalAmount,��  }) async {��'    state = AsyncData(PaymentFlowState(��(      stage: PaymentFlowStage.launching,��*      project: state.valueOrNull?.project,��    ));�h?�K    // Build the UPI URI — Triple Zero invariant enforced by the builder.��*    final upiUri = UpiIntentBuilder.build(��      shopVpa: shopVpa,��      shopName: shopName,��      totalAmount: totalAmount,��      projectId: _projectId,��    );�h?�/    _log.info('launching UPI intent: $upiUri');�h?�	    try {��3      final canLaunch = await canLaunchUrl(upiUri);��      if (!canLaunch) {��3        // C3.5 edge case #1: no UPI app installed.��+        state = AsyncData(PaymentFlowState(��(          stage: PaymentFlowStage.error,��.          project: state.valueOrNull?.project,��#          errorMessage: 'noUpiApp',��        ));��        return;��      }�h?�D      await launchUrl(upiUri, mode: LaunchMode.externalApplication);�h?�:      // After launching, we transition to awaitingReturn.��C      // When the customer returns to the app, they tap "I paid" to��E      // trigger the Firestore transition. (Full UPI callback parsing��G      // is a depth-story enhancement — WS uses manual confirmation.)��)      state = AsyncData(PaymentFlowState(��/        stage: PaymentFlowStage.awaitingReturn,��,        project: state.valueOrNull?.project,��	      ));��    } on Exception catch (e) {��,      _log.warning('UPI launch failed: $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��%        errorMessage: 'launchFailed',��	      ));��    }��  }�h?�G  /// Customer selects COD. Transition committed → delivering (C3.6).��"  Future<void> selectCod() async {��'    state = AsyncData(PaymentFlowState(��(      stage: PaymentFlowStage.recording,��*      project: state.valueOrNull?.project,��    ));�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�	    try {��.      await projectRepo.applyCustomerCodPatch(��        _projectId,��(        const ProjectCustomerCodPatch(),��      );��<      final updated = await projectRepo.getById(_projectId);��-      _log.info('COD selected: $_projectId');��)      state = AsyncData(PaymentFlowState(��%        stage: PaymentFlowStage.paid,��        project: updated,��	      ));��)    } on ProjectRepoException catch (e) {��/      _log.warning('COD selection failed: $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��         errorMessage: e.message,��	      ));��    } on Exception catch (e) {��7      _log.warning('COD failed (network/unknown): $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��         errorMessage: 'unknown',��	      ));��    }��  }�h?�a  /// Customer self-reports bank transfer. Transition committed → awaiting_verification (C3.7).��+  Future<void> selectBankTransfer() async {��'    state = AsyncData(PaymentFlowState(��(      stage: PaymentFlowStage.recording,��*      project: state.valueOrNull?.project,��    ));�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�	    try {��7      await projectRepo.applyCustomerBankTransferPatch(��        _projectId,��1        const ProjectCustomerBankTransferPatch(),��      );��<      final updated = await projectRepo.getById(_projectId);��7      _log.info('bank transfer reported: $_projectId');��)      state = AsyncData(PaymentFlowState(��%        stage: PaymentFlowStage.paid,��        project: updated,��	      ));��)    } on ProjectRepoException catch (e) {��/      _log.warning('bank transfer failed: $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��         errorMessage: e.message,��	      ));��    } on Exception catch (e) {��A      _log.warning('bank transfer failed (network/unknown): $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��         errorMessage: 'unknown',��	      ));��    }��  }�h?�H  /// Customer confirms UPI payment was successful. Record in Firestore.��<  Future<void> confirmPayment({String? customerVpa}) async {��'    state = AsyncData(PaymentFlowState(��(      stage: PaymentFlowStage.recording,��*      project: state.valueOrNull?.project,��    ));�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�	    try {��2      await projectRepo.applyCustomerPaymentPatch(��        _projectId,��>        ProjectCustomerPaymentPatch(customerVpa: customerVpa),��      );�h?�0      // Read the paid project for confirmation.��9      final paid = await projectRepo.getById(_projectId);�h?�1      _log.info('payment recorded: $_projectId');�h?�)      state = AsyncData(PaymentFlowState(��%        stage: PaymentFlowStage.paid,��        project: paid,��	      ));��)    } on ProjectRepoException catch (e) {��3      _log.warning('payment recording failed: $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��         errorMessage: e.message,��	      ));��    } on Exception catch (e) {��;      _log.warning('payment failed (network/unknown): $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��         errorMessage: 'unknown',��	      ));��    }��  }�h?�  /// Reset to idle for retry.��  void retry() {��'    state = AsyncData(PaymentFlowState(��#      stage: PaymentFlowStage.idle,��       �*      project: state.valueOrNull?.project,��    ));��  }�hNh?ehtKhuKhvKhwKubhxj�y  hy]�u}�(j�y  �j�y  K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1668: // Rationale:��G//   1. The Cloud Function has no server-side secrets — it just reads��I//      Firestore docs and builds a URL. Every input is already available��//      client-side.��I//   2. Avoiding the Cloud Function dependency makes this adapter work in��A//      Phase 1 before the Cloud Function deploys — no blocker.��J//   3. When the Cloud Function deploys, swapping to a server-side call is��?//      a one-line change inside [openConversation] if desired.��//��B// See SAD §7 Function 2 for the canonical message body template.��P// =============================================================================�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��&import 'package:logging/logging.dart';�h?� import '../models/message.dart';��"import '../utils/format_inr.dart';��import 'comms_channel.dart';�h?�K/// WhatsApp fallback — returns [ExternalConversationHandle] that wraps a��:/// `wa.me` deep link with a Hindi prefilled message body.��4class CommsChannelWhatsApp implements CommsChannel {��J  /// Create the WhatsApp adapter. Takes a [FirebaseFirestore] instance so��K  /// [openConversation] can read the Shop + Project documents to build the��J  /// prefilled message with the same context SAD §7 Function 2 provides.��  CommsChannelWhatsApp({��)    required FirebaseFirestore firestore,��  }) : _firestore = firestore;�h?�%  final FirebaseFirestore _firestore;�h?�<  static final Logger _log = Logger('CommsChannelWhatsApp');�h?�  @override��/  Future<ConversationHandle> openConversation({��    required String shopId,��    required String projectId,��      �  }) async {��I    // Phase 1.9 code review cleanup (Agent A finding #4): explicit empty��N    // string rejection FIRST — before the `/` + `..` path traversal checks.��L    // Matches the CommsChannelFirestore validation exactly so both backends��/    // reject the same set of malformed inputs.��    if (shopId.isEmpty) {��(      throw const CommsChannelException(��+        CommsChannelErrorCode.unauthorized,��#        'shopId must not be empty',��      );��    }��8    if (shopId.contains('/') || shopId.contains('..')) {��"      throw CommsChannelException(��+        CommsChannelErrorCode.unauthorized,��6        'shopId contains illegal characters: $shopId',��      );��    }��    if (projectId.isEmpty) {��(      throw const CommsChannelException(��'        CommsChannelErrorCode.notFound,��&        'projectId must not be empty',��      );��    }��>    if (projectId.contains('/') || projectId.contains('..')) {��"      throw CommsChannelException(��'        CommsChannelErrorCode.notFound,��<        'projectId contains illegal characters: $projectId',��      );��    }�h?�E    // Read Shop + Project — 2 reads against the per-session budget��J    // (Standing Rule 1). Acceptable because wa.me fallback is an explicit��J    // user action (tap to open external chat), not a background listener.��@    final shopDoc = await _firestore.doc('shops/$shopId').get();��    if (!shopDoc.exists) {��"      throw CommsChannelException(��'        CommsChannelErrorCode.notFound,��!        'Shop $shopId not found',��      );��    }��'    final projectDoc = await _firestore��1        .doc('shops/$shopId/projects/$projectId')��        .get();��    if (!projectDoc.exists) {��"      throw CommsChannelException(��'        CommsChannelErrorCode.notFound,��7        'Project $projectId not found in shop $shopId',��      );��    }�h?�!    final shop = shopDoc.data()!;��'    final project = projectDoc.data()!;�h?�A    final whatsappRaw = (shop['whatsappNumber'] ?? '') as String;��F    final phoneDigits = whatsappRaw.replaceAll(RegExp(r'[^0-9]'), '');��    if (phoneDigits.isEmpty) {��"      throw CommsChannelException(��)        CommsChannelErrorCode.sendFailed,��8        'Shop $shopId has no whatsappNumber configured',��      );��    }�h?�    final displayName =��P        (shop['displayName'] ?? shop['displayNameEnglish'] ?? shopId) as String;��    final totalAmount =��O        _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;��    final lineItemsCount =��Z        _asInt(project['lineItemsCount'] ?? (project['lineItems'] as List?)?.length) ?? 0;�h?�$    final message = _buildHindiBody(��#      shopDisplayName: displayName,��      projectIdShort:��X          projectId.length <= 6 ? projectId : projectId.substring(projectId.length - 6),��      totalAmount: totalAmount,��%      lineItemsCount: lineItemsCount,��    );�h?�8    final encodedMessage = Uri.encodeComponent(message);��S    final launchUri = Uri.parse('https://wa.me/$phoneDigits?text=$encodedMessage');�h?�    _log.info(��D      'openConversation (wa.me): shop=$shopId, project=$projectId, '��      'phone=$phoneDigits',��    );�h?�&    return ExternalConversationHandle(��      shopId: shopId,��      projectId: projectId,��      launchUri: launchUri,��%      prefilledMessageHindi: message,��    );��  }�h?�  @override��  Future<void> sendText({��    required String shopId,��    required String projectId,��    required String authorUid,��*    required MessageAuthorRole authorRole,��    required String text,��  }) async {��&    throw const CommsChannelException(��)      CommsChannelErrorCode.notSupported,��J      'sendText is not supported on the WhatsApp backend. The wa.me deep '��K      'link launches the native WhatsApp app with a prefilled message — '��F      'the customer types there, not here. Call openConversation and '��J      'launch the returned ExternalConversationHandle.launchUri instead.',��    );��  }�h?�  @override��  Future<void> sendVoiceNote({��    required String shopId,��    required String projectId,��    required String authorUid,��*    required MessageAuthorRole authorRole,��     required String voiceNoteId,��!    required int durationSeconds,��  }) async {��&    throw const CommsChannelException(��)      CommsChannelErrorCode.notSupported,��L      'sendVoiceNote is not supported on the WhatsApp backend. Voice notes '��I      'must be recorded in the native WhatsApp app after the wa.me link '��      'launches.',��    );��  }�h?�  @override��)  Stream<List<Message>> observeMessages({��    required String shopId,��    required String projectId,��  }) {��'    return Stream<List<Message>>.error(��"      const CommsChannelException(��+        CommsChannelErrorCode.notSupported,��M        'observeMessages is not supported on the WhatsApp backend. WhatsApp '��G        'conversations are owned by the native app; this adapter only '��#        'provides the launch URL.',��      ),��    );��  }�h?�P  // ---------------------------------------------------------------------------��=  // Hindi message body (duplicates SAD §7 Function 2 logic)��P  // ---------------------------------------------------------------------------�h?�L  /// Build the prefilled Hindi message body. Mirrors SAD §7 Function 2 —��K  /// if the Cloud Function deploys and the team wants server-authoritative��J  /// message construction, swap this out for an HttpsCallable invocation.��  ///��G  /// **Vocabulary discipline:** this body uses plain Devanagari warmth��b  /// words per Constraint 10. No mythic vocabulary (`शुभ / मंगल / मंदिर /���  /// धर्म / तीर्थ / स्वागतम् / उत्पाद / गुणवत्ता / श्रेष्ठ`) — only `धन्यवाद`, plain��   /// nouns, and direct framing.��!  static String _buildHindiBody({��$    required String shopDisplayName,��#    required String projectIdShort,��    required int totalAmount,��     required int lineItemsCount,��  }) {��L    // Format INR with Western numerals per UX Spec §5.5 numerical guidance��J    // (Devanagari numerals are used only for dates/ordinals, not prices).��3    final formattedAmount = formatInr(totalAmount);�h?�    return [��!      '🛍️ $shopDisplayName',��	      '',��)      'ऑर्डर: $projectIdShort',��'      'कुल: ₹$formattedAmount',��3      'सामान: $lineItemsCount पीस',��	      '',��w      'नमस्ते! मेरा यह ऑर्डर है। कृपया मदद कीजिए।',��    ].join('\n');��  }�h?�%  static int? _asInt(Object? value) {��#    if (value == null) return null;��#    if (value is int) return value;��+    if (value is num) return value.toInt();��4    if (value is String) return int.tryParse(value);��    return null;��  }�hNh?ehtK1huKhvK3hwKubhxj��  hy]�u}�(j��  �j��  Kj��  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4846: deprecated���detail��c({required String sessionId, required String personaLabel, String? deviceId, DateTime? lastSeenAt})��kind�K	�name��DecisionCircleParticipant��range�}�(�end�}�(�	character�K"�line�Ku�start�}�(j� Kj� Kuu�selectionRange�}�(j� }�(j� K)j� Kuj� }�(j� Kj� Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j� h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)�5packages\lib_core\lib\src\models\decision_circle.dart�uh*h,)��}�(h/]�(�P// =============================================================================��'// DecisionCircle — Freezed model for��2//   /shops/{shopId}/decision_circles/{projectId}.��//��:// Per SAD §5 DecisionCircle (optional schema) + ADR-009.��/// Feature-flagged via `decisionCircleEnabled`.��//��J// The DecisionCircle is the Pariwar pillar's core primitive — it tracks��H// which family member is currently looking at the phone and maintains a��G// participant history. It is OPTIONAL: deleting it does not affect the��// Project (per ADR-009 AC #5).��P// =============================================================================�h?�<import 'package:freezed_annotation/freezed_annotation.dart';�h?�$part 'decision_circle.freezed.dart';��part 'decision_circle.g.dart';�h?�1/// A participant session in the decision circle.��@freezed��Bclass DecisionCircleParticipant with _$DecisionCircleParticipant {��+  const factory DecisionCircleParticipant({��    required String sessionId,��!    required String personaLabel,��    String? deviceId,��    DateTime? lastSeenAt,��"  }) = _DecisionCircleParticipant;�h?�J  factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>��0      _$DecisionCircleParticipantFromJson(json);�hNh?� /// The DecisionCircle document.��@freezed��,class DecisionCircle with _$DecisionCircle {��   const factory DecisionCircle({��    required String projectId,��    required String shopId,��'    required String primaryCustomerUid,�h?�F    /// Participant sessions — each one represents a persona who has��.    /// looked at this project on this device.��+    @Default(<DecisionCircleParticipant>[])��1    List<DecisionCircleParticipant> participants,�h?�M    /// The currently active persona label — updated when the device-holder��F    /// switches personas via P2.2 toggle. Shopkeeper sees this in the��8    /// project detail to know who is currently looking.��!    String? currentActivePersona,�h?�     required DateTime createdAt,��  }) = _DecisionCircle;�h?�?  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>��%      _$DecisionCircleFromJson(json);�hNh?ehtKhuKhvKhwK"ubhxj� hy]�u}�(j� �j� �(Map<String, dynamic> json)�j� K	j� �fromJson�j� }�(j� }�(j� K0j� Kuj� }�(j� Kj� Kuuj� }�(j� }�(j� K,j� Kuj� }�(j� K$j� Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htKhuKhvKhwK0ubhxj� hy]�uej� �j� Kj� �DecisionCircleParticipant�j� }�(j� }�(j� Kj� Kuj� }�(j� K j� Kuuj� }�(j� }�(j� Kj� Kuj� }�(j� Kj� Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j, h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htKhuK hvKhwKubhxj� u}�(j� ]�(}�(j� �j� ��({required String projectId, required String shopId, required String primaryCustomerUid, @Default(<DecisionCircleParticipant>[]) List<DecisionCircleParticipant> participants, String? currentActivePersona, required DateTime createdAt})�j� K	j� �DecisionCircle�j� }�(j� }�(j� Kj� K3uj� }�(j� Kj� K#uuj� }�(j� }�(j� Kj� K#uj� }�(j� Kj� K#uuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j< h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htK#huKhvK3hwKubhxj7 hy]�u}�(j� �j� �(Map<String, dynamic> json)�j� K	j� �fromJson�j� }�(j� }�(j� K%j� K6uj� }�(j� Kj� K5uuj� }�(j� }�(j� K!j� K5uj� }�(j� Kj� K5uuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&jK h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htK5huKhvK6hwK%ubhxj7 hy]�uej� �j� Kj� �DecisionCircle�j� }�(j� }�(j� Kj� K7uj� }�(j� K j� K"uuj� }�(j� }�(j� Kj� K"uj� }�(j� Kj� K"uuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&jX h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htK"huK hvK7hwKubhxj� uehxj� u}�(j5  �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4909: delivering,�h?�  @JsonValue('closed')��	  closed,�h?�%  @JsonValue('awaiting_verification')��  awaitingVerification,�h?�  @JsonValue('cancelled')��  cancelled,�hNh?�/// The Project document.��///��%/// Field partition (SAD §9 v1.0.4):��:///   Customer-owned: `occasion`, `unreadCountForCustomer`��E///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,��J///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,��I///                   `closedAt`, `customerDisplayName`, `customerPhone`,��J///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,��0///                   `unreadCountForShopkeeper`��H///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`��2///                   (Cloud Function writes only)��///��K/// Enforcement is at compile-time via the three sealed-union patch classes��J/// in `project_patch.dart`. Repository methods accept ONLY typed patches,��;/// never `Map<String, dynamic>`. See PRD Standing Rule 11.��@freezed��class Project with _$Project {��  const factory Project({��    // ---- Identity ----��    required String projectId,��    required String shopId,��    required String customerId,��     required String customerUid,�h?�:    // ---- Customer-owned fields (SAD §9 partition) ----�h?�F    /// Customer-owned. Set at Project creation, immutable thereafter.��Q    /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.��    String? occasion,�h?�;    /// Customer-owned. Reset to 0 on open by the customer.��+    @Default(0) int unreadCountForCustomer,�h?�:    // ---- Operator-owned fields (SAD §9 partition) ----�h?�M    /// Operator-owned. State machine transitions are gated by security rules��G    /// (special-cased `draft → cancelled` by customer is allowed via��=    /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).��4    @Default(ProjectState.draft) ProjectState state,�h?�I    /// Operator-owned. Negotiated total in INR (paise omitted for v1 —��7    /// almirah prices are round rupees at this scale).��     @Default(0) int totalAmount,�h?�L    /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**��L    /// must equal `totalAmount` at the `paid` state. Customer cannot write.��6    /// Enforced at CI by cross-tenant integrity test.��)    @Default(0) int amountReceivedByShop,�h?�B    /// Operator-owned. Denormalized line items for offline reads.��4    @Default(<LineItem>[]) List<LineItem> lineItems,�h?�E    /// Operator-owned. Set when customer enters phone OTP at commit.��    DateTime? committedAt,��    DateTime? paidAt,��    DateTime? deliveredAt,��    DateTime? closedAt,�h?�G    /// Operator-owned. Read from customer_memory or UPI intent return.��     String? customerDisplayName,��    String? customerPhone,��    String? customerVpa,�h?�F    /// Operator-owned. Links to the Pariwar pillar (feature-flagged).��    String? decisionCircleId,�h?�F    /// Operator-owned. Payment method chosen by customer at checkout.��H    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.��    String? paymentMethod,�h?�?    /// Operator-owned. Links to the ADR-010 accounting mirror.��    String? udhaarLedgerId,�h?�;    /// Operator-owned. Reset to 0 on open by any operator.��-    @Default(0) int unreadCountForShopkeeper,�h?�A    // ---- System-owned fields (Cloud Function writes only) ----�h?�G    /// System-owned. Short preview of the most recent chat message for��5    /// Project list rendering without an extra read.��    String? lastMessagePreview,�h?�K    /// System-owned. Monotonically advances via transactional get + set in��>    /// the new-message Cloud Function (SAD §9 invariant #3).��    DateTime? lastMessageAt,�h?�J    /// System-owned. Server timestamp on every write regardless of actor.��    DateTime? updatedAt,�h?�4    // ---- Timestamps (immutable after create) ----��     required DateTime createdAt,��  }) = _Project;�h?�8  factory Project.fromJson(Map<String, dynamic> json) =>��      _$ProjectFromJson(json);�h?�  const Project._();�h?�K  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at��H  /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).��J  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;�hNh?ehtKhuKhvKhwKubhxjo hy]�u}�(js �jt K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4921: ju �ProjectState�jw }�(jy }�(j{ Kj| K*uj} }�(j{ K j| Kuuj }�(jy }�(j{ Kj| Kuj} }�(j{ Kj| Kuuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j\ h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htKhuK hvK*hwKubhxje u}�(jp ]�(}�(js ��detail�X�  ({required String projectId, required String shopId, required String customerId, required String customerUid, String? occasion, @Default(0) int unreadCountForCustomer, @Default(ProjectState.draft) ProjectState state, @Default(0) int totalAmount, @Default(0) int amountReceivedByShop, @Default(<LineItem>[]) List<LineItem> lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, @Default(0) int unreadCountForShopkeeper, String? lastMessagePreview, DateTime? lastMessageAt, DateTime? updatedAt, required DateTime createdAt})�jt K	ju �Project�jw }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K=uuj }�(jy }�(j{ Kj| K=uj} }�(j{ Kj| K=uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&jm h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK=huKhvK�hwKubhxjg hy]�u}�(js �jj �(Map<String, dynamic> json)�jt K	ju �fromJson�jw }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuj }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j| h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxjg hy]�u}�(js �jj �()�jt K	ju h�jw }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuj }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j� h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxjg hy]�u}�(js �jt Kju �zeroCommissionSatisfied�jw }�(jy }�(j{ KJj| K�uj} }�(j{ Kj| K�uuj }�(jy }�(j{ K"j| K�uj} }�(j{ Kj| K�uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j� h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKJubhxjg hy]�uejs �jt Kju �Project�jw }�(jy }�(j{ Kj| K�uj} }�(j{ K j| K<uuj }�(jy }�(j{ K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4924: deprecated���detail��1({String? occasion, int? unreadCountForCustomer})��kind�K	�name��ProjectCustomerPatch��range�}�(�end�}�(�	character�K�line�K4u�start�}�(j� Kj� K+uu�selectionRange�}�(j� }�(j� K$j� K+uj� }�(j� Kj� K+uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)�3packages\lib_core\lib\src\models\project_patch.dart�uh*h,)��}�(h/]�(�P// =============================================================================��Q// Project patches — the three partition-scoped patch types for Project writes.��//��H// This file is the compile-time enforcement of PRD Standing Rule 11 and��-// SAD v1.0.4 §9 field-partition discipline.��//��Q// **Critical design note — why three SEPARATE classes, not one sealed union:**��//��Q// If these were variants of a single sealed `ProjectPatch` class, a customer_app��V// import of `ProjectPatch` would let the compiler accept `ProjectPatch.operator(...)`��S// calls — which is exactly the bug we're trying to prevent. By making them three��P// independent classes, the Dart import graph becomes the enforcement mechanism:��//��X//   - `customer_app` imports ONLY `ProjectCustomerPatch` + `ProjectCustomerCancelPatch`��Z//   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`��7//   - Cloud Functions import ONLY `ProjectSystemPatch`��//��K// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI��<// (PRD I6.12 AC #3) and by the negative compilation test at��G// `test/fails_to_compile/customer_app_constructs_operator_patch.dart`.��//��N// The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` and��;// `udhaar_ledger_patch.dart` follow the identical pattern.��P// =============================================================================�h?�<import 'package:freezed_annotation/freezed_annotation.dart';�h?�import 'line_item.dart';��import 'project.dart';�h?�"part 'project_patch.freezed.dart';�h?�P// -----------------------------------------------------------------------------��// Customer-owned patches��P// -----------------------------------------------------------------------------�h?�G/// Fields the customer_app is allowed to mutate on a Project document.��///��Q/// Partition per SAD §9 v1.0.4: customer-owned = `occasion` (at creation only),��O/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay��O/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.��@freezed��8class ProjectCustomerPatch with _$ProjectCustomerPatch {��&  const factory ProjectCustomerPatch({��N    /// Write-once at Project creation. Attempting to change after the Project��G    /// is no longer in `draft` state is rejected by the security rule.��    String? occasion,�h?�M    /// Reset to 0 by customer on project open. Monotonic — cannot increase��J    /// from customer side (the incrementing happens via new-message Cloud��M    /// Function writing to the operator's unread field, not the customer's).��     int? unreadCountForCustomer,��  }) = _ProjectCustomerPatch;�h?�!  const ProjectCustomerPatch._();�h?�J  /// Converts to a Firestore-ready map with only the non-null fields set.��)  Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��5    if (occasion != null) out['occasion'] = occasion;��)    if (unreadCountForCustomer != null) {��=      out['unreadCountForCustomer'] = unreadCountForCustomer;��    }��    return out;��  }�hNh?�J/// The one cross-partition customer mutation: cancelling a draft Project.��I/// Gated by a security rule that checks `resource.data.state == 'draft'`��J/// (PRD I6.12 edge case #1). If the Project has advanced past draft, this��(/// patch is rejected at the rule layer.��@freezed��Dclass ProjectCustomerCancelPatch with _$ProjectCustomerCancelPatch {��,  const factory ProjectCustomerCancelPatch({��8    @Default(ProjectState.cancelled) ProjectState state,��#  }) = _ProjectCustomerCancelPatch;�h?�'  const ProjectCustomerCancelPatch._();�h?�=  Map<String, Object?> toFirestoreMap() => <String, Object?>{��        'state': 'cancelled',��      };�hNh?�M/// The second cross-partition customer mutation: committing a draft Project.��///��P/// This is the PRD C3.4 "promote-to-operator-patch" — the customer_app writes��N/// operator-partition fields (`state`, `committedAt`, `amountReceivedByShop`,��J/// `customerPhone`, `customerDisplayName`) for this ONE gated transition.��///��=/// Security rule gate: `state in ['draft', 'negotiating'] &&��3/// request.auth.uid == resource.data.customerUid`.��///��K/// The repo method computes `totalAmount` from line items and enforces the��P/// Triple Zero invariant (`amountReceivedByShop == totalAmount`) at write time.��@freezed��Dclass ProjectCustomerCommitPatch with _$ProjectCustomerCommitPatch {��,  const factory ProjectCustomerCommitPatch({��J    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).��    String? customerPhone,�h?�H    /// Display name captured during the OTP flow (null if unavailable).��     String? customerDisplayName,��#  }) = _ProjectCustomerCommitPatch;�h?�'  const ProjectCustomerCommitPatch._();�h?�P  /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)��M  /// supplies `totalAmount` computed from line items — this patch does not��N  /// carry it because the repo transaction reads the authoritative line items��6  /// from the server snapshot, not from client state.��'  Map<String, Object?> toFirestoreMap({��    required int totalAmount,��  }) {��    return <String, Object?>{��      'state': 'committed',��B      // Triple Zero invariant — no commission, no platform fee.��!      'totalAmount': totalAmount,��*      'amountReceivedByShop': totalAmount,��@      if (customerPhone != null) 'customerPhone': customerPhone,��&      if (customerDisplayName != null)��3        'customerDisplayName': customerDisplayName,��    };��  }�hNh?�G/// The third cross-partition customer mutation: recording UPI payment.��///��E/// PRD C3.5 "committed → paid" transition. The customer_app writes��I/// operator-partition fields (`state`, `paidAt`, `customerVpa`) for this��B/// gated transition. Security rule gate: `state == 'committed' &&��3/// request.auth.uid == resource.data.customerUid`.��///��C/// Triple Zero invariant re-verified: the repo transaction asserts��F/// `amountReceivedByShop == totalAmount` (set at commit time by C3.4)��J/// before allowing the transition. If they diverge, the transition fails.��@freezed��Fclass ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {��-  const factory ProjectCustomerPaymentPatch({��H    /// UPI VPA the customer used (captured from the UPI intent return).��    String? customerVpa,��$  }) = _ProjectCustomerPaymentPatch;�h?�(  const ProjectCustomerPaymentPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��    return <String, Object?>{��      'state': 'paid',��:      if (customerVpa != null) 'customerVpa': customerVpa,��    };��  }�hNh?�H/// The fourth cross-partition customer mutation: selecting COD payment.��///��R/// PRD C3.6 — committed → delivering transition. Skips `paid` state entirely;��B/// the shopkeeper marks `paid` after collecting cash on delivery.��0/// Security rule gate: `state == 'committed' &&��3/// request.auth.uid == resource.data.customerUid`.��@freezed��>class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {��E  const factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;�h?�$  const ProjectCustomerCodPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��    return <String, Object?>{��      'state': 'delivering',��      'paymentMethod': 'cod',��    };��  }�hNh?�N/// The fifth cross-partition customer mutation: self-reporting bank transfer.��///��O/// PRD C3.7 — committed → awaiting_verification transition. The shopkeeper��9/// must manually verify the transfer and move to `paid`.��0/// Security rule gate: `state == 'committed' &&��3/// request.auth.uid == resource.data.customerUid`.��@freezed��Pclass ProjectCustomerBankTransferPatch with _$ProjectCustomerBankTransferPatch {��4  const factory ProjectCustomerBankTransferPatch() =��(      _ProjectCustomerBankTransferPatch;�h?�-  const ProjectCustomerBankTransferPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��    return <String, Object?>{��'      'state': 'awaiting_verification',��'      'paymentMethod': 'bank_transfer',��    };��  }�hNh?�P// -----------------------------------------------------------------------------��// Operator-owned patches��P// -----------------------------------------------------------------------------�h?�I/// Fields the shopkeeper_app is allowed to mutate on a Project document.��///��J/// Partition per SAD §9 v1.0.4. Includes the Triple Zero invariant field��D/// `amountReceivedByShop` which customer code paths MUST NOT write.��@freezed��8class ProjectOperatorPatch with _$ProjectOperatorPatch {��&  const factory ProjectOperatorPatch({��    ProjectState? state,��    int? totalAmount,�h?�L    /// Triple Zero invariant — at `paid` state, must equal `totalAmount`.��H    /// CI cross-tenant integrity test verifies this invariant every PR.��    int? amountReceivedByShop,�h?�    List<LineItem>? lineItems,��    DateTime? committedAt,��    DateTime? paidAt,��    DateTime? deliveredAt,��    DateTime? closedAt,��     String? customerDisplayName,��    String? customerPhone,��    String? customerVpa,��    String? decisionCircleId,��    String? paymentMethod,��    String? udhaarLedgerId,��"    int? unreadCountForShopkeeper,��  }) = _ProjectOperatorPatch;�h?�!  const ProjectOperatorPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��2    if (state != null) out['state'] = state!.name;��>    if (totalAmount != null) out['totalAmount'] = totalAmount;��'    if (amountReceivedByShop != null) {��9      out['amountReceivedByShop'] = amountReceivedByShop;��    }��    if (lineItems != null) {��D      out['lineItems'] = lineItems!.map((e) => e.toJson()).toList();��    }��>    if (committedAt != null) out['committedAt'] = committedAt;��/    if (paidAt != null) out['paidAt'] = paidAt;��>    if (deliveredAt != null) out['deliveredAt'] = deliveredAt;��5    if (closedAt != null) out['closedAt'] = closedAt;��&    if (customerDisplayName != null) {��7      out['customerDisplayName'] = customerDisplayName;��    }��D    if (customerPhone != null) out['customerPhone'] = customerPhone;��>    if (customerVpa != null) out['customerVpa'] = customerVpa;��M    if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;��D    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;��G    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;��+    if (unreadCountForShopkeeper != null) {��A      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;��    }��    return out;��  }�hNh?�L/// Operator cross-partition mutation: reverting a committed Project back to��B/// `draft` (PRD I6.12 edge case #2). Writes an audit log entry to��E/// `shops/{shopId}/audit/{eventId}` as part of the same transaction.��///��H/// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALL��H/// downstream state timestamps AND the Triple Zero invariant field must��J/// be nulled when reverting, otherwise a Project that was paid/delivered/��G/// closed and then reverted to draft would carry stale timestamps from��C/// its prior state machine path. The security rule at §6 enforces��F/// `state == 'draft'` → `paidAt == null AND deliveredAt == null AND��4/// closedAt == null AND amountReceivedByShop == 0`.��@freezed��Dclass ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {��,  const factory ProjectOperatorRevertPatch({��"    required String revertedByUid,��    required String reason,��#  }) = _ProjectOperatorRevertPatch;�h?�'  const ProjectOperatorRevertPatch._();�h?�=  Map<String, Object?> toFirestoreMap() => <String, Object?>{��        'state': 'draft',��M        // Null every downstream timestamp — the revert returns the Project��F        // to the draft state machine root, so any paidAt/deliveredAt/��H        // closedAt recorded under the committed subtree is now invalid.��        'committedAt': null,��        'paidAt': null,��        'deliveredAt': null,��        'closedAt': null,��I        // Reset the Triple Zero invariant field. A paid Project reverted��J        // to draft must not carry a non-zero amountReceivedByShop because��G        // the `paid` state is no longer reachable from `draft` without��5        // going through C3.5 UPI payment flow again.��"        'amountReceivedByShop': 0,��F        // Audit trail — who reverted and why (written alongside the��6        // transaction that modifies the Project doc).��'        'revertedByUid': revertedByUid,��        'revertReason': reason,��      };�hNh?�P// -----------------------------------------------------------------------------��.// System-owned patches (Cloud Functions only)��P// -----------------------------------------------------------------------------�h?�L/// Fields only Cloud Functions are allowed to mutate on a Project document.��K/// All three fields maintain monotonic invariants — `lastMessageAt` uses��P/// `FieldValue.serverTimestamp()` + transactional get per SAD §9 invariant #3.��@freezed��4class ProjectSystemPatch with _$ProjectSystemPatch {��$  const factory ProjectSystemPatch({��    String? lastMessagePreview,��    DateTime? lastMessageAt,��    DateTime? updatedAt,��  }) = _ProjectSystemPatch;�h?�  const ProjectSystemPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��%    if (lastMessagePreview != null) {��5      out['lastMessagePreview'] = lastMessagePreview;��    }��D    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;��8    if (updatedAt != null) out['updatedAt'] = updatedAt;��    return out;��  }�hNh?ehtK+huKhvK4hwKubhxj� hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K!j� K6uj� }�(j� Kj� K6uuj� }�(j� }�(j� Kj� K6uj� }�(j� Kj� K6uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK6huKhvK6hwK!ubhxj� hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K@uj� }�(j� Kj� K9uuj� }�(j� }�(j� K%j� K9uj� }�(j� Kj� K9uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j  h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK9huKhvK@hwKubhxj� hy]�uej� �j� Kj� �ProjectCustomerPatch�j� }�(j� }�(j� Kj� KAuj� }�(j� K j� K*uuj� }�(j� }�(j� Kj� K*uj� }�(j� Kj� K*uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4925:  h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK*huK hvKAhwKubhxj� u}�(j� ]�(}�(j� �j� �7({@Default(ProjectState.cancelled) ProjectState state})�j� K	j� �ProjectCustomerCancelPatch�j� }�(j� }�(j� K#j� KKuj� }�(j� Kj� KIuuj� }�(j� }�(j� K*j� KIuj� }�(j� Kj� KIuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKIhuKhvKKhwK#ubhxj hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K'j� KMuj� }�(j� Kj� KMuuj� }�(j� }�(j� K$j� KMuj� }�(j� K#j� KMuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j+ h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKMhuKhvKMhwK'ubhxj hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� KQuj� }�(j� Kj� KOuuj� }�(j� }�(j� K%j� KOuj� }�(j� Kj� KOuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j: h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKOhuKhvKQhwKubhxj hy]�uej� �j� Kj� �ProjectCustomerCancelPatch�j� }�(j� }�(j� Kj� KRuj� }�(j� K j� KHuuj� }�(j� }�(j� K j� KHuj� }�(j� Kj� KHuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jG h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKHhuK hvKRhwKubhxj� u}�(j� ]�(}�(j� �j� �6({String? customerPhone, String? customerDisplayName})�j� K	j� �ProjectCustomerCommitPatch�j� }�(j� }�(j� K#j� Kguj� }�(j� Kj� Kauuj� }�(j� }�(j� K*j� Kauj� }�(j� Kj� Kauuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jW h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKahuKhvKghwK#ubhxjR hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K'j� Kiuj� }�(j� Kj� Kiuuj� }�(j� }�(j� K$j� Kiuj� }�(j� K#j� Kiuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&je h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKihuKhvKihwK'ubhxjR hy]�u}�(j� �j� �({required int totalAmount})�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K{uj� }�(j� Kj� Kouuj� }�(j� }�(j� K%j� Kouj� }�(j� Kj� Kouuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jt h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKohuKhvK{hwKubhxjR hy]�uej� �j� Kj� �ProjectCustomerCommitPatch�j� }�(j� }�(j� Kj� K|uj� }�(j� K j� K`uuj� }�(j� }�(j� K j� K`uj� }�(j� Kj� K`uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK`huK hvK|hwKubhxj� u}�(j� ]�(}�(j� �j� �({String? customerVpa})�j� K	j� �ProjectCustomerPaymentPatch�j� }�(j� }�(j� K$j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K+j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK$ubhxj� hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K(j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� K$j� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK(ubhxj� hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj� hy]�uej� �j� Kj� �ProjectCustomerPaymentPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� K!j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� �()�j� K	j� �ProjectCustomerCodPatch�j� }�(j� }�(j� KEj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K'j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKEubhxj� hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K$j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K!j� K�uj� }�(j� K j� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK$ubhxj� hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj� hy]�uej� �j� Kj� �ProjectCustomerCodPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� �()�j� K	j� � ProjectCustomerBankTransferPatch�j� }�(j� }�(j� K(j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K0j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK(ubhxj  hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K-j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K*j� K�uj� }�(j� K)j� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK-ubhxj  hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j" h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj  hy]�uej� �j� Kj� � ProjectCustomerBankTransferPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� K&j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j/ h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� Xd  ({ProjectState? state, int? totalAmount, int? amountReceivedByShop, List<LineItem>? lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, int? unreadCountForShopkeeper})�j� K	j� �ProjectOperatorPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K$j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j? h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj: hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K!j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jM h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK!ubhxj: hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j\ h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj: hy]�uej� �j� Kj� �ProjectOperatorPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&ji h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� �9({required String revertedByUid, required String reason})�j� K	j� �ProjectOperatorRevertPatch�j� }�(j� }�(j� K#j� Muj� }�(j� Kj� Muuj� }�(j� }�(j� K*j� Muj� }�(j� Kj� Muuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jy h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htMhuKhvMhwK#ubhxjt hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K'j� Muj� }�(j� Kj� Muuj� }�(j� }�(j� K$j� Muj� }�(j� K#j� Muuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htMhuKhvMhwK'ubhxjt hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� M'uj� }�(j� Kj� Muuj� }�(j� }�(j� K%j� Muj� }�(j� Kj� Muuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htMhuKhvM'hwKubhxjt hy]�uej� �j� Kj� �ProjectOperatorRevertPatch�j� }�(j� }�(j� Kj� M(uj� }�(j� K j� M
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4982: deprecated���detail��P({required FirebaseFirestore firestore, required ShopIdProvider shopIdProvider})��kind�K	�name��ChatThreadRepo��range�}�(�end�}�(�	character�K)�line�Ku�start�}�(j�" Kj�" Kuu�selectionRange�}�(j�" }�(j�" Kj�" Kuj�" }�(j�" Kj�" Kuuh"}�(h$�ofile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/chat_thread_repo.dart�h&j�" h'�eC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\chat_thread_repo.dart�h)�<packages\lib_core\lib\src\repositories\chat_thread_repo.dart�uh*h,)��}�(h/]�(�P// =============================================================================��?// ChatThreadRepo — same partition discipline as ProjectRepo.��//��H// Per PRD Standing Rule 11: participant (customer) / operator / system.��4// See `project_repo.dart` for the design rationale.��P// =============================================================================�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��&import 'package:logging/logging.dart';�h?�$import '../models/chat_thread.dart';��*import '../models/chat_thread_patch.dart';��"import '../shop_id_provider.dart';�h?�class ChatThreadRepo {��  ChatThreadRepo({��)    required FirebaseFirestore firestore,��+    required ShopIdProvider shopIdProvider,��  })  : _firestore = firestore,��)        _shopIdProvider = shopIdProvider;�h?�%  final FirebaseFirestore _firestore;��'  final ShopIdProvider _shopIdProvider;��6  static final Logger _log = Logger('ChatThreadRepo');�h?�<  CollectionReference<Map<String, dynamic>> _collection() =>��      _firestore��          .collection('shops')��&          .doc(_shopIdProvider.shopId)��%          .collection('chatThreads');�h?�6  Future<ChatThread?> getById(String threadId) async {��9    final snap = await _collection().doc(threadId).get();��"    if (!snap.exists) return null;��1    return ChatThread.fromJson(<String, dynamic>{��      ...snap.data()!,��      'threadId': threadId,��    });��  }�h?�3  Stream<ChatThread?> watchById(String threadId) =>��:      _collection().doc(threadId).snapshots().map((snap) {��&        if (!snap.exists) return null;��5        return ChatThread.fromJson(<String, dynamic>{��          ...snap.data()!,��          'threadId': threadId,��        });��	      });�h?�%  Future<void> applyParticipantPatch(��    String threadId,��%    ChatThreadParticipantPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) return;��H    await _collection().doc(threadId).set(map, SetOptions(merge: true));��?    _log.info('participant patch applied: threadId=$threadId');��  }�h?�"  Future<void> applyOperatorPatch(��    String threadId,��"    ChatThreadOperatorPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) return;��H    await _collection().doc(threadId).set(map, SetOptions(merge: true));��<    _log.info('operator patch applied: threadId=$threadId');��  }�h?�   Future<void> applySystemPatch(��    String threadId,��     ChatThreadSystemPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) return;��H    await _collection().doc(threadId).set(map, SetOptions(merge: true));��  }�hNh?ehtKhuKhvKhwK)ubhxj�" hy]�u}�(j�" �j�" Kj�" �
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5005: deprecated���detail��(this.code, this.message)��kind�K	�name��ProjectRepoException��range�}�(�end�}�(�	character�K6�line�K2u�start�}�(j�+ Kj�+ K2uu�selectionRange�}�(j�+ }�(j�+ Kj�+ K2uj�+ }�(j�+ Kj�+ K2uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�+ h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)�8packages\lib_core\lib\src\repositories\project_repo.dart�uh*h,)��}�(h/]�(�P// =============================================================================��P// ProjectRepo — the ONLY way to write to the /shops/{shopId}/projects/* path.��//��D// Per PRD I6.12 AC #2 and Standing Rule 11: this repository exposes��?// partition-scoped typed write methods — there is no generic��I// `updateProject(Map<String, dynamic>)` method. Static analysis enforces��M// that nowhere in the codebase does a Firestore `.update({...})` call target��// the `projects` path.��//��!// Typed partition-write methods:��N//   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   — customer_app��P//   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   — shopkeeper_app��Q//   3. applySystemPatch(projectId, ProjectSystemPatch)       — Cloud Functions��//��J// Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):��G//   4. applyCustomerCancelPatch(projectId, ProjectCustomerCancelPatch)��K//      — the one customer cross-partition mutation: draft → cancelled.��E//      Gated by a security rule on `resource.data.state == 'draft'`.��H//      Wrapped in a Firestore transaction that re-verifies server-side.��//��I// **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly��H// three write methods". The spirit of the rule is "no generic Map-based��K// update method that defeats partition enforcement" — and that spirit is��H// fully preserved here (every method takes a typed patch, no Maps). The��G// 4th method covers the explicit PRD edge case #1 and is itself typed.��D// The count discrepancy is acknowledged as a Sprint 2.1 code-review��I// clarification — see queued PRD patch note to bump AC #2 wording from��A// "exactly three" to "exactly three partition writes + one typed��,// cross-partition cancel for edge case #1".��//��// Partition enforcement:��P//   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch��R//   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch��3//   Cloud Functions import only ProjectSystemPatch��//��L// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI.��P// =============================================================================�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��&import 'package:logging/logging.dart';�h?� import '../models/project.dart';��&import '../models/project_patch.dart';��,import '../services/read_budget_meter.dart';��"import '../shop_id_provider.dart';�h?�M/// Exceptions thrown when a patch violates a runtime invariant that the type��L/// system couldn't catch (e.g. transaction failure, cross-partition attempt��C/// from a reflection-based code path, forbidden state transition).��1class ProjectRepoException implements Exception {��6  const ProjectRepoException(this.code, this.message);��  final String code;��  final String message;��  @override��?  String toString() => 'ProjectRepoException($code): $message';�hNh?�/// The Project repository.��///��E/// Construct with a [FirebaseFirestore] + [ShopIdProvider] pair. The��H/// `shopId` is resolved from the provider at every write so there is no��L/// risk of a repository instance leaking between tenants in the test suite.��class ProjectRepo {��  ProjectRepo({��)    required FirebaseFirestore firestore,��+    required ShopIdProvider shopIdProvider,��    ReadBudgetMeter? meter,��  })  : _firestore = firestore,��)        _shopIdProvider = shopIdProvider,��        _meter = meter;�h?�%  final FirebaseFirestore _firestore;��'  final ShopIdProvider _shopIdProvider;��   final ReadBudgetMeter? _meter;��3  static final Logger _log = Logger('ProjectRepo');�h?�D  CollectionReference<Map<String, dynamic>> _projectsCollection() =>��      _firestore��          .collection('shops')��&          .doc(_shopIdProvider.shopId)��"          .collection('projects');�h?�%  /// Read a single Project document.��4  Future<Project?> getById(String projectId) async {��    _meter?.trackRead();��B    final snap = await _projectsCollection().doc(projectId).get();��"    if (!snap.exists) return null;��.    return Project.fromJson(<String, dynamic>{��      ...snap.data()!,��      'projectId': projectId,��    });��  }�h?�3  /// Stream a Project document for reactive reads.��1  Stream<Project?> watchById(String projectId) =>��C      _projectsCollection().doc(projectId).snapshots().map((snap) {��&        if (!snap.exists) return null;��2        return Project.fromJson(<String, dynamic>{��          ...snap.data()!,��!          'projectId': projectId,��        });��	      });�h?�P  // ---------------------------------------------------------------------------��4  // The three — and only three — write methods.��P  // ---------------------------------------------------------------------------�h?�C  /// Customer-owned field writes. Called only from `customer_app`.��"  Future<void> applyCustomerPatch(��    String projectId,��    ProjectCustomerPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) {��Z      _log.fine('applyCustomerPatch(projectId=$projectId) with empty patch — skipping');��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5007: return;��    }��4    map['updatedAt'] = FieldValue.serverTimestamp();��    await _projectsCollection()��        .doc(projectId)��+        .set(map, SetOptions(merge: true));��Z    _log.info('operator patch applied: projectId=$projectId fields=${map.keys.toList()}');��  }�h?�B  /// System-owned field writes. Called only from Cloud Functions.��   Future<void> applySystemPatch(��    String projectId,��    ProjectSystemPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) return;��4    map['updatedAt'] = FieldValue.serverTimestamp();��    await _projectsCollection()��        .doc(projectId)��+        .set(map, SetOptions(merge: true));��  }�h?�O  /// Typed customer cross-partition COD — committed → delivering per C3.6.��J  /// Skips `paid` state; the shopkeeper marks paid after collecting cash.��%  Future<void> applyCustomerCodPatch(��    String projectId,��"    ProjectCustomerCodPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    await _firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��P        throw const ProjectRepoException('not-found', 'Project does not exist');��      }��<      final currentState = snap.data()!['state'] as String?;��(      if (currentState != 'committed') {��#        throw ProjectRepoException(��%          'invalid-state-transition',��P          'Cannot select COD in state $currentState — only committed allowed',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5008: );��      }��)      final map = patch.toFirestoreMap();��6      map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��B    _log.info('customer COD patch applied: projectId=$projectId');��  }�h?�Z  /// Typed customer cross-partition bank transfer — committed → awaiting_verification��G  /// per C3.7. The shopkeeper must manually verify and move to `paid`.��.  Future<void> applyCustomerBankTransferPatch(��    String projectId,��+    ProjectCustomerBankTransferPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    await _firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��P        throw const ProjectRepoException('not-found', 'Project does not exist');��      }��<      final currentState = snap.data()!['state'] as String?;��(      if (currentState != 'committed') {��#        throw ProjectRepoException(��%          'invalid-state-transition',��R          'Cannot select bank transfer in state $currentState — only committed',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5009: );��      }��)      final map = patch.toFirestoreMap();��6      map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��L    _log.info('customer bank transfer patch applied: projectId=$projectId');��  }�h?�R  /// Typed customer cross-partition payment — the committed → paid transition��M  /// per PRD C3.5. Re-verifies the Triple Zero invariant at transition time:��N  /// `amountReceivedByShop == totalAmount` must hold (set at commit by C3.4).��  ///��G  /// Throws [ProjectRepoException] if the precondition fails or if the��(  /// Triple Zero invariant is violated.��)  Future<void> applyCustomerPaymentPatch(��    String projectId,��&    ProjectCustomerPaymentPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    await _firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��)        throw const ProjectRepoException(��          'not-found',��#          'Project does not exist',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5010: );��      }��       final data = snap.data()!;��4      final currentState = data['state'] as String?;��(      if (currentState != 'committed') {��#        throw ProjectRepoException(��%          'invalid-state-transition',��:          'Cannot pay Project in state $currentState — '��2          'only committed can transition to paid',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5011: );��      }�h?�I      // Re-verify Triple Zero invariant before allowing paid transition.��F      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;��L      final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;��$      if (received != totalAmount) {��#        throw ProjectRepoException(��"          'triple-zero-violation',��O          'amountReceivedByShop ($received) != totalAmount ($totalAmount) — '��E          'Triple Zero invariant violated, refusing paid transition',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5012: );��      }�h?�)      final map = patch.toFirestoreMap();��3      map['paidAt'] = FieldValue.serverTimestamp();��6      map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��F    _log.info('customer payment patch applied: projectId=$projectId');��  }�h?�S  /// Typed customer cross-partition commit — the draft/negotiating → committed��L  /// transition per PRD C3.4. This is the "promote-to-operator-patch" path:��F  /// the customer writes operator-partition fields for this one gated��K  /// transition. Security rules enforce `state in ['draft', 'negotiating']��8  /// && request.auth.uid == resource.data.customerUid`.��  ///��  /// The transaction:��-  ///   1. Reads the current Project snapshot��4  ///   2. Asserts state is 'draft' or 'negotiating'��M  ///   3. Computes totalAmount from sum(lineItems[].quantity * unitPriceInr)��J  ///   4. Sets amountReceivedByShop = totalAmount (Triple Zero invariant)��M  ///   5. Sets state = 'committed' + committedAt + customerPhone/DisplayName��  ///��>  /// Throws [ProjectRepoException] if the precondition fails.��(  Future<void> applyCustomerCommitPatch(��    String projectId,��%    ProjectCustomerCommitPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    await _firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��)        throw const ProjectRepoException(��          'not-found',��#          'Project does not exist',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5013: );��      }��       final data = snap.data()!;��4      final currentState = data['state'] as String?;��E      if (currentState != 'draft' && currentState != 'negotiating') {��#        throw ProjectRepoException(��%          'invalid-state-transition',��=          'Cannot commit Project in state $currentState — '��B          'only draft or negotiating can transition to committed',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5014: );��      }�h?�I      // Compute totalAmount from server-side line items (authoritative).��J      final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];��      if (rawItems.isEmpty) {��)        throw const ProjectRepoException(��          'empty-cart',��7          'Cannot commit a Project with no line items',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5015: );��      }��      var totalAmount = 0;��#      for (final raw in rawItems) {��1        final item = raw as Map<String, dynamic>;��=        final qty = (item['quantity'] as num?)?.toInt() ?? 1;��C        final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;��#        totalAmount += qty * price;��      }��      if (totalAmount <= 0) {��#        throw ProjectRepoException(��          'zero-amount',��B          'Cannot commit a Project with totalAmount=$totalAmount',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5016: );��      }�h?�A      final map = patch.toFirestoreMap(totalAmount: totalAmount);��8      map['committedAt'] = FieldValue.serverTimestamp();��6      map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��E    _log.info('customer commit patch applied: projectId=$projectId');��  }�h?�G  /// Typed customer cross-partition cancel — the ONE cross-partition��K  /// mutation customers are allowed per PRD I6.12 edge case #1. Gated by a��H  /// security rule checking `resource.data.state == 'draft'`. Runs in a��J  /// Firestore transaction so the precondition is re-verified server-side��F  /// and the client cannot replay an offline cancel against a Project��(  /// that has already moved past draft.��  ///��J  /// Accepts [ProjectCustomerCancelPatch] (rather than bare projectId) to��H  /// stay consistent with the typed-patch discipline of the other write��I  /// methods — even though the patch is currently a zero-field marker.��E  /// Future extensions (e.g., a cancel reason field) go on the patch��3  /// class without changing this method signature.��(  Future<void> applyCustomerCancelPatch(��    String projectId,��%    ProjectCustomerCancelPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    await _firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��)        throw const ProjectRepoException(��          'not-found',��#          'Project does not exist',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5017: );��      }��<      final currentState = snap.data()!['state'] as String?;��$      if (currentState != 'draft') {��#        throw ProjectRepoException(��%          'invalid-state-transition',��=          'Cannot cancel Project in state $currentState — '��2          'only draft is cancellable by customer',��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5018: );��      }��)      final map = patch.toFirestoreMap();��6      map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��E    _log.info('customer cancel patch applied: projectId=$projectId');��  }�hNh?ehtK2huKhvK2hwK6ubhxj�+ hy]�u}�(j�+ �j�+ Kj�+ �code�j�+ }�(j�+ }�(j�+ Kj�+ K3uj�+ }�(j�+ Kj�+ K3uuj�+ }�(j�+ }�(j�+ Kj�+ K3uj�+ }�(j�+ Kj�+ K3uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&jV- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK3huKhvK3hwKubhxj�+ hy]�u}�(j�+ �j�+ Kj�+ �message�j�+ }�(j�+ }�(j�+ Kj�+ K4uj�+ }�(j�+ Kj�+ K4uuj�+ }�(j�+ }�(j�+ Kj�+ K4uj�+ }�(j�+ Kj�+ K4uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&jd- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK4huKhvK4hwKubhxj�+ hy]�u}�(j�+ �j�+ �()�j�+ Kj�+ �toString�j�+ }�(j�+ }�(j�+ K?j�+ K6uj�+ }�(j�+ Kj�+ K6uuj�+ }�(j�+ }�(j�+ Kj�+ K6uj�+ }�(j�+ K	j�+ K6uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&js- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK6huKhvK6hwK?ubhxj�+ hy]�uej�+ �j�+ Kj�+ �ProjectRepoException�j�+ }�(j�+ }�(j�+ Kj�+ K7uj�+ }�(j�+ K j�+ K1uuj�+ }�(j�+ }�(j�+ Kj�+ K1uj�+ }�(j�+ Kj�+ K1uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK1huK hvK7hwKubhxj�+ u}�(j�+ ]�(}�(j�+ �j�+ �h({required FirebaseFirestore firestore, required ShopIdProvider shopIdProvider, ReadBudgetMeter? meter})�j�+ K	j�+ �ProjectRepo�j�+ }�(j�+ }�(j�+ Kj�+ KEuj�+ }�(j�+ Kj�+ K?uuj�+ }�(j�+ }�(j�+ K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5020: _firestore�j�+ }�(j�+ }�(j�+ K$j�+ KGuj�+ }�(j�+ Kj�+ KGuuj�+ }�(j�+ }�(j�+ K$j�+ KGuj�+ }�(j�+ Kj�+ KGuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKGhuKhvKGhwK$ubhxj�- hy]�u}�(j�+ �j�+ Kj�+ �_shopIdProvider�j�+ }�(j�+ }�(j�+ K&j�+ KHuj�+ }�(j�+ Kj�+ KHuuj�+ }�(j�+ }�(j�+ K&j�+ KHuj�+ }�(j�+ Kj�+ KHuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKHhuKhvKHhwK&ubhxj�- hy]�u}�(j�+ �j�+ Kj�+ �_meter�j�+ }�(j�+ }�(j�+ Kj�+ KIuj�+ }�(j�+ Kj�+ KIuuj�+ }�(j�+ }�(j�+ Kj�+ KIuj�+ }�(j�+ Kj�+ KIuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKIhuKhvKIhwKubhxj�- hy]�u}�(j�+ �j�+ Kj�+ �_log�j�+ }�(j�+ }�(j�+ K2j�+ KJuj�+ }�(j�+ Kj�+ KJuuj�+ }�(j�+ }�(j�+ Kj�+ KJuj�+ }�(j�+ Kj�+ KJuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKJhuKhvKJhwK2ubhxj�- hy]�u}�(j�+ �j�+ �()�j�+ Kj�+ �_projectsCollection�j�+ }�(j�+ }�(j�+ K"j�+ KPuj�+ }�(j�+ Kj�+ KLuuj�+ }�(j�+ }�(j�+ K?j�+ KLuj�+ }�(j�+ K,j�+ KLuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKLhuKhvKPhwK"ubhxj�- hy]�u}�(j�+ �j�+ �(String projectId)�j�+ Kj�+ �getById�j�+ }�(j�+ }�(j�+ Kj�+ K[uj�+ }�(j�+ Kj�+ KSuuj�+ }�(j�+ }�(j�+ Kj�+ KSuj�+ }�(j�+ Kj�+ KSuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKShuKhvK[hwKubhxj�- hy]�u}�(j�+ �j�+ �(String projectId)�j�+ Kj�+ �	watchById�j�+ }�(j�+ }�(j�+ K	j�+ Keuj�+ }�(j�+ Kj�+ K^uuj�+ }�(j�+ }�(j�+ Kj�+ K^uj�+ }�(j�+ Kj�+ K^uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK^huKhvKehwK	ubhxj�- hy]�u}�(j�+ �j�+ �.(String projectId, ProjectCustomerPatch patch)�j�+ Kj�+ �applyCustomerPatch�j�+ }�(j�+ }�(j�+ Kj�+ Kzuj�+ }�(j�+ Kj�+ Kluuj�+ }�(j�+ }�(j�+ K!j�+ Kluj�+ }�(j�+ Kj�+ Kluuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKlhuKhvKzhwKubhxj�- hy]�u}�(j�+ �j�+ �.(String projectId, ProjectOperatorPatch patch)�j�+ Kj�+ �applyOperatorPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K}uuj�+ }�(j�+ }�(j�+ K!j�+ K}uj�+ }�(j�+ Kj�+ K}uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK}huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+ �,(String projectId, ProjectSystemPatch patch)�j�+ Kj�+ �applySystemPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j". h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK�huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+ �1(String projectId, ProjectCustomerCodPatch patch)�j�+ Kj�+ �applyCustomerCodPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ K$j�+ K�uj�+ }�(j�+ Kj�+ K�uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j1. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK�huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+ �:(String projectId, ProjectCustomerBankTransferPatch patch)�j�+ Kj�+ �applyCustomerBankTransferPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ K-j�+ K�uj�+ }�(j�+ Kj�+ K�uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j@. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK�huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+ �5(String projectId, ProjectCustomerPaymentPatch patch)�j�+ Kj�+ �applyCustomerPaymentPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ K(j�+ K�uj�+ }�(j�+ Kj�+ K�uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&jO. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK�huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+ �4(String projectId, ProjectCustomerCommitPatch patch)�j�+ Kj�+ �applyCustomerCommitPatch�j�+ }�(j�+ }�(j�+ Kj�+ M?uj�+ }�(j�+ Kj�+ Muuj�+ }�(j�+ }�(j�+ K'j�+ Muj�+ }�(j�+ Kj�+ Muuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j^. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htMhuKhvM?hwKubhxj�- hy]�u}�(j�+ �j�+ �4(String projectId, ProjectCustomerCancelPatch patch)�j�+ Kj�+ �applyCustomerCancelPatch�j�+ }�(j�+ }�(j�+ Kj�+ Mguj�+ }�(j�+ Kj�+ MMuuj�+ }�(j�+ }�(j�+ K'j�+ MMuj�+ }�(j�+ Kj�+ MMuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&jm. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htMMhuKhvMghwKubhxj�- hy]�uej�+ �j�+ Kj�+ �ProjectRepo�j�+ }�(j�+ }�(j�+ Kj�+ Mhuj�+ }�(j�+ K j�+ K>uuj�+ }�(j�+ }�(j�+ Kj�+ K>uj�+ }�(j�+ Kj�+ K>uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&jz. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK>huK hvMhhwKubhxj�+ uehxjn" u}�(j5  �	shop_repo�j7  j<  h&}�(j>  }�(j@  K jA  K ujB  }�(j@  KmjA  K uujD  j�. h"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/shop_repo.dart�h&j�. h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart�h)�5packages\lib_core\lib\src\repositories\shop_repo.dart�uhy]�(}�(�children�]�(}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5021: deprecated���detail��(this.code, this.message)��kind�K	�name��ShopRepoException��range�}�(�end�}�(�	character�K3�line�Ku�start�}�(j�. Kj�. Kuu�selectionRange�}�(j�. }�(j�. Kj�. Kuj�. }�(j�. Kj�. Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/shop_repo.dart�h&j�. h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\shop_repo.dart�h)�5packages\lib_core\lib\src\repositories\shop_repo.dart�uh*h,)��}�(h/]�(�P// =============================================================================��5// ShopRepo — Firestore access for /shops/{shopId}.��//��M// The Shop document is the top-level tenant root. Unlike subcollection repos��G// (ProjectRepo, CustomerRepo, etc.) this repo reads from the top-level��M// `shops` collection directly — there is no ShopIdProvider scoping because��,// the Shop document IS the tenant document.��//��I// Sprint 2.1 scope: read-only surface for the session bootstrap flow and��I// lifecycle-aware UI (ADR-013). Write methods are Cloud Function–owned��@// (shopDeactivationSweep, Function 8) and are NOT exposed here.��P// =============================================================================�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��&import 'package:logging/logging.dart';�h?�import '../models/shop.dart';�h?�.class ShopRepoException implements Exception {��3  const ShopRepoException(this.code, this.message);��  final String code;��  final String message;��  @override��<  String toString() => 'ShopRepoException($code): $message';�hNh?�/// The Shop repository.��///��I/// Construct with a [FirebaseFirestore] instance. No [ShopIdProvider] is��M/// needed because the Shop document IS the tenant root — the caller passes��)/// the `shopId` directly to each method.��class ShopRepo {��L  ShopRepo({required FirebaseFirestore firestore}) : _firestore = firestore;�h?�%  final FirebaseFirestore _firestore;��0  static final Logger _log = Logger('ShopRepo');�h?�<  CollectionReference<Map<String, dynamic>> _collection() =>��%      _firestore.collection('shops');�h?�P  // ---------------------------------------------------------------------------��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5412: jb K,ujb }�(jb Kjb K,uuh"}�(h$�jfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/cross_tenant_integrity_test.dart�h&jb h'�`C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart�h)�7packages\lib_core\test\cross_tenant_integrity_test.dart�uh*h,)��}�(h/]�(�P// =============================================================================��#// cross_tenant_integrity_test.dart��//��=// Dart-side SHAPE test that complements the TS rules test at��.// `tools/src/cross_tenant_integrity.test.ts`.��//��// Division of responsibility:��H//   - THE actual Firestore security rule enforcement test is the TS one��L//     (uses @firebase/rules-unit-testing against the emulator to verify the��I//     real rule file rejects cross-tenant reads/writes). SAD §6 v1.0.4.��I//   - This Dart test verifies SHAPE invariants of the model + repository��J//     layer that cannot be expressed in rules: every model has a `shopId`��F//     field, every repository write method takes a typed patch (not a��I//     `Map<String, dynamic>`), no model exposes a public raw-map setter,��F//     Project has the `amountReceivedByShop` invariant, and the three��<//     partition patch classes exist and are distinct types.��//��H// The two tests run together in CI (`ci-cross-tenant-test.yml`). Either��E// failing blocks the build. Both are mandatory per PRD I6.4 + I6.12.��P// =============================================================================�h?�@import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';��0import 'package:flutter_test/flutter_test.dart';�h?�6import 'package:lib_core/src/models/chat_thread.dart';��<import 'package:lib_core/src/models/chat_thread_patch.dart';��3import 'package:lib_core/src/models/customer.dart';��:import 'package:lib_core/src/models/customer_memory.dart';��4import 'package:lib_core/src/models/line_item.dart';��2import 'package:lib_core/src/models/project.dart';��8import 'package:lib_core/src/models/project_patch.dart';��/import 'package:lib_core/src/models/shop.dart';��8import 'package:lib_core/src/models/udhaar_ledger.dart';��>import 'package:lib_core/src/models/udhaar_ledger_patch.dart';��=import 'package:lib_core/src/repositories/project_repo.dart';��4import 'package:lib_core/src/shop_id_provider.dart';�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5419: );��'        expect(udh.shopId, isNotEmpty);��	      });��    });�h?�P    // -------------------------------------------------------------------------��I    // Shop lifecycle (ADR-013) — only `active` is writable from client��P    // -------------------------------------------------------------------------�h?�.    group('Shop lifecycle state machine', () {��%      test('active is writable', () {��C        final shop = _minimalShop(lifecycle: ShopLifecycle.active);��(        expect(shop.isWritable, isTrue);��	      });�h?�/      test('deactivating is NOT writable', () {��I        final shop = _minimalShop(lifecycle: ShopLifecycle.deactivating);��)        expect(shop.isWritable, isFalse);��	      });�h?�2      test('purge_scheduled is NOT writable', () {��K        final shop = _minimalShop(lifecycle: ShopLifecycle.purgeScheduled);��)        expect(shop.isWritable, isFalse);��	      });�h?�)      test('purged is NOT writable', () {��C        final shop = _minimalShop(lifecycle: ShopLifecycle.purged);��)        expect(shop.isWritable, isFalse);��	      });��    });�h?�P    // -------------------------------------------------------------------------��J    // Project Triple Zero invariant (amountReceivedByShop == totalAmount)��P    // -------------------------------------------------------------------------�h?�3    group('Project zero-commission invariant', () {��7      test('zero == zero satisfies the invariant', () {��-        final p = _minimalProject().copyWith(��          totalAmount: 0,��"          amountReceivedByShop: 0,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5420: );��2        expect(p.zeroCommissionSatisfied, isTrue);��	      });�h?�@      test('amountReceivedByShop == totalAmount satisfies', () {��-        final p = _minimalProject().copyWith(��          totalAmount: 25000,��&          amountReceivedByShop: 25000,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5421: );��2        expect(p.zeroCommissionSatisfied, isTrue);��	      });�h?�>      test('amountReceivedByShop < totalAmount VIOLATES', () {��-        final p = _minimalProject().copyWith(��          totalAmount: 25000,��A          amountReceivedByShop: 24000, // commission-like leakage��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5425: );��+        final map = patch.toFirestoreMap();��N        expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));��3        // Must NOT emit operator or system fields.��3        expect(map.keys, isNot(contains('state')));��9        expect(map.keys, isNot(contains('totalAmount')));��B        expect(map.keys, isNot(contains('amountReceivedByShop')));��;        expect(map.keys, isNot(contains('lastMessageAt')));��	      });�h?�Q      test('ProjectOperatorPatch.toFirestoreMap() can emit amountReceivedByShop',��          () {��+        const patch = ProjectOperatorPatch(��#          state: ProjectState.paid,��          totalAmount: 25000,��&          amountReceivedByShop: 25000,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5426: );��+        final map = patch.toFirestoreMap();��;        expect(map['amountReceivedByShop'], equals(25000));��2        expect(map['totalAmount'], equals(25000));��-        expect(map['state'], equals('paid'));��3        // Must NOT emit customer or system fields.��6        expect(map.keys, isNot(contains('occasion')));��;        expect(map.keys, isNot(contains('lastMessageAt')));��	      });�h?�O      test('ProjectSystemPatch.toFirestoreMap() only emits system fields', () {��#        final now = DateTime.now();��)        final patch = ProjectSystemPatch(��&          lastMessagePreview: 'hello',��          lastMessageAt: now,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5431: );��	      });��    });�h?�P    // -------------------------------------------------------------------------��L    // ProjectRepo partition enforcement — fake_cloud_firestore shape test��P    // -------------------------------------------------------------------------�h?�>    group('ProjectRepo enforces partition at write time', () {��/      late FakeFirebaseFirestore fakeFirestore;��      late ProjectRepo repo;�h?�      setUp(() {��0        fakeFirestore = FakeFirebaseFirestore();��        repo = ProjectRepo(��#          firestore: fakeFirestore,��H          shopIdProvider: const ShopIdProvider('sunil-trading-company'),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5432: );��	      });�h?�M      test('applyCustomerPatch only writes customer-owned fields', () async {��         // Seed a project first.��        await fakeFirestore��             .collection('shops')��)            .doc('sunil-trading-company')��#            .collection('projects')��            .doc('p1')��#            .set(<String, Object?>{��,          'shopId': 'sunil-trading-company',��          'customerId': 'c1',��          'state': 'draft',��          'totalAmount': 25000,��$          'amountReceivedByShop': 0,��        });�h?�&        await repo.applyCustomerPatch(��          'p1',��%          const ProjectCustomerPatch(��            occasion: 'shaadi',��&            unreadCountForCustomer: 0,��          ),��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5433: );�h?�(        final snap = await fakeFirestore��             .collection('shops')��)            .doc('sunil-trading-company')��#            .collection('projects')��            .doc('p1')��            .get();�h?�;        expect(snap.data()!['occasion'], equals('shaadi'));��:        // Operator and system fields must not be touched.��;        expect(snap.data()!['totalAmount'], equals(25000));��@        expect(snap.data()!['amountReceivedByShop'], equals(0));��7        expect(snap.data()!['state'], equals('draft'));��	      });��    });��  });�hNh?�P// -----------------------------------------------------------------------------��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5457: b �jb Kjb �5test("amountReceivedByShop == totalAmount satisfies")�jb }�(jb }�(jb Kjb K�ujb }�(jb Kjb K�uujb }�(jb }�(jb K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5459: b �jb Kjb �3test("amountReceivedByShop < totalAmount VIOLATES")�jb }�(jb }�(jb Kjb K�ujb }�(jb Kjb K�uujb }�(jb }�(jb K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5466: b �jb Kjb �0toFirestoreMap() can emit amountReceivedByShop")�jb }�(jb }�(jb Kjb K�ujb }�(jb Kjb K�uujb }�(jb }�(jb K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5484: b �jb Kjb �5group("ProjectRepo enforces partition at write time")��7      jb }�(jb }�(jb Kjb MJujb }�(jb Kjb Muujb }�(jb }�(jb K	jb Mujb }�(jb Kjb Muuh"}�(h$�jfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/cross_tenant_integrity_test.dart�h&j�d h'�`C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart�h)jb uh*h,)��}�(h/j b htMhuKhvMJhwKubhxjb uej
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5490: deprecated���detail��()��kind�K�name��expectThisFileFailsToCompile��range�}�(�end�}�(�	character�K�line�KAu�start�}�(jre K jse K%uu�selectionRange�}�(jpe }�(jre K!jse K%ujte }�(jre Kjse K%uuh"}�(h$��file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_patch.dart�h&joe h'�|C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart�h)�Spackages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart�uh*h,)��}�(h/]�(�P// =============================================================================��4// Negative compilation test — PRD I6.12 AC #5(a).��//��G// This file is NOT meant to compile cleanly. It exists to PROVE that a��P// customer-app code path cannot accidentally construct a `ProjectOperatorPatch`��!// via a customer-typed variable.��//��// The CI workflow runs:��//��<//   dart analyze packages/lib_core/test/fails_to_compile/ \��%//     --fatal-infos --fatal-warnings��//��H// and asserts that this file produces at least one compile error. If it��J// suddenly compiles cleanly, the partition discipline has been broken and��// the CI build must fail.��//��/// The errors this file intentionally triggers:��//��L//   1. `undefined_identifier` — the `ProjectOperatorPatch` constructor is��J//      invoked without importing the `project_patch.dart` file that would��F//      expose it. Conceptually this mirrors the customer_app's import��H//      posture: the customer_app only imports the customer patch class,��.//      so the operator class is out of scope.��//��M// If you're looking at this file and wondering "why doesn't it compile?" —��L// that is the point. Do not add the missing import. Do not "fix" the error.��4// This file failing to compile IS the test passing.��P// =============================================================================�h?�8// ignore_for_file: unused_import, unused_local_variable��M// ignore_for_file: undefined_class, undefined_identifier, uri_does_not_exist�h?�E// Deliberate: we import ONLY the customer patch class, mirroring the��5// customer_app repository layer's import discipline.��7import 'package:lib_core/src/models/project_patch.dart'��    show ProjectCustomerPatch;�h?�%void expectThisFileFailsToCompile() {��O  // This line should compile cleanly — customer can construct its own patch.��"  // ignore: unused_local_variable��C  const okCustomerPatch = ProjectCustomerPatch(occasion: 'shaadi');�h?�L  // The following lines are DELIBERATELY broken to trigger a compile error.��  //��P  // A customer_app code path must not be able to reference ProjectOperatorPatch��L  // even by name. The `show ProjectCustomerPatch` restriction above ensures��I  // the OperatorPatch identifier is NOT in scope, so referencing it is a��3  // `undefined_identifier` error at analysis time.��  //��N  // ---- Uncomment to verify the test works (should produce analyzer errors):��  //��7  // const illegalOperatorPatch = ProjectOperatorPatch(��  //   totalAmount: 25000,��#  //   amountReceivedByShop: 25000,��  // );��  //��O  // const illegalSystemPatch = ProjectSystemPatch(lastMessagePreview: 'oops');��  //��  // ---- End uncomment block��  //��F  // In normal CI runs these lines stay commented. The presence of the��P  // `show` restriction on the import IS the enforcement — any future engineer��L  // who un-restricts the import to get `ProjectOperatorPatch` in scope will��N  // trigger the CI import-audit script `tools/audit_project_patch_imports.sh`��*  // which fails the build on that change.�hNh?ehtK%huK hvKAhwKubhxj]e hy]�uahxje u}�(j5  �-customer_app_constructs_udhaar_operator_patch�j7  j<  h&}�(j>  }�(j@  K jA  K ujB  }�(j@  K4jA  K uujD  j�e h"}�(h$��file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/fails_to_compile/customer_app_constructs_udhaar_operator_patch.dart�h&j�e h'��C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart�h)�Zpackages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart�uhy]�}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5522: void main() {��F  // Use built-in Helvetica as stand-in for Devanagari fonts in tests.��=  // Real fonts are loaded from app binary assets at runtime.��   late InvoiceTemplate template;�h?�  setUp(() {��    template = InvoiceTemplate(��/      devaDisplayFont: pw.Font.helveticaBold(),��(      devaBodyFont: pw.Font.helvetica(),��5      devaBodyFontItalic: pw.Font.helveticaOblique(),��"      monoFont: pw.Font.courier(),��    );��  });�h?�  Project _minimalProject({��-    ProjectState state = ProjectState.closed,��    String? paymentMethod,��    String? udhaarLedgerId,��  }) {��    return Project(��"      projectId: 'ULID01ABCDEFGH',��&      shopId: 'sunil-trading-company',��      customerId: 'c1',��      customerUid: 'uid-1',��      state: state,��      totalAmount: 45000,��"      amountReceivedByShop: 45000,��      lineItems: const [��        LineItem(��          lineItemId: 'li-1',��          skuId: 'sku-1',��U          skuName: 'तीन दरवाज़े वाली अलमारी',��          quantity: 1,��          unitPriceInr: 25000,��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5592: �name��shopId��range�}�(�end�}�(�	character�K&�line�Ku�start�}�(j�u Kj�u Kuu�selectionRange�}�(j�u }�(j�u Kj�u Kuj�u }�(j�u Kj�u Kuuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�u h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)�:packages\lib_core\test\repositories\project_repo_test.dart�uh*h,)��}�(h/]�(�P// =============================================================================��Q// ProjectRepo tests — commit transaction + Triple Zero invariant (C3.4 AC #4).��//��I// Tests applyCustomerCommitPatch against fake_cloud_firestore to verify:��2//   1. Happy path: draft → committed transition��B//   2. Triple Zero invariant: amountReceivedByShop == totalAmount��@//   3. State precondition: rejects non-draft/negotiating states��9//   4. Total amount computed from server-side line items��P// =============================================================================�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��@import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';��0import 'package:flutter_test/flutter_test.dart';��2import 'package:lib_core/src/models/project.dart';��8import 'package:lib_core/src/models/project_patch.dart';��=import 'package:lib_core/src/repositories/project_repo.dart';��4import 'package:lib_core/src/shop_id_provider.dart';�h?�'const shopId = 'sunil-trading-company';�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5593: void main() {��'  late FakeFirebaseFirestore firestore;��  late ProjectRepo repo;��=  late CollectionReference<Map<String, dynamic>> projectsCol;�h?�  setUp(() {��(    firestore = FakeFirebaseFirestore();��    repo = ProjectRepo(��      firestore: firestore,��3      shopIdProvider: const ShopIdProvider(shopId),��    );��    projectsCol =��I        firestore.collection('shops').doc(shopId).collection('projects');��  });�h?�3  /// Helper: seed a draft project with line items.��#  Future<String> seedDraftProject({��2    required List<Map<String, dynamic>> lineItems,��    String state = 'draft',��  }) async {��"    final ref = projectsCol.doc();��    await ref.set({��      'projectId': ref.id,��      'shopId': shopId,��(      'customerId': 'test-customer-uid',��)      'customerUid': 'test-customer-uid',��      'state': state,��      'totalAmount': 0,��       'amountReceivedByShop': 0,��      'lineItems': lineItems,��"      'unreadCountForCustomer': 0,��$      'unreadCountForShopkeeper': 0,��=      'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),��    });��    return ref.id;��  }�h?�P  // ===========================================================================��,  // applyCustomerCommitPatch — happy path��P  // ===========================================================================�h?�(  group('applyCustomerCommitPatch', () {��O    test('transitions draft → committed with correct totalAmount', () async {��/      final projectId = await seedDraftProject(��        lineItems: [��          {��!            'lineItemId': 'li-1',��            'skuId': 'sku-1',��9            'skuName': 'शीशम अलमीरा',��            'quantity': 2,��"            'unitPriceInr': 15000,��          },��          {��!            'lineItemId': 'li-2',��            'skuId': 'sku-2',��@            'skuName': 'सागवान डबल डोर',��            'quantity': 1,��"            'unitPriceInr': 22000,��          },��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5595: ),��      );�h?�:      final snap = await projectsCol.doc(projectId).get();��       final data = snap.data()!;�h?�)      expect(data['state'], 'committed');��>      expect(data['totalAmount'], 52000); // 2*15000 + 1*22000��5      expect(data['customerPhone'], '+919876543210');��4      expect(data['customerDisplayName'], 'Sunita');��    });�h?�P    // =========================================================================��@    // C3.4 AC #4 — Triple Zero invariant (machine-verifiable)��P    // =========================================================================�h?�P    test('Triple Zero invariant: amountReceivedByShop == totalAmount at commit',��        () async {��/      final projectId = await seedDraftProject(��        lineItems: [��          {��!            'lineItemId': 'li-1',��            'skuId': 'sku-1',��9            'skuName': 'शीशम अलमीरा',��            'quantity': 1,��"            'unitPriceInr': 18000,��          },��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5596: ],��      );�h?�*      await repo.applyCustomerCommitPatch(��        projectId,��+        const ProjectCustomerCommitPatch(),��      );�h?�:      final snap = await projectsCol.doc(projectId).get();��       final data = snap.data()!;�h?�>      // THE invariant — zero commission, zero platform fee.��@      expect(data['amountReceivedByShop'], data['totalAmount']);��2      expect(data['amountReceivedByShop'], 18000);��)      expect(data['totalAmount'], 18000);��    });�h?�C    test('rejects commit on Project in committed state', () async {��/      final projectId = await seedDraftProject(��        lineItems: [��          {��!            'lineItemId': 'li-1',��            'skuId': 'sku-1',��            'skuName': 'Test',��            'quantity': 1,��!            'unitPriceInr': 5000,��          },��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5599: ),��3        throwsA(isA<ProjectRepoException>().having(��          (e) => e.code,��          'code',��%          'invalid-state-transition',��        )),��      );��    });�h?�:    test('rejects commit on cancelled Project', () async {��/      final projectId = await seedDraftProject(��        lineItems: [],��        state: 'cancelled',��      );�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5601: ),��-        throwsA(isA<ProjectRepoException>()),��      );��    });�h?�;    test('allows commit from negotiating state', () async {��/      final projectId = await seedDraftProject(��        lineItems: [��          {��!            'lineItemId': 'li-1',��            'skuId': 'sku-1',��            'skuName': 'Test',��            'quantity': 3,��"            'unitPriceInr': 10000,��          },��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5602: ],��        state: 'negotiating',��      );�h?�*      await repo.applyCustomerCommitPatch(��        projectId,��+        const ProjectCustomerCommitPatch(),��      );�h?�:      final snap = await projectsCol.doc(projectId).get();��1      expect(snap.data()!['state'], 'committed');��1      expect(snap.data()!['totalAmount'], 30000);��:      expect(snap.data()!['amountReceivedByShop'], 30000);��    });�h?�5    test('throws on non-existent Project', () async {��
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5604: ),��3        throwsA(isA<ProjectRepoException>().having(��          (e) => e.code,��          'code',��          'not-found',��        )),��      );��    });�h?�L    test('rejects commit with empty line items (code review P3)', () async {��>      final projectId = await seedDraftProject(lineItems: []);�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5606: ),��3        throwsA(isA<ProjectRepoException>().having(��          (e) => e.code,��          'code',��          'empty-cart',��        )),��      );��    });��  });�h?�P  // ===========================================================================��'  // applyCustomerPaymentPatch — C3.5��P  // ===========================================================================�h?�)  group('applyCustomerPaymentPatch', () {��5    /// Helper: seed a committed project (post-C3.4).��)    Future<String> seedCommittedProject({��      int totalAmount = 18000,��       int? amountReceivedByShop,��    }) async {��$      final ref = projectsCol.doc();��      await ref.set({��        'projectId': ref.id,��        'shopId': shopId,��*        'customerId': 'test-customer-uid',��+        'customerUid': 'test-customer-uid',��        'state': 'committed',��#        'totalAmount': totalAmount,��D        'amountReceivedByShop': amountReceivedByShop ?? totalAmount,��        'lineItems': [],��$        'unreadCountForCustomer': 0,��&        'unreadCountForShopkeeper': 0,��?        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),��	      });��      return ref.id;��    }�h?�5    test('transitions committed → paid', () async {��5      final projectId = await seedCommittedProject();�h?�+      await repo.applyCustomerPaymentPatch(��        projectId,��I        const ProjectCustomerPaymentPatch(customerVpa: 'sunita@okicici'),��      );�h?�:      final snap = await projectsCol.doc(projectId).get();��,      expect(snap.data()!['state'], 'paid');��<      expect(snap.data()!['customerVpa'], 'sunita@okicici');��    });�h?�K    test('Triple Zero invariant re-verified at paid transition', () async {��G      final projectId = await seedCommittedProject(totalAmount: 22000);�h?�O      // The transaction internally asserts amountReceivedByShop == totalAmount��I      // before writing. If the invariant were violated, this would throw��H      // ProjectRepoException('triple-zero-violation'). The fact that it��#      // succeeds IS the assertion.��+      await repo.applyCustomerPaymentPatch(��        projectId,��,        const ProjectCustomerPaymentPatch(),��      );�h?�:      final snap = await projectsCol.doc(projectId).get();��,      expect(snap.data()!['state'], 'paid');��    });�h?�F    test('rejects paid transition if Triple Zero violated', () async {��*      // Artificially break the invariant.��3      final projectId = await seedCommittedProject(��        totalAmount: 22000,��D        amountReceivedByShop: 21000, // != totalAmount — violation��      );�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5608: ),��3        throwsA(isA<ProjectRepoException>().having(��          (e) => e.code,��          'code',��"          'triple-zero-violation',��        )),��      );��    });�h?�7    test('rejects payment on draft Project', () async {��>      final projectId = await seedDraftProject(lineItems: []);�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5610: ),��3        throwsA(isA<ProjectRepoException>().having(��          (e) => e.code,��          'code',��%          'invalid-state-transition',��        )),��      );��    });�h?�>    test('rejects payment on already-paid Project', () async {��$      final ref = projectsCol.doc();��      await ref.set({��        'projectId': ref.id,��        'shopId': shopId,��*        'customerId': 'test-customer-uid',��+        'customerUid': 'test-customer-uid',��        'state': 'paid',��        'totalAmount': 5000,��%        'amountReceivedByShop': 5000,��        'lineItems': [],��?        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),��	      });�h?�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5612: ),��-        throwsA(isA<ProjectRepoException>()),��      );��    });��  });�hNh?ehtKhuKhvKhwK&ubhxj�u hy]�u}�(�children�]�(}�(j�u ��detail��I({required List<Map<String, dynamic>> lineItems, String state = 'draft'})�j�u Kj�u �seedDraftProject�j�u }�(j�u }�(j�u Kj�u K7uj�u }�(j�u Kj�u K$uuj�u }�(j�u }�(j�u K!j�u K$uj�u }�(j�u Kj�u K$uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j?w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK$huKhvK7hwKubhxj8w hy]�u}�(j9w ]�(}�(j�u �j�u Kj�u �@test("transitions draft → committed with correct totalAmount")�j�u }�(j�u }�(j�u Kj�u Kauj�u }�(j�u Kj�u K>uuj�u }�(j�u }�(j�u Kj�u K>uj�u }�(j�u Kj�u K>uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&jOw h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK>huKhvKahwKubhxjKw hy]�u}�(j�u �j�u Kj�u �Ltest("Triple Zero invariant: amountReceivedByShop == totalAmount at commit")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u Kguuj�u }�(j�u }�(j�u Kj�u Kguj�u }�(j�u Kj�u Kguuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j]w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htKghuKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u �4test("rejects commit on Project in committed state")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&jkw h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u �+test("rejects commit on cancelled Project")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&jyw h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u �,test("allows commit from negotiating state")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u �&test("throws on non-existent Project")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u �=test("rejects commit with empty line items (code review P3)")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�uej�u �j�u Kj�u �!group("applyCustomerCommitPatch")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K=uuj�u }�(j�u }�(j�u Kj�u K=uj�u }�(j�u Kj�u K=uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK=huKhvK�hwKubhxj8w u}�(j9w ]�(}�(j�u �j<w �6({int totalAmount = 18000, int? amountReceivedByShop})�j�u Kj�u �seedCommittedProject�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u K'j�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxj�w hy]�u}�(j�u �j�u Kj�u �&test("transitions committed → paid")�j�u }�(j�u }�(j�u Kj�u Muj�u }�(j�u Kj�u M uuj�u }�(j�u }�(j�u Kj�u M uj�u }�(j�u Kj�u M uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htM huKhvMhwKubhxj�w hy]�u}�(j�u �j�u Kj�u �<test("Triple Zero invariant re-verified at paid transition")�j�u }�(j�u }�(j�u Kj�u Muj�u }�(j�u Kj�u M
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:722:   �_createDraftProject�j�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:2978: deprecated���detail��c({required String sessionId, required String personaLabel, String? deviceId, DateTime? lastSeenAt})��kind�K	�name��DecisionCircleParticipant��range�}�(�end�}�(�	character�K"�line�Ku�start�}�(j<_  Kj=_  Kuu�selectionRange�}�(j:_  }�(j<_  K)j=_  Kuj>_  }�(j<_  Kj=_  Kuuu}�(j2_  �j3_  �(Map<String, dynamic> json)�j5_  K	j6_  �fromJson�j8_  }�(j:_  }�(j<_  K0j=_  Kuj>_  }�(j<_  Kj=_  Kuuj@_  }�(j:_  }�(j<_  K,j=_  Kuj>_  }�(j<_  K$j=_  Kuuuej2_  �j5_  Kj6_  �DecisionCircleParticipant�j8_  }�(j:_  }�(j<_  Kj=_  Kuj>_  }�(j<_  K j=_  Kuuj@_  }�(j:_  }�(j<_  Kj=_  Kuj>_  }�(j<_  Kj=_  Kuuu}�(j/_  ]�(}�(j2_  �j3_  ��({required String projectId, required String shopId, required String primaryCustomerUid, @Default(<DecisionCircleParticipant>[]) List<DecisionCircleParticipant> participants, String? currentActivePersona, required DateTime createdAt})�j5_  K	j6_  �DecisionCircle�j8_  }�(j:_  }�(j<_  Kj=_  K3uj>_  }�(j<_  Kj=_  K#uuj@_  }�(j:_  }�(j<_  Kj=_  K#uj>_  }�(j<_  Kj=_  K#uuu}�(j2_  �j3_  �(Map<String, dynamic> json)�j5_  K	j6_  �fromJson�j8_  }�(j:_  }�(j<_  K%j=_  K6uj>_  }�(j<_  Kj=_  K5uuj@_  }�(j:_  }�(j<_  K!j=_  K5uj>_  }�(j<_  Kj=_  K5uuuej2_  �j5_  Kj6_  �DecisionCircle�j8_  }�(j:_  }�(j<_  Kj=_  K7uj>_  }�(j<_  K j=_  K"uuj@_  }�(j:_  }�(j<_  Kj=_  K"uj>_  }�(j<_  Kj=_  K"uuue���3packages\lib_core\lib\src\models\inventory_sku.dart�� d730583ec38b3872b5e2a0b20142c559�]�(}�(�children�]�(}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3041: j�a  �ProjectState�j�a  }�(j�a  }�(j�a  Kj�a  K*uj�a  }�(j�a  K j�a  Kuuj�a  }�(j�a  }�(j�a  Kj�a  Kuj�a  }�(j�a  Kj�a  Kuuu}�(j�a  ]�(}�(j�a  ��detail�X�  ({required String projectId, required String shopId, required String customerId, required String customerUid, String? occasion, @Default(0) int unreadCountForCustomer, @Default(ProjectState.draft) ProjectState state, @Default(0) int totalAmount, @Default(0) int amountReceivedByShop, @Default(<LineItem>[]) List<LineItem> lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, @Default(0) int unreadCountForShopkeeper, String? lastMessagePreview, DateTime? lastMessageAt, DateTime? updatedAt, required DateTime createdAt})�j�a  K	j�a  �Project�j�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K=uuj�a  }�(j�a  }�(j�a  Kj�a  K=uj�a  }�(j�a  Kj�a  K=uuu}�(j�a  �j�a  �(Map<String, dynamic> json)�j�a  K	j�a  �fromJson�j�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuj�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuu}�(j�a  �j�a  �()�j�a  K	j�a  hjj�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuj�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuu}�(j�a  �j�a  Kj�a  �zeroCommissionSatisfied�j�a  }�(j�a  }�(j�a  KJj�a  K�uj�a  }�(j�a  Kj�a  K�uuj�a  }�(j�a  }�(j�a  K"j�a  K�uj�a  }�(j�a  Kj�a  K�uuuej�a  �j�a  Kj�a  �Project�j�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  K j�a  K<uuj�a  }�(j�a  }�(j�a  K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3043: deprecated���detail��1({String? occasion, int? unreadCountForCustomer})��kind�K	�name��ProjectCustomerPatch��range�}�(�end�}�(�	character�K�line�K4u�start�}�(jb  Kj b  K+uu�selectionRange�}�(jb  }�(jb  K$j b  K+uj!b  }�(jb  Kj b  K+uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K!j b  K6uj!b  }�(jb  Kj b  K6uuj#b  }�(jb  }�(jb  Kj b  K6uj!b  }�(jb  Kj b  K6uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K@uj!b  }�(jb  Kj b  K9uuj#b  }�(jb  }�(jb  K%j b  K9uj!b  }�(jb  Kj b  K9uuuejb  �jb  Kjb  �ProjectCustomerPatch�jb  }�(jb  }�(jb  Kj b  KAuj!b  }�(jb  K j b  K*uuj#b  }�(jb  }�(jb  Kj b  K*uj!b  }�(jb  Kj b  K*uuu}�(jb  ]�(}�(jb  �jb  �7({@Default(ProjectState.cancelled) ProjectState state})�jb  K	jb  �ProjectCustomerCancelPatch�jb  }�(jb  }�(jb  K#j b  KKuj!b  }�(jb  Kj b  KIuuj#b  }�(jb  }�(jb  K*j b  KIuj!b  }�(jb  Kj b  KIuuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K'j b  KMuj!b  }�(jb  Kj b  KMuuj#b  }�(jb  }�(jb  K$j b  KMuj!b  }�(jb  K#j b  KMuuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  KQuj!b  }�(jb  Kj b  KOuuj#b  }�(jb  }�(jb  K%j b  KOuj!b  }�(jb  Kj b  KOuuuejb  �jb  Kjb  �ProjectCustomerCancelPatch�jb  }�(jb  }�(jb  Kj b  KRuj!b  }�(jb  K j b  KHuuj#b  }�(jb  }�(jb  K j b  KHuj!b  }�(jb  Kj b  KHuuu}�(jb  ]�(}�(jb  �jb  �6({String? customerPhone, String? customerDisplayName})�jb  K	jb  �ProjectCustomerCommitPatch�jb  }�(jb  }�(jb  K#j b  Kguj!b  }�(jb  Kj b  Kauuj#b  }�(jb  }�(jb  K*j b  Kauj!b  }�(jb  Kj b  Kauuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K'j b  Kiuj!b  }�(jb  Kj b  Kiuuj#b  }�(jb  }�(jb  K$j b  Kiuj!b  }�(jb  K#j b  Kiuuu}�(jb  �jb  �({required int totalAmount})�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K{uj!b  }�(jb  Kj b  Kouuj#b  }�(jb  }�(jb  K%j b  Kouj!b  }�(jb  Kj b  Kouuuejb  �jb  Kjb  �ProjectCustomerCommitPatch�jb  }�(jb  }�(jb  Kj b  K|uj!b  }�(jb  K j b  K`uuj#b  }�(jb  }�(jb  K j b  K`uj!b  }�(jb  Kj b  K`uuu}�(jb  ]�(}�(jb  �jb  �({String? customerVpa})�jb  K	jb  �ProjectCustomerPaymentPatch�jb  }�(jb  }�(jb  K$j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K+j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K(j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  K$j b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  �ProjectCustomerPaymentPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  K!j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  �()�jb  K	jb  �ProjectCustomerCodPatch�jb  }�(jb  }�(jb  KEj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K'j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K$j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K!j b  K�uj!b  }�(jb  K j b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  �ProjectCustomerCodPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  �()�jb  K	jb  � ProjectCustomerBankTransferPatch�jb  }�(jb  }�(jb  K(j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K0j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K-j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K*j b  K�uj!b  }�(jb  K)j b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  � ProjectCustomerBankTransferPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  K&j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  Xd  ({ProjectState? state, int? totalAmount, int? amountReceivedByShop, List<LineItem>? lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, int? unreadCountForShopkeeper})�jb  K	jb  �ProjectOperatorPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K$j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K!j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  �ProjectOperatorPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  �9({required String revertedByUid, required String reason})�jb  K	jb  �ProjectOperatorRevertPatch�jb  }�(jb  }�(jb  K#j b  Muj!b  }�(jb  Kj b  Muuj#b  }�(jb  }�(jb  K*j b  Muj!b  }�(jb  Kj b  Muuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K'j b  Muj!b  }�(jb  Kj b  Muuj#b  }�(jb  }�(jb  K$j b  Muj!b  }�(jb  K#j b  Muuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  M'uj!b  }�(jb  Kj b  Muuj#b  }�(jb  }�(jb  K%j b  Muj!b  }�(jb  Kj b  Muuuejb  �jb  Kjb  �ProjectOperatorRevertPatch�jb  }�(jb  }�(jb  Kj b  M(uj!b  }�(jb  K j b  M
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3141: deprecated���detail��(this.code, this.message)��kind�K	�name��ProjectRepoException��range�}�(�end�}�(�	character�K6�line�K2u�start�}�(j^i  Kj_i  K2uu�selectionRange�}�(j\i  }�(j^i  Kj_i  K2uj`i  }�(j^i  Kj_i  K2uuu}�(jTi  �jWi  KjXi  �code�jZi  }�(j\i  }�(j^i  Kj_i  K3uj`i  }�(j^i  Kj_i  K3uujbi  }�(j\i  }�(j^i  Kj_i  K3uj`i  }�(j^i  Kj_i  K3uuu}�(jTi  �jWi  KjXi  �message�jZi  }�(j\i  }�(j^i  Kj_i  K4uj`i  }�(j^i  Kj_i  K4uujbi  }�(j\i  }�(j^i  Kj_i  K4uj`i  }�(j^i  Kj_i  K4uuu}�(jTi  �jUi  �()�jWi  KjXi  �toString�jZi  }�(j\i  }�(j^i  K?j_i  K6uj`i  }�(j^i  Kj_i  K6uujbi  }�(j\i  }�(j^i  Kj_i  K6uj`i  }�(j^i  K	j_i  K6uuuejTi  �jWi  KjXi  �ProjectRepoException�jZi  }�(j\i  }�(j^i  Kj_i  K7uj`i  }�(j^i  K j_i  K1uujbi  }�(j\i  }�(j^i  Kj_i  K1uj`i  }�(j^i  Kj_i  K1uuu}�(jQi  ]�(}�(jTi  �jUi  �h({required FirebaseFirestore firestore, required ShopIdProvider shopIdProvider, ReadBudgetMeter? meter})�jWi  K	jXi  �ProjectRepo�jZi  }�(j\i  }�(j^i  Kj_i  KEuj`i  }�(j^i  Kj_i  K?uujbi  }�(j\i  }�(j^i  K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3143: _firestore�jZi  }�(j\i  }�(j^i  K$j_i  KGuj`i  }�(j^i  Kj_i  KGuujbi  }�(j\i  }�(j^i  K$j_i  KGuj`i  }�(j^i  Kj_i  KGuuu}�(jTi  �jWi  KjXi  �_shopIdProvider�jZi  }�(j\i  }�(j^i  K&j_i  KHuj`i  }�(j^i  Kj_i  KHuujbi  }�(j\i  }�(j^i  K&j_i  KHuj`i  }�(j^i  Kj_i  KHuuu}�(jTi  �jWi  KjXi  �_meter�jZi  }�(j\i  }�(j^i  Kj_i  KIuj`i  }�(j^i  Kj_i  KIuujbi  }�(j\i  }�(j^i  Kj_i  KIuj`i  }�(j^i  Kj_i  KIuuu}�(jTi  �jWi  KjXi  �_log�jZi  }�(j\i  }�(j^i  K2j_i  KJuj`i  }�(j^i  Kj_i  KJuujbi  }�(j\i  }�(j^i  Kj_i  KJuj`i  }�(j^i  Kj_i  KJuuu}�(jTi  �jUi  �()�jWi  KjXi  �_projectsCollection�jZi  }�(j\i  }�(j^i  K"j_i  KPuj`i  }�(j^i  Kj_i  KLuujbi  }�(j\i  }�(j^i  K?j_i  KLuj`i  }�(j^i  K,j_i  KLuuu}�(jTi  �jUi  �(String projectId)�jWi  KjXi  �getById�jZi  }�(j\i  }�(j^i  Kj_i  K[uj`i  }�(j^i  Kj_i  KSuujbi  }�(j\i  }�(j^i  Kj_i  KSuj`i  }�(j^i  Kj_i  KSuuu}�(jTi  �jUi  �(String projectId)�jWi  KjXi  �	watchById�jZi  }�(j\i  }�(j^i  K	j_i  Keuj`i  }�(j^i  Kj_i  K^uujbi  }�(j\i  }�(j^i  Kj_i  K^uj`i  }�(j^i  Kj_i  K^uuu}�(jTi  �jUi  �.(String projectId, ProjectCustomerPatch patch)�jWi  KjXi  �applyCustomerPatch�jZi  }�(j\i  }�(j^i  Kj_i  Kzuj`i  }�(j^i  Kj_i  Kluujbi  }�(j\i  }�(j^i  K!j_i  Kluj`i  }�(j^i  Kj_i  Kluuu}�(jTi  �jUi  �.(String projectId, ProjectOperatorPatch patch)�jWi  KjXi  �applyOperatorPatch�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K}uujbi  }�(j\i  }�(j^i  K!j_i  K}uj`i  }�(j^i  Kj_i  K}uuu}�(jTi  �jUi  �,(String projectId, ProjectSystemPatch patch)�jWi  KjXi  �applySystemPatch�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uuu}�(jTi  �jUi  �1(String projectId, ProjectCustomerCodPatch patch)�jWi  KjXi  �applyCustomerCodPatch�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  K$j_i  K�uj`i  }�(j^i  Kj_i  K�uuu}�(jTi  �jUi  �:(String projectId, ProjectCustomerBankTransferPatch patch)�jWi  KjXi  �applyCustomerBankTransferPatch�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  K-j_i  K�uj`i  }�(j^i  Kj_i  K�uuu}�(jTi  �jUi  �5(String projectId, ProjectCustomerPaymentPatch patch)�jWi  KjXi  �applyCustomerPaymentPatch�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  K(j_i  K�uj`i  }�(j^i  Kj_i  K�uuu}�(jTi  �jUi  �4(String projectId, ProjectCustomerCommitPatch patch)�jWi  KjXi  �applyCustomerCommitPatch�jZi  }�(j\i  }�(j^i  Kj_i  M?uj`i  }�(j^i  Kj_i  Muujbi  }�(j\i  }�(j^i  K'j_i  Muj`i  }�(j^i  Kj_i  Muuu}�(jTi  �jUi  �4(String projectId, ProjectCustomerCancelPatch patch)�jWi  KjXi  �applyCustomerCancelPatch�jZi  }�(j\i  }�(j^i  Kj_i  Mguj`i  }�(j^i  Kj_i  MMuujbi  }�(j\i  }�(j^i  K'j_i  MMuj`i  }�(j^i  Kj_i  MMuuuejTi  �jWi  KjXi  �ProjectRepo�jZi  }�(j\i  }�(j^i  Kj_i  Mhuj`i  }�(j^i  K j_i  K>uujbi  }�(j\i  }�(j^i  Kj_i  K>uj`i  }�(j^i  Kj_i  K>uuue���5packages\lib_core\lib\src\repositories\shop_repo.dart�� 53aecb033f61c29b39290a4ce1e2df43�]�(}�(�children�]�(}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3427: jk|  K�ujl|  }�(jj|  Kjk|  K�uuu}�(jb|  �jc|  Kjd|  �5test("amountReceivedByShop == totalAmount satisfies")�jf|  }�(jh|  }�(jj|  Kjk|  K�ujl|  }�(jj|  Kjk|  K�uujn|  }�(jh|  }�(jj|  K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3428: jk|  K�ujl|  }�(jj|  Kjk|  K�uuu}�(jb|  �jc|  Kjd|  �3test("amountReceivedByShop < totalAmount VIOLATES")�jf|  }�(jh|  }�(jj|  Kjk|  K�ujl|  }�(jj|  Kjk|  K�uujn|  }�(jh|  }�(jj|  K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3431: jk|  K�ujl|  }�(jj|  Kjk|  K�uuu}�(jb|  �jc|  Kjd|  �0toFirestoreMap() can emit amountReceivedByShop")�jf|  }�(jh|  }�(jj|  Kjk|  K�ujl|  }�(jj|  Kjk|  K�uujn|  }�(jh|  }�(jj|  K
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3440: jk|  M&ujl|  }�(jj|  Kjk|  M&uuuajb|  �jc|  Kjd|  �5group("ProjectRepo enforces partition at write time")�jf|  }�(jh|  }�(jj|  Kjk|  MJujl|  }�(jj|  Kjk|  Muujn|  }�(jh|  }�(jj|  K	jk|  Mujl|  }�(jj|  Kjk|  Muuuejb|  �jc|  Kjd|  �4group("Cross-tenant integrity — SHAPE invariants")�jf|  }�(jh|  }�(jj|  Kjk|  MKujl|  }�(jj|  Kjk|  K&uujn|  }�(jh|  }�(jj|  Kjk|  K&ujl|  }�(jj|  Kjk|  K&uuuajb|  ��detail��()�jc|  Kjd|  �main�jf|  }�(jh|  }�(jj|  Kjk|  MLujl|  }�(jj|  K jk|  K%uujn|  }�(jh|  }�(jj|  K	jk|  K%ujl|  }�(jj|  Kjk|  K%uuu}�(jb|  �jM}  �2({ShopLifecycle lifecycle = ShopLifecycle.active})�jc|  Kjd|  �_minimalShop�jf|  }�(jh|  }�(jj|  Kjk|  M^ujl|  }�(jj|  K jk|  MRuujn|  }�(jh|  }�(jj|  Kjk|  MRujl|  }�(jj|  Kjk|  MRuuu}�(jb|  �jM}  �()�jc|  Kjd|  �_minimalProject�jf|  }�(jh|  }�(jj|  Kjk|  Mgujl|  }�(jj|  K jk|  M`uujn|  }�(jh|  }�(jj|  Kjk|  M`ujl|  }�(jj|  Kjk|  M`uuue���_packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart�� 090b940120ca09732e2df14f86252c14�]�}�(�
C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3483: �name��shopId��range�}�(�end�}�(�	character�K&�line�Ku�start�}�(j��  Kj��  Kuu�selectionRange�}�(j��  }�(j��  Kj��  Kuj��  }�(j��  Kj��  Kuuu}�(�children�]�(}�(j��  ��detail��I({required List<Map<String, dynamic>> lineItems, String state = 'draft'})�j��  Kj��  �seedDraftProject�j��  }�(j��  }�(j��  Kj��  K7uj��  }�(j��  Kj��  K$uuj��  }�(j��  }�(j��  K!j��  K$uj��  }�(j��  Kj��  K$uuu}�(j��  ]�(}�(j��  �j��  Kj��  �@test("transitions draft → committed with correct totalAmount")�j��  }�(j��  }�(j��  Kj��  Kauj��  }�(j��  Kj��  K>uuj��  }�(j��  }�(j��  Kj��  K>uj��  }�(j��  Kj��  K>uuu}�(j��  �j��  Kj��  �Ltest("Triple Zero invariant: amountReceivedByShop == totalAmount at commit")�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  Kguuj��  }�(j��  }�(j��  Kj��  Kguj��  }�(j��  Kj��  Kguuu}�(j��  �j��  Kj��  �4test("rejects commit on Project in committed state")�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuu}�(j��  �j��  Kj��  �+test("rejects commit on cancelled Project")�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuu}�(j��  �j��  Kj��  �,test("allows commit from negotiating state")�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuu}�(j��  �j��  Kj��  �&test("throws on non-existent Project")�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuu}�(j��  �j��  Kj��  �=test("rejects commit with empty line items (code review P3)")�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuuej��  �j��  Kj��  �!group("applyCustomerCommitPatch")�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K=uuj��  }�(j��  }�(j��  Kj��  K=uj��  }�(j��  Kj��  K=uuu}�(j��  ]�(}�(j��  �jÂ  �6({int totalAmount = 18000, int? amountReceivedByShop})�j��  Kj��  �seedCommittedProject�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj��  }�(j��  }�(j��  K'j��  K�uj��  }�(j��  Kj��  K�uuu}�(j��  �j��  Kj��  �&test("transitions committed → paid")�j��  }�(j��  }�(j��  Kj��  Muj��  }�(j��  Kj��  M uuj��  }�(j��  }�(j��  Kj��  M uj��  }�(j��  Kj��  M uuu}�(j��  �j��  Kj��  �<test("Triple Zero invariant re-verified at paid transition")�j��  }�(j��  }�(j��  Kj��  Muj��  }�(j��  Kj��  M
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96413: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96862: /// Execute the Firestore commit transaction via ProjectRepo.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96875: final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96881: await projectRepo.applyCustomerCommitPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96894: committed = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96906: } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97824: await _createDraftProject(updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97906: await _createDraftProject(updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97918: final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97923: await projectRepo.applyCustomerCancelPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97936: Future<void> _createDraftProject(List<LineItem> items) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97959: 'amountReceivedByShop': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97984: .collection('decision_circles')
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97989: 'primaryCustomerUid': user.uid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98645: final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98649: final project = await projectRepo.getById(arg);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98720: final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98726: await projectRepo.applyCustomerCodPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98730: final updated = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98736: } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98761: final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98767: await projectRepo.applyCustomerBankTransferPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98771: final updated = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98777: } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98802: final projectRepo = ProjectRepo(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98808: await projectRepo.applyCustomerPaymentPatch(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98814: final paid = await projectRepo.getById(_projectId);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:98822: } on ProjectRepoException catch (e) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:101326: � �� �� �)� �3� �>� �K� �X� �b� �s� ��� ��� ��� ��� ��� ��� ��� ��� ��� �� �� �E� �V� �`� �v� ��� ��� ��� ��� ��� ��� �� �� �"� �2� �E� �P� �h� �o� ��� ��� ��� ��� ��� ��� ��� �CustomerAppkey$creationLocationd_0dea112b090073317d4buildcontextref[APP] CustomerApp.build() calledwrapWidthrouterwatch[APP] routerProvider watchedonboarding[APP] onboardingProvider watched — isLoading=isLoading, hasError=, hasValue=hasValueisElderisLargeTextelderTierActivethemeDatadata_buildThemethemeTokenstitleSunil Trading CompanydebugShowCheckedModeBannertheme_buildDefaultThemethemeAnimationDurationrouterConfigtokensisElderTierextuseMaterial3colorSchemeseedColorprimaryColorHexreplaceFirst#radix|4278190080extensionsdefaultExt_curatedShortlistRepoProviderfirestoreshopIdProviderread_inventorySkuRepoProvidercuratedShortlistsPreviewProviderreposhortlistslistAllmapsoccasionTagoccasionoccasionLabeltitleDevanagariskuCountskuIdsInOrderlengthtoListgrowablecuratedShortlistByOccasionProvidercallallShortlistscastfirstWhereorElsedependenciesnameshortlistSkusProvidershortlistfutureskuReposkusgetByIdsskuMap:sync-for-iteratoriteratormoveNextcurrent[]=skuIdwhereidcontainsKey[]allActiveSkusProvideractiveisActiveinStocksortabbasePricecompareToskuByIdProviderwatchByIdChatStatemessagespendingMessageIdsthreadisLoadingOlderhasOlderMessagescopyWithChatController_log_messagesSub_acceptingProposal_projectIdargonDisposecancelshopIdauthProviderusercurrentUserthreadRefcollectionshopsdocchatThreadsthreadSnapgetexiststhreadIdthreadDataprojectIdcustomerUiduidcustomerDisplayNamedisplayNameparticipantUidscreatedAtunreadCountForCustomerunreadCountForShopkeepersetchatThreadRepoapplyParticipantPatch_startMessageListenerinitialMessages_fetchMessages>=sendTexttextstatemessageId_nowoptimisticMessageauthorUidauthorRoletypesentAttextBodyaddcustomerreadByUidsupdatednewPendingremoveacceptPriceProposalproposalMsgmisPriceProposalproposedPricetargetLineItemIdlineItemIdprojectRefprojectslineItemNotFoundrunTransactiontxnsnapcurrentStatedraftnegotiatingrawItemslineItemsupdatedItemsskuNametotalAmountlineItemFoundrawitemfinalPriceeffectivePricetoIntunitPriceInrqtyquantity+*warningacceptPriceProposal: lineItemId= not found in project= — abortingupdateupdatedAtsysMsgRefsystem₹ पर  पक्का हुआmaxAttemptstimeoutacceptPriceProposal: surfacing lineItemNotFound to UIlineItemNotFound:invalidateinfoprice proposal accepted: messageId=eacceptPriceProposal failed: logloadOlderMessagesoldestMessageisNotEmptyfirstqueryorderBydescendinglimitstartAftertoIso8601StringolderMessagesdocsmergedaddAlllimitToLastsnapshotsincludeMetadataChangessourcelistenanyrmcontainsconfirmedIdstoSetpendingMessagescancelOnErroronDoneonErrorchatControllerProviderfamilyCustomerChatScreenstringscreateState_CustomerChatScreenState_hasMarkedReadchatAsyncwidgetbackgroundColorshopBackgroundbodychildopsAppNotAuthorizedstylebodyDevaorderSuffixsubstring-toUpperCasethreadTitlechatThreadTitleWithOrderloadingappBarshopSurfaceiconThemecolorshopPrimaryshopAccenterrorerrchatStateaddPostFrameCallbackmarkThreadAsReadcurrentUiddebugLabeldeliveryStatusesmsgdraftStateproposalMetadatalineItemliisAcceptedoriginalPricecurrentUserUidonSendTextnotifieronLoadOlderonBackonAcceptProposalReadTrackingControllerbatchbatchCount>commitreadTrackingProviderreadStatusLabelothersisEmptyreadStatusSeenreadStatusSeenByCountOnboardingStatelocaleCodeshopOnboardingController[ONBOARDING] build() ENTERED[ONBOARDING] authProvider OK[ONBOARDING] shopId=existing[ONBOARDING] currentUser=nullsignInAnonymousReading shop doc...shopDocactiveFromDayshopLifecycleChangedAtdpdpRetentionUntilShop doc read failed: Reading theme doc...themeDocTheme doc read failed: Firestore reads done, getting SharedPreferences...prefsSharedPreferences loaded, resolving locale...remoteConfiguserOverridegetStringOnboarding complete — locale=, shop=toggleLocalenewCodehiennewStringssetStringrefreshTheme_fallbackShopbrandNamebrandNameEnglishbrandNameDevanagariownerUidmarketmarketArea_normalizeTimestampvaluetoDateonboardingControllerProvider_localePrefsKeySplashScreen_SplashScreenState_controller_fadeAnimation_scaleAnimationinitStatevsyncdurationcurvedparentcurvebeginendanimateforwardfromdisposeopacityscalemainAxisAlignmentchildrenwidthheightdecorationshapegradientborder__SplashScreenState&State&SingleTickerProviderStateMixin_ticker_tickerModeNotifier was disposed with an active Ticker.runtimeType created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active. The Ticker must be disposed before calling super.dispose().describeForErrorThe offending ticker wasremoveListener_updateTickercreateTickeronTick is a SingleTickerProviderStateMixin but multiple tickers were created.A SingleTickerProviderStateMixin can only be used as a TickerProvider once.created by _updateTickerModeNotifieractivatemutednewNotifieraddListenerdebugFillPropertiespropertiestickerDescription#0#0#0#3#0#3#isSet#0#1#0#1#isSet#0#5#0#5#isSet#0#7#0#7#isSetactive but mutedinactive and mutedinactivetickerdescriptionshowSeparatordefaultValuepwauthProviderInstanceProvider_TimelineEntrylabeltimestampisCurrentOrderDetailScreenprojectAsyncforegroundColorshopTextOnPrimaryordersTitleh2DevafontSizebackgrounddecorationColordecorationStyledecorationThicknessfontFamilyfontFamilyFallbackfontFeaturesfontStylefontVariationsfontWeightforegroundinheritleadingDistributionletterSpacinglocaleoverflowpackageshadowstextBaselinewordSpacingprojectemptyOrdersList_buildDetailshortIdpaddingcrossAxisAlignmentborderRadiusboxShadowmonoNumeralshopTextPrimaryorderItemCount · #fontFamilyEnglishBodyshopTextSecondaryorderStatusLabel_buildTimelineonPressed_generateAndShareInvoiceiconorderDownloadReceiptsidetextStylelineItemsHeader_buildLineItemsentries_buildTimelineEntriesi<entryisFirstisLastcommittedAttimelineCommittedpaidAtudhaarLedgerIdtimelineUdhaarStartedtimelinePaidtimelineBankTransferPendingdeliveredAttimelineDeliveringtimelineDeliveredclosedAttimelineClosedtimelineCancelledtimelineDraftshopDivider×mountedshowSnackBarcontentreceiptGeneratingsnackBarAnimationStyledevaDisplaydevaBodydevaBodyItalicmonotemplatedevaDisplayFontdevaBodyFontdevaBodyFontItalicmonoFontcontaineronboardingStatecustomerNamereceiptCustomerFallbackpayloadshopTokenspdfBytesgeneratetempDirdatefileNamefilepath/writeAsBytesflushmodesubjectreceiptShareSubjectreceiptGenerationErrorshade700_TimelineRowactiveColortextColorshopTextMuted_formatDatehouramPmPMAMminminutetoStringpadLeft0day monthNamemonthyear, :customerProjectDetailProviderprojectCustomerUidlastMessageAtOrderListScreenprojectsAsyncnoOrdersYettextAlignonRefreshitemCountseparatorBuilder__itemBuilderctx_OrderCardstateLabelonTap/orders/withValuesalphabluecolorSpacegreenredcaptionDevaâ‚¹lastMessagePreviewmaxLines_stateLabelstateBadgeDraftstateBadgeNegotiatingstateBadgeCommittedstateBadgePaidstateBadgeDeliveringstateBadgeAwaitingVerificationstateBadgeClosedstateBadgeCancelledcustomerProjectsProviderisEqualToarrayContainsarrayContainsAnyisGreaterThanisGreaterThanOrEqualToisLessThanisLessThanOrEqualToisNotEqualToisNullwhereInwhereNotInisElderTierProviderpersonaStateLargeTextNotifier_loadgetBoollarge_text_enabledtogglesetBoolLargeTextTogglesizelargeTextToggleLabelonChangedlargeTextProviderPersonamemummyJipapaJibhabhidadichachaJiothervalues#index#name_enumToStringPersona._namePersonaStatepersonacustomLabeldisplayLabelPersonaNotifierindexgetIntpersona_indexpersona_custom_labelsetPersonasetIntcurrent_shop_idcurrent_user_uiddecision_circlescurrentActivePersonapersonaDisplayLabelmergePersonaToggleButtonguestModeEnabledguest_mode_enabled_showPersonaSheetmainAxisSizecustomLabelControllerbuildersetSheetStatepersonaSheetTitlespacingrunSpacingpisSelectedselectedselectedColoronSelectedpopcontrollermaxLengthhintTextpersonaCustomLabelHinthintStyleonSubmittedtrimthenPersonaAppBarIndicatorpersonaProviderCommitFlowStageidleenteringPhoneawaitingOtpcommittingcommittedCommitFlowStage.CommitFlowStatestageverificationIdphoneE164errorMessagecommittedProjectCommitController_cooldownTimer_otpCooldownSecondsotpCooldownSecondsstartCommitneedsOtpisAnonymous_executeCommitcustomerPhonephoneNumbersendOtpresultrequestPhoneVerification_startCooldownOTP send failed: verifyOtpAndCommitotpCodecustomerRepocoordinatorupgradeAnonymousToPhonelogEventparameterscallOptionsOTP verify failed: projectRepoapplyCustomerCommitPatchgetByIdpost-commit read failed (commit succeeded): project committed: commit transaction failed: messagecommit failed (network/unknown): unknownretrytimer<=_mapAuthErrorcodeotpInvalidCodeotpCodeExpiredinvalidPhoneNumbernetworkquotaExhaustedcommitControllerProviderCommitScreen_CommitScreenState_phoneController_otpController_phoneFormKey_otpFormKeycommitAsyncdraftAsynccommitButtonPakkaelevationscrolledUnderElevationflowState_buildOrderSummary_buildPhoneInput_buildOtpInput_buildCommitting_buildConfirmation_buildErroremptyDraftListitemstotal × ₹_buildCommitBartoporderTotalLabeltapTargetMinshopCommitfontFamilyDevanagariBodyotpPromptBhaiyaNeedsItkeyboardTypeautovalidateModevalidatordigitsreplaceAll[^0-9]validationRequirednormalizedstartsWith91labelTextphoneInputLabellabelStyleprefixText+91 prefixStylefocusedBorderborderSidecooldownisCoolingDownvalidate+91disabledBackgroundColorwithOpacitydisabledForegroundColorotpResendCountdownotpSendButtonotpCodeLabelcounterTextotpVerifyButtonwatchedStatetweensemanticLabelOrder confirmedcommitSuccessTitle/project//paymentproceedToPaymenterrorTextcommitFailedErrorDraftStateDraftController[DRAFT] querying drafts for uid=, shopId=[DRAFT] query succeeded, docs=st[DRAFT] query FAILED: [DRAFT] stack: addSkuskualreadyExistsnewItemnameDevanagari_createDraftProject_updateDraftLineItemsremoveLineItem_deleteProjectupdateQuantitynewQuantitynotesundoRemoveLineItemcancelDraftapplyCustomerCancelPatchfoldsumlineTotalInrprojectDatacustomerIdamountReceivedByShoplineItemsCounttoJsondcEnabledprimaryCustomerUidparticipantssessionIdpersonaLabelमैंlastSeenAtdelete_generateIddraftControllerProviderDraftListScreenonBrowseonTalkToBhaiyaonCommitmyListTitle_buildEmptyState_buildItemsList_computeTotalskuAddToListdirectionalignmentRemove itemonDismissedremovedItemdraftItemRemovedactiondraftUndoRemoveonRemoveonQuantityChangedconfirmeddraftQtyHighTitledraftQtyHighBodyactionsdraftQtyHighCanceldraftQtyHighConfirm_buildBottomBardraftTotalLabelskuTalkToBhaiya_DraftLineItemTileDecrease quantityIncrease quantityconstraintsminWidthminHeight_QuantityButtonPaymentFlowStagelaunchingawaitingReturnrecordingpaidPaymentFlowStage.PaymentFlowStatePaymentControllerlaunchUpiPaymentshopVpashopNameupiUrilaunching UPI intent: canLaunchnoUpiAppUPI launch failed: launchFailedselectCodapplyCustomerCodPatchCOD selected: COD selection failed: COD failed (network/unknown): selectBankTransferapplyCustomerBankTransferPatchbank transfer reported: bank transfer failed: bank transfer failed (network/unknown): confirmPaymentcustomerVpaapplyCustomerPaymentPatchpayment recorded: payment recording failed: payment failed (network/unknown): paymentControllerProviderPaymentScreenpaymentAsyncupiPayButton_buildPaymentOptions_buildLoading_buildAwaitingReturn_buildSuccessupiVpa_showOtherMethodspaymentOtherMethodsPayment processingpaymentProcessingpaymentSuccessPakkaPayment successfulpaymentSuccessViewOrder/landingpaymentSuccessBackHomenoUpiAppFoundpaymentFailedPayment errorsheetContextcodOption_showCodConfirmationhasBankDetailsbankTransferOption_showBankDetailsdialogContextcodConfirmNotecodConfirmButtonisScrollControlledbankAccountNumberLabelbankAccountNumberbankIfscLabelbankIfscbankAccountHolderLabelbankAccountHolderNamebankBranchLabelbankBranchUPIbankTransferMarkPaid_OtherMethodTile_BankDetailRowonLongPressCopiedDeactivationBannershopLifecycleonFaqTaponExportTapretentionDaysdifferenceinDaysclampbannerTextshopPurgeScheduledBannershopDeactivatingBannerbottomshopDeactivationFaqTitledataExportCtaDeactivationFaqScreen_faqItemदुकान क्यों बंद हो रही है?मेरे पैसे का क्या होगा?मेरे ऑर्डर का क्या होगा?उधार खाता?मेरा डेटा कब तक सुरक्षित है?आपका डेटा  दिन तक सुरक्षित है। उसके बाद हटा दिया जाएगा।questionanswerPresenceBannerpresenceStatuspresenceMessagereturnTimehasAwayVoiceNoteonPlayVoiceNoteavailableresolvedStringsreturnTextpresenceReturnBy_statusIcontooltippresenceListenVoiceCustomerUdhaarScreenledgersAsyncudhaarScreenTitlefontFamilyDevanagariDisplayledgersudhaarNoLedgersopenlisClosedclosed_buildSummaryCardudhaarOpenLedgersledger_buildLedgerCardudhaarClosedLedgersopenLedgerstotalBaakirunningBalanceudhaarTotalBaakiudhaarOpenAccountsCountudhaarOriginalAmountPrefix: ₹recordedAmountudhaarSettledBadgeudhaarBaakiLabelpartialPaymentReferencesudhaarPartialPaymentCountreminderCountLifetimeudhaarRemindersSentCountledgerId_udhaarLedgerRepoProvider_customerUdhaarLedgersProviderwatchByCustomerFirebaseOptionsdefaultTargetPlatformkIsWebTargetPlatformDefaultFirebaseOptionsandroidioscurrentPlatformDefaultFirebaseOptions are not supported for this platform.fbmainauthProviderInstanceProvider must be overridden in main.dartoptionsResolved shopId=firebaseAuthsetCustomKeysetUserPropertyanalyticscrashlyticsoverridesoverrideWithValueurinewShopIdshop re-bind requested:  (current=)stackrecordErrorfatalinformationprintDetailsreason_configureLogginglevelonRecordrecord[] loggerName: routerProviderinitialLocationredirectmatchedLocation/unresolved-shophasErrorisReadyisOnSplashisOnLandingroutesinnerRefpreviewsfeaturedProductslifecycledeactivationBanner/deactivation-faqpresenceBanneronShortlistTap/shortlist/onGreetingPlayautoPlayGreetingonPresenceVoiceNotepreviewShortlistshasGreetingVoiceNotegreetingVoiceNoteIdgreetingDurationSecondscurrentLocaleCodeonLocaleToggleonMyListTap/draftonOrdersTap/ordersonUdhaarTap/udhaaronDeactivationFaqTaponProductTap/sku/shellRefshellOnboardingonVoiceNotepageBuilderpageKey/chat/commit/project/:id/commitpathParameters/project/:id/payment/orders/:idretentionUntil/shortlist/:occasionTagshortlistAsyncskusAsyncemptyShortlistNotYetCuratedonSkuTap/sku/:skuIdskuAsyncgoldenHourUrlfallbackPhotoUrlsworkingUrlgoldenHourPhotoUrlworkingLightPhotoUrlonAddToList/project/:id/chat_buildTransitionPagetransitionsBuilderanimationsecondaryAnimationpositiontransitionDurationfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/app.dartMaterialAppsRGBfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/chat/customer_chat_screen.dartTextCenterScaffoldAppBarCircularProgressIndicatorYugmaErrorBannerpendingdeliveredChatScreenuser_locale_overridecentercircleयुTiro Devanagari Hindifile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/onboarding/splash_screen.dartContainerSizedBoxयुगम दुकानmaterialColumnScaleTransitionFadeTransitionTickers used by AnimationControllers should be disposed by calling dispose() on the AnimationController itself. Otherwise, the ticker will leak.If a State is used for multiple AnimationController objects, or if it is passed to other objects and those objects might use it more than one time in total, then instead of mixing in a SingleTickerProviderStateMixin, use a regular TickerProviderStateMixin.file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_detail_screen.dartstartExpandedRowdeliveringMaterialIconsDownload receiptIconOutlinedButtonSingleChildScrollViewawaitingVerificationcancelledDividerPaddingSnackBarIntrinsicHeightfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_list_screen.dartYugmaListSkeletonListViewRefreshIndicatorSpacerellipsisInkWellfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/large_text_toggle.dartMuktaSwitchमम्मी जीपापा जीभाभीदादीचाचा जीकोई औरfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/persona_toggle.dartMaterialnoneChoiceChipWrapsolidTextFieldStatefulBuilderNot signed inauth_phone_verifiedinvalidCodecodeExpiredfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/commit_screen.dartstretchspaceBetweenElevatedButtonSafeAreaonUserInteractionTextFormFieldFormBuilderTextButtonTransformTweenAnimationBuilderdecision_circle_enabledfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_list_screen.dartendToStartSnackBarActionAlertDialogDismissibleIconButtonexternalApplicationfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/payment_screen.dartGestureDetectorpurgedfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dartpurgeScheduledसुनील भैया ने दुकान बंद करने का फ़ैसला किया है। यह उनका निजी फ़ैसला है।अगर आपने भुगतान किया है और ऑर्डर पूरा नहीं हुआ, तो आपका पैसा वापस आ जाएगा।चल रहे ऑर्डर रुक गए हैं। अगर सुनील भैया ने पहले ही बना दिया है, तो डिलीवरी होगी।आपका उधार खाता जैसा है वैसा रहेगा — रुका हुआ। कोई नया भुगतान नहीं माँगा जाएगा।file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/presence_banner.dartawaybusyWithCustomeratEventfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dartAIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_81:934939527575:android:f6700e7b887be9c298dcd2934939527575yugma-dukaan-devyugma-dukaan-dev.firebasestorage.appAIzaSyALRsfjo7C8QD1hODxP6YB9xrSK94mgCwk1:934939527575:ios:b8d3e901fad2bab898dcd2com.yugmalabs.customerAppDefaultFirebaseOptions have not been configured for web - you can reconfigure this by running the FlutterFire CLI again.iOSmacOSDefaultFirebaseOptions have not been configured for macos - you can reconfigure this by running the FlutterFire CLI again.windowsDefaultFirebaseOptions have not been configured for windows - you can reconfigure this by running the FlutterFire CLI again.linuxDefaultFirebaseOptions have not been configured for linux - you can reconfigure this by running the FlutterFire CLI again.file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/main.dartProviderScopeALLINFOfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/routes/router.dartBharosaLandingConsumerverticalmaxdownदुकान नहीं मिलीShop could not be resolved.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:101327: Please re-open via the shop link.EB GaramondShopkeeperPresenceDockMissing route parameterShortlistScreenSkuDetailCardSlideTransitionpackage:customer_app/app.dart@methods@constructorspackage:customer_app/features/browse/shortlist_providers.dart@fields@getterspackage:customer_app/features/chat/chat_controller.dart@setterspackage:customer_app/features/chat/customer_chat_screen.dartpackage:customer_app/features/chat/read_tracking_controller.dartpackage:customer_app/features/onboarding/onboarding_controller.dartpackage:customer_app/features/onboarding/splash_screen.dartpackage:flutter/src/widgets/ticker_provider.dartpackage:customer_app/features/orders/order_detail_screen.dartpackage:customer_app/features/orders/order_list_screen.dartpackage:customer_app/features/pariwar/elder_tier_provider.dartpackage:customer_app/features/pariwar/large_text_toggle.dartpackage:customer_app/features/pariwar/persona_toggle.dartdart:corepackage:customer_app/features/project/commit_controller.dartpackage:customer_app/features/project/commit_screen.dartpackage:customer_app/features/project/draft_controller.dartpackage:customer_app/features/project/draft_list_screen.dartpackage:customer_app/features/project/payment_controller.dartpackage:customer_app/features/project/payment_screen.dartpackage:customer_app/features/shop/deactivation_banner.dartpackage:customer_app/features/shop/presence_banner.dartpackage:customer_app/features/udhaar/customer_udhaar_screen.dartpackage:customer_app/firebase_options.dartpackage:customer_app/main.dartpackage:customer_app/routes/router.dartpackage:flutter/material.dartpackage:flutter_riverpod/flutter_riverpod.dartpackage:lib_core/lib_core.dartpackage:flutter_riverpod/src/consumer.dartConsumerWidgetpackage:flutter/src/foundation/key.dartKeypackage:flutter/src/widgets/widget_inspector.dart_LocationObjectpackage:flutter/src/widgets/framework.dartBuildContextWidgetRefWidgetpackage:flutter/src/foundation/print.dartdebugPrintStringintpackage:go_router/src/router.dartGoRouterpackage:riverpod/src/framework.dartProviderListenablepackage:riverpod/src/common.dartAsyncValueboolAsyncValueX|get#hasErrorpackage:flutter/src/material/theme_data.dartThemeDataAsyncValueX|whenOrNullpackage:lib_core/src/theme/shop_theme_tokens.dartShopThemeTokenspackage:flutter/src/material/app.dartDurationpackage:lib_core/src/theme/yugma_theme_extension.dartYugmaThemeExtension@factoriesfromTokenspackage:flutter/src/material/color_scheme.dartColorSchemefromSeeddart:uiColorparse_ShopThemeTokens&Object&_$ShopThemeTokensPattern_GrowableList_literal1ThemeExtensionsunilTradingCompanyDefaultpackage:cloud_firestore/cloud_firestore.dartpackage:riverpod/src/provider.dartProviderpackage:lib_core/src/repositories/curated_shortlist_repo.dartCuratedShortlistRepoProviderRefFirebaseFirestoreinstancepackage:lib_core/src/shop_id_provider.dartShopIdProvidershopIdProviderProviderRefpackage:lib_core/src/repositories/inventory_sku_repo.dartInventorySkuRepopackage:riverpod/src/future_provider.dartFutureProviderListpackage:lib_core/src/components/bharosa_landing/bharosa_landing.dartCuratedShortlistPreviewFutureProviderRefdart:asyncFuturepackage:lib_core/src/models/curated_shortlist.dartCuratedShortlistEnumName|get#nameShortlistOccasion_CuratedShortlist&Object&_$CuratedShortlistIterableFutureProviderFamilypackage:riverpod/src/builders.dartFutureProviderFamilyBuilder==ProviderOrFamilypackage:lib_core/src/models/inventory_sku.dartInventorySkuFamilyBaseAlwaysAliveRefreshableMapIterator_InventorySku&Object&_$InventorySkunumpackage:riverpod/src/stream_provider.dartStreamProviderFamilyStreamProviderFamilyBuilderStreamProviderRefStreampackage:logging/logging.dartpackage:lib_core/src/models/message.dartMessageSetpackage:lib_core/src/models/chat_thread.dartChatThreadpackage:riverpod/src/async_notifier.dartAutoDisposeFamilyAsyncNotifierpackage:logging/src/logger.dartLoggerStreamSubscriptionQuerySnapshotAutoDisposeAsyncNotifierProviderRefBuildlessAutoDisposeAsyncNotifierpackage:lib_core/src/adapters/auth_provider.dartAuthProviderAppUserDocumentReferenceCollectionReferenceDocumentSnapshotpackage:cloud_firestore_platform_interface/src/get_options.dartGetOptionsfromJsondart:collectionLinkedHashMapofFieldValueserverTimestamppackage:cloud_firestore_platform_interface/src/set_options.dartSetOptions_$ChatThreadImplDateTimepackage:lib_core/src/repositories/chat_thread_repo.dartChatThreadRepopackage:lib_core/src/models/chat_thread_patch.dart_$ChatThreadParticipantPatchImplChatThreadParticipantPatchAsyncValueX|get#valueOrNullAsyncNotifierBase_$MessageImplMessageAuthorRoleMessageTypeAsyncDataLinkedHashSetIterableExtensions|get#firstOrNull_Message&Object&_$MessageTransactionStackTracepackage:lib_core/src/utils/format_inr.dartformatInrExceptionpackage:lib_core/src/observability/observability.dartObservabilitypackage:firebase_crashlytics/firebase_crashlytics.dartFirebaseCrashlyticsQueryQueryDocumentSnapshotpackage:cloud_firestore_platform_interface/src/pigeon/messages.pigeon.dartListenSourceFunctionAutoDisposeAsyncNotifierProviderFamilyAutoDisposeAsyncNotifierProviderBuilderAutoDisposeAsyncNotifierProviderFamilyBuilderpackage:go_router/go_router.dartConsumerStatefulWidgetpackage:lib_core/src/locale/strings_base.dartAppStringsConsumerStateYugmaThemeContext|get#yugmaThemeStateAutoDisposeFamilyAsyncNotifierProviderImplAutoDisposeNotifierFamilyBasepackage:flutter/src/material/scaffold.dartpackage:flutter/src/widgets/basic.dartpackage:flutter/src/widgets/text.dartpackage:flutter/src/painting/text_style.dartTextStyleAsyncValueX|whenpackage:flutter/src/material/app_bar.dartpackage:flutter/src/widgets/icon_theme_data.dartIconThemeDatapackage:flutter/src/material/progress_indicator.dartpackage:lib_core/src/components/yugma_error_banner.dartpackage:lib_core/src/components/chat/chat_screen.dartpackage:flutter/src/widgets/binding.dartWidgetsBindingpackage:flutter/src/scheduler/binding.dartSchedulerBindingpackage:lib_core/src/components/chat/chat_bubble.dartMessageDeliveryStatusProposalDisplayMetadatapackage:lib_core/src/models/line_item.dartLineItem_LineItem&Object&_$LineItemRefreshablepackage:go_router/src/misc/extensions.dartGoRouterHelper|popWriteBatcharrayUnionpackage:lib_core/src/locale/strings_hi.dartAppStringsHipackage:flutter/foundation.dartpackage:firebase_remote_config/firebase_remote_config.dartpackage:shared_preferences/shared_preferences.dartpackage:lib_core/src/models/shop.dartShopAsyncNotifierAsyncNotifierProviderRefBuildlessAsyncNotifierpackage:shared_preferences/src/shared_preferences_legacy.dartSharedPreferencesgetInstanceFirebaseRemoteConfigpackage:lib_core/src/locale/locale_resolver.dartLocaleResolverresolve_Shop&Object&_$ShopforCodefallbackForShopId_$ShopImplpackage:cloud_firestore_platform_interface/src/timestamp.dartTimestampAsyncNotifierProviderImplStatefulWidgetpackage:flutter/src/animation/animation_controller.dartAnimationControllerpackage:flutter/src/animation/animation.dartAnimationdoublepackage:flutter/src/animation/animations.dartCurvedAnimationpackage:flutter/src/animation/curves.dartCubicpackage:flutter/src/animation/tween.dartTweenAnimatablepackage:flutter/src/scheduler/ticker.dartTickerFuturepackage:flutter/src/widgets/transitions.dartpackage:flutter/src/rendering/flex.dartMainAxisAlignment_literal5package:flutter/src/widgets/container.dartpackage:flutter/src/painting/box_decoration.dartBoxDecorationpackage:flutter/src/painting/box_border.dartBoxShapepackage:flutter/src/painting/gradient.dartLinearGradientBorderallSingleTickerProviderStateMixinTickerpackage:flutter/src/foundation/change_notifier.dartValueListenablepackage:flutter/src/foundation/assertions.dartFlutterErrorfromParts_literal4package:flutter/src/foundation/diagnostics.dartDiagnosticsNodeErrorSummaryErrorDescriptionTypeErrorHintListenable_literal3describeIdentityTickerModegetNotifierDiagnosticPropertiesBuilderDiagnosticsPropertydart:iopackage:path_provider/path_provider.dartpackage:pdf/widgets.dartpackage:share_plus/share_plus.dartpackage:lib_core/src/models/project.dartProjectAutoDisposeStreamProviderFamilyAutoDisposeStreamProviderAutoDisposeFamilyBasePaintTextDecorationTextDecorationStyleFontFeatureFontStyleFontVariationFontWeightTextLeadingDistributionLocalepackage:flutter/src/painting/text_painter.dartTextOverflowShadowTextBaseline_Project&Object&_$Projectpackage:flutter/src/widgets/single_child_scroll_view.dartpackage:flutter/src/painting/edge_insets.dartEdgeInsetsCrossAxisAlignmentpackage:flutter/src/painting/border_radius.dartBorderRadiuscircularpackage:lib_core/src/theme/tokens.dartYugmaShadowscardProjectState_literal2package:flutter/src/material/outlined_button.dartpackage:flutter/src/widgets/icon.dartstyleFrompackage:flutter/src/painting/borders.dartBorderSidepackage:flutter/src/material/divider.dartScaffoldMessengerpackage:flutter/src/material/snack_bar.dartpackage:flutter/src/animation/animation_style.dartAnimationStyleScaffoldFeatureControllerSnackBarClosedReasonScaffoldMessengerStatepackage:pdf/src/widgets/font.dartFonthelveticahelveticaObliquecourierpackage:lib_core/src/invoice/invoice_template.dartInvoiceTemplateProviderContainerpackage:flutter_riverpod/src/framework.dartcontainerOfInvoicePayloaddart:typed_dataUint8ListDirectorygetTemporaryDirectoryFileFileModeShareshareXFilespackage:cross_file/src/types/io.dartXFilepackage:flutter/src/material/colors.dartMaterialColorStatelessWidgetAutoDisposeStreamProviderBuilderAutoDisposeStreamProviderFamilyBuilderAutoDisposeStreamProviderRefpackage:lib_core/src/components/yugma_skeleton_card.dartTextAlignpackage:flutter/src/material/refresh_indicator.dartdelayedpackage:flutter/src/widgets/scroll_view.dartseparatedpackage:flutter/src/material/ink_well.dartGoRouterHelper|pushColorSpacepackage:flutter/src/widgets/spacer.dart_EmptyStreampackage:state_notifier/state_notifier.dartStateNotifierpackage:flutter/src/widgets/icon_data.dartIconDatapackage:flutter/src/material/switch.dartpackage:riverpod/src/state_notifier_provider.dartStateNotifierProviderStateNotifierProviderRefpackage:flutter/services.dart_Enumpackage:flutter/src/material/material.dartMainAxisSizepackage:flutter/src/widgets/editable_text.dartTextEditingControllerpackage:flutter/src/material/bottom_sheet.dartshowModalBottomSheetpackage:flutter/src/painting/rounded_rectangle_border.dartRoundedRectangleBorderpackage:flutter/src/material/choice_chip.dartpackage:flutter/src/services/haptic_feedback.dartHapticFeedbackselectionClickpackage:flutter/src/widgets/navigator.dartNavigatorNavigatorStatepackage:flutter/src/material/text_field.dartpackage:flutter/src/material/input_decorator.dartInputDecorationpackage:flutter/src/material/input_border.dartOutlineInputBorderChangeNotifierFamilyAsyncNotifierTimerPhoneVerificationResultAuthExceptionpackage:lib_core/src/repositories/customer_repo.dartCustomerRepopackage:lib_core/src/services/phone_upgrade_coordinator.dartPhoneUpgradeCoordinatorPhoneUpgradeResultPhoneUpgradeAnalyticsParamsforResultpackage:firebase_analytics_platform_interface/src/analytics_call_options.dartAnalyticsCallOptionspackage:firebase_analytics/firebase_analytics.dartFirebaseAnalyticspackage:lib_core/src/repositories/project_repo.dartProjectRepopackage:lib_core/src/models/project_patch.dart_$ProjectCustomerCommitPatchImplProjectCustomerCommitPatchProjectRepoExceptionperiodicAuthErrorCodeAsyncNotifierProviderFamilyAsyncNotifierProviderFamilyBuilderGlobalKeypackage:flutter/src/widgets/form.dartFormStateFamilyAsyncNotifierProviderImplNotifierFamilyBaseRenderObjectWidgetpackage:flutter/src/widgets/safe_area.dartpackage:flutter/src/material/elevated_button.dartheavyImpact_literal6package:flutter/src/material/text_form_field.dartpackage:flutter/src/services/text_input.dartTextInputTypeAutovalidateModeRegExp_literal8package:flutter/src/material/text_button.dartpackage:flutter/src/widgets/tween_animation_builder.dart_$LineItemImpl_$ProjectCustomerCancelPatchImplProjectCustomerCancelPatch_$ProjectImplpackage:flutter/src/widgets/dismissible.dartValueKeyDismissDirectionpackage:flutter/src/painting/alignment.dartAlignmentmediumImpactpackage:flutter/src/material/dialog.dartshowDialogpackage:flutter/src/material/icon_button.dartpackage:flutter/src/rendering/box.dartBoxConstraintspackage:url_launcher/url_launcher.dartUripackage:lib_core/src/services/upi_intent_builder.dartUpiIntentBuilderpackage:url_launcher/src/url_launcher_uri.dartcanLaunchUrllaunchUrlpackage:url_launcher/src/types.dartLaunchMode_$ProjectCustomerCodPatchImplProjectCustomerCodPatch_$ProjectCustomerBankTransferPatchImplProjectCustomerBankTransferPatch_$ProjectCustomerPaymentPatchImplProjectCustomerPaymentPatch_literal7GoRouterHelper|gopackage:flutter/src/widgets/gesture_detector.dartpackage:flutter/src/services/clipboard.dartClipboardsetDataClipboardDataShopLifecyclepackage:lib_core/src/models/udhaar_ledger.dartUdhaarLedger_UdhaarLedger&Object&_$UdhaarLedgerpackage:lib_core/src/repositories/udhaar_ledger_repo.dartUdhaarLedgerRepopackage:firebase_core/firebase_core.dartpackage:firebase_core_platform_interface/firebase_core_platform_interface.dartUnsupportedErrorpackage:flutter/src/foundation/platform.dartpackage:firebase_auth/firebase_auth.dartUnimplementedErrorrunZonedGuardedWidgetsFlutterBindingensureInitializedpackage:lib_core/src/firebase_client.dartFirebaseClientinitializepackage:lib_core/src/feature_flags/remote_config_loader.dartRemoteConfigLoaderpackage:lib_core/src/services/tenant_resolver.dartTenantResolverresolveShopIdpackage:lib_core/src/adapters/auth_provider_factory.dartAuthProviderFactoryFirebaseAuthpackage:lib_core/src/services/session_bootstrap.dartSessionBootstrapverifyPersistedUserrunAppOverride_InternalProvider&ProviderBase&OverrideWithValueMixinuriLinkStreamparseTenantSlugunawaitedpersistShopIdrootpackage:logging/src/level.dartLevelpackage:logging/src/log_record.dartLogRecordpackage:go_router/src/state.dartGoRouterStatepackage:go_router/src/route.dartRouteBaseGoRouteShellRoutepackage:lib_core/src/components/bharosa_landing/shopkeeper_presence_dock.dartpackage:go_router/src/pages/custom_transition_page.dartCustomTransitionPagepackage:lib_core/src/components/browse/shortlist_screen.dartlightImpactStreamProviderpackage:lib_core/src/components/browse/sku_detail_card.dartLocalKeyOffsetCurve_microseconds_ChatThreadParticipantPatch_ChatThreadParticipantPatch&Object&_$ChatThreadParticipantPatchGradient_TextStyle&Object&DiagnosticableDiagnosticableTree_DiagnosticableTree&Object&DiagnosticableAlignSingleChildRenderObjectWidgetProgressIndicatorEdgeInsetsGeometryonlysymmetricshrinkRadiusellipticalBorderRadiusGeometry_RoundedRectangleBorder&OutlinedBorder&_RRectLikeBorderOutlinedBorderShapeBorderInputBorder_ProjectCustomerCancelPatch_ProjectCustomerCancelPatch&Object&_$ProjectCustomerCancelPatch_ProjectCustomerCodPatch_ProjectCustomerCodPatch&Object&_$ProjectCustomerCodPatch_ProjectCustomerBankTransferPatch_ProjectCustomerBankTransferPatch&Object&_$ProjectCustomerBankTransferPatchOffsetBaseFlexMultiChildRenderObjectWidget_Override_durationlinecolumnrgcdxyTileModetileModecolorsstopstransform_fontFamilyFallback_packagetextSpanstrutStyletextDirectionsoftWraptextScaleFactortextScalersemanticsLabelsemanticsIdentifiertextWidthBasistextHeightBehaviorselectionColor_locationwidthFactorheightFactor_ActivityIndicatorType_indicatorTypestrokeWidthstrokeAlignstrokeCaptrackGapyear2023valueColorsemanticsValueleftrightcodePointfontPackagematchTextDirectionfillweightgradeopticalSizeapplyTextScalingblendModepackage:flutter/src/painting/colors.dartColorSwatch_swatchcountcardHeightflexisBroadcasttopLefttopRightbottomLeftbottomRightBorderStylegapPaddingstackTracesigneddecimal_maskapiKeyappIdmessagingSenderIdauthDomaindatabaseURLstorageBucketmeasurementIdtrackingIddeepLinkURLSchemeandroidClientIdiosClientIdiosBundleIdappGroupIdpackage:flutter/src/painting/basic_types.dartAxisVerticalDirectionClipverticalDirectionclipBehaviorAlignmentDirectionalpackage:flutter/src/gestures/recognizer.dartDragStartBehaviorextendBodyextendBodyBehindAppBarfloatingActionButtonfloatingActionButtonLocationfloatingActionButtonAnimatorpersistentFooterButtonspersistentFooterAlignmentdraweronDrawerChangedendDraweronEndDrawerChangeddrawerScrimColorbottomNavigationBarbottomSheetresizeToAvoidBottomInsetprimarydrawerDragStartBehaviordrawerEdgeDragWidthdrawerEnableOpenDragGestureendDrawerEnableOpenDragGesturerestorationId_dx_dyvm.call-site-attributes.metadata    p] `� �� �] �� �E  �]         l  �  G_  XV  _  r�  ��  �+  �k  �G  �  �� ' ZJ �� �/ �� �K m � 8� ; A� p]    ����   |05589740ef         ! (  E ��  d ��  �� ��  �� ��  �� �r  �� ��  � �  �F �8  �e �  �� �&  L�F�چR)�I�`�S�D�A�����"�m�h�m�����_�K�����7�$�7�)��L����2�C�s� �&�Հ���ʃ=���@�ׄ�,���ǀ����9�%��'����ȆE�4�1�z�����8�+�.�(�:�+���                            ��    ��     \a��  `��  	 xx� `jx`
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:891959: _asInt(project['totalAmount'] ?? project['amountReceivedByShop']) ?? 0;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905432: //   /shops/{shopId}/decision_circles/{projectId}.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905468: required String primaryCustomerUid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905733: String get primaryCustomerUid => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905765: String primaryCustomerUid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905788: Object? primaryCustomerUid = null,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905802: primaryCustomerUid: null == primaryCustomerUid
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905803: ? _value.primaryCustomerUid
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905804: : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905833: String primaryCustomerUid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905854: Object? primaryCustomerUid = null,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905868: primaryCustomerUid: null == primaryCustomerUid
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905869: ? _value.primaryCustomerUid
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905870: : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905894: required this.primaryCustomerUid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905909: final String primaryCustomerUid;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905935: return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905946: (identical(other.primaryCustomerUid, primaryCustomerUid) ||
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905947: other.primaryCustomerUid == primaryCustomerUid) &&
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905962: primaryCustomerUid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905988: required final String primaryCustomerUid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:906001: String get primaryCustomerUid;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:906064: primaryCustomerUid: json['primaryCustomerUid'] as String,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:906079: 'primaryCustomerUid': instance.primaryCustomerUid,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909356: ///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909399: @Default(0) int amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909450: /// True iff `amountReceivedByShop == totalAmount`. Required invariant at
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909452: bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909504: int get amountReceivedByShop => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909569: int amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909611: Object? amountReceivedByShop = null,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909662: amountReceivedByShop: null == amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909663: ? _value.amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909664: : amountReceivedByShop // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909750: int amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909790: Object? amountReceivedByShop = null,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909841: amountReceivedByShop: null == amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909842: ? _value.amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909843: : amountReceivedByShop // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909925: this.amountReceivedByShop = 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:909986: final int amountReceivedByShop;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910055: return 'Project(projectId: $projectId, shopId: $shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt, createdAt: $createdAt)';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910077: (identical(other.amountReceivedByShop, amountReceivedByShop) ||
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910078: other.amountReceivedByShop == amountReceivedByShop) &&
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910125: amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910170: final int amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910223: int get amountReceivedByShop;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910317: amountReceivedByShop:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910318: (json['amountReceivedByShop'] as num?)?.toInt() ?? 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910363: 'amountReceivedByShop': instance.amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910479: /// operator-partition fields (`state`, `committedAt`, `amountReceivedByShop`,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910486: /// Triple Zero invariant (`amountReceivedByShop == totalAmount`) at write time.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910499: /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910510: 'amountReceivedByShop': totalAmount,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910526: /// `amountReceivedByShop == totalAmount` (set at commit time by C3.4)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910593: /// `amountReceivedByShop` which customer code paths MUST NOT write.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910602: int? amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910623: if (amountReceivedByShop != null) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910624: out['amountReceivedByShop'] = amountReceivedByShop;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910658: /// closedAt == null AND amountReceivedByShop == 0`.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910678: // to draft must not carry a non-zero amountReceivedByShop because
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910681: 'amountReceivedByShop': 0,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911509: int? get amountReceivedByShop => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911539: int? amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911572: Object? amountReceivedByShop = freezed,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911595: amountReceivedByShop: freezed == amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911596: ? _value.amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911597: : amountReceivedByShop // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911662: int? amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911692: Object? amountReceivedByShop = freezed,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911715: amountReceivedByShop: freezed == amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911716: ? _value.amountReceivedByShop
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911717: : amountReceivedByShop // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911777: this.amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911801: final int? amountReceivedByShop;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911837: return 'ProjectOperatorPatch(state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911848: (identical(other.amountReceivedByShop, amountReceivedByShop) ||
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911849: other.amountReceivedByShop == amountReceivedByShop) &&
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911881: amountReceivedByShop,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911910: final int? amountReceivedByShop,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"class ProjectRepo|createDraft|decision_circles|currentActivePersona|primaryCustomerUid|Project\\(\" packages apps -g \"*.dart\"" in C:\Alok\Business Projects\Almira-Project
 succeeded in 385ms:
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:47:    Future<void> seedProject({
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:69:        await seedProject();
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:92:        await seedProject();
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:153:        await seedProject(totalAmount: 150000, lineItemsCount: 3);
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:235:        await seedProject();
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:296:        await seedProject();
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:328:        await seedProject(totalAmount: 22000);
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:346:        await seedProject();
packages\lib_core\test\invoice\invoice_template_test.dart:41:  Project _minimalProject({
packages\lib_core\test\invoice\invoice_template_test.dart:46:    return Project(
packages\lib_core\test\invoice\invoice_template_test.dart:84:      project: _minimalProject(
packages\lib_core\test\cross_tenant_integrity_test.dart:69:        final proj = Project(
packages\lib_core\test\cross_tenant_integrity_test.dart:146:        final p = _minimalProject().copyWith(
packages\lib_core\test\cross_tenant_integrity_test.dart:154:        final p = _minimalProject().copyWith(
packages\lib_core\test\cross_tenant_integrity_test.dart:162:        final p = _minimalProject().copyWith(
packages\lib_core\test\cross_tenant_integrity_test.dart:353:Project _minimalProject() => Project(
packages\lib_core\test\repositories\project_repo_test.dart:38:  Future<String> seedDraftProject({
packages\lib_core\test\repositories\project_repo_test.dart:65:      final projectId = await seedDraftProject(
packages\lib_core\test\repositories\project_repo_test.dart:107:      final projectId = await seedDraftProject(
packages\lib_core\test\repositories\project_repo_test.dart:128:      // field stays at whatever createDraft seeded (0). The Triple Zero
packages\lib_core\test\repositories\project_repo_test.dart:140:      final projectId = await seedDraftProject(
packages\lib_core\test\repositories\project_repo_test.dart:167:      final projectId = await seedDraftProject(
packages\lib_core\test\repositories\project_repo_test.dart:182:      final projectId = await seedDraftProject(
packages\lib_core\test\repositories\project_repo_test.dart:222:      final projectId = await seedDraftProject(lineItems: []);
packages\lib_core\test\repositories\project_repo_test.dart:245:    Future<String> seedCommittedProject({
packages\lib_core\test\repositories\project_repo_test.dart:267:      final projectId = await seedCommittedProject();
packages\lib_core\test\repositories\project_repo_test.dart:312:      final projectId = await seedDraftProject(lineItems: []);
packages\lib_core\test\repositories\project_repo_test.dart:333:    Future<String> seedCommittedProject() async {
packages\lib_core\test\repositories\project_repo_test.dart:351:      final projectId = await seedCommittedProject();
packages\lib_core\test\repositories\project_repo_test.dart:410:    Future<String> seedProject({
packages\lib_core\test\repositories\project_repo_test.dart:432:      final projectId = await seedProject(state: 'committed');
packages\lib_core\test\repositories\project_repo_test.dart:448:      final projectId = await seedProject(state: 'awaiting_verification');
packages\lib_core\test\repositories\project_repo_test.dart:461:      final projectId = await seedProject(state: 'draft');
packages\lib_core\test\repositories\project_repo_test.dart:476:      final projectId = await seedProject(
packages\lib_core\test\repositories\project_repo_test.dart:490:      final projectId = await seedProject(state: 'committed');
packages\lib_core\test\repositories\project_repo_test.dart:524:    Future<String> seedProject({
packages\lib_core\test\repositories\project_repo_test.dart:548:      final projectId = await seedProject(state: 'paid');
packages\lib_core\test\repositories\project_repo_test.dart:569:      final projectId = await seedProject(
packages\lib_core\test\repositories\project_repo_test.dart:585:      final projectId = await seedProject(
packages\lib_core\test\repositories\project_repo_test.dart:605:      final projectId = await seedProject(
packages\lib_core\test\repositories\project_repo_test.dart:748:  // Phase 2 new methods: createDraft, applyCustomerDraftLineItemPatch,
packages\lib_core\test\repositories\project_repo_test.dart:766:    // createDraft
packages\lib_core\test\repositories\project_repo_test.dart:769:    test('createDraft stores document with correct fields', () async {
packages\lib_core\test\repositories\project_repo_test.dart:770:      final id = await repo.createDraft(
packages\lib_core\test\repositories\project_repo_test.dart:793:      final id = await repo.createDraft(
packages\lib_core\test\repositories\project_repo_test.dart:856:      final id = await repo.createDraft(
apps\customer_app\test\features\project\payment_controller_test.dart:38:  Future<String> seedCommittedProject() async {
apps\customer_app\test\features\project\payment_controller_test.dart:56:    final projectId = await seedCommittedProject();
apps\customer_app\test\features\project\payment_controller_test.dart:70:    final projectId = await seedCommittedProject();
apps\customer_app\test\features\project\payment_controller_test.dart:87:    final projectId = await seedCommittedProject();
apps\customer_app\test\features\project\draft_controller_test.dart:32:        project: _testProject(),
apps\customer_app\test\features\project\draft_controller_test.dart:41:        project: _testProject(),
apps\customer_app\test\features\project\draft_controller_test.dart:55:        project: _testProject(),
apps\customer_app\test\features\project\draft_controller_test.dart:169:        project: _testProject(),
apps\customer_app\test\features\project\draft_controller_test.dart:185:        project: _testProject(),
apps\customer_app\test\features\project\draft_controller_test.dart:203:        project: _testProject(),
apps\customer_app\test\features\project\draft_controller_test.dart:333:Project _testProject({String projectId = 'project-1'}) {
apps\customer_app\test\features\project\draft_controller_test.dart:334:  return Project(
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:43:Future<void> _seedAwaitingVerificationProject(
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:73:      await _seedAwaitingVerificationProject(fake, projectId);
apps\customer_app\lib\features\project\draft_controller.dart:149:      await _createDraftProject(updatedItems);
apps\customer_app\lib\features\project\draft_controller.dart:174:        await _deleteProject(current.project!.projectId);
apps\customer_app\lib\features\project\draft_controller.dart:231:      await _createDraftProject(updatedItems);
apps\customer_app\lib\features\project\draft_controller.dart:261:  Future<void> _createDraftProject(List<LineItem> items) async {
apps\customer_app\lib\features\project\draft_controller.dart:309:          .collection('decision_circles')
apps\customer_app\lib\features\project\draft_controller.dart:314:        'primaryCustomerUid': user.uid,
apps\customer_app\lib\features\project\draft_controller.dart:326:    final project = Project(
apps\customer_app\lib\features\project\draft_controller.dart:377:  Future<void> _deleteProject(String projectId) async {
apps\customer_app\lib\features\pariwar\persona_toggle.dart:9:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:110:          'currentActivePersona': persona.name,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:249:  String get primaryCustomerUid => throw _privateConstructorUsedError;
packages\lib_core\lib\src\models\decision_circle.freezed.dart:259:  String? get currentActivePersona => throw _privateConstructorUsedError;
packages\lib_core\lib\src\models\decision_circle.freezed.dart:281:      String primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:283:      String? currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:304:    Object? primaryCustomerUid = null,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:306:    Object? currentActivePersona = freezed,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:318:      primaryCustomerUid: null == primaryCustomerUid
packages\lib_core\lib\src\models\decision_circle.freezed.dart:319:          ? _value.primaryCustomerUid
packages\lib_core\lib\src\models\decision_circle.freezed.dart:320:          : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\decision_circle.freezed.dart:326:      currentActivePersona: freezed == currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:327:          ? _value.currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:328:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\decision_circle.freezed.dart:349:      String primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:351:      String? currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:370:    Object? primaryCustomerUid = null,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:372:    Object? currentActivePersona = freezed,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:384:      primaryCustomerUid: null == primaryCustomerUid
packages\lib_core\lib\src\models\decision_circle.freezed.dart:385:          ? _value.primaryCustomerUid
packages\lib_core\lib\src\models\decision_circle.freezed.dart:386:          : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\decision_circle.freezed.dart:392:      currentActivePersona: freezed == currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:393:          ? _value.currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:394:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\decision_circle.freezed.dart:410:      required this.primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:413:      this.currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:425:  final String primaryCustomerUid;
packages\lib_core\lib\src\models\decision_circle.freezed.dart:445:  final String? currentActivePersona;
packages\lib_core\lib\src\models\decision_circle.freezed.dart:451:    return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
packages\lib_core\lib\src\models\decision_circle.freezed.dart:462:            (identical(other.primaryCustomerUid, primaryCustomerUid) ||
packages\lib_core\lib\src\models\decision_circle.freezed.dart:463:                other.primaryCustomerUid == primaryCustomerUid) &&
packages\lib_core\lib\src\models\decision_circle.freezed.dart:466:            (identical(other.currentActivePersona, currentActivePersona) ||
packages\lib_core\lib\src\models\decision_circle.freezed.dart:467:                other.currentActivePersona == currentActivePersona) &&
packages\lib_core\lib\src\models\decision_circle.freezed.dart:478:      primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:480:      currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:504:      required final String primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:506:      final String? currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:517:  String get primaryCustomerUid;
packages\lib_core\lib\src\models\decision_circle.freezed.dart:528:  String? get currentActivePersona;
apps\customer_app\lib\features\pariwar\elder_tier_provider.dart:4:// AC #1: when currentActivePersona is elder, rebuild ThemeData with:
packages\lib_core\lib\src\models\decision_circle.g.dart:33:      primaryCustomerUid: json['primaryCustomerUid'] as String,
packages\lib_core\lib\src\models\decision_circle.g.dart:39:      currentActivePersona: json['currentActivePersona'] as String?,
packages\lib_core\lib\src\models\decision_circle.g.dart:48:      'primaryCustomerUid': instance.primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.g.dart:50:      'currentActivePersona': instance.currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.
packages\lib_core\lib\src\models\decision_circle.dart:39:    required String primaryCustomerUid,
packages\lib_core\lib\src\models\decision_circle.dart:49:    String? currentActivePersona,
packages\lib_core\lib\src\repositories\project_repo.dart:6:// `updateProject(Map<String, dynamic>)` method. Static analysis enforces
packages\lib_core\lib\src\repositories\project_repo.dart:51:class ProjectRepoException implements Exception {
packages\lib_core\lib\src\repositories\project_repo.dart:64:class ProjectRepo {
packages\lib_core\lib\src\repositories\project_repo.dart:465:  /// Called only from customer_app via DraftController._createDraftProject.
packages\lib_core\lib\src\repositories\project_repo.dart:467:  Future<String> createDraft({
packages\lib_core\lib\src\repositories\project_repo.dart:489:    _log.info('createDraft: projectId=$projectId totalAmount=$totalAmount');
packages\lib_core\lib\src\models\project.dart:62:  const factory Project({
packages\lib_core\lib\src\models\project.freezed.dart:599:    return 'Project(projectId: $projectId, shopId: $shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt, createdAt: $createdAt)';
packages\lib_core\lib\src\models\project.freezed.dart:705:  const factory _Project(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages'"\\lib_core\\lib\\src\\repositories\\project_repo.dart | ForEach-Object { "'$i++; if($i -ge 440 -and $i -le 525){ '"'{0,4}: {1}' -f "'$i, $_ } } ; $i=0; Get-Content apps'"\\customer_app\\lib\\features\\project\\draft_controller.dart | ForEach-Object { "'$i++; if($i -ge 250 -and $i -le 340){ '"'{0,4}: {1}' -f "'$i, $_ } } ; $i=0; Get-Content apps'"\\customer_app\\lib\\features\\pariwar\\persona_toggle.dart | ForEach-Object { "'$i++; if($i -ge 90 -and $i -le 125){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 441ms:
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
 521:     });
 522:     _log.info(
 523:       'applyCustomerDraftLineItemPatch: projectId=$projectId '
 524:       'items=${items.length}',
 525:     );
 250:       const ProjectCustomerCancelPatch(),
 251:     );
 252: 
 253:     // Reset draft state.
 254:     state = const AsyncData(DraftState(project: null, lineItems: []));
 255:   }
 256: 
 257:   // ---------------------------------------------------------------------------
 258:   // Private helpers
 259:   // ---------------------------------------------------------------------------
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "class PhoneUpgradeCoordinator|upgradeAnonymousToPhone|linkWithCredential|signInWithCredential|isPhoneVerified|phone" packages apps -g "*.dart"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 342ms:
packages\lib_core\lib\lib_core.dart:110:export 'src/services/phone_upgrade_coordinator.dart';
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
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:59:/// credential-already-in-use error from linkWithCredential and recovering
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:60:/// via signInWithCredential(e.credential).
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:81:                        : AuthTier.phoneVerified,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:83:                    isPhoneVerified: !u.isAnonymous,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:84:                    phoneNumber: u.phoneNumber,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:98:      isPhoneVerified: false,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:105:          String phoneE164) async =>
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:115:    // runs internally: the linkWithCredential fails, the provider
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:117:    // signInWithCredential to sign into the existing dest UID, and
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:122:      tier: AuthTier.phoneVerified,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:124:      isPhoneVerified: true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:125:      phoneNumber: '+919876543210',
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:153:/// linkWithCredential succeeds, UID preserved, user becomes phone-verified.
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:155:/// Bypasses firebase_auth_mocks 0.14.x's broken linkWithCredential
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:157:/// the mock doesn't handle the anonymous→phone-verified state transition.
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:176:      isPhoneVerified: false,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:183:          String phoneE164) async =>
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:192:    // Happy path: linkWithCredential succeeds, UID preserved.
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:195:      tier: AuthTier.phoneVerified,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:197:      isPhoneVerified: true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:198:      phoneNumber: '+919876543210',
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:217:  const phoneE164 = '+919876543210';
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:218:  const destUid = 'phone-verified-existing-uid';
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:243:    test('linkWithCredential preserves UID and marks phone-verified', () async {
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:246:      final result = await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:249:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:254:      expect(result.user.isPhoneVerified, isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:257:      expect(result.user.phoneNumber, equals(phoneE164));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:259:      // PRD I6.2 AC #3: Customer doc updated with phoneVerifiedAt + phoneNumber
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:267:      expect(custDoc.data()!['isPhoneVerified'], isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:268:      expect(custDoc.data()!['phoneNumber'], equals(phoneE164));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:269:      expect(custDoc.data()!['phoneVerifiedAt'], isNotNull);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:313:        'isPhoneVerified': true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:314:        'phoneNumber': phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:332:      final result = await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:335:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:341:      expect(result.user.isPhoneVerified, isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:349:    test('destination customer doc has phone stamp after collision merger',
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:351:      await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:354:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:364:      expect(destDoc.data()!['isPhoneVerified'], isTrue);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:365:      expect(destDoc.data()!['phoneNumber'], equals(phoneE164));
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:366:      expect(destDoc.data()!['phoneVerifiedAt'], isNotNull);
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:370:      await coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:373:        phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:392:        coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:395:          phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:404:      // doc must not get a stale phoneVerifiedAt.
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:428:        'isPhoneVerified': true,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:429:        'phoneNumber': phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:430:        'phoneVerifiedAt': originalDestTimestamp,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:437:        coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:440:          phoneE164: phoneE164,
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:445:      // Verify dest doc's phoneVerifiedAt is unchanged — if markPhoneVerified
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:456:        destDoc.data()!['phoneVerifiedAt'],
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:479:        coordinator.upgradeAnonymousToPhone(
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:482:          phoneE164: phoneE164,
apps\shopkeeper_app\test\widget_test.dart:54:          isPhoneVerified: false,
apps\shopkeeper_app\test\widget_test.dart:498:                      isPhoneVerified: false,
apps\shopkeeper_app\test\inventory_test.dart:655:                      isPhoneVerified: false,
apps\shopkeeper_app\test\inventory_test.dart:706:                      isPhoneVerified: false,
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:84:          reason: 'phone should be digits-only, +91 and spaces stripped',
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:292:    // characters on the receiving phone.
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:317:              'the same message on the receiving phone as we authored',
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:362:        // WhatsApp's URL parser on the receiving phone).
packages\lib_core\test\observability\observability_smoke_test.dart:24:      'auth_phone_otp_requested',
packages\lib_core\test\observability\observability_smoke_test.dart:25:      'auth_phone_verified',
packages\lib_core\test\adapters\auth_provider_stubs_test.dart:5://   1. Throw UnimplementedError on the phone-verification path (they are stubs)
packages\lib_core\test\adapters\auth_provider_stubs_test.dart:97:        'phone path throws UnimplementedError (use email magic link instead)', // skip: platform plugin not available in CI test env
packages\lib_core\test\adapters\auth_provider_stubs_test.dart:139:        'phone path throws UnimplementedError (UI must skip OTP screen)', // skip: platform plugin not available in CI test env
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
packages\lib_core\lib\src\adapters\auth_provider.dart:25:  /// Tier 1 — phone-verified. Required at the commit moment per C3.4.
packages\lib_core\lib\src\adapters\auth_provider.dart:26:  /// Maps to PRD `phoneVerified`.
packages\lib_core\lib\src\adapters\auth_provider.dart:27:  phoneVerified,
packages\lib_core\lib\src\adapters\auth_provider.dart:45:    required this.isPhoneVerified,
packages\lib_core\lib\src\adapters\auth_provider.dart:46:    this.phoneNumber,
packages\lib_core\lib\src\adapters\auth_provider.dart:49:    this.phoneVerifiedAt,
packages\lib_core\lib\src\adapters\auth_provider.dart:52:  /// Stable Firebase UID. Survives the anonymous → phone-verified upgrade
packages\lib_core\lib\src\adapters\auth_provider.dart:53:  /// per SAD §4 Flow 1 (linkWithCredential preserves the UID).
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
packages\lib_core\lib\src\adapters\auth_provider.dart:195:/// `linkWithCredential` call DID fail. The coordinator needs to know both
packages\lib_core\lib\src\adapters\auth_provider.dart:206:/// the failed-link exception and call `signInWithCredential` with it —
packages\lib_core\lib\src\adapters\auth_provider.dart:218:  /// The existing phone-verified AppUser the provider signed into as
packages\lib_core\lib\src\adapters\auth_provider.dart:245:///      linkWithCredential when called on an anonymous session.
packages\lib_core\lib\src\adapters\auth_provider.dart:249:  /// Currently authenticated user (anonymous, phone-verified, or Google).
packages\lib_core\lib\src\adapters\auth_provider.dart:260:  /// Tier 1, step 1 of 2: send the OTP code to the user's phone.
packages\lib_core\lib\src\adapters\auth_provider.dart:269:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164);
packages\lib_core\lib\src\adapters\auth_provider.dart:272:  /// session to phone-verified.
packages\lib_core\lib\src\adapters\auth_provider.dart:275:  /// via `linkWithCredential` so the customer's draft Project, Decision
packages\lib_core\lib\src\services\session_bootstrap.dart:114:      'tier=${user.tier} phoneVerified=${user.isPhoneVerified}',
packages\lib_core\lib\src\services\session_bootstrap.dart:127:            'is_phone_verified': user.isPhoneVerified ? 1 : 0,
packages\lib_core\lib\src\services\session_bootstrap.dart:134:    // this UID without exposing phone number (which would violate
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:6:// phone OTP flow against MSG91's HTTP API at ~₹0.20/SMS.
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:47:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:49:    //   - body: {mobile: phoneE164.substring(1), authkey: msg91AuthKey, ...}
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:68:    //   - if anonymous → upgrade preserves UID via linkWithCredential
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:2:// PhoneUpgradeCoordinator — orchestrates the anonymous → phone upgrade flow.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:15://   1. anonymous user tries linkWithCredential with phone credential
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:17://      phone-verified that number with a different UID)
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:44:/// from the abandoned anonymous UID to the existing phone-verified UID.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:160:  /// Clean linkWithCredential. Anonymous UID is preserved.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:164:  /// credential-already-in-use collision. Existing phone-verified UID
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:171:class PhoneUpgradeCoordinator {
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:185:  /// Upgrade the currently-signed-in anonymous user to phone-verified.
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:188:  ///   1. Confirm the phone OTP via AuthProvider. If the current session
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:189:  ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:191:  ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:195:  ///      by signing into the existing phone-verified UID via the
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:207:  /// the user is phone-verified in Firebase Auth but the Customer Firestore
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:212:  /// and surface "phone verified but profile not saved — please retry" to
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:215:  Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:218:    required String phoneE164,
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:224:        'upgradeAnonymousToPhone called with no signed-in user',
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:229:        'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:235:      // Happy path: linkWithCredential preserves the UID (SAD §4 Flow 1).
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:242:      await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:245:        'phone upgrade happy path: uid=${linkedUser.uid} phone=$phoneE164',
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:254:      // e.credential + signInWithCredential. The exception carries the
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:271:      // inspect and repair. We also do NOT mark the dest phone-verified
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:279:      // Step 2: write phone stamp to the destination customer doc. Per
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:283:      await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:291:        'phone upgrade collision merger complete: sourceUid=$sourceUid '
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:292:        'destUid=${destUser.uid} phone=$phoneE164',
packages\lib_core\lib\src\services\phone_upgrade_coordinator.dart:308:/// `auth_phone_verified` which IS in the canonical set. The caller fires
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:26:  /// fire-and-forget increment to `system/phone_auth_quota/shops/{shopId}` so
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:82:  // Tier 1 — Phone OTP (with anonymous → phone upgrade preserving UID)
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:87:    String phoneE164,
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:89:    if (!_isE164(phoneE164)) {
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:92:        'Phone number "$phoneE164" is not in E.164 format',
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:123:        phoneNumber: phoneE164,
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:176:        final linkResult = await existing!.linkWithCredential(credential);
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:181:            'linkWithCredential returned null user',
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:196:        // call signInWithCredential with it, which signs into the
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:197:        // existing phone-verified UID without consuming a new OTP.
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:203:            // shouldn't happen for phone auth but we handle it defensively.
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:211:            final signInResult = await _auth.signInWithCredential(recovered);
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:216:                'collision recovery signInWithCredential returned null user',
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:231:              'collision recovery signInWithCredential failed: '
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:242:    // ---- Plain phone sign-in (no anonymous session) ----
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:244:      final cred = await _auth.signInWithCredential(credential);
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:249:          'signInWithCredential returned null user',
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:312:      final cred = await _auth.signInWithCredential(credential);
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:317:          'Google signInWithCredential returned null user',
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
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:115:    final phoneDigits = whatsappRaw.replaceAll(RegExp(r'[^0-9]'), '');
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:116:    if (phoneDigits.isEmpty) {
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:142:        Uri.parse('https://wa.me/$phoneDigits?text=$encodedMessage');
packages\lib_core\lib\src\adapters\comms_channel_whatsapp.dart:146:      'phone=$phoneDigits',
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:34:  /// The phone path becomes a no-op — UI must skip the phone step entirely
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:37:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:39:      'AuthProviderEmailMagicLink does not support phone verification. '
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:6:// asks for a phone number; payment proceeds directly via UPI intent, which
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:37:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:39:      'AuthProviderUpiOnly does not collect phone numbers at commit. '
packages\lib_core\lib\src\models\customer.g.dart:14:      phoneNumber: json['phoneNumber'] as String?,
packages\lib_core\lib\src\models\customer.g.dart:15:      isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
packages\lib_core\lib\src\models\customer.g.dart:16:      phoneVerifiedAt: json['phoneVerifiedAt'] == null
packages\lib_core\lib\src\models\customer.g.dart:18:          : DateTime.parse(json['phoneVerifiedAt'] as String),
packages\lib_core\lib\src\models\customer.g.dart:32:      'phoneNumber': instance.phoneNumber,
packages\lib_core\lib\src\models\customer.g.dart:33:      'isPhoneVerified': instance.isPhoneVerified,
packages\lib_core\lib\src\models\customer.g.dart:34:      'phoneVerifiedAt': instance.phoneVerifiedAt?.toIso8601String(),
packages\lib_core\lib\src\models\customer.freezed.dart:26:  String? get phoneNumber => throw _privateConstructorUsedError;
packages\lib_core\lib\src\models\customer.freezed.dart:27:  bool get isPhoneVerified => throw _privateConstructorUsedError;
packages\lib_core\lib\src\models\customer.freezed.dart:28:  DateTime? get phoneVerifiedAt => throw _privateConstructorUsedError;
packages\lib_core\lib\src\models\customer.freezed.dart:56:      String? phoneNumber,
packages\lib_core\lib\src\models\customer.freezed.dart:57:      bool isPhoneVerified,
packages\lib_core\lib\src\models\customer.freezed.dart:58:      DateTime? phoneVerifiedAt,
packages\lib_core\lib\src\models\customer.freezed.dart:82:    Object? phoneNumber = freezed,
packages\lib_core\lib\src\models\customer.freezed.dart:83:    Object? isPhoneVerified = null,
packages\lib_core\lib\src\models\customer.freezed.dart:84:    Object? phoneVerifiedAt = freezed,
packages\lib_core\lib\src\models\customer.freezed.dart:102:      phoneNumber: freezed == phoneNumber
packages\lib_core\lib\src\models\customer.freezed.dart:103:          ? _value.phoneNumber
packages\lib_core\lib\src\models\customer.freezed.dart:104:          : phoneNumber // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\customer.freezed.dart:106:      isPhoneVerified: null == isPhoneVerified
packages\lib_core\lib\src\models\customer.freezed.dart:107:          ? _value.isPhoneVerified
packages\lib_core\lib\src\models\customer.freezed.dart:108:          : isPhoneVerified // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\customer.freezed.dart:110:      phoneVerifiedAt: freezed == phoneVerifiedAt
packages\lib_core\lib\src\models\customer.freezed.dart:111:          ? _value.phoneVerifiedAt
packages\lib_core\lib\src\models\customer.freezed.dart:112:          : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\customer.freezed.dart:142:      String? phoneNumber,
packages\lib_core\lib\src\models\customer.freezed.dart:143:      bool isPhoneVerified,
packages\lib_core\lib\src\models\customer.freezed.dart:144:      DateTime? phoneVerifiedAt,
packages\lib_core\lib\src\models\customer.freezed.dart:166:    Object? phoneNumber = freezed,
packages\lib_core\lib\src\models\customer.freezed.dart:167:    Object? isPhoneVerified = null,
packages\lib_core\lib\src\models\customer.freezed.dart:168:    Object? phoneVerifiedAt = freezed,
packages\lib_core\lib\src\models\customer.freezed.dart:186:      phoneNumber: freezed == phoneNumber
packages\lib_core\lib\src\models\customer.freezed.dart:187:          ? _value.phoneNumber
packages\lib_core\lib\src\models\customer.freezed.dart:188:          : phoneNumber // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\customer.freezed.dart:190:      isPhoneVerified: null == isPhoneVerified
packages\lib_core\lib\src\models\customer.freezed.dart:191:          ? _value.isPhoneVerified
packages\lib_core\lib\src\models\customer.freezed.dart:192:          : isPhoneVerified // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\customer.freezed.dart:194:      phoneVerifiedAt: freezed == phoneVerifiedAt
packages\lib_core\lib\src\models\customer.freezed.dart:195:          ? _value.phoneVerifiedAt
packages\lib_core\lib\src\models\customer.freezed.dart:196:          : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\customer.freezed.dart:221:      this.phoneNumber,
packages\lib_core\lib\src\models\customer.freezed.dart:222:      this.isPhoneVerified = false,
packages\lib_core\lib\src\models\customer.freezed.dart:223:      this.phoneVerifiedAt,
packages\lib_core\lib\src\models\customer.freezed.dart:240:  final String? phoneNumber;
packages\lib_core\lib\src\models\customer.freezed.dart:243:  final bool isPhoneVerified;
packages\lib_core\lib\src\models\customer.freezed.dart:245:  final DateTime? phoneVerifiedAt;
packages\lib_core\lib\src\models\customer.freezed.dart:271:    return 'Customer(shopId: $shopId, customerId: $customerId, displayName: $displayName, phoneNumber: $phoneNumber, isPhoneVerified: $isPhoneVerified, phoneVerifiedAt: $phoneVerifiedAt, upiVpa: $upiVpa, previousProjectIds: $previousProjectIds, createdAt: $createdAt)';
packages\lib_core\lib\src\models\customer.freezed.dart:284:            (identical(other.phoneNumber, phoneNumber) ||
packages\lib_core\lib\src\models\customer.freezed.dart:285:                other.phoneNumber == phoneNumber) &&
packages\lib_core\lib\src\models\customer.freezed.dart:286:            (identical(other.isPhoneVerified, isPhoneVerified) ||
packages\lib_core\lib\src\models\customer.freezed.dart:287:                other.isPhoneVerified == isPhoneVerified) &&
packages\lib_core\lib\src\models\customer.freezed.dart:288:            (identical(other.phoneVerifiedAt, phoneVerifiedAt) ||
packages\lib_core\lib\src\models\customer.freezed.dart:289:                other.phoneVerifiedAt == phoneVerifiedAt) &&
packages\lib_core\lib\src\models\customer.freezed.dart:304:      phoneNumber,
packages\lib_core\lib\src\models\customer.freezed.dart:305:      isPhoneVerified,
packages\lib_core\lib\src\models\customer.freezed.dart:306:      phoneVerifiedAt,
packages\lib_core\lib\src\models\customer.freezed.dart:332:      final String? phoneNumber,
packages\lib_core\lib\src\models\customer.freezed.dart:333:      final bool isPhoneVerified,
packages\lib_core\lib\src\models\customer.freezed.dart:334:      final DateTime? phoneVerifiedAt,
packages\lib_core\lib\src\models\customer.freezed.dart:350:  String? get phoneNumber;
packages\lib_core\lib\src\models\customer.freezed.dart:352:  bool get isPhoneVerified;
packages\lib_core\lib\src\models\customer.freezed.dart:354:  DateTime? get phoneVerifiedAt;
packages\lib_core\lib\src\models\decision_circle.dart:9:// which family member is currently looking at the phone and maintains a
packages\lib_core\lib\src\models\customer.dart:18:    String? phoneNumber,
packages\lib_core\lib\src\models\customer.dart:19:    @Default(false) bool isPhoneVerified,
packages\lib_core\lib\src\models\customer.dart:20:    DateTime? phoneVerifiedAt,
packages\lib_core\lib\src\locale\strings_en.dart:218:      'Sunil-bhaiya will contact you for delivery — we need your phone number';
packages\lib_core\lib\src\locale\strings_en.dart:221:  String get phoneInputLabel => 'Enter your phone number';
packages\lib_core\lib\src\locale\strings_en.dart:770:      'Microphone permission needed — please allow in settings';
packages\lib_core\lib\src\locale\strings_en.dart:996:  String get searchHintOrders => 'Search — name, phone, amount';
packages\lib_core\lib\src\locale\strings_hi.dart:227:  String get phoneInputLabel => 'अपना फ़ोन नंबर दीजिए';
packages\lib_core\lib\src\locale\strings_base.dart:272:  String get phoneInputLabel;
packages\lib_core\lib\src\locale\strings_base.dart:277:  /// "Send OTP" button on phone input screen.
packages\lib_core\lib\src\locale\strings_base.dart:844:  /// Microphone permission needed message.
packages\lib_core\lib\src\repositories\customer_repo.dart:4:// Sprint 2.1 scope: the minimum write surface needed by the phone-upgrade
packages\lib_core\lib\src\repositories\customer_repo.dart:12://   - markPhoneVerified(uid, phoneE164) — upgrade stamp per PRD I6.2 AC #3
packages\lib_core\lib\src\repositories\customer_repo.dart:95:        'isPhoneVerified': false,
packages\lib_core\lib\src\repositories\customer_repo.dart:103:  /// Mark a customer as phone-verified with E.164 phone number.
packages\lib_core\lib\src\repositories\customer_repo.dart:106:  /// `linkWithCredential` on the Firebase Auth side per PRD I6.2 AC #3.
packages\lib_core\lib\src\repositories\customer_repo.dart:107:  /// Uses server timestamp for `phoneVerifiedAt` so the value is
packages\lib_core\lib\src\repositories\customer_repo.dart:109:  Future<void> markPhoneVerified(String uid, String phoneE164) async {
packages\lib_core\lib\src\repositories\customer_repo.dart:112:        'isPhoneVerified': true,
packages\lib_core\lib\src\repositories\customer_repo.dart:113:        'phoneNumber': phoneE164,
packages\lib_core\lib\src\repositories\customer_repo.dart:114:        'phoneVerifiedAt': FieldValue.serverTimestamp(),
packages\lib_core\lib\src\repositories\customer_repo.dart:119:    _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
packages\lib_core\lib\src\repositories\customer_repo.dart:122:  /// Mark an anonymous customer document as orphaned after a phone-upgrade
packages\lib_core\lib\src\repositories\customer_repo.dart:126:  /// Per PRD I6.2 AC #4: when `linkWithCredential` fails with
packages\lib_core\lib\src\repositories\customer_repo.dart:128:  /// phone-verified UID, migrates state via a one-shot Cloud Function,
packages\lib_core\lib\src\models\message.dart:51:  /// The customer side of the conversation (anonymous or phone-verified).
packages\lib_core\lib\src\models\message.dart:52:  /// Maps to PRD `anonymous` + `phoneVerified` auth tiers.
packages\lib_core\lib\src\models\project.dart:97:    /// Operator-owned. Set when customer enters phone OTP at commit.
packages\lib_core\lib\src\models\project.freezed.dart:53:  /// Operator-owned. Set when customer enters phone OTP at commit.
packages\lib_core\lib\src\models\project.freezed.dart:544:  /// Operator-owned. Set when customer enters phone OTP at commit.
packages\lib_core\lib\src\models\project.freezed.dart:773:  /// Operator-owned. Set when customer enters phone OTP at commit.
packages\lib_core\lib\src\models\project_patch.dart:102:    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages\lib_core\lib\src\models\project_patch.freezed.dart:329:  /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages\lib_core\lib\src\models\project_patch.freezed.dart:434:  /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages\lib_core\lib\src\models\project_patch.freezed.dart:478:  /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages\lib_core\lib\src\observability\analytics_events.dart:14:  static const String authPhoneOtpRequested = 'auth_phone_otp_requested';
packages\lib_core\lib\src\observability\analytics_events.dart:15:  static const String authPhoneVerified = 'auth_phone_verified';
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:46:  /// The authenticated user (anonymous or phone-verified).
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:128:            keyboardType: TextInputType.phone),
apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:109:      final phone = (p.customerPhone ?? '').toLowerCase();
apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:112:          phone.contains(query) ||
apps\customer_app\lib\features\project\commit_controller.dart:31:  /// Customer is entering their phone number for OTP.
apps\customer_app\lib\features\project\commit_controller.dart:52:    this.phoneE164,
apps\customer_app\lib\features\project\commit_controller.dart:64:  final String? phoneE164;
apps\customer_app\lib\features\project\commit_controller.dart:75:    String? phoneE164,
apps\customer_app\lib\features\project\commit_controller.dart:82:      phoneE164: phoneE164 ?? this.phoneE164,
apps\customer_app\lib\features\project\commit_controller.dart:138:      // Already phone-verified or OTP disabled — skip to commit.
apps\customer_app\lib\features\project\commit_controller.dart:140:        customerPhone: user.phoneNumber,
apps\customer_app\lib\features\project\commit_controller.dart:146:  /// Customer entered their phone number. Send the OTP.
apps\customer_app\lib\features\project\commit_controller.dart:147:  Future<void> sendOtp(String phoneE164) async {
apps\customer_app\lib\features\project\commit_controller.dart:153:      final result = await authProvider.requestPhoneVerification(phoneE164);
apps\customer_app\lib\features\project\commit_controller.dart:158:        phoneE164: phoneE164,
apps\customer_app\lib\features\project\commit_controller.dart:165:        phoneE164: phoneE164,
apps\customer_app\lib\features\project\commit_controller.dart:176:        current.phoneE164 == null) {
apps\customer_app\lib\features\project\commit_controller.dart:195:      final result = await coordinator.upgradeAnonymousToPhone(
apps\customer_app\lib\features\project\commit_controller.dart:198:        phoneE164: current.phoneE164!,
apps\customer_app\lib\features\project\commit_controller.dart:209:        customerPhone: current.phoneE164,
apps\customer_app\lib\features\project\commit_controller.dart:218:        phoneE164: current.phoneE164,
apps\customer_app\lib\features\project\commit_controller.dart:232:      phoneE164: current?.phoneE164 ?? customerPhone,
apps\customer_app\lib\features\project\commit_controller.dart:264:        phoneE164: customerPhone,
apps\customer_app\lib\features\project\commit_controller.dart:272:        phoneE164: customerPhone,
apps\customer_app\lib\features\project\commit_controller.dart:279:        phoneE164: customerPhone,
apps\customer_app\lib\features\project\commit_screen.dart:41:  final _phoneController = TextEditingController();
apps\customer_app\lib\features\project\commit_screen.dart:43:  final _phoneFormKey = GlobalKey<FormState>();
apps\customer_app\lib\features\project\commit_screen.dart:48:    _phoneController.dispose();
apps\customer_app\lib\features\project\commit_screen.dart:256:            key: _phoneFormKey,
apps\customer_app\lib\features\project\commit_screen.dart:258:              controller: _phoneController,
apps\customer_app\lib\features\project\commit_screen.dart:259:              keyboardType: TextInputType.phone,
apps\customer_app\lib\features\project\commit_screen.dart:276:                labelText: widget.strings.phoneInputLabel,
apps\customer_app\lib\features\project\commit_screen.dart:311:                        if (!(_phoneFormKey.currentState?.validate() ?? false))
apps\customer_app\lib\features\project\commit_screen.dart:313:                        var raw = _phoneController.text.trim();
apps\customer_app\lib\features\project\commit_screen.dart:323:                        final phoneE164 = '+91$raw';
apps\customer_app\lib\features\project\commit_screen.dart:324:                        controller.sendOtp(phoneE164);
apps\customer_app\lib\features\project\commit_screen.dart:449:              onPressed: isCoolingDown || flowState?.phoneE164 == null
apps\customer_app\lib\features\project\commit_screen.dart:451:                  : () => controller.sendOtp(flowState!.phoneE164!),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages'"\\lib_core\\lib\\src\\adapters\\auth_provider_firebase.dart | ForEach-Object { "'$i++; if($i -ge 120 -and $i -le 260){ '"'{0,4}: {1}' -f "'$i, $_ } } ; $i=0; Get-Content packages'"\\lib_core\\lib\\src\\services\\phone_upgrade_coordinator.dart | ForEach-Object { "'$i++; if($i -ge 180 -and $i -le 305){ '"'{0,4}: {1}' -f "'$i, $_ } } ; $i=0; Get-Content apps'"\\customer_app\\lib\\features\\project\\commit_controller.dart | ForEach-Object { "'$i++; if($i -ge 120 -and $i -le 290){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:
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
 180:   final AuthProvider _authProvider;
 181:   final CustomerRepo _customerRepo;
 182:   final StateMigrationCaller _migrationCaller;
 183:   static final Logger _log = Logger('PhoneUpgradeCoordinator');
 184: 
 185:   /// Upgrade the currently-signed-in anonymous user to phone-verified.
 186:   ///
 187:   /// Steps:
 188:   ///   1. Confirm the phone OTP via AuthProvider. If the current session
 189:   ///      is anonymous, AuthProviderFirebase calls `linkWithCredential`
 190:   ///      internally so the UID is preserved (SAD Â§4 Flow 1).
 191:   ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
 192:   ///      to the Customer Firestore doc per PRD I6.2 AC #3.
 193:   ///   3. On [AuthCollisionException]: run the merger logic per SAD Â§4
 194:   ///      Flow 4. AuthProviderFirebase has already resolved the collision
 195:   ///      by signing into the existing phone-verified UID via the
 196:   ///      Firebase SDK's e.credential pattern â€” the coordinator just
 197:   ///      needs to migrate state and mark cleanup.
 198:   ///
 199:   /// Returns a [PhoneUpgradeResult] with the final user and the path taken.
 200:   ///
 201:   /// Throws [AuthException] for unrecoverable errors (invalid code, expired
 202:   /// code, network). The caller (Sprint 5 commit screen) must surface those
 203:   /// to the UI.
 204:   ///
 205:   /// **Consistency caveat (Sprint 2.1 code review finding C3):** if
 206:   /// `markPhoneVerified` fails after `confirmPhoneVerification` succeeds,
 207:   /// the user is phone-verified in Firebase Auth but the Customer Firestore
 208:   /// doc is stale. Sprint 2 accepts this gap â€” Firebase Auth IS the source
 209:   /// of truth for the auth tier, and the Customer doc is a denormalized
 210:   /// mirror. Ops-side repair logic in v1.5 (S4.x) can detect drift and
 211:   /// backfill. For now the Sprint 5 commit screen will see the AuthException
 212:   /// and surface "phone verified but profile not saved â€” please retry" to
 213:   /// the user.
 214:   /// TODO(v1.5): add compensating retry via Riverpod persistence queue.
 215:   Future<PhoneUpgradeResult> upgradeAnonymousToPhone({
 216:     required String verificationId,
 217:     required String otpCode,
 218:     required String phoneE164,
 219:   }) async {
 220:     final sourceUser = _authProvider.currentUser;
 221:     if (sourceUser == null) {
 222:       throw const AuthException(
 223:         AuthErrorCode.unknown,
 224:         'upgradeAnonymousToPhone called with no signed-in user',
 225:       );
 226:     }
 227:     if (!sourceUser.isAnonymous) {
 228:       _log.warning(
 229:         'upgradeAnonymousToPhone called on non-anonymous user uid=${sourceUser.uid} '
 230:         'â€” this indicates a UI flow bug. Proceeding anyway (link will fail or be no-op).',
 231:       );
 232:     }
 233: 
 234:     try {
 235:       // Happy path: linkWithCredential preserves the UID (SAD Â§4 Flow 1).
 236:       final linkedUser = await _authProvider.confirmPhoneVerification(
 237:         verificationId,
 238:         otpCode,
 239:       );
 240: 
 241:       // PRD I6.2 AC #3: write the upgrade stamp to the Customer doc.
 242:       await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);
 243: 
 244:       _log.info(
 245:         'phone upgrade happy path: uid=${linkedUser.uid} phone=$phoneE164',
 246:       );
 247:       return PhoneUpgradeResult(
 248:         user: linkedUser,
 249:         path: PhoneUpgradePath.happyPath,
 250:       );
 251:     } on AuthCollisionException catch (collision) {
 252:       // SAD Â§4 Flow 4 â€” collision merger. AuthProviderFirebase has
 253:       // already recovered by signing into the destination UID via
 254:       // e.credential + signInWithCredential. The exception carries the
 255:       // resolved destination user + the original anonymous source UID.
 256:       _log.info(
 257:         'collision detected: source=${collision.sourceAnonymousUid} '
 258:         'dest=${collision.destinationUser.uid} â€” running merger',
 259:       );
 260: 
 261:       final sourceUid = collision.sourceAnonymousUid;
 262:       final destUser = collision.destinationUser;
 263: 
 264:       // Step 1: migrate Decision Circle membership + Project drafts +
 265:       // chat thread participation via the joinDecisionCircle Cloud
 266:       // Function. For Sprint 2 this is a NoopStateMigrationCaller that
 267:       // logs intent only; real migration lands in Sprint 5â€“6.
 268:       //
 269:       // If migration fails, we do NOT mark the source for cleanup â€”
 270:       // leaving the source doc intact means a human operator can
 271:       // inspect and repair. We also do NOT mark the dest phone-verified
 272:       // because the migration is the precondition for the dest being
 273:       // a valid target.
 274:       await _migrationCaller.migrateState(
 275:         sourceUid: sourceUid,
 276:         destUid: destUser.uid,
 277:       );
 278: 
 279:       // Step 2: write phone stamp to the destination customer doc. Per
 280:       // review finding C4, this MUST succeed before we mark the source
 281:       // for cleanup â€” otherwise a failed dest-write would orphan the
 282:       // source with no cleanup recovery path.
 283:       await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);
 284: 
 285:       // Step 3: mark the orphaned anonymous customer doc for cleanup.
 286:       // Only reached if BOTH steps 1 and 2 succeeded â€” any earlier
 287:       // failure surfaces to the caller before we touch the source doc.
 288:       await _customerRepo.markForCleanup(sourceUid);
 289: 
 290:       _log.info(
 291:         'phone upgrade collision merger complete: sourceUid=$sourceUid '
 292:         'destUid=${destUser.uid} phone=$phoneE164',
 293:       );
 294: 
 295:       return PhoneUpgradeResult(
 296:         user: destUser,
 297:         path: PhoneUpgradePath.collisionMerger,
 298:         orphanedAnonymousUid: sourceUid,
 299:       );
 300:     }
 301:   }
 302: }
 303: 
 304: /// Analytics event name for the upgrade path taken â€” wired by the caller
 305: /// (Sprint 5 commit screen) via `Observability.analytics.logEvent`.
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
 271:         errorMessage: e.message,
 272:         phoneE164: customerPhone,
 273:       ));
 274:     } on Exception catch (e) {
 275:       _log.warning('commit failed (network/unknown): $e');
 276:       state = AsyncData(CommitFlowState(
 277:         stage: CommitFlowStage.error,
 278:         errorMessage: 'unknown',
 279:         phoneE164: customerPhone,
 280:       ));
 281:     }
 282:   }
 283: 
 284:   /// Reset to idle so the customer can retry.
 285:   void retry() {
 286:     state = const AsyncData(CommitFlowState(stage: CommitFlowStage.idle));
 287:   }
 288: 
 289:   /// Start a 60-second cooldown preventing OTP re-sends.
 290:   void _startCooldown() {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages'"\\lib_core\\lib\\src\\adapters\\auth_provider_upi_only.dart | ForEach-Object { "'$i++; if($i -le 120){ '"'{0,4}: {1}' -f "'$i, $_ } }; $i=0; Get-Content packages'"\\lib_core\\lib\\src\\adapters\\auth_provider_email_magic_link.dart | ForEach-Object { "'$i++; if($i -le 100){ '"'{0,4}: {1}' -f "'$i, $_ } }; rg -n "otpAtCommit|OTP|authProviderInstanceProvider|AuthProviderFactory|upi_only|emailMagic|phone" packages/lib_core/lib apps/customer_app/lib -g "*.dart"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 406ms:
   1: // =============================================================================
   2: // AuthProviderUpiOnly â€” R12 fallback stub.
   3: //
   4: // If customers culturally reject OTP at commit (R12 â€” funnel drop-off > 30%),
   5: // flip `auth_provider_strategy` to `upi_only`. The commit screen no longer
   6: // asks for a phone number; payment proceeds directly via UPI intent, which
   7: // captures the VPA on return. The VPA becomes the de-facto identity.
   8: //
   9: // PRD I6.1 AC #3 â€” this is one of the three required stubs.
  10: //
  11: // Status: SCAFFOLDING.
  12: // =============================================================================
  13: 
  14: import 'auth_provider.dart';
  15: import 'auth_provider_firebase.dart';
  16: 
  17: /// UPI-only verification fallback for R12. Phone verification becomes a no-op.
  18: class AuthProviderUpiOnly implements AuthProvider {
  19:   AuthProviderUpiOnly({
  20:     required AuthProviderFirebase firebaseDelegate,
  21:   }) : _firebase = firebaseDelegate;
  22: 
  23:   final AuthProviderFirebase _firebase;
  24: 
  25:   @override
  26:   Stream<AppUser?> get authStateChanges => _firebase.authStateChanges;
  27: 
  28:   @override
  29:   AppUser? get currentUser => _firebase.currentUser;
  30: 
  31:   @override
  32:   Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
  33: 
  34:   /// Phone verification is a structural no-op in this strategy. UI must skip
  35:   /// the OTP screen and proceed directly to UPI payment.
  36:   @override
  37:   Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
  38:     throw UnimplementedError(
  39:       'AuthProviderUpiOnly does not collect phone numbers at commit. '
  40:       'UI must skip the OTP screen and proceed to UPI intent. The VPA '
  41:       'returned by the payment is captured by the ops app (S4.2) and '
  42:       'becomes the de-facto identity.',
  43:     );
  44:   }
  45: 
  46:   @override
  47:   Future<AppUser> confirmPhoneVerification(
  48:     String verificationId,
  49:     String code,
  50:   ) {
  51:     throw UnimplementedError(
  52:       'AuthProviderUpiOnly.confirmPhoneVerification â€” see '
  53:       'requestPhoneVerification comment.',
  54:     );
  55:   }
  56: 
  57:   @override
  58:   Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
  59: 
  60:   @override
  61:   Future<void> signOut() => _firebase.signOut();
  62: 
  63:   @override
  64:   Future<Map<String, dynamic>> getTokenClaims({bool forceRefresh = false}) =>
  65:       _firebase.getTokenClaims(forceRefresh: forceRefresh);
  66: }
   1: // =============================================================================
   2: // AuthProviderEmailMagicLink â€” last-resort R8 fallback stub.
   3: //
   4: // If Firebase Auth itself becomes unavailable in India (regulatory or service
   5: // change), this stub kicks in. Email is structurally weaker for this market
   6: // but exists as the most disruptive of the three swap paths.
   7: //
   8: // PRD I6.1 AC #3 â€” this is one of the three required stubs.
   9: //
  10: // Status: SCAFFOLDING.
  11: // =============================================================================
  12: 
  13: import 'auth_provider.dart';
  14: import 'auth_provider_firebase.dart';
  15: 
  16: /// Email magic-link fallback. Held in reserve.
  17: class AuthProviderEmailMagicLink implements AuthProvider {
  18:   AuthProviderEmailMagicLink({
  19:     required AuthProviderFirebase firebaseDelegate,
  20:   }) : _firebase = firebaseDelegate;
  21: 
  22:   final AuthProviderFirebase _firebase;
  23: 
  24:   @override
  25:   Stream<AppUser?> get authStateChanges => _firebase.authStateChanges;
  26: 
  27:   @override
  28:   AppUser? get currentUser => _firebase.currentUser;
  29: 
  30:   @override
  31:   Future<AppUser> signInAnonymous() => _firebase.signInAnonymous();
  32: 
  33:   /// Email path uses [requestEmailMagicLink] not [requestPhoneVerification].
  34:   /// The phone path becomes a no-op â€” UI must skip the phone step entirely
  35:   /// when this strategy is active.
  36:   @override
  37:   Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
  38:     throw UnimplementedError(
  39:       'AuthProviderEmailMagicLink does not support phone verification. '
  40:       'UI must call requestEmailMagicLink(email) instead when this strategy '
  41:       'is active. The customer journey switches to the email-link flow.',
  42:     );
  43:   }
  44: 
  45:   @override
  46:   Future<AppUser> confirmPhoneVerification(
  47:     String verificationId,
  48:     String code,
  49:   ) {
  50:     throw UnimplementedError(
  51:       'AuthProviderEmailMagicLink.confirmPhoneVerification â€” see '
  52:       'requestPhoneVerification comment. UI must use the email path.',
  53:     );
  54:   }
  55: 
  56:   /// Parallel path exposed only on this implementation â€” UI checks for it
  57:   /// via `runtimeType` when `auth_provider_strategy == 'email'`.
  58:   Future<void> requestEmailMagicLink(String email) {
  59:     // TODO(R8-last-resort): use FirebaseAuth.sendSignInLinkToEmail
  60:     throw UnimplementedError('requestEmailMagicLink â€” stub');
  61:   }
  62: 
  63:   @override
  64:   Future<AppUser> signInWithGoogle() => _firebase.signInWithGoogle();
  65: 
  66:   @override
  67:   Future<void> signOut() => _firebase.signOut();
  68: 
  69:   @override
  70:   Future<Map<String, dynamic>> getTokenClaims({bool forceRefresh = false}) =>
  71:       _firebase.getTokenClaims(forceRefresh: forceRefresh);
  72: }
apps/customer_app/lib\main.dart:9://   5. AuthProvider resolved from Remote Config flag  (AuthProviderFactory)
apps/customer_app/lib\main.dart:62:      final authProvider = AuthProviderFactory.build(
apps/customer_app/lib\main.dart:92:            authProviderInstanceProvider.overrideWithValue(authProvider),
apps/customer_app/lib\main.dart:129:/// `ref.watch(authProviderInstanceProvider)`.
apps/customer_app/lib\main.dart:130:final authProviderInstanceProvider = Provider<AuthProvider>((ref) {
apps/customer_app/lib\main.dart:132:    'authProviderInstanceProvider must be overridden in main.dart',
packages/lib_core/lib\lib_core.dart:24:export 'src/adapters/auth_provider_upi_only.dart';
packages/lib_core/lib\lib_core.dart:110:export 'src/services/phone_upgrade_coordinator.dart';
apps/customer_app/lib\routes\router.dart:4:// B1.1 AC #7: "No OTP screen, no 'create account' screen, no 'welcome aboard'
apps/customer_app/lib\features\onboarding\onboarding_controller.dart:46:  /// The authenticated user (anonymous or phone-verified).
apps/customer_app/lib\features\onboarding\onboarding_controller.dart:67:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\udhaar\customer_udhaar_screen.dart:16:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app/lib\features\udhaar\customer_udhaar_screen.dart:33:  final uid = ref.read(authProviderInstanceProvider).currentUser?.uid;
apps/customer_app/lib\features\chat\customer_chat_screen.dart:53:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\orders\order_list_screen.dart:17:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app/lib\features\orders\order_list_screen.dart:33:  final currentUid = ref.read(authProviderInstanceProvider).currentUser?.uid;
apps/customer_app/lib\features\chat\chat_controller.dart:95:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\chat\chat_controller.dart:175:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\chat\chat_controller.dart:276:      final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\orders\order_detail_screen.dart:19:import '../../main.dart' show authProviderInstanceProvider;
apps/customer_app/lib\features\orders\order_detail_screen.dart:37:  final currentUid = ref.read(authProviderInstanceProvider).currentUser?.uid;
apps/customer_app/lib\features\project\draft_controller.dart:71:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\project\draft_controller.dart:262:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\project\commit_screen.dart:6://   AC #2: OTP ceremony with bhaiya framing (otpPromptBhaiyaNeedsIt)
apps/customer_app/lib\features\project\commit_screen.dart:25:/// Shows order summary → OTP flow (if needed) → confirmation.
apps/customer_app/lib\features\project\commit_screen.dart:41:  final _phoneController = TextEditingController();
apps/customer_app/lib\features\project\commit_screen.dart:43:  final _phoneFormKey = GlobalKey<FormState>();
apps/customer_app/lib\features\project\commit_screen.dart:48:    _phoneController.dispose();
apps/customer_app/lib\features\project\commit_screen.dart:256:            key: _phoneFormKey,
apps/customer_app/lib\features\project\commit_screen.dart:258:              controller: _phoneController,
apps/customer_app/lib\features\project\commit_screen.dart:259:              keyboardType: TextInputType.phone,
apps/customer_app/lib\features\project\commit_screen.dart:276:                labelText: widget.strings.phoneInputLabel,
apps/customer_app/lib\features\project\commit_screen.dart:296:          // Send OTP button (with cooldown guard)
apps/customer_app/lib\features\project\commit_screen.dart:311:                        if (!(_phoneFormKey.currentState?.validate() ?? false))
apps/customer_app/lib\features\project\commit_screen.dart:313:                        var raw = _phoneController.text.trim();
apps/customer_app/lib\features\project\commit_screen.dart:323:                        final phoneE164 = '+91$raw';
apps/customer_app/lib\features\project\commit_screen.dart:324:                        controller.sendOtp(phoneE164);
apps/customer_app/lib\features\project\commit_screen.dart:355:  // Stage: awaitingOtp — OTP code entry
apps/customer_app/lib\features\project\commit_screen.dart:376:          // OTP code field
apps/customer_app/lib\features\project\commit_screen.dart:437:          // Resend OTP with cooldown
apps/customer_app/lib\features\project\commit_screen.dart:449:              onPressed: isCoolingDown || flowState?.phoneE164 == null
apps/customer_app/lib\features\project\commit_screen.dart:451:                  : () => controller.sendOtp(flowState!.phoneE164!),
apps/customer_app/lib\features\project\commit_controller.dart:9://   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
apps/customer_app/lib\features\project\commit_controller.dart:31:  /// Customer is entering their phone number for OTP.
apps/customer_app/lib\features\project\commit_controller.dart:34:  /// OTP sent — waiting for the customer to enter the code.
apps/customer_app/lib\features\project\commit_controller.dart:37:  /// Phone verified (or OTP skipped), now writing the commit transaction.
apps/customer_app/lib\features\project\commit_controller.dart:52:    this.phoneE164,
apps/customer_app/lib\features\project\commit_controller.dart:64:  final String? phoneE164;
apps/customer_app/lib\features\project\commit_controller.dart:75:    String? phoneE164,
apps/customer_app/lib\features\project\commit_controller.dart:82:      phoneE164: phoneE164 ?? this.phoneE164,
apps/customer_app/lib\features\project\commit_controller.dart:101:  /// Remaining seconds before OTP can be re-sent. Zero means ready.
apps/customer_app/lib\features\project\commit_controller.dart:114:  /// Start the commit flow. If the customer is anonymous and OTP is enabled,
apps/customer_app/lib\features\project\commit_controller.dart:117:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\project\commit_controller.dart:128:    // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
apps/customer_app/lib\features\project\commit_controller.dart:129:    // For Walking Skeleton, otpAtCommitEnabled defaults to true via
apps/customer_app/lib\features\project\commit_controller.dart:138:      // Already phone-verified or OTP disabled — skip to commit.
apps/customer_app/lib\features\project\commit_controller.dart:140:        customerPhone: user.phoneNumber,
apps/customer_app/lib\features\project\commit_controller.dart:146:  /// Customer entered their phone number. Send the OTP.
apps/customer_app/lib\features\project\commit_controller.dart:147:  Future<void> sendOtp(String phoneE164) async {
apps/customer_app/lib\features\project\commit_controller.dart:150:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\project\commit_controller.dart:153:      final result = await authProvider.requestPhoneVerification(phoneE164);
apps/customer_app/lib\features\project\commit_controller.dart:158:        phoneE164: phoneE164,
apps/customer_app/lib\features\project\commit_controller.dart:161:      _log.warning('OTP send failed: $e');
apps/customer_app/lib\features\project\commit_controller.dart:165:        phoneE164: phoneE164,
apps/customer_app/lib\features\project\commit_controller.dart:170:  /// Customer entered the OTP code. Verify via PhoneUpgradeCoordinator,
apps/customer_app/lib\features\project\commit_controller.dart:176:        current.phoneE164 == null) {
apps/customer_app/lib\features\project\commit_controller.dart:182:    final authProvider = ref.read(authProviderInstanceProvider);
apps/customer_app/lib\features\project\commit_controller.dart:198:        phoneE164: current.phoneE164!,
apps/customer_app/lib\features\project\commit_controller.dart:209:        customerPhone: current.phoneE164,
apps/customer_app/lib\features\project\commit_controller.dart:213:      _log.warning('OTP verify failed: $e');
apps/customer_app/lib\features\project\commit_controller.dart:218:        phoneE164: current.phoneE164,
apps/customer_app/lib\features\project\commit_controller.dart:232:      phoneE164: current?.phoneE164 ?? customerPhone,
apps/customer_app/lib\features\project\commit_controller.dart:264:        phoneE164: customerPhone,
apps/customer_app/lib\features\project\commit_controller.dart:272:        phoneE164: customerPhone,
apps/customer_app/lib\features\project\commit_controller.dart:279:        phoneE164: customerPhone,
apps/customer_app/lib\features\project\commit_controller.dart:289:  /// Start a 60-second cooldown preventing OTP re-sends.
packages/lib_core/lib\src\feature_flags\feature_flag_service.dart:36:  bool get otpAtCommitEnabled =>
packages/lib_core/lib\src\feature_flags\feature_flag_service.dart:37:      _remoteConfig.getBool(FeatureFlags.otpAtCommitEnabled);
packages/lib_core/lib\src\feature_flags\feature_flag_service.dart:68:    this.otpAtCommitEnabled = true,
packages/lib_core/lib\src\feature_flags\feature_flag_service.dart:90:  bool otpAtCommitEnabled;
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.g.dart:22:      otpAtCommitEnabled: json['otpAtCommitEnabled'] as bool? ?? true,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.g.dart:38:      'otpAtCommitEnabled': instance.otpAtCommitEnabled,
packages/lib_core/lib\src\feature_flags\feature_flags.dart:33:  /// OTP at commit moment — feature-flagged per R12.
packages/lib_core/lib\src\feature_flags\feature_flags.dart:35:  static const String otpAtCommitEnabled = 'otp_at_commit_enabled';
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:51:  /// OTP at commit is one of the R12 kill-switches — real-time because
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:54:  bool get otpAtCommitEnabled =>
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:86:      bool otpAtCommitEnabled,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:112:    Object? otpAtCommitEnabled = null,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:141:      otpAtCommitEnabled: null == otpAtCommitEnabled
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:142:          ? _value.otpAtCommitEnabled
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:143:          : otpAtCommitEnabled // ignore: cast_nullable_to_non_nullable
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:172:      bool otpAtCommitEnabled,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:196:    Object? otpAtCommitEnabled = null,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:225:      otpAtCommitEnabled: null == otpAtCommitEnabled
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:226:          ? _value.otpAtCommitEnabled
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:227:          : otpAtCommitEnabled // ignore: cast_nullable_to_non_nullable
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:251:      this.otpAtCommitEnabled = true,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:299:  /// OTP at commit is one of the R12 kill-switches — real-time because
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:304:  final bool otpAtCommitEnabled;
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:317:    return 'RuntimeFeatureFlags(killSwitchActive: $killSwitchActive, cloudinaryUploadsBlocked: $cloudinaryUploadsBlocked, firestoreWritesBlocked: $firestoreWritesBlocked, authProviderStrategy: $authProviderStrategy, commsChannelStrategy: $commsChannelStrategy, mediaStoreStrategy: $mediaStoreStrategy, otpAtCommitEnabled: $otpAtCommitEnabled, updatedAt: $updatedAt, updatedByUid: $updatedByUid)';
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:338:            (identical(other.otpAtCommitEnabled, otpAtCommitEnabled) ||
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:339:                other.otpAtCommitEnabled == otpAtCommitEnabled) &&
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:356:      otpAtCommitEnabled,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:385:      final bool otpAtCommitEnabled,
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:427:  /// OTP at commit is one of the R12 kill-switches — real-time because
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.freezed.dart:431:  bool get otpAtCommitEnabled; // ---- Metadata ----
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.dart:70:    /// OTP at commit is one of the R12 kill-switches — real-time because
packages/lib_core/lib\src\feature_flags\runtime_feature_flags.dart:73:    @Default(true) bool otpAtCommitEnabled,
packages/lib_core/lib\src\feature_flags\remote_config_loader.dart:38:    FeatureFlags.otpAtCommitEnabled: true,
packages/lib_core/lib\src\feature_flags\remote_config_loader.dart:53:  /// `AuthProviderFactory.build(...)`.
packages/lib_core/lib\src\feature_flags\kill_switch_listener.dart:149:  /// Current auth provider strategy. Consumed by AuthProviderFactory on
packages/lib_core/lib\src\feature_flags\kill_switch_listener.dart:161:  /// Current OTP-at-commit flag. R12 kill-switch.
packages/lib_core/lib\src\feature_flags\kill_switch_listener.dart:162:  bool get isOtpAtCommitEnabled => _current.otpAtCommitEnabled;
packages/lib_core/lib\src\models\customer.dart:18:    String? phoneNumber,
packages/lib_core/lib\src\models\customer.dart:20:    DateTime? phoneVerifiedAt,
packages/lib_core/lib\src\models\customer.g.dart:14:      phoneNumber: json['phoneNumber'] as String?,
packages/lib_core/lib\src\models\customer.g.dart:16:      phoneVerifiedAt: json['phoneVerifiedAt'] == null
packages/lib_core/lib\src\models\customer.g.dart:18:          : DateTime.parse(json['phoneVerifiedAt'] as String),
packages/lib_core/lib\src\models\customer.g.dart:32:      'phoneNumber': instance.phoneNumber,
packages/lib_core/lib\src\models\customer.g.dart:34:      'phoneVerifiedAt': instance.phoneVerifiedAt?.toIso8601String(),
packages/lib_core/lib\src\models\decision_circle.dart:9:// which family member is currently looking at the phone and maintains a
packages/lib_core/lib\src\models\customer.freezed.dart:26:  String? get phoneNumber => throw _privateConstructorUsedError;
packages/lib_core/lib\src\models\customer.freezed.dart:28:  DateTime? get phoneVerifiedAt => throw _privateConstructorUsedError;
packages/lib_core/lib\src\models\customer.freezed.dart:56:      String? phoneNumber,
packages/lib_core/lib\src\models\customer.freezed.dart:58:      DateTime? phoneVerifiedAt,
packages/lib_core/lib\src\models\customer.freezed.dart:82:    Object? phoneNumber = freezed,
packages/lib_core/lib\src\models\customer.freezed.dart:84:    Object? phoneVerifiedAt = freezed,
packages/lib_core/lib\src\models\customer.freezed.dart:102:      phoneNumber: freezed == phoneNumber
packages/lib_core/lib\src\models\customer.freezed.dart:103:          ? _value.phoneNumber
packages/lib_core/lib\src\models\customer.freezed.dart:104:          : phoneNumber // ignore: cast_nullable_to_non_nullable
packages/lib_core/lib\src\models\customer.freezed.dart:110:      phoneVerifiedAt: freezed == phoneVerifiedAt
packages/lib_core/lib\src\models\customer.freezed.dart:111:          ? _value.phoneVerifiedAt
packages/lib_core/lib\src\models\customer.freezed.dart:112:          : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
packages/lib_core/lib\src\models\customer.freezed.dart:142:      String? phoneNumber,
packages/lib_core/lib\src\models\customer.freezed.dart:144:      DateTime? phoneVerifiedAt,
packages/lib_core/lib\src\models\customer.freezed.dart:166:    Object? phoneNumber = freezed,
packages/lib_core/lib\src\models\customer.freezed.dart:168:    Object? phoneVerifiedAt = freezed,
packages/lib_core/lib\src\models\customer.freezed.dart:186:      phoneNumber: freezed == phoneNumber
packages/lib_core/lib\src\models\customer.freezed.dart:187:          ? _value.phoneNumber
packages/lib_core/lib\src\models\customer.freezed.dart:188:          : phoneNumber // ignore: cast_nullable_to_non_nullable
packages/lib_core/lib\src\models\customer.freezed.dart:194:      phoneVerifiedAt: freezed == phoneVerifiedAt
packages/lib_core/lib\src\models\customer.freezed.dart:195:          ? _value.phoneVerifiedAt
packages/lib_core/lib\src\models\customer.freezed.dart:196:          : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
packages/lib_core/lib\src\models\customer.freezed.dart:221:      this.phoneNumber,
packages/lib_core/lib\src\models\customer.freezed.dart:223:      this.phoneVerifiedAt,
packages/lib_core/lib\src\models\customer.freezed.dart:240:  final String? phoneNumber;
packages/lib_core/lib\src\models\customer.freezed.dart:245:  final DateTime? phoneVerifiedAt;
packages/lib_core/lib\src\models\customer.freezed.dart:271:    return 'Customer(shopId: $shopId, customerId: $customerId, displayName: $displayName, phoneNumber: $phoneNumber, isPhoneVerified: $isPhoneVerified, phoneVerifiedAt: $phoneVerifiedAt, upiVpa: $upiVpa, previousProjectIds: $previousProjectIds, createdAt: $createdAt)';
packages/lib_core/lib\src\models\customer.freezed.dart:284:            (identical(other.phoneNumber, phoneNumber) ||
packages/lib_core/lib\src\models\customer.freezed.dart:285:                other.phoneNumber == phoneNumber) &&
packages/lib_core/lib\src\models\customer.freezed.dart:288:            (identical(other.phoneVerifiedAt, phoneVerifiedAt) ||
packages/lib_core/lib\src\models\customer.freezed.dart:289:                other.phoneVerifiedAt == phoneVerifiedAt) &&
packages/lib_core/lib\src\models\customer.freezed.dart:304:      phoneNumber,
packages/lib_core/lib\src\models\customer.freezed.dart:306:      phoneVerifiedAt,
packages/lib_core/lib\src\models\customer.freezed.dart:332:      final String? phoneNumber,
packages/lib_core/lib\src\models\customer.freezed.dart:334:      final DateTime? phoneVerifiedAt,
packages/lib_core/lib\src\models\customer.freezed.dart:350:  String? get phoneNumber;
packages/lib_core/lib\src\models\customer.freezed.dart:354:  DateTime? get phoneVerifiedAt;
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:2:// PhoneUpgradeCoordinator — orchestrates the anonymous → phone upgrade flow.
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:15://   1. anonymous user tries linkWithCredential with phone credential
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:17://      phone-verified that number with a different UID)
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:44:/// from the abandoned anonymous UID to the existing phone-verified UID.
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:164:  /// credential-already-in-use collision. Existing phone-verified UID
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:185:  /// Upgrade the currently-signed-in anonymous user to phone-verified.
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:188:  ///   1. Confirm the phone OTP via AuthProvider. If the current session
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:191:  ///   2. On success (happy path): write `phoneVerifiedAt` + `phoneNumber`
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:195:  ///      by signing into the existing phone-verified UID via the
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:207:  /// the user is phone-verified in Firebase Auth but the Customer Firestore
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:212:  /// and surface "phone verified but profile not saved — please retry" to
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:218:    required String phoneE164,
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:242:      await _customerRepo.markPhoneVerified(linkedUser.uid, phoneE164);
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:245:        'phone upgrade happy path: uid=${linkedUser.uid} phone=$phoneE164',
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:271:      // inspect and repair. We also do NOT mark the dest phone-verified
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:279:      // Step 2: write phone stamp to the destination customer doc. Per
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:283:      await _customerRepo.markPhoneVerified(destUser.uid, phoneE164);
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:291:        'phone upgrade collision merger complete: sourceUid=$sourceUid '
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:292:        'destUid=${destUser.uid} phone=$phoneE164',
packages/lib_core/lib\src\services\phone_upgrade_coordinator.dart:308:/// `auth_phone_verified` which IS in the canonical set. The caller fires
packages/lib_core/lib\src\services\session_bootstrap.dart:114:      'tier=${user.tier} phoneVerified=${user.isPhoneVerified}',
packages/lib_core/lib\src\services\session_bootstrap.dart:127:            'is_phone_verified': user.isPhoneVerified ? 1 : 0,
packages/lib_core/lib\src\services\session_bootstrap.dart:134:    // this UID without exposing phone number (which would violate
packages/lib_core/lib\src\locale\strings_base.dart:261:  // §5 — Commit + OTP + payment (UX Spec §5.5 #11–14)
packages/lib_core/lib\src\locale\strings_base.dart:267:  /// OTP framing — reframes OTP as shopkeeper-need, not app-distrust.
packages/lib_core/lib\src\locale\strings_base.dart:271:  /// Phone number input field label (C3.4 OTP flow).
packages/lib_core/lib\src\locale\strings_base.dart:272:  String get phoneInputLabel;
packages/lib_core/lib\src\locale\strings_base.dart:274:  /// OTP code input field label.
packages/lib_core/lib\src\locale\strings_base.dart:277:  /// "Send OTP" button on phone input screen.
packages/lib_core/lib\src\locale\strings_base.dart:280:  /// "Verify" button on OTP code entry screen.
packages/lib_core/lib\src\locale\strings_base.dart:283:  /// Invalid OTP code error.
packages/lib_core/lib\src\locale\strings_base.dart:286:  /// OTP code expired error.
packages/lib_core/lib\src\locale\strings_base.dart:289:  /// OTP resend cooldown countdown text with remaining seconds.
packages/lib_core/lib\src\locale\strings_base.dart:844:  /// Microphone permission needed message.
packages/lib_core/lib\src\observability\analytics_events.dart:14:  static const String authPhoneOtpRequested = 'auth_phone_otp_requested';
packages/lib_core/lib\src\observability\analytics_events.dart:15:  static const String authPhoneVerified = 'auth_phone_verified';
packages/lib_core/lib\src\repositories\customer_repo.dart:4:// Sprint 2.1 scope: the minimum write surface needed by the phone-upgrade
packages/lib_core/lib\src\repositories\customer_repo.dart:12://   - markPhoneVerified(uid, phoneE164) — upgrade stamp per PRD I6.2 AC #3
packages/lib_core/lib\src\repositories\customer_repo.dart:103:  /// Mark a customer as phone-verified with E.164 phone number.
packages/lib_core/lib\src\repositories\customer_repo.dart:107:  /// Uses server timestamp for `phoneVerifiedAt` so the value is
packages/lib_core/lib\src\repositories\customer_repo.dart:109:  Future<void> markPhoneVerified(String uid, String phoneE164) async {
packages/lib_core/lib\src\repositories\customer_repo.dart:113:        'phoneNumber': phoneE164,
packages/lib_core/lib\src\repositories\customer_repo.dart:114:        'phoneVerifiedAt': FieldValue.serverTimestamp(),
packages/lib_core/lib\src\repositories\customer_repo.dart:119:    _log.info('markPhoneVerified uid=$uid phone=$phoneE164');
packages/lib_core/lib\src\repositories\customer_repo.dart:122:  /// Mark an anonymous customer document as orphaned after a phone-upgrade
packages/lib_core/lib\src\repositories\customer_repo.dart:128:  /// phone-verified UID, migrates state via a one-shot Cloud Function,
packages/lib_core/lib\src\locale\strings_hi.dart:217:  // ---- §5 Commit + OTP + payment ----
packages/lib_core/lib\src\locale\strings_hi.dart:227:  String get phoneInputLabel => 'अपना फ़ोन नंबर दीजिए';
packages/lib_core/lib\src\locale\strings_hi.dart:230:  String get otpCodeLabel => 'OTP कोड दीजिए';
packages/lib_core/lib\src\locale\strings_hi.dart:233:  String get otpSendButton => 'OTP भेजिए';
packages/lib_core/lib\src\locale\strings_hi.dart:239:  String get otpInvalidCode => 'OTP सही नहीं है — दुबारा कोशिश कीजिए';
packages/lib_core/lib\src\locale\strings_hi.dart:242:  String get otpCodeExpired => 'OTP की समय सीमा बीत गई — दुबारा भेजिए';
packages/lib_core/lib\src\adapters\auth_provider.dart:25:  /// Tier 1 — phone-verified. Required at the commit moment per C3.4.
packages/lib_core/lib\src\adapters\auth_provider.dart:26:  /// Maps to PRD `phoneVerified`.
packages/lib_core/lib\src\adapters\auth_provider.dart:27:  phoneVerified,
packages/lib_core/lib\src\adapters\auth_provider.dart:46:    this.phoneNumber,
packages/lib_core/lib\src\adapters\auth_provider.dart:49:    this.phoneVerifiedAt,
packages/lib_core/lib\src\adapters\auth_provider.dart:52:  /// Stable Firebase UID. Survives the anonymous → phone-verified upgrade
packages/lib_core/lib\src\adapters\auth_provider.dart:59:  /// E.164 phone number, present once tier == phoneVerified.
packages/lib_core/lib\src\adapters\auth_provider.dart:60:  final String? phoneNumber;
packages/lib_core/lib\src\adapters\auth_provider.dart:72:  /// True once a phone OTP has been confirmed.
packages/lib_core/lib\src\adapters\auth_provider.dart:76:  final DateTime? phoneVerifiedAt;
packages/lib_core/lib\src\adapters\auth_provider.dart:85:          phoneNumber == other.phoneNumber &&
packages/lib_core/lib\src\adapters\auth_provider.dart:94:        phoneNumber,
packages/lib_core/lib\src\adapters\auth_provider.dart:102:      'AppUser(uid: $uid, tier: $tier, phone: $phoneNumber, anon: $isAnonymous)';
packages/lib_core/lib\src\adapters\auth_provider.dart:105:/// Result of a phone verification request — opaque handle the caller must
packages/lib_core/lib\src\adapters\auth_provider.dart:130:  /// User cancelled the flow (closed the OTP dialog, dismissed Google picker).
packages/lib_core/lib\src\adapters\auth_provider.dart:148:  /// Account-already-in-use during anonymous → phone upgrade
packages/lib_core/lib\src\adapters\auth_provider.dart:152:  /// Provider is already linked to the current user — e.g., a phone-verified
packages/lib_core/lib\src\adapters\auth_provider.dart:182:/// phone-verified UID using the same already-validated credential.
packages/lib_core/lib\src\adapters\auth_provider.dart:185:/// phone-verified account. Callers (PhoneUpgradeCoordinator) should:
packages/lib_core/lib\src\adapters\auth_provider.dart:218:  /// The existing phone-verified AppUser the provider signed into as
packages/lib_core/lib\src\adapters\auth_provider.dart:249:  /// Currently authenticated user (anonymous, phone-verified, or Google).
packages/lib_core/lib\src\adapters\auth_provider.dart:260:  /// Tier 1, step 1 of 2: send the OTP code to the user's phone.
packages/lib_core/lib\src\adapters\auth_provider.dart:269:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164);
packages/lib_core/lib\src\adapters\auth_provider.dart:271:  /// Tier 1, step 2 of 2: confirm the OTP code and upgrade the current
packages/lib_core/lib\src\adapters\auth_provider.dart:272:  /// session to phone-verified.
packages/lib_core/lib\src\locale\strings_en.dart:211:  // ---- §5 Commit + OTP + payment ----
packages/lib_core/lib\src\locale\strings_en.dart:218:      'Sunil-bhaiya will contact you for delivery — we need your phone number';
packages/lib_core/lib\src\locale\strings_en.dart:221:  String get phoneInputLabel => 'Enter your phone number';
packages/lib_core/lib\src\locale\strings_en.dart:224:  String get otpCodeLabel => 'Enter OTP code';
packages/lib_core/lib\src\locale\strings_en.dart:227:  String get otpSendButton => 'Send OTP';
packages/lib_core/lib\src\locale\strings_en.dart:233:  String get otpInvalidCode => 'Invalid OTP — please try again';
packages/lib_core/lib\src\locale\strings_en.dart:236:  String get otpCodeExpired => 'OTP expired — please resend';
packages/lib_core/lib\src\locale\strings_en.dart:770:      'Microphone permission needed — please allow in settings';
packages/lib_core/lib\src\locale\strings_en.dart:996:  String get searchHintOrders => 'Search — name, phone, amount';
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:26:  /// fire-and-forget increment to `system/phone_auth_quota/shops/{shopId}` so
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:82:  // Tier 1 — Phone OTP (with anonymous → phone upgrade preserving UID)
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:87:    String phoneE164,
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:89:    if (!_isE164(phoneE164)) {
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:92:        'Phone number "$phoneE164" is not in E.164 format',
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:123:        phoneNumber: phoneE164,
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:197:        // existing phone-verified UID without consuming a new OTP.
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:203:            // shouldn't happen for phone auth but we handle it defensively.
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:242:    // ---- Plain phone sign-in (no anonymous session) ----
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:363:  /// Fire-and-forget increment of `system/phone_auth_quota/shops/{shopId}`
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:364:  /// field `smsCount_{YYYY-MM}`. Called after every successful OTP verification.
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:377:        .doc('phone_auth_quota')
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:403:  // expected customer has an Indian phone number.
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:408:  // the input AND the caller passes an explicit non-IN phone number in a
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:413:  /// Validate an E.164 phone number. Indian numbers (+91) are validated
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:418:  static bool _isE164(String phone) {
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:419:    if (phone.startsWith('+91')) {
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:420:      return _indiaMobilePattern.hasMatch(phone);
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:422:    return _e164FallbackPattern.hasMatch(phone);
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:433:      isPhoneVerified: user.phoneNumber != null && user.phoneNumber!.isNotEmpty,
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:434:      phoneNumber: user.phoneNumber,
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:437:      phoneVerifiedAt: user.metadata.lastSignInTime,
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:446:    if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:447:      return AuthTier.phoneVerified;
packages/lib_core/lib\src\adapters\auth_provider_firebase.dart:462:      case 'invalid-phone-number':
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:2:// AuthProviderFactory — Remote Config-driven runtime selection.
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:19:import 'auth_provider_upi_only.dart';
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:34:  /// UPI-only — R12 fallback if OTP cultural rejection > 30%.
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:35:  static const String upiOnly = 'upi_only';
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:41:class AuthProviderFactory {
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:42:  AuthProviderFactory._();
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:44:  static final Logger _log = Logger('AuthProviderFactory');
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:81:            reason: 'AuthProviderFactory misconfiguration',
packages/lib_core/lib\src\adapters\auth_provider_factory.dart:105:          reason: 'AuthProviderFactory unknown strategy fallback',
packages/lib_core/lib\src\adapters\auth_provider_email_magic_link.dart:34:  /// The phone path becomes a no-op — UI must skip the phone step entirely
packages/lib_core/lib\src\adapters\auth_provider_email_magic_link.dart:37:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages/lib_core/lib\src\adapters\auth_provider_email_magic_link.dart:39:      'AuthProviderEmailMagicLink does not support phone verification. '
packages/lib_core/lib\src\adapters\auth_provider_msg91.dart:6:// phone OTP flow against MSG91's HTTP API at ~₹0.20/SMS.
packages/lib_core/lib\src\adapters\auth_provider_msg91.dart:21:/// MSG91 SMS-OTP fallback. Wraps a Firebase delegate for non-SMS flows.
packages/lib_core/lib\src\adapters\auth_provider_msg91.dart:47:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages/lib_core/lib\src\adapters\auth_provider_msg91.dart:49:    //   - body: {mobile: phoneE164.substring(1), authkey: msg91AuthKey, ...}
packages/lib_core/lib\src\adapters\auth_provider_upi_only.dart:4:// If customers culturally reject OTP at commit (R12 — funnel drop-off > 30%),
packages/lib_core/lib\src\adapters\auth_provider_upi_only.dart:5:// flip `auth_provider_strategy` to `upi_only`. The commit screen no longer
packages/lib_core/lib\src\adapters\auth_provider_upi_only.dart:6:// asks for a phone number; payment proceeds directly via UPI intent, which
packages/lib_core/lib\src\adapters\auth_provider_upi_only.dart:35:  /// the OTP screen and proceed directly to UPI payment.
packages/lib_core/lib\src\adapters\auth_provider_upi_only.dart:37:  Future<PhoneVerificationResult> requestPhoneVerification(String phoneE164) {
packages/lib_core/lib\src\adapters\auth_provider_upi_only.dart:39:      'AuthProviderUpiOnly does not collect phone numbers at commit. '
packages/lib_core/lib\src\adapters\auth_provider_upi_only.dart:40:      'UI must skip the OTP screen and proceed to UPI intent. The VPA '
packages/lib_core/lib\src\adapters\comms_channel_factory.dart:4:// Mirrors MediaStoreFactory + AuthProviderFactory shapes. Strategy flag
packages/lib_core/lib\src\adapters\media_store_factory.dart:4:// Mirrors AuthProviderFactory's shape (same Remote Config pattern, same
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:115:    final phoneDigits = whatsappRaw.replaceAll(RegExp(r'[^0-9]'), '');
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:116:    if (phoneDigits.isEmpty) {
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:142:        Uri.parse('https://wa.me/$phoneDigits?text=$encodedMessage');
packages/lib_core/lib\src\adapters\comms_channel_whatsapp.dart:146:      'phone=$phoneDigits',
packages/lib_core/lib\src\models\message.dart:51:  /// The customer side of the conversation (anonymous or phone-verified).
packages/lib_core/lib\src\models\message.dart:52:  /// Maps to PRD `anonymous` + `phoneVerified` auth tiers.
packages/lib_core/lib\src\models\project.dart:97:    /// Operator-owned. Set when customer enters phone OTP at commit.
packages/lib_core/lib\src\models\project_patch.dart:102:    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages/lib_core/lib\src\models\project_patch.dart:105:    /// Display name captured during the OTP flow (null if unavailable).
packages/lib_core/lib\src\models\project.freezed.dart:53:  /// Operator-owned. Set when customer enters phone OTP at commit.
packages/lib_core/lib\src\models\project.freezed.dart:544:  /// Operator-owned. Set when customer enters phone OTP at commit.
packages/lib_core/lib\src\models\project.freezed.dart:773:  /// Operator-owned. Set when customer enters phone OTP at commit.
packages/lib_core/lib\src\models\project_patch.freezed.dart:329:  /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages/lib_core/lib\src\models\project_patch.freezed.dart:332:  /// Display name captured during the OTP flow (null if unavailable).
packages/lib_core/lib\src\models\project_patch.freezed.dart:434:  /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages/lib_core/lib\src\models\project_patch.freezed.dart:438:  /// Display name captured during the OTP flow (null if unavailable).
packages/lib_core/lib\src\models\project_patch.freezed.dart:478:  /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
packages/lib_core/lib\src\models\project_patch.freezed.dart:482:  /// Display name captured during the OTP flow (null if unavailable).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"DecisionCircle\\(|decision_circles|toJson\\(\\).*DecisionCircle|currentActivePersona\" packages apps -g \"*.dart\"" in C:\Alok\Business Projects\Almira-Project
 succeeded in 355ms:
packages\lib_core\lib\src\models\decision_circle.dart:3://   /shops/{shopId}/decision_circles/{projectId}.
packages\lib_core\lib\src\models\decision_circle.dart:36:  const factory DecisionCircle({
packages\lib_core\lib\src\models\decision_circle.dart:49:    String? currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:259:  String? get currentActivePersona => throw _privateConstructorUsedError;
packages\lib_core\lib\src\models\decision_circle.freezed.dart:283:      String? currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:306:    Object? currentActivePersona = freezed,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:326:      currentActivePersona: freezed == currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:327:          ? _value.currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:328:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\decision_circle.freezed.dart:351:      String? currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:372:    Object? currentActivePersona = freezed,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:392:      currentActivePersona: freezed == currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:393:          ? _value.currentActivePersona
packages\lib_core\lib\src\models\decision_circle.freezed.dart:394:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\decision_circle.freezed.dart:413:      this.currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:445:  final String? currentActivePersona;
packages\lib_core\lib\src\models\decision_circle.freezed.dart:451:    return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
packages\lib_core\lib\src\models\decision_circle.freezed.dart:466:            (identical(other.currentActivePersona, currentActivePersona) ||
packages\lib_core\lib\src\models\decision_circle.freezed.dart:467:                other.currentActivePersona == currentActivePersona) &&
packages\lib_core\lib\src\models\decision_circle.freezed.dart:480:      currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:501:  const factory _DecisionCircle(
packages\lib_core\lib\src\models\decision_circle.freezed.dart:506:      final String? currentActivePersona,
packages\lib_core\lib\src\models\decision_circle.freezed.dart:528:  String? get currentActivePersona;
packages\lib_core\lib\src\models\decision_circle.g.dart:39:      currentActivePersona: json['currentActivePersona'] as String?,
packages\lib_core\lib\src\models\decision_circle.g.dart:50:      'currentActivePersona': instance.currentActivePersona,
apps\customer_app\lib\features\pariwar\persona_toggle.dart:9:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:110:          'currentActivePersona': persona.name,
apps\customer_app\lib\features\project\draft_controller.dart:309:          .collection('decision_circles')
apps\customer_app\lib\features\pariwar\elder_tier_provider.dart:4:// AC #1: when currentActivePersona is elder, rebuild ThemeData with:

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content apps'"\\customer_app\\lib\\features\\chat\\chat_controller.dart | ForEach-Object { "'$i++; if($i -ge 60 -and $i -le 140){ '"'{0,4}: {1}' -f "'$i, $_ } }; $i=0; Get-Content apps'"\\customer_app\\lib\\features\\chat\\chat_controller.dart | ForEach-Object { "'$i++; if($i -ge 250 -and $i -le 320){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 416ms:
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
 261:     try {
 262:       final current = state.valueOrNull;
 263:       if (current == null) return;
 264: 
 265:       // Find the proposal message.
 266:       final proposalMsg = current.messages
 267:           .where((m) => m.messageId == messageId && m.isPriceProposal)
 268:           .firstOrNull;
 269:       if (proposalMsg == null) return;
 270: 
 271:       final proposedPrice = proposalMsg.proposedPrice!;
 272:       final targetLineItemId = proposalMsg.lineItemId!;
 273: 
 274:       final shopId = ref.read(shopIdProviderProvider).shopId;
 275:       final firestore = FirebaseFirestore.instance;
 276:       final authProvider = ref.read(authProviderInstanceProvider);
 277:       final user = authProvider.currentUser;
 278:       if (user == null) return;
 279: 
 280:       final projectRef = firestore
 281:           .collection('shops')
 282:           .doc(shopId)
 283:           .collection('projects')
 284:           .doc(_projectId);
 285: 
 286:       // Atomic update: read line items, set finalPrice, recompute total.
 287:       var lineItemNotFound = false;
 288:       await firestore.runTransaction((txn) async {
 289:         final snap = await txn.get(projectRef);
 290:         if (!snap.exists) return;
 291: 
 292:         final data = snap.data()!;
 293:         final currentState = data['state'] as String?;
 294: 
 295:         // Only allow acceptance in draft or negotiating state.
 296:         if (currentState != 'draft' && currentState != 'negotiating') return;
 297: 
 298:         final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
 299:         final updatedItems = <Map<String, dynamic>>[];
 300:         String? skuName;
 301:         var totalAmount = 0;
 302:         var lineItemFound = false;
 303: 
 304:         for (final raw in rawItems) {
 305:           final item = Map<String, dynamic>.from(raw as Map);
 306:           if (item['lineItemId'] == targetLineItemId) {
 307:             item['finalPrice'] = proposedPrice;
 308:             skuName = item['skuName'] as String?;
 309:             lineItemFound = true;
 310:           }
 311:           // Recompute using finalPrice if set, otherwise unitPriceInr.
 312:           final effectivePrice = (item['finalPrice'] as num?)?.toInt() ??
 313:               (item['unitPriceInr'] as num?)?.toInt() ??
 314:               0;
 315:           final qty = (item['quantity'] as num?)?.toInt() ?? 1;
 316:           totalAmount += effectivePrice * qty;
 317:           updatedItems.add(item);
 318:         }
 319: 
 320:         // CR #9: abort if the target line item was not found (e.g., removed).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages'"\\lib_core\\lib\\src\\models\\project_patch.dart | ForEach-Object { "'$i++; if($i -ge 80 -and $i -le 130){ '"'{0,4}: {1}' -f "'$i, $_ } }; $i=0; Get-Content packages'"\\lib_core\\lib\\src\\models\\project_patch.freezed.dart | Select-Object -First 1" in C:\Alok\Business Projects\Almira-Project
 succeeded in 413ms:
  80:   Map<String, Object?> toFirestoreMap() => <String, Object?>{
  81:         'state': 'cancelled',
  82:       };
  83: }
  84: 
  85: /// The second cross-partition customer mutation: committing a draft Project.
  86: ///
  87: /// This is the PRD C3.4 "promote-to-operator-patch" â€” the customer_app writes
  88: /// operator-partition fields (`state`, `totalAmount`, `committedAt`,
  89: /// `customerPhone`, `customerDisplayName`) for this ONE gated transition.
  90: ///
  91: /// Security rule gate: `state in ['draft', 'negotiating'] &&
  92: /// request.auth.uid == resource.data.customerUid`.
  93: ///
  94: /// **Phase 3 (2026-04-30):** the customer commit no longer pre-sets
  95: /// `amountReceivedByShop`. That field stays at 0 from creation through
  96: /// commit; it only becomes nonzero when the operator confirms cash/UPI/
  97: /// transfer received via `applyOperatorMarkPaidPatch`. Pre-setting it here
  98: /// would disarm the Triple Zero invariant on every later checkpoint.
  99: @freezed
 100: class ProjectCustomerCommitPatch with _$ProjectCustomerCommitPatch {
 101:   const factory ProjectCustomerCommitPatch({
 102:     /// E.164 phone number from the OTP upgrade (null if OTP was skipped).
 103:     String? customerPhone,
 104: 
 105:     /// Display name captured during the OTP flow (null if unavailable).
 106:     String? customerDisplayName,
 107:   }) = _ProjectCustomerCommitPatch;
 108: 
 109:   const ProjectCustomerCommitPatch._();
 110: 
 111:   /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)
 112:   /// supplies `totalAmount` computed from line items â€” this patch does not
 113:   /// carry it because the repo transaction reads the authoritative line items
 114:   /// from the server snapshot, not from client state.
 115:   Map<String, Object?> toFirestoreMap({
 116:     required int totalAmount,
 117:   }) {
 118:     return <String, Object?>{
 119:       'state': 'committed',
 120:       // Phase 3: totalAmount is set at commit; amountReceivedByShop stays at
 121:       // 0 until the operator confirms cash/UPI/transfer received. Setting it
 122:       // here would disarm the Triple Zero invariant downstream.
 123:       'totalAmount': totalAmount,
 124:       if (customerPhone != null) 'customerPhone': customerPhone,
 125:       if (customerDisplayName != null)
 126:         'customerDisplayName': customerDisplayName,
 127:     };
 128:   }
 129: }
 130: 
// coverage:ignore-file

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "otpAtCommitEnabled|isOtpAtCommitEnabled|otp_at_commit_enabled|AuthProviderStrategy.upiOnly|auth_provider_strategy" apps packages -g "*.dart"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 562ms:
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:60:        expect(listener.isOtpAtCommitEnabled, isTrue);
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:154:          'otpAtCommitEnabled': true,
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:322:        expect(listener.isOtpAtCommitEnabled, isTrue);
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.g.dart:22:      otpAtCommitEnabled: json['otpAtCommitEnabled'] as bool? ?? true,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.g.dart:38:      'otpAtCommitEnabled': instance.otpAtCommitEnabled,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:54:  bool get otpAtCommitEnabled =>
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:86:      bool otpAtCommitEnabled,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:112:    Object? otpAtCommitEnabled = null,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:141:      otpAtCommitEnabled: null == otpAtCommitEnabled
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:142:          ? _value.otpAtCommitEnabled
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:143:          : otpAtCommitEnabled // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:172:      bool otpAtCommitEnabled,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:196:    Object? otpAtCommitEnabled = null,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:225:      otpAtCommitEnabled: null == otpAtCommitEnabled
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:226:          ? _value.otpAtCommitEnabled
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:227:          : otpAtCommitEnabled // ignore: cast_nullable_to_non_nullable
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:251:      this.otpAtCommitEnabled = true,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:304:  final bool otpAtCommitEnabled;
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:317:    return 'RuntimeFeatureFlags(killSwitchActive: $killSwitchActive, cloudinaryUploadsBlocked: $cloudinaryUploadsBlocked, firestoreWritesBlocked: $firestoreWritesBlocked, authProviderStrategy: $authProviderStrategy, commsChannelStrategy: $commsChannelStrategy, mediaStoreStrategy: $mediaStoreStrategy, otpAtCommitEnabled: $otpAtCommitEnabled, updatedAt: $updatedAt, updatedByUid: $updatedByUid)';
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:338:            (identical(other.otpAtCommitEnabled, otpAtCommitEnabled) ||
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:339:                other.otpAtCommitEnabled == otpAtCommitEnabled) &&
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:356:      otpAtCommitEnabled,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:385:      final bool otpAtCommitEnabled,
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.freezed.dart:431:  bool get otpAtCommitEnabled; // ---- Metadata ----
packages\lib_core\lib\src\feature_flags\runtime_feature_flags.dart:73:    @Default(true) bool otpAtCommitEnabled,
packages\lib_core\lib\src\feature_flags\remote_config_loader.dart:26:    'auth_provider_strategy': AuthProviderStrategy.firebase,
packages\lib_core\lib\src\feature_flags\remote_config_loader.dart:38:    FeatureFlags.otpAtCommitEnabled: true,
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:162:  bool get isOtpAtCommitEnabled => _current.otpAtCommitEnabled;
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:36:  bool get otpAtCommitEnabled =>
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:37:      _remoteConfig.getBool(FeatureFlags.otpAtCommitEnabled);
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:68:    this.otpAtCommitEnabled = true,
packages\lib_core\lib\src\feature_flags\feature_flag_service.dart:90:  bool otpAtCommitEnabled;
packages\lib_core\lib\src\feature_flags\feature_flags.dart:14:  static const String authProviderStrategy = 'auth_provider_strategy';
packages\lib_core\lib\src\feature_flags\feature_flags.dart:35:  static const String otpAtCommitEnabled = 'otp_at_commit_enabled';
packages\lib_core\test\adapters\auth_provider_factory_test.dart:33:      when(() => remoteConfig.getString('auth_provider_strategy'))
packages\lib_core\test\adapters\auth_provider_factory_test.dart:46:      when(() => remoteConfig.getString('auth_provider_strategy'))
packages\lib_core\test\adapters\auth_provider_factory_test.dart:59:      when(() => remoteConfig.getString('auth_provider_strategy'))
packages\lib_core\test\adapters\auth_provider_factory_test.dart:72:      when(() => remoteConfig.getString('auth_provider_strategy'))
packages\lib_core\test\adapters\auth_provider_factory_test.dart:84:      when(() => remoteConfig.getString('auth_provider_strategy'))
packages\lib_core\test\adapters\auth_provider_factory_test.dart:85:          .thenReturn(AuthProviderStrategy.upiOnly);
packages\lib_core\test\adapters\auth_provider_factory_test.dart:97:      when(() => remoteConfig.getString('auth_provider_strategy'))
packages\lib_core\test\adapters\auth_provider_factory_test.dart:109:      when(() => remoteConfig.getString('auth_provider_strategy'))
packages\lib_core\lib\src\adapters\auth_provider_upi_only.dart:5:// flip `auth_provider_strategy` to `upi_only`. The commit screen no longer
packages\lib_core\lib\src\adapters\auth_provider_factory.dart:5://   RemoteConfig.getString('auth_provider_strategy')
packages\lib_core\lib\src\adapters\auth_provider_factory.dart:21:/// Strategy values. Mirrored in Remote Config under key `auth_provider_strategy`.
packages\lib_core\lib\src\adapters\auth_provider_factory.dart:62:    final strategy = remoteConfig.getString('auth_provider_strategy');
packages\lib_core\lib\src\adapters\auth_provider_factory.dart:93:      case AuthProviderStrategy.upiOnly:
packages\lib_core\lib\src\adapters\auth_provider_factory.dart:100:          'Unknown auth_provider_strategy "$effective" — falling back to firebase',
packages\lib_core\lib\src\adapters\auth_provider_factory.dart:103:          'Unknown auth_provider_strategy: $effective',
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:5:// `auth_provider_strategy` to `msg91` and this implementation handles the
packages\lib_core\lib\src\adapters\auth_provider_msg91.dart:23:/// Flip `auth_provider_strategy` Remote Config flag from `firebase` to `msg91`
packages\lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:57:  /// via `runtimeType` when `auth_provider_strategy == 'email'`.
apps\customer_app\lib\features\project\commit_controller.dart:9://   AC #2: OTP upgrade if otpAtCommitEnabled && anonymous
apps\customer_app\lib\features\project\commit_controller.dart:128:    // Check if OTP is needed: anonymous user + otpAtCommitEnabled.
apps\customer_app\lib\features\project\commit_controller.dart:129:    // For Walking Skeleton, otpAtCommitEnabled defaults to true via

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content packages'"\\lib_core\\lib\\src\\models\\decision_circle.dart | ForEach-Object { "'$i++; if($i -le 80){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 381ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --unified=0 c813a32453633c2625564cc97cd4287d98e4e090 -- firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 381ms:
diff --git a/firestore.rules b/firestore.rules
index 937ca06..13f48b9 100644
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
@@ -44,3 +53,21 @@ service cloud.firestore {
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
@@ -48 +75,2 @@ service cloud.firestore {
-      return callerShopId() == null || callerShopId() == shopId;
+      return callerShopId() == shopId
+          || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
@@ -402,2 +430,23 @@ service cloud.firestore {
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
@@ -406,0 +456 @@ service cloud.firestore {
+                      && shopIsWritable(shopId)
@@ -408 +458,14 @@ service cloud.firestore {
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
@@ -497,0 +561,11 @@ service cloud.firestore {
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
@@ -498,0 +573 @@ service cloud.firestore {
+                            && isPhoneVerified()
@@ -739,2 +814,21 @@ service cloud.firestore {
-        // Create: authenticated users whose shopId claim matches (or is unset
-        // for anonymous pre-OTP customers who haven't received a claim yet).
+        // Create: authenticated users whose shopId claim matches (or is
+        // unset for anonymous / phone-verified customers who don't receive
+        // a claim — see callerShopMatchesOrUnset for the policy).
+        //
+        // Phase 5C (Codex r5 #1, bundled into PR #4): path + body binding.
+        //   Path: dcId must equal an existing project in this shop, and that
+        //         project must be owned by the caller. Closes orphan
+        //         (no project) and cross-customer (other-uid project) DC
+        //         creation.
+        //   Body: projectId / shopId / primaryCustomerUid match path + caller,
+        //         and keys().hasOnly([...]) restricts to the 5 fields the
+        //         actual create body writes (draft_controller.dart:312-323).
+        //         Closes the variant where path is bound but the body
+        //         internally claims a different identity.
+        //
+        // Cost: one rule get() per DC create — once-per-draft under PRD P2.1
+        // auto-create-on-first-draft, well within 30-read budget.
+        //
+        // OUT OF SCOPE — full anonymous-write-surface closure remains a
+        // Phase 9+ App Check + CF migration concern. This phase only closes
+        // the DC-specific orphan / cross-customer sub-surface.
@@ -744 +838,10 @@ service cloud.firestore {
-                      && callerShopMatchesOrUnset(shopId);
+                      && callerShopMatchesOrUnset(shopId)
+                      && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId))
+                      && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId)).data.customerUid == request.auth.uid
+                      && request.resource.data.projectId == dcId
+                      && request.resource.data.shopId == shopId
+                      && request.resource.data.primaryCustomerUid == request.auth.uid
+                      && request.resource.data.keys().hasOnly([
+                           'projectId', 'shopId', 'primaryCustomerUid',
+                           'participants', 'createdAt'
+                         ]);
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "commit|committed|applyCustomerCommit|isPhoneVerified|phone-verified|phone verified" tools/src/cross_tenant_integrity.test.ts packages/lib_core/test apps/customer_app/test -g "*.ts" -g "*.dart"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 383ms:
tools/src/cross_tenant_integrity.test.ts:181:          isPhoneVerified: false,
tools/src/cross_tenant_integrity.test.ts:1284:      // isPhoneVerified() (returning customer flow — see the Phase 5B r5
tools/src/cross_tenant_integrity.test.ts:1348:    test('Phase 5B r4 (Codex r3 #1) — anonymous user cannot commit own draft (Five Truths #2 OTP-at-commit gate)', async () => {
tools/src/cross_tenant_integrity.test.ts:1349:      // Regression test for the OTP-at-commit gate. Phase 5B r1 enabled
tools/src/cross_tenant_integrity.test.ts:1350:      // anonymous /projects create; without the isPhoneVerified() gate
tools/src/cross_tenant_integrity.test.ts:1351:      // on the commit transition, the same anonymous caller could move
tools/src/cross_tenant_integrity.test.ts:1352:      // draft -> committed via REST and bypass the OTP step that
tools/src/cross_tenant_integrity.test.ts:1353:      // applyCustomerCommitPatch enforces client-side. Five Truths #2:
tools/src/cross_tenant_integrity.test.ts:1354:      // "Anon -> Phone OTP at commit -> silent forever".
tools/src/cross_tenant_integrity.test.ts:1357:      // 'alice' try to commit it. Rule must reject because the caller is
tools/src/cross_tenant_integrity.test.ts:1358:      // not phone-verified.
tools/src/cross_tenant_integrity.test.ts:1362:          .doc('shops/shop_1/projects/p-anon-commit')
tools/src/cross_tenant_integrity.test.ts:1364:            projectId: 'p-anon-commit',
tools/src/cross_tenant_integrity.test.ts:1384:        db.doc('shops/shop_1/projects/p-anon-commit').update({
tools/src/cross_tenant_integrity.test.ts:1385:          state: 'committed',
tools/src/cross_tenant_integrity.test.ts:1386:          committedAt: new Date(),
tools/src/cross_tenant_integrity.test.ts:1392:    test('Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT shopId claim can create draft (returning customer flow)', async () => {
tools/src/cross_tenant_integrity.test.ts:1394:      // Customer UIDs (anonymous or phone-verified) never receive a shopId
tools/src/cross_tenant_integrity.test.ts:1400:      // (isAnonymous() OR isPhoneVerified()) without a claim.
tools/src/cross_tenant_integrity.test.ts:1632:      // isPhoneVerified is NOT a safe self-update field — only safe fields in
tools/src/cross_tenant_integrity.test.ts:1649:      // phone-verified shop_1 customer has shopId:'shop_1' claim — must not
tools/src/cross_tenant_integrity.test.ts:1702:    // for phone-verified customers exposed this surface (Codex r5 finding).
tools/src/cross_tenant_integrity.test.ts:2010:  // arbitrary field mutation — including isPhoneVerified and previousProjectIds
tools/src/cross_tenant_integrity.test.ts:2015:    test('customer cannot self-set isPhoneVerified (CF-only field)', async () => {
tools/src/cross_tenant_integrity.test.ts:2024:          .update({ isPhoneVerified: true }),
tools/src/cross_tenant_integrity.test.ts:2120:    test('customer cannot update lineItems/totalAmount on own committed project', async () => {
tools/src/cross_tenant_integrity.test.ts:2123:      await seedCustomerProject(shopId, 'p-li-committed', 'committed');
tools/src/cross_tenant_integrity.test.ts:2130:          .doc('p-li-committed')
tools/src/cross_tenant_integrity.test.ts:2180:  // + committed→draft revert transition
tools/src/cross_tenant_integrity.test.ts:2242:          .doc('p2-committed')
tools/src/cross_tenant_integrity.test.ts:2245:            projectId: 'p2-committed',
tools/src/cross_tenant_integrity.test.ts:2248:            state: 'committed',
tools/src/cross_tenant_integrity.test.ts:2261:          .doc('p2-committed')
tools/src/cross_tenant_integrity.test.ts:2266:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
tools/src/cross_tenant_integrity.test.ts:2279:            state: 'committed',
tools/src/cross_tenant_integrity.test.ts:2282:            committedAt: new Date(),
tools/src/cross_tenant_integrity.test.ts:2296:            committedAt: null,
tools/src/cross_tenant_integrity.test.ts:2348:      await seedCustomerProject(shopId, 'p3-paid', 'committed');
tools/src/cross_tenant_integrity.test.ts:2363:      await seedCustomerProject(shopId, 'p3-deliver', 'committed');
tools/src/cross_tenant_integrity.test.ts:2378:      await seedCustomerProject(shopId, 'p3-close', 'committed', {
tools/src/cross_tenant_integrity.test.ts:2414:      await seedCustomerProject(shopId, 'p3-arc', 'committed');
tools/src/cross_tenant_integrity.test.ts:2429:      await seedCustomerProject(shopId, 'p3-pa', 'committed');
tools/src/cross_tenant_integrity.test.ts:2441:    test('customer CAN move committed → awaiting_verification (UPI claim)',
tools/src/cross_tenant_integrity.test.ts:2445:      await seedCustomerProject(shopId, 'p3-upi', 'committed');
tools/src/cross_tenant_integrity.test.ts:2462:    test('customer COD: paymentMethod-only update succeeds while in committed',
tools/src/cross_tenant_integrity.test.ts:2466:      await seedCustomerProject(shopId, 'p3-cod', 'committed');
tools/src/cross_tenant_integrity.test.ts:2482:      // committed → awaiting_verification transition.
tools/src/cross_tenant_integrity.test.ts:2485:      await seedCustomerProject(shopId, 'p3-cod-upi', 'committed');
tools/src/cross_tenant_integrity.test.ts:2562:    test('customer price acceptance: committed → negotiating REJECTED', async () => {
tools/src/cross_tenant_integrity.test.ts:2565:      await seedCustomerProject(shopId, 'p3-price-committed', 'committed');
tools/src/cross_tenant_integrity.test.ts:2572:          .doc('p3-price-committed')
tools/src/cross_tenant_integrity.test.ts:2605:    test('customer cannot mutate customerVpa same-state on committed project',
tools/src/cross_tenant_integrity.test.ts:2609:      await seedCustomerProject(shopId, 'p3-vpa-committed', 'committed');
tools/src/cross_tenant_integrity.test.ts:2616:          .doc('p3-vpa-committed')
tools/src/cross_tenant_integrity.test.ts:2623:    test('committed → awaiting_verification cannot mutate lineItems', async () => {
tools/src/cross_tenant_integrity.test.ts:2626:      await seedCustomerProject(shopId, 'p3-av-li', 'committed');
tools/src/cross_tenant_integrity.test.ts:2645:    test('committed → awaiting_verification cannot mutate totalAmount', async () => {
tools/src/cross_tenant_integrity.test.ts:2648:      await seedCustomerProject(shopId, 'p3-av-total', 'committed');
tools/src/cross_tenant_integrity.test.ts:2665:    test('committed → awaiting_verification SUCCEEDS with paymentMethod + customerVpa only',
tools/src/cross_tenant_integrity.test.ts:2669:      await seedCustomerProject(shopId, 'p3-av-min', 'committed');
tools/src/cross_tenant_integrity.test.ts:2686:    test('committed → awaiting_verification REJECTED if paymentMethod is cod',
tools/src/cross_tenant_integrity.test.ts:2690:      await seedCustomerProject(shopId, 'p3-av-cod', 'committed');
tools/src/cross_tenant_integrity.test.ts:2706:    test('draft → committed cannot mutate paymentMethod', async () => {
tools/src/cross_tenant_integrity.test.ts:2718:            state: 'committed',
tools/src/cross_tenant_integrity.test.ts:2721:            paymentMethod: 'upi', // smuggled — not in commit branch allowlist
tools/src/cross_tenant_integrity.test.ts:2727:    test('draft → committed cannot mutate customerVpa', async () => {
tools/src/cross_tenant_integrity.test.ts:2739:            state: 'committed',
tools/src/cross_tenant_integrity.test.ts:2747:    test('draft → committed cannot mutate lineItems (server-authoritative on commit)',
tools/src/cross_tenant_integrity.test.ts:2760:            state: 'committed',
tools/src/cross_tenant_integrity.test.ts:2769:    test('draft → committed SUCCEEDS with the commit-branch allowlist exactly',
tools/src/cross_tenant_integrity.test.ts:2782:            state: 'committed',
tools/src/cross_tenant_integrity.test.ts:2786:            committedAt: new Date(),
tools/src/cross_tenant_integrity.test.ts:2792:    test('committed → cancelled cannot mutate lineItems', async () => {
tools/src/cross_tenant_integrity.test.ts:2796:      await seedCustomerProject(shopId, 'p3-x-li', 'committed', {
tools/src/cross_tenant_integrity.test.ts:2814:    test('committed → cancelled cannot mutate totalAmount', async () => {
tools/src/cross_tenant_integrity.test.ts:2817:      await seedCustomerProject(shopId, 'p3-x-total', 'committed');
tools/src/cross_tenant_integrity.test.ts:2833:    test('committed → cancelled cannot mutate paymentMethod', async () => {
tools/src/cross_tenant_integrity.test.ts:2836:      await seedCustomerProject(shopId, 'p3-x-pm', 'committed');
tools/src/cross_tenant_integrity.test.ts:2875:      await seedCustomerProject(shopId, 'p3-op-paid-bad', 'committed');
tools/src/cross_tenant_integrity.test.ts:2895:      await seedCustomerProject(shopId, 'p3-op-paid-ok', 'committed');
packages/lib_core/test\locale\strings_test.dart:98:    'commitButtonPakka': s.commitButtonPakka,
packages/lib_core/test\observability\observability_smoke_test.dart:27:      'project_committed',
packages/lib_core/test\components\bharosa_landing_test.dart:239:      // P0.5 SKIPPED: the v0.2.0 landing redesign (commit 196868f —
packages/lib_core/test\components\browse_test.dart:462:      // (v0.2.0 redesign — commit 3e6e2b0 — no longer uses CustomScrollView).
packages/lib_core/test\components\browse_test.dart:532:      // (v0.2.0 redesign — commit 3e6e2b0 — no longer uses CustomScrollView).
packages/lib_core/test\components\chat_bubble_test.dart:12://   8. No oxblood commit color in chat bubbles (binding rule #7)
packages/lib_core/test\components\chat_bubble_test.dart:268:    testWidgets('no oxblood commit color in chat bubble (binding rule #7)',
packages/lib_core/test\components\chat_bubble_test.dart:283:      // Get the YugmaThemeExtension to check commit color.
packages/lib_core/test\components\chat_bubble_test.dart:286:      final commitColor = theme.shopCommit;
packages/lib_core/test\components\chat_bubble_test.dart:289:      // the commit color as background.
packages/lib_core/test\components\chat_bubble_test.dart:296:          if (boxDec.color == commitColor) {
packages/lib_core/test\components\chat_bubble_test.dart:300:        if (widget is Material && widget.color == commitColor) {
packages/lib_core/test\components\chat_bubble_test.dart:310:        reason: 'Oxblood commit color must not appear in chat widgets',
packages/lib_core/test\invoice\invoice_template_test.dart:71:      committedAt: DateTime(2026, 4, 11),
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:15://   - Customer doc gets phoneVerifiedAt + phoneNumber + isPhoneVerified:true
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:21://   - Destination customer doc marked phone-verified
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:83:                    isPhoneVerified: !u.isAnonymous,
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:98:      isPhoneVerified: false,
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:124:      isPhoneVerified: true,
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:153:/// linkWithCredential succeeds, UID preserved, user becomes phone-verified.
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:157:/// the mock doesn't handle the anonymous→phone-verified state transition.
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:176:      isPhoneVerified: false,
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:197:      isPhoneVerified: true,
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:218:  const destUid = 'phone-verified-existing-uid';
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:243:    test('linkWithCredential preserves UID and marks phone-verified', () async {
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:254:      expect(result.user.isPhoneVerified, isTrue);
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:267:      expect(custDoc.data()!['isPhoneVerified'], isTrue);
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:313:        'isPhoneVerified': true,
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:341:      expect(result.user.isPhoneVerified, isTrue);
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:364:      expect(destDoc.data()!['isPhoneVerified'], isTrue);
packages/lib_core/test\services\phone_upgrade_coordinator_test.dart:428:        'isPhoneVerified': true,
packages/lib_core/test\theme\theme_test.dart:32:    test('commit is oxblood and equals error (intentional)', () {
packages/lib_core/test\theme\theme_test.dart:33:      expect(YugmaColors.commit.toARGB32(), equals(0xFF7B1F1F));
packages/lib_core/test\theme\theme_test.dart:34:      expect(YugmaColors.error, equals(YugmaColors.commit));
packages/lib_core/test\repositories\project_repo_test.dart:2:// ProjectRepo tests â€” commit transaction + Triple Zero invariant (C3.4 AC #4).
packages/lib_core/test\repositories\project_repo_test.dart:4:// Tests applyCustomerCommitPatch against fake_cloud_firestore to verify:
packages/lib_core/test\repositories\project_repo_test.dart:5://   1. Happy path: draft â†’ committed transition
packages/lib_core/test\repositories\project_repo_test.dart:60:  // applyCustomerCommitPatch â€” happy path
packages/lib_core/test\repositories\project_repo_test.dart:63:  group('applyCustomerCommitPatch', () {
packages/lib_core/test\repositories\project_repo_test.dart:64:    test('transitions draft â†’ committed with correct totalAmount', () async {
packages/lib_core/test\repositories\project_repo_test.dart:84:      await repo.applyCustomerCommitPatch(
packages/lib_core/test\repositories\project_repo_test.dart:95:      expect(data['state'], 'committed');
packages/lib_core/test\repositories\project_repo_test.dart:105:    test('Triple Zero invariant: amountReceivedByShop == totalAmount at commit',
packages/lib_core/test\repositories\project_repo_test.dart:119:      await repo.applyCustomerCommitPatch(
packages/lib_core/test\repositories\project_repo_test.dart:127:      // Phase 3: amountReceivedByShop is NOT set by the commit patch. The
packages/lib_core/test\repositories\project_repo_test.dart:139:    test('rejects commit on Project in committed state', () async {
packages/lib_core/test\repositories\project_repo_test.dart:150:        state: 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:154:        () => repo.applyCustomerCommitPatch(
packages/lib_core/test\repositories\project_repo_test.dart:166:    test('rejects commit on cancelled Project', () async {
packages/lib_core/test\repositories\project_repo_test.dart:173:        () => repo.applyCustomerCommitPatch(
packages/lib_core/test\repositories\project_repo_test.dart:181:    test('allows commit from negotiating state', () async {
packages/lib_core/test\repositories\project_repo_test.dart:195:      await repo.applyCustomerCommitPatch(
packages/lib_core/test\repositories\project_repo_test.dart:201:      expect(snap.data()!['state'], 'committed');
packages/lib_core/test\repositories\project_repo_test.dart:203:      // Phase 3: stays 0 at commit (or null under fake-firestore merge).
packages/lib_core/test\repositories\project_repo_test.dart:209:        () => repo.applyCustomerCommitPatch(
packages/lib_core/test\repositories\project_repo_test.dart:221:    test('rejects commit with empty line items (code review P3)', () async {
packages/lib_core/test\repositories\project_repo_test.dart:225:        () => repo.applyCustomerCommitPatch(
packages/lib_core/test\repositories\project_repo_test.dart:243:    /// Helper: seed a committed project. Phase 3: amountReceivedByShop = 0
packages/lib_core/test\repositories\project_repo_test.dart:244:    /// at commit by design.
packages/lib_core/test\repositories\project_repo_test.dart:255:        'state': 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:266:    test('UPI claim transitions committed → awaiting_verification', () async {
packages/lib_core/test\repositories\project_repo_test.dart:279:      // stays at the committed-time value (0).
packages/lib_core/test\repositories\project_repo_test.dart:283:    test('rejects UPI claim from non-committed state (e.g. paid already)',
packages/lib_core/test\repositories\project_repo_test.dart:329:  // applyCustomerCodPatch — Phase 3 (COD stays in committed; method tag only)
packages/lib_core/test\repositories\project_repo_test.dart:340:        'state': 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:365:      // anything past committed.
packages/lib_core/test\repositories\project_repo_test.dart:369:        stateAfter == null || stateAfter == 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:371:        reason: 'COD patch must not transition past committed; got $stateAfter',
packages/lib_core/test\repositories\project_repo_test.dart:377:    test('COD selection rejects on non-committed state (e.g. draft)', () async {
packages/lib_core/test\repositories\project_repo_test.dart:430:    test('committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
packages/lib_core/test\repositories\project_repo_test.dart:432:      final projectId = await seedProject(state: 'committed');
packages/lib_core/test\repositories\project_repo_test.dart:490:      final projectId = await seedProject(state: 'committed');
packages/lib_core/test\repositories\project_repo_test.dart:604:    test('rejects close from committed state', () async {
packages/lib_core/test\repositories\project_repo_test.dart:606:        state: 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:646:      final id = await seedAt('committed');
packages/lib_core/test\repositories\project_repo_test.dart:673:      final id = await seedAt('committed');
packages/lib_core/test\repositories\project_repo_test.dart:686:      final id = await seedAt('committed');
packages/lib_core/test\repositories\project_repo_test.dart:712:      final id = await seedAt('committed');
packages/lib_core/test\repositories\project_repo_test.dart:737:      final id = await seedAt('committed');
packages/lib_core/test\repositories\project_repo_test.dart:824:    test('applyCustomerDraftLineItemPatch throws on non-draft (committed)',
packages/lib_core/test\repositories\project_repo_test.dart:826:      await projectsCol.doc('p-committed').set({
packages/lib_core/test\repositories\project_repo_test.dart:827:        'projectId': 'p-committed',
packages/lib_core/test\repositories\project_repo_test.dart:829:        'state': 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:833:        () => repo.applyCustomerDraftLineItemPatch('p-committed', _oneItem()),
packages/lib_core/test\repositories\project_repo_test.dart:865:    test('deleteDraft throws on non-draft (committed)', () async {
packages/lib_core/test\repositories\project_repo_test.dart:866:      await projectsCol.doc('p-del-committed').set({
packages/lib_core/test\repositories\project_repo_test.dart:867:        'projectId': 'p-del-committed',
packages/lib_core/test\repositories\project_repo_test.dart:869:        'state': 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:873:        () => repo.deleteDraft('p-del-committed'),
packages/lib_core/test\repositories\project_repo_test.dart:940:      await projectsCol.doc('p-neg-committed').set({
packages/lib_core/test\repositories\project_repo_test.dart:941:        'projectId': 'p-neg-committed',
packages/lib_core/test\repositories\project_repo_test.dart:943:        'state': 'committed',
packages/lib_core/test\repositories\project_repo_test.dart:956:            'p-neg-committed', 'li-b', 4000),
packages/lib_core/test\adapters\auth_provider_firebase_test.dart:41:        expect(user.isPhoneVerified, isFalse);
packages/lib_core/test\adapters\auth_provider_firebase_test.dart:127:          expect(user.isPhoneVerified, isTrue);
packages/lib_core/test\services\session_bootstrap_test.dart:53:      expect(result.restoredUser!.isPhoneVerified, isFalse);
packages/lib_core/test\services\session_bootstrap_test.dart:56:    test('phone-verified user → sessionRestored (tier=phoneVerified)',
packages/lib_core/test\services\session_bootstrap_test.dart:75:      expect(result.restoredUser!.isPhoneVerified, isTrue);
apps/customer_app/test\features\project\payment_controller_test.dart:9://   1. confirmPayment / UPI claim → committed → awaiting_verification
apps/customer_app/test\features\project\payment_controller_test.dart:10://   2. selectCod → stays committed, paymentMethod=cod, no money write
apps/customer_app/test\features\project\payment_controller_test.dart:11://   3. selectBankTransfer → committed → awaiting_verification, method=bank_transfer
apps/customer_app/test\features\project\payment_controller_test.dart:45:      'state': 'committed',
apps/customer_app/test\features\project\payment_controller_test.dart:54:  test('confirmPayment moves committed → awaiting_verification, never paid',
apps/customer_app/test\features\project\payment_controller_test.dart:68:  test('selectCod stays in committed (or null under fake merge) and tags COD',
apps/customer_app/test\features\project\payment_controller_test.dart:79:      stateAfter == null || stateAfter == 'committed',
apps/customer_app/test\features\project\payment_controller_test.dart:81:      reason: 'COD must not advance past committed; got $stateAfter',
apps/customer_app/test\features\project\payment_controller_test.dart:86:  test('selectBankTransfer moves committed → awaiting_verification', () async {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { "'$i++; if($i -ge 2060 -and $i -le 2805){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 490ms:
2060:           .collection('customers')
2061:           .doc('cust-shop_1-uid')
2062:           .update({ displayName: 'Sunita ji', updatedAt: new Date() }),
2063:       );
2064:     });
2065:   });
2066: 
2067:   // -------------------------------------------------------------------------
2068:   // Phase 2 â€” customer same-state lineItems gate: draft-only
2069:   // lineItems and totalAmount must only be customer-writable in draft state.
2070:   // Committed/paid/delivering projects must not accept customer line-item edits
2071:   // even when the customer matches and state does not change.
2072:   // -------------------------------------------------------------------------
2073: 
2074:   describe('Phase 2 â€” customer lineItems/totalAmount: draft-only gate', () => {
2075:     async function seedCustomerProject(
2076:       shopId: string,
2077:       projectId: string,
2078:       state: string,
2079:     ): Promise<void> {
2080:       await testEnv.withSecurityRulesDisabled(async (ctx) => {
2081:         await ctx
2082:           .firestore()
2083:           .collection('shops')
2084:           .doc(shopId)
2085:           .collection('projects')
2086:           .doc(projectId)
2087:           .set({
2088:             shopId,
2089:             projectId,
2090:             customerId: `cust-${shopId}-uid`,
2091:             customerUid: `cust-${shopId}-uid`,
2092:             state,
2093:             totalAmount: 15000,
2094:             amountReceivedByShop: state === 'draft' ? 0 : 15000,
2095:             lineItems: [{ lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 15000 }],
2096:             createdAt: new Date(),
2097:           });
2098:       });
2099:     }
2100: 
2101:     test('customer can update lineItems and totalAmount on own draft project', async () => {
2102:       const shopId = 'shop_1';
2103:       const uid = `cust-${shopId}-uid`;
2104:       await seedCustomerProject(shopId, 'p-li-draft', 'draft');
2105:       const db = ctxAsCustomer(shopId, uid).firestore();
2106:       await assertSucceeds(
2107:         db
2108:           .collection('shops')
2109:           .doc(shopId)
2110:           .collection('projects')
2111:           .doc('p-li-draft')
2112:           .update({
2113:             lineItems: [{ lineItemId: 'li-2', skuId: 'sku-2', quantity: 2, unitPriceInr: 8000 }],
2114:             totalAmount: 16000,
2115:             updatedAt: new Date(),
2116:           }),
2117:       );
2118:     });
2119: 
2120:     test('customer cannot update lineItems/totalAmount on own committed project', async () => {
2121:       const shopId = 'shop_1';
2122:       const uid = `cust-${shopId}-uid`;
2123:       await seedCustomerProject(shopId, 'p-li-committed', 'committed');
2124:       const db = ctxAsCustomer(shopId, uid).firestore();
2125:       await assertFails(
2126:         db
2127:           .collection('shops')
2128:           .doc(shopId)
2129:           .collection('projects')
2130:           .doc('p-li-committed')
2131:           .update({
2132:             lineItems: [],
2133:             totalAmount: 0,
2134:             updatedAt: new Date(),
2135:           }),
2136:       );
2137:     });
2138: 
2139:     test('customer cannot update lineItems/totalAmount on own paid project', async () => {
2140:       const shopId = 'shop_1';
2141:       const uid = `cust-${shopId}-uid`;
2142:       await seedCustomerProject(shopId, 'p-li-paid', 'paid');
2143:       const db = ctxAsCustomer(shopId, uid).firestore();
2144:       await assertFails(
2145:         db
2146:           .collection('shops')
2147:           .doc(shopId)
2148:           .collection('projects')
2149:           .doc('p-li-paid')
2150:           .update({
2151:             lineItems: [],
2152:             totalAmount: 0,
2153:             updatedAt: new Date(),
2154:           }),
2155:       );
2156:     });
2157: 
2158:     test('customer cannot update lineItems/totalAmount on own delivering project', async () => {
2159:       const shopId = 'shop_1';
2160:       const uid = `cust-${shopId}-uid`;
2161:       await seedCustomerProject(shopId, 'p-li-delivering', 'delivering');
2162:       const db = ctxAsCustomer(shopId, uid).firestore();
2163:       await assertFails(
2164:         db
2165:           .collection('shops')
2166:           .doc(shopId)
2167:           .collection('projects')
2168:           .doc('p-li-delivering')
2169:           .update({
2170:             lineItems: [],
2171:             totalAmount: 0,
2172:             updatedAt: new Date(),
2173:           }),
2174:       );
2175:     });
2176:   });
2177: 
2178:   // -------------------------------------------------------------------------
2179:   // Phase 2 â€” operator allowlist: identity immutability + system-field fence
2180:   // + committedâ†’draft revert transition
2181:   // -------------------------------------------------------------------------
2182: 
2183:   describe('Phase 2 â€” operator branch: identity + allowlist + revert', () => {
2184:     test('operator cannot mutate projectId (identity field)', async () => {
2185:       const db = ctxAsShopOperator('shop_0').firestore();
2186:       await assertFails(
2187:         db
2188:           .collection('shops')
2189:           .doc('shop_0')
2190:           .collection('projects')
2191:           .doc('proj-seed')
2192:           .update({ projectId: 'injected-id', state: 'draft' }),
2193:       );
2194:     });
2195: 
2196:     test('operator cannot mutate customerId (identity field)', async () => {
2197:       const db = ctxAsShopOperator('shop_0').firestore();
2198:       await assertFails(
2199:         db
2200:           .collection('shops')
2201:           .doc('shop_0')
2202:           .collection('projects')
2203:           .doc('proj-seed')
2204:           .update({ customerId: 'attacker-uid', state: 'draft' }),
2205:       );
2206:     });
2207: 
2208:     test('operator CAN write lastMessagePreview (transitional â€” Phase 3 CF target)', async () => {
2209:       // shopkeeper_chat_screen.dart writes this client-side after voice-note send.
2210:       // Included in allowlist until Phase 3 CF migration. This assertSucceeds
2211:       // documents the current intentional policy.
2212:       const db = ctxAsShopOperator('shop_0').firestore();
2213:       await assertSucceeds(
2214:         db
2215:           .collection('shops')
2216:           .doc('shop_0')
2217:           .collection('projects')
2218:           .doc('proj-seed')
2219:           .update({ lastMessagePreview: 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ', updatedAt: new Date() }),
2220:       );
2221:     });
2222: 
2223:     test('operator CAN write lastMessageAt (transitional â€” Phase 3 CF target)', async () => {
2224:       const db = ctxAsShopOperator('shop_0').firestore();
2225:       await assertSucceeds(
2226:         db
2227:           .collection('shops')
2228:           .doc('shop_0')
2229:           .collection('projects')
2230:           .doc('proj-seed')
2231:           .update({ lastMessageAt: new Date(), updatedAt: new Date() }),
2232:       );
2233:     });
2234: 
2235:     test('operator can update state + paidAt + updatedAt (no false positive)', async () => {
2236:       await testEnv.withSecurityRulesDisabled(async (ctx) => {
2237:         await ctx
2238:           .firestore()
2239:           .collection('shops')
2240:           .doc('shop_1')
2241:           .collection('projects')
2242:           .doc('p2-committed')
2243:           .set({
2244:             shopId: 'shop_1',
2245:             projectId: 'p2-committed',
2246:             customerId: 'cust-shop_1-uid',
2247:             customerUid: 'cust-shop_1-uid',
2248:             state: 'committed',
2249:             totalAmount: 15000,
2250:             amountReceivedByShop: 15000,
2251:             lineItems: [],
2252:             createdAt: new Date(),
2253:           });
2254:       });
2255:       const db = ctxAsShopOperator('shop_1').firestore();
2256:       await assertSucceeds(
2257:         db
2258:           .collection('shops')
2259:           .doc('shop_1')
2260:           .collection('projects')
2261:           .doc('p2-committed')
2262:           .update({ state: 'paid', paidAt: new Date(), updatedAt: new Date() }),
2263:       );
2264:     });
2265: 
2266:     test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
2267:       await testEnv.withSecurityRulesDisabled(async (ctx) => {
2268:         await ctx
2269:           .firestore()
2270:           .collection('shops')
2271:           .doc('shop_1')
2272:           .collection('projects')
2273:           .doc('p2-revert')
2274:           .set({
2275:             shopId: 'shop_1',
2276:             projectId: 'p2-revert',
2277:             customerId: 'cust-shop_1-uid',
2278:             customerUid: 'cust-shop_1-uid',
2279:             state: 'committed',
2280:             totalAmount: 15000,
2281:             amountReceivedByShop: 15000,
2282:             committedAt: new Date(),
2283:             lineItems: [],
2284:             createdAt: new Date(),
2285:           });
2286:       });
2287:       const db = ctxAsShopOperator('shop_1').firestore();
2288:       await assertSucceeds(
2289:         db
2290:           .collection('shops')
2291:           .doc('shop_1')
2292:           .collection('projects')
2293:           .doc('p2-revert')
2294:           .update({
2295:             state: 'draft',
2296:             committedAt: null,
2297:             paidAt: null,
2298:             deliveredAt: null,
2299:             closedAt: null,
2300:             amountReceivedByShop: 0,
2301:             revertedByUid: 'op-shop_1-owner',
2302:             revertReason: 'Customer changed mind',
2303:             updatedAt: new Date(),
2304:           }),
2305:       );
2306:     });
2307:   });
2308: 
2309:   // -------------------------------------------------------------------------
2310:   // Phase 3 â€” payment correctness: customer cannot write state=paid/delivering/
2311:   // closed, cannot mutate amountReceivedByShop or paidAt; operator paid/closed
2312:   // require Triple Zero in same write; D.2 four-branch transition isolation;
2313:   // explicit source-state check on price-acceptance; COD same-state branch.
2314:   // -------------------------------------------------------------------------
2315: 
2316:   describe('Phase 3 â€” payment-state hardening', () => {
2317:     async function seedCustomerProject(
2318:       shopId: string,
2319:       projectId: string,
2320:       state: string,
2321:       overrides: Record<string, unknown> = {},
2322:     ): Promise<void> {
2323:       await testEnv.withSecurityRulesDisabled(async (ctx) => {
2324:         await ctx
2325:           .firestore()
2326:           .collection('shops')
2327:           .doc(shopId)
2328:           .collection('projects')
2329:           .doc(projectId)
2330:           .set({
2331:             shopId,
2332:             projectId,
2333:             customerId: `cust-${shopId}-uid`,
2334:             customerUid: `cust-${shopId}-uid`,
2335:             state,
2336:             totalAmount: 15000,
2337:             amountReceivedByShop: 0,
2338:             lineItems: [],
2339:             createdAt: new Date(),
2340:             ...overrides,
2341:           });
2342:       });
2343:     }
2344: 
2345:     test('customer cannot write state=paid via REST', async () => {
2346:       const shopId = 'shop_1';
2347:       const uid = `cust-${shopId}-uid`;
2348:       await seedCustomerProject(shopId, 'p3-paid', 'committed');
2349:       const db = ctxAsCustomer(shopId, uid).firestore();
2350:       await assertFails(
2351:         db
2352:           .collection('shops')
2353:           .doc(shopId)
2354:           .collection('projects')
2355:           .doc('p3-paid')
2356:           .update({ state: 'paid', updatedAt: new Date() }),
2357:       );
2358:     });
2359: 
2360:     test('customer cannot write state=delivering via REST', async () => {
2361:       const shopId = 'shop_1';
2362:       const uid = `cust-${shopId}-uid`;
2363:       await seedCustomerProject(shopId, 'p3-deliver', 'committed');
2364:       const db = ctxAsCustomer(shopId, uid).firestore();
2365:       await assertFails(
2366:         db
2367:           .collection('shops')
2368:           .doc(shopId)
2369:           .collection('projects')
2370:           .doc('p3-deliver')
2371:           .update({ state: 'delivering', updatedAt: new Date() }),
2372:       );
2373:     });
2374: 
2375:     test('customer cannot write state=closed via REST', async () => {
2376:       const shopId = 'shop_1';
2377:       const uid = `cust-${shopId}-uid`;
2378:       await seedCustomerProject(shopId, 'p3-close', 'committed', {
2379:         amountReceivedByShop: 15000,
2380:       });
2381:       const db = ctxAsCustomer(shopId, uid).firestore();
2382:       await assertFails(
2383:         db
2384:           .collection('shops')
2385:           .doc(shopId)
2386:           .collection('projects')
2387:           .doc('p3-close')
2388:           .update({ state: 'closed', updatedAt: new Date() }),
2389:       );
2390:     });
2391: 
2392:     test('customer cannot move awaiting_verification â†’ paid via REST', async () => {
2393:       const shopId = 'shop_1';
2394:       const uid = `cust-${shopId}-uid`;
2395:       await seedCustomerProject(shopId, 'p3-av-paid', 'awaiting_verification');
2396:       const db = ctxAsCustomer(shopId, uid).firestore();
2397:       await assertFails(
2398:         db
2399:           .collection('shops')
2400:           .doc(shopId)
2401:           .collection('projects')
2402:           .doc('p3-av-paid')
2403:           .update({
2404:             state: 'paid',
2405:             amountReceivedByShop: 15000,
2406:             updatedAt: new Date(),
2407:           }),
2408:       );
2409:     });
2410: 
2411:     test('customer cannot mutate amountReceivedByShop via REST', async () => {
2412:       const shopId = 'shop_1';
2413:       const uid = `cust-${shopId}-uid`;
2414:       await seedCustomerProject(shopId, 'p3-arc', 'committed');
2415:       const db = ctxAsCustomer(shopId, uid).firestore();
2416:       await assertFails(
2417:         db
2418:           .collection('shops')
2419:           .doc(shopId)
2420:           .collection('projects')
2421:           .doc('p3-arc')
2422:           .update({ amountReceivedByShop: 15000, updatedAt: new Date() }),
2423:       );
2424:     });
2425: 
2426:     test('customer cannot mutate paidAt via REST', async () => {
2427:       const shopId = 'shop_1';
2428:       const uid = `cust-${shopId}-uid`;
2429:       await seedCustomerProject(shopId, 'p3-pa', 'committed');
2430:       const db = ctxAsCustomer(shopId, uid).firestore();
2431:       await assertFails(
2432:         db
2433:           .collection('shops')
2434:           .doc(shopId)
2435:           .collection('projects')
2436:           .doc('p3-pa')
2437:           .update({ paidAt: new Date(), updatedAt: new Date() }),
2438:       );
2439:     });
2440: 
2441:     test('customer CAN move committed â†’ awaiting_verification (UPI claim)',
2442:         async () => {
2443:       const shopId = 'shop_1';
2444:       const uid = `cust-${shopId}-uid`;
2445:       await seedCustomerProject(shopId, 'p3-upi', 'committed');
2446:       const db = ctxAsCustomer(shopId, uid).firestore();
2447:       await assertSucceeds(
2448:         db
2449:           .collection('shops')
2450:           .doc(shopId)
2451:           .collection('projects')
2452:           .doc('p3-upi')
2453:           .update({
2454:             state: 'awaiting_verification',
2455:             paymentMethod: 'upi',
2456:             customerVpa: 'sunita@okicici',
2457:             updatedAt: new Date(),
2458:           }),
2459:       );
2460:     });
2461: 
2462:     test('customer COD: paymentMethod-only update succeeds while in committed',
2463:         async () => {
2464:       const shopId = 'shop_1';
2465:       const uid = `cust-${shopId}-uid`;
2466:       await seedCustomerProject(shopId, 'p3-cod', 'committed');
2467:       const db = ctxAsCustomer(shopId, uid).firestore();
2468:       await assertSucceeds(
2469:         db
2470:           .collection('shops')
2471:           .doc(shopId)
2472:           .collection('projects')
2473:           .doc('p3-cod')
2474:           .update({ paymentMethod: 'cod', updatedAt: new Date() }),
2475:       );
2476:     });
2477: 
2478:     test('customer COD: paymentMethod="upi" same-state write is REJECTED',
2479:         async () => {
2480:       // The same-state COD branch only allows paymentMethod == 'cod'. A
2481:       // customer cannot self-tag UPI without going through the
2482:       // committed â†’ awaiting_verification transition.
2483:       const shopId = 'shop_1';
2484:       const uid = `cust-${shopId}-uid`;
2485:       await seedCustomerProject(shopId, 'p3-cod-upi', 'committed');
2486:       const db = ctxAsCustomer(shopId, uid).firestore();
2487:       await assertFails(
2488:         db
2489:           .collection('shops')
2490:           .doc(shopId)
2491:           .collection('projects')
2492:           .doc('p3-cod-upi')
2493:           .update({ paymentMethod: 'upi', updatedAt: new Date() }),
2494:       );
2495:     });
2496: 
2497:     test('customer COD same-state write REJECTED on paid project', async () => {
2498:       const shopId = 'shop_1';
2499:       const uid = `cust-${shopId}-uid`;
2500:       await seedCustomerProject(shopId, 'p3-cod-paid', 'paid', {
2501:         amountReceivedByShop: 15000,
2502:         paymentMethod: 'cash',
2503:       });
2504:       const db = ctxAsCustomer(shopId, uid).firestore();
2505:       await assertFails(
2506:         db
2507:           .collection('shops')
2508:           .doc(shopId)
2509:           .collection('projects')
2510:           .doc('p3-cod-paid')
2511:           .update({ paymentMethod: 'cod', updatedAt: new Date() }),
2512:       );
2513:     });
2514: 
2515:     // ----- Price acceptance: explicit source-state branch -----
2516: 
2517:     test('customer price acceptance: draft â†’ negotiating succeeds', async () => {
2518:       const shopId = 'shop_1';
2519:       const uid = `cust-${shopId}-uid`;
2520:       await seedCustomerProject(shopId, 'p3-price-draft', 'draft');
2521:       const db = ctxAsCustomer(shopId, uid).firestore();
2522:       await assertSucceeds(
2523:         db
2524:           .collection('shops')
2525:           .doc(shopId)
2526:           .collection('projects')
2527:           .doc('p3-price-draft')
2528:           .update({
2529:             state: 'negotiating',
2530:             lineItems: [
2531:               { lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 14000, finalPrice: 14000 },
2532:             ],
2533:             totalAmount: 14000,
2534:             updatedAt: new Date(),
2535:           }),
2536:       );
2537:     });
2538: 
2539:     test('customer price acceptance: negotiating â†’ negotiating (re-propose) succeeds',
2540:         async () => {
2541:       const shopId = 'shop_1';
2542:       const uid = `cust-${shopId}-uid`;
2543:       await seedCustomerProject(shopId, 'p3-price-neg', 'negotiating');
2544:       const db = ctxAsCustomer(shopId, uid).firestore();
2545:       await assertSucceeds(
2546:         db
2547:           .collection('shops')
2548:           .doc(shopId)
2549:           .collection('projects')
2550:           .doc('p3-price-neg')
2551:           .update({
2552:             state: 'negotiating',
2553:             lineItems: [
2554:               { lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 14000, finalPrice: 13500 },
2555:             ],
2556:             totalAmount: 13500,
2557:             updatedAt: new Date(),
2558:           }),
2559:       );
2560:     });
2561: 
2562:     test('customer price acceptance: committed â†’ negotiating REJECTED', async () => {
2563:       const shopId = 'shop_1';
2564:       const uid = `cust-${shopId}-uid`;
2565:       await seedCustomerProject(shopId, 'p3-price-committed', 'committed');
2566:       const db = ctxAsCustomer(shopId, uid).firestore();
2567:       await assertFails(
2568:         db
2569:           .collection('shops')
2570:           .doc(shopId)
2571:           .collection('projects')
2572:           .doc('p3-price-committed')
2573:           .update({
2574:             state: 'negotiating',
2575:             lineItems: [
2576:               { lineItemId: 'li-1', skuId: 'sku-1', quantity: 1, unitPriceInr: 1000 },
2577:             ],
2578:             totalAmount: 1000,
2579:             updatedAt: new Date(),
2580:           }),
2581:       );
2582:     });
2583: 
2584:     // ----- customerVpa scoping: write only with the awaiting_verification move -----
2585: 
2586:     test('customer cannot mutate customerVpa same-state on paid project',
2587:         async () => {
2588:       const shopId = 'shop_1';
2589:       const uid = `cust-${shopId}-uid`;
2590:       await seedCustomerProject(shopId, 'p3-vpa-paid', 'paid', {
2591:         amountReceivedByShop: 15000,
2592:         paymentMethod: 'cash',
2593:       });
2594:       const db = ctxAsCustomer(shopId, uid).firestore();
2595:       await assertFails(
2596:         db
2597:           .collection('shops')
2598:           .doc(shopId)
2599:           .collection('projects')
2600:           .doc('p3-vpa-paid')
2601:           .update({ customerVpa: 'attacker@okhdfc', updatedAt: new Date() }),
2602:       );
2603:     });
2604: 
2605:     test('customer cannot mutate customerVpa same-state on committed project',
2606:         async () => {
2607:       const shopId = 'shop_1';
2608:       const uid = `cust-${shopId}-uid`;
2609:       await seedCustomerProject(shopId, 'p3-vpa-committed', 'committed');
2610:       const db = ctxAsCustomer(shopId, uid).firestore();
2611:       await assertFails(
2612:         db
2613:           .collection('shops')
2614:           .doc(shopId)
2615:           .collection('projects')
2616:           .doc('p3-vpa-committed')
2617:           .update({ customerVpa: 'sunita@okicici', updatedAt: new Date() }),
2618:       );
2619:     });
2620: 
2621:     // ----- Branch-isolation: each target's allowlist is narrow -----
2622: 
2623:     test('committed â†’ awaiting_verification cannot mutate lineItems', async () => {
2624:       const shopId = 'shop_1';
2625:       const uid = `cust-${shopId}-uid`;
2626:       await seedCustomerProject(shopId, 'p3-av-li', 'committed');
2627:       const db = ctxAsCustomer(shopId, uid).firestore();
2628:       await assertFails(
2629:         db
2630:           .collection('shops')
2631:           .doc(shopId)
2632:           .collection('projects')
2633:           .doc('p3-av-li')
2634:           .update({
2635:             state: 'awaiting_verification',
2636:             paymentMethod: 'upi',
2637:             customerVpa: 'sunita@okicici',
2638:             // smuggled â€” must trip the hasOnly check
2639:             lineItems: [{ lineItemId: 'l1', skuId: 's1', quantity: 1, unitPriceInr: 1 }],
2640:             updatedAt: new Date(),
2641:           }),
2642:       );
2643:     });
2644: 
2645:     test('committed â†’ awaiting_verification cannot mutate totalAmount', async () => {
2646:       const shopId = 'shop_1';
2647:       const uid = `cust-${shopId}-uid`;
2648:       await seedCustomerProject(shopId, 'p3-av-total', 'committed');
2649:       const db = ctxAsCustomer(shopId, uid).firestore();
2650:       await assertFails(
2651:         db
2652:           .collection('shops')
2653:           .doc(shopId)
2654:           .collection('projects')
2655:           .doc('p3-av-total')
2656:           .update({
2657:             state: 'awaiting_verification',
2658:             paymentMethod: 'upi',
2659:             totalAmount: 100, // smuggled
2660:             updatedAt: new Date(),
2661:           }),
2662:       );
2663:     });
2664: 
2665:     test('committed â†’ awaiting_verification SUCCEEDS with paymentMethod + customerVpa only',
2666:         async () => {
2667:       const shopId = 'shop_1';
2668:       const uid = `cust-${shopId}-uid`;
2669:       await seedCustomerProject(shopId, 'p3-av-min', 'committed');
2670:       const db = ctxAsCustomer(shopId, uid).firestore();
2671:       await assertSucceeds(
2672:         db
2673:           .collection('shops')
2674:           .doc(shopId)
2675:           .collection('projects')
2676:           .doc('p3-av-min')
2677:           .update({
2678:             state: 'awaiting_verification',
2679:             paymentMethod: 'upi',
2680:             customerVpa: 'sunita@okicici',
2681:             updatedAt: new Date(),
2682:           }),
2683:       );
2684:     });
2685: 
2686:     test('committed â†’ awaiting_verification REJECTED if paymentMethod is cod',
2687:         async () => {
2688:       const shopId = 'shop_1';
2689:       const uid = `cust-${shopId}-uid`;
2690:       await seedCustomerProject(shopId, 'p3-av-cod', 'committed');
2691:       const db = ctxAsCustomer(shopId, uid).firestore();
2692:       await assertFails(
2693:         db
2694:           .collection('shops')
2695:           .doc(shopId)
2696:           .collection('projects')
2697:           .doc('p3-av-cod')
2698:           .update({
2699:             state: 'awaiting_verification',
2700:             paymentMethod: 'cod',
2701:             updatedAt: new Date(),
2702:           }),
2703:       );
2704:     });
2705: 
2706:     test('draft â†’ committed cannot mutate paymentMethod', async () => {
2707:       const shopId = 'shop_1';
2708:       const uid = `cust-${shopId}-uid`;
2709:       await seedCustomerProject(shopId, 'p3-c-pm', 'draft');
2710:       const db = ctxAsCustomer(shopId, uid).firestore();
2711:       await assertFails(
2712:         db
2713:           .collection('shops')
2714:           .doc(shopId)
2715:           .collection('projects')
2716:           .doc('p3-c-pm')
2717:           .update({
2718:             state: 'committed',
2719:             totalAmount: 15000,
2720:             customerPhone: '+919876543210',
2721:             paymentMethod: 'upi', // smuggled â€” not in commit branch allowlist
2722:             updatedAt: new Date(),
2723:           }),
2724:       );
2725:     });
2726: 
2727:     test('draft â†’ committed cannot mutate customerVpa', async () => {
2728:       const shopId = 'shop_1';
2729:       const uid = `cust-${shopId}-uid`;
2730:       await seedCustomerProject(shopId, 'p3-c-vpa', 'draft');
2731:       const db = ctxAsCustomer(shopId, uid).firestore();
2732:       await assertFails(
2733:         db
2734:           .collection('shops')
2735:           .doc(shopId)
2736:           .collection('projects')
2737:           .doc('p3-c-vpa')
2738:           .update({
2739:             state: 'committed',
2740:             totalAmount: 15000,
2741:             customerVpa: 'sunita@okicici', // smuggled
2742:             updatedAt: new Date(),
2743:           }),
2744:       );
2745:     });
2746: 
2747:     test('draft â†’ committed cannot mutate lineItems (server-authoritative on commit)',
2748:         async () => {
2749:       const shopId = 'shop_1';
2750:       const uid = `cust-${shopId}-uid`;
2751:       await seedCustomerProject(shopId, 'p3-c-li', 'draft');
2752:       const db = ctxAsCustomer(shopId, uid).firestore();
2753:       await assertFails(
2754:         db
2755:           .collection('shops')
2756:           .doc(shopId)
2757:           .collection('projects')
2758:           .doc('p3-c-li')
2759:           .update({
2760:             state: 'committed',
2761:             lineItems: [{ lineItemId: 'l1', skuId: 's1', quantity: 1, unitPriceInr: 1 }],
2762:             totalAmount: 1,
2763:             customerPhone: '+919876543210',
2764:             updatedAt: new Date(),
2765:           }),
2766:       );
2767:     });
2768: 
2769:     test('draft â†’ committed SUCCEEDS with the commit-branch allowlist exactly',
2770:         async () => {
2771:       const shopId = 'shop_1';
2772:       const uid = `cust-${shopId}-uid`;
2773:       await seedCustomerProject(shopId, 'p3-c-ok', 'draft');
2774:       const db = ctxAsCustomer(shopId, uid).firestore();
2775:       await assertSucceeds(
2776:         db
2777:           .collection('shops')
2778:           .doc(shopId)
2779:           .collection('projects')
2780:           .doc('p3-c-ok')
2781:           .update({
2782:             state: 'committed',
2783:             totalAmount: 15000,
2784:             customerPhone: '+919876543210',
2785:             customerDisplayName: 'Sunita',
2786:             committedAt: new Date(),
2787:             updatedAt: new Date(),
2788:           }),
2789:       );
2790:     });
2791: 
2792:     test('committed â†’ cancelled cannot mutate lineItems', async () => {
2793:       const shopId = 'shop_1';
2794:       const uid = `cust-${shopId}-uid`;
2795:       // Seed a non-empty lineItems so the smuggled update is a real diff.
2796:       await seedCustomerProject(shopId, 'p3-x-li', 'committed', {
2797:         lineItems: [{ lineItemId: 'l0', skuId: 's0', quantity: 1, unitPriceInr: 1000 }],
2798:       });
2799:       const db = ctxAsCustomer(shopId, uid).firestore();
2800:       await assertFails(
2801:         db
2802:           .collection('shops')
2803:           .doc(shopId)
2804:           .collection('projects')
2805:           .doc('p3-x-li')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content tools'"\\src\\cross_tenant_integrity.test.ts | ForEach-Object { "'$i++; if($i -ge 370 -and $i -le 780){ '"'{0,4}: {1}' -f "'$i, $_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
 370: 
 371: describe('Cross-tenant integrity (rules.test)', () => {
 372:   // ---- AC #5: cross-tenant READ rejection ----
 373: 
 374:   describe('shop_1 operator â†’ shop_0 reads', () => {
 375:     test.each(PRIVATE_SUB_COLLECTIONS)(
 376:       'shop_1 operator cannot read /shops/shop_0/%s (private)',
 377:       async (collection) => {
 378:         const db = ctxAsShopOperator('shop_1').firestore();
 379:         await assertFails(
 380:           db.collection('shops').doc('shop_0').collection(collection).get(),
 381:         );
 382:       },
 383:     );
 384: 
 385:     test.each(PUBLIC_SUB_COLLECTIONS)(
 386:       'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
 387:       async (collection) => {
 388:         // Theme + feature-flag mirrors are intentionally signed-in-readable
 389:         // so the marketing site and customer apps can render any shop's
 390:         // branding without per-shop auth. Cross-tenant READ here is design,
 391:         // not a leak â€” write paths remain shop-scoped (see operator write
 392:         // rejection tests below).
 393:         const db = ctxAsShopOperator('shop_1').firestore();
 394:         await assertSucceeds(
 395:           db.collection('shops').doc('shop_0').collection(collection).get(),
 396:         );
 397:       },
 398:     );
 399: 
 400:     test('shop_1 operator CAN read /shops/shop_0 doc (public by design)',
 401:       async () => {
 402:         // The shop doc itself (brandName, ownerUid, lifecycle) is public
 403:         // for marketing site discovery. PII lives under shop-scoped
 404:         // sub-collections (customers/, customer_memory/, udhaarLedger/)
 405:         // which are tenant-private â€” see PRIVATE_SUB_COLLECTIONS tests.
 406:         const db = ctxAsShopOperator('shop_1').firestore();
 407:         await assertSucceeds(db.collection('shops').doc('shop_0').get());
 408:       },
 409:     );
 410:   });
 411: 
 412:   // ---- AC #6: cross-tenant WRITE rejection ----
 413: 
 414:   describe('shop_1 operator â†’ shop_0 writes', () => {
 415:     test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
 416:       const db = ctxAsShopOperator('shop_1').firestore();
 417:       await assertFails(
 418:         db
 419:           .collection('shops')
 420:           .doc('shop_0')
 421:           .collection('udhaarLedger')
 422:           .add({
 423:             shopId: 'shop_0',
 424:             customerId: 'malicious',
 425:             recordedAmount: 999,
 426:             runningBalance: 999,
 427:           }),
 428:       );
 429:     });
 430: 
 431:     test('shop_1 operator cannot update shop_0/theme/current', async () => {
 432:       const db = ctxAsShopOperator('shop_1').firestore();
 433:       await assertFails(
 434:         db
 435:           .collection('shops')
 436:           .doc('shop_0')
 437:           .collection('theme')
 438:           .doc('current')
 439:           .update({ primaryColor: '#FF0000' }),
 440:       );
 441:     });
 442:   });
 443: 
 444:   // ---- Sanity: same-shop reads/writes succeed (no false positives) ----
 445: 
 446:   describe('shop_1 operator â†’ shop_1 reads (must succeed)', () => {
 447:     test('shop_1 operator can read /shops/shop_1', async () => {
 448:       const db = ctxAsShopOperator('shop_1').firestore();
 449:       await assertSucceeds(db.collection('shops').doc('shop_1').get());
 450:     });
 451: 
 452:     test('shop_1 operator can read /shops/shop_1/theme/current', async () => {
 453:       const db = ctxAsShopOperator('shop_1').firestore();
 454:       await assertSucceeds(
 455:         db
 456:           .collection('shops')
 457:           .doc('shop_1')
 458:           .collection('theme')
 459:           .doc('current')
 460:           .get(),
 461:       );
 462:     });
 463:   });
 464: 
 465:   // ---- AC #7: udhaar forbidden vocabulary (ADR-010) ----
 466: 
 467:   describe('udhaar ledger forbidden vocabulary (ADR-010)', () => {
 468:     const FORBIDDEN_FIELDS = [
 469:       'interest',
 470:       'interestRate',
 471:       'overdueFee',
 472:       'dueDate',
 473:       'lendingTerms',
 474:       'borrowerObligation',
 475:       'defaultStatus',
 476:       'collectionAttempt',
 477:     ];
 478: 
 479:     test.each(FORBIDDEN_FIELDS)(
 480:       'rejects udhaar write containing forbidden field: %s',
 481:       async (forbiddenField) => {
 482:         const db = ctxAsShopOperator('shop_1').firestore();
 483:         await assertFails(
 484:           db
 485:             .collection('shops')
 486:             .doc('shop_1')
 487:             .collection('udhaarLedger')
 488:             .add({
 489:               shopId: 'shop_1',
 490:               customerId: 'cust-1',
 491:               recordedAmount: 10000,
 492:               runningBalance: 10000,
 493:               [forbiddenField]: 'malicious-value',
 494:             }),
 495:         );
 496:       },
 497:     );
 498: 
 499:     test('allows udhaar write with only permitted fields', async () => {
 500:       const db = ctxAsShopOperator('shop_1').firestore();
 501:       await assertSucceeds(
 502:         db
 503:           .collection('shops')
 504:           .doc('shop_1')
 505:           .collection('udhaarLedger')
 506:           .add({
 507:             shopId: 'shop_1',
 508:             customerId: 'cust-1',
 509:             recordedAmount: 5000,
 510:             runningBalance: 5000,
 511:             acknowledgedAt: new Date(),
 512:             partialPaymentReferences: [],
 513:           }),
 514:       );
 515:     });
 516:   });
 517: 
 518:   // ---- Default deny ----
 519: 
 520:   describe('catch-all default deny', () => {
 521:     test('unknown top-level collection is denied for any user', async () => {
 522:       const db = ctxAsShopOperator('shop_1').firestore();
 523:       await assertFails(db.collection('martian_data').doc('any').get());
 524:     });
 525: 
 526:     test('unauthenticated user cannot read any shop', async () => {
 527:       const db = testEnv.unauthenticatedContext().firestore();
 528:       await assertFails(db.collection('shops').doc('shop_1').get());
 529:     });
 530:   });
 531: 
 532:   // -------------------------------------------------------------------------
 533:   // SAD v1.0.4 ADR-013 â€” Shop lifecycle write-freeze (R16 / DPDP Act)
 534:   // -------------------------------------------------------------------------
 535: 
 536:   describe('shop lifecycle write-freeze (ADR-013)', () => {
 537:     test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
 538:       'shopLifecycle=%s rejects operator writes to udhaarLedger',
 539:       async (lifecycle) => {
 540:         await setShopLifecycle('shop_1', lifecycle);
 541:         const db = ctxAsShopOperator('shop_1').firestore();
 542: 
 543:         await assertFails(
 544:           db
 545:             .collection('shops')
 546:             .doc('shop_1')
 547:             .collection('udhaarLedger')
 548:             .add({
 549:               shopId: 'shop_1',
 550:               customerId: 'cust-1',
 551:               recordedAmount: 5000,
 552:               runningBalance: 5000,
 553:             }),
 554:         );
 555:       },
 556:     );
 557: 
 558:     test('shopLifecycle=active allows operator writes to udhaarLedger', async () => {
 559:       // Sanity: with active state, same write succeeds (no false positive)
 560:       const db = ctxAsShopOperator('shop_1').firestore();
 561:       await assertSucceeds(
 562:         db
 563:           .collection('shops')
 564:           .doc('shop_1')
 565:           .collection('udhaarLedger')
 566:           .add({
 567:             shopId: 'shop_1',
 568:             customerId: 'cust-1',
 569:             recordedAmount: 5000,
 570:             runningBalance: 5000,
 571:           }),
 572:       );
 573:     });
 574: 
 575:     test('shopLifecycle=deactivating rejects theme/current writes', async () => {
 576:       await setShopLifecycle('shop_1', 'deactivating');
 577:       const db = ctxAsShopOperator('shop_1').firestore();
 578: 
 579:       await assertFails(
 580:         db
 581:           .collection('shops')
 582:           .doc('shop_1')
 583:           .collection('theme')
 584:           .doc('current')
 585:           .update({ primaryColor: '#FF0000' }),
 586:       );
 587:     });
 588: 
 589:     test('shopLifecycle=deactivating still allows reads (DPDP retention window)', async () => {
 590:       await setShopLifecycle('shop_1', 'deactivating');
 591:       const db = ctxAsShopOperator('shop_1').firestore();
 592: 
 593:       await assertSucceeds(db.collection('shops').doc('shop_1').get());
 594:     });
 595:   });
 596: 
 597:   // -------------------------------------------------------------------------
 598:   // PRD I6.12 AC #5(b) + #5(c) + #6 â€” partition-discipline rule enforcement
 599:   // -------------------------------------------------------------------------
 600:   //
 601:   // These tests verify that the Firestore security rule layer (not just the
 602:   // Dart type system) rejects cross-partition writes. This is critical
 603:   // because a malicious customer_app build could bypass the Dart sealed-union
 604:   // partition and write raw Maps directly to Firestore â€” the rule layer is
 605:   // the last line of defense.
 606:   //
 607:   // Added in Sprint 2.3 cleanup per code review finding Agent B ðŸŸ¡ #4.
 608:   // Note: the v1 firestore.rules does NOT yet have Project/ChatThread/
 609:   // UdhaarLedger sub-collection rules because those stories land in Sprint
 610:   // 4+ (C3.1, P2.4, P2.5). These tests use the existing `udhaarLedger`
 611:   // sub-collection as the partition test surface because it's the only
 612:   // rule that ships with Sprint 1 and has forbidden-vocabulary discipline.
 613:   // Sprint 4+ will add Project + ChatThread partition tests when those
 614:   // rules exist.
 615: 
 616:   describe('partition discipline at rule layer (PRD I6.12 AC #5(b)/#6)', () => {
 617:     test(
 618:       'udhaar forbidden-field write is rejected at rule layer even from ' +
 619:         'authenticated operator (PRD I6.12 AC #6 + ADR-010)',
 620:       async () => {
 621:         const db = ctxAsShopOperator('shop_1').firestore();
 622:         // Walk through every forbidden field individually â€” confirms that
 623:         // the rule's hasForbiddenUdhaarFields() helper is exhaustive AND
 624:         // that the rule layer rejects regardless of the operator's tier.
 625:         // This is the multi-day offline replay invariant: even if a
 626:         // compromised client construction bypasses the Dart partition
 627:         // patches and builds a raw Map with forbidden fields, the rule
 628:         // layer blocks it.
 629:         for (const field of [
 630:           'interest',
 631:           'interestRate',
 632:           'overdueFee',
 633:           'dueDate',
 634:           'lendingTerms',
 635:           'borrowerObligation',
 636:           'defaultStatus',
 637:           'collectionAttempt',
 638:         ]) {
 639:           await assertFails(
 640:             db
 641:               .collection('shops')
 642:               .doc('shop_1')
 643:               .collection('udhaarLedger')
 644:               .add({
 645:                 shopId: 'shop_1',
 646:                 customerId: 'cust-1',
 647:                 recordedAmount: 1000,
 648:                 runningBalance: 1000,
 649:                 [field]: 'any-value',
 650:               }),
 651:           );
 652:         }
 653:       },
 654:     );
 655: 
 656:     test(
 657:       'udhaar operator write with only allowed fields succeeds ' +
 658:         '(no false positives)',
 659:       async () => {
 660:         const db = ctxAsShopOperator('shop_1').firestore();
 661:         await assertSucceeds(
 662:           db
 663:             .collection('shops')
 664:             .doc('shop_1')
 665:             .collection('udhaarLedger')
 666:             .add({
 667:               shopId: 'shop_1',
 668:               customerId: 'cust-1',
 669:               recordedAmount: 10000,
 670:               runningBalance: 7500,
 671:               acknowledgedAt: new Date(),
 672:               partialPaymentReferences: ['txn-1', 'txn-2'],
 673:               // SAD v1.0.4 RBI guardrail fields (not forbidden)
 674:               reminderOptInByBhaiya: true,
 675:               reminderCountLifetime: 1,
 676:               reminderCadenceDays: 14,
 677:             }),
 678:         );
 679:       },
 680:     );
 681: 
 682:     test(
 683:       'customer cannot write to udhaarLedger at all (ADR-010 ' +
 684:         'shopkeeper-initiated only)',
 685:       async () => {
 686:         const db = ctxAsCustomer('shop_1').firestore();
 687:         await assertFails(
 688:           db
 689:             .collection('shops')
 690:             .doc('shop_1')
 691:             .collection('udhaarLedger')
 692:             .add({
 693:               shopId: 'shop_1',
 694:               customerId: 'cust-1',
 695:               recordedAmount: 5000,
 696:               runningBalance: 5000,
 697:             }),
 698:         );
 699:       },
 700:     );
 701: 
 702:     test(
 703:       'theme/current writes are operator-only (customer partition rejection)',
 704:       async () => {
 705:         const db = ctxAsCustomer('shop_1').firestore();
 706:         await assertFails(
 707:           db
 708:             .collection('shops')
 709:             .doc('shop_1')
 710:             .collection('theme')
 711:             .doc('current')
 712:             .update({ primaryColor: '#FFFFFF' }),
 713:         );
 714:       },
 715:     );
 716:   });
 717: 
 718:   // -------------------------------------------------------------------------
 719:   // SAD v1.0.4 Â§5 feedback sub-collection (S4.17 NPS + burnout)
 720:   // -------------------------------------------------------------------------
 721: 
 722:   // -------------------------------------------------------------------------
 723:   // Â§15.1.B Triple Zero invariant â€” server-side rule enforcement
 724:   // -------------------------------------------------------------------------
 725: 
 726:   describe('Triple Zero invariant at project close (Â§15.1.B)', () => {
 727:     async function seedProjectInDelivering(
 728:       shopId: string,
 729:       projectId: string,
 730:       totalAmount: number,
 731:       amountReceivedByShop: number,
 732:     ): Promise<void> {
 733:       await testEnv.withSecurityRulesDisabled(async (ctx) => {
 734:         await ctx
 735:           .firestore()
 736:           .collection('shops')
 737:           .doc(shopId)
 738:           .collection('projects')
 739:           .doc(projectId)
 740:           .set({
 741:             shopId,
 742:             projectId,
 743:             customerId: `cust-${shopId}-uid`,
 744:             customerUid: `cust-${shopId}-uid`,
 745:             state: 'delivering',
 746:             totalAmount,
 747:             amountReceivedByShop,
 748:             lineItems: [],
 749:             createdAt: new Date(),
 750:           });
 751:       });
 752:     }
 753: 
 754:     test('operator close with matched Triple Zero succeeds', async () => {
 755:       await seedProjectInDelivering('shop_1', 'p-tz-ok', 25000, 25000);
 756:       const db = ctxAsShopOperator('shop_1').firestore();
 757:       await assertSucceeds(
 758:         db
 759:           .collection('shops')
 760:           .doc('shop_1')
 761:           .collection('projects')
 762:           .doc('p-tz-ok')
 763:           .update({ state: 'closed', updatedAt: new Date() }),
 764:       );
 765:     });
 766: 
 767:     test('operator close with mismatched amounts is REJECTED', async () => {
 768:       await seedProjectInDelivering('shop_1', 'p-tz-bad', 25000, 24000);
 769:       const db = ctxAsShopOperator('shop_1').firestore();
 770:       // The threat model: a REST client bypassing the Dart typed patches
 771:       // tries to close while the shop received less than totalAmount.
 772:       // Dart-side `Project.zeroCommissionSatisfied` would catch this in
 773:       // the in-process patch path; this assertion proves the rule layer
 774:       // catches it independently.
 775:       await assertFails(
 776:         db
 777:           .collection('shops')
 778:           .doc('shop_1')
 779:           .collection('projects')
 780:           .doc('p-tz-bad')

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"collection\\('projects'\\)|collection\\(\"projects\"\\)|projects\\)\" apps packages -g \"*.dart\"" in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:19:03.795031Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
packages\lib_core\test\cross_tenant_integrity_test.dart:298:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:300:            .collection('projects')
packages\lib_core\test\cross_tenant_integrity_test.dart:319:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:321:            .collection('projects')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:32:          .collection('shops')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:34:          .collection('featureFlags')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:168:            .collection('shops')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:170:            .collection('wrongPath')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:102:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:104:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:106:            .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:131:                .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:133:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:135:                .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:188:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:190:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:192:            .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:233:                .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:235:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:237:                .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:309:                .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:311:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:313:                .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:351:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:353:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:355:            .collection('messages');
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:415:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:417:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:419:            .collection('messages');
packages\lib_core\test\repositories\customer_memory_repo_test.dart:113:          .collection('shops')
packages\lib_core\test\repositories\customer_memory_repo_test.dart:115:          .collection('customer_memory')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:261:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:263:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:306:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:308:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:321:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:325:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:358:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:360:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:377:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:379:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:406:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:408:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:421:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:423:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:449:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:451:          .collection('customers')
packages\lib_core\test\repositories\sprint3_repos_test.dart:83:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:85:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:135:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:137:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:225:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:227:          .collection('inventory')
packages\lib_core\test\repositories\sprint3_repos_test.dart:404:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
packages\lib_core\test\repositories\project_repo_test.dart:34:        firestore.collection('shops').doc(shopId).collection('projects');
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:48:      .collection('shops')
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:50:      .collection('projects')
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:116:          .collection('shops')
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:118:          .collection('projects')
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:180:        .collection('shops')
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:182:        .collection('featureFlags')
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:376:        .collection('system')
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:378:        .collection('shops')
apps\customer_app\test\features\project\payment_controller_test.dart:35:        firestore.collection('shops').doc(_shopId).collection('projects');
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:57:        .collection('shops')
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59:        .collection('chatThreads')
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:61:        .collection('messages');
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:47:            .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:49:            .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:220:                    .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:222:                    .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:314:                .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:316:                .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:389:          .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:391:          .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:408:          .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:410:          .collection('voice_notes')
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:83:        .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:85:        .collection('feedback')
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:28:          .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:30:          .collection('telemetry')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:37:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:54:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:56:      .collection('projects')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:66:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:68:      .collection('udhaar')
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:35:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:37:      .collection('projects')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:30:      .collection('shops')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:32:      .collection('projects')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:51:      .collection('shops')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:53:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:45:      .collection('shops')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:47:      .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:68:      .collection('shops')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:70:      .collection('inventory')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:375:        .collection('shops')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:377:        .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:32:      .collection('shops')
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:34:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:245:                .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:247:                .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:249:                .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:264:                .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:266:                .collection('projects')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:118:    final messageId = firestore.collection('_').doc().id;
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:141:          .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:143:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:145:          .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:186:    final messageId = firestore.collection('_').doc().id;
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:209:          .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:211:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:213:          .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:251:        .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:253:        .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:255:        .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:285:        .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:287:        .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:289:        .collection('messages')
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:300:          .collection('shops')
packages\lib_core\lib\src\repositories\voice_note_repo.dart:60:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\voice_note_repo.dart:61:      .collection('shops')
packages\lib_core\lib\src\repositories\voice_note_repo.dart:63:      .collection('voiceNotes');
packages\lib_core\lib\src\repositories\voice_note_repo.dart:70:      final snap = await _collection().doc(voiceNoteId).get();
packages\lib_core\lib\src\repositories\voice_note_repo.dart:98:      final snap = await _collection()
packages\lib_core\lib\src\repositories\voice_note_repo.dart:135:      await _collection().doc(voiceNote.voiceNoteId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\voice_note_repo.dart:161:      final snap = await _collection()
apps\shopkeeper_app\lib\app.dart:22:        .collection('shops')
apps\shopkeeper_app\lib\app.dart:24:        .collection('theme')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:35:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:36:      .collection('shops')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:38:      .collection('udhaarLedger');
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:41:    final snap = await _collection().doc(ledgerId).get();
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:49:  Stream<List<UdhaarLedger>> watchByCustomer(String customerId) => _collection()
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:68:    final ledgerRef = _collection().doc();
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:70:        .collection('shops')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:72:        .collection('projects')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:117:    final ref = _collection().doc(ledgerId);
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:140:      final paymentId = _firestore.collection('_').doc().id;
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:176:    await _collection().doc(ledgerId).set(map, SetOptions(merge: true));
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:82:            .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:84:            .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:330:          .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:332:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:448:                  .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:450:                  .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:489:        .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:491:        .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:591:          .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:593:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:643:        .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:645:        .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:656:          .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:658:          .collection('theme')
packages\lib_core\lib\src\repositories\shop_repo.dart:35:  CollectionReference<Map<String, dynamic>> _collection() =>
packages\lib_core\lib\src\repositories\shop_repo.dart:36:      _firestore.collection('shops');
packages\lib_core\lib\src\repositories\shop_repo.dart:45:      final snap = await _collection().doc(shopId).get();
packages\lib_core\lib\src\repositories\shop_repo.dart:67:      _collection().doc(shopId).snapshots().map((snap) {
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:267:          .collection('shops')
packages\lib_core\lib\src\repositories\project_repo.dart:79:      .collection('shops')
packages\lib_core\lib\src\repositories\project_repo.dart:81:      .collection('projects');
packages\lib_core\lib\src\repositories\project_repo.dart:471:    final projectId = _firestore.collection('_').doc().id;
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:57:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:59:      .collection('customer_memory')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:86:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:88:      .collection('projects')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:110:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:114:      .collection('messages')
packages\lib_core\lib\src\repositories\operator_repo.dart:49:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\operator_repo.dart:50:      .collection('shops')
packages\lib_core\lib\src\repositories\operator_repo.dart:52:      .collection('operators');
packages\lib_core\lib\src\repositories\operator_repo.dart:57:      final snap = await _collection().doc(uid).get();
packages\lib_core\lib\src\repositories\operator_repo.dart:76:      _collection().doc(uid).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\operator_repo.dart:91:      final snap = await _collection().get();
packages\lib_core\lib\src\repositories\operator_repo.dart:115:      await _collection().doc(operator.uid).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\operator_repo.dart:135:      await _collection().doc(uid).set(
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:55:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:56:      .collection('shops')
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:58:      .collection('inventory');
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:78:      final snap = await _collection().doc(skuId).get();
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:98:      _collection().doc(skuId).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:136:      final snap = await _collection()
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:168:      final snap = await _collection().get();
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:192:      await _collection().doc(sku.skuId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:211:      await _collection().doc(skuId).set(
packages\lib_core\lib\src\repositories\customer_repo.dart:41:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\customer_repo.dart:42:      .collection('shops')
packages\lib_core\lib\src\repositories\customer_repo.dart:44:      .collection('customers');
packages\lib_core\lib\src\repositories\customer_repo.dart:51:    final snap = await _collection().doc(uid).get();
packages\lib_core\lib\src\repositories\customer_repo.dart:60:      _collection().doc(uid).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\customer_repo.dart:85:    final ref = _collection().doc(uid);
packages\lib_core\lib\src\repositories\customer_repo.dart:110:    await _collection().doc(uid).set(
packages\lib_core\lib\src\repositories\customer_repo.dart:131:    await _collection().doc(uid).set(
apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:43:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:45:      .collection('projects')
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:57:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:58:      .collection('shops')
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:60:      .collection('customer_memory');
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:67:    final snap = await _collection().doc(customerUid).get();
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:77:      _collection().doc(customerUid).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:127:    await _collection().doc(customerUid).set(
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:52:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:53:      .collection('shops')
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:55:      .collection('curatedShortlists');
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:60:      final snap = await _collection().doc(shortlistId).get();
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:80:      _collection().doc(shortlistId).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:96:      final snap = await _collection().where('isActive', isEqualTo: true).get();
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:147:      await _collection().doc(shortlist.shortlistId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:192:      await _collection().doc(shortlistId).set(
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:26:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:27:      .collection('shops')
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:29:      .collection('chatThreads');
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:32:    final snap = await _collection().doc(threadId).get();
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:41:      _collection().doc(threadId).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:55:    await _collection().doc(threadId).set(map, SetOptions(merge: true));
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:65:    await _collection().doc(threadId).set(map, SetOptions(merge: true));
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:75:    await _collection().doc(threadId).set(map, SetOptions(merge: true));
apps\customer_app\lib\features\chat\chat_controller.dart:108:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:110:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:182:    final messageId = firestore.collection('_').doc().id;
apps\customer_app\lib\features\chat\chat_controller.dart:207:          .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:209:          .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:211:          .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:281:          .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:283:          .collection('projects')
apps\customer_app\lib\features\chat\chat_controller.dart:340:            .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:342:            .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:344:            .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:403:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:405:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:407:        .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:442:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:444:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:446:        .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:468:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:470:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:472:        .collection('messages')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:90:      final shopDoc = await firestore.collection('shops').doc(shopId).get();
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:114:          .collection('shops')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:116:          .collection('theme')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:189:        .collection('shops')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:191:        .collection('theme')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:105:            .collection('shops')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:31:      .collection('shops')
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:33:      .collection('inventory')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:288:          .collection('shops')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:290:          .collection('golden_hour_photos')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:303:          .collection('shops')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:305:          .collection('inventory')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:42:          .collection('shops')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:44:          .collection('chatThreads')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:46:          .collection('messages')
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:50:        .collection('shops')
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:52:        .collection('inventory')
apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:100:          .collection('shops')
apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:102:          .collection('inventory')
apps\customer_app\lib\features\orders\order_list_screen.dart:38:      .collection('shops')
apps\customer_app\lib\features\orders\order_list_screen.dart:40:      .collection('projects')
apps\customer_app\lib\features\orders\order_detail_screen.dart:40:      .collection('shops')
apps\customer_app\lib\features\orders\order_detail_screen.dart:42:      .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:85:          .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:87:          .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:294:        .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:296:        .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:307:          .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:309:          .collection('decision_circles')
apps\customer_app\lib\features\project\draft_controller.dart:358:        .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:360:        .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:382:        .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:384:        .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:391:    return FirebaseFirestore.instance.collection('_').doc().id;
rg: projects\)|projects\): The system cannot find the path specified. (os error 3)

 exited 1 in 353ms:
packages\lib_core\test\cross_tenant_integrity_test.dart:298:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:300:            .collection('projects')
packages\lib_core\test\cross_tenant_integrity_test.dart:319:            .collection('shops')
packages\lib_core\test\cross_tenant_integrity_test.dart:321:            .collection('projects')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:32:          .collection('shops')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:34:          .collection('featureFlags')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:168:            .collection('shops')
packages\lib_core\test\feature_flags\kill_switch_listener_test.dart:170:            .collection('wrongPath')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:102:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:104:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:106:            .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:131:                .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:133:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:135:                .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:188:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:190:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:192:            .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:233:                .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:235:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:237:                .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:309:                .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:311:                .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:313:                .collection('messages')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:351:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:353:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:355:            .collection('messages');
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:415:            .collection('shops')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:417:            .collection('chatThreads')
packages\lib_core\test\adapters\comms_channel_firestore_test.dart:419:            .collection('messages');
packages\lib_core\test\repositories\customer_memory_repo_test.dart:113:          .collection('shops')
packages\lib_core\test\repositories\customer_memory_repo_test.dart:115:          .collection('customer_memory')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:261:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:263:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:306:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:308:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:321:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:325:      await firestore.collection('_test_user_owned_docs').add({
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:358:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:360:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:377:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:379:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:406:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:408:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:421:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:423:          .collection('customers')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:449:          .collection('shops')
packages\lib_core\test\services\phone_upgrade_coordinator_test.dart:451:          .collection('customers')
packages\lib_core\test\repositories\sprint3_repos_test.dart:83:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:85:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:135:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:137:          .collection('operators')
packages\lib_core\test\repositories\sprint3_repos_test.dart:225:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:227:          .collection('inventory')
packages\lib_core\test\repositories\sprint3_repos_test.dart:404:          .collection('shops')
packages\lib_core\test\repositories\sprint3_repos_test.dart:406:          .collection('curatedShortlists')
packages\lib_core\test\repositories\project_repo_test.dart:34:        firestore.collection('shops').doc(shopId).collection('projects');
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:48:      .collection('shops')
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:50:      .collection('projects')
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:116:          .collection('shops')
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:118:          .collection('projects')
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:180:        .collection('shops')
packages\lib_core\lib\src\feature_flags\kill_switch_listener.dart:182:        .collection('featureFlags')
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:376:        .collection('system')
packages\lib_core\lib\src\adapters\auth_provider_firebase.dart:378:        .collection('shops')
apps\customer_app\test\features\project\payment_controller_test.dart:35:        firestore.collection('shops').doc(_shopId).collection('projects');
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:57:        .collection('shops')
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:59:        .collection('chatThreads')
packages\lib_core\lib\src\adapters\comms_channel_firestore.dart:61:        .collection('messages');
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:47:            .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:49:            .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:220:                    .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:222:                    .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:314:                .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:316:                .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:389:          .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:391:          .collection('theme')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:408:          .collection('shops')
apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:410:          .collection('voice_notes')
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:83:        .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:85:        .collection('feedback')
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:28:          .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:30:          .collection('telemetry')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:37:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:54:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:56:      .collection('projects')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:66:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:68:      .collection('udhaar')
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:35:      .collection('shops')
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:37:      .collection('projects')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:30:      .collection('shops')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:32:      .collection('projects')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:51:      .collection('shops')
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:53:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:45:      .collection('shops')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:47:      .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:68:      .collection('shops')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:70:      .collection('inventory')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:375:        .collection('shops')
apps\shopkeeper_app\lib\features\curation\curation_screen.dart:377:        .collection('curatedShortlists')
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:32:      .collection('shops')
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:34:      .collection('udhaarLedger')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:245:                .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:247:                .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:249:                .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:264:                .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:266:                .collection('projects')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:118:    final messageId = firestore.collection('_').doc().id;
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:141:          .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:143:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:145:          .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:186:    final messageId = firestore.collection('_').doc().id;
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:209:          .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:211:          .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:213:          .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:251:        .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:253:        .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:255:        .collection('messages')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:285:        .collection('shops')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:287:        .collection('chatThreads')
apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:289:        .collection('messages')
apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:300:          .collection('shops')
packages\lib_core\lib\src\repositories\voice_note_repo.dart:60:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\voice_note_repo.dart:61:      .collection('shops')
packages\lib_core\lib\src\repositories\voice_note_repo.dart:63:      .collection('voiceNotes');
packages\lib_core\lib\src\repositories\voice_note_repo.dart:70:      final snap = await _collection().doc(voiceNoteId).get();
packages\lib_core\lib\src\repositories\voice_note_repo.dart:98:      final snap = await _collection()
packages\lib_core\lib\src\repositories\voice_note_repo.dart:135:      await _collection().doc(voiceNote.voiceNoteId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\voice_note_repo.dart:161:      final snap = await _collection()
apps\shopkeeper_app\lib\app.dart:22:        .collection('shops')
apps\shopkeeper_app\lib\app.dart:24:        .collection('theme')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:35:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:36:      .collection('shops')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:38:      .collection('udhaarLedger');
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:41:    final snap = await _collection().doc(ledgerId).get();
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:49:  Stream<List<UdhaarLedger>> watchByCustomer(String customerId) => _collection()
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:68:    final ledgerRef = _collection().doc();
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:70:        .collection('shops')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:72:        .collection('projects')
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:117:    final ref = _collection().doc(ledgerId);
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:140:      final paymentId = _firestore.collection('_').doc().id;
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:176:    await _collection().doc(ledgerId).set(map, SetOptions(merge: true));
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:82:            .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:84:            .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:330:          .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:332:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:448:                  .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:450:                  .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:489:        .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:491:        .collection('theme')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:591:          .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:593:          .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:643:        .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:645:        .collection('operators')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:656:          .collection('shops')
apps\shopkeeper_app\lib\features\settings\settings_screen.dart:658:          .collection('theme')
packages\lib_core\lib\src\repositories\shop_repo.dart:35:  CollectionReference<Map<String, dynamic>> _collection() =>
packages\lib_core\lib\src\repositories\shop_repo.dart:36:      _firestore.collection('shops');
packages\lib_core\lib\src\repositories\shop_repo.dart:45:      final snap = await _collection().doc(shopId).get();
packages\lib_core\lib\src\repositories\shop_repo.dart:67:      _collection().doc(shopId).snapshots().map((snap) {
apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:267:          .collection('shops')
packages\lib_core\lib\src\repositories\project_repo.dart:79:      .collection('shops')
packages\lib_core\lib\src\repositories\project_repo.dart:81:      .collection('projects');
packages\lib_core\lib\src\repositories\project_repo.dart:471:    final projectId = _firestore.collection('_').doc().id;
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:57:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:59:      .collection('customer_memory')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:86:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:88:      .collection('projects')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:110:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:112:      .collection('chatThreads')
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:114:      .collection('messages')
packages\lib_core\lib\src\repositories\operator_repo.dart:49:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\operator_repo.dart:50:      .collection('shops')
packages\lib_core\lib\src\repositories\operator_repo.dart:52:      .collection('operators');
packages\lib_core\lib\src\repositories\operator_repo.dart:57:      final snap = await _collection().doc(uid).get();
packages\lib_core\lib\src\repositories\operator_repo.dart:76:      _collection().doc(uid).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\operator_repo.dart:91:      final snap = await _collection().get();
packages\lib_core\lib\src\repositories\operator_repo.dart:115:      await _collection().doc(operator.uid).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\operator_repo.dart:135:      await _collection().doc(uid).set(
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:55:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:56:      .collection('shops')
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:58:      .collection('inventory');
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:78:      final snap = await _collection().doc(skuId).get();
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:98:      _collection().doc(skuId).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:136:      final snap = await _collection()
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:168:      final snap = await _collection().get();
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:192:      await _collection().doc(sku.skuId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\inventory_sku_repo.dart:211:      await _collection().doc(skuId).set(
packages\lib_core\lib\src\repositories\customer_repo.dart:41:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\customer_repo.dart:42:      .collection('shops')
packages\lib_core\lib\src\repositories\customer_repo.dart:44:      .collection('customers');
packages\lib_core\lib\src\repositories\customer_repo.dart:51:    final snap = await _collection().doc(uid).get();
packages\lib_core\lib\src\repositories\customer_repo.dart:60:      _collection().doc(uid).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\customer_repo.dart:85:    final ref = _collection().doc(uid);
packages\lib_core\lib\src\repositories\customer_repo.dart:110:    await _collection().doc(uid).set(
packages\lib_core\lib\src\repositories\customer_repo.dart:131:    await _collection().doc(uid).set(
apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:43:      .collection('shops')
apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:45:      .collection('projects')
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:57:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:58:      .collection('shops')
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:60:      .collection('customer_memory');
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:67:    final snap = await _collection().doc(customerUid).get();
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:77:      _collection().doc(customerUid).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\customer_memory_repo.dart:127:    await _collection().doc(customerUid).set(
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:52:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:53:      .collection('shops')
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:55:      .collection('curatedShortlists');
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:60:      final snap = await _collection().doc(shortlistId).get();
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:80:      _collection().doc(shortlistId).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:96:      final snap = await _collection().where('isActive', isEqualTo: true).get();
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:147:      await _collection().doc(shortlist.shortlistId).set(<String, dynamic>{
packages\lib_core\lib\src\repositories\curated_shortlist_repo.dart:192:      await _collection().doc(shortlistId).set(
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:26:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:27:      .collection('shops')
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:29:      .collection('chatThreads');
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:32:    final snap = await _collection().doc(threadId).get();
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:41:      _collection().doc(threadId).snapshots().map((snap) {
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:55:    await _collection().doc(threadId).set(map, SetOptions(merge: true));
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:65:    await _collection().doc(threadId).set(map, SetOptions(merge: true));
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:75:    await _collection().doc(threadId).set(map, SetOptions(merge: true));
apps\customer_app\lib\features\chat\chat_controller.dart:108:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:110:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:182:    final messageId = firestore.collection('_').doc().id;
apps\customer_app\lib\features\chat\chat_controller.dart:207:          .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:209:          .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:211:          .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:281:          .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:283:          .collection('projects')
apps\customer_app\lib\features\chat\chat_controller.dart:340:            .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:342:            .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:344:            .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:403:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:405:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:407:        .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:442:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:444:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:446:        .collection('messages')
apps\customer_app\lib\features\chat\chat_controller.dart:468:        .collection('shops')
apps\customer_app\lib\features\chat\chat_controller.dart:470:        .collection('chatThreads')
apps\customer_app\lib\features\chat\chat_controller.dart:472:        .collection('messages')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:90:      final shopDoc = await firestore.collection('shops').doc(shopId).get();
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:114:          .collection('shops')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:116:          .collection('theme')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:189:        .collection('shops')
apps\customer_app\lib\features\onboarding\onboarding_controller.dart:191:        .collection('theme')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:105:            .collection('shops')
apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:31:      .collection('shops')
apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:33:      .collection('inventory')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:288:          .collection('shops')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:290:          .collection('golden_hour_photos')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:303:          .collection('shops')
apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:305:          .collection('inventory')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:42:          .collection('shops')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:44:          .collection('chatThreads')
apps\customer_app\lib\features\chat\read_tracking_controller.dart:46:          .collection('messages')
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:50:        .collection('shops')
apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:52:        .collection('inventory')
apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:100:          .collection('shops')
apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:102:          .collection('inventory')
apps\customer_app\lib\features\orders\order_list_screen.dart:38:      .collection('shops')
apps\customer_app\lib\features\orders\order_list_screen.dart:40:      .collection('projects')
apps\customer_app\lib\features\orders\order_detail_screen.dart:40:      .collection('shops')
apps\customer_app\lib\features\orders\order_detail_screen.dart:42:      .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:85:          .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:87:          .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:294:        .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:296:        .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:307:          .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:309:          .collection('decision_circles')
apps\customer_app\lib\features\project\draft_controller.dart:358:        .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:360:        .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:382:        .collection('shops')
apps\customer_app\lib\features\project\draft_controller.dart:384:        .collection('projects')
apps\customer_app\lib\features\project\draft_controller.dart:391:    return FirebaseFirestore.instance.collection('_').doc().id;
rg: projects\)|projects\): The system cannot find the path specified. (os error 3)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"snap_now2\\.png|snap_now2\" . -g \""'!*build*" -g "!*.dill"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 360ms:
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:267:- **Stash and DO NOT commit in this phase:** `apps/customer_app/lib/features/chat/chat_controller.dart`, `apps/customer_app/lib/features/project/draft_controller.dart`, `.remember/remember.md`, `snap_now2.png` and the other snap PNGs.
.\docs\reviews\enterprise-hardening-phase-0-1-functions-lint.md:158:No other source files modified. (`.remember/remember.md` and `snap_now2.png` appear in `git diff --name-only` but were already dirty before this slice — present in the session-start git status.)
.\docs\reviews\codex-phase-5b-r6.md:19: snap_now2.png                            | Bin 63154 -> 84099 bytes
.\docs\reviews\codex-phase-5b-r6.md:217:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5b-r6.md:219:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5b-r6.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 117354)
.\docs\reviews\codex-phase-5b-r5.md:19: snap_now2.png                            | Bin 63154 -> 84099 bytes
.\docs\reviews\codex-phase-5b-r5.md:173:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5b-r5.md:175:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5b-r4.md:157:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5b-r4.md:159:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5b-r4.md:3883:-a----         4/13/2026  11:46 AM          84099 snap_now2.png                                                        
.\docs\reviews\codex-phase-5b-r4.md:9956: M snap_now2.png
.\docs\reviews\codex-phase-5b-r4.md:10463:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5b-r4.md:10465:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5b-r4.md:10683: snap_now2.png                            | Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-1959-p0final.md:4295:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1959-p0final.md:4297:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1959-p0final.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 272667)
.\docs\reviews\codex-20260428-1933-clean.md:4116:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1933-clean.md:4118:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1933-clean.md:4354: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-1933-clean.md:4388:snap_now2.png
.\docs\reviews\codex-20260428-1956-p0only.md:4225:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1956-p0only.md:4227:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1956-p0only.md:4466: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-1919-final.md:4084:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1919-final.md:4086:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1919-final.md:4319: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-1857-rerun.md:4058:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1857-rerun.md:4060:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1857-rerun.md:4293: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-1806.md:3746:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1806.md:3748:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1806.md:3980: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-1937-pass.md:4132:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1937-pass.md:4134:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1937-pass.md:4368: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-phase-5b-r3.md:19: snap_now2.png                            | Bin 63154 -> 84099 bytes
.\docs\reviews\codex-phase-5b-r3.md:24777:M	snap_now2.png
.\docs\reviews\codex-phase-5b-r3.md:25282:snap_now2.png
.\docs\reviews\codex-20260428-1942-p3.md:4138:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1942-p3.md:4140:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1942-p3.md:4381:snap_now2.png
.\docs\reviews\codex-20260428-1949-final2.md:5324:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-1949-final2.md:5326:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-1949-final2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 297122)
.\docs\reviews\codex-phase-5a-r3.md:194:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5a-r3.md:196:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5a-r3.md:1237: snap_now2.png                                      | Bin 63154 -> 84099 bytes
.\docs\reviews\codex-phase-5a-r3.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 77383)
.\docs\reviews\codex-phase-5b-r2.md:127:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5b-r2.md:129:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5b-r2.md:3924:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem snap_now2.png | Select-Object FullName,Length,LastWriteTime; git ls-tree c813a32453633c2625564cc97cd4287d98e4e090 snap_now2.png' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r2.md:3927:100644 blob 66e9badbd8ad42a30b5337cf086583d7000f39dc	snap_now2.png
.\docs\reviews\codex-phase-5b-r2.md:3930:C:\Alok\Business Projects\Almira-Project\snap_now2.png  84099 4/13/2026 11:46:34 AM
.\docs\reviews\codex-phase-5b-r2.md:3935:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git cat-file -s 66e9badbd8ad42a30b5337cf086583d7000f39dc; git hash-object snap_now2.png; git cat-file -s $(git hash-object snap_now2.png)' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r2.md:4248: M snap_now2.png
.\docs\reviews\codex-phase-5b-r2.md:4397:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5b-r2.md:4399:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5b-r1.md:104:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-phase-5b-r1.md:106:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-phase-5b-r1.md:2852: snap_now2.png                            | Bin 63154 -> 84099 bytes
.\docs\reviews\codex-phase-5b-r1.md:2857:snap_now2.png
.\docs\reviews\codex-phase-5a-r2.md:24: snap_now2.png                                      | Bin 63154 -> 84099 bytes
.\docs\reviews\codex-phase-5a-r2.md:499:snap_now2.png
.\docs\reviews\codex-20260428-2016-p0final4.md:4381:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-2016-p0final4.md:4383:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-2016-p0final4.md:4619: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-2010-p0final3.md:4360:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-2010-p0final3.md:4362:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-2010-p0final3.md:4598:snap_now2.png
.\docs\reviews\codex-20260428-2010-p0final3.md:9482: snap_now2.png                                      |  Bin 63154 -> 84099 bytes
.\docs\reviews\codex-20260428-2006-p0final2.md:4340:diff --git a/snap_now2.png b/snap_now2.png
.\docs\reviews\codex-20260428-2006-p0final2.md:4342:Binary files a/snap_now2.png and b/snap_now2.png differ
.\docs\reviews\codex-20260428-2006-p0final2.md:4578: snap_now2.png                                      |  Bin 63154 -> 84099 bytes

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\reviews\\codex-phase-5b-r6.md -TotalCount 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 385ms:
OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de608-0393-7f51-80ed-b9b9bfe97c38
--------
user
changes against 'enterprise-hardening/phase-5a'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c813a32453633c2625564cc97cd4287d98e4e090 --stat; git diff c813a32453633c2625564cc97cd4287d98e4e090' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:
 .remember/remember.md                    |  14 +
 firestore.rules                          | 125 +++++++-
 snap_now2.png                            | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts | 481 ++++++++++++++++++++++++++++++-
 4 files changed, 606 insertions(+), 14 deletions(-)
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
index 937ca06..13f48b9 100644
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
+    // (bhaiya/beta/munshi) receive a shopId custom claim â€” issued by
+    // provisionNewShop / signupNewOperator. Customers â€” both anonymous
+    // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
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
+    // rejected â€” operators must have their claim provisioned before they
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs\\reviews\\codex-phase-5b-r6.md -Pattern '\"findings\"|P1|P2|overall_correctness|decision' -CaseSensitive:"'$false | Select-Object -First 100 | ForEach-Object { "{0}: {1}" -f $_.LineNumber,$_.Line }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 469ms:
78: +    // pre-OTP (PRD P2.1) and returning phone-verified — never get a claim;
90: +    // were blocked from creating new drafts, chat threads, and decision
114: +        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
174:          // was able to read shop A's decision circles before this fix.
194: +        // Cost: one rule get() per DC create — once-per-draft under PRD P2.1
245: +        db.doc('shops/shop_1/projects/p1').set({
246: +          projectId: 'p1',
269: +        db.doc('shops/shop_1/projects/p2').set({
270: +          projectId: 'p2',
296: +        db.doc('shops/shop_1/projects/p2b').set({
297: +          projectId: 'p2b',
345: +      // /projects, /chatThreads, /decision_circles.
540: -        db.collection('shops').doc('shop_1').collection('decision_circles').add({
541: +        db.doc('shops/shop_1/decision_circles/dc-greenpath').set({
559: +    // DC remains allowed by PRD P2.1; full anonymous-write-surface closure
570: +        db.doc('shops/shop_1/decision_circles/proj-1').set({
599: +        db.doc('shops/shop_1/decision_circles/proj-2').set({
627: +        db.doc('shops/shop_1/decision_circles/proj-3').set({
655: +        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
683: +        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
711: +        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
792:   58:     // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
804:   70:     // were blocked from creating new drafts, chat threads, and decision
842:  108:     // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
946:  212:       //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
1129:  390:       // Without these, all Project, Chat, Customer, Memory, and Decision
1176:  437:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
1386:  642:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
1405:  661:       // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
1443:  699:         // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
1544:  800:       // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
1546:  802:       // Removable without affecting Project (PRD P2.1 design note).
1549:  805:       match /decision_circles/{dcId} {
1555:  811:         // was able to read shop A's decision circles before this fix.
1573:  829:         // Cost: one rule get() per DC create â€” once-per-draft under PRD P2.1
1805:  128:         .doc('thread-p1')
1808:  131:           threadId: 'thread-p1',
1817:  140:       // WS5.2 seed â€” decision_circle for cross-tenant isolation tests.
1821:  144:         .collection('decision_circles')
1822:  145:         .doc('dc-p1')
1825:  148:           dcId: 'dc-p1',
2029:  347:   'decision_circles',
2065: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "createDraft|ProjectRepo|amountReceivedByShop|decision_circles|decisionCircles|primaryCustomerUid" -CaseSensitive:$false | Select-Object -First 200 | ForEach-Object { "{0}:{1}: {2}" -f $_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
2068: C:\Alok\Business Projects\Almira-Project\CONTRIBUTING.md:38: - `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
2069: C:\Alok\Business Projects\Almira-Project\firestore.rules:212: //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
2082: C:\Alok\Business Projects\Almira-Project\firestore.rules:800: // /shops/{shopId}/decision_circles/{dcId} — per PRD P2.1, SAD §5
2083: C:\Alok\Business Projects\Almira-Project\firestore.rules:805: match /decision_circles/{dcId} {
2090: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1215: �name��me��range�}�(�end�}�(�	character�K�line�Ku�start�}�(j�j  Kj�j  Kuu�selectionRange�}�(j�j  }�(j�j  Kj�j  Kuj�j  }�(j�j  Kj�j  Kuuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/persona_toggle.dart�h&j�j  h'�cC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dart�h)�:apps\customer_app\lib\features\pariwar\persona_toggle.dart�uh*h,)��}�(h/]�(�P// =============================================================================��4// PersonaToggle — P2.2 Guest Mode persona toggle.��//��F// AC #1: persistent button bottom-right, labeled with current persona��2// AC #2: tapping opens sheet with persona options��1// AC #3: selecting a persona changes the UI tier��.// AC #4: current persona displayed in top bar��8// AC #5: stored in SharedPreferences, survives restarts��B// AC #6: updates DecisionCircle.currentActivePersona in Firestore��/// AC #7: hidden when guestModeEnabled is false��=// Edge #2: "Someone else" allows custom label (max 20 chars)��P// =============================================================================�h?�6import 'package:cloud_firestore/cloud_firestore.dart';��Dimport 'package:firebase_remote_config/firebase_remote_config.dart';��'import 'package:flutter/material.dart';��'import 'package:flutter/services.dart';��8import 'package:flutter_riverpod/flutter_riverpod.dart';��(import 'package:lib_core/lib_core.dart';��<import 'package:shared_preferences/shared_preferences.dart';�h?�7/// Persona options — domain-grounded per P2.2 AC #2.��enum Persona {��  me('मैं'),��$  mummyJi('मम्मी जी'),��   papaJi('पापा जी'),��  bhabhi('भाभी'),��  dadi('दादी'),��"  chachaJi('चाचा जी'),��  other('कोई और');�h?�  const Persona(this.label);��  final String label;�h?�=  /// Whether this persona triggers the elder UI tier (P2.3).��%  bool get isElder => switch (this) {��        Persona.me => false,��         Persona.mummyJi => true,��        Persona.papaJi => true,��         Persona.bhabhi => false,��        Persona.dadi => true,��!        Persona.chachaJi => true,��        Persona.other => false,��      };�hNh?�:/// Current persona state — stored in SharedPreferences.��class PersonaState {��  const PersonaState({��    required this.persona,��    this.customLabel,��  });�h?�  final Persona persona;��  final String? customLabel;�h?�  String get displayLabel =>��5      persona == Persona.other && customLabel != null��          ? customLabel!��          : persona.label;�h?�&  bool get isElder => persona.isElder;�hNh?�K/// Provider for the current persona. Reads from SharedPreferences on init.��final personaProvider =��@    StateNotifierProvider<PersonaNotifier, PersonaState>((ref) {��  return PersonaNotifier();��});�h?�;class PersonaNotifier extends StateNotifier<PersonaState> {��F  PersonaNotifier() : super(const PersonaState(persona: Persona.me)) {��    _load();��  }�h?�  Future<void> _load() async {��8    final prefs = await SharedPreferences.getInstance();��5    final index = prefs.getInt('persona_index') ?? 0;��@    final customLabel = prefs.getString('persona_custom_label');��6    if (index >= 0 && index < Persona.values.length) {��      state = PersonaState(��'        persona: Persona.values[index],��!        customLabel: customLabel,��      );��    }��  }�h?�E  // F001 fix: write persona to Firestore (P2.2 AC #6) in addition to��K  // SharedPreferences, so the shopkeeper can see who is actively browsing.��I  Future<void> setPersona(Persona persona, {String? customLabel}) async {��E    state = PersonaState(persona: persona, customLabel: customLabel);��8    final prefs = await SharedPreferences.getInstance();��7    await prefs.setInt('persona_index', persona.index);��    if (customLabel != null) {��A      await prefs.setString('persona_custom_label', customLabel);��    } else {��1      await prefs.remove('persona_custom_label');��    }�h?�4    // Write to Firestore for shopkeeper visibility.��	    try {��8      final shopId = prefs.getString('current_shop_id');��6      final uid = prefs.getString('current_user_uid');��*      if (shopId != null && uid != null) {��(        await FirebaseFirestore.instance��             .collection('shops')��            .doc(shopId)��+            .collection('decision_circles')��            .doc(uid)��#            .set(<String, dynamic>{��/          'currentActivePersona': persona.name,��>          'personaDisplayLabel': customLabel ?? persona.label,��)          'isElderTier': persona.isElder,��4          'updatedAt': FieldValue.serverTimestamp(),��$        }, SetOptions(merge: true));��      }��    } catch (_) {��Q      // Firestore write is best-effort — don't block the local persona change.��    }��  }�hNh?�//// P2.2 AC #1: floating persona toggle button.��G/// Place this in a Stack at the bottom-right of every customer screen.��2class PersonaToggleButton extends ConsumerWidget {��)  const PersonaToggleButton({super.key});�h?�  @override��5  Widget build(BuildContext context, WidgetRef ref) {��4    // AC #7: hidden when guestModeEnabled is false.��Y    final guestModeEnabled = FirebaseRemoteConfig.instance.getBool('guest_mode_enabled');��:    if (!guestModeEnabled) return const SizedBox.shrink();�h?�4    final personaState = ref.watch(personaProvider);�h?�S    // F002 fix: removed hardcoded Positioned — parent screen controls placement.��    return Material(��"        color: Colors.transparent,��        child: InkWell(��7          onTap: () => _showPersonaSheet(context, ref),��>          borderRadius: BorderRadius.circular(YugmaRadius.lg),��          child: Container(��0            padding: const EdgeInsets.symmetric(��*              horizontal: YugmaSpacing.s3,��(              vertical: YugmaSpacing.s2,��            ),��&            decoration: BoxDecoration(��)              color: YugmaColors.surface,��B              borderRadius: BorderRadius.circular(YugmaRadius.lg),��+              boxShadow: YugmaShadows.card,��!              border: Border.all(��+                color: personaState.isElder��(                    ? YugmaColors.accent��*                    : YugmaColors.divider,��              ),��            ),��            child: Row(��-              mainAxisSize: MainAxisSize.min,��              children: [��                Icon(��'                  Icons.people_outline,��                  size: 16,��-                  color: YugmaColors.primary,��                ),��7                const SizedBox(width: YugmaSpacing.s1),��                Text(��,                  personaState.displayLabel,��#                  style: TextStyle(��4                    fontFamily: YugmaFonts.devaBody,��5                    fontSize: YugmaTypeScale.caption,��0                    fontWeight: FontWeight.w600,��3                    color: YugmaColors.textPrimary,��                  ),��                ),��              ],��            ),��          ),��
2094: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1274: );��      }��      return item;��    }).toList();�h?�    // Optimistic update.��A    state = AsyncData(current.copyWith(lineItems: updatedItems));�h?�J    await _updateDraftLineItems(current.project!.projectId, updatedItems);��  }�h?�P  /// Re-insert a previously removed line item (undo action from swipe dismiss).��  ///��H  /// C3.2 AC #2: supports the undo snackbar. If the project was deleted��=  /// (last-item removal), this re-creates the draft project.��8  Future<void> undoRemoveLineItem(LineItem item) async {��&    final current = state.valueOrNull;��     if (current == null) return;�h?�6    final updatedItems = [...current.lineItems, item];�h?�    // Optimistic update.��A    state = AsyncData(current.copyWith(lineItems: updatedItems));�h?�"    if (current.project == null) {��D      // The project was deleted (AC #5 triggered) — re-create it.��.      await _createDraftProject(updatedItems);��    } else {��L      await _updateDraftLineItems(current.project!.projectId, updatedItems);��    }��  }�h?�=  /// Cancel the draft project entirely (draft -> cancelled).��$  Future<void> cancelDraft() async {��&    final current = state.valueOrNull;��;    if (current == null || current.project == null) return;�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�/    await projectRepo.applyCustomerCancelPatch(��!      current.project!.projectId,��)      const ProjectCustomerCancelPatch(),��    );�h?�    // Reset draft state.��F    state = const AsyncData(DraftState(project: null, lineItems: []));��  }�h?�P  // ---------------------------------------------------------------------------��  // Private helpers��P  // ---------------------------------------------------------------------------�h?�@  Future<void> _createDraftProject(List<LineItem> items) async {��@    final authProvider = ref.read(authProviderInstanceProvider);��*    final user = authProvider.currentUser;��    if (user == null) return;�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��1    final firestore = FirebaseFirestore.instance;�h?�$    final projectId = _generateId();��    final now = DateTime.now();�h?�H    // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.��(    final totalAmount = items.fold<int>(��      0,��-      (sum, item) => sum + item.lineTotalInr,��    );��*    final projectData = <String, dynamic>{��      'projectId': projectId,��      'shopId': shopId,��      'customerId': user.uid,��      'customerUid': user.uid,��      'state': 'draft',��!      'totalAmount': totalAmount,��       'amountReceivedByShop': 0,��%      'lineItemsCount': items.length,��9      'lineItems': items.map((e) => e.toJson()).toList(),��"      'unreadCountForCustomer': 0,��$      'unreadCountForShopkeeper': 0,��0      'createdAt': FieldValue.serverTimestamp(),��0      'updatedAt': FieldValue.serverTimestamp(),��    };�h?�    await firestore��        .collection('shops')��        .doc(shopId)��        .collection('projects')��        .doc(projectId)��        .set(projectData);�h?�K    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.��E    // decisionCircleEnabled is a Remote Config flag (default: true).��/    // Check via FirebaseRemoteConfig.instance.��3    final dcEnabled = FirebaseRemoteConfig.instance��5        .getBool(FeatureFlags.decisionCircleEnabled);��    if (dcEnabled) {��      await firestore��          .collection('shops')��          .doc(shopId)��)          .collection('decision_circles')��          .doc(projectId)��!          .set(<String, dynamic>{��        'projectId': projectId,��        'shopId': shopId,��'        'primaryCustomerUid': user.uid,��        'participants': [��          {��"            'sessionId': user.uid,��(            'personaLabel': 'मैं',��7            'lastSeenAt': FieldValue.serverTimestamp(),��          },��
2098: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4846: deprecated���detail��c({required String sessionId, required String personaLabel, String? deviceId, DateTime? lastSeenAt})��kind�K	�name��DecisionCircleParticipant��range�}�(�end�}�(�	character�K"�line�Ku�start�}�(j� Kj� Kuu�selectionRange�}�(j� }�(j� K)j� Kuj� }�(j� Kj� Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j� h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)�5packages\lib_core\lib\src\models\decision_circle.dart�uh*h,)��}�(h/]�(�P// =============================================================================��'// DecisionCircle — Freezed model for��2//   /shops/{shopId}/decision_circles/{projectId}.��//��:// Per SAD §5 DecisionCircle (optional schema) + ADR-009.��/// Feature-flagged via `decisionCircleEnabled`.��//��J// The DecisionCircle is the Pariwar pillar's core primitive — it tracks��H// which family member is currently looking at the phone and maintains a��G// participant history. It is OPTIONAL: deleting it does not affect the��// Project (per ADR-009 AC #5).��P// =============================================================================�h?�<import 'package:freezed_annotation/freezed_annotation.dart';�h?�$part 'decision_circle.freezed.dart';��part 'decision_circle.g.dart';�h?�1/// A participant session in the decision circle.��@freezed��Bclass DecisionCircleParticipant with _$DecisionCircleParticipant {��+  const factory DecisionCircleParticipant({��    required String sessionId,��!    required String personaLabel,��    String? deviceId,��    DateTime? lastSeenAt,��"  }) = _DecisionCircleParticipant;�h?�J  factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>��0      _$DecisionCircleParticipantFromJson(json);�hNh?� /// The DecisionCircle document.��@freezed��,class DecisionCircle with _$DecisionCircle {��   const factory DecisionCircle({��    required String projectId,��    required String shopId,��'    required String primaryCustomerUid,�h?�F    /// Participant sessions — each one represents a persona who has��.    /// looked at this project on this device.��+    @Default(<DecisionCircleParticipant>[])��1    List<DecisionCircleParticipant> participants,�h?�M    /// The currently active persona label — updated when the device-holder��F    /// switches personas via P2.2 toggle. Shopkeeper sees this in the��8    /// project detail to know who is currently looking.��!    String? currentActivePersona,�h?�     required DateTime createdAt,��  }) = _DecisionCircle;�h?�?  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>��%      _$DecisionCircleFromJson(json);�hNh?ehtKhuKhvKhwK"ubhxj� hy]�u}�(j� �j� �(Map<String, dynamic> json)�j� K	j� �fromJson�j� }�(j� }�(j� K0j� Kuj� }�(j� Kj� Kuuj� }�(j� }�(j� K,j� Kuj� }�(j� K$j� Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htKhuKhvKhwK0ubhxj� hy]�uej� �j� Kj� �DecisionCircleParticipant�j� }�(j� }�(j� Kj� Kuj� }�(j� K j� Kuuj� }�(j� }�(j� Kj� Kuj� }�(j� Kj� Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j, h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htKhuK hvKhwKubhxj� u}�(j� ]�(}�(j� �j� ��({required String projectId, required String shopId, required String primaryCustomerUid, @Default(<DecisionCircleParticipant>[]) List<DecisionCircleParticipant> participants, String? currentActivePersona, required DateTime createdAt})�j� K	j� �DecisionCircle�j� }�(j� }�(j� Kj� K3uj� }�(j� Kj� K#uuj� }�(j� }�(j� Kj� K#uj� }�(j� Kj� K#uuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&j< h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htK#huKhvK3hwKubhxj7 hy]�u}�(j� �j� �(Map<String, dynamic> json)�j� K	j� �fromJson�j� }�(j� }�(j� K%j� K6uj� }�(j� Kj� K5uuj� }�(j� }�(j� K!j� K5uj� }�(j� Kj� K5uuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&jK h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htK5huKhvK6hwK%ubhxj7 hy]�uej� �j� Kj� �DecisionCircle�j� }�(j� }�(j� Kj� K7uj� }�(j� K j� K"uuj� }�(j� }�(j� Kj� K"uj� }�(j� Kj� K"uuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dart�h&jX h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dart�h)j� uh*h,)��}�(h/j� htK"huK hvK7hwKubhxj� uehxj� u}�(j5  �
2099: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4909: delivering,�h?�  @JsonValue('closed')��	  closed,�h?�%  @JsonValue('awaiting_verification')��  awaitingVerification,�h?�  @JsonValue('cancelled')��  cancelled,�hNh?�/// The Project document.��///��%/// Field partition (SAD §9 v1.0.4):��:///   Customer-owned: `occasion`, `unreadCountForCustomer`��E///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,��J///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,��I///                   `closedAt`, `customerDisplayName`, `customerPhone`,��J///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,��0///                   `unreadCountForShopkeeper`��H///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`��2///                   (Cloud Function writes only)��///��K/// Enforcement is at compile-time via the three sealed-union patch classes��J/// in `project_patch.dart`. Repository methods accept ONLY typed patches,��;/// never `Map<String, dynamic>`. See PRD Standing Rule 11.��@freezed��class Project with _$Project {��  const factory Project({��    // ---- Identity ----��    required String projectId,��    required String shopId,��    required String customerId,��     required String customerUid,�h?�:    // ---- Customer-owned fields (SAD §9 partition) ----�h?�F    /// Customer-owned. Set at Project creation, immutable thereafter.��Q    /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.��    String? occasion,�h?�;    /// Customer-owned. Reset to 0 on open by the customer.��+    @Default(0) int unreadCountForCustomer,�h?�:    // ---- Operator-owned fields (SAD §9 partition) ----�h?�M    /// Operator-owned. State machine transitions are gated by security rules��G    /// (special-cased `draft → cancelled` by customer is allowed via��=    /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).��4    @Default(ProjectState.draft) ProjectState state,�h?�I    /// Operator-owned. Negotiated total in INR (paise omitted for v1 —��7    /// almirah prices are round rupees at this scale).��     @Default(0) int totalAmount,�h?�L    /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**��L    /// must equal `totalAmount` at the `paid` state. Customer cannot write.��6    /// Enforced at CI by cross-tenant integrity test.��)    @Default(0) int amountReceivedByShop,�h?�B    /// Operator-owned. Denormalized line items for offline reads.��4    @Default(<LineItem>[]) List<LineItem> lineItems,�h?�E    /// Operator-owned. Set when customer enters phone OTP at commit.��    DateTime? committedAt,��    DateTime? paidAt,��    DateTime? deliveredAt,��    DateTime? closedAt,�h?�G    /// Operator-owned. Read from customer_memory or UPI intent return.��     String? customerDisplayName,��    String? customerPhone,��    String? customerVpa,�h?�F    /// Operator-owned. Links to the Pariwar pillar (feature-flagged).��    String? decisionCircleId,�h?�F    /// Operator-owned. Payment method chosen by customer at checkout.��H    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.��    String? paymentMethod,�h?�?    /// Operator-owned. Links to the ADR-010 accounting mirror.��    String? udhaarLedgerId,�h?�;    /// Operator-owned. Reset to 0 on open by any operator.��-    @Default(0) int unreadCountForShopkeeper,�h?�A    // ---- System-owned fields (Cloud Function writes only) ----�h?�G    /// System-owned. Short preview of the most recent chat message for��5    /// Project list rendering without an extra read.��    String? lastMessagePreview,�h?�K    /// System-owned. Monotonically advances via transactional get + set in��>    /// the new-message Cloud Function (SAD §9 invariant #3).��    DateTime? lastMessageAt,�h?�J    /// System-owned. Server timestamp on every write regardless of actor.��    DateTime? updatedAt,�h?�4    // ---- Timestamps (immutable after create) ----��     required DateTime createdAt,��  }) = _Project;�h?�8  factory Project.fromJson(Map<String, dynamic> json) =>��      _$ProjectFromJson(json);�h?�  const Project._();�h?�K  /// True iff `amountReceivedByShop == totalAmount`. Required invariant at��H  /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).��J  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;�hNh?ehtKhuKhvKhwKubhxjo hy]�u}�(js �jt K
2100: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4921: ju �ProjectState�jw }�(jy }�(j{ Kj| K*uj} }�(j{ K j| Kuuj }�(jy }�(j{ Kj| Kuj} }�(j{ Kj| Kuuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j\ h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htKhuK hvK*hwKubhxje u}�(jp ]�(}�(js ��detail�X�  ({required String projectId, required String shopId, required String customerId, required String customerUid, String? occasion, @Default(0) int unreadCountForCustomer, @Default(ProjectState.draft) ProjectState state, @Default(0) int totalAmount, @Default(0) int amountReceivedByShop, @Default(<LineItem>[]) List<LineItem> lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, @Default(0) int unreadCountForShopkeeper, String? lastMessagePreview, DateTime? lastMessageAt, DateTime? updatedAt, required DateTime createdAt})�jt K	ju �Project�jw }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K=uuj }�(jy }�(j{ Kj| K=uj} }�(j{ Kj| K=uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&jm h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK=huKhvK�hwKubhxjg hy]�u}�(js �jj �(Map<String, dynamic> json)�jt K	ju �fromJson�jw }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuj }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j| h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxjg hy]�u}�(js �jj �()�jt K	ju h�jw }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuj }�(jy }�(j{ Kj| K�uj} }�(j{ Kj| K�uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j� h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxjg hy]�u}�(js �jt Kju �zeroCommissionSatisfied�jw }�(jy }�(j{ KJj| K�uj} }�(j{ Kj| K�uuj }�(jy }�(j{ K"j| K�uj} }�(j{ Kj| K�uuh"}�(h$�`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dart�h&j� h'�VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKJubhxjg hy]�uejs �jt Kju �Project�jw }�(jy }�(j{ Kj| K�uj} }�(j{ K j| K<uuj }�(jy }�(j{ K
2101: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4924: deprecated���detail��1({String? occasion, int? unreadCountForCustomer})��kind�K	�name��ProjectCustomerPatch��range�}�(�end�}�(�	character�K�line�K4u�start�}�(j� Kj� K+uu�selectionRange�}�(j� }�(j� K$j� K+uj� }�(j� Kj� K+uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)�3packages\lib_core\lib\src\models\project_patch.dart�uh*h,)��}�(h/]�(�P// =============================================================================��Q// Project patches — the three partition-scoped patch types for Project writes.��//��H// This file is the compile-time enforcement of PRD Standing Rule 11 and��-// SAD v1.0.4 §9 field-partition discipline.��//��Q// **Critical design note — why three SEPARATE classes, not one sealed union:**��//��Q// If these were variants of a single sealed `ProjectPatch` class, a customer_app��V// import of `ProjectPatch` would let the compiler accept `ProjectPatch.operator(...)`��S// calls — which is exactly the bug we're trying to prevent. By making them three��P// independent classes, the Dart import graph becomes the enforcement mechanism:��//��X//   - `customer_app` imports ONLY `ProjectCustomerPatch` + `ProjectCustomerCancelPatch`��Z//   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`��7//   - Cloud Functions import ONLY `ProjectSystemPatch`��//��K// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI��<// (PRD I6.12 AC #3) and by the negative compilation test at��G// `test/fails_to_compile/customer_app_constructs_operator_patch.dart`.��//��N// The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` and��;// `udhaar_ledger_patch.dart` follow the identical pattern.��P// =============================================================================�h?�<import 'package:freezed_annotation/freezed_annotation.dart';�h?�import 'line_item.dart';��import 'project.dart';�h?�"part 'project_patch.freezed.dart';�h?�P// -----------------------------------------------------------------------------��// Customer-owned patches��P// -----------------------------------------------------------------------------�h?�G/// Fields the customer_app is allowed to mutate on a Project document.��///��Q/// Partition per SAD §9 v1.0.4: customer-owned = `occasion` (at creation only),��O/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay��O/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.��@freezed��8class ProjectCustomerPatch with _$ProjectCustomerPatch {��&  const factory ProjectCustomerPatch({��N    /// Write-once at Project creation. Attempting to change after the Project��G    /// is no longer in `draft` state is rejected by the security rule.��    String? occasion,�h?�M    /// Reset to 0 by customer on project open. Monotonic — cannot increase��J    /// from customer side (the incrementing happens via new-message Cloud��M    /// Function writing to the operator's unread field, not the customer's).��     int? unreadCountForCustomer,��  }) = _ProjectCustomerPatch;�h?�!  const ProjectCustomerPatch._();�h?�J  /// Converts to a Firestore-ready map with only the non-null fields set.��)  Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��5    if (occasion != null) out['occasion'] = occasion;��)    if (unreadCountForCustomer != null) {��=      out['unreadCountForCustomer'] = unreadCountForCustomer;��    }��    return out;��  }�hNh?�J/// The one cross-partition customer mutation: cancelling a draft Project.��I/// Gated by a security rule that checks `resource.data.state == 'draft'`��J/// (PRD I6.12 edge case #1). If the Project has advanced past draft, this��(/// patch is rejected at the rule layer.��@freezed��Dclass ProjectCustomerCancelPatch with _$ProjectCustomerCancelPatch {��,  const factory ProjectCustomerCancelPatch({��8    @Default(ProjectState.cancelled) ProjectState state,��#  }) = _ProjectCustomerCancelPatch;�h?�'  const ProjectCustomerCancelPatch._();�h?�=  Map<String, Object?> toFirestoreMap() => <String, Object?>{��        'state': 'cancelled',��      };�hNh?�M/// The second cross-partition customer mutation: committing a draft Project.��///��P/// This is the PRD C3.4 "promote-to-operator-patch" — the customer_app writes��N/// operator-partition fields (`state`, `committedAt`, `amountReceivedByShop`,��J/// `customerPhone`, `customerDisplayName`) for this ONE gated transition.��///��=/// Security rule gate: `state in ['draft', 'negotiating'] &&��3/// request.auth.uid == resource.data.customerUid`.��///��K/// The repo method computes `totalAmount` from line items and enforces the��P/// Triple Zero invariant (`amountReceivedByShop == totalAmount`) at write time.��@freezed��Dclass ProjectCustomerCommitPatch with _$ProjectCustomerCommitPatch {��,  const factory ProjectCustomerCommitPatch({��J    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).��    String? customerPhone,�h?�H    /// Display name captured during the OTP flow (null if unavailable).��     String? customerDisplayName,��#  }) = _ProjectCustomerCommitPatch;�h?�'  const ProjectCustomerCommitPatch._();�h?�P  /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)��M  /// supplies `totalAmount` computed from line items — this patch does not��N  /// carry it because the repo transaction reads the authoritative line items��6  /// from the server snapshot, not from client state.��'  Map<String, Object?> toFirestoreMap({��    required int totalAmount,��  }) {��    return <String, Object?>{��      'state': 'committed',��B      // Triple Zero invariant — no commission, no platform fee.��!      'totalAmount': totalAmount,��*      'amountReceivedByShop': totalAmount,��@      if (customerPhone != null) 'customerPhone': customerPhone,��&      if (customerDisplayName != null)��3        'customerDisplayName': customerDisplayName,��    };��  }�hNh?�G/// The third cross-partition customer mutation: recording UPI payment.��///��E/// PRD C3.5 "committed → paid" transition. The customer_app writes��I/// operator-partition fields (`state`, `paidAt`, `customerVpa`) for this��B/// gated transition. Security rule gate: `state == 'committed' &&��3/// request.auth.uid == resource.data.customerUid`.��///��C/// Triple Zero invariant re-verified: the repo transaction asserts��F/// `amountReceivedByShop == totalAmount` (set at commit time by C3.4)��J/// before allowing the transition. If they diverge, the transition fails.��@freezed��Fclass ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {��-  const factory ProjectCustomerPaymentPatch({��H    /// UPI VPA the customer used (captured from the UPI intent return).��    String? customerVpa,��$  }) = _ProjectCustomerPaymentPatch;�h?�(  const ProjectCustomerPaymentPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��    return <String, Object?>{��      'state': 'paid',��:      if (customerVpa != null) 'customerVpa': customerVpa,��    };��  }�hNh?�H/// The fourth cross-partition customer mutation: selecting COD payment.��///��R/// PRD C3.6 — committed → delivering transition. Skips `paid` state entirely;��B/// the shopkeeper marks `paid` after collecting cash on delivery.��0/// Security rule gate: `state == 'committed' &&��3/// request.auth.uid == resource.data.customerUid`.��@freezed��>class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {��E  const factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;�h?�$  const ProjectCustomerCodPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��    return <String, Object?>{��      'state': 'delivering',��      'paymentMethod': 'cod',��    };��  }�hNh?�N/// The fifth cross-partition customer mutation: self-reporting bank transfer.��///��O/// PRD C3.7 — committed → awaiting_verification transition. The shopkeeper��9/// must manually verify the transfer and move to `paid`.��0/// Security rule gate: `state == 'committed' &&��3/// request.auth.uid == resource.data.customerUid`.��@freezed��Pclass ProjectCustomerBankTransferPatch with _$ProjectCustomerBankTransferPatch {��4  const factory ProjectCustomerBankTransferPatch() =��(      _ProjectCustomerBankTransferPatch;�h?�-  const ProjectCustomerBankTransferPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��    return <String, Object?>{��'      'state': 'awaiting_verification',��'      'paymentMethod': 'bank_transfer',��    };��  }�hNh?�P// -----------------------------------------------------------------------------��// Operator-owned patches��P// -----------------------------------------------------------------------------�h?�I/// Fields the shopkeeper_app is allowed to mutate on a Project document.��///��J/// Partition per SAD §9 v1.0.4. Includes the Triple Zero invariant field��D/// `amountReceivedByShop` which customer code paths MUST NOT write.��@freezed��8class ProjectOperatorPatch with _$ProjectOperatorPatch {��&  const factory ProjectOperatorPatch({��    ProjectState? state,��    int? totalAmount,�h?�L    /// Triple Zero invariant — at `paid` state, must equal `totalAmount`.��H    /// CI cross-tenant integrity test verifies this invariant every PR.��    int? amountReceivedByShop,�h?�    List<LineItem>? lineItems,��    DateTime? committedAt,��    DateTime? paidAt,��    DateTime? deliveredAt,��    DateTime? closedAt,��     String? customerDisplayName,��    String? customerPhone,��    String? customerVpa,��    String? decisionCircleId,��    String? paymentMethod,��    String? udhaarLedgerId,��"    int? unreadCountForShopkeeper,��  }) = _ProjectOperatorPatch;�h?�!  const ProjectOperatorPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��2    if (state != null) out['state'] = state!.name;��>    if (totalAmount != null) out['totalAmount'] = totalAmount;��'    if (amountReceivedByShop != null) {��9      out['amountReceivedByShop'] = amountReceivedByShop;��    }��    if (lineItems != null) {��D      out['lineItems'] = lineItems!.map((e) => e.toJson()).toList();��    }��>    if (committedAt != null) out['committedAt'] = committedAt;��/    if (paidAt != null) out['paidAt'] = paidAt;��>    if (deliveredAt != null) out['deliveredAt'] = deliveredAt;��5    if (closedAt != null) out['closedAt'] = closedAt;��&    if (customerDisplayName != null) {��7      out['customerDisplayName'] = customerDisplayName;��    }��D    if (customerPhone != null) out['customerPhone'] = customerPhone;��>    if (customerVpa != null) out['customerVpa'] = customerVpa;��M    if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;��D    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;��G    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;��+    if (unreadCountForShopkeeper != null) {��A      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;��    }��    return out;��  }�hNh?�L/// Operator cross-partition mutation: reverting a committed Project back to��B/// `draft` (PRD I6.12 edge case #2). Writes an audit log entry to��E/// `shops/{shopId}/audit/{eventId}` as part of the same transaction.��///��H/// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALL��H/// downstream state timestamps AND the Triple Zero invariant field must��J/// be nulled when reverting, otherwise a Project that was paid/delivered/��G/// closed and then reverted to draft would carry stale timestamps from��C/// its prior state machine path. The security rule at §6 enforces��F/// `state == 'draft'` → `paidAt == null AND deliveredAt == null AND��4/// closedAt == null AND amountReceivedByShop == 0`.��@freezed��Dclass ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {��,  const factory ProjectOperatorRevertPatch({��"    required String revertedByUid,��    required String reason,��#  }) = _ProjectOperatorRevertPatch;�h?�'  const ProjectOperatorRevertPatch._();�h?�=  Map<String, Object?> toFirestoreMap() => <String, Object?>{��        'state': 'draft',��M        // Null every downstream timestamp — the revert returns the Project��F        // to the draft state machine root, so any paidAt/deliveredAt/��H        // closedAt recorded under the committed subtree is now invalid.��        'committedAt': null,��        'paidAt': null,��        'deliveredAt': null,��        'closedAt': null,��I        // Reset the Triple Zero invariant field. A paid Project reverted��J        // to draft must not carry a non-zero amountReceivedByShop because��G        // the `paid` state is no longer reachable from `draft` without��5        // going through C3.5 UPI payment flow again.��"        'amountReceivedByShop': 0,��F        // Audit trail — who reverted and why (written alongside the��6        // transaction that modifies the Project doc).��'        'revertedByUid': revertedByUid,��        'revertReason': reason,��      };�hNh?�P// -----------------------------------------------------------------------------��.// System-owned patches (Cloud Functions only)��P// -----------------------------------------------------------------------------�h?�L/// Fields only Cloud Functions are allowed to mutate on a Project document.��K/// All three fields maintain monotonic invariants — `lastMessageAt` uses��P/// `FieldValue.serverTimestamp()` + transactional get per SAD §9 invariant #3.��@freezed��4class ProjectSystemPatch with _$ProjectSystemPatch {��$  const factory ProjectSystemPatch({��    String? lastMessagePreview,��    DateTime? lastMessageAt,��    DateTime? updatedAt,��  }) = _ProjectSystemPatch;�h?�  const ProjectSystemPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��%    if (lastMessagePreview != null) {��5      out['lastMessagePreview'] = lastMessagePreview;��    }��D    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;��8    if (updatedAt != null) out['updatedAt'] = updatedAt;��    return out;��  }�hNh?ehtK+huKhvK4hwKubhxj� hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K!j� K6uj� }�(j� Kj� K6uuj� }�(j� }�(j� Kj� K6uj� }�(j� Kj� K6uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK6huKhvK6hwK!ubhxj� hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K@uj� }�(j� Kj� K9uuj� }�(j� }�(j� K%j� K9uj� }�(j� Kj� K9uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j  h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK9huKhvK@hwKubhxj� hy]�uej� �j� Kj� �ProjectCustomerPatch�j� }�(j� }�(j� Kj� KAuj� }�(j� K j� K*uuj� }�(j� }�(j� Kj� K*uj� }�(j� Kj� K*uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j
2102: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4925:  h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK*huK hvKAhwKubhxj� u}�(j� ]�(}�(j� �j� �7({@Default(ProjectState.cancelled) ProjectState state})�j� K	j� �ProjectCustomerCancelPatch�j� }�(j� }�(j� K#j� KKuj� }�(j� Kj� KIuuj� }�(j� }�(j� K*j� KIuj� }�(j� Kj� KIuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKIhuKhvKKhwK#ubhxj hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K'j� KMuj� }�(j� Kj� KMuuj� }�(j� }�(j� K$j� KMuj� }�(j� K#j� KMuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j+ h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKMhuKhvKMhwK'ubhxj hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� KQuj� }�(j� Kj� KOuuj� }�(j� }�(j� K%j� KOuj� }�(j� Kj� KOuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j: h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKOhuKhvKQhwKubhxj hy]�uej� �j� Kj� �ProjectCustomerCancelPatch�j� }�(j� }�(j� Kj� KRuj� }�(j� K j� KHuuj� }�(j� }�(j� K j� KHuj� }�(j� Kj� KHuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jG h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKHhuK hvKRhwKubhxj� u}�(j� ]�(}�(j� �j� �6({String? customerPhone, String? customerDisplayName})�j� K	j� �ProjectCustomerCommitPatch�j� }�(j� }�(j� K#j� Kguj� }�(j� Kj� Kauuj� }�(j� }�(j� K*j� Kauj� }�(j� Kj� Kauuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jW h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKahuKhvKghwK#ubhxjR hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K'j� Kiuj� }�(j� Kj� Kiuuj� }�(j� }�(j� K$j� Kiuj� }�(j� K#j� Kiuuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&je h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKihuKhvKihwK'ubhxjR hy]�u}�(j� �j� �({required int totalAmount})�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K{uj� }�(j� Kj� Kouuj� }�(j� }�(j� K%j� Kouj� }�(j� Kj� Kouuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jt h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htKohuKhvK{hwKubhxjR hy]�uej� �j� Kj� �ProjectCustomerCommitPatch�j� }�(j� }�(j� Kj� K|uj� }�(j� K j� K`uuj� }�(j� }�(j� K j� K`uj� }�(j� Kj� K`uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK`huK hvK|hwKubhxj� u}�(j� ]�(}�(j� �j� �({String? customerVpa})�j� K	j� �ProjectCustomerPaymentPatch�j� }�(j� }�(j� K$j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K+j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK$ubhxj� hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K(j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� K$j� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK(ubhxj� hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj� hy]�uej� �j� Kj� �ProjectCustomerPaymentPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� K!j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� �()�j� K	j� �ProjectCustomerCodPatch�j� }�(j� }�(j� KEj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K'j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKEubhxj� hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K$j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K!j� K�uj� }�(j� K j� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK$ubhxj� hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj� hy]�uej� �j� Kj� �ProjectCustomerCodPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� �()�j� K	j� � ProjectCustomerBankTransferPatch�j� }�(j� }�(j� K(j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K0j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK(ubhxj  hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K-j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K*j� K�uj� }�(j� K)j� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK-ubhxj  hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j" h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj  hy]�uej� �j� Kj� � ProjectCustomerBankTransferPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� K&j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j/ h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� Xd  ({ProjectState? state, int? totalAmount, int? amountReceivedByShop, List<LineItem>? lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, int? unreadCountForShopkeeper})�j� K	j� �ProjectOperatorPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K$j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j? h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj: hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K!j� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jM h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwK!ubhxj: hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuj� }�(j� }�(j� K%j� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j\ h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huKhvK�hwKubhxj: hy]�uej� �j� Kj� �ProjectOperatorPatch�j� }�(j� }�(j� Kj� K�uj� }�(j� K j� K�uuj� }�(j� }�(j� Kj� K�uj� }�(j� Kj� K�uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&ji h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK�huK hvK�hwKubhxj� u}�(j� ]�(}�(j� �j� �9({required String revertedByUid, required String reason})�j� K	j� �ProjectOperatorRevertPatch�j� }�(j� }�(j� K#j� Muj� }�(j� Kj� Muuj� }�(j� }�(j� K*j� Muj� }�(j� Kj� Muuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&jy h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htMhuKhvMhwK#ubhxjt hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(j� K'j� Muj� }�(j� Kj� Muuj� }�(j� }�(j� K$j� Muj� }�(j� K#j� Muuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htMhuKhvMhwK'ubhxjt hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� M'uj� }�(j� Kj� Muuj� }�(j� }�(j� K%j� Muj� }�(j� Kj� Muuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htMhuKhvM'hwKubhxjt hy]�uej� �j� Kj� �ProjectOperatorRevertPatch�j� }�(j� }�(j� Kj� M(uj� }�(j� K j� M
2126: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5432: );��	      });�h?�M      test('applyCustomerPatch only writes customer-owned fields', () async {��         // Seed a project first.��        await fakeFirestore��             .collection('shops')��)            .doc('sunil-trading-company')��#            .collection('projects')��            .doc('p1')��#            .set(<String, Object?>{��,          'shopId': 'sunil-trading-company',��          'customerId': 'c1',��          'state': 'draft',��          'totalAmount': 25000,��$          'amountReceivedByShop': 0,��        });�h?�&        await repo.applyCustomerPatch(��          'p1',��%          const ProjectCustomerPatch(��            occasion: 'shaadi',��&            unreadCountForCustomer: 0,��          ),��
2127: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5433: );�h?�(        final snap = await fakeFirestore��             .collection('shops')��)            .doc('sunil-trading-company')��#            .collection('projects')��            .doc('p1')��            .get();�h?�;        expect(snap.data()!['occasion'], equals('shaadi'));��:        // Operator and system fields must not be touched.��;        expect(snap.data()!['totalAmount'], equals(25000));��@        expect(snap.data()!['amountReceivedByShop'], equals(0));��7        expect(snap.data()!['state'], equals('draft'));��	      });��    });��  });�hNh?�P// -----------------------------------------------------------------------------��
2147: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:2978: deprecated���detail��c({required String sessionId, required String personaLabel, String? deviceId, DateTime? lastSeenAt})��kind�K	�name��DecisionCircleParticipant��range�}�(�end�}�(�	character�K"�line�Ku�start�}�(j<_  Kj=_  Kuu�selectionRange�}�(j:_  }�(j<_  K)j=_  Kuj>_  }�(j<_  Kj=_  Kuuu}�(j2_  �j3_  �(Map<String, dynamic> json)�j5_  K	j6_  �fromJson�j8_  }�(j:_  }�(j<_  K0j=_  Kuj>_  }�(j<_  Kj=_  Kuuj@_  }�(j:_  }�(j<_  K,j=_  Kuj>_  }�(j<_  K$j=_  Kuuuej2_  �j5_  Kj6_  �DecisionCircleParticipant�j8_  }�(j:_  }�(j<_  Kj=_  Kuj>_  }�(j<_  K j=_  Kuuj@_  }�(j:_  }�(j<_  Kj=_  Kuj>_  }�(j<_  Kj=_  Kuuu}�(j/_  ]�(}�(j2_  �j3_  ��({required String projectId, required String shopId, required String primaryCustomerUid, @Default(<DecisionCircleParticipant>[]) List<DecisionCircleParticipant> participants, String? currentActivePersona, required DateTime createdAt})�j5_  K	j6_  �DecisionCircle�j8_  }�(j:_  }�(j<_  Kj=_  K3uj>_  }�(j<_  Kj=_  K#uuj@_  }�(j:_  }�(j<_  Kj=_  K#uj>_  }�(j<_  Kj=_  K#uuu}�(j2_  �j3_  �(Map<String, dynamic> json)�j5_  K	j6_  �fromJson�j8_  }�(j:_  }�(j<_  K%j=_  K6uj>_  }�(j<_  Kj=_  K5uuj@_  }�(j:_  }�(j<_  K!j=_  K5uj>_  }�(j<_  Kj=_  K5uuuej2_  �j5_  Kj6_  �DecisionCircle�j8_  }�(j:_  }�(j<_  Kj=_  K7uj>_  }�(j<_  K j=_  K"uuj@_  }�(j:_  }�(j<_  Kj=_  K"uj>_  }�(j<_  Kj=_  K"uuue���3packages\lib_core\lib\src\models\inventory_sku.dart�� d730583ec38b3872b5e2a0b20142c559�]�(}�(�children�]�(}�(�
2148: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3041: j�a  �ProjectState�j�a  }�(j�a  }�(j�a  Kj�a  K*uj�a  }�(j�a  K j�a  Kuuj�a  }�(j�a  }�(j�a  Kj�a  Kuj�a  }�(j�a  Kj�a  Kuuu}�(j�a  ]�(}�(j�a  ��detail�X�  ({required String projectId, required String shopId, required String customerId, required String customerUid, String? occasion, @Default(0) int unreadCountForCustomer, @Default(ProjectState.draft) ProjectState state, @Default(0) int totalAmount, @Default(0) int amountReceivedByShop, @Default(<LineItem>[]) List<LineItem> lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, @Default(0) int unreadCountForShopkeeper, String? lastMessagePreview, DateTime? lastMessageAt, DateTime? updatedAt, required DateTime createdAt})�j�a  K	j�a  �Project�j�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K=uuj�a  }�(j�a  }�(j�a  Kj�a  K=uj�a  }�(j�a  Kj�a  K=uuu}�(j�a  �j�a  �(Map<String, dynamic> json)�j�a  K	j�a  �fromJson�j�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuj�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuu}�(j�a  �j�a  �()�j�a  K	j�a  hjj�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuj�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  Kj�a  K�uuu}�(j�a  �j�a  Kj�a  �zeroCommissionSatisfied�j�a  }�(j�a  }�(j�a  KJj�a  K�uj�a  }�(j�a  Kj�a  K�uuj�a  }�(j�a  }�(j�a  K"j�a  K�uj�a  }�(j�a  Kj�a  K�uuuej�a  �j�a  Kj�a  �Project�j�a  }�(j�a  }�(j�a  Kj�a  K�uj�a  }�(j�a  K j�a  K<uuj�a  }�(j�a  }�(j�a  K
2149: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3043: deprecated���detail��1({String? occasion, int? unreadCountForCustomer})��kind�K	�name��ProjectCustomerPatch��range�}�(�end�}�(�	character�K�line�K4u�start�}�(jb  Kj b  K+uu�selectionRange�}�(jb  }�(jb  K$j b  K+uj!b  }�(jb  Kj b  K+uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K!j b  K6uj!b  }�(jb  Kj b  K6uuj#b  }�(jb  }�(jb  Kj b  K6uj!b  }�(jb  Kj b  K6uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K@uj!b  }�(jb  Kj b  K9uuj#b  }�(jb  }�(jb  K%j b  K9uj!b  }�(jb  Kj b  K9uuuejb  �jb  Kjb  �ProjectCustomerPatch�jb  }�(jb  }�(jb  Kj b  KAuj!b  }�(jb  K j b  K*uuj#b  }�(jb  }�(jb  Kj b  K*uj!b  }�(jb  Kj b  K*uuu}�(jb  ]�(}�(jb  �jb  �7({@Default(ProjectState.cancelled) ProjectState state})�jb  K	jb  �ProjectCustomerCancelPatch�jb  }�(jb  }�(jb  K#j b  KKuj!b  }�(jb  Kj b  KIuuj#b  }�(jb  }�(jb  K*j b  KIuj!b  }�(jb  Kj b  KIuuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K'j b  KMuj!b  }�(jb  Kj b  KMuuj#b  }�(jb  }�(jb  K$j b  KMuj!b  }�(jb  K#j b  KMuuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  KQuj!b  }�(jb  Kj b  KOuuj#b  }�(jb  }�(jb  K%j b  KOuj!b  }�(jb  Kj b  KOuuuejb  �jb  Kjb  �ProjectCustomerCancelPatch�jb  }�(jb  }�(jb  Kj b  KRuj!b  }�(jb  K j b  KHuuj#b  }�(jb  }�(jb  K j b  KHuj!b  }�(jb  Kj b  KHuuu}�(jb  ]�(}�(jb  �jb  �6({String? customerPhone, String? customerDisplayName})�jb  K	jb  �ProjectCustomerCommitPatch�jb  }�(jb  }�(jb  K#j b  Kguj!b  }�(jb  Kj b  Kauuj#b  }�(jb  }�(jb  K*j b  Kauj!b  }�(jb  Kj b  Kauuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K'j b  Kiuj!b  }�(jb  Kj b  Kiuuj#b  }�(jb  }�(jb  K$j b  Kiuj!b  }�(jb  K#j b  Kiuuu}�(jb  �jb  �({required int totalAmount})�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K{uj!b  }�(jb  Kj b  Kouuj#b  }�(jb  }�(jb  K%j b  Kouj!b  }�(jb  Kj b  Kouuuejb  �jb  Kjb  �ProjectCustomerCommitPatch�jb  }�(jb  }�(jb  Kj b  K|uj!b  }�(jb  K j b  K`uuj#b  }�(jb  }�(jb  K j b  K`uj!b  }�(jb  Kj b  K`uuu}�(jb  ]�(}�(jb  �jb  �({String? customerVpa})�jb  K	jb  �ProjectCustomerPaymentPatch�jb  }�(jb  }�(jb  K$j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K+j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K(j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  K$j b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  �ProjectCustomerPaymentPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  K!j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  �()�jb  K	jb  �ProjectCustomerCodPatch�jb  }�(jb  }�(jb  KEj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K'j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K$j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K!j b  K�uj!b  }�(jb  K j b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  �ProjectCustomerCodPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  �()�jb  K	jb  � ProjectCustomerBankTransferPatch�jb  }�(jb  }�(jb  K(j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K0j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K-j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K*j b  K�uj!b  }�(jb  K)j b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  � ProjectCustomerBankTransferPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  K&j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  Xd  ({ProjectState? state, int? totalAmount, int? amountReceivedByShop, List<LineItem>? lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, int? unreadCountForShopkeeper})�jb  K	jb  �ProjectOperatorPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K$j b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K!j b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuj#b  }�(jb  }�(jb  K%j b  K�uj!b  }�(jb  Kj b  K�uuuejb  �jb  Kjb  �ProjectOperatorPatch�jb  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  K j b  K�uuj#b  }�(jb  }�(jb  Kj b  K�uj!b  }�(jb  Kj b  K�uuu}�(jb  ]�(}�(jb  �jb  �9({required String revertedByUid, required String reason})�jb  K	jb  �ProjectOperatorRevertPatch�jb  }�(jb  }�(jb  K#j b  Muj!b  }�(jb  Kj b  Muuj#b  }�(jb  }�(jb  K*j b  Muj!b  }�(jb  Kj b  Muuu}�(jb  �jb  �()�jb  K	jb  hjjb  }�(jb  }�(jb  K'j b  Muj!b  }�(jb  Kj b  Muuj#b  }�(jb  }�(jb  K$j b  Muj!b  }�(jb  K#j b  Muuu}�(jb  �jb  �()�jb  Kjb  �toFirestoreMap�jb  }�(jb  }�(jb  Kj b  M'uj!b  }�(jb  Kj b  Muuj#b  }�(jb  }�(jb  K%j b  Muj!b  }�(jb  Kj b  Muuuejb  �jb  Kjb  �ProjectOperatorRevertPatch�jb  }�(jb  }�(jb  Kj b  M(uj!b  }�(jb  K j b  M
2157: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96413: .collection('decision_circles')
2169: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97984: .collection('decision_circles')
2185: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:101326: � �� �� �)� �3� �>� �K� �X� �b� �s� ��� ��� ��� ��� ��� ��� ��� ��� ��� �� �� �E� �V� �`� �v� ��� ��� ��� ��� ��� ��� �� �� �"� �2� �E� �P� �h� �o� ��� ��� ��� ��� ��� ��� ��� �CustomerAppkey$creationLocationd_0dea112b090073317d4buildcontextref[APP] CustomerApp.build() calledwrapWidthrouterwatch[APP] routerProvider watchedonboarding[APP] onboardingProvider watched — isLoading=isLoading, hasError=, hasValue=hasValueisElderisLargeTextelderTierActivethemeDatadata_buildThemethemeTokenstitleSunil Trading CompanydebugShowCheckedModeBannertheme_buildDefaultThemethemeAnimationDurationrouterConfigtokensisElderTierextuseMaterial3colorSchemeseedColorprimaryColorHexreplaceFirst#radix|4278190080extensionsdefaultExt_curatedShortlistRepoProviderfirestoreshopIdProviderread_inventorySkuRepoProvidercuratedShortlistsPreviewProviderreposhortlistslistAllmapsoccasionTagoccasionoccasionLabeltitleDevanagariskuCountskuIdsInOrderlengthtoListgrowablecuratedShortlistByOccasionProvidercallallShortlistscastfirstWhereorElsedependenciesnameshortlistSkusProvidershortlistfutureskuReposkusgetByIdsskuMap:sync-for-iteratoriteratormoveNextcurrent[]=skuIdwhereidcontainsKey[]allActiveSkusProvideractiveisActiveinStocksortabbasePricecompareToskuByIdProviderwatchByIdChatStatemessagespendingMessageIdsthreadisLoadingOlderhasOlderMessagescopyWithChatController_log_messagesSub_acceptingProposal_projectIdargonDisposecancelshopIdauthProviderusercurrentUserthreadRefcollectionshopsdocchatThreadsthreadSnapgetexiststhreadIdthreadDataprojectIdcustomerUiduidcustomerDisplayNamedisplayNameparticipantUidscreatedAtunreadCountForCustomerunreadCountForShopkeepersetchatThreadRepoapplyParticipantPatch_startMessageListenerinitialMessages_fetchMessages>=sendTexttextstatemessageId_nowoptimisticMessageauthorUidauthorRoletypesentAttextBodyaddcustomerreadByUidsupdatednewPendingremoveacceptPriceProposalproposalMsgmisPriceProposalproposedPricetargetLineItemIdlineItemIdprojectRefprojectslineItemNotFoundrunTransactiontxnsnapcurrentStatedraftnegotiatingrawItemslineItemsupdatedItemsskuNametotalAmountlineItemFoundrawitemfinalPriceeffectivePricetoIntunitPriceInrqtyquantity+*warningacceptPriceProposal: lineItemId= not found in project= — abortingupdateupdatedAtsysMsgRefsystem₹ पर  पक्का हुआmaxAttemptstimeoutacceptPriceProposal: surfacing lineItemNotFound to UIlineItemNotFound:invalidateinfoprice proposal accepted: messageId=eacceptPriceProposal failed: logloadOlderMessagesoldestMessageisNotEmptyfirstqueryorderBydescendinglimitstartAftertoIso8601StringolderMessagesdocsmergedaddAlllimitToLastsnapshotsincludeMetadataChangessourcelistenanyrmcontainsconfirmedIdstoSetpendingMessagescancelOnErroronDoneonErrorchatControllerProviderfamilyCustomerChatScreenstringscreateState_CustomerChatScreenState_hasMarkedReadchatAsyncwidgetbackgroundColorshopBackgroundbodychildopsAppNotAuthorizedstylebodyDevaorderSuffixsubstring-toUpperCasethreadTitlechatThreadTitleWithOrderloadingappBarshopSurfaceiconThemecolorshopPrimaryshopAccenterrorerrchatStateaddPostFrameCallbackmarkThreadAsReadcurrentUiddebugLabeldeliveryStatusesmsgdraftStateproposalMetadatalineItemliisAcceptedoriginalPricecurrentUserUidonSendTextnotifieronLoadOlderonBackonAcceptProposalReadTrackingControllerbatchbatchCount>commitreadTrackingProviderreadStatusLabelothersisEmptyreadStatusSeenreadStatusSeenByCountOnboardingStatelocaleCodeshopOnboardingController[ONBOARDING] build() ENTERED[ONBOARDING] authProvider OK[ONBOARDING] shopId=existing[ONBOARDING] currentUser=nullsignInAnonymousReading shop doc...shopDocactiveFromDayshopLifecycleChangedAtdpdpRetentionUntilShop doc read failed: Reading theme doc...themeDocTheme doc read failed: Firestore reads done, getting SharedPreferences...prefsSharedPreferences loaded, resolving locale...remoteConfiguserOverridegetStringOnboarding complete — locale=, shop=toggleLocalenewCodehiennewStringssetStringrefreshTheme_fallbackShopbrandNamebrandNameEnglishbrandNameDevanagariownerUidmarketmarketArea_normalizeTimestampvaluetoDateonboardingControllerProvider_localePrefsKeySplashScreen_SplashScreenState_controller_fadeAnimation_scaleAnimationinitStatevsyncdurationcurvedparentcurvebeginendanimateforwardfromdisposeopacityscalemainAxisAlignmentchildrenwidthheightdecorationshapegradientborder__SplashScreenState&State&SingleTickerProviderStateMixin_ticker_tickerModeNotifier was disposed with an active Ticker.runtimeType created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active. The Ticker must be disposed before calling super.dispose().describeForErrorThe offending ticker wasremoveListener_updateTickercreateTickeronTick is a SingleTickerProviderStateMixin but multiple tickers were created.A SingleTickerProviderStateMixin can only be used as a TickerProvider once.created by _updateTickerModeNotifieractivatemutednewNotifieraddListenerdebugFillPropertiespropertiestickerDescription#0#0#0#3#0#3#isSet#0#1#0#1#isSet#0#5#0#5#isSet#0#7#0#7#isSetactive but mutedinactive and mutedinactivetickerdescriptionshowSeparatordefaultValuepwauthProviderInstanceProvider_TimelineEntrylabeltimestampisCurrentOrderDetailScreenprojectAsyncforegroundColorshopTextOnPrimaryordersTitleh2DevafontSizebackgrounddecorationColordecorationStyledecorationThicknessfontFamilyfontFamilyFallbackfontFeaturesfontStylefontVariationsfontWeightforegroundinheritleadingDistributionletterSpacinglocaleoverflowpackageshadowstextBaselinewordSpacingprojectemptyOrdersList_buildDetailshortIdpaddingcrossAxisAlignmentborderRadiusboxShadowmonoNumeralshopTextPrimaryorderItemCount · #fontFamilyEnglishBodyshopTextSecondaryorderStatusLabel_buildTimelineonPressed_generateAndShareInvoiceiconorderDownloadReceiptsidetextStylelineItemsHeader_buildLineItemsentries_buildTimelineEntriesi<entryisFirstisLastcommittedAttimelineCommittedpaidAtudhaarLedgerIdtimelineUdhaarStartedtimelinePaidtimelineBankTransferPendingdeliveredAttimelineDeliveringtimelineDeliveredclosedAttimelineClosedtimelineCancelledtimelineDraftshopDivider×mountedshowSnackBarcontentreceiptGeneratingsnackBarAnimationStyledevaDisplaydevaBodydevaBodyItalicmonotemplatedevaDisplayFontdevaBodyFontdevaBodyFontItalicmonoFontcontaineronboardingStatecustomerNamereceiptCustomerFallbackpayloadshopTokenspdfBytesgeneratetempDirdatefileNamefilepath/writeAsBytesflushmodesubjectreceiptShareSubjectreceiptGenerationErrorshade700_TimelineRowactiveColortextColorshopTextMuted_formatDatehouramPmPMAMminminutetoStringpadLeft0day monthNamemonthyear, :customerProjectDetailProviderprojectCustomerUidlastMessageAtOrderListScreenprojectsAsyncnoOrdersYettextAlignonRefreshitemCountseparatorBuilder__itemBuilderctx_OrderCardstateLabelonTap/orders/withValuesalphabluecolorSpacegreenredcaptionDevaâ‚¹lastMessagePreviewmaxLines_stateLabelstateBadgeDraftstateBadgeNegotiatingstateBadgeCommittedstateBadgePaidstateBadgeDeliveringstateBadgeAwaitingVerificationstateBadgeClosedstateBadgeCancelledcustomerProjectsProviderisEqualToarrayContainsarrayContainsAnyisGreaterThanisGreaterThanOrEqualToisLessThanisLessThanOrEqualToisNotEqualToisNullwhereInwhereNotInisElderTierProviderpersonaStateLargeTextNotifier_loadgetBoollarge_text_enabledtogglesetBoolLargeTextTogglesizelargeTextToggleLabelonChangedlargeTextProviderPersonamemummyJipapaJibhabhidadichachaJiothervalues#index#name_enumToStringPersona._namePersonaStatepersonacustomLabeldisplayLabelPersonaNotifierindexgetIntpersona_indexpersona_custom_labelsetPersonasetIntcurrent_shop_idcurrent_user_uiddecision_circlescurrentActivePersonapersonaDisplayLabelmergePersonaToggleButtonguestModeEnabledguest_mode_enabled_showPersonaSheetmainAxisSizecustomLabelControllerbuildersetSheetStatepersonaSheetTitlespacingrunSpacingpisSelectedselectedselectedColoronSelectedpopcontrollermaxLengthhintTextpersonaCustomLabelHinthintStyleonSubmittedtrimthenPersonaAppBarIndicatorpersonaProviderCommitFlowStageidleenteringPhoneawaitingOtpcommittingcommittedCommitFlowStage.CommitFlowStatestageverificationIdphoneE164errorMessagecommittedProjectCommitController_cooldownTimer_otpCooldownSecondsotpCooldownSecondsstartCommitneedsOtpisAnonymous_executeCommitcustomerPhonephoneNumbersendOtpresultrequestPhoneVerification_startCooldownOTP send failed: verifyOtpAndCommitotpCodecustomerRepocoordinatorupgradeAnonymousToPhonelogEventparameterscallOptionsOTP verify failed: projectRepoapplyCustomerCommitPatchgetByIdpost-commit read failed (commit succeeded): project committed: commit transaction failed: messagecommit failed (network/unknown): unknownretrytimer<=_mapAuthErrorcodeotpInvalidCodeotpCodeExpiredinvalidPhoneNumbernetworkquotaExhaustedcommitControllerProviderCommitScreen_CommitScreenState_phoneController_otpController_phoneFormKey_otpFormKeycommitAsyncdraftAsynccommitButtonPakkaelevationscrolledUnderElevationflowState_buildOrderSummary_buildPhoneInput_buildOtpInput_buildCommitting_buildConfirmation_buildErroremptyDraftListitemstotal × ₹_buildCommitBartoporderTotalLabeltapTargetMinshopCommitfontFamilyDevanagariBodyotpPromptBhaiyaNeedsItkeyboardTypeautovalidateModevalidatordigitsreplaceAll[^0-9]validationRequirednormalizedstartsWith91labelTextphoneInputLabellabelStyleprefixText+91 prefixStylefocusedBorderborderSidecooldownisCoolingDownvalidate+91disabledBackgroundColorwithOpacitydisabledForegroundColorotpResendCountdownotpSendButtonotpCodeLabelcounterTextotpVerifyButtonwatchedStatetweensemanticLabelOrder confirmedcommitSuccessTitle/project//paymentproceedToPaymenterrorTextcommitFailedErrorDraftStateDraftController[DRAFT] querying drafts for uid=, shopId=[DRAFT] query succeeded, docs=st[DRAFT] query FAILED: [DRAFT] stack: addSkuskualreadyExistsnewItemnameDevanagari_createDraftProject_updateDraftLineItemsremoveLineItem_deleteProjectupdateQuantitynewQuantitynotesundoRemoveLineItemcancelDraftapplyCustomerCancelPatchfoldsumlineTotalInrprojectDatacustomerIdamountReceivedByShoplineItemsCounttoJsondcEnabledprimaryCustomerUidparticipantssessionIdpersonaLabelमैंlastSeenAtdelete_generateIddraftControllerProviderDraftListScreenonBrowseonTalkToBhaiyaonCommitmyListTitle_buildEmptyState_buildItemsList_computeTotalskuAddToListdirectionalignmentRemove itemonDismissedremovedItemdraftItemRemovedactiondraftUndoRemoveonRemoveonQuantityChangedconfirmeddraftQtyHighTitledraftQtyHighBodyactionsdraftQtyHighCanceldraftQtyHighConfirm_buildBottomBardraftTotalLabelskuTalkToBhaiya_DraftLineItemTileDecrease quantityIncrease quantityconstraintsminWidthminHeight_QuantityButtonPaymentFlowStagelaunchingawaitingReturnrecordingpaidPaymentFlowStage.PaymentFlowStatePaymentControllerlaunchUpiPaymentshopVpashopNameupiUrilaunching UPI intent: canLaunchnoUpiAppUPI launch failed: launchFailedselectCodapplyCustomerCodPatchCOD selected: COD selection failed: COD failed (network/unknown): selectBankTransferapplyCustomerBankTransferPatchbank transfer reported: bank transfer failed: bank transfer failed (network/unknown): confirmPaymentcustomerVpaapplyCustomerPaymentPatchpayment recorded: payment recording failed: payment failed (network/unknown): paymentControllerProviderPaymentScreenpaymentAsyncupiPayButton_buildPaymentOptions_buildLoading_buildAwaitingReturn_buildSuccessupiVpa_showOtherMethodspaymentOtherMethodsPayment processingpaymentProcessingpaymentSuccessPakkaPayment successfulpaymentSuccessViewOrder/landingpaymentSuccessBackHomenoUpiAppFoundpaymentFailedPayment errorsheetContextcodOption_showCodConfirmationhasBankDetailsbankTransferOption_showBankDetailsdialogContextcodConfirmNotecodConfirmButtonisScrollControlledbankAccountNumberLabelbankAccountNumberbankIfscLabelbankIfscbankAccountHolderLabelbankAccountHolderNamebankBranchLabelbankBranchUPIbankTransferMarkPaid_OtherMethodTile_BankDetailRowonLongPressCopiedDeactivationBannershopLifecycleonFaqTaponExportTapretentionDaysdifferenceinDaysclampbannerTextshopPurgeScheduledBannershopDeactivatingBannerbottomshopDeactivationFaqTitledataExportCtaDeactivationFaqScreen_faqItemदुकान क्यों बंद हो रही है?मेरे पैसे का क्या होगा?मेरे ऑर्डर का क्या होगा?उधार खाता?मेरा डेटा कब तक सुरक्षित है?आपका डेटा  दिन तक सुरक्षित है। उसके बाद हटा दिया जाएगा।questionanswerPresenceBannerpresenceStatuspresenceMessagereturnTimehasAwayVoiceNoteonPlayVoiceNoteavailableresolvedStringsreturnTextpresenceReturnBy_statusIcontooltippresenceListenVoiceCustomerUdhaarScreenledgersAsyncudhaarScreenTitlefontFamilyDevanagariDisplayledgersudhaarNoLedgersopenlisClosedclosed_buildSummaryCardudhaarOpenLedgersledger_buildLedgerCardudhaarClosedLedgersopenLedgerstotalBaakirunningBalanceudhaarTotalBaakiudhaarOpenAccountsCountudhaarOriginalAmountPrefix: ₹recordedAmountudhaarSettledBadgeudhaarBaakiLabelpartialPaymentReferencesudhaarPartialPaymentCountreminderCountLifetimeudhaarRemindersSentCountledgerId_udhaarLedgerRepoProvider_customerUdhaarLedgersProviderwatchByCustomerFirebaseOptionsdefaultTargetPlatformkIsWebTargetPlatformDefaultFirebaseOptionsandroidioscurrentPlatformDefaultFirebaseOptions are not supported for this platform.fbmainauthProviderInstanceProvider must be overridden in main.dartoptionsResolved shopId=firebaseAuthsetCustomKeysetUserPropertyanalyticscrashlyticsoverridesoverrideWithValueurinewShopIdshop re-bind requested:  (current=)stackrecordErrorfatalinformationprintDetailsreason_configureLogginglevelonRecordrecord[] loggerName: routerProviderinitialLocationredirectmatchedLocation/unresolved-shophasErrorisReadyisOnSplashisOnLandingroutesinnerRefpreviewsfeaturedProductslifecycledeactivationBanner/deactivation-faqpresenceBanneronShortlistTap/shortlist/onGreetingPlayautoPlayGreetingonPresenceVoiceNotepreviewShortlistshasGreetingVoiceNotegreetingVoiceNoteIdgreetingDurationSecondscurrentLocaleCodeonLocaleToggleonMyListTap/draftonOrdersTap/ordersonUdhaarTap/udhaaronDeactivationFaqTaponProductTap/sku/shellRefshellOnboardingonVoiceNotepageBuilderpageKey/chat/commit/project/:id/commitpathParameters/project/:id/payment/orders/:idretentionUntil/shortlist/:occasionTagshortlistAsyncskusAsyncemptyShortlistNotYetCuratedonSkuTap/sku/:skuIdskuAsyncgoldenHourUrlfallbackPhotoUrlsworkingUrlgoldenHourPhotoUrlworkingLightPhotoUrlonAddToList/project/:id/chat_buildTransitionPagetransitionsBuilderanimationsecondaryAnimationpositiontransitionDurationfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/app.dartMaterialAppsRGBfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/chat/customer_chat_screen.dartTextCenterScaffoldAppBarCircularProgressIndicatorYugmaErrorBannerpendingdeliveredChatScreenuser_locale_overridecentercircleयुTiro Devanagari Hindifile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/onboarding/splash_screen.dartContainerSizedBoxयुगम दुकानmaterialColumnScaleTransitionFadeTransitionTickers used by AnimationControllers should be disposed by calling dispose() on the AnimationController itself. Otherwise, the ticker will leak.If a State is used for multiple AnimationController objects, or if it is passed to other objects and those objects might use it more than one time in total, then instead of mixing in a SingleTickerProviderStateMixin, use a regular TickerProviderStateMixin.file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_detail_screen.dartstartExpandedRowdeliveringMaterialIconsDownload receiptIconOutlinedButtonSingleChildScrollViewawaitingVerificationcancelledDividerPaddingSnackBarIntrinsicHeightfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_list_screen.dartYugmaListSkeletonListViewRefreshIndicatorSpacerellipsisInkWellfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/large_text_toggle.dartMuktaSwitchमम्मी जीपापा जीभाभीदादीचाचा जीकोई औरfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/persona_toggle.dartMaterialnoneChoiceChipWrapsolidTextFieldStatefulBuilderNot signed inauth_phone_verifiedinvalidCodecodeExpiredfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/commit_screen.dartstretchspaceBetweenElevatedButtonSafeAreaonUserInteractionTextFormFieldFormBuilderTextButtonTransformTweenAnimationBuilderdecision_circle_enabledfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_list_screen.dartendToStartSnackBarActionAlertDialogDismissibleIconButtonexternalApplicationfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/payment_screen.dartGestureDetectorpurgedfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dartpurgeScheduledसुनील भैया ने दुकान बंद करने का फ़ैसला किया है। यह उनका निजी फ़ैसला है।अगर आपने भुगतान किया है और ऑर्डर पूरा नहीं हुआ, तो आपका पैसा वापस आ जाएगा।चल रहे ऑर्डर रुक गए हैं। अगर सुनील भैया ने पहले ही बना दिया है, तो डिलीवरी होगी।आपका उधार खाता जैसा है वैसा रहेगा — रुका हुआ। कोई नया भुगतान नहीं माँगा जाएगा।file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/presence_banner.dartawaybusyWithCustomeratEventfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dartAIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_81:934939527575:android:f6700e7b887be9c298dcd2934939527575yugma-dukaan-devyugma-dukaan-dev.firebasestorage.appAIzaSyALRsfjo7C8QD1hODxP6YB9xrSK94mgCwk1:934939527575:ios:b8d3e901fad2bab898dcd2com.yugmalabs.customerAppDefaultFirebaseOptions have not been configured for web - you can reconfigure this by running the FlutterFire CLI again.iOSmacOSDefaultFirebaseOptions have not been configured for macos - you can reconfigure this by running the FlutterFire CLI again.windowsDefaultFirebaseOptions have not been configured for windows - you can reconfigure this by running the FlutterFire CLI again.linuxDefaultFirebaseOptions have not been configured for linux - you can reconfigure this by running the FlutterFire CLI again.file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/main.dartProviderScopeALLINFOfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/routes/router.dartBharosaLandingConsumerverticalmaxdownदुकान नहीं मिलीShop could not be resolved.
2188: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905432: //   /shops/{shopId}/decision_circles/{projectId}.
2203: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905935: return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
2228: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910055: return 'Project(projectId: $projectId, shopId: $shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt, createdAt: $createdAt)';
2262: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911837: return 'ProjectOperatorPatch(state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
2269: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"class ProjectRepo|createDraft|decision_circles|currentActivePersona|primaryCustomerUid|Project\\(\" packages apps -g \"*.dart\"" in C:\Alok\Business Projects\Almira-Project
2335: apps\customer_app\lib\features\project\draft_controller.dart:309:          .collection('decision_circles')
2339: apps\customer_app\lib\features\pariwar\persona_toggle.dart:9:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
2340: apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
2342: packages\lib_core\lib\src\models\decision_circle.freezed.dart:249:  String get primaryCustomerUid => throw _privateConstructorUsedError;
2343: packages\lib_core\lib\src\models\decision_circle.freezed.dart:259:  String? get currentActivePersona => throw _privateConstructorUsedError;
2344: packages\lib_core\lib\src\models\decision_circle.freezed.dart:281:      String primaryCustomerUid,
2345: packages\lib_core\lib\src\models\decision_circle.freezed.dart:283:      String? currentActivePersona,
2346: packages\lib_core\lib\src\models\decision_circle.freezed.dart:304:    Object? primaryCustomerUid = null,
2347: packages\lib_core\lib\src\models\decision_circle.freezed.dart:306:    Object? currentActivePersona = freezed,
2348: packages\lib_core\lib\src\models\decision_circle.freezed.dart:318:      primaryCustomerUid: null == primaryCustomerUid
2349: packages\lib_core\lib\src\models\decision_circle.freezed.dart:319:          ? _value.primaryCustomerUid
2350: packages\lib_core\lib\src\models\decision_circle.freezed.dart:320:          : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
2351: packages\lib_core\lib\src\models\decision_circle.freezed.dart:326:      currentActivePersona: freezed == currentActivePersona
2352: packages\lib_core\lib\src\models\decision_circle.freezed.dart:327:          ? _value.currentActivePersona
2353: packages\lib_core\lib\src\models\decision_circle.freezed.dart:328:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
2354: packages\lib_core\lib\src\models\decision_circle.freezed.dart:349:      String primaryCustomerUid,
2355: packages\lib_core\lib\src\models\decision_circle.freezed.dart:351:      String? currentActivePersona,
2356: packages\lib_core\lib\src\models\decision_circle.freezed.dart:370:    Object? primaryCustomerUid = null,
2357: packages\lib_core\lib\src\models\decision_circle.freezed.dart:372:    Object? currentActivePersona = freezed,
2358: packages\lib_core\lib\src\models\decision_circle.freezed.dart:384:      primaryCustomerUid: null == primaryCustomerUid
2359: packages\lib_core\lib\src\models\decision_circle.freezed.dart:385:          ? _value.primaryCustomerUid
2360: packages\lib_core\lib\src\models\decision_circle.freezed.dart:386:          : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
2361: packages\lib_core\lib\src\models\decision_circle.freezed.dart:392:      currentActivePersona: freezed == currentActivePersona
2362: packages\lib_core\lib\src\models\decision_circle.freezed.dart:393:          ? _value.currentActivePersona
2363: packages\lib_core\lib\src\models\decision_circle.freezed.dart:394:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
2364: packages\lib_core\lib\src\models\decision_circle.freezed.dart:410:      required this.primaryCustomerUid,
2365: packages\lib_core\lib\src\models\decision_circle.freezed.dart:413:      this.currentActivePersona,
2366: packages\lib_core\lib\src\models\decision_circle.freezed.dart:425:  final String primaryCustomerUid;
2367: packages\lib_core\lib\src\models\decision_circle.freezed.dart:445:  final String? currentActivePersona;
2368: packages\lib_core\lib\src\models\decision_circle.freezed.dart:451:    return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
2369: packages\lib_core\lib\src\models\decision_circle.freezed.dart:462:            (identical(other.primaryCustomerUid, primaryCustomerUid) ||
2370: packages\lib_core\lib\src\models\decision_circle.freezed.dart:463:                other.primaryCustomerUid == primaryCustomerUid) &&
2371: packages\lib_core\lib\src\models\decision_circle.freezed.dart:466:            (identical(other.currentActivePersona, currentActivePersona) ||

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\reviews\\codex-phase-5b-r6.md -Tail 80" in C:\Alok\Business Projects\Almira-Project
 succeeded in 427ms:
842:  108:     // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
946:  212:       //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
1129:  390:       // Without these, all Project, Chat, Customer, Memory, and Decision
1176:  437:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
1386:  642:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
1405:  661:       // /shops/{shopId}/chatThreads/{threadId} Ã¢â‚¬â€ per PRD P2.4, SAD Ã‚Â§5
1443:  699:         // Per PRD P2.5, P2.6, P2.7 + SAD Ã‚Â§6 immutability rule.
1544:  800:       // /shops/{shopId}/decision_circles/{dcId} Ã¢â‚¬â€ per PRD P2.1, SAD Ã‚Â§5
1546:  802:       // Removable without affecting Project (PRD P2.1 design note).
1549:  805:       match /decision_circles/{dcId} {
1555:  811:         // was able to read shop A's decision circles before this fix.
1573:  829:         // Cost: one rule get() per DC create Ã¢â‚¬â€ once-per-draft under PRD P2.1
1805:  128:         .doc('thread-p1')
1808:  131:           threadId: 'thread-p1',
1817:  140:       // WS5.2 seed Ã¢â‚¬â€ decision_circle for cross-tenant isolation tests.
1821:  144:         .collection('decision_circles')
1822:  145:         .doc('dc-p1')
1825:  148:           dcId: 'dc-p1',
2029:  347:   'decision_circles',
2065: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "createDraft|ProjectRepo|amountReceivedByShop|decision_circles|decisionCircles|primaryCustomerUid" -CaseSensitive:$false | Select-Object -First 200 | ForEach-Object { "{0}:{1}: {2}" -f $_.Path,$_.LineNumber,$_.Line.Trim() }' in C:\Alok\Business Projects\Almira-Project
2068: C:\Alok\Business Projects\Almira-Project\CONTRIBUTING.md:38: - `ProjectOperatorPatch` â€” shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
2069: C:\Alok\Business Projects\Almira-Project\firestore.rules:212: //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
2082: C:\Alok\Business Projects\Almira-Project\firestore.rules:800: // /shops/{shopId}/decision_circles/{dcId} â€” per PRD P2.1, SAD Â§5
2083: C:\Alok\Business Projects\Almira-Project\firestore.rules:805: match /decision_circles/{dcId} {
2090: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1215: ï¿½nameï¿½ï¿½meï¿½ï¿½rangeï¿½}ï¿½(ï¿½endï¿½}ï¿½(ï¿½	characterï¿½Kï¿½lineï¿½Kuï¿½startï¿½}ï¿½(jï¿½j  Kjï¿½j  Kuuï¿½selectionRangeï¿½}ï¿½(jï¿½j  }ï¿½(jï¿½j  Kjï¿½j  Kujï¿½j  }ï¿½(jï¿½j  Kjï¿½j  Kuuh"}ï¿½(h$ï¿½mfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/persona_toggle.dartï¿½h&jï¿½j  h'ï¿½cC:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\pariwar\persona_toggle.dartï¿½h)ï¿½:apps\customer_app\lib\features\pariwar\persona_toggle.dartï¿½uh*h,)ï¿½ï¿½}ï¿½(h/]ï¿½(ï¿½P// =============================================================================ï¿½ï¿½4// PersonaToggle â€” P2.2 Guest Mode persona toggle.ï¿½ï¿½//ï¿½ï¿½F// AC #1: persistent button bottom-right, labeled with current personaï¿½ï¿½2// AC #2: tapping opens sheet with persona optionsï¿½ï¿½1// AC #3: selecting a persona changes the UI tierï¿½ï¿½.// AC #4: current persona displayed in top barï¿½ï¿½8// AC #5: stored in SharedPreferences, survives restartsï¿½ï¿½B// AC #6: updates DecisionCircle.currentActivePersona in Firestoreï¿½ï¿½/// AC #7: hidden when guestModeEnabled is falseï¿½ï¿½=// Edge #2: "Someone else" allows custom label (max 20 chars)ï¿½ï¿½P// =============================================================================ï¿½h?ï¿½6import 'package:cloud_firestore/cloud_firestore.dart';ï¿½ï¿½Dimport 'package:firebase_remote_config/firebase_remote_config.dart';ï¿½ï¿½'import 'package:flutter/material.dart';ï¿½ï¿½'import 'package:flutter/services.dart';ï¿½ï¿½8import 'package:flutter_riverpod/flutter_riverpod.dart';ï¿½ï¿½(import 'package:lib_core/lib_core.dart';ï¿½ï¿½<import 'package:shared_preferences/shared_preferences.dart';ï¿½h?ï¿½7/// Persona options â€” domain-grounded per P2.2 AC #2.ï¿½ï¿½enum Persona {ï¿½ï¿½  me('à¤®à¥ˆà¤‚'),ï¿½ï¿½$  mummyJi('à¤®à¤®à¥à¤®à¥€ à¤œà¥€'),ï¿½ï¿½   papaJi('à¤ªà¤¾à¤ªà¤¾ à¤œà¥€'),ï¿½ï¿½  bhabhi('à¤­à¤¾à¤­à¥€'),ï¿½ï¿½  dadi('à¤¦à¤¾à¤¦à¥€'),ï¿½ï¿½"  chachaJi('à¤šà¤¾à¤šà¤¾ à¤œà¥€'),ï¿½ï¿½  other('à¤•à¥‹à¤ˆ à¤”à¤°');ï¿½h?ï¿½  const Persona(this.label);ï¿½ï¿½  final String label;ï¿½h?ï¿½=  /// Whether this persona triggers the elder UI tier (P2.3).ï¿½ï¿½%  bool get isElder => switch (this) {ï¿½ï¿½        Persona.me => false,ï¿½ï¿½         Persona.mummyJi => true,ï¿½ï¿½        Persona.papaJi => true,ï¿½ï¿½         Persona.bhabhi => false,ï¿½ï¿½        Persona.dadi => true,ï¿½ï¿½!        Persona.chachaJi => true,ï¿½ï¿½        Persona.other => false,ï¿½ï¿½      };ï¿½hNh?ï¿½:/// Current persona state â€” stored in SharedPreferences.ï¿½ï¿½class PersonaState {ï¿½ï¿½  const PersonaState({ï¿½ï¿½    required this.persona,ï¿½ï¿½    this.customLabel,ï¿½ï¿½  });ï¿½h?ï¿½  final Persona persona;ï¿½ï¿½  final String? customLabel;ï¿½h?ï¿½  String get displayLabel =>ï¿½ï¿½5      persona == Persona.other && customLabel != nullï¿½ï¿½          ? customLabel!ï¿½ï¿½          : persona.label;ï¿½h?ï¿½&  bool get isElder => persona.isElder;ï¿½hNh?ï¿½K/// Provider for the current persona. Reads from SharedPreferences on init.ï¿½ï¿½final personaProvider =ï¿½ï¿½@    StateNotifierProvider<PersonaNotifier, PersonaState>((ref) {ï¿½ï¿½  return PersonaNotifier();ï¿½ï¿½});ï¿½h?ï¿½;class PersonaNotifier extends StateNotifier<PersonaState> {ï¿½ï¿½F  PersonaNotifier() : super(const PersonaState(persona: Persona.me)) {ï¿½ï¿½    _load();ï¿½ï¿½  }ï¿½h?ï¿½  Future<void> _load() async {ï¿½ï¿½8    final prefs = await SharedPreferences.getInstance();ï¿½ï¿½5    final index = prefs.getInt('persona_index') ?? 0;ï¿½ï¿½@    final customLabel = prefs.getString('persona_custom_label');ï¿½ï¿½6    if (index >= 0 && index < Persona.values.length) {ï¿½ï¿½      state = PersonaState(ï¿½ï¿½'        persona: Persona.values[index],ï¿½ï¿½!        customLabel: customLabel,ï¿½ï¿½      );ï¿½ï¿½    }ï¿½ï¿½  }ï¿½h?ï¿½E  // F001 fix: write persona to Firestore (P2.2 AC #6) in addition toï¿½ï¿½K  // SharedPreferences, so the shopkeeper can see who is actively browsing.ï¿½ï¿½I  Future<void> setPersona(Persona persona, {String? customLabel}) async {ï¿½ï¿½E    state = PersonaState(persona: persona, customLabel: customLabel);ï¿½ï¿½8    final prefs = await SharedPreferences.getInstance();ï¿½ï¿½7    await prefs.setInt('persona_index', persona.index);ï¿½ï¿½    if (customLabel != null) {ï¿½ï¿½A      await prefs.setString('persona_custom_label', customLabel);ï¿½ï¿½    } else {ï¿½ï¿½1      await prefs.remove('persona_custom_label');ï¿½ï¿½    }ï¿½h?ï¿½4    // Write to Firestore for shopkeeper visibility.ï¿½ï¿½	    try {ï¿½ï¿½8      final shopId = prefs.getString('current_shop_id');ï¿½ï¿½6      final uid = prefs.getString('current_user_uid');ï¿½ï¿½*      if (shopId != null && uid != null) {ï¿½ï¿½(        await FirebaseFirestore.instanceï¿½ï¿½             .collection('shops')ï¿½ï¿½            .doc(shopId)ï¿½ï¿½+            .collection('decision_circles')ï¿½ï¿½            .doc(uid)ï¿½ï¿½#            .set(<String, dynamic>{ï¿½ï¿½/          'currentActivePersona': persona.name,ï¿½ï¿½>          'personaDisplayLabel': customLabel ?? persona.label,ï¿½ï¿½)          'isElderTier': persona.isElder,ï¿½ï¿½4          'updatedAt': FieldValue.serverTimestamp(),ï¿½ï¿½$        }, SetOptions(merge: true));ï¿½ï¿½      }ï¿½ï¿½    } catch (_) {ï¿½ï¿½Q      // Firestore write is best-effort â€” don't block the local persona change.ï¿½ï¿½    }ï¿½ï¿½  }ï¿½hNh?ï¿½//// P2.2 AC #1: floating persona toggle button.ï¿½ï¿½G/// Place this in a Stack at the bottom-right of every customer screen.ï¿½ï¿½2class PersonaToggleButton extends ConsumerWidget {ï¿½ï¿½)  const PersonaToggleButton({super.key});ï¿½h?ï¿½  @overrideï¿½ï¿½5  Widget build(BuildContext context, WidgetRef ref) {ï¿½ï¿½4    // AC #7: hidden when guestModeEnabled is false.ï¿½ï¿½Y    final guestModeEnabled = FirebaseRemoteConfig.instance.getBool('guest_mode_enabled');ï¿½ï¿½:    if (!guestModeEnabled) return const SizedBox.shrink();ï¿½h?ï¿½4    final personaState = ref.watch(personaProvider);ï¿½h?ï¿½S    // F002 fix: removed hardcoded Positioned â€” parent screen controls placement.ï¿½ï¿½    return Material(ï¿½ï¿½"        color: Colors.transparent,ï¿½ï¿½        child: InkWell(ï¿½ï¿½7          onTap: () => _showPersonaSheet(context, ref),ï¿½ï¿½>          borderRadius: BorderRadius.circular(YugmaRadius.lg),ï¿½ï¿½          child: Container(ï¿½ï¿½0            padding: const EdgeInsets.symmetric(ï¿½ï¿½*              horizontal: YugmaSpacing.s3,ï¿½ï¿½(              vertical: YugmaSpacing.s2,ï¿½ï¿½            ),ï¿½ï¿½&            decoration: BoxDecoration(ï¿½ï¿½)              color: YugmaColors.surface,ï¿½ï¿½B              borderRadius: BorderRadius.circular(YugmaRadius.lg),ï¿½ï¿½+              boxShadow: YugmaShadows.card,ï¿½ï¿½!              border: Border.all(ï¿½ï¿½+                color: personaState.isElderï¿½ï¿½(                    ? YugmaColors.accentï¿½ï¿½*                    : YugmaColors.divider,ï¿½ï¿½              ),ï¿½ï¿½            ),ï¿½ï¿½            child: Row(ï¿½ï¿½-              mainAxisSize: MainAxisSize.min,ï¿½ï¿½              children: [ï¿½ï¿½                Icon(ï¿½ï¿½'                  Icons.people_outline,ï¿½ï¿½                  size: 16,ï¿½ï¿½-                  color: YugmaColors.primary,ï¿½ï¿½                ),ï¿½ï¿½7                const SizedBox(width: YugmaSpacing.s1),ï¿½ï¿½                Text(ï¿½ï¿½,                  personaState.displayLabel,ï¿½ï¿½#                  style: TextStyle(ï¿½ï¿½4                    fontFamily: YugmaFonts.devaBody,ï¿½ï¿½5                    fontSize: YugmaTypeScale.caption,ï¿½ï¿½0                    fontWeight: FontWeight.w600,ï¿½ï¿½3                    color: YugmaColors.textPrimary,ï¿½ï¿½                  ),ï¿½ï¿½                ),ï¿½ï¿½              ],ï¿½ï¿½            ),ï¿½ï¿½          ),ï¿½ï¿½
2094: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:1274: );ï¿½ï¿½      }ï¿½ï¿½      return item;ï¿½ï¿½    }).toList();ï¿½h?ï¿½    // Optimistic update.ï¿½ï¿½A    state = AsyncData(current.copyWith(lineItems: updatedItems));ï¿½h?ï¿½J    await _updateDraftLineItems(current.project!.projectId, updatedItems);ï¿½ï¿½  }ï¿½h?ï¿½P  /// Re-insert a previously removed line item (undo action from swipe dismiss).ï¿½ï¿½  ///ï¿½ï¿½H  /// C3.2 AC #2: supports the undo snackbar. If the project was deletedï¿½ï¿½=  /// (last-item removal), this re-creates the draft project.ï¿½ï¿½8  Future<void> undoRemoveLineItem(LineItem item) async {ï¿½ï¿½&    final current = state.valueOrNull;ï¿½ï¿½     if (current == null) return;ï¿½h?ï¿½6    final updatedItems = [...current.lineItems, item];ï¿½h?ï¿½    // Optimistic update.ï¿½ï¿½A    state = AsyncData(current.copyWith(lineItems: updatedItems));ï¿½h?ï¿½"    if (current.project == null) {ï¿½ï¿½D      // The project was deleted (AC #5 triggered) â€” re-create it.ï¿½ï¿½.      await _createDraftProject(updatedItems);ï¿½ï¿½    } else {ï¿½ï¿½L      await _updateDraftLineItems(current.project!.projectId, updatedItems);ï¿½ï¿½    }ï¿½ï¿½  }ï¿½h?ï¿½=  /// Cancel the draft project entirely (draft -> cancelled).ï¿½ï¿½$  Future<void> cancelDraft() async {ï¿½ï¿½&    final current = state.valueOrNull;ï¿½ï¿½;    if (current == null || current.project == null) return;ï¿½h?ï¿½;    final shopId = ref.read(shopIdProviderProvider).shopId;ï¿½ï¿½$    final projectRepo = ProjectRepo(ï¿½ï¿½,      firestore: FirebaseFirestore.instance,ï¿½ï¿½-      shopIdProvider: ShopIdProvider(shopId),ï¿½ï¿½    );ï¿½h?ï¿½/    await projectRepo.applyCustomerCancelPatch(ï¿½ï¿½!      current.project!.projectId,ï¿½ï¿½)      const ProjectCustomerCancelPatch(),ï¿½ï¿½    );ï¿½h?ï¿½    // Reset draft state.ï¿½ï¿½F    state = const AsyncData(DraftState(project: null, lineItems: []));ï¿½ï¿½  }ï¿½h?ï¿½P  // ---------------------------------------------------------------------------ï¿½ï¿½  // Private helpersï¿½ï¿½P  // ---------------------------------------------------------------------------ï¿½h?ï¿½@  Future<void> _createDraftProject(List<LineItem> items) async {ï¿½ï¿½@    final authProvider = ref.read(authProviderInstanceProvider);ï¿½ï¿½*    final user = authProvider.currentUser;ï¿½ï¿½    if (user == null) return;ï¿½h?ï¿½;    final shopId = ref.read(shopIdProviderProvider).shopId;ï¿½ï¿½1    final firestore = FirebaseFirestore.instance;ï¿½h?ï¿½$    final projectId = _generateId();ï¿½ï¿½    final now = DateTime.now();ï¿½h?ï¿½H    // C3.2 AC #3: denormalize lineItemsCount + totalAmount at creation.ï¿½ï¿½(    final totalAmount = items.fold<int>(ï¿½ï¿½      0,ï¿½ï¿½-      (sum, item) => sum + item.lineTotalInr,ï¿½ï¿½    );ï¿½ï¿½*    final projectData = <String, dynamic>{ï¿½ï¿½      'projectId': projectId,ï¿½ï¿½      'shopId': shopId,ï¿½ï¿½      'customerId': user.uid,ï¿½ï¿½      'customerUid': user.uid,ï¿½ï¿½      'state': 'draft',ï¿½ï¿½!      'totalAmount': totalAmount,ï¿½ï¿½       'amountReceivedByShop': 0,ï¿½ï¿½%      'lineItemsCount': items.length,ï¿½ï¿½9      'lineItems': items.map((e) => e.toJson()).toList(),ï¿½ï¿½"      'unreadCountForCustomer': 0,ï¿½ï¿½$      'unreadCountForShopkeeper': 0,ï¿½ï¿½0      'createdAt': FieldValue.serverTimestamp(),ï¿½ï¿½0      'updatedAt': FieldValue.serverTimestamp(),ï¿½ï¿½    };ï¿½h?ï¿½    await firestoreï¿½ï¿½        .collection('shops')ï¿½ï¿½        .doc(shopId)ï¿½ï¿½        .collection('projects')ï¿½ï¿½        .doc(projectId)ï¿½ï¿½        .set(projectData);ï¿½h?ï¿½K    // P2.1 AC #1: auto-create DecisionCircle when feature flag is enabled.ï¿½ï¿½E    // decisionCircleEnabled is a Remote Config flag (default: true).ï¿½ï¿½/    // Check via FirebaseRemoteConfig.instance.ï¿½ï¿½3    final dcEnabled = FirebaseRemoteConfig.instanceï¿½ï¿½5        .getBool(FeatureFlags.decisionCircleEnabled);ï¿½ï¿½    if (dcEnabled) {ï¿½ï¿½      await firestoreï¿½ï¿½          .collection('shops')ï¿½ï¿½          .doc(shopId)ï¿½ï¿½)          .collection('decision_circles')ï¿½ï¿½          .doc(projectId)ï¿½ï¿½!          .set(<String, dynamic>{ï¿½ï¿½        'projectId': projectId,ï¿½ï¿½        'shopId': shopId,ï¿½ï¿½'        'primaryCustomerUid': user.uid,ï¿½ï¿½        'participants': [ï¿½ï¿½          {ï¿½ï¿½"            'sessionId': user.uid,ï¿½ï¿½(            'personaLabel': 'à¤®à¥ˆà¤‚',ï¿½ï¿½7            'lastSeenAt': FieldValue.serverTimestamp(),ï¿½ï¿½          },ï¿½ï¿½
2098: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4846: deprecatedï¿½ï¿½ï¿½detailï¿½ï¿½c({required String sessionId, required String personaLabel, String? deviceId, DateTime? lastSeenAt})ï¿½ï¿½kindï¿½K	ï¿½nameï¿½ï¿½DecisionCircleParticipantï¿½ï¿½rangeï¿½}ï¿½(ï¿½endï¿½}ï¿½(ï¿½	characterï¿½K"ï¿½lineï¿½Kuï¿½startï¿½}ï¿½(jï¿½ Kjï¿½ Kuuï¿½selectionRangeï¿½}ï¿½(jï¿½ }ï¿½(jï¿½ K)jï¿½ Kujï¿½ }ï¿½(jï¿½ Kjï¿½ Kuuh"}ï¿½(h$ï¿½hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dartï¿½h&jï¿½ h'ï¿½^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dartï¿½h)ï¿½5packages\lib_core\lib\src\models\decision_circle.dartï¿½uh*h,)ï¿½ï¿½}ï¿½(h/]ï¿½(ï¿½P// =============================================================================ï¿½ï¿½'// DecisionCircle â€” Freezed model forï¿½ï¿½2//   /shops/{shopId}/decision_circles/{projectId}.ï¿½ï¿½//ï¿½ï¿½:// Per SAD Â§5 DecisionCircle (optional schema) + ADR-009.ï¿½ï¿½/// Feature-flagged via `decisionCircleEnabled`.ï¿½ï¿½//ï¿½ï¿½J// The DecisionCircle is the Pariwar pillar's core primitive â€” it tracksï¿½ï¿½H// which family member is currently looking at the phone and maintains aï¿½ï¿½G// participant history. It is OPTIONAL: deleting it does not affect theï¿½ï¿½// Project (per ADR-009 AC #5).ï¿½ï¿½P// =============================================================================ï¿½h?ï¿½<import 'package:freezed_annotation/freezed_annotation.dart';ï¿½h?ï¿½$part 'decision_circle.freezed.dart';ï¿½ï¿½part 'decision_circle.g.dart';ï¿½h?ï¿½1/// A participant session in the decision circle.ï¿½ï¿½@freezedï¿½ï¿½Bclass DecisionCircleParticipant with _$DecisionCircleParticipant {ï¿½ï¿½+  const factory DecisionCircleParticipant({ï¿½ï¿½    required String sessionId,ï¿½ï¿½!    required String personaLabel,ï¿½ï¿½    String? deviceId,ï¿½ï¿½    DateTime? lastSeenAt,ï¿½ï¿½"  }) = _DecisionCircleParticipant;ï¿½h?ï¿½J  factory DecisionCircleParticipant.fromJson(Map<String, dynamic> json) =>ï¿½ï¿½0      _$DecisionCircleParticipantFromJson(json);ï¿½hNh?ï¿½ /// The DecisionCircle document.ï¿½ï¿½@freezedï¿½ï¿½,class DecisionCircle with _$DecisionCircle {ï¿½ï¿½   const factory DecisionCircle({ï¿½ï¿½    required String projectId,ï¿½ï¿½    required String shopId,ï¿½ï¿½'    required String primaryCustomerUid,ï¿½h?ï¿½F    /// Participant sessions â€” each one represents a persona who hasï¿½ï¿½.    /// looked at this project on this device.ï¿½ï¿½+    @Default(<DecisionCircleParticipant>[])ï¿½ï¿½1    List<DecisionCircleParticipant> participants,ï¿½h?ï¿½M    /// The currently active persona label â€” updated when the device-holderï¿½ï¿½F    /// switches personas via P2.2 toggle. Shopkeeper sees this in theï¿½ï¿½8    /// project detail to know who is currently looking.ï¿½ï¿½!    String? currentActivePersona,ï¿½h?ï¿½     required DateTime createdAt,ï¿½ï¿½  }) = _DecisionCircle;ï¿½h?ï¿½?  factory DecisionCircle.fromJson(Map<String, dynamic> json) =>ï¿½ï¿½%      _$DecisionCircleFromJson(json);ï¿½hNh?ehtKhuKhvKhwK"ubhxjï¿½ hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½(Map<String, dynamic> json)ï¿½jï¿½ K	jï¿½ ï¿½fromJsonï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K0jï¿½ Kujï¿½ }ï¿½(jï¿½ Kjï¿½ Kuujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K,jï¿½ Kujï¿½ }ï¿½(jï¿½ K$jï¿½ Kuuh"}ï¿½(h$ï¿½hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dartï¿½h&j h'ï¿½^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKhuKhvKhwK0ubhxjï¿½ hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½DecisionCircleParticipantï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kujï¿½ }ï¿½(jï¿½ K jï¿½ Kuujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kujï¿½ }ï¿½(jï¿½ Kjï¿½ Kuuh"}ï¿½(h$ï¿½hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dartï¿½h&j, h'ï¿½^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKhuK hvKhwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ ï¿½ï¿½({required String projectId, required String shopId, required String primaryCustomerUid, @Default(<DecisionCircleParticipant>[]) List<DecisionCircleParticipant> participants, String? currentActivePersona, required DateTime createdAt})ï¿½jï¿½ K	jï¿½ ï¿½DecisionCircleï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K3ujï¿½ }ï¿½(jï¿½ Kjï¿½ K#uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K#ujï¿½ }ï¿½(jï¿½ Kjï¿½ K#uuh"}ï¿½(h$ï¿½hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dartï¿½h&j< h'ï¿½^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK#huKhvK3hwKubhxj7 hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½(Map<String, dynamic> json)ï¿½jï¿½ K	jï¿½ ï¿½fromJsonï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ K6ujï¿½ }ï¿½(jï¿½ Kjï¿½ K5uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K!jï¿½ K5ujï¿½ }ï¿½(jï¿½ Kjï¿½ K5uuh"}ï¿½(h$ï¿½hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dartï¿½h&jK h'ï¿½^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK5huKhvK6hwK%ubhxj7 hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½DecisionCircleï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K7ujï¿½ }ï¿½(jï¿½ K jï¿½ K"uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K"ujï¿½ }ï¿½(jï¿½ Kjï¿½ K"uuh"}ï¿½(h$ï¿½hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/decision_circle.dartï¿½h&jX h'ï¿½^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\decision_circle.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK"huK hvK7hwKubhxjï¿½ uehxjï¿½ u}ï¿½(j5  ï¿½
2099: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4909: delivering,ï¿½h?ï¿½  @JsonValue('closed')ï¿½ï¿½	  closed,ï¿½h?ï¿½%  @JsonValue('awaiting_verification')ï¿½ï¿½  awaitingVerification,ï¿½h?ï¿½  @JsonValue('cancelled')ï¿½ï¿½  cancelled,ï¿½hNh?ï¿½/// The Project document.ï¿½ï¿½///ï¿½ï¿½%/// Field partition (SAD Â§9 v1.0.4):ï¿½ï¿½:///   Customer-owned: `occasion`, `unreadCountForCustomer`ï¿½ï¿½E///   Operator-owned: `state`, `totalAmount`, `amountReceivedByShop`,ï¿½ï¿½J///                   `lineItems`, `committedAt`, `paidAt`, `deliveredAt`,ï¿½ï¿½I///                   `closedAt`, `customerDisplayName`, `customerPhone`,ï¿½ï¿½J///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,ï¿½ï¿½0///                   `unreadCountForShopkeeper`ï¿½ï¿½H///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`ï¿½ï¿½2///                   (Cloud Function writes only)ï¿½ï¿½///ï¿½ï¿½K/// Enforcement is at compile-time via the three sealed-union patch classesï¿½ï¿½J/// in `project_patch.dart`. Repository methods accept ONLY typed patches,ï¿½ï¿½;/// never `Map<String, dynamic>`. See PRD Standing Rule 11.ï¿½ï¿½@freezedï¿½ï¿½class Project with _$Project {ï¿½ï¿½  const factory Project({ï¿½ï¿½    // ---- Identity ----ï¿½ï¿½    required String projectId,ï¿½ï¿½    required String shopId,ï¿½ï¿½    required String customerId,ï¿½ï¿½     required String customerUid,ï¿½h?ï¿½:    // ---- Customer-owned fields (SAD Â§9 partition) ----ï¿½h?ï¿½F    /// Customer-owned. Set at Project creation, immutable thereafter.ï¿½ï¿½Q    /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, `dowry`, `other`.ï¿½ï¿½    String? occasion,ï¿½h?ï¿½;    /// Customer-owned. Reset to 0 on open by the customer.ï¿½ï¿½+    @Default(0) int unreadCountForCustomer,ï¿½h?ï¿½:    // ---- Operator-owned fields (SAD Â§9 partition) ----ï¿½h?ï¿½M    /// Operator-owned. State machine transitions are gated by security rulesï¿½ï¿½G    /// (special-cased `draft â†’ cancelled` by customer is allowed viaï¿½ï¿½=    /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).ï¿½ï¿½4    @Default(ProjectState.draft) ProjectState state,ï¿½h?ï¿½I    /// Operator-owned. Negotiated total in INR (paise omitted for v1 â€”ï¿½ï¿½7    /// almirah prices are round rupees at this scale).ï¿½ï¿½     @Default(0) int totalAmount,ï¿½h?ï¿½L    /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 AC #8):**ï¿½ï¿½L    /// must equal `totalAmount` at the `paid` state. Customer cannot write.ï¿½ï¿½6    /// Enforced at CI by cross-tenant integrity test.ï¿½ï¿½)    @Default(0) int amountReceivedByShop,ï¿½h?ï¿½B    /// Operator-owned. Denormalized line items for offline reads.ï¿½ï¿½4    @Default(<LineItem>[]) List<LineItem> lineItems,ï¿½h?ï¿½E    /// Operator-owned. Set when customer enters phone OTP at commit.ï¿½ï¿½    DateTime? committedAt,ï¿½ï¿½    DateTime? paidAt,ï¿½ï¿½    DateTime? deliveredAt,ï¿½ï¿½    DateTime? closedAt,ï¿½h?ï¿½G    /// Operator-owned. Read from customer_memory or UPI intent return.ï¿½ï¿½     String? customerDisplayName,ï¿½ï¿½    String? customerPhone,ï¿½ï¿½    String? customerVpa,ï¿½h?ï¿½F    /// Operator-owned. Links to the Pariwar pillar (feature-flagged).ï¿½ï¿½    String? decisionCircleId,ï¿½h?ï¿½F    /// Operator-owned. Payment method chosen by customer at checkout.ï¿½ï¿½H    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.ï¿½ï¿½    String? paymentMethod,ï¿½h?ï¿½?    /// Operator-owned. Links to the ADR-010 accounting mirror.ï¿½ï¿½    String? udhaarLedgerId,ï¿½h?ï¿½;    /// Operator-owned. Reset to 0 on open by any operator.ï¿½ï¿½-    @Default(0) int unreadCountForShopkeeper,ï¿½h?ï¿½A    // ---- System-owned fields (Cloud Function writes only) ----ï¿½h?ï¿½G    /// System-owned. Short preview of the most recent chat message forï¿½ï¿½5    /// Project list rendering without an extra read.ï¿½ï¿½    String? lastMessagePreview,ï¿½h?ï¿½K    /// System-owned. Monotonically advances via transactional get + set inï¿½ï¿½>    /// the new-message Cloud Function (SAD Â§9 invariant #3).ï¿½ï¿½    DateTime? lastMessageAt,ï¿½h?ï¿½J    /// System-owned. Server timestamp on every write regardless of actor.ï¿½ï¿½    DateTime? updatedAt,ï¿½h?ï¿½4    // ---- Timestamps (immutable after create) ----ï¿½ï¿½     required DateTime createdAt,ï¿½ï¿½  }) = _Project;ï¿½h?ï¿½8  factory Project.fromJson(Map<String, dynamic> json) =>ï¿½ï¿½      _$ProjectFromJson(json);ï¿½h?ï¿½  const Project._();ï¿½h?ï¿½K  /// True iff `amountReceivedByShop == totalAmount`. Required invariant atï¿½ï¿½H  /// the `paid` state (Triple Zero, zero-commission math, CI-enforced).ï¿½ï¿½J  bool get zeroCommissionSatisfied => amountReceivedByShop == totalAmount;ï¿½hNh?ehtKhuKhvKhwKubhxjo hy]ï¿½u}ï¿½(js ï¿½jt K
2100: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4921: ju ï¿½ProjectStateï¿½jw }ï¿½(jy }ï¿½(j{ Kj| K*uj} }ï¿½(j{ K j| Kuuj }ï¿½(jy }ï¿½(j{ Kj| Kuj} }ï¿½(j{ Kj| Kuuh"}ï¿½(h$ï¿½`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dartï¿½h&j\ h'ï¿½VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKhuK hvK*hwKubhxje u}ï¿½(jp ]ï¿½(}ï¿½(js ï¿½ï¿½detailï¿½Xï¿½  ({required String projectId, required String shopId, required String customerId, required String customerUid, String? occasion, @Default(0) int unreadCountForCustomer, @Default(ProjectState.draft) ProjectState state, @Default(0) int totalAmount, @Default(0) int amountReceivedByShop, @Default(<LineItem>[]) List<LineItem> lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, @Default(0) int unreadCountForShopkeeper, String? lastMessagePreview, DateTime? lastMessageAt, DateTime? updatedAt, required DateTime createdAt})ï¿½jt K	ju ï¿½Projectï¿½jw }ï¿½(jy }ï¿½(j{ Kj| Kï¿½uj} }ï¿½(j{ Kj| K=uuj }ï¿½(jy }ï¿½(j{ Kj| K=uj} }ï¿½(j{ Kj| K=uuh"}ï¿½(h$ï¿½`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dartï¿½h&jm h'ï¿½VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK=huKhvKï¿½hwKubhxjg hy]ï¿½u}ï¿½(js ï¿½jj ï¿½(Map<String, dynamic> json)ï¿½jt K	ju ï¿½fromJsonï¿½jw }ï¿½(jy }ï¿½(j{ Kj| Kï¿½uj} }ï¿½(j{ Kj| Kï¿½uuj }ï¿½(jy }ï¿½(j{ Kj| Kï¿½uj} }ï¿½(j{ Kj| Kï¿½uuh"}ï¿½(h$ï¿½`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dartï¿½h&j| h'ï¿½VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKubhxjg hy]ï¿½u}ï¿½(js ï¿½jj ï¿½()ï¿½jt K	ju hï¿½jw }ï¿½(jy }ï¿½(j{ Kj| Kï¿½uj} }ï¿½(j{ Kj| Kï¿½uuj }ï¿½(jy }ï¿½(j{ Kj| Kï¿½uj} }ï¿½(j{ Kj| Kï¿½uuh"}ï¿½(h$ï¿½`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dartï¿½h&jï¿½ h'ï¿½VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKubhxjg hy]ï¿½u}ï¿½(js ï¿½jt Kju ï¿½zeroCommissionSatisfiedï¿½jw }ï¿½(jy }ï¿½(j{ KJj| Kï¿½uj} }ï¿½(j{ Kj| Kï¿½uuj }ï¿½(jy }ï¿½(j{ K"j| Kï¿½uj} }ï¿½(j{ Kj| Kï¿½uuh"}ï¿½(h$ï¿½`file:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project.dartï¿½h&jï¿½ h'ï¿½VC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKJubhxjg hy]ï¿½uejs ï¿½jt Kju ï¿½Projectï¿½jw }ï¿½(jy }ï¿½(j{ Kj| Kï¿½uj} }ï¿½(j{ K j| K<uuj }ï¿½(jy }ï¿½(j{ K
2101: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4924: deprecatedï¿½ï¿½ï¿½detailï¿½ï¿½1({String? occasion, int? unreadCountForCustomer})ï¿½ï¿½kindï¿½K	ï¿½nameï¿½ï¿½ProjectCustomerPatchï¿½ï¿½rangeï¿½}ï¿½(ï¿½endï¿½}ï¿½(ï¿½	characterï¿½Kï¿½lineï¿½K4uï¿½startï¿½}ï¿½(jï¿½ Kjï¿½ K+uuï¿½selectionRangeï¿½}ï¿½(jï¿½ }ï¿½(jï¿½ K$jï¿½ K+ujï¿½ }ï¿½(jï¿½ Kjï¿½ K+uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)ï¿½3packages\lib_core\lib\src\models\project_patch.dartï¿½uh*h,)ï¿½ï¿½}ï¿½(h/]ï¿½(ï¿½P// =============================================================================ï¿½ï¿½Q// Project patches â€” the three partition-scoped patch types for Project writes.ï¿½ï¿½//ï¿½ï¿½H// This file is the compile-time enforcement of PRD Standing Rule 11 andï¿½ï¿½-// SAD v1.0.4 Â§9 field-partition discipline.ï¿½ï¿½//ï¿½ï¿½Q// **Critical design note â€” why three SEPARATE classes, not one sealed union:**ï¿½ï¿½//ï¿½ï¿½Q// If these were variants of a single sealed `ProjectPatch` class, a customer_appï¿½ï¿½V// import of `ProjectPatch` would let the compiler accept `ProjectPatch.operator(...)`ï¿½ï¿½S// calls â€” which is exactly the bug we're trying to prevent. By making them threeï¿½ï¿½P// independent classes, the Dart import graph becomes the enforcement mechanism:ï¿½ï¿½//ï¿½ï¿½X//   - `customer_app` imports ONLY `ProjectCustomerPatch` + `ProjectCustomerCancelPatch`ï¿½ï¿½Z//   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`ï¿½ï¿½7//   - Cloud Functions import ONLY `ProjectSystemPatch`ï¿½ï¿½//ï¿½ï¿½K// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CIï¿½ï¿½<// (PRD I6.12 AC #3) and by the negative compilation test atï¿½ï¿½G// `test/fails_to_compile/customer_app_constructs_operator_patch.dart`.ï¿½ï¿½//ï¿½ï¿½N// The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` andï¿½ï¿½;// `udhaar_ledger_patch.dart` follow the identical pattern.ï¿½ï¿½P// =============================================================================ï¿½h?ï¿½<import 'package:freezed_annotation/freezed_annotation.dart';ï¿½h?ï¿½import 'line_item.dart';ï¿½ï¿½import 'project.dart';ï¿½h?ï¿½"part 'project_patch.freezed.dart';ï¿½h?ï¿½P// -----------------------------------------------------------------------------ï¿½ï¿½// Customer-owned patchesï¿½ï¿½P// -----------------------------------------------------------------------------ï¿½h?ï¿½G/// Fields the customer_app is allowed to mutate on a Project document.ï¿½ï¿½///ï¿½ï¿½Q/// Partition per SAD Â§9 v1.0.4: customer-owned = `occasion` (at creation only),ï¿½ï¿½O/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replayï¿½ï¿½O/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.ï¿½ï¿½@freezedï¿½ï¿½8class ProjectCustomerPatch with _$ProjectCustomerPatch {ï¿½ï¿½&  const factory ProjectCustomerPatch({ï¿½ï¿½N    /// Write-once at Project creation. Attempting to change after the Projectï¿½ï¿½G    /// is no longer in `draft` state is rejected by the security rule.ï¿½ï¿½    String? occasion,ï¿½h?ï¿½M    /// Reset to 0 by customer on project open. Monotonic â€” cannot increaseï¿½ï¿½J    /// from customer side (the incrementing happens via new-message Cloudï¿½ï¿½M    /// Function writing to the operator's unread field, not the customer's).ï¿½ï¿½     int? unreadCountForCustomer,ï¿½ï¿½  }) = _ProjectCustomerPatch;ï¿½h?ï¿½!  const ProjectCustomerPatch._();ï¿½h?ï¿½J  /// Converts to a Firestore-ready map with only the non-null fields set.ï¿½ï¿½)  Map<String, Object?> toFirestoreMap() {ï¿½ï¿½$    final out = <String, Object?>{};ï¿½ï¿½5    if (occasion != null) out['occasion'] = occasion;ï¿½ï¿½)    if (unreadCountForCustomer != null) {ï¿½ï¿½=      out['unreadCountForCustomer'] = unreadCountForCustomer;ï¿½ï¿½    }ï¿½ï¿½    return out;ï¿½ï¿½  }ï¿½hNh?ï¿½J/// The one cross-partition customer mutation: cancelling a draft Project.ï¿½ï¿½I/// Gated by a security rule that checks `resource.data.state == 'draft'`ï¿½ï¿½J/// (PRD I6.12 edge case #1). If the Project has advanced past draft, thisï¿½ï¿½(/// patch is rejected at the rule layer.ï¿½ï¿½@freezedï¿½ï¿½Dclass ProjectCustomerCancelPatch with _$ProjectCustomerCancelPatch {ï¿½ï¿½,  const factory ProjectCustomerCancelPatch({ï¿½ï¿½8    @Default(ProjectState.cancelled) ProjectState state,ï¿½ï¿½#  }) = _ProjectCustomerCancelPatch;ï¿½h?ï¿½'  const ProjectCustomerCancelPatch._();ï¿½h?ï¿½=  Map<String, Object?> toFirestoreMap() => <String, Object?>{ï¿½ï¿½        'state': 'cancelled',ï¿½ï¿½      };ï¿½hNh?ï¿½M/// The second cross-partition customer mutation: committing a draft Project.ï¿½ï¿½///ï¿½ï¿½P/// This is the PRD C3.4 "promote-to-operator-patch" â€” the customer_app writesï¿½ï¿½N/// operator-partition fields (`state`, `committedAt`, `amountReceivedByShop`,ï¿½ï¿½J/// `customerPhone`, `customerDisplayName`) for this ONE gated transition.ï¿½ï¿½///ï¿½ï¿½=/// Security rule gate: `state in ['draft', 'negotiating'] &&ï¿½ï¿½3/// request.auth.uid == resource.data.customerUid`.ï¿½ï¿½///ï¿½ï¿½K/// The repo method computes `totalAmount` from line items and enforces theï¿½ï¿½P/// Triple Zero invariant (`amountReceivedByShop == totalAmount`) at write time.ï¿½ï¿½@freezedï¿½ï¿½Dclass ProjectCustomerCommitPatch with _$ProjectCustomerCommitPatch {ï¿½ï¿½,  const factory ProjectCustomerCommitPatch({ï¿½ï¿½J    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).ï¿½ï¿½    String? customerPhone,ï¿½h?ï¿½H    /// Display name captured during the OTP flow (null if unavailable).ï¿½ï¿½     String? customerDisplayName,ï¿½ï¿½#  }) = _ProjectCustomerCommitPatch;ï¿½h?ï¿½'  const ProjectCustomerCommitPatch._();ï¿½h?ï¿½P  /// Build the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)ï¿½ï¿½M  /// supplies `totalAmount` computed from line items â€” this patch does notï¿½ï¿½N  /// carry it because the repo transaction reads the authoritative line itemsï¿½ï¿½6  /// from the server snapshot, not from client state.ï¿½ï¿½'  Map<String, Object?> toFirestoreMap({ï¿½ï¿½    required int totalAmount,ï¿½ï¿½  }) {ï¿½ï¿½    return <String, Object?>{ï¿½ï¿½      'state': 'committed',ï¿½ï¿½B      // Triple Zero invariant â€” no commission, no platform fee.ï¿½ï¿½!      'totalAmount': totalAmount,ï¿½ï¿½*      'amountReceivedByShop': totalAmount,ï¿½ï¿½@      if (customerPhone != null) 'customerPhone': customerPhone,ï¿½ï¿½&      if (customerDisplayName != null)ï¿½ï¿½3        'customerDisplayName': customerDisplayName,ï¿½ï¿½    };ï¿½ï¿½  }ï¿½hNh?ï¿½G/// The third cross-partition customer mutation: recording UPI payment.ï¿½ï¿½///ï¿½ï¿½E/// PRD C3.5 "committed â†’ paid" transition. The customer_app writesï¿½ï¿½I/// operator-partition fields (`state`, `paidAt`, `customerVpa`) for thisï¿½ï¿½B/// gated transition. Security rule gate: `state == 'committed' &&ï¿½ï¿½3/// request.auth.uid == resource.data.customerUid`.ï¿½ï¿½///ï¿½ï¿½C/// Triple Zero invariant re-verified: the repo transaction assertsï¿½ï¿½F/// `amountReceivedByShop == totalAmount` (set at commit time by C3.4)ï¿½ï¿½J/// before allowing the transition. If they diverge, the transition fails.ï¿½ï¿½@freezedï¿½ï¿½Fclass ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {ï¿½ï¿½-  const factory ProjectCustomerPaymentPatch({ï¿½ï¿½H    /// UPI VPA the customer used (captured from the UPI intent return).ï¿½ï¿½    String? customerVpa,ï¿½ï¿½$  }) = _ProjectCustomerPaymentPatch;ï¿½h?ï¿½(  const ProjectCustomerPaymentPatch._();ï¿½h?ï¿½)  Map<String, Object?> toFirestoreMap() {ï¿½ï¿½    return <String, Object?>{ï¿½ï¿½      'state': 'paid',ï¿½ï¿½:      if (customerVpa != null) 'customerVpa': customerVpa,ï¿½ï¿½    };ï¿½ï¿½  }ï¿½hNh?ï¿½H/// The fourth cross-partition customer mutation: selecting COD payment.ï¿½ï¿½///ï¿½ï¿½R/// PRD C3.6 â€” committed â†’ delivering transition. Skips `paid` state entirely;ï¿½ï¿½B/// the shopkeeper marks `paid` after collecting cash on delivery.ï¿½ï¿½0/// Security rule gate: `state == 'committed' &&ï¿½ï¿½3/// request.auth.uid == resource.data.customerUid`.ï¿½ï¿½@freezedï¿½ï¿½>class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {ï¿½ï¿½E  const factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;ï¿½h?ï¿½$  const ProjectCustomerCodPatch._();ï¿½h?ï¿½)  Map<String, Object?> toFirestoreMap() {ï¿½ï¿½    return <String, Object?>{ï¿½ï¿½      'state': 'delivering',ï¿½ï¿½      'paymentMethod': 'cod',ï¿½ï¿½    };ï¿½ï¿½  }ï¿½hNh?ï¿½N/// The fifth cross-partition customer mutation: self-reporting bank transfer.ï¿½ï¿½///ï¿½ï¿½O/// PRD C3.7 â€” committed â†’ awaiting_verification transition. The shopkeeperï¿½ï¿½9/// must manually verify the transfer and move to `paid`.ï¿½ï¿½0/// Security rule gate: `state == 'committed' &&ï¿½ï¿½3/// request.auth.uid == resource.data.customerUid`.ï¿½ï¿½@freezedï¿½ï¿½Pclass ProjectCustomerBankTransferPatch with _$ProjectCustomerBankTransferPatch {ï¿½ï¿½4  const factory ProjectCustomerBankTransferPatch() =ï¿½ï¿½(      _ProjectCustomerBankTransferPatch;ï¿½h?ï¿½-  const ProjectCustomerBankTransferPatch._();ï¿½h?ï¿½)  Map<String, Object?> toFirestoreMap() {ï¿½ï¿½    return <String, Object?>{ï¿½ï¿½'      'state': 'awaiting_verification',ï¿½ï¿½'      'paymentMethod': 'bank_transfer',ï¿½ï¿½    };ï¿½ï¿½  }ï¿½hNh?ï¿½P// -----------------------------------------------------------------------------ï¿½ï¿½// Operator-owned patchesï¿½ï¿½P// -----------------------------------------------------------------------------ï¿½h?ï¿½I/// Fields the shopkeeper_app is allowed to mutate on a Project document.ï¿½ï¿½///ï¿½ï¿½J/// Partition per SAD Â§9 v1.0.4. Includes the Triple Zero invariant fieldï¿½ï¿½D/// `amountReceivedByShop` which customer code paths MUST NOT write.ï¿½ï¿½@freezedï¿½ï¿½8class ProjectOperatorPatch with _$ProjectOperatorPatch {ï¿½ï¿½&  const factory ProjectOperatorPatch({ï¿½ï¿½    ProjectState? state,ï¿½ï¿½    int? totalAmount,ï¿½h?ï¿½L    /// Triple Zero invariant â€” at `paid` state, must equal `totalAmount`.ï¿½ï¿½H    /// CI cross-tenant integrity test verifies this invariant every PR.ï¿½ï¿½    int? amountReceivedByShop,ï¿½h?ï¿½    List<LineItem>? lineItems,ï¿½ï¿½    DateTime? committedAt,ï¿½ï¿½    DateTime? paidAt,ï¿½ï¿½    DateTime? deliveredAt,ï¿½ï¿½    DateTime? closedAt,ï¿½ï¿½     String? customerDisplayName,ï¿½ï¿½    String? customerPhone,ï¿½ï¿½    String? customerVpa,ï¿½ï¿½    String? decisionCircleId,ï¿½ï¿½    String? paymentMethod,ï¿½ï¿½    String? udhaarLedgerId,ï¿½ï¿½"    int? unreadCountForShopkeeper,ï¿½ï¿½  }) = _ProjectOperatorPatch;ï¿½h?ï¿½!  const ProjectOperatorPatch._();ï¿½h?ï¿½)  Map<String, Object?> toFirestoreMap() {ï¿½ï¿½$    final out = <String, Object?>{};ï¿½ï¿½2    if (state != null) out['state'] = state!.name;ï¿½ï¿½>    if (totalAmount != null) out['totalAmount'] = totalAmount;ï¿½ï¿½'    if (amountReceivedByShop != null) {ï¿½ï¿½9      out['amountReceivedByShop'] = amountReceivedByShop;ï¿½ï¿½    }ï¿½ï¿½    if (lineItems != null) {ï¿½ï¿½D      out['lineItems'] = lineItems!.map((e) => e.toJson()).toList();ï¿½ï¿½    }ï¿½ï¿½>    if (committedAt != null) out['committedAt'] = committedAt;ï¿½ï¿½/    if (paidAt != null) out['paidAt'] = paidAt;ï¿½ï¿½>    if (deliveredAt != null) out['deliveredAt'] = deliveredAt;ï¿½ï¿½5    if (closedAt != null) out['closedAt'] = closedAt;ï¿½ï¿½&    if (customerDisplayName != null) {ï¿½ï¿½7      out['customerDisplayName'] = customerDisplayName;ï¿½ï¿½    }ï¿½ï¿½D    if (customerPhone != null) out['customerPhone'] = customerPhone;ï¿½ï¿½>    if (customerVpa != null) out['customerVpa'] = customerVpa;ï¿½ï¿½M    if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;ï¿½ï¿½D    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;ï¿½ï¿½G    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;ï¿½ï¿½+    if (unreadCountForShopkeeper != null) {ï¿½ï¿½A      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;ï¿½ï¿½    }ï¿½ï¿½    return out;ï¿½ï¿½  }ï¿½hNh?ï¿½L/// Operator cross-partition mutation: reverting a committed Project back toï¿½ï¿½B/// `draft` (PRD I6.12 edge case #2). Writes an audit log entry toï¿½ï¿½E/// `shops/{shopId}/audit/{eventId}` as part of the same transaction.ï¿½ï¿½///ï¿½ï¿½H/// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALLï¿½ï¿½H/// downstream state timestamps AND the Triple Zero invariant field mustï¿½ï¿½J/// be nulled when reverting, otherwise a Project that was paid/delivered/ï¿½ï¿½G/// closed and then reverted to draft would carry stale timestamps fromï¿½ï¿½C/// its prior state machine path. The security rule at Â§6 enforcesï¿½ï¿½F/// `state == 'draft'` â†’ `paidAt == null AND deliveredAt == null ANDï¿½ï¿½4/// closedAt == null AND amountReceivedByShop == 0`.ï¿½ï¿½@freezedï¿½ï¿½Dclass ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {ï¿½ï¿½,  const factory ProjectOperatorRevertPatch({ï¿½ï¿½"    required String revertedByUid,ï¿½ï¿½    required String reason,ï¿½ï¿½#  }) = _ProjectOperatorRevertPatch;ï¿½h?ï¿½'  const ProjectOperatorRevertPatch._();ï¿½h?ï¿½=  Map<String, Object?> toFirestoreMap() => <String, Object?>{ï¿½ï¿½        'state': 'draft',ï¿½ï¿½M        // Null every downstream timestamp â€” the revert returns the Projectï¿½ï¿½F        // to the draft state machine root, so any paidAt/deliveredAt/ï¿½ï¿½H        // closedAt recorded under the committed subtree is now invalid.ï¿½ï¿½        'committedAt': null,ï¿½ï¿½        'paidAt': null,ï¿½ï¿½        'deliveredAt': null,ï¿½ï¿½        'closedAt': null,ï¿½ï¿½I        // Reset the Triple Zero invariant field. A paid Project revertedï¿½ï¿½J        // to draft must not carry a non-zero amountReceivedByShop becauseï¿½ï¿½G        // the `paid` state is no longer reachable from `draft` withoutï¿½ï¿½5        // going through C3.5 UPI payment flow again.ï¿½ï¿½"        'amountReceivedByShop': 0,ï¿½ï¿½F        // Audit trail â€” who reverted and why (written alongside theï¿½ï¿½6        // transaction that modifies the Project doc).ï¿½ï¿½'        'revertedByUid': revertedByUid,ï¿½ï¿½        'revertReason': reason,ï¿½ï¿½      };ï¿½hNh?ï¿½P// -----------------------------------------------------------------------------ï¿½ï¿½.// System-owned patches (Cloud Functions only)ï¿½ï¿½P// -----------------------------------------------------------------------------ï¿½h?ï¿½L/// Fields only Cloud Functions are allowed to mutate on a Project document.ï¿½ï¿½K/// All three fields maintain monotonic invariants â€” `lastMessageAt` usesï¿½ï¿½P/// `FieldValue.serverTimestamp()` + transactional get per SAD Â§9 invariant #3.ï¿½ï¿½@freezedï¿½ï¿½4class ProjectSystemPatch with _$ProjectSystemPatch {ï¿½ï¿½$  const factory ProjectSystemPatch({ï¿½ï¿½    String? lastMessagePreview,ï¿½ï¿½    DateTime? lastMessageAt,ï¿½ï¿½    DateTime? updatedAt,ï¿½ï¿½  }) = _ProjectSystemPatch;ï¿½h?ï¿½  const ProjectSystemPatch._();ï¿½h?ï¿½)  Map<String, Object?> toFirestoreMap() {ï¿½ï¿½$    final out = <String, Object?>{};ï¿½ï¿½%    if (lastMessagePreview != null) {ï¿½ï¿½5      out['lastMessagePreview'] = lastMessagePreview;ï¿½ï¿½    }ï¿½ï¿½D    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;ï¿½ï¿½8    if (updatedAt != null) out['updatedAt'] = updatedAt;ï¿½ï¿½    return out;ï¿½ï¿½  }ï¿½hNh?ehtK+huKhvK4hwKubhxjï¿½ hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K!jï¿½ K6ujï¿½ }ï¿½(jï¿½ Kjï¿½ K6uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K6ujï¿½ }ï¿½(jï¿½ Kjï¿½ K6uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK6huKhvK6hwK!ubhxjï¿½ hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K@ujï¿½ }ï¿½(jï¿½ Kjï¿½ K9uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ K9ujï¿½ }ï¿½(jï¿½ Kjï¿½ K9uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j  h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK9huKhvK@hwKubhxjï¿½ hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ProjectCustomerPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ KAujï¿½ }ï¿½(jï¿½ K jï¿½ K*uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K*ujï¿½ }ï¿½(jï¿½ Kjï¿½ K*uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j
2102: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:4925:  h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK*huK hvKAhwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ ï¿½7({@Default(ProjectState.cancelled) ProjectState state})ï¿½jï¿½ K	jï¿½ ï¿½ProjectCustomerCancelPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K#jï¿½ KKujï¿½ }ï¿½(jï¿½ Kjï¿½ KIuujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K*jï¿½ KIujï¿½ }ï¿½(jï¿½ Kjï¿½ KIuuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKIhuKhvKKhwK#ubhxj hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K'jï¿½ KMujï¿½ }ï¿½(jï¿½ Kjï¿½ KMuujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K$jï¿½ KMujï¿½ }ï¿½(jï¿½ K#jï¿½ KMuuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j+ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKMhuKhvKMhwK'ubhxj hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ KQujï¿½ }ï¿½(jï¿½ Kjï¿½ KOuujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ KOujï¿½ }ï¿½(jï¿½ Kjï¿½ KOuuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j: h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKOhuKhvKQhwKubhxj hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ProjectCustomerCancelPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ KRujï¿½ }ï¿½(jï¿½ K jï¿½ KHuujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K jï¿½ KHujï¿½ }ï¿½(jï¿½ Kjï¿½ KHuuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jG h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKHhuK hvKRhwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ ï¿½6({String? customerPhone, String? customerDisplayName})ï¿½jï¿½ K	jï¿½ ï¿½ProjectCustomerCommitPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K#jï¿½ Kgujï¿½ }ï¿½(jï¿½ Kjï¿½ Kauujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K*jï¿½ Kaujï¿½ }ï¿½(jï¿½ Kjï¿½ Kauuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jW h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKahuKhvKghwK#ubhxjR hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K'jï¿½ Kiujï¿½ }ï¿½(jï¿½ Kjï¿½ Kiuujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K$jï¿½ Kiujï¿½ }ï¿½(jï¿½ K#jï¿½ Kiuuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&je h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKihuKhvKihwK'ubhxjR hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½({required int totalAmount})ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K{ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kouujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ Koujï¿½ }ï¿½(jï¿½ Kjï¿½ Kouuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jt h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKohuKhvK{hwKubhxjR hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ProjectCustomerCommitPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ K|ujï¿½ }ï¿½(jï¿½ K jï¿½ K`uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K jï¿½ K`ujï¿½ }ï¿½(jï¿½ Kjï¿½ K`uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htK`huK hvK|hwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ ï¿½({String? customerVpa})ï¿½jï¿½ K	jï¿½ ï¿½ProjectCustomerPaymentPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K$jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K+jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwK$ubhxjï¿½ hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K(jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ K$jï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwK(ubhxjï¿½ hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKubhxjï¿½ hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ProjectCustomerPaymentPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ K jï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K!jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huK hvKï¿½hwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ ï¿½ProjectCustomerCodPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ KEjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K'jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKEubhxjï¿½ hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K$jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K!jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ K jï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwK$ubhxjï¿½ hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKubhxjï¿½ hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ProjectCustomerCodPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ K jï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huK hvKï¿½hwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ ï¿½ ProjectCustomerBankTransferPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K(jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K0jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwK(ubhxj  hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K-jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K*jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ K)jï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwK-ubhxj  hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j" h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKubhxj  hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ ProjectCustomerBankTransferPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ K jï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K&jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j/ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huK hvKï¿½hwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ Xd  ({ProjectState? state, int? totalAmount, int? amountReceivedByShop, List<LineItem>? lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, int? unreadCountForShopkeeper})ï¿½jï¿½ K	jï¿½ ï¿½ProjectOperatorPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K$jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j? h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKubhxj: hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K!jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jM h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwK!ubhxj: hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&j\ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huKhvKï¿½hwKubhxj: hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ProjectOperatorPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ K jï¿½ Kï¿½uujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½ujï¿½ }ï¿½(jï¿½ Kjï¿½ Kï¿½uuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&ji h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htKï¿½huK hvKï¿½hwKubhxjï¿½ u}ï¿½(jï¿½ ]ï¿½(}ï¿½(jï¿½ ï¿½jï¿½ ï¿½9({required String revertedByUid, required String reason})ï¿½jï¿½ K	jï¿½ ï¿½ProjectOperatorRevertPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K#jï¿½ Mujï¿½ }ï¿½(jï¿½ Kjï¿½ Muujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K*jï¿½ Mujï¿½ }ï¿½(jï¿½ Kjï¿½ Muuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jy h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htMhuKhvMhwK#ubhxjt hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ K	jï¿½ hï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K'jï¿½ Mujï¿½ }ï¿½(jï¿½ Kjï¿½ Muujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K$jï¿½ Mujï¿½ }ï¿½(jï¿½ K#jï¿½ Muuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htMhuKhvMhwK'ubhxjt hy]ï¿½u}ï¿½(jï¿½ ï¿½jï¿½ ï¿½()ï¿½jï¿½ Kjï¿½ ï¿½toFirestoreMapï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ M'ujï¿½ }ï¿½(jï¿½ Kjï¿½ Muujï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ K%jï¿½ Mujï¿½ }ï¿½(jï¿½ Kjï¿½ Muuh"}ï¿½(h$ï¿½ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dartï¿½h&jï¿½ h'ï¿½\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dartï¿½h)jï¿½ uh*h,)ï¿½ï¿½}ï¿½(h/jï¿½ htMhuKhvM'hwKubhxjt hy]ï¿½uejï¿½ ï¿½jï¿½ Kjï¿½ ï¿½ProjectOperatorRevertPatchï¿½jï¿½ }ï¿½(jï¿½ }ï¿½(jï¿½ Kjï¿½ M(ujï¿½ }ï¿½(jï¿½ K jï¿½ M
2126: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5432: );ï¿½ï¿½	      });ï¿½h?ï¿½M      test('applyCustomerPatch only writes customer-owned fields', () async {ï¿½ï¿½         // Seed a project first.ï¿½ï¿½        await fakeFirestoreï¿½ï¿½             .collection('shops')ï¿½ï¿½)            .doc('sunil-trading-company')ï¿½ï¿½#            .collection('projects')ï¿½ï¿½            .doc('p1')ï¿½ï¿½#            .set(<String, Object?>{ï¿½ï¿½,          'shopId': 'sunil-trading-company',ï¿½ï¿½          'customerId': 'c1',ï¿½ï¿½          'state': 'draft',ï¿½ï¿½          'totalAmount': 25000,ï¿½ï¿½$          'amountReceivedByShop': 0,ï¿½ï¿½        });ï¿½h?ï¿½&        await repo.applyCustomerPatch(ï¿½ï¿½          'p1',ï¿½ï¿½%          const ProjectCustomerPatch(ï¿½ï¿½            occasion: 'shaadi',ï¿½ï¿½&            unreadCountForCustomer: 0,ï¿½ï¿½          ),ï¿½ï¿½
2127: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\document_symbols.pkl:5433: );ï¿½h?ï¿½(        final snap = await fakeFirestoreï¿½ï¿½             .collection('shops')ï¿½ï¿½)            .doc('sunil-trading-company')ï¿½ï¿½#            .collection('projects')ï¿½ï¿½            .doc('p1')ï¿½ï¿½            .get();ï¿½h?ï¿½;        expect(snap.data()!['occasion'], equals('shaadi'));ï¿½ï¿½:        // Operator and system fields must not be touched.ï¿½ï¿½;        expect(snap.data()!['totalAmount'], equals(25000));ï¿½ï¿½@        expect(snap.data()!['amountReceivedByShop'], equals(0));ï¿½ï¿½7        expect(snap.data()!['state'], equals('draft'));ï¿½ï¿½	      });ï¿½ï¿½    });ï¿½ï¿½  });ï¿½hNh?ï¿½P// -----------------------------------------------------------------------------ï¿½ï¿½
2147: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:2978: deprecatedï¿½ï¿½ï¿½detailï¿½ï¿½c({required String sessionId, required String personaLabel, String? deviceId, DateTime? lastSeenAt})ï¿½ï¿½kindï¿½K	ï¿½nameï¿½ï¿½DecisionCircleParticipantï¿½ï¿½rangeï¿½}ï¿½(ï¿½endï¿½}ï¿½(ï¿½	characterï¿½K"ï¿½lineï¿½Kuï¿½startï¿½}ï¿½(j<_  Kj=_  Kuuï¿½selectionRangeï¿½}ï¿½(j:_  }ï¿½(j<_  K)j=_  Kuj>_  }ï¿½(j<_  Kj=_  Kuuu}ï¿½(j2_  ï¿½j3_  ï¿½(Map<String, dynamic> json)ï¿½j5_  K	j6_  ï¿½fromJsonï¿½j8_  }ï¿½(j:_  }ï¿½(j<_  K0j=_  Kuj>_  }ï¿½(j<_  Kj=_  Kuuj@_  }ï¿½(j:_  }ï¿½(j<_  K,j=_  Kuj>_  }ï¿½(j<_  K$j=_  Kuuuej2_  ï¿½j5_  Kj6_  ï¿½DecisionCircleParticipantï¿½j8_  }ï¿½(j:_  }ï¿½(j<_  Kj=_  Kuj>_  }ï¿½(j<_  K j=_  Kuuj@_  }ï¿½(j:_  }ï¿½(j<_  Kj=_  Kuj>_  }ï¿½(j<_  Kj=_  Kuuu}ï¿½(j/_  ]ï¿½(}ï¿½(j2_  ï¿½j3_  ï¿½ï¿½({required String projectId, required String shopId, required String primaryCustomerUid, @Default(<DecisionCircleParticipant>[]) List<DecisionCircleParticipant> participants, String? currentActivePersona, required DateTime createdAt})ï¿½j5_  K	j6_  ï¿½DecisionCircleï¿½j8_  }ï¿½(j:_  }ï¿½(j<_  Kj=_  K3uj>_  }ï¿½(j<_  Kj=_  K#uuj@_  }ï¿½(j:_  }ï¿½(j<_  Kj=_  K#uj>_  }ï¿½(j<_  Kj=_  K#uuu}ï¿½(j2_  ï¿½j3_  ï¿½(Map<String, dynamic> json)ï¿½j5_  K	j6_  ï¿½fromJsonï¿½j8_  }ï¿½(j:_  }ï¿½(j<_  K%j=_  K6uj>_  }ï¿½(j<_  Kj=_  K5uuj@_  }ï¿½(j:_  }ï¿½(j<_  K!j=_  K5uj>_  }ï¿½(j<_  Kj=_  K5uuuej2_  ï¿½j5_  Kj6_  ï¿½DecisionCircleï¿½j8_  }ï¿½(j:_  }ï¿½(j<_  Kj=_  K7uj>_  }ï¿½(j<_  K j=_  K"uuj@_  }ï¿½(j:_  }ï¿½(j<_  Kj=_  K"uj>_  }ï¿½(j<_  Kj=_  K"uuueï¿½ï¿½ï¿½3packages\lib_core\lib\src\models\inventory_sku.dartï¿½ï¿½ d730583ec38b3872b5e2a0b20142c559ï¿½]ï¿½(}ï¿½(ï¿½childrenï¿½]ï¿½(}ï¿½(ï¿½
2148: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3041: jï¿½a  ï¿½ProjectStateï¿½jï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  K*ujï¿½a  }ï¿½(jï¿½a  K jï¿½a  Kuujï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kuuu}ï¿½(jï¿½a  ]ï¿½(}ï¿½(jï¿½a  ï¿½ï¿½detailï¿½Xï¿½  ({required String projectId, required String shopId, required String customerId, required String customerUid, String? occasion, @Default(0) int unreadCountForCustomer, @Default(ProjectState.draft) ProjectState state, @Default(0) int totalAmount, @Default(0) int amountReceivedByShop, @Default(<LineItem>[]) List<LineItem> lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, @Default(0) int unreadCountForShopkeeper, String? lastMessagePreview, DateTime? lastMessageAt, DateTime? updatedAt, required DateTime createdAt})ï¿½jï¿½a  K	jï¿½a  ï¿½Projectï¿½jï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  K=uujï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  K=ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  K=uuu}ï¿½(jï¿½a  ï¿½jï¿½a  ï¿½(Map<String, dynamic> json)ï¿½jï¿½a  K	jï¿½a  ï¿½fromJsonï¿½jï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½uujï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½uuu}ï¿½(jï¿½a  ï¿½jï¿½a  ï¿½()ï¿½jï¿½a  K	jï¿½a  hjjï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½uujï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½uuu}ï¿½(jï¿½a  ï¿½jï¿½a  Kjï¿½a  ï¿½zeroCommissionSatisfiedï¿½jï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  KJjï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½uujï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  K"jï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½uuuejï¿½a  ï¿½jï¿½a  Kjï¿½a  ï¿½Projectï¿½jï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  Kjï¿½a  Kï¿½ujï¿½a  }ï¿½(jï¿½a  K jï¿½a  K<uujï¿½a  }ï¿½(jï¿½a  }ï¿½(jï¿½a  K
2149: C:\Alok\Business Projects\Almira-Project\.serena\cache\dart\raw_document_symbols.pkl:3043: deprecatedï¿½ï¿½ï¿½detailï¿½ï¿½1({String? occasion, int? unreadCountForCustomer})ï¿½ï¿½kindï¿½K	ï¿½nameï¿½ï¿½ProjectCustomerPatchï¿½ï¿½rangeï¿½}ï¿½(ï¿½endï¿½}ï¿½(ï¿½	characterï¿½Kï¿½lineï¿½K4uï¿½startï¿½}ï¿½(jb  Kj b  K+uuï¿½selectionRangeï¿½}ï¿½(jb  }ï¿½(jb  K$j b  K+uj!b  }ï¿½(jb  Kj b  K+uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K!j b  K6uj!b  }ï¿½(jb  Kj b  K6uuj#b  }ï¿½(jb  }ï¿½(jb  Kj b  K6uj!b  }ï¿½(jb  Kj b  K6uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  K@uj!b  }ï¿½(jb  Kj b  K9uuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  K9uj!b  }ï¿½(jb  Kj b  K9uuuejb  ï¿½jb  Kjb  ï¿½ProjectCustomerPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  KAuj!b  }ï¿½(jb  K j b  K*uuj#b  }ï¿½(jb  }ï¿½(jb  Kj b  K*uj!b  }ï¿½(jb  Kj b  K*uuu}ï¿½(jb  ]ï¿½(}ï¿½(jb  ï¿½jb  ï¿½7({@Default(ProjectState.cancelled) ProjectState state})ï¿½jb  K	jb  ï¿½ProjectCustomerCancelPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  K#j b  KKuj!b  }ï¿½(jb  Kj b  KIuuj#b  }ï¿½(jb  }ï¿½(jb  K*j b  KIuj!b  }ï¿½(jb  Kj b  KIuuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K'j b  KMuj!b  }ï¿½(jb  Kj b  KMuuj#b  }ï¿½(jb  }ï¿½(jb  K$j b  KMuj!b  }ï¿½(jb  K#j b  KMuuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  KQuj!b  }ï¿½(jb  Kj b  KOuuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  KOuj!b  }ï¿½(jb  Kj b  KOuuuejb  ï¿½jb  Kjb  ï¿½ProjectCustomerCancelPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  KRuj!b  }ï¿½(jb  K j b  KHuuj#b  }ï¿½(jb  }ï¿½(jb  K j b  KHuj!b  }ï¿½(jb  Kj b  KHuuu}ï¿½(jb  ]ï¿½(}ï¿½(jb  ï¿½jb  ï¿½6({String? customerPhone, String? customerDisplayName})ï¿½jb  K	jb  ï¿½ProjectCustomerCommitPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  K#j b  Kguj!b  }ï¿½(jb  Kj b  Kauuj#b  }ï¿½(jb  }ï¿½(jb  K*j b  Kauj!b  }ï¿½(jb  Kj b  Kauuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K'j b  Kiuj!b  }ï¿½(jb  Kj b  Kiuuj#b  }ï¿½(jb  }ï¿½(jb  K$j b  Kiuj!b  }ï¿½(jb  K#j b  Kiuuu}ï¿½(jb  ï¿½jb  ï¿½({required int totalAmount})ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  K{uj!b  }ï¿½(jb  Kj b  Kouuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  Kouj!b  }ï¿½(jb  Kj b  Kouuuejb  ï¿½jb  Kjb  ï¿½ProjectCustomerCommitPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  K|uj!b  }ï¿½(jb  K j b  K`uuj#b  }ï¿½(jb  }ï¿½(jb  K j b  K`uj!b  }ï¿½(jb  Kj b  K`uuu}ï¿½(jb  ]ï¿½(}ï¿½(jb  ï¿½jb  ï¿½({String? customerVpa})ï¿½jb  K	jb  ï¿½ProjectCustomerPaymentPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  K$j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K+j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K(j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  Kï¿½uj!b  }ï¿½(jb  K$j b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuuejb  ï¿½jb  Kjb  ï¿½ProjectCustomerPaymentPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  K j b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K!j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ]ï¿½(}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  ï¿½ProjectCustomerCodPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  KEj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K'j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K$j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K!j b  Kï¿½uj!b  }ï¿½(jb  K j b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuuejb  ï¿½jb  Kjb  ï¿½ProjectCustomerCodPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  K j b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ]ï¿½(}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  ï¿½ ProjectCustomerBankTransferPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  K(j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K0j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K-j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K*j b  Kï¿½uj!b  }ï¿½(jb  K)j b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuuejb  ï¿½jb  Kjb  ï¿½ ProjectCustomerBankTransferPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  K j b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K&j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ]ï¿½(}ï¿½(jb  ï¿½jb  Xd  ({ProjectState? state, int? totalAmount, int? amountReceivedByShop, List<LineItem>? lineItems, DateTime? committedAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? closedAt, String? customerDisplayName, String? customerPhone, String? customerVpa, String? decisionCircleId, String? paymentMethod, String? udhaarLedgerId, int? unreadCountForShopkeeper})ï¿½jb  K	jb  ï¿½ProjectOperatorPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K$j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K!j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuuejb  ï¿½jb  Kjb  ï¿½ProjectOperatorPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  K j b  Kï¿½uuj#b  }ï¿½(jb  }ï¿½(jb  Kj b  Kï¿½uj!b  }ï¿½(jb  Kj b  Kï¿½uuu}ï¿½(jb  ]ï¿½(}ï¿½(jb  ï¿½jb  ï¿½9({required String revertedByUid, required String reason})ï¿½jb  K	jb  ï¿½ProjectOperatorRevertPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  K#j b  Muj!b  }ï¿½(jb  Kj b  Muuj#b  }ï¿½(jb  }ï¿½(jb  K*j b  Muj!b  }ï¿½(jb  Kj b  Muuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  K	jb  hjjb  }ï¿½(jb  }ï¿½(jb  K'j b  Muj!b  }ï¿½(jb  Kj b  Muuj#b  }ï¿½(jb  }ï¿½(jb  K$j b  Muj!b  }ï¿½(jb  K#j b  Muuu}ï¿½(jb  ï¿½jb  ï¿½()ï¿½jb  Kjb  ï¿½toFirestoreMapï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  M'uj!b  }ï¿½(jb  Kj b  Muuj#b  }ï¿½(jb  }ï¿½(jb  K%j b  Muj!b  }ï¿½(jb  Kj b  Muuuejb  ï¿½jb  Kjb  ï¿½ProjectOperatorRevertPatchï¿½jb  }ï¿½(jb  }ï¿½(jb  Kj b  M(uj!b  }ï¿½(jb  K j b  M
2157: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:96413: .collection('decision_circles')
2169: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:97984: .collection('decision_circles')
2185: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:101326: ï¿½ ï¿½ï¿½ ï¿½ï¿½ ï¿½)ï¿½ ï¿½3ï¿½ ï¿½>ï¿½ ï¿½Kï¿½ ï¿½Xï¿½ ï¿½bï¿½ ï¿½sï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ ï¿½ï¿½ ï¿½Eï¿½ ï¿½Vï¿½ ï¿½`ï¿½ ï¿½vï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ ï¿½ï¿½ ï¿½"ï¿½ ï¿½2ï¿½ ï¿½Eï¿½ ï¿½Pï¿½ ï¿½hï¿½ ï¿½oï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½ï¿½ï¿½ ï¿½CustomerAppkey$creationLocationd_0dea112b090073317d4buildcontextref[APP] CustomerApp.build() calledwrapWidthrouterwatch[APP] routerProvider watchedonboarding[APP] onboardingProvider watched â€” isLoading=isLoading, hasError=, hasValue=hasValueisElderisLargeTextelderTierActivethemeDatadata_buildThemethemeTokenstitleSunil Trading CompanydebugShowCheckedModeBannertheme_buildDefaultThemethemeAnimationDurationrouterConfigtokensisElderTierextuseMaterial3colorSchemeseedColorprimaryColorHexreplaceFirst#radix|4278190080extensionsdefaultExt_curatedShortlistRepoProviderfirestoreshopIdProviderread_inventorySkuRepoProvidercuratedShortlistsPreviewProviderreposhortlistslistAllmapsoccasionTagoccasionoccasionLabeltitleDevanagariskuCountskuIdsInOrderlengthtoListgrowablecuratedShortlistByOccasionProvidercallallShortlistscastfirstWhereorElsedependenciesnameshortlistSkusProvidershortlistfutureskuReposkusgetByIdsskuMap:sync-for-iteratoriteratormoveNextcurrent[]=skuIdwhereidcontainsKey[]allActiveSkusProvideractiveisActiveinStocksortabbasePricecompareToskuByIdProviderwatchByIdChatStatemessagespendingMessageIdsthreadisLoadingOlderhasOlderMessagescopyWithChatController_log_messagesSub_acceptingProposal_projectIdargonDisposecancelshopIdauthProviderusercurrentUserthreadRefcollectionshopsdocchatThreadsthreadSnapgetexiststhreadIdthreadDataprojectIdcustomerUiduidcustomerDisplayNamedisplayNameparticipantUidscreatedAtunreadCountForCustomerunreadCountForShopkeepersetchatThreadRepoapplyParticipantPatch_startMessageListenerinitialMessages_fetchMessages>=sendTexttextstatemessageId_nowoptimisticMessageauthorUidauthorRoletypesentAttextBodyaddcustomerreadByUidsupdatednewPendingremoveacceptPriceProposalproposalMsgmisPriceProposalproposedPricetargetLineItemIdlineItemIdprojectRefprojectslineItemNotFoundrunTransactiontxnsnapcurrentStatedraftnegotiatingrawItemslineItemsupdatedItemsskuNametotalAmountlineItemFoundrawitemfinalPriceeffectivePricetoIntunitPriceInrqtyquantity+*warningacceptPriceProposal: lineItemId= not found in project= â€” abortingupdateupdatedAtsysMsgRefsystemâ‚¹ à¤ªà¤°  à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥à¤†maxAttemptstimeoutacceptPriceProposal: surfacing lineItemNotFound to UIlineItemNotFound:invalidateinfoprice proposal accepted: messageId=eacceptPriceProposal failed: logloadOlderMessagesoldestMessageisNotEmptyfirstqueryorderBydescendinglimitstartAftertoIso8601StringolderMessagesdocsmergedaddAlllimitToLastsnapshotsincludeMetadataChangessourcelistenanyrmcontainsconfirmedIdstoSetpendingMessagescancelOnErroronDoneonErrorchatControllerProviderfamilyCustomerChatScreenstringscreateState_CustomerChatScreenState_hasMarkedReadchatAsyncwidgetbackgroundColorshopBackgroundbodychildopsAppNotAuthorizedstylebodyDevaorderSuffixsubstring-toUpperCasethreadTitlechatThreadTitleWithOrderloadingappBarshopSurfaceiconThemecolorshopPrimaryshopAccenterrorerrchatStateaddPostFrameCallbackmarkThreadAsReadcurrentUiddebugLabeldeliveryStatusesmsgdraftStateproposalMetadatalineItemliisAcceptedoriginalPricecurrentUserUidonSendTextnotifieronLoadOlderonBackonAcceptProposalReadTrackingControllerbatchbatchCount>commitreadTrackingProviderreadStatusLabelothersisEmptyreadStatusSeenreadStatusSeenByCountOnboardingStatelocaleCodeshopOnboardingController[ONBOARDING] build() ENTERED[ONBOARDING] authProvider OK[ONBOARDING] shopId=existing[ONBOARDING] currentUser=nullsignInAnonymousReading shop doc...shopDocactiveFromDayshopLifecycleChangedAtdpdpRetentionUntilShop doc read failed: Reading theme doc...themeDocTheme doc read failed: Firestore reads done, getting SharedPreferences...prefsSharedPreferences loaded, resolving locale...remoteConfiguserOverridegetStringOnboarding complete â€” locale=, shop=toggleLocalenewCodehiennewStringssetStringrefreshTheme_fallbackShopbrandNamebrandNameEnglishbrandNameDevanagariownerUidmarketmarketArea_normalizeTimestampvaluetoDateonboardingControllerProvider_localePrefsKeySplashScreen_SplashScreenState_controller_fadeAnimation_scaleAnimationinitStatevsyncdurationcurvedparentcurvebeginendanimateforwardfromdisposeopacityscalemainAxisAlignmentchildrenwidthheightdecorationshapegradientborder__SplashScreenState&State&SingleTickerProviderStateMixin_ticker_tickerModeNotifier was disposed with an active Ticker.runtimeType created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active. The Ticker must be disposed before calling super.dispose().describeForErrorThe offending ticker wasremoveListener_updateTickercreateTickeronTick is a SingleTickerProviderStateMixin but multiple tickers were created.A SingleTickerProviderStateMixin can only be used as a TickerProvider once.created by _updateTickerModeNotifieractivatemutednewNotifieraddListenerdebugFillPropertiespropertiestickerDescription#0#0#0#3#0#3#isSet#0#1#0#1#isSet#0#5#0#5#isSet#0#7#0#7#isSetactive but mutedinactive and mutedinactivetickerdescriptionshowSeparatordefaultValuepwauthProviderInstanceProvider_TimelineEntrylabeltimestampisCurrentOrderDetailScreenprojectAsyncforegroundColorshopTextOnPrimaryordersTitleh2DevafontSizebackgrounddecorationColordecorationStyledecorationThicknessfontFamilyfontFamilyFallbackfontFeaturesfontStylefontVariationsfontWeightforegroundinheritleadingDistributionletterSpacinglocaleoverflowpackageshadowstextBaselinewordSpacingprojectemptyOrdersList_buildDetailshortIdpaddingcrossAxisAlignmentborderRadiusboxShadowmonoNumeralshopTextPrimaryorderItemCount Â· #fontFamilyEnglishBodyshopTextSecondaryorderStatusLabel_buildTimelineonPressed_generateAndShareInvoiceiconorderDownloadReceiptsidetextStylelineItemsHeader_buildLineItemsentries_buildTimelineEntriesi<entryisFirstisLastcommittedAttimelineCommittedpaidAtudhaarLedgerIdtimelineUdhaarStartedtimelinePaidtimelineBankTransferPendingdeliveredAttimelineDeliveringtimelineDeliveredclosedAttimelineClosedtimelineCancelledtimelineDraftshopDividerÃ—mountedshowSnackBarcontentreceiptGeneratingsnackBarAnimationStyledevaDisplaydevaBodydevaBodyItalicmonotemplatedevaDisplayFontdevaBodyFontdevaBodyFontItalicmonoFontcontaineronboardingStatecustomerNamereceiptCustomerFallbackpayloadshopTokenspdfBytesgeneratetempDirdatefileNamefilepath/writeAsBytesflushmodesubjectreceiptShareSubjectreceiptGenerationErrorshade700_TimelineRowactiveColortextColorshopTextMuted_formatDatehouramPmPMAMminminutetoStringpadLeft0day monthNamemonthyear, :customerProjectDetailProviderprojectCustomerUidlastMessageAtOrderListScreenprojectsAsyncnoOrdersYettextAlignonRefreshitemCountseparatorBuilder__itemBuilderctx_OrderCardstateLabelonTap/orders/withValuesalphabluecolorSpacegreenredcaptionDevaÃ¢â€šÂ¹lastMessagePreviewmaxLines_stateLabelstateBadgeDraftstateBadgeNegotiatingstateBadgeCommittedstateBadgePaidstateBadgeDeliveringstateBadgeAwaitingVerificationstateBadgeClosedstateBadgeCancelledcustomerProjectsProviderisEqualToarrayContainsarrayContainsAnyisGreaterThanisGreaterThanOrEqualToisLessThanisLessThanOrEqualToisNotEqualToisNullwhereInwhereNotInisElderTierProviderpersonaStateLargeTextNotifier_loadgetBoollarge_text_enabledtogglesetBoolLargeTextTogglesizelargeTextToggleLabelonChangedlargeTextProviderPersonamemummyJipapaJibhabhidadichachaJiothervalues#index#name_enumToStringPersona._namePersonaStatepersonacustomLabeldisplayLabelPersonaNotifierindexgetIntpersona_indexpersona_custom_labelsetPersonasetIntcurrent_shop_idcurrent_user_uiddecision_circlescurrentActivePersonapersonaDisplayLabelmergePersonaToggleButtonguestModeEnabledguest_mode_enabled_showPersonaSheetmainAxisSizecustomLabelControllerbuildersetSheetStatepersonaSheetTitlespacingrunSpacingpisSelectedselectedselectedColoronSelectedpopcontrollermaxLengthhintTextpersonaCustomLabelHinthintStyleonSubmittedtrimthenPersonaAppBarIndicatorpersonaProviderCommitFlowStageidleenteringPhoneawaitingOtpcommittingcommittedCommitFlowStage.CommitFlowStatestageverificationIdphoneE164errorMessagecommittedProjectCommitController_cooldownTimer_otpCooldownSecondsotpCooldownSecondsstartCommitneedsOtpisAnonymous_executeCommitcustomerPhonephoneNumbersendOtpresultrequestPhoneVerification_startCooldownOTP send failed: verifyOtpAndCommitotpCodecustomerRepocoordinatorupgradeAnonymousToPhonelogEventparameterscallOptionsOTP verify failed: projectRepoapplyCustomerCommitPatchgetByIdpost-commit read failed (commit succeeded): project committed: commit transaction failed: messagecommit failed (network/unknown): unknownretrytimer<=_mapAuthErrorcodeotpInvalidCodeotpCodeExpiredinvalidPhoneNumbernetworkquotaExhaustedcommitControllerProviderCommitScreen_CommitScreenState_phoneController_otpController_phoneFormKey_otpFormKeycommitAsyncdraftAsynccommitButtonPakkaelevationscrolledUnderElevationflowState_buildOrderSummary_buildPhoneInput_buildOtpInput_buildCommitting_buildConfirmation_buildErroremptyDraftListitemstotal Ã— â‚¹_buildCommitBartoporderTotalLabeltapTargetMinshopCommitfontFamilyDevanagariBodyotpPromptBhaiyaNeedsItkeyboardTypeautovalidateModevalidatordigitsreplaceAll[^0-9]validationRequirednormalizedstartsWith91labelTextphoneInputLabellabelStyleprefixText+91 prefixStylefocusedBorderborderSidecooldownisCoolingDownvalidate+91disabledBackgroundColorwithOpacitydisabledForegroundColorotpResendCountdownotpSendButtonotpCodeLabelcounterTextotpVerifyButtonwatchedStatetweensemanticLabelOrder confirmedcommitSuccessTitle/project//paymentproceedToPaymenterrorTextcommitFailedErrorDraftStateDraftController[DRAFT] querying drafts for uid=, shopId=[DRAFT] query succeeded, docs=st[DRAFT] query FAILED: [DRAFT] stack: addSkuskualreadyExistsnewItemnameDevanagari_createDraftProject_updateDraftLineItemsremoveLineItem_deleteProjectupdateQuantitynewQuantitynotesundoRemoveLineItemcancelDraftapplyCustomerCancelPatchfoldsumlineTotalInrprojectDatacustomerIdamountReceivedByShoplineItemsCounttoJsondcEnabledprimaryCustomerUidparticipantssessionIdpersonaLabelà¤®à¥ˆà¤‚lastSeenAtdelete_generateIddraftControllerProviderDraftListScreenonBrowseonTalkToBhaiyaonCommitmyListTitle_buildEmptyState_buildItemsList_computeTotalskuAddToListdirectionalignmentRemove itemonDismissedremovedItemdraftItemRemovedactiondraftUndoRemoveonRemoveonQuantityChangedconfirmeddraftQtyHighTitledraftQtyHighBodyactionsdraftQtyHighCanceldraftQtyHighConfirm_buildBottomBardraftTotalLabelskuTalkToBhaiya_DraftLineItemTileDecrease quantityIncrease quantityconstraintsminWidthminHeight_QuantityButtonPaymentFlowStagelaunchingawaitingReturnrecordingpaidPaymentFlowStage.PaymentFlowStatePaymentControllerlaunchUpiPaymentshopVpashopNameupiUrilaunching UPI intent: canLaunchnoUpiAppUPI launch failed: launchFailedselectCodapplyCustomerCodPatchCOD selected: COD selection failed: COD failed (network/unknown): selectBankTransferapplyCustomerBankTransferPatchbank transfer reported: bank transfer failed: bank transfer failed (network/unknown): confirmPaymentcustomerVpaapplyCustomerPaymentPatchpayment recorded: payment recording failed: payment failed (network/unknown): paymentControllerProviderPaymentScreenpaymentAsyncupiPayButton_buildPaymentOptions_buildLoading_buildAwaitingReturn_buildSuccessupiVpa_showOtherMethodspaymentOtherMethodsPayment processingpaymentProcessingpaymentSuccessPakkaPayment successfulpaymentSuccessViewOrder/landingpaymentSuccessBackHomenoUpiAppFoundpaymentFailedPayment errorsheetContextcodOption_showCodConfirmationhasBankDetailsbankTransferOption_showBankDetailsdialogContextcodConfirmNotecodConfirmButtonisScrollControlledbankAccountNumberLabelbankAccountNumberbankIfscLabelbankIfscbankAccountHolderLabelbankAccountHolderNamebankBranchLabelbankBranchUPIbankTransferMarkPaid_OtherMethodTile_BankDetailRowonLongPressCopiedDeactivationBannershopLifecycleonFaqTaponExportTapretentionDaysdifferenceinDaysclampbannerTextshopPurgeScheduledBannershopDeactivatingBannerbottomshopDeactivationFaqTitledataExportCtaDeactivationFaqScreen_faqItemà¤¦à¥à¤•à¤¾à¤¨ à¤•à¥à¤¯à¥‹à¤‚ à¤¬à¤‚à¤¦ à¤¹à¥‹ à¤°à¤¹à¥€ à¤¹à¥ˆ?à¤®à¥‡à¤°à¥‡ à¤ªà¥ˆà¤¸à¥‡ à¤•à¤¾ à¤•à¥à¤¯à¤¾ à¤¹à¥‹à¤—à¤¾?à¤®à¥‡à¤°à¥‡ à¤‘à¤°à¥à¤¡à¤° à¤•à¤¾ à¤•à¥à¤¯à¤¾ à¤¹à¥‹à¤—à¤¾?à¤‰à¤§à¤¾à¤° à¤–à¤¾à¤¤à¤¾?à¤®à¥‡à¤°à¤¾ à¤¡à¥‡à¤Ÿà¤¾ à¤•à¤¬ à¤¤à¤• à¤¸à¥à¤°à¤•à¥à¤·à¤¿à¤¤ à¤¹à¥ˆ?à¤†à¤ªà¤•à¤¾ à¤¡à¥‡à¤Ÿà¤¾  à¤¦à¤¿à¤¨ à¤¤à¤• à¤¸à¥à¤°à¤•à¥à¤·à¤¿à¤¤ à¤¹à¥ˆà¥¤ à¤‰à¤¸à¤•à¥‡ à¤¬à¤¾à¤¦ à¤¹à¤Ÿà¤¾ à¤¦à¤¿à¤¯à¤¾ à¤œà¤¾à¤à¤—à¤¾à¥¤questionanswerPresenceBannerpresenceStatuspresenceMessagereturnTimehasAwayVoiceNoteonPlayVoiceNoteavailableresolvedStringsreturnTextpresenceReturnBy_statusIcontooltippresenceListenVoiceCustomerUdhaarScreenledgersAsyncudhaarScreenTitlefontFamilyDevanagariDisplayledgersudhaarNoLedgersopenlisClosedclosed_buildSummaryCardudhaarOpenLedgersledger_buildLedgerCardudhaarClosedLedgersopenLedgerstotalBaakirunningBalanceudhaarTotalBaakiudhaarOpenAccountsCountudhaarOriginalAmountPrefix: â‚¹recordedAmountudhaarSettledBadgeudhaarBaakiLabelpartialPaymentReferencesudhaarPartialPaymentCountreminderCountLifetimeudhaarRemindersSentCountledgerId_udhaarLedgerRepoProvider_customerUdhaarLedgersProviderwatchByCustomerFirebaseOptionsdefaultTargetPlatformkIsWebTargetPlatformDefaultFirebaseOptionsandroidioscurrentPlatformDefaultFirebaseOptions are not supported for this platform.fbmainauthProviderInstanceProvider must be overridden in main.dartoptionsResolved shopId=firebaseAuthsetCustomKeysetUserPropertyanalyticscrashlyticsoverridesoverrideWithValueurinewShopIdshop re-bind requested:  (current=)stackrecordErrorfatalinformationprintDetailsreason_configureLogginglevelonRecordrecord[] loggerName: routerProviderinitialLocationredirectmatchedLocation/unresolved-shophasErrorisReadyisOnSplashisOnLandingroutesinnerRefpreviewsfeaturedProductslifecycledeactivationBanner/deactivation-faqpresenceBanneronShortlistTap/shortlist/onGreetingPlayautoPlayGreetingonPresenceVoiceNotepreviewShortlistshasGreetingVoiceNotegreetingVoiceNoteIdgreetingDurationSecondscurrentLocaleCodeonLocaleToggleonMyListTap/draftonOrdersTap/ordersonUdhaarTap/udhaaronDeactivationFaqTaponProductTap/sku/shellRefshellOnboardingonVoiceNotepageBuilderpageKey/chat/commit/project/:id/commitpathParameters/project/:id/payment/orders/:idretentionUntil/shortlist/:occasionTagshortlistAsyncskusAsyncemptyShortlistNotYetCuratedonSkuTap/sku/:skuIdskuAsyncgoldenHourUrlfallbackPhotoUrlsworkingUrlgoldenHourPhotoUrlworkingLightPhotoUrlonAddToList/project/:id/chat_buildTransitionPagetransitionsBuilderanimationsecondaryAnimationpositiontransitionDurationfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/app.dartMaterialAppsRGBfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/chat/customer_chat_screen.dartTextCenterScaffoldAppBarCircularProgressIndicatorYugmaErrorBannerpendingdeliveredChatScreenuser_locale_overridecentercircleà¤¯à¥Tiro Devanagari Hindifile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/onboarding/splash_screen.dartContainerSizedBoxà¤¯à¥à¤—à¤® à¤¦à¥à¤•à¤¾à¤¨materialColumnScaleTransitionFadeTransitionTickers used by AnimationControllers should be disposed by calling dispose() on the AnimationController itself. Otherwise, the ticker will leak.If a State is used for multiple AnimationController objects, or if it is passed to other objects and those objects might use it more than one time in total, then instead of mixing in a SingleTickerProviderStateMixin, use a regular TickerProviderStateMixin.file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_detail_screen.dartstartExpandedRowdeliveringMaterialIconsDownload receiptIconOutlinedButtonSingleChildScrollViewawaitingVerificationcancelledDividerPaddingSnackBarIntrinsicHeightfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_list_screen.dartYugmaListSkeletonListViewRefreshIndicatorSpacerellipsisInkWellfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/large_text_toggle.dartMuktaSwitchà¤®à¤®à¥à¤®à¥€ à¤œà¥€à¤ªà¤¾à¤ªà¤¾ à¤œà¥€à¤­à¤¾à¤­à¥€à¤¦à¤¾à¤¦à¥€à¤šà¤¾à¤šà¤¾ à¤œà¥€à¤•à¥‹à¤ˆ à¤”à¤°file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/persona_toggle.dartMaterialnoneChoiceChipWrapsolidTextFieldStatefulBuilderNot signed inauth_phone_verifiedinvalidCodecodeExpiredfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/commit_screen.dartstretchspaceBetweenElevatedButtonSafeAreaonUserInteractionTextFormFieldFormBuilderTextButtonTransformTweenAnimationBuilderdecision_circle_enabledfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_list_screen.dartendToStartSnackBarActionAlertDialogDismissibleIconButtonexternalApplicationfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/payment_screen.dartGestureDetectorpurgedfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/deactivation_banner.dartpurgeScheduledà¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾ à¤¨à¥‡ à¤¦à¥à¤•à¤¾à¤¨ à¤¬à¤‚à¤¦ à¤•à¤°à¤¨à¥‡ à¤•à¤¾ à¤«à¤¼à¥ˆà¤¸à¤²à¤¾ à¤•à¤¿à¤¯à¤¾ à¤¹à¥ˆà¥¤ à¤¯à¤¹ à¤‰à¤¨à¤•à¤¾ à¤¨à¤¿à¤œà¥€ à¤«à¤¼à¥ˆà¤¸à¤²à¤¾ à¤¹à¥ˆà¥¤à¤…à¤—à¤° à¤†à¤ªà¤¨à¥‡ à¤­à¥à¤—à¤¤à¤¾à¤¨ à¤•à¤¿à¤¯à¤¾ à¤¹à¥ˆ à¤”à¤° à¤‘à¤°à¥à¤¡à¤° à¤ªà¥‚à¤°à¤¾ à¤¨à¤¹à¥€à¤‚ à¤¹à¥à¤†, à¤¤à¥‹ à¤†à¤ªà¤•à¤¾ à¤ªà¥ˆà¤¸à¤¾ à¤µà¤¾à¤ªà¤¸ à¤† à¤œà¤¾à¤à¤—à¤¾à¥¤à¤šà¤² à¤°à¤¹à¥‡ à¤‘à¤°à¥à¤¡à¤° à¤°à¥à¤• à¤—à¤ à¤¹à¥ˆà¤‚à¥¤ à¤…à¤—à¤° à¤¸à¥à¤¨à¥€à¤² à¤­à¥ˆà¤¯à¤¾ à¤¨à¥‡ à¤ªà¤¹à¤²à¥‡ à¤¹à¥€ à¤¬à¤¨à¤¾ à¤¦à¤¿à¤¯à¤¾ à¤¹à¥ˆ, à¤¤à¥‹ à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¹à¥‹à¤—à¥€à¥¤à¤†à¤ªà¤•à¤¾ à¤‰à¤§à¤¾à¤° à¤–à¤¾à¤¤à¤¾ à¤œà¥ˆà¤¸à¤¾ à¤¹à¥ˆ à¤µà¥ˆà¤¸à¤¾ à¤°à¤¹à¥‡à¤—à¤¾ â€” à¤°à¥à¤•à¤¾ à¤¹à¥à¤†à¥¤ à¤•à¥‹à¤ˆ à¤¨à¤¯à¤¾ à¤­à¥à¤—à¤¤à¤¾à¤¨ à¤¨à¤¹à¥€à¤‚ à¤®à¤¾à¤à¤—à¤¾ à¤œà¤¾à¤à¤—à¤¾à¥¤file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/presence_banner.dartawaybusyWithCustomeratEventfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/udhaar/customer_udhaar_screen.dartAIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_81:934939527575:android:f6700e7b887be9c298dcd2934939527575yugma-dukaan-devyugma-dukaan-dev.firebasestorage.appAIzaSyALRsfjo7C8QD1hODxP6YB9xrSK94mgCwk1:934939527575:ios:b8d3e901fad2bab898dcd2com.yugmalabs.customerAppDefaultFirebaseOptions have not been configured for web - you can reconfigure this by running the FlutterFire CLI again.iOSmacOSDefaultFirebaseOptions have not been configured for macos - you can reconfigure this by running the FlutterFire CLI again.windowsDefaultFirebaseOptions have not been configured for windows - you can reconfigure this by running the FlutterFire CLI again.linuxDefaultFirebaseOptions have not been configured for linux - you can reconfigure this by running the FlutterFire CLI again.file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/main.dartProviderScopeALLINFOfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/routes/router.dartBharosaLandingConsumerverticalmaxdownà¤¦à¥à¤•à¤¾à¤¨ à¤¨à¤¹à¥€à¤‚ à¤®à¤¿à¤²à¥€Shop could not be resolved.
2188: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905432: //   /shops/{shopId}/decision_circles/{projectId}.
2203: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:905935: return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
2228: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:910055: return 'Project(projectId: $projectId, shopId: $shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt, createdAt: $createdAt)';
2262: C:\Alok\Business Projects\Almira-Project\apps\customer_app\.dart_tool\flutter_build\1aa085d3f342084d1a8e1b1928a44b86\app.dill:911837: return 'ProjectOperatorPatch(state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
2269: "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"class ProjectRepo|createDraft|decision_circles|currentActivePersona|primaryCustomerUid|Project\\(\" packages apps -g \"*.dart\"" in C:\Alok\Business Projects\Almira-Project
2335: apps\customer_app\lib\features\project\draft_controller.dart:309:          .collection('decision_circles')
2339: apps\customer_app\lib\features\pariwar\persona_toggle.dart:9:// AC #6: updates DecisionCircle.currentActivePersona in Firestore
2340: apps\customer_app\lib\features\pariwar\persona_toggle.dart:107:            .collection('decision_circles')
2342: packages\lib_core\lib\src\models\decision_circle.freezed.dart:249:  String get primaryCustomerUid => throw _privateConstructorUsedError;
2343: packages\lib_core\lib\src\models\decision_circle.freezed.dart:259:  String? get currentActivePersona => throw _privateConstructorUsedError;
2344: packages\lib_core\lib\src\models\decision_circle.freezed.dart:281:      String primaryCustomerUid,
2345: packages\lib_core\lib\src\models\decision_circle.freezed.dart:283:      String? currentActivePersona,
2346: packages\lib_core\lib\src\models\decision_circle.freezed.dart:304:    Object? primaryCustomerUid = null,
2347: packages\lib_core\lib\src\models\decision_circle.freezed.dart:306:    Object? currentActivePersona = freezed,
2348: packages\lib_core\lib\src\models\decision_circle.freezed.dart:318:      primaryCustomerUid: null == primaryCustomerUid
2349: packages\lib_core\lib\src\models\decision_circle.freezed.dart:319:          ? _value.primaryCustomerUid
2350: packages\lib_core\lib\src\models\decision_circle.freezed.dart:320:          : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
2351: packages\lib_core\lib\src\models\decision_circle.freezed.dart:326:      currentActivePersona: freezed == currentActivePersona
2352: packages\lib_core\lib\src\models\decision_circle.freezed.dart:327:          ? _value.currentActivePersona
2353: packages\lib_core\lib\src\models\decision_circle.freezed.dart:328:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
2354: packages\lib_core\lib\src\models\decision_circle.freezed.dart:349:      String primaryCustomerUid,
2355: packages\lib_core\lib\src\models\decision_circle.freezed.dart:351:      String? currentActivePersona,
2356: packages\lib_core\lib\src\models\decision_circle.freezed.dart:370:    Object? primaryCustomerUid = null,
2357: packages\lib_core\lib\src\models\decision_circle.freezed.dart:372:    Object? currentActivePersona = freezed,
2358: packages\lib_core\lib\src\models\decision_circle.freezed.dart:384:      primaryCustomerUid: null == primaryCustomerUid
2359: packages\lib_core\lib\src\models\decision_circle.freezed.dart:385:          ? _value.primaryCustomerUid
2360: packages\lib_core\lib\src\models\decision_circle.freezed.dart:386:          : primaryCustomerUid // ignore: cast_nullable_to_non_nullable
2361: packages\lib_core\lib\src\models\decision_circle.freezed.dart:392:      currentActivePersona: freezed == currentActivePersona
2362: packages\lib_core\lib\src\models\decision_circle.freezed.dart:393:          ? _value.currentActivePersona
2363: packages\lib_core\lib\src\models\decision_circle.freezed.dart:394:          : currentActivePersona // ignore: cast_nullable_to_non_nullable
2364: packages\lib_core\lib\src\models\decision_circle.freezed.dart:410:      required this.primaryCustomerUid,
2365: packages\lib_core\lib\src\models\decision_circle.freezed.dart:413:      this.currentActivePersona,
2366: packages\lib_core\lib\src\models\decision_circle.freezed.dart:425:  final String primaryCustomerUid;
2367: packages\lib_core\lib\src\models\decision_circle.freezed.dart:445:  final String? currentActivePersona;
2368: packages\lib_core\lib\src\models\decision_circle.freezed.dart:451:    return 'DecisionCircle(projectId: $projectId, shopId: $shopId, primaryCustomerUid: $primaryCustomerUid, participants: $participants, currentActivePersona: $currentActivePersona, createdAt: $createdAt)';
2369: packages\lib_core\lib\src\models\decision_circle.freezed.dart:462:            (identical(other.primaryCustomerUid, primaryCustomerUid) ||
2370: packages\lib_core\lib\src\models\decision_circle.freezed.dart:463:                other.primaryCustomerUid == primaryCustomerUid) &&
2371: packages\lib_core\lib\src\models\decision_circle.freezed.dart:466:            (identical(other.currentActivePersona, currentActivePersona) ||

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\reviews\\codex-phase-5b-r6.md -Tail 80" in C:\Alok\Business Projects\Almira-Project

codex
The patch leaves the newly allowed phone-verified/no-shopId decision-circle flow unable to read or update the document it creates. Other hardened project-create and commit checks appear consistent with the current app writes.

Review comment:

- [P2] Grant no-claim DC customers read access — C:\Alok\Business Projects\Almira-Project\firestore.rules:838-840
  When `callerShopMatchesOrUnset(shopId)` takes the new phone-verified/no-claim branch, this create can now succeed for a returning customer, but the same document is still unreadable and unupdatable because `allow read`/`allow update` on `decision_circles` require `isShopMember(shopId)`, which is only `callerShopId() == shopId`. In the documented returning-customer state with no `shopId` claim, the app can create the DC and then immediately get permission-denied trying to use it.
2026-05-02T00:20:01.975254Z ERROR codex_core::session: failed to record rollout items: thread 019de608-0432-72b3-a597-6f0c32ba318c not found
2026-05-02T00:20:02.031623Z ERROR codex_core::session: failed to record rollout items: thread 019de608-0393-7f51-80ed-b9b9bfe97c38 not found
The patch leaves the newly allowed phone-verified/no-shopId decision-circle flow unable to read or update the document it creates. Other hardened project-create and commit checks appear consistent with the current app writes.

Review comment:

- [P2] Grant no-claim DC customers read access — C:\Alok\Business Projects\Almira-Project\firestore.rules:838-840
  When `callerShopMatchesOrUnset(shopId)` takes the new phone-verified/no-claim branch, this create can now succeed for a returning customer, but the same document is still unreadable and unupdatable because `allow read`/`allow update` on `decision_circles` require `isShopMember(shopId)`, which is only `callerShopId() == shopId`. In the documented returning-customer state with no `shopId` claim, the app can create the DC and then immediately get permission-denied trying to use it.
