OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de658-213a-7c91-9f9f-c0b43582962e
--------
user
changes against 'enterprise-hardening/phase-5b'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 4a928454801d4cabb0df9c1ca4513d50451768f9; git diff --name-status 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
 .remember/remember.md                              |  14 +
 firestore.rules                                    | 124 +++++++-
 .../lib_core/lib/src/models/project_patch.dart     |   8 +
 .../lib/src/repositories/project_repo.dart         |  87 +++++-
 .../lib_core/test/cross_tenant_integrity_test.dart |  56 ++++
 .../test/repositories/project_repo_test.dart       | 245 ++++++++++++++-
 snap_now2.png                                      | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts           | 335 +++++++++++++++++++++
 8 files changed, 849 insertions(+), 20 deletions(-)
M	.remember/remember.md
M	firestore.rules
M	packages/lib_core/lib/src/models/project_patch.dart
M	packages/lib_core/lib/src/repositories/project_repo.dart
M	packages/lib_core/test/cross_tenant_integrity_test.dart
M	packages/lib_core/test/repositories/project_repo_test.dart
M	snap_now2.png
M	tools/src/cross_tenant_integrity.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=80 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules packages/lib_core/lib/src/models/project_patch.dart packages/lib_core/lib/src/repositories/project_repo.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:
diff --git a/firestore.rules b/firestore.rules
index e2aa9d6..0c98707 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -64,162 +64,171 @@ service cloud.firestore {
     // pollution path for non-anonymous-non-customer signed-in users.
     //
     // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
     // without a claim. A returning customer who completed phone-OTP has
     // sign_in_provider='phone' but still no shopId claim (no auth-flow
     // code path issues one for customer UIDs); without this branch they
     // were blocked from creating new drafts, chat threads, and decision
     // circles. Google-signed callers without a shopId claim remain
     // rejected — operators must have their claim provisioned before they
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
     // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
     // -------------------------------------------------------------------------
 
     function isOperatorOf(shopId) {
       return isShopOperator(shopId);
     }
 
     function isCustomerOf(shopId) {
       return isShopMember(shopId)
           && (isAnonymous() || isPhoneVerified());
     }
 
     // Yugma Labs platform admin — issued only via Admin SDK to Yugma engineers.
     // Never issued to shop-level operators (bhaiya/beta/munshi).
     // Required for cross-shop audit reads at /system/*.
+    //
+    // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
+    // Phase 5B's callerShopId — `request.auth.token.yugmaAdmin` THROWS on
+    // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
+    // short-circuit on the new project-revert audit read rule and on the
+    // pre-existing /system/audit_results read rules. Defensive Map.get()
+    // returns false safely for tokens without the claim. No behavior change
+    // for admins (their claim still resolves to true).
     function isYugmaAdmin() {
-      return isSignedIn() && request.auth.token.yugmaAdmin == true;
+      return isSignedIn()
+          && request.auth.token.get('yugmaAdmin', false) == true;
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
     // Catch-all default deny (REQUIRED — every collection must be explicit)
     // -------------------------------------------------------------------------
 
     match /{document=**} {
       allow read, write: if false;
     }
 
     // -------------------------------------------------------------------------
     // /shops/{shopId} — Shop document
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
       // /shops/{shopId}/theme/{docId} — ShopThemeTokens current doc
       // Read by customer app at onboarding, written by shopkeeper settings.
       // ---------------------------------------------------------------------
 
       match /theme/{themeDocId} {
         allow read: if isSignedIn();
         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
       }
 
       // ---------------------------------------------------------------------
       // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
       // ---------------------------------------------------------------------
 
       match /featureFlags/{flagId} {
         allow read: if isSignedIn();
         allow write: if false; // managed via Remote Config console only
       }
 
       // ---------------------------------------------------------------------
       // Sub-collections expand in Sprints 2–6 as stories ship:
       //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
       //
       // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
       // shared models repos target these four sub-collections:
       //   inventory/, operators/, voiceNotes/, curatedShortlists/
       // Each needs an explicit match clause — otherwise they fall through
       // to the catch-all `allow read, write: if false` at line 122-124 and
       // every repo call fails with permission-denied at runtime. Baseline
       // rules below honor the documented access model; per-story stories
       // (B1.4, B1.5, B1.6, B1.12, S4.1, S4.3, S4.4, S4.5) may refine.
       // ---------------------------------------------------------------------
 
       // ---------------------------------------------------------------------
       // /shops/{shopId}/operators/{uid} — per PRD S4.1 + S4.2.
@@ -551,165 +560,223 @@ service cloud.firestore {
                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                  'state', 'lineItems', 'totalAmount', 'updatedAt'
                                ]))
                            ||
                            // (2) Commit — draft|negotiating → committed.
                            //     Mirrors applyCustomerCommitPatch (computes
                            //     totalAmount from server-side line items).
                            //     Excludes lineItems (server-authoritative),
                            //     paymentMethod, customerVpa,
                            //     amountReceivedByShop, paidAt.
                            //
                            //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
                            //     is the OTP-at-commit gate (Five Truths #2 —
                            //     "Anon → Phone OTP at commit → silent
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
                            // (3) UPI / bank-transfer claim — committed →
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
                            // (4) Cancel — anything reachable → cancelled.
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
+                           // Same-state OR forward state transition through the
+                           // canonical state machine (excluding any → draft).
                            request.resource.data.state == resource.data.state
-                           || isValidProjectStateTransition(
-                                resource.data.state,
-                                request.resource.data.state
-                              )
+                           || (isValidProjectStateTransition(
+                                 resource.data.state,
+                                 request.resource.data.state
+                               )
+                               && request.resource.data.state != 'draft')
+                           ||
+                           // Phase 6 revert path. Target state is 'draft'. Source
+                           // is enumerated explicitly — only states with semantic
+                           // operator-revertability. `cancelled` is terminal and
+                           // is intentionally excluded (Codex Phase 6 r1 #1):
+                           // a cancelled project that has no outgoing state-
+                           // machine transition should not be implicitly
+                           // resurrected via revert. Lifts the
+                           // isValidProjectStateTransition restriction so the
+                           // operator may revert from paid / delivering / closed
+                           // / awaiting_verification (which the helper alone
+                           // would block).
+                           //
+                           // Strict required fields:
+                           //   - revertedByUid == caller (audit identity)
+                           //   - revertReason present
+                           //   - amountReceivedByShop == 0   (Triple Zero reset)
+                           //   - paidAt / committedAt / deliveredAt / closedAt
+                           //     all == null
+                           // The audit row at /shops/{shopId}/system/
+                           // project_reverts/history/{auditId} is best-effort
+                           // (see that rule); rules cannot force its creation.
+                           (request.resource.data.state == 'draft'
+                            && resource.data.state in [
+                                 'negotiating', 'committed', 'paid',
+                                 'delivering', 'closed',
+                                 'awaiting_verification'
+                               ]
+                            && request.resource.data.revertedByUid == request.auth.uid
+                            // Phase 6 r3 (Codex r3 #2): revertReason must be a
+                            // non-empty string, not just present. The previous
+                            // `'revertReason' in request.resource.data` accepted
+                            // a null value AND let a stale revertReason from a
+                            // prior revert/recommit cycle satisfy the check
+                            // without the operator writing a fresh reason.
+                            // Rules cannot enforce "freshly written" cleanly,
+                            // but requiring `is string` + `size() > 0` rules
+                            // out null/empty/wrong-type values from REST
+                            // bypassers and matches what the Dart layer already
+                            // writes (always a non-empty string).
+                            && request.resource.data.revertReason is string
+                            && request.resource.data.revertReason.size() > 0
+                            && request.resource.data.amountReceivedByShop == 0
+                            && request.resource.data.paidAt == null
+                            && request.resource.data.committedAt == null
+                            && request.resource.data.deliveredAt == null
+                            && request.resource.data.closedAt == null
+                            // Phase 6 r2 (Codex r2 #1): customer-payment
+                            // metadata must also be cleared. Without this,
+                            // a draft inherits a stale paymentMethod /
+                            // customerVpa from a previous paid lifecycle
+                            // and the mark-paid flow's `?? 'cash'` fallback
+                            // applies it to a new payment.
+                            && request.resource.data.paymentMethod == null
+                            && request.resource.data.customerVpa == null)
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
       // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
       // 1:1 chat per project (threadId == projectId).
       // Metadata doc: participantUids, unread counts, last message preview.
       // ---------------------------------------------------------------------
 
       match /chatThreads/{threadId} {
         // Read: customer reads their own thread via customerUid match (works for
         // anonymous users who have no shopId claim); operators read all threads
         // in their shop via isShopOperator (which checks the shopId token claim).
         // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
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
         // shopId/customerUid/threadId are ownership fields — not in allowlist.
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
         // Per PRD P2.5, P2.6, P2.7 + SAD §6 immutability rule.
         // Messages are immutable after create — only readByUids can update.
         // -----------------------------------------------------------------
 
         match /messages/{messageId} {
           // Read: look up the parent thread's customerUid to allow the thread
           // owner (including anonymous users who have no shopId claim) and
           // shop operators. WS5.1: was bare isSignedIn() — now tenant-scoped.
           allow read: if isSignedIn()
                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                           || isShopOperator(shopId));
 
           // Create: only the thread's customerUid or a shop operator may post.
           // authorUid must match the caller. shopIsWritable prevents writes
           // into deactivated shops. The get() on the parent thread verifies
           // membership without a separate collection lookup.
           allow create: if isSignedIn()
@@ -840,109 +907,156 @@ service cloud.firestore {
         //
         // Cost: one rule get() per DC create — once-per-draft under PRD P2.1
         // auto-create-on-first-draft, well within 30-read budget.
         //
         // OUT OF SCOPE — full anonymous-write-surface closure remains a
         // Phase 9+ App Check + CF migration concern. This phase only closes
         // the DC-specific orphan / cross-customer sub-surface.
         allow create: if isSignedIn()
                       && shopIdMatches(shopId)
                       && shopIsWritable(shopId)
                       && callerShopMatchesOrUnset(shopId)
                       && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId))
                       && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId)).data.customerUid == request.auth.uid
                       && request.resource.data.projectId == dcId
                       && request.resource.data.shopId == shopId
                       && request.resource.data.primaryCustomerUid == request.auth.uid
                       && request.resource.data.keys().hasOnly([
                            'projectId', 'shopId', 'primaryCustomerUid',
                            'participants', 'createdAt'
                          ]);
 
         // Update: shop members (operators) OR the DC's primary customer.
         // shopId / projectId / primaryCustomerUid are ownership fields —
         // not in allowlist; only personas / updatedAt / lastActivityAt /
         // inviteState can change post-create.
         //
         // Phase 5C r2 (Codex r6 #1): added customer-owned update path so
         // returning phone-verified customers (no shopId claim) can edit
         // their own DC's personas/inviteState. Same callerShopMatchesOrUnset
         // gate as the read rule above, plus the field-level allowlist still
         // blocks identity rewrites.
         allow update: if isSignedIn()
                       && shopIdMatches(shopId)
                       && shopIsWritable(shopId)
                       && (
                         isShopMember(shopId)
                         || (resource.data.primaryCustomerUid == request.auth.uid
                             && callerShopMatchesOrUnset(shopId))
                       )
                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                            'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
                          ]);
 
         allow delete: if false;
       }
 
       // ---------------------------------------------------------------------
       // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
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
       // /shops/{shopId}/telemetry/{docId} — per PRD S4.16
       // Media spend counters, usage metrics. Written by adapter + Cloud Fn.
       // ---------------------------------------------------------------------
 
       match /telemetry/{docId} {
         allow read: if isShopOperator(shopId);
         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
       }
 
       // ---------------------------------------------------------------------
       // /shops/{shopId}/today_tasks/{taskId} — per PRD S4.13
       // Per-operator daily task completion tracking.
       // ---------------------------------------------------------------------
 
       match /today_tasks/{taskId} {
         allow read: if isShopOperator(shopId);
         allow create, update: if isShopOperator(shopId)
                               && shopIsWritable(shopId);
         allow delete: if false;
       }
+
+      // ---------------------------------------------------------------------
+      // /shops/{shopId}/system/project_reverts/history/{auditId} — Phase 6
+      //
+      // Append-only audit trail for operator revert events. Written
+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
+      // transaction as the project state change.
+      //
+      // BEST-EFFORT defense-in-depth — NOT authoritative. A cooperating
+      // operator using applyOperatorRevertPatch produces both the project
+      // state change AND the audit row atomically. A hostile operator
+      // reaching the REST API directly can write the project state change
+      // without writing the audit row — rules cannot force creation of a
+      // sibling document. Append-only protections (`update, delete: if
+      // false`) make tampering with existing rows impossible. Authoritative
+      // audit requires a Firestore-trigger Cloud Function on /projects
+      // onDocumentUpdated; queued for Phase 9+.
+      // ---------------------------------------------------------------------
+
+      match /system/project_reverts {
+        allow read, write: if false;
+
+        match /history/{auditId} {
+          allow read: if isYugmaAdmin() || isShopOperator(shopId);
+          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
+          // not require presence; combine with hasAll to require the full
+          // 8-field shape, and verify auditId matches the path. Append-only
+          // means malformed rows cannot be repaired, so reject incomplete
+          // writes at create time.
+          allow create: if isShopOperator(shopId)
+                        && shopIsWritable(shopId)
+                        && request.resource.data.auditId == auditId
+                        && request.resource.data.shopId == shopId
+                        && request.resource.data.revertedByUid == request.auth.uid
+                        && request.resource.data.keys().hasAll([
+                             'auditId', 'projectId', 'shopId', 'revertedByUid',
+                             'reason', 'previousState',
+                             'previousAmountReceivedByShop', 'revertedAt'
+                           ])
+                        && request.resource.data.keys().hasOnly([
+                             'auditId', 'projectId', 'shopId', 'revertedByUid',
+                             'reason', 'previousState',
+                             'previousAmountReceivedByShop', 'revertedAt'
+                           ]);
+          allow update, delete: if false;
+        }
+      }
     }
 
     // -------------------------------------------------------------------------
     // /system/{docId} — Audit trail and system state (SEC006 fix)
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
     // /operators/{uid} — Shopkeeper / son / munshi mapping
     // Created by signupNewOperator Cloud Function only.
     // -------------------------------------------------------------------------
 
     match /operators/{uid} {
       allow read: if isSignedIn() && request.auth.uid == uid;
       allow write: if false;
     }
   }
 }
diff --git a/packages/lib_core/lib/src/models/project_patch.dart b/packages/lib_core/lib/src/models/project_patch.dart
index f37a378..4c2ed0f 100644
--- a/packages/lib_core/lib/src/models/project_patch.dart
+++ b/packages/lib_core/lib/src/models/project_patch.dart
@@ -273,114 +273,122 @@ class ProjectOperatorPatch with _$ProjectOperatorPatch {
 ///   3. Reads totalAmount from server snapshot
 ///   4. Writes state=paid, amountReceivedByShop=totalAmount, paidAt=server,
 ///      paymentMethod=arg in one atomic write.
 ///
 /// Triple Zero invariant becomes non-trivial: the field flips from 0 to
 /// totalAmount only at this moment, and only by an authenticated operator.
 @freezed
 class ProjectOperatorMarkPaidPatch with _$ProjectOperatorMarkPaidPatch {
   const factory ProjectOperatorMarkPaidPatch({
     /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
     required String paymentMethod,
   }) = _ProjectOperatorMarkPaidPatch;
 
   const ProjectOperatorMarkPaidPatch._();
 
   static const _allowedMethods = {'cash', 'upi', 'cod', 'bank_transfer'};
 
   bool get hasValidMethod => _allowedMethods.contains(paymentMethod);
 
   /// The repo supplies `totalAmount` from the server snapshot — never the
   /// client. Mirrors the commit patch's totalAmount-from-snapshot pattern.
   Map<String, Object?> toFirestoreMap({
     required int totalAmount,
   }) {
     return <String, Object?>{
       'state': 'paid',
       'amountReceivedByShop': totalAmount,
       'paymentMethod': paymentMethod,
     };
   }
 }
 
 /// Operator's typed close patch. Phase 3: re-asserts the Triple Zero
 /// invariant transactionally before writing closedAt. Replaces the generic
 /// applyOperatorPatch(state: closed) callsite.
 @freezed
 class ProjectOperatorClosePatch with _$ProjectOperatorClosePatch {
   const factory ProjectOperatorClosePatch() = _ProjectOperatorClosePatch;
 
   const ProjectOperatorClosePatch._();
 
   Map<String, Object?> toFirestoreMap() => <String, Object?>{
         'state': 'closed',
       };
 }
 
 /// Operator cross-partition mutation: reverting a committed Project back to
 /// `draft` (PRD I6.12 edge case #2). Writes an audit log entry to
 /// `shops/{shopId}/audit/{eventId}` as part of the same transaction.
 ///
 /// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALL
 /// downstream state timestamps AND the Triple Zero invariant field must
 /// be nulled when reverting, otherwise a Project that was paid/delivered/
 /// closed and then reverted to draft would carry stale timestamps from
 /// its prior state machine path. The security rule at §6 enforces
 /// `state == 'draft'` → `paidAt == null AND deliveredAt == null AND
 /// closedAt == null AND amountReceivedByShop == 0`.
 @freezed
 class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
   const factory ProjectOperatorRevertPatch({
     required String revertedByUid,
     required String reason,
   }) = _ProjectOperatorRevertPatch;
 
   const ProjectOperatorRevertPatch._();
 
   Map<String, Object?> toFirestoreMap() => <String, Object?>{
         'state': 'draft',
         // Null every downstream timestamp — the revert returns the Project
         // to the draft state machine root, so any paidAt/deliveredAt/
         // closedAt recorded under the committed subtree is now invalid.
         'committedAt': null,
         'paidAt': null,
         'deliveredAt': null,
         'closedAt': null,
         // Reset the Triple Zero invariant field. A paid Project reverted
         // to draft must not carry a non-zero amountReceivedByShop because
         // the `paid` state is no longer reachable from `draft` without
         // going through C3.5 UPI payment flow again.
         'amountReceivedByShop': 0,
+        // Phase 6 r2 (Codex r2 #1): null the customer-payment metadata too.
+        // Without this, a paid project reverted to draft retains
+        // paymentMethod ('upi'/'cod'/'bank_transfer') and customerVpa, and
+        // when the customer re-commits the mark-paid flow falls back via
+        // `project.paymentMethod ?? 'cash'` — applying a stale method to
+        // a new payment. paymentMethod is documented as null for drafts.
+        'paymentMethod': null,
+        'customerVpa': null,
         // Audit trail — who reverted and why (written alongside the
         // transaction that modifies the Project doc).
         'revertedByUid': revertedByUid,
         'revertReason': reason,
       };
 }
 
 // -----------------------------------------------------------------------------
 // System-owned patches (Cloud Functions only)
 // -----------------------------------------------------------------------------
 
 /// Fields only Cloud Functions are allowed to mutate on a Project document.
 /// All three fields maintain monotonic invariants — `lastMessageAt` uses
 /// `FieldValue.serverTimestamp()` + transactional get per SAD §9 invariant #3.
 @freezed
 class ProjectSystemPatch with _$ProjectSystemPatch {
   const factory ProjectSystemPatch({
     String? lastMessagePreview,
     DateTime? lastMessageAt,
     DateTime? updatedAt,
   }) = _ProjectSystemPatch;
 
   const ProjectSystemPatch._();
 
   Map<String, Object?> toFirestoreMap() {
     final out = <String, Object?>{};
     if (lastMessagePreview != null) {
       out['lastMessagePreview'] = lastMessagePreview;
     }
     if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
     if (updatedAt != null) out['updatedAt'] = updatedAt;
     return out;
   }
 }
diff --git a/packages/lib_core/lib/src/repositories/project_repo.dart b/packages/lib_core/lib/src/repositories/project_repo.dart
index 4e79998..023658a 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -215,248 +215,333 @@ class ProjectRepo {
           'not-found',
           'Project does not exist',
         );
       }
       final data = snap.data()!;
       final currentState = data['state'] as String?;
       if (currentState != 'committed' &&
           currentState != 'awaiting_verification') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot mark paid in state $currentState — '
               'only committed or awaiting_verification allowed',
         );
       }
       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
       if (totalAmount <= 0) {
         throw ProjectRepoException(
           'zero-amount',
           'Cannot mark paid with totalAmount=$totalAmount',
         );
       }
       final map = patch.toFirestoreMap(totalAmount: totalAmount);
       map['paidAt'] = FieldValue.serverTimestamp();
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('operator mark-paid: projectId=$projectId '
         'method=${patch.paymentMethod}');
   }
 
   /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
   /// Triple Zero invariant transactionally before writing closedAt. Replaces
   /// the generic applyOperatorPatch(state: closed) callsite.
   ///
   /// Throws ProjectRepoException with codes:
   ///   - 'not-found': project does not exist
   ///   - 'invalid-state-transition': source state ≠ paid/delivering
   ///   - 'triple-zero-violation': amountReceivedByShop ≠ totalAmount
   Future<void> applyOperatorClosePatch(
     String projectId,
     ProjectOperatorClosePatch patch,
   ) async {
     final ref = _projectsCollection().doc(projectId);
     await _firestore.runTransaction((txn) async {
       final snap = await txn.get(ref);
       if (!snap.exists) {
         throw const ProjectRepoException('not-found', 'Project does not exist');
       }
       final data = snap.data()!;
       final currentState = data['state'] as String?;
       if (currentState != 'paid' && currentState != 'delivering') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot close in state $currentState — '
               'only paid or delivering allowed',
         );
       }
       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
       final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
       if (received != totalAmount) {
         throw ProjectRepoException(
           'triple-zero-violation',
           'Cannot close: amountReceivedByShop ($received) '
               '!= totalAmount ($totalAmount)',
         );
       }
       final map = patch.toFirestoreMap();
       map['closedAt'] = FieldValue.serverTimestamp();
       // Back-fill deliveredAt if the operator closed a paid (not delivering)
       // project — i.e. the customer picked up at the shop without a
       // separate delivery leg.
       if (data['deliveredAt'] == null) {
         map['deliveredAt'] = FieldValue.serverTimestamp();
       }
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('operator close: projectId=$projectId');
   }
 
+  /// Operator's typed revert: any reachable post-draft state → draft.
+  ///
+  /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
+  /// revertReason} via applyOperatorPatch" path with a transactional method
+  /// that nulls every downstream timestamp + the Triple Zero field, and
+  /// writes a best-effort audit row to
+  /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
+  /// transaction as the project state change.
+  ///
+  /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
+  /// authoritative. A cooperating operator using this method produces both
+  /// writes atomically. A hostile operator reaching the Firestore REST API
+  /// directly can write the project state change without writing the audit
+  /// row — security rules cannot force creation of a sibling document.
+  /// Append-only protections (`update, delete: if false` on the history
+  /// collection) make tampering with existing rows impossible. If
+  /// authoritative audit is required, plan a Firestore-trigger Cloud
+  /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
+  ///
+  /// Throws [ProjectRepoException] with codes:
+  ///   - 'not-found': project does not exist
+  ///   - 'invalid-state-transition': source state is already draft
+  Future<void> applyOperatorRevertPatch(
+    String projectId,
+    ProjectOperatorRevertPatch patch,
+  ) async {
+    final ref = _projectsCollection().doc(projectId);
+    final auditRef = _firestore
+        .collection('shops')
+        .doc(_shopIdProvider.shopId)
+        .collection('system')
+        .doc('project_reverts')
+        .collection('history')
+        .doc();
+
+    String? previousState;
+    await _firestore.runTransaction((txn) async {
+      final snap = await txn.get(ref);
+      if (!snap.exists) {
+        throw const ProjectRepoException('not-found', 'Project does not exist');
+      }
+      final data = snap.data()!;
+      final currentState = data['state'] as String?;
+      // Codex Phase 6 r1 #1: enumerate revertable source states explicitly.
+      // `cancelled` is terminal — no outgoing transition in the state
+      // machine — and must not be silently resurrected via revert. `draft`
+      // is the target state; reverting from draft is a no-op.
+      const revertableSourceStates = <String>{
+        'negotiating',
+        'committed',
+        'paid',
+        'delivering',
+        'closed',
+        'awaiting_verification',
+      };
+      if (!revertableSourceStates.contains(currentState)) {
+        throw ProjectRepoException(
+          'invalid-state-transition',
+          'Cannot revert from $currentState — '
+              'allowed source states: ${revertableSourceStates.join(", ")}',
+        );
+      }
+      previousState = currentState;
+
+      final revertMap = patch.toFirestoreMap();
+      revertMap['updatedAt'] = FieldValue.serverTimestamp();
+      txn.set(ref, revertMap, SetOptions(merge: true));
+
+      txn.set(auditRef, <String, dynamic>{
+        'auditId': auditRef.id,
+        'projectId': projectId,
+        'shopId': _shopIdProvider.shopId,
+        'revertedByUid': patch.revertedByUid,
+        'reason': patch.reason,
+        'previousState': currentState,
+        'previousAmountReceivedByShop':
+            (data['amountReceivedByShop'] as num?)?.toInt() ?? 0,
+        'revertedAt': FieldValue.serverTimestamp(),
+      });
+    });
+    _log.info('operator revert: projectId=$projectId '
+        'previousState=$previousState by=${patch.revertedByUid}');
+  }
+
   /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
   /// `committed`; the operator advances state when cash is collected at
   /// delivery via `applyOperatorMarkPaidPatch` (committed → paid).
   Future<void> applyCustomerCodPatch(
     String projectId,
     ProjectCustomerCodPatch patch,
   ) async {
     final ref = _projectsCollection().doc(projectId);
     await _firestore.runTransaction((txn) async {
       final snap = await txn.get(ref);
       if (!snap.exists) {
         throw const ProjectRepoException('not-found', 'Project does not exist');
       }
       final currentState = snap.data()!['state'] as String?;
       if (currentState != 'committed') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot select COD in state $currentState — only committed allowed',
         );
       }
       final map = patch.toFirestoreMap();
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('customer COD tag applied (state stays committed): $projectId');
   }
 
   /// Typed customer cross-partition bank transfer — committed → awaiting_verification
   /// per C3.7. The shopkeeper must manually verify and move to `paid`.
   Future<void> applyCustomerBankTransferPatch(
     String projectId,
     ProjectCustomerBankTransferPatch patch,
   ) async {
     final ref = _projectsCollection().doc(projectId);
     await _firestore.runTransaction((txn) async {
       final snap = await txn.get(ref);
       if (!snap.exists) {
         throw const ProjectRepoException('not-found', 'Project does not exist');
       }
       final currentState = snap.data()!['state'] as String?;
       if (currentState != 'committed') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot select bank transfer in state $currentState — only committed',
         );
       }
       final map = patch.toFirestoreMap();
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('customer bank transfer patch applied: projectId=$projectId');
   }
 
   /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
   /// transitions `committed → awaiting_verification` (NOT paid). The operator
   /// must confirm the payment via `applyOperatorMarkPaidPatch` before the
   /// project moves to `paid`.
   ///
   /// Future PSP path: a Cloud Function with App Check + signed receipt
   /// verification will write `state: paid` via `applySystemPatch`. That path
   /// does not exist yet; until it does, every customer claim is just a claim.
   Future<void> applyCustomerPaymentPatch(
     String projectId,
     ProjectCustomerPaymentPatch patch,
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
       final currentState = snap.data()!['state'] as String?;
       if (currentState != 'committed') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot claim UPI payment in state $currentState — '
               'only committed can transition to awaiting_verification',
         );
       }
       final map = patch.toFirestoreMap();
       map['updatedAt'] = FieldValue.serverTimestamp();
       // Note: NO paidAt write here — payment is not confirmed yet.
       txn.set(ref, map, SetOptions(merge: true));
     });
-    _log.info('customer UPI claim recorded (awaiting_verification): $projectId');
+    _log.info(
+        'customer UPI claim recorded (awaiting_verification): $projectId');
   }
 
   /// Typed customer cross-partition commit — the draft/negotiating → committed
   /// transition per PRD C3.4. This is the "promote-to-operator-patch" path:
   /// the customer writes operator-partition fields for this one gated
   /// transition. Security rules enforce `state in ['draft', 'negotiating']
   /// && request.auth.uid == resource.data.customerUid`.
   ///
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
   /// the Triple Zero invariant on every later checkpoint — do not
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
           'Cannot commit Project in state $currentState — '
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
   // Phase 2 new methods — all callsites that were previously direct writes.
   // ---------------------------------------------------------------------------
 
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=60 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules' in C:\Alok\Business Projects\Almira-Project
 succeeded in 376ms:
diff --git a/firestore.rules b/firestore.rules
index e2aa9d6..0c98707 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -84,122 +84,131 @@ service cloud.firestore {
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
     // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
     // -------------------------------------------------------------------------
 
     function isOperatorOf(shopId) {
       return isShopOperator(shopId);
     }
 
     function isCustomerOf(shopId) {
       return isShopMember(shopId)
           && (isAnonymous() || isPhoneVerified());
     }
 
     // Yugma Labs platform admin — issued only via Admin SDK to Yugma engineers.
     // Never issued to shop-level operators (bhaiya/beta/munshi).
     // Required for cross-shop audit reads at /system/*.
+    //
+    // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
+    // Phase 5B's callerShopId — `request.auth.token.yugmaAdmin` THROWS on
+    // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
+    // short-circuit on the new project-revert audit read rule and on the
+    // pre-existing /system/audit_results read rules. Defensive Map.get()
+    // returns false safely for tokens without the claim. No behavior change
+    // for admins (their claim still resolves to true).
     function isYugmaAdmin() {
-      return isSignedIn() && request.auth.token.yugmaAdmin == true;
+      return isSignedIn()
+          && request.auth.token.get('yugmaAdmin', false) == true;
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
     // Catch-all default deny (REQUIRED — every collection must be explicit)
     // -------------------------------------------------------------------------
 
     match /{document=**} {
       allow read, write: if false;
     }
 
     // -------------------------------------------------------------------------
     // /shops/{shopId} — Shop document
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
       // /shops/{shopId}/theme/{docId} — ShopThemeTokens current doc
       // Read by customer app at onboarding, written by shopkeeper settings.
       // ---------------------------------------------------------------------
 
       match /theme/{themeDocId} {
         allow read: if isSignedIn();
         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
       }
 
       // ---------------------------------------------------------------------
       // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
       // ---------------------------------------------------------------------
 
       match /featureFlags/{flagId} {
@@ -571,125 +580,183 @@ service cloud.firestore {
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
                            // (3) UPI / bank-transfer claim — committed →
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
                            // (4) Cancel — anything reachable → cancelled.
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
+                           // Same-state OR forward state transition through the
+                           // canonical state machine (excluding any → draft).
                            request.resource.data.state == resource.data.state
-                           || isValidProjectStateTransition(
-                                resource.data.state,
-                                request.resource.data.state
-                              )
+                           || (isValidProjectStateTransition(
+                                 resource.data.state,
+                                 request.resource.data.state
+                               )
+                               && request.resource.data.state != 'draft')
+                           ||
+                           // Phase 6 revert path. Target state is 'draft'. Source
+                           // is enumerated explicitly — only states with semantic
+                           // operator-revertability. `cancelled` is terminal and
+                           // is intentionally excluded (Codex Phase 6 r1 #1):
+                           // a cancelled project that has no outgoing state-
+                           // machine transition should not be implicitly
+                           // resurrected via revert. Lifts the
+                           // isValidProjectStateTransition restriction so the
+                           // operator may revert from paid / delivering / closed
+                           // / awaiting_verification (which the helper alone
+                           // would block).
+                           //
+                           // Strict required fields:
+                           //   - revertedByUid == caller (audit identity)
+                           //   - revertReason present
+                           //   - amountReceivedByShop == 0   (Triple Zero reset)
+                           //   - paidAt / committedAt / deliveredAt / closedAt
+                           //     all == null
+                           // The audit row at /shops/{shopId}/system/
+                           // project_reverts/history/{auditId} is best-effort
+                           // (see that rule); rules cannot force its creation.
+                           (request.resource.data.state == 'draft'
+                            && resource.data.state in [
+                                 'negotiating', 'committed', 'paid',
+                                 'delivering', 'closed',
+                                 'awaiting_verification'
+                               ]
+                            && request.resource.data.revertedByUid == request.auth.uid
+                            // Phase 6 r3 (Codex r3 #2): revertReason must be a
+                            // non-empty string, not just present. The previous
+                            // `'revertReason' in request.resource.data` accepted
+                            // a null value AND let a stale revertReason from a
+                            // prior revert/recommit cycle satisfy the check
+                            // without the operator writing a fresh reason.
+                            // Rules cannot enforce "freshly written" cleanly,
+                            // but requiring `is string` + `size() > 0` rules
+                            // out null/empty/wrong-type values from REST
+                            // bypassers and matches what the Dart layer already
+                            // writes (always a non-empty string).
+                            && request.resource.data.revertReason is string
+                            && request.resource.data.revertReason.size() > 0
+                            && request.resource.data.amountReceivedByShop == 0
+                            && request.resource.data.paidAt == null
+                            && request.resource.data.committedAt == null
+                            && request.resource.data.deliveredAt == null
+                            && request.resource.data.closedAt == null
+                            // Phase 6 r2 (Codex r2 #1): customer-payment
+                            // metadata must also be cleared. Without this,
+                            // a draft inherits a stale paymentMethod /
+                            // customerVpa from a previous paid lifecycle
+                            // and the mark-paid flow's `?? 'cash'` fallback
+                            // applies it to a new payment.
+                            && request.resource.data.paymentMethod == null
+                            && request.resource.data.customerVpa == null)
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
       // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
       // 1:1 chat per project (threadId == projectId).
       // Metadata doc: participantUids, unread counts, last message preview.
       // ---------------------------------------------------------------------
 
       match /chatThreads/{threadId} {
         // Read: customer reads their own thread via customerUid match (works for
         // anonymous users who have no shopId claim); operators read all threads
         // in their shop via isShopOperator (which checks the shopId token claim).
         // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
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
         // shopId/customerUid/threadId are ownership fields — not in allowlist.
         allow update: if isSignedIn()
                       && shopIsWritable(shopId)
                       && (resource.data.customerUid == request.auth.uid
                           || isShopOperator(shopId))
                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                            'unreadCountForCustomer', 'unreadCountForOperator',
                            'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                          ]);
 
         allow delete: if false;
@@ -860,89 +927,136 @@ service cloud.firestore {
 
         // Update: shop members (operators) OR the DC's primary customer.
         // shopId / projectId / primaryCustomerUid are ownership fields —
         // not in allowlist; only personas / updatedAt / lastActivityAt /
         // inviteState can change post-create.
         //
         // Phase 5C r2 (Codex r6 #1): added customer-owned update path so
         // returning phone-verified customers (no shopId claim) can edit
         // their own DC's personas/inviteState. Same callerShopMatchesOrUnset
         // gate as the read rule above, plus the field-level allowlist still
         // blocks identity rewrites.
         allow update: if isSignedIn()
                       && shopIdMatches(shopId)
                       && shopIsWritable(shopId)
                       && (
                         isShopMember(shopId)
                         || (resource.data.primaryCustomerUid == request.auth.uid
                             && callerShopMatchesOrUnset(shopId))
                       )
                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                            'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
                          ]);
 
         allow delete: if false;
       }
 
       // ---------------------------------------------------------------------
       // /shops/{shopId}/golden_hour_photos/{photoId} — per PRD S4.5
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
       // /shops/{shopId}/telemetry/{docId} — per PRD S4.16
       // Media spend counters, usage metrics. Written by adapter + Cloud Fn.
       // ---------------------------------------------------------------------
 
       match /telemetry/{docId} {
         allow read: if isShopOperator(shopId);
         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
       }
 
       // ---------------------------------------------------------------------
       // /shops/{shopId}/today_tasks/{taskId} — per PRD S4.13
       // Per-operator daily task completion tracking.
       // ---------------------------------------------------------------------
 
       match /today_tasks/{taskId} {
         allow read: if isShopOperator(shopId);
         allow create, update: if isShopOperator(shopId)
                               && shopIsWritable(shopId);
         allow delete: if false;
       }
+
+      // ---------------------------------------------------------------------
+      // /shops/{shopId}/system/project_reverts/history/{auditId} — Phase 6
+      //
+      // Append-only audit trail for operator revert events. Written
+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
+      // transaction as the project state change.
+      //
+      // BEST-EFFORT defense-in-depth — NOT authoritative. A cooperating
+      // operator using applyOperatorRevertPatch produces both the project
+      // state change AND the audit row atomically. A hostile operator
+      // reaching the REST API directly can write the project state change
+      // without writing the audit row — rules cannot force creation of a
+      // sibling document. Append-only protections (`update, delete: if
+      // false`) make tampering with existing rows impossible. Authoritative
+      // audit requires a Firestore-trigger Cloud Function on /projects
+      // onDocumentUpdated; queued for Phase 9+.
+      // ---------------------------------------------------------------------
+
+      match /system/project_reverts {
+        allow read, write: if false;
+
+        match /history/{auditId} {
+          allow read: if isYugmaAdmin() || isShopOperator(shopId);
+          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
+          // not require presence; combine with hasAll to require the full
+          // 8-field shape, and verify auditId matches the path. Append-only
+          // means malformed rows cannot be repaired, so reject incomplete
+          // writes at create time.
+          allow create: if isShopOperator(shopId)
+                        && shopIsWritable(shopId)
+                        && request.resource.data.auditId == auditId
+                        && request.resource.data.shopId == shopId
+                        && request.resource.data.revertedByUid == request.auth.uid
+                        && request.resource.data.keys().hasAll([
+                             'auditId', 'projectId', 'shopId', 'revertedByUid',
+                             'reason', 'previousState',
+                             'previousAmountReceivedByShop', 'revertedAt'
+                           ])
+                        && request.resource.data.keys().hasOnly([
+                             'auditId', 'projectId', 'shopId', 'revertedByUid',
+                             'reason', 'previousState',
+                             'previousAmountReceivedByShop', 'revertedAt'
+                           ]);
+          allow update, delete: if false;
+        }
+      }
     }
 
     // -------------------------------------------------------------------------
     // /system/{docId} — Audit trail and system state (SEC006 fix)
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
     // /operators/{uid} — Shopkeeper / son / munshi mapping
     // Created by signupNewOperator Cloud Function only.
     // -------------------------------------------------------------------------
 
     match /operators/{uid} {
       allow read: if isSignedIn() && request.auth.uid == uid;
       allow write: if false;
     }
   }
 }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=80 4a928454801d4cabb0df9c1ca4513d50451768f9 -- packages/lib_core/lib/src/models/project_patch.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 366ms:
diff --git a/packages/lib_core/lib/src/models/project_patch.dart b/packages/lib_core/lib/src/models/project_patch.dart
index f37a378..4c2ed0f 100644
--- a/packages/lib_core/lib/src/models/project_patch.dart
+++ b/packages/lib_core/lib/src/models/project_patch.dart
@@ -273,114 +273,122 @@ class ProjectOperatorPatch with _$ProjectOperatorPatch {
 ///   3. Reads totalAmount from server snapshot
 ///   4. Writes state=paid, amountReceivedByShop=totalAmount, paidAt=server,
 ///      paymentMethod=arg in one atomic write.
 ///
 /// Triple Zero invariant becomes non-trivial: the field flips from 0 to
 /// totalAmount only at this moment, and only by an authenticated operator.
 @freezed
 class ProjectOperatorMarkPaidPatch with _$ProjectOperatorMarkPaidPatch {
   const factory ProjectOperatorMarkPaidPatch({
     /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
     required String paymentMethod,
   }) = _ProjectOperatorMarkPaidPatch;
 
   const ProjectOperatorMarkPaidPatch._();
 
   static const _allowedMethods = {'cash', 'upi', 'cod', 'bank_transfer'};
 
   bool get hasValidMethod => _allowedMethods.contains(paymentMethod);
 
   /// The repo supplies `totalAmount` from the server snapshot — never the
   /// client. Mirrors the commit patch's totalAmount-from-snapshot pattern.
   Map<String, Object?> toFirestoreMap({
     required int totalAmount,
   }) {
     return <String, Object?>{
       'state': 'paid',
       'amountReceivedByShop': totalAmount,
       'paymentMethod': paymentMethod,
     };
   }
 }
 
 /// Operator's typed close patch. Phase 3: re-asserts the Triple Zero
 /// invariant transactionally before writing closedAt. Replaces the generic
 /// applyOperatorPatch(state: closed) callsite.
 @freezed
 class ProjectOperatorClosePatch with _$ProjectOperatorClosePatch {
   const factory ProjectOperatorClosePatch() = _ProjectOperatorClosePatch;
 
   const ProjectOperatorClosePatch._();
 
   Map<String, Object?> toFirestoreMap() => <String, Object?>{
         'state': 'closed',
       };
 }
 
 /// Operator cross-partition mutation: reverting a committed Project back to
 /// `draft` (PRD I6.12 edge case #2). Writes an audit log entry to
 /// `shops/{shopId}/audit/{eventId}` as part of the same transaction.
 ///
 /// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALL
 /// downstream state timestamps AND the Triple Zero invariant field must
 /// be nulled when reverting, otherwise a Project that was paid/delivered/
 /// closed and then reverted to draft would carry stale timestamps from
 /// its prior state machine path. The security rule at §6 enforces
 /// `state == 'draft'` → `paidAt == null AND deliveredAt == null AND
 /// closedAt == null AND amountReceivedByShop == 0`.
 @freezed
 class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
   const factory ProjectOperatorRevertPatch({
     required String revertedByUid,
     required String reason,
   }) = _ProjectOperatorRevertPatch;
 
   const ProjectOperatorRevertPatch._();
 
   Map<String, Object?> toFirestoreMap() => <String, Object?>{
         'state': 'draft',
         // Null every downstream timestamp — the revert returns the Project
         // to the draft state machine root, so any paidAt/deliveredAt/
         // closedAt recorded under the committed subtree is now invalid.
         'committedAt': null,
         'paidAt': null,
         'deliveredAt': null,
         'closedAt': null,
         // Reset the Triple Zero invariant field. A paid Project reverted
         // to draft must not carry a non-zero amountReceivedByShop because
         // the `paid` state is no longer reachable from `draft` without
         // going through C3.5 UPI payment flow again.
         'amountReceivedByShop': 0,
+        // Phase 6 r2 (Codex r2 #1): null the customer-payment metadata too.
+        // Without this, a paid project reverted to draft retains
+        // paymentMethod ('upi'/'cod'/'bank_transfer') and customerVpa, and
+        // when the customer re-commits the mark-paid flow falls back via
+        // `project.paymentMethod ?? 'cash'` — applying a stale method to
+        // a new payment. paymentMethod is documented as null for drafts.
+        'paymentMethod': null,
+        'customerVpa': null,
         // Audit trail — who reverted and why (written alongside the
         // transaction that modifies the Project doc).
         'revertedByUid': revertedByUid,
         'revertReason': reason,
       };
 }
 
 // -----------------------------------------------------------------------------
 // System-owned patches (Cloud Functions only)
 // -----------------------------------------------------------------------------
 
 /// Fields only Cloud Functions are allowed to mutate on a Project document.
 /// All three fields maintain monotonic invariants — `lastMessageAt` uses
 /// `FieldValue.serverTimestamp()` + transactional get per SAD §9 invariant #3.
 @freezed
 class ProjectSystemPatch with _$ProjectSystemPatch {
   const factory ProjectSystemPatch({
     String? lastMessagePreview,
     DateTime? lastMessageAt,
     DateTime? updatedAt,
   }) = _ProjectSystemPatch;
 
   const ProjectSystemPatch._();
 
   Map<String, Object?> toFirestoreMap() {
     final out = <String, Object?>{};
     if (lastMessagePreview != null) {
       out['lastMessagePreview'] = lastMessagePreview;
     }
     if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
     if (updatedAt != null) out['updatedAt'] = updatedAt;
     return out;
   }
 }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=80 4a928454801d4cabb0df9c1ca4513d50451768f9 -- packages/lib_core/lib/src/repositories/project_repo.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 376ms:
diff --git a/packages/lib_core/lib/src/repositories/project_repo.dart b/packages/lib_core/lib/src/repositories/project_repo.dart
index 4e79998..023658a 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -215,248 +215,333 @@ class ProjectRepo {
           'not-found',
           'Project does not exist',
         );
       }
       final data = snap.data()!;
       final currentState = data['state'] as String?;
       if (currentState != 'committed' &&
           currentState != 'awaiting_verification') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot mark paid in state $currentState — '
               'only committed or awaiting_verification allowed',
         );
       }
       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
       if (totalAmount <= 0) {
         throw ProjectRepoException(
           'zero-amount',
           'Cannot mark paid with totalAmount=$totalAmount',
         );
       }
       final map = patch.toFirestoreMap(totalAmount: totalAmount);
       map['paidAt'] = FieldValue.serverTimestamp();
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('operator mark-paid: projectId=$projectId '
         'method=${patch.paymentMethod}');
   }
 
   /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
   /// Triple Zero invariant transactionally before writing closedAt. Replaces
   /// the generic applyOperatorPatch(state: closed) callsite.
   ///
   /// Throws ProjectRepoException with codes:
   ///   - 'not-found': project does not exist
   ///   - 'invalid-state-transition': source state ≠ paid/delivering
   ///   - 'triple-zero-violation': amountReceivedByShop ≠ totalAmount
   Future<void> applyOperatorClosePatch(
     String projectId,
     ProjectOperatorClosePatch patch,
   ) async {
     final ref = _projectsCollection().doc(projectId);
     await _firestore.runTransaction((txn) async {
       final snap = await txn.get(ref);
       if (!snap.exists) {
         throw const ProjectRepoException('not-found', 'Project does not exist');
       }
       final data = snap.data()!;
       final currentState = data['state'] as String?;
       if (currentState != 'paid' && currentState != 'delivering') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot close in state $currentState — '
               'only paid or delivering allowed',
         );
       }
       final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
       final received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;
       if (received != totalAmount) {
         throw ProjectRepoException(
           'triple-zero-violation',
           'Cannot close: amountReceivedByShop ($received) '
               '!= totalAmount ($totalAmount)',
         );
       }
       final map = patch.toFirestoreMap();
       map['closedAt'] = FieldValue.serverTimestamp();
       // Back-fill deliveredAt if the operator closed a paid (not delivering)
       // project — i.e. the customer picked up at the shop without a
       // separate delivery leg.
       if (data['deliveredAt'] == null) {
         map['deliveredAt'] = FieldValue.serverTimestamp();
       }
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('operator close: projectId=$projectId');
   }
 
+  /// Operator's typed revert: any reachable post-draft state → draft.
+  ///
+  /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
+  /// revertReason} via applyOperatorPatch" path with a transactional method
+  /// that nulls every downstream timestamp + the Triple Zero field, and
+  /// writes a best-effort audit row to
+  /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
+  /// transaction as the project state change.
+  ///
+  /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
+  /// authoritative. A cooperating operator using this method produces both
+  /// writes atomically. A hostile operator reaching the Firestore REST API
+  /// directly can write the project state change without writing the audit
+  /// row — security rules cannot force creation of a sibling document.
+  /// Append-only protections (`update, delete: if false` on the history
+  /// collection) make tampering with existing rows impossible. If
+  /// authoritative audit is required, plan a Firestore-trigger Cloud
+  /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
+  ///
+  /// Throws [ProjectRepoException] with codes:
+  ///   - 'not-found': project does not exist
+  ///   - 'invalid-state-transition': source state is already draft
+  Future<void> applyOperatorRevertPatch(
+    String projectId,
+    ProjectOperatorRevertPatch patch,
+  ) async {
+    final ref = _projectsCollection().doc(projectId);
+    final auditRef = _firestore
+        .collection('shops')
+        .doc(_shopIdProvider.shopId)
+        .collection('system')
+        .doc('project_reverts')
+        .collection('history')
+        .doc();
+
+    String? previousState;
+    await _firestore.runTransaction((txn) async {
+      final snap = await txn.get(ref);
+      if (!snap.exists) {
+        throw const ProjectRepoException('not-found', 'Project does not exist');
+      }
+      final data = snap.data()!;
+      final currentState = data['state'] as String?;
+      // Codex Phase 6 r1 #1: enumerate revertable source states explicitly.
+      // `cancelled` is terminal — no outgoing transition in the state
+      // machine — and must not be silently resurrected via revert. `draft`
+      // is the target state; reverting from draft is a no-op.
+      const revertableSourceStates = <String>{
+        'negotiating',
+        'committed',
+        'paid',
+        'delivering',
+        'closed',
+        'awaiting_verification',
+      };
+      if (!revertableSourceStates.contains(currentState)) {
+        throw ProjectRepoException(
+          'invalid-state-transition',
+          'Cannot revert from $currentState — '
+              'allowed source states: ${revertableSourceStates.join(", ")}',
+        );
+      }
+      previousState = currentState;
+
+      final revertMap = patch.toFirestoreMap();
+      revertMap['updatedAt'] = FieldValue.serverTimestamp();
+      txn.set(ref, revertMap, SetOptions(merge: true));
+
+      txn.set(auditRef, <String, dynamic>{
+        'auditId': auditRef.id,
+        'projectId': projectId,
+        'shopId': _shopIdProvider.shopId,
+        'revertedByUid': patch.revertedByUid,
+        'reason': patch.reason,
+        'previousState': currentState,
+        'previousAmountReceivedByShop':
+            (data['amountReceivedByShop'] as num?)?.toInt() ?? 0,
+        'revertedAt': FieldValue.serverTimestamp(),
+      });
+    });
+    _log.info('operator revert: projectId=$projectId '
+        'previousState=$previousState by=${patch.revertedByUid}');
+  }
+
   /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
   /// `committed`; the operator advances state when cash is collected at
   /// delivery via `applyOperatorMarkPaidPatch` (committed → paid).
   Future<void> applyCustomerCodPatch(
     String projectId,
     ProjectCustomerCodPatch patch,
   ) async {
     final ref = _projectsCollection().doc(projectId);
     await _firestore.runTransaction((txn) async {
       final snap = await txn.get(ref);
       if (!snap.exists) {
         throw const ProjectRepoException('not-found', 'Project does not exist');
       }
       final currentState = snap.data()!['state'] as String?;
       if (currentState != 'committed') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot select COD in state $currentState — only committed allowed',
         );
       }
       final map = patch.toFirestoreMap();
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('customer COD tag applied (state stays committed): $projectId');
   }
 
   /// Typed customer cross-partition bank transfer — committed → awaiting_verification
   /// per C3.7. The shopkeeper must manually verify and move to `paid`.
   Future<void> applyCustomerBankTransferPatch(
     String projectId,
     ProjectCustomerBankTransferPatch patch,
   ) async {
     final ref = _projectsCollection().doc(projectId);
     await _firestore.runTransaction((txn) async {
       final snap = await txn.get(ref);
       if (!snap.exists) {
         throw const ProjectRepoException('not-found', 'Project does not exist');
       }
       final currentState = snap.data()!['state'] as String?;
       if (currentState != 'committed') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot select bank transfer in state $currentState — only committed',
         );
       }
       final map = patch.toFirestoreMap();
       map['updatedAt'] = FieldValue.serverTimestamp();
       txn.set(ref, map, SetOptions(merge: true));
     });
     _log.info('customer bank transfer patch applied: projectId=$projectId');
   }
 
   /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
   /// transitions `committed → awaiting_verification` (NOT paid). The operator
   /// must confirm the payment via `applyOperatorMarkPaidPatch` before the
   /// project moves to `paid`.
   ///
   /// Future PSP path: a Cloud Function with App Check + signed receipt
   /// verification will write `state: paid` via `applySystemPatch`. That path
   /// does not exist yet; until it does, every customer claim is just a claim.
   Future<void> applyCustomerPaymentPatch(
     String projectId,
     ProjectCustomerPaymentPatch patch,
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
       final currentState = snap.data()!['state'] as String?;
       if (currentState != 'committed') {
         throw ProjectRepoException(
           'invalid-state-transition',
           'Cannot claim UPI payment in state $currentState — '
               'only committed can transition to awaiting_verification',
         );
       }
       final map = patch.toFirestoreMap();
       map['updatedAt'] = FieldValue.serverTimestamp();
       // Note: NO paidAt write here — payment is not confirmed yet.
       txn.set(ref, map, SetOptions(merge: true));
     });
-    _log.info('customer UPI claim recorded (awaiting_verification): $projectId');
+    _log.info(
+        'customer UPI claim recorded (awaiting_verification): $projectId');
   }
 
   /// Typed customer cross-partition commit — the draft/negotiating → committed
   /// transition per PRD C3.4. This is the "promote-to-operator-patch" path:
   /// the customer writes operator-partition fields for this one gated
   /// transition. Security rules enforce `state in ['draft', 'negotiating']
   /// && request.auth.uid == resource.data.customerUid`.
   ///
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
   /// the Triple Zero invariant on every later checkpoint — do not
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
           'Cannot commit Project in state $currentState — '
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
   // Phase 2 new methods — all callsites that were previously direct writes.
   // ---------------------------------------------------------------------------
 
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=60 4a928454801d4cabb0df9c1ca4513d50451768f9 -- packages/lib_core/test/cross_tenant_integrity_test.dart packages/lib_core/test/repositories/project_repo_test.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 397ms:
diff --git a/packages/lib_core/test/cross_tenant_integrity_test.dart b/packages/lib_core/test/cross_tenant_integrity_test.dart
index b34d946..fd9022f 100644
--- a/packages/lib_core/test/cross_tenant_integrity_test.dart
+++ b/packages/lib_core/test/cross_tenant_integrity_test.dart
@@ -235,120 +235,176 @@ void main() {
         expect(map.keys, isNot(contains('occasion')));
         expect(map.keys, isNot(contains('totalAmount')));
       });
     });
 
     // -------------------------------------------------------------------------
     // UdhaarLedger RBI guardrails
     // -------------------------------------------------------------------------
 
     group('UdhaarLedger RBI guardrails', () {
       test('default reminderOptInByBhaiya is false', () {
         final u = UdhaarLedger(
           ledgerId: 'u1',
           shopId: 's1',
           customerId: 'c1',
           recordedAmount: 10000,
           runningBalance: 10000,
         );
         expect(u.reminderOptInByBhaiya, isFalse);
         expect(u.canSendAnotherReminder, isFalse);
       });
 
       test('reminderCadenceDays out of [7,30] is rejected by patch', () {
         expect(
           () => const UdhaarLedgerOperatorPatch(reminderCadenceDays: 6)
               .toFirestoreMap(),
           throwsArgumentError,
         );
         expect(
           () => const UdhaarLedgerOperatorPatch(reminderCadenceDays: 31)
               .toFirestoreMap(),
           throwsArgumentError,
         );
       });
 
       test('reminderCountLifetime capped at 3 by system patch', () {
         expect(
           () => const UdhaarLedgerSystemPatch(reminderCountLifetime: 4)
               .toFirestoreMap(),
           throwsArgumentError,
         );
       });
     });
 
     // -------------------------------------------------------------------------
     // ProjectRepo partition enforcement — fake_cloud_firestore shape test
     // -------------------------------------------------------------------------
 
     group('ProjectRepo enforces partition at write time', () {
       late FakeFirebaseFirestore fakeFirestore;
       late ProjectRepo repo;
 
       setUp(() {
         fakeFirestore = FakeFirebaseFirestore();
         repo = ProjectRepo(
           firestore: fakeFirestore,
           shopIdProvider: const ShopIdProvider('sunil-trading-company'),
         );
       });
 
+      test(
+          'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
+          () async {
+        // Cross-tenant shape invariant: the audit row written by
+        // applyOperatorRevertPatch must live under the SAME shopId path
+        // that the project does. Proves the new method respects the
+        // tenant scoping that the rest of ProjectRepo enforces.
+        const shopId = 'sunil-trading-company';
+        await fakeFirestore
+            .collection('shops')
+            .doc(shopId)
+            .collection('projects')
+            .doc('p-revert-shape')
+            .set(<String, Object?>{
+          'projectId': 'p-revert-shape',
+          'shopId': shopId,
+          'customerUid': 'alice',
+          'customerId': 'alice',
+          'state': 'committed',
+          'totalAmount': 500,
+          'amountReceivedByShop': 0,
+          'committedAt': DateTime.now(),
+        });
+
+        await repo.applyOperatorRevertPatch(
+          'p-revert-shape',
+          const ProjectOperatorRevertPatch(
+            revertedByUid: 'op-shape',
+            reason: 'shape test',
+          ),
+        );
+
+        // Audit row must exist in this tenant's namespace.
+        final ownAudits = await fakeFirestore
+            .collection('shops')
+            .doc(shopId)
+            .collection('system')
+            .doc('project_reverts')
+            .collection('history')
+            .get();
+        expect(ownAudits.docs.length, equals(1));
+        expect(ownAudits.docs.first.data()['shopId'], equals(shopId));
+        expect(
+            ownAudits.docs.first.data()['projectId'], equals('p-revert-shape'));
+
+        // No audit row leaks into a foreign tenant's namespace.
+        final foreignAudits = await fakeFirestore
+            .collection('shops')
+            .doc('shop_intruder')
+            .collection('system')
+            .doc('project_reverts')
+            .collection('history')
+            .get();
+        expect(foreignAudits.docs, isEmpty);
+      });
+
       test('applyCustomerPatch only writes customer-owned fields', () async {
         // Seed a project first.
         await fakeFirestore
             .collection('shops')
             .doc('sunil-trading-company')
             .collection('projects')
             .doc('p1')
             .set(<String, Object?>{
           'shopId': 'sunil-trading-company',
           'customerId': 'c1',
           'state': 'draft',
           'totalAmount': 25000,
           'amountReceivedByShop': 0,
         });
 
         await repo.applyCustomerPatch(
           'p1',
           const ProjectCustomerPatch(
             occasion: 'shaadi',
             unreadCountForCustomer: 0,
           ),
         );
 
         final snap = await fakeFirestore
             .collection('shops')
             .doc('sunil-trading-company')
             .collection('projects')
             .doc('p1')
             .get();
 
         expect(snap.data()!['occasion'], equals('shaadi'));
         // Operator and system fields must not be touched.
         expect(snap.data()!['totalAmount'], equals(25000));
         expect(snap.data()!['amountReceivedByShop'], equals(0));
         expect(snap.data()!['state'], equals('draft'));
       });
     });
   });
 }
 
 // -----------------------------------------------------------------------------
 // Helpers
 // -----------------------------------------------------------------------------
 
 Shop _minimalShop({ShopLifecycle lifecycle = ShopLifecycle.active}) {
   final now = DateTime.now();
   return Shop(
     shopId: 'sunil-trading-company',
     brandName: 'Sunil Trading Company',
     brandNameDevanagari: 'सुनील ट्रेडिंग कंपनी',
     ownerUid: 'op-1',
     market: 'Harringtonganj, Ayodhya',
     createdAt: now,
     activeFromDay: now,
     shopLifecycle: lifecycle,
   );
 }
 
 Project _minimalProject() => Project(
       projectId: 'p1',
diff --git a/packages/lib_core/test/repositories/project_repo_test.dart b/packages/lib_core/test/repositories/project_repo_test.dart
index 5277ab3..33ad65c 100644
--- a/packages/lib_core/test/repositories/project_repo_test.dart
+++ b/packages/lib_core/test/repositories/project_repo_test.dart
@@ -1,61 +1,61 @@
-﻿// =============================================================================
+// =============================================================================
 // ProjectRepo tests â€” commit transaction + Triple Zero invariant (C3.4 AC #4).
 //
 // Tests applyCustomerCommitPatch against fake_cloud_firestore to verify:
 //   1. Happy path: draft â†’ committed transition
 //   2. Triple Zero invariant: amountReceivedByShop == totalAmount
 //   3. State precondition: rejects non-draft/negotiating states
 //   4. Total amount computed from server-side line items
 // =============================================================================
 
 import 'package:cloud_firestore/cloud_firestore.dart';
 import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
 import 'package:flutter_test/flutter_test.dart';
 import 'package:lib_core/src/models/line_item.dart';
 import 'package:lib_core/src/models/project.dart';
 import 'package:lib_core/src/models/project_patch.dart';
 import 'package:lib_core/src/repositories/project_repo.dart';
 import 'package:lib_core/src/shop_id_provider.dart';
 
 const shopId = 'sunil-trading-company';
 
 void main() {
   late FakeFirebaseFirestore firestore;
   late ProjectRepo repo;
   late CollectionReference<Map<String, dynamic>> projectsCol;
 
   setUp(() {
     firestore = FakeFirebaseFirestore();
     repo = ProjectRepo(
       firestore: firestore,
       shopIdProvider: const ShopIdProvider(shopId),
     );
     projectsCol =
         firestore.collection('shops').doc(shopId).collection('projects');
   });
 
   /// Helper: seed a draft project with line items.
   Future<String> seedDraftProject({
     required List<Map<String, dynamic>> lineItems,
     String state = 'draft',
   }) async {
     final ref = projectsCol.doc();
     await ref.set({
       'projectId': ref.id,
       'shopId': shopId,
       'customerId': 'test-customer-uid',
       'customerUid': 'test-customer-uid',
       'state': state,
       'totalAmount': 0,
       'amountReceivedByShop': 0,
       'lineItems': lineItems,
       'unreadCountForCustomer': 0,
       'unreadCountForShopkeeper': 0,
       'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
     });
     return ref.id;
   }
 
   // ===========================================================================
   // applyCustomerCommitPatch â€” happy path
   // ===========================================================================
@@ -370,592 +370,809 @@ void main() {
         isTrue,
         reason: 'COD patch must not transition past committed; got $stateAfter',
       );
       // amountReceivedByShop must remain 0 — no money has changed hands.
       expect((snap.data()!['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
     });
 
     test('COD selection rejects on non-committed state (e.g. draft)', () async {
       final ref = projectsCol.doc();
       await ref.set({
         'projectId': ref.id,
         'shopId': shopId,
         'customerId': 'test-customer-uid',
         'customerUid': 'test-customer-uid',
         'state': 'draft',
         'totalAmount': 5000,
         'amountReceivedByShop': 0,
         'lineItems': <Map<String, dynamic>>[],
         'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
       });
 
       expect(
         () => repo.applyCustomerCodPatch(
           ref.id,
           const ProjectCustomerCodPatch(),
         ),
         throwsA(isA<ProjectRepoException>().having(
           (e) => e.code,
           'code',
           'invalid-state-transition',
         )),
       );
     });
   });
 
   // ===========================================================================
   // applyOperatorMarkPaidPatch — Phase 3 (operator's typed payment confirmation)
   // ===========================================================================
 
   group('applyOperatorMarkPaidPatch', () {
     Future<String> seedProject({
       required String state,
       int totalAmount = 18000,
       int amountReceivedByShop = 0,
     }) async {
       final ref = projectsCol.doc();
       await ref.set({
         'projectId': ref.id,
         'shopId': shopId,
         'customerId': 'test-customer-uid',
         'customerUid': 'test-customer-uid',
         'state': state,
         'totalAmount': totalAmount,
         'amountReceivedByShop': amountReceivedByShop,
         'lineItems': <Map<String, dynamic>>[],
         'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
       });
       return ref.id;
     }
 
-    test('committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
+    test(
+        'committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
         () async {
       final projectId = await seedProject(state: 'committed');
 
       await repo.applyOperatorMarkPaidPatch(
         projectId,
         const ProjectOperatorMarkPaidPatch(paymentMethod: 'cod'),
       );
 
       final data = (await projectsCol.doc(projectId).get()).data()!;
       expect(data['state'], 'paid');
       expect(data['paymentMethod'], 'cod');
       expect(data['amountReceivedByShop'], 18000); // == totalAmount
       expect(data['paidAt'], isNotNull);
     });
 
     test('awaiting_verification → paid succeeds (operator confirms UPI/bank)',
         () async {
       final projectId = await seedProject(state: 'awaiting_verification');
 
       await repo.applyOperatorMarkPaidPatch(
         projectId,
         const ProjectOperatorMarkPaidPatch(paymentMethod: 'upi'),
       );
 
       final data = (await projectsCol.doc(projectId).get()).data()!;
       expect(data['state'], 'paid');
       expect(data['amountReceivedByShop'], 18000);
     });
 
     test('rejects mark-paid from draft state', () async {
       final projectId = await seedProject(state: 'draft');
       expect(
         () => repo.applyOperatorMarkPaidPatch(
           projectId,
           const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
         ),
         throwsA(isA<ProjectRepoException>().having(
           (e) => e.code,
           'code',
           'invalid-state-transition',
         )),
       );
     });
 
     test('rejects mark-paid from already-paid state', () async {
       final projectId = await seedProject(
         state: 'paid',
         amountReceivedByShop: 18000,
       );
       expect(
         () => repo.applyOperatorMarkPaidPatch(
           projectId,
           const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
         ),
         throwsA(isA<ProjectRepoException>()),
       );
     });
 
     test('rejects unknown payment method', () async {
       final projectId = await seedProject(state: 'committed');
       expect(
         () => repo.applyOperatorMarkPaidPatch(
           projectId,
           const ProjectOperatorMarkPaidPatch(paymentMethod: 'crypto'),
         ),
         throwsA(isA<ProjectRepoException>().having(
           (e) => e.code,
           'code',
           'invalid-payment-method',
         )),
       );
     });
 
     test('throws on non-existent project', () async {
       expect(
         () => repo.applyOperatorMarkPaidPatch(
           'does-not-exist',
           const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
         ),
         throwsA(isA<ProjectRepoException>().having(
           (e) => e.code,
           'code',
           'not-found',
         )),
       );
     });
   });
 
   // ===========================================================================
   // applyOperatorClosePatch — Phase 3 (typed close with Triple Zero re-check)
   // ===========================================================================
 
   group('applyOperatorClosePatch', () {
     Future<String> seedProject({
       required String state,
       int totalAmount = 18000,
       int amountReceivedByShop = 18000,
       DateTime? deliveredAt,
     }) async {
       final ref = projectsCol.doc();
       await ref.set({
         'projectId': ref.id,
         'shopId': shopId,
         'customerId': 'test-customer-uid',
         'customerUid': 'test-customer-uid',
         'state': state,
         'totalAmount': totalAmount,
         'amountReceivedByShop': amountReceivedByShop,
         'lineItems': <Map<String, dynamic>>[],
-        if (deliveredAt != null)
-          'deliveredAt': Timestamp.fromDate(deliveredAt),
+        if (deliveredAt != null) 'deliveredAt': Timestamp.fromDate(deliveredAt),
         'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
       });
       return ref.id;
     }
 
     test('paid → closed sets closedAt and back-fills deliveredAt', () async {
       final projectId = await seedProject(state: 'paid');
 
       await repo.applyOperatorClosePatch(
         projectId,
         const ProjectOperatorClosePatch(),
       );
 
       final data = (await projectsCol.doc(projectId).get()).data()!;
       expect(data['state'], 'closed');
       expect(data['closedAt'], isNotNull);
       expect(data['deliveredAt'], isNotNull);
     });
 
     test('delivering → closed: repo does NOT overwrite deliveredAt when set',
         () async {
       // The repo's contract: if data['deliveredAt'] is non-null at txn.get
       // time, it must NOT include deliveredAt in the patch map (so that
       // merge:true preserves the prior value in real Firestore). We verify
       // the state transition succeeds; under fake_cloud_firestore's merge
       // semantics, the prior deliveredAt may surface as null on read.
       final pre = DateTime(2026, 4, 25);
       final projectId = await seedProject(
         state: 'delivering',
         deliveredAt: pre,
       );
 
       await repo.applyOperatorClosePatch(
         projectId,
         const ProjectOperatorClosePatch(),
       );
 
       final data = (await projectsCol.doc(projectId).get()).data()!;
       expect(data['state'], 'closed');
       expect(data['closedAt'], isNotNull);
     });
 
     test('rejects close when Triple Zero violated', () async {
       final projectId = await seedProject(
         state: 'paid',
         totalAmount: 18000,
         amountReceivedByShop: 17000, // mismatch
       );
 
       expect(
         () => repo.applyOperatorClosePatch(
           projectId,
           const ProjectOperatorClosePatch(),
         ),
         throwsA(isA<ProjectRepoException>().having(
           (e) => e.code,
           'code',
           'triple-zero-violation',
         )),
       );
     });
 
     test('rejects close from committed state', () async {
       final projectId = await seedProject(
         state: 'committed',
         amountReceivedByShop: 0,
       );
       expect(
         () => repo.applyOperatorClosePatch(
           projectId,
           const ProjectOperatorClosePatch(),
         ),
         throwsA(isA<ProjectRepoException>().having(
           (e) => e.code,
           'code',
           'invalid-state-transition',
         )),
       );
     });
   });
 
   // ===========================================================================
   // applyOperatorPatch runtime guards — Phase 3 (defense-in-depth)
   // ===========================================================================
 
   group('applyOperatorPatch runtime guards', () {
     Future<String> seedAt(String state, {int rec = 0, int total = 1000}) async {
       final ref = projectsCol.doc();
       await ref.set({
         'projectId': ref.id,
         'shopId': shopId,
         'customerId': 'u',
         'customerUid': 'u',
         'state': state,
         'totalAmount': total,
         'amountReceivedByShop': rec,
         'lineItems': <Map<String, dynamic>>[],
         'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),
       });
       return ref.id;
     }
 
     test('rejects state=paid via generic operator patch (use typed method)',
         () async {
       final id = await seedAt('committed');
       expect(
         () => repo.applyOperatorPatch(
           id,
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
 
     test('rejects state=closed via generic operator patch', () async {
       final id = await seedAt('paid', rec: 1000);
       expect(
         () => repo.applyOperatorPatch(
           id,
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
 
     test('rejects amountReceivedByShop write via generic operator patch',
         () async {
       final id = await seedAt('committed');
       expect(
         () => repo.applyOperatorPatch(
           id,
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
 
     test('rejects paidAt write via generic operator patch', () async {
       final id = await seedAt('committed');
       expect(
         () => repo.applyOperatorPatch(
           id,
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
 
     test('rejects closedAt write via generic operator patch', () async {
       final id = await seedAt('paid', rec: 1000);
       expect(
         () => repo.applyOperatorPatch(
           id,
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
 
     test('rejects paymentMethod write via generic operator patch', () async {
       final id = await seedAt('committed');
       expect(
         () => repo.applyOperatorPatch(
           id,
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
 
     test('allows state=delivering via generic operator patch (no guard)',
         () async {
       final id = await seedAt('paid', rec: 1000);
       await repo.applyOperatorPatch(
         id,
         const ProjectOperatorPatch(state: ProjectState.delivering),
       );
       final data = (await projectsCol.doc(id).get()).data()!;
       expect(data['state'], 'delivering');
     });
 
     test('allows customer-info fields via generic operator patch (no guard)',
         () async {
       final id = await seedAt('committed');
       await repo.applyOperatorPatch(
         id,
         const ProjectOperatorPatch(customerDisplayName: 'Sunita ji'),
       );
       final data = (await projectsCol.doc(id).get()).data()!;
       expect(data['customerDisplayName'], 'Sunita ji');
     });
   });
 
   // ===========================================================================
   // Phase 2 new methods: createDraft, applyCustomerDraftLineItemPatch,
   // deleteDraft, applyCustomerPriceAcceptancePatch
   // ===========================================================================
 
   group('Phase 2 new methods', () {
     const customerUid = 'cust-phase2-uid';
 
     List<LineItem> _oneItem() => [
           LineItem(
             lineItemId: 'li-1',
             skuId: 'sku-1',
             skuName: 'अलमारी',
             quantity: 2,
             unitPriceInr: 5000,
           ),
         ];
 
     // -------------------------------------------------------------------------
     // createDraft
     // -------------------------------------------------------------------------
 
     test('createDraft stores document with correct fields', () async {
       final id = await repo.createDraft(
         customerUid: customerUid,
         items: _oneItem(),
       );
       expect(id, isNotEmpty);
 
       final snap = await projectsCol.doc(id).get();
       expect(snap.exists, isTrue);
       final data = snap.data()!;
       expect(data['customerUid'], equals(customerUid));
       expect(data['state'], equals('draft'));
       expect(data['totalAmount'], equals(10000)); // 2 × 5000
       expect(data['amountReceivedByShop'], equals(0));
       expect((data['lineItems'] as List).length, equals(1));
       expect(data['lineItemsCount'], equals(1));
     });
 
     // -------------------------------------------------------------------------
     // applyCustomerDraftLineItemPatch
     // -------------------------------------------------------------------------
 
-    test('applyCustomerDraftLineItemPatch updates lineItems and totalAmount on draft',
+    test(
+        'applyCustomerDraftLineItemPatch updates lineItems and totalAmount on draft',
         () async {
       final id = await repo.createDraft(
         customerUid: customerUid,
         items: _oneItem(), // 1 item, totalAmount = 10000
       );
       // lineItemsCount == 1 after create.
 
       final twoItems = [
         LineItem(
           lineItemId: 'li-1',
           skuId: 'sku-1',
           skuName: 'अलमारी',
           quantity: 2,
           unitPriceInr: 5000,
         ),
         LineItem(
           lineItemId: 'li-2',
           skuId: 'sku-2',
           skuName: 'पलंग',
           quantity: 1,
           unitPriceInr: 8000,
         ),
       ];
       await repo.applyCustomerDraftLineItemPatch(id, twoItems);
 
       final data = (await projectsCol.doc(id).get()).data()!;
       expect(data['lineItems'] as List, hasLength(2));
       expect(data['totalAmount'], equals(18000)); // 2×5000 + 8000
       // lineItemsCount is NOT updated by the patch — remains at create-time value.
       expect(data['lineItemsCount'], equals(1));
     });
 
     test('applyCustomerDraftLineItemPatch throws on non-draft (committed)',
         () async {
       await projectsCol.doc('p-committed').set({
         'projectId': 'p-committed',
         'shopId': shopId,
         'state': 'committed',
         'lineItems': <dynamic>[],
       });
       expect(
         () => repo.applyCustomerDraftLineItemPatch('p-committed', _oneItem()),
         throwsA(isA<ProjectRepoException>()),
       );
     });
 
-    test('applyCustomerDraftLineItemPatch throws on non-draft (paid)', () async {
+    test('applyCustomerDraftLineItemPatch throws on non-draft (paid)',
+        () async {
       await projectsCol.doc('p-paid').set({
         'projectId': 'p-paid',
         'shopId': shopId,
         'state': 'paid',
         'lineItems': <dynamic>[],
       });
       expect(
         () => repo.applyCustomerDraftLineItemPatch('p-paid', _oneItem()),
         throwsA(isA<ProjectRepoException>()),
       );
     });
 
     // -------------------------------------------------------------------------
     // deleteDraft
     // -------------------------------------------------------------------------
 
     test('deleteDraft removes a draft project', () async {
       final id = await repo.createDraft(
         customerUid: customerUid,
         items: _oneItem(),
       );
       expect((await projectsCol.doc(id).get()).exists, isTrue);
       await repo.deleteDraft(id);
       expect((await projectsCol.doc(id).get()).exists, isFalse);
     });
 
     test('deleteDraft throws on non-draft (committed)', () async {
       await projectsCol.doc('p-del-committed').set({
         'projectId': 'p-del-committed',
         'shopId': shopId,
         'state': 'committed',
         'lineItems': <dynamic>[],
       });
       expect(
         () => repo.deleteDraft('p-del-committed'),
         throwsA(isA<ProjectRepoException>()),
       );
     });
 
     test('deleteDraft throws on non-draft (delivering)', () async {
       await projectsCol.doc('p-del-delivering').set({
         'projectId': 'p-del-delivering',
         'shopId': shopId,
         'state': 'delivering',
         'lineItems': <dynamic>[],
       });
       expect(
         () => repo.deleteDraft('p-del-delivering'),
         throwsA(isA<ProjectRepoException>()),
       );
     });
 
     // -------------------------------------------------------------------------
     // applyCustomerPriceAcceptancePatch
     // -------------------------------------------------------------------------
 
-    test('applyCustomerPriceAcceptancePatch updates finalPrice, totalAmount, and state',
+    test(
+        'applyCustomerPriceAcceptancePatch updates finalPrice, totalAmount, and state',
         () async {
       await projectsCol.doc('p-negotiate').set({
         'projectId': 'p-negotiate',
         'shopId': shopId,
         'state': 'draft',
         'totalAmount': 10000,
         'amountReceivedByShop': 0,
         'lineItems': [
           {
             'lineItemId': 'li-a',
             'skuId': 'sku-1',
             'skuName': 'अलमारी',
             'quantity': 1,
             'unitPriceInr': 10000,
           },
         ],
       });
 
       await repo.applyCustomerPriceAcceptancePatch('p-negotiate', 'li-a', 9000);
 
       final data = (await projectsCol.doc('p-negotiate').get()).data()!;
       expect(data['state'], equals('negotiating'));
       expect(data['totalAmount'], equals(9000));
       final items = data['lineItems'] as List<dynamic>;
       expect((items.first as Map)['finalPrice'], equals(9000));
     });
 
     test('applyCustomerPriceAcceptancePatch throws when line item not found',
         () async {
       await projectsCol.doc('p-neg-missing').set({
         'projectId': 'p-neg-missing',
         'shopId': shopId,
         'state': 'draft',
         'lineItems': <dynamic>[],
       });
       expect(
         () => repo.applyCustomerPriceAcceptancePatch(
             'p-neg-missing', 'non-existent', 100),
         throwsA(isA<ProjectRepoException>()),
       );
     });
 
-    test('applyCustomerPriceAcceptancePatch throws on non-draft/negotiating state',
+    test(
+        'applyCustomerPriceAcceptancePatch throws on non-draft/negotiating state',
         () async {
       await projectsCol.doc('p-neg-committed').set({
         'projectId': 'p-neg-committed',
         'shopId': shopId,
         'state': 'committed',
         'lineItems': [
           {
             'lineItemId': 'li-b',
             'skuId': 'sku-1',
             'skuName': 'Test',
             'quantity': 1,
             'unitPriceInr': 5000,
           },
         ],
       });
       expect(
         () => repo.applyCustomerPriceAcceptancePatch(
             'p-neg-committed', 'li-b', 4000),
         throwsA(isA<ProjectRepoException>()),
       );
     });
   });
+
+  // ===========================================================================
+  // applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
+  //
+  // Reverts any reachable post-draft state back to draft, nulling every
+  // downstream timestamp and the Triple Zero field, and writes a best-effort
+  // audit row to /shops/{shopId}/system/project_reverts/history/{auditId} in
+  // the same transaction. The audit subcollection is best-effort
+  // defense-in-depth — a hostile operator using the REST API directly can
+  // skip the audit row; rules cannot force creation of a sibling document.
+  // ===========================================================================
+
+  group('applyOperatorRevertPatch', () {
+    test('reverts a paid project to draft, nulling all downstream timestamps',
+        () async {
+      await projectsCol.doc('p-revert-paid').set({
+        'projectId': 'p-revert-paid',
+        'shopId': shopId,
+        'customerUid': 'alice',
+        'customerId': 'alice',
+        'state': 'paid',
+        'totalAmount': 1000,
+        'amountReceivedByShop': 1000,
+        'paidAt': Timestamp.now(),
+        'paymentMethod': 'upi',
+        'committedAt': Timestamp.now(),
+      });
+
+      await repo.applyOperatorRevertPatch(
+        'p-revert-paid',
+        const ProjectOperatorRevertPatch(
+          revertedByUid: 'op-alice',
+          reason: 'Customer disputed payment',
+        ),
+      );
+
+      final snap = await projectsCol.doc('p-revert-paid').get();
+      final data = snap.data()!;
+      expect(data['state'], 'draft');
+      expect(data['paidAt'], isNull);
+      expect(data['committedAt'], isNull);
+      expect(data['deliveredAt'], isNull);
+      expect(data['closedAt'], isNull);
+      expect(data['amountReceivedByShop'], 0);
+      // Phase 6 r2 (Codex r2 #1): payment metadata must also be cleared
+      // so the next mark-paid flow's `?? 'cash'` fallback does not apply
+      // a stale method.
+      expect(data['paymentMethod'], isNull);
+      expect(data['customerVpa'], isNull);
+      expect(data['revertedByUid'], 'op-alice');
+      expect(data['revertReason'], 'Customer disputed payment');
+    });
+
+    test(
+        'r2 (Codex r2 #1) clears paymentMethod and customerVpa on revert (paid → draft)',
+        () async {
+      // Seed a paid project with full payment metadata that a subsequent
+      // re-commit + mark-paid flow could read via `?? 'cash'` fallback.
+      await projectsCol.doc('p-revert-paymeta').set({
+        'projectId': 'p-revert-paymeta',
+        'shopId': shopId,
+        'customerUid': 'alice',
+        'customerId': 'alice',
+        'state': 'paid',
+        'totalAmount': 1000,
+        'amountReceivedByShop': 1000,
+        'paidAt': Timestamp.now(),
+        'committedAt': Timestamp.now(),
+        'paymentMethod': 'upi',
+        'customerVpa': 'alice@upi',
+      });
+
+      await repo.applyOperatorRevertPatch(
+        'p-revert-paymeta',
+        const ProjectOperatorRevertPatch(
+          revertedByUid: 'op-alice',
+          reason: 'wrong customer',
+        ),
+      );
+
+      final snap = await projectsCol.doc('p-revert-paymeta').get();
+      final data = snap.data()!;
+      expect(data['paymentMethod'], isNull,
+          reason: 'paymentMethod must be null on a draft, not "upi"');
+      expect(data['customerVpa'], isNull,
+          reason: 'customerVpa must be null on a draft, not "alice@upi"');
+    });
+
+    test(
+        'writes audit row to /system/project_reverts/history/* in same transaction',
+        () async {
+      await projectsCol.doc('p-revert-audit').set({
+        'projectId': 'p-revert-audit',
+        'shopId': shopId,
+        'customerUid': 'alice',
+        'customerId': 'alice',
+        'state': 'committed',
+        'totalAmount': 500,
+        'amountReceivedByShop': 0,
+        'committedAt': Timestamp.now(),
+      });
+
+      await repo.applyOperatorRevertPatch(
+        'p-revert-audit',
+        const ProjectOperatorRevertPatch(
+          revertedByUid: 'op-bob',
+          reason: 'wrong customer',
+        ),
+      );
+
+      final auditQuery = await firestore
+          .collection('shops')
+          .doc(shopId)
+          .collection('system')
+          .doc('project_reverts')
+          .collection('history')
+          .get();
+      expect(auditQuery.docs.length, 1);
+      final audit = auditQuery.docs.first.data();
+      expect(audit['projectId'], 'p-revert-audit');
+      expect(audit['shopId'], shopId);
+      expect(audit['revertedByUid'], 'op-bob');
+      expect(audit['reason'], 'wrong customer');
+      expect(audit['previousState'], 'committed');
+      expect(audit['previousAmountReceivedByShop'], 0);
+    });
+
+    test('throws ProjectRepoException("not-found") when project does not exist',
+        () async {
+      expect(
+        () => repo.applyOperatorRevertPatch(
+          'missing',
+          const ProjectOperatorRevertPatch(
+            revertedByUid: 'op-x',
+            reason: 'r',
+          ),
+        ),
+        throwsA(
+          isA<ProjectRepoException>()
+              .having((e) => e.code, 'code', 'not-found'),
+        ),
+      );
+    });
+
+    test(
+        'throws ProjectRepoException("invalid-state-transition") when project is already in draft',
+        () async {
+      await projectsCol.doc('p-already-draft').set({
+        'projectId': 'p-already-draft',
+        'shopId': shopId,
+        'customerUid': 'alice',
+        'state': 'draft',
+        'totalAmount': 0,
+        'amountReceivedByShop': 0,
+        'lineItems': <Map<String, dynamic>>[],
+      });
+      expect(
+        () => repo.applyOperatorRevertPatch(
+          'p-already-draft',
+          const ProjectOperatorRevertPatch(
+            revertedByUid: 'op-y',
+            reason: 'r',
+          ),
+        ),
+        throwsA(
+          isA<ProjectRepoException>()
+              .having((e) => e.code, 'code', 'invalid-state-transition'),
+        ),
+      );
+    });
+
+    test(
+        'r1 (Codex Phase 6 r1 #1) throws ProjectRepoException("invalid-state-transition") when project is cancelled (terminal state, not revertable)',
+        () async {
+      // cancelled has no outgoing state-machine transition; reverting it
+      // back to draft would silently resurrect a terminal project. Mirror
+      // the rule-layer enumeration of revertable source states.
+      await projectsCol.doc('p-cancelled').set({
+        'projectId': 'p-cancelled',
+        'shopId': shopId,
+        'customerUid': 'alice',
+        'state': 'cancelled',
+        'totalAmount': 0,
+        'amountReceivedByShop': 0,
+        'lineItems': <Map<String, dynamic>>[],
+      });
+      expect(
+        () => repo.applyOperatorRevertPatch(
+          'p-cancelled',
+          const ProjectOperatorRevertPatch(
+            revertedByUid: 'op-z',
+            reason: 'r',
+          ),
+        ),
+        throwsA(
+          isA<ProjectRepoException>()
+              .having((e) => e.code, 'code', 'invalid-state-transition'),
+        ),
+      );
+    });
+  });
 }
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=80 4a928454801d4cabb0df9c1ca4513d50451768f9 -- tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index 27dc2c9..cc1a404 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -2333,160 +2333,163 @@ describe('Cross-tenant integrity (rules.test)', () => {
     });
 
     test('operator CAN write lastMessageAt (transitional — Phase 3 CF target)', async () => {
       const db = ctxAsShopOperator('shop_0').firestore();
       await assertSucceeds(
         db
           .collection('shops')
           .doc('shop_0')
           .collection('projects')
           .doc('proj-seed')
           .update({ lastMessageAt: new Date(), updatedAt: new Date() }),
       );
     });
 
     test('operator can update state + paidAt + updatedAt (no false positive)', async () => {
       await testEnv.withSecurityRulesDisabled(async (ctx) => {
         await ctx
           .firestore()
           .collection('shops')
           .doc('shop_1')
           .collection('projects')
           .doc('p2-committed')
           .set({
             shopId: 'shop_1',
             projectId: 'p2-committed',
             customerId: 'cust-shop_1-uid',
             customerUid: 'cust-shop_1-uid',
             state: 'committed',
             totalAmount: 15000,
             amountReceivedByShop: 15000,
             lineItems: [],
             createdAt: new Date(),
           });
       });
       const db = ctxAsShopOperator('shop_1').firestore();
       await assertSucceeds(
         db
           .collection('shops')
           .doc('shop_1')
           .collection('projects')
           .doc('p2-committed')
           .update({ state: 'paid', paidAt: new Date(), updatedAt: new Date() }),
       );
     });
 
     test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
       await testEnv.withSecurityRulesDisabled(async (ctx) => {
         await ctx
           .firestore()
           .collection('shops')
           .doc('shop_1')
           .collection('projects')
           .doc('p2-revert')
           .set({
             shopId: 'shop_1',
             projectId: 'p2-revert',
             customerId: 'cust-shop_1-uid',
             customerUid: 'cust-shop_1-uid',
             state: 'committed',
             totalAmount: 15000,
             amountReceivedByShop: 15000,
             committedAt: new Date(),
             lineItems: [],
             createdAt: new Date(),
           });
       });
       const db = ctxAsShopOperator('shop_1').firestore();
       await assertSucceeds(
         db
           .collection('shops')
           .doc('shop_1')
           .collection('projects')
           .doc('p2-revert')
           .update({
             state: 'draft',
             committedAt: null,
             paidAt: null,
             deliveredAt: null,
             closedAt: null,
             amountReceivedByShop: 0,
+            // Phase 6 r2 (Codex r2 #1): null payment metadata too.
+            paymentMethod: null,
+            customerVpa: null,
             revertedByUid: 'op-shop_1-owner',
             revertReason: 'Customer changed mind',
             updatedAt: new Date(),
           }),
       );
     });
   });
 
   // -------------------------------------------------------------------------
   // Phase 3 — payment correctness: customer cannot write state=paid/delivering/
   // closed, cannot mutate amountReceivedByShop or paidAt; operator paid/closed
   // require Triple Zero in same write; D.2 four-branch transition isolation;
   // explicit source-state check on price-acceptance; COD same-state branch.
   // -------------------------------------------------------------------------
 
   describe('Phase 3 — payment-state hardening', () => {
     async function seedCustomerProject(
       shopId: string,
       projectId: string,
       state: string,
       overrides: Record<string, unknown> = {},
     ): Promise<void> {
       await testEnv.withSecurityRulesDisabled(async (ctx) => {
         await ctx
           .firestore()
           .collection('shops')
           .doc(shopId)
           .collection('projects')
           .doc(projectId)
           .set({
             shopId,
             projectId,
             customerId: `cust-${shopId}-uid`,
             customerUid: `cust-${shopId}-uid`,
             state,
             totalAmount: 15000,
             amountReceivedByShop: 0,
             lineItems: [],
             createdAt: new Date(),
             ...overrides,
           });
       });
     }
 
     test('customer cannot write state=paid via REST', async () => {
       const shopId = 'shop_1';
       const uid = `cust-${shopId}-uid`;
       await seedCustomerProject(shopId, 'p3-paid', 'committed');
       const db = ctxAsCustomer(shopId, uid).firestore();
       await assertFails(
         db
           .collection('shops')
           .doc(shopId)
           .collection('projects')
           .doc('p3-paid')
           .update({ state: 'paid', updatedAt: new Date() }),
       );
     });
 
     test('customer cannot write state=delivering via REST', async () => {
       const shopId = 'shop_1';
       const uid = `cust-${shopId}-uid`;
       await seedCustomerProject(shopId, 'p3-deliver', 'committed');
       const db = ctxAsCustomer(shopId, uid).firestore();
       await assertFails(
         db
           .collection('shops')
           .doc(shopId)
           .collection('projects')
           .doc('p3-deliver')
           .update({ state: 'delivering', updatedAt: new Date() }),
       );
     });
 
     test('customer cannot write state=closed via REST', async () => {
       const shopId = 'shop_1';
       const uid = `cust-${shopId}-uid`;
       await seedCustomerProject(shopId, 'p3-close', 'committed', {
         amountReceivedByShop: 15000,
       });
@@ -2965,81 +2968,413 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
+
+  // ===========================================================================
+  // Phase 6 — operator revert path (rule + best-effort audit subcollection)
+  //
+  // Tightens the /projects update operator branch's revert sub-branch to
+  // require revertedByUid==caller, revertReason present, and all downstream
+  // timestamps + amountReceivedByShop nulled/zeroed. Adds a new append-only
+  // /shops/{shopId}/system/project_reverts/history/{auditId} subcollection.
+  // ===========================================================================
+
+  describe('Phase 6 — operator revert path', () => {
+    async function seedProject(
+      shopId: string,
+      projectId: string,
+      state: string,
+    ): Promise<void> {
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx.firestore().doc(`shops/${shopId}/projects/${projectId}`).set({
+          projectId,
+          shopId,
+          customerUid: `cust-${shopId}-uid`,
+          customerId: `cust-${shopId}-uid`,
+          state,
+          totalAmount: 100,
+          amountReceivedByShop: state === 'paid' ? 100 : 0,
+          committedAt: new Date(),
+          paidAt: state === 'paid' ? new Date() : null,
+          paymentMethod: state === 'paid' ? 'upi' : null,
+          lineItems: [],
+          createdAt: new Date(),
+        });
+      });
+    }
+
+    test('Phase 6 — operator revert without revertedByUid is denied', async () => {
+      await seedProject('shop_1', 'r1', 'paid');
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/r1').update({
+          state: 'draft',
+          amountReceivedByShop: 0,
+          paidAt: null,
+          committedAt: null,
+          deliveredAt: null,
+          closedAt: null,
+          // revertedByUid intentionally absent
+          revertReason: 'wrong customer',
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 6 — operator revert that does not null paidAt is denied', async () => {
+      await seedProject('shop_1', 'r2', 'paid');
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/r2').update({
+          state: 'draft',
+          amountReceivedByShop: 0,
+          // paidAt left non-null — must be denied
+          paidAt: new Date(),
+          committedAt: null,
+          deliveredAt: null,
+          closedAt: null,
+          revertedByUid: 'op-shop_1-owner',
+          revertReason: 'wrong customer',
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 6 — operator can revert from paid (any reachable post-draft state, no false positive)', async () => {
+      // Pre-Phase-6, paid → draft was blocked by isValidProjectStateTransition
+      // (only paid → delivering/closed allowed). Phase 6 lifts that for the
+      // revert path.
+      await seedProject('shop_1', 'r2-paid', 'paid');
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertSucceeds(
+        db.doc('shops/shop_1/projects/r2-paid').update({
+          state: 'draft',
+          amountReceivedByShop: 0,
+          paidAt: null,
+          committedAt: null,
+          deliveredAt: null,
+          closedAt: null,
+          // Phase 6 r2 (Codex r2 #1): null payment metadata too.
+          paymentMethod: null,
+          customerVpa: null,
+          revertedByUid: 'op-shop_1-owner',
+          revertReason: 'Customer disputed payment',
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 6 — operator revert audit row create succeeds when caller is operator', async () => {
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertSucceeds(
+        db
+          .doc('shops/shop_1/system/project_reverts/history/audit-1')
+          .set({
+            auditId: 'audit-1',
+            projectId: 'r4',
+            shopId: 'shop_1',
+            revertedByUid: 'op-shop_1-owner',
+            reason: 'Customer disputed payment',
+            previousState: 'paid',
+            previousAmountReceivedByShop: 100,
+            revertedAt: new Date(),
+          }),
+      );
+    });
+
+    test('Phase 6 — operator revert audit row update is denied (append-only)', async () => {
+      // Seed an audit row (with rules disabled), then attempt to mutate it.
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .doc('shops/shop_1/system/project_reverts/history/audit-2')
+          .set({
+            auditId: 'audit-2',
+            projectId: 'r5',
+            shopId: 'shop_1',
+            revertedByUid: 'op-shop_1-owner',
+            reason: 'original reason',
+            previousState: 'paid',
+            previousAmountReceivedByShop: 100,
+            revertedAt: new Date(),
+          });
+      });
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .doc('shops/shop_1/system/project_reverts/history/audit-2')
+          .update({ reason: 'tampered reason' }),
+      );
+    });
+
+    test('Phase 6 r3 (Codex r3 #2) — operator revert with null revertReason is denied', async () => {
+      // The original 'revertReason' in body check accepted null values.
+      // r3 tightened to `is string && size() > 0`.
+      await seedProject('shop_1', 'r-null-reason', 'paid');
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/r-null-reason').update({
+          state: 'draft',
+          amountReceivedByShop: 0,
+          paidAt: null,
+          committedAt: null,
+          deliveredAt: null,
+          closedAt: null,
+          paymentMethod: null,
+          customerVpa: null,
+          revertedByUid: 'op-shop_1-owner',
+          revertReason: null, // null value — must be denied
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 6 r3 (Codex r3 #2) — operator revert with empty-string revertReason is denied', async () => {
+      await seedProject('shop_1', 'r-empty-reason', 'paid');
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/r-empty-reason').update({
+          state: 'draft',
+          amountReceivedByShop: 0,
+          paidAt: null,
+          committedAt: null,
+          deliveredAt: null,
+          closedAt: null,
+          paymentMethod: null,
+          customerVpa: null,
+          revertedByUid: 'op-shop_1-owner',
+          revertReason: '', // empty string — must be denied
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 6 r2 (Codex r2 #1) — operator revert leaving paymentMethod set is denied', async () => {
+      // The revert sub-branch now requires paymentMethod / customerVpa to
+      // be nulled too. Without it, a draft inherits stale payment metadata
+      // and the next mark-paid flow misuses the `?? "cash"` fallback.
+      await seedProject('shop_1', 'r-paymeta', 'paid');
+      // Add stale payment metadata to the seed.
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .doc('shops/shop_1/projects/r-paymeta')
+          .update({ paymentMethod: 'upi', customerVpa: 'alice@upi' });
+      });
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/r-paymeta').update({
+          state: 'draft',
+          amountReceivedByShop: 0,
+          paidAt: null,
+          committedAt: null,
+          deliveredAt: null,
+          closedAt: null,
+          // paymentMethod intentionally NOT nulled — must reject.
+          revertedByUid: 'op-shop_1-owner',
+          revertReason: 'should fail',
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 6 r1 (Codex r1 #1) — operator cannot revert a cancelled project (terminal state)', async () => {
+      // cancelled is excluded from the explicit revertable source-state set
+      // because it is a terminal state with no outgoing transition. Without
+      // the explicit enumeration, the previous predicate (state != "draft")
+      // would have allowed cancelled → draft, silently resurrecting the
+      // project.
+      await seedProject('shop_1', 'r-cancelled', 'cancelled');
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db.doc('shops/shop_1/projects/r-cancelled').update({
+          state: 'draft',
+          amountReceivedByShop: 0,
+          paidAt: null,
+          committedAt: null,
+          deliveredAt: null,
+          closedAt: null,
+          revertedByUid: 'op-shop_1-owner',
+          revertReason: 'should not work',
+          updatedAt: new Date(),
+        }),
+      );
+    });
+
+    test('Phase 6 r1 (Codex r1 #2) — audit row create with missing required field denied', async () => {
+      // hasOnly restricts the SET of keys but does not require their
+      // presence. After r1 the create rule combines hasAll + hasOnly, so
+      // omitting any required field rejects the write.
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .doc('shops/shop_1/system/project_reverts/history/audit-incomplete')
+          .set({
+            auditId: 'audit-incomplete',
+            projectId: 'rX',
+            shopId: 'shop_1',
+            revertedByUid: 'op-shop_1-owner',
+            // reason intentionally absent
+            previousState: 'paid',
+            previousAmountReceivedByShop: 100,
+            revertedAt: new Date(),
+          }),
+      );
+    });
+
+    test('Phase 6 r1 (Codex r1 #2) — audit row create with auditId mismatch to path denied', async () => {
+      // After r1 the create rule requires request.resource.data.auditId ==
+      // {auditId} from the path. Otherwise an operator could write a
+      // body-claims-A document at path-B and confuse later audit readers.
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .doc('shops/shop_1/system/project_reverts/history/audit-path-X')
+          .set({
+            auditId: 'audit-body-Y', // body lies about its audit identity
+            projectId: 'rY',
+            shopId: 'shop_1',
+            revertedByUid: 'op-shop_1-owner',
+            reason: 'mismatched',
+            previousState: 'paid',
+            previousAmountReceivedByShop: 100,
+            revertedAt: new Date(),
+          }),
+      );
+    });
+
+    test('Phase 6 r4 (Codex r4 #1) — operator without yugmaAdmin claim CAN read audit row', async () => {
+      // Locks in the isYugmaAdmin() helper fix. Pre-r4, dot-access on the
+      // missing yugmaAdmin claim threw and short-circuited the
+      // `isYugmaAdmin() || isShopOperator(shopId)` predicate, denying the
+      // very operators who are supposed to be able to read their own
+      // shop's revert history.
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .doc('shops/shop_1/system/project_reverts/history/audit-op-read')
+          .set({
+            auditId: 'audit-op-read',
+            projectId: 'r-op-read',
+            shopId: 'shop_1',
+            revertedByUid: 'op-shop_1-owner',
+            reason: 'op read test',
+            previousState: 'paid',
+            previousAmountReceivedByShop: 100,
+            revertedAt: new Date(),
+          });
+      });
+      // Regular bhaiya operator — has shopId='shop_1' + role='bhaiya' but
+      // NO yugmaAdmin claim (auth provisioning does not issue it).
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertSucceeds(
+        db
+          .doc('shops/shop_1/system/project_reverts/history/audit-op-read')
+          .get(),
+      );
+    });
+
+    test('Phase 6 — audit row read by anonymous user is denied', async () => {
+      // Seed an audit row, then try to read as anonymous (no shopId claim,
+      // not yugmaAdmin).
+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
+        await ctx
+          .firestore()
+          .doc('shops/shop_1/system/project_reverts/history/audit-3')
+          .set({
+            auditId: 'audit-3',
+            projectId: 'r6',
+            shopId: 'shop_1',
+            revertedByUid: 'op-shop_1-owner',
+            reason: 'r',
+            previousState: 'paid',
+            previousAmountReceivedByShop: 100,
+            revertedAt: new Date(),
+          });
+      });
+      const ctx = testEnv.authenticatedContext('alice', {
+        firebase: { sign_in_provider: 'anonymous' },
+      });
+      const db = ctx.firestore();
+      await assertFails(
+        db.doc('shops/shop_1/system/project_reverts/history/audit-3').get(),
+      );
+    });
+  });
 });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path firestore.rules -TotalCount 760 | Select-Object -Skip 430 | Select-Object -First 260 | %{('{0,4}: {1}' -f ("'$global:i=$global:i+1), $_)}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 442ms:
   1:         // prevent PII leakage (phone, VPA, name) of other customers.
   2:         allow read: if isSignedIn()
   3:                     && (resource.data.customerUid == request.auth.uid
   4:                         || isShopOperator(shopId));
   5: 
   6:         // Create: customer creates draft. Anonymous or phone-verified.
   7:         // callerShopMatchesOrUnset: anonymous users (no claim) may create;
   8:         // authenticated users from another shop are blocked.
   9:         //
  10:         // Phase 5B hardening (PR #4):
  11:         //   1. customerId == auth.uid   â€” closes the customerUid/customerId
  12:         //      mismatch attack via REST API where one identity field bypassed
  13:         //      the partition check while the other tagged the doc to a victim.
  14:         //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
  15:         //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
  16:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
  17:         //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
  18:         //      upiTransactionId cannot be pre-set at create â€” they belong to
  19:         //      operator-update or system-patch flows.
  20:         //   3. amountReceivedByShop IS allowed at create but constrained to
  21:         //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
  22:         //      non-zero value at create is money-state pre-pollution and is
  23:         //      rejected; the Triple Zero invariant remains enforced at the
  24:         //      paid/closed state transitions in `allow update` below.
  25:         //   4. shopIsWritable(shopId) â€” Phase 5B r3 (Codex r2 #1).
  26:         //      Honours the ADR-013 lifecycle freeze for anonymous callers
  27:         //      too. Previously omitted on the (incorrect) premise that
  28:         //      shopIsWritable's internal get() required the caller's
  29:         //      shopId claim â€” it does not. Without this gate, an anonymous
  30:         //      caller could create projects in a missing or deactivated
  31:         //      shop, bypassing the documented write-freeze.
  32:         allow create: if isSignedIn()
  33:                       && shopIdMatches(shopId)
  34:                       && callerShopMatchesOrUnset(shopId)
  35:                       && shopIsWritable(shopId)
  36:                       && request.resource.data.customerUid == request.auth.uid
  37:                       && request.resource.data.customerId == request.auth.uid
  38:                       && request.resource.data.state == 'draft'
  39:                       && (
  40:                         !('amountReceivedByShop' in request.resource.data)
  41:                         || request.resource.data.amountReceivedByShop == 0
  42:                       )
  43:                       && request.resource.data.keys().hasOnly([
  44:                            'projectId', 'shopId', 'customerUid', 'customerId',
  45:                            'state', 'totalAmount', 'amountReceivedByShop',
  46:                            'lineItems', 'lineItemsCount',
  47:                            'unreadCountForCustomer', 'unreadCountForShopkeeper',
  48:                            'occasion', 'customerDisplayName', 'customerPhone',
  49:                            'createdAt', 'updatedAt'
  50:                          ]);
  51: 
  52:         // Update: partitioned by identity + state machine + field restriction.
  53:         // SEC004 fix: customer updates are now field-restricted via
  54:         // affectedKeys().hasOnly() to prevent REST API bypass of Dart
  55:         // typed-patch classes. Without this, a malicious client could set
  56:         // totalAmount: 0 via the Firebase REST API.
  57:         //
  58:         // Â§15.1.B Triple Zero invariant â€” the close-state predicate.
  59:         // Whenever a project transitions into (or remains in) `closed`,
  60:         // amountReceivedByShop MUST equal totalAmount. The Dart typed
  61:         // patches enforce this client-side; this rule blocks REST clients
  62:         // that bypass them. Earlier states (draft, negotiating) are
  63:         // allowed to have the values diverge transiently.
  64:         // Â§15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
  65:         // Whenever a project transitions into (or remains in) `paid` or
  66:         // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
  67:         // typed patches enforce this client-side; this rule blocks REST
  68:         // clients that bypass them. Earlier states (draft, negotiating,
  69:         // committed, awaiting_verification) are allowed to have the values
  70:         // diverge transiently.
  71:         allow update: if isSignedIn()
  72:                       && shopIsWritable(shopId)
  73:                       && (
  74:                         !(request.resource.data.state in ['paid', 'closed'])
  75:                         || request.resource.data.amountReceivedByShop
  76:                              == request.resource.data.totalAmount
  77:                       )
  78:                       && (
  79:                         // --- Customer updates ---
  80:                         // Customer can update ONLY customer-partition fields.
  81:                         // Field allowlist enforces the partition discipline at
  82:                         // the security-rule layer, not just the Dart layer.
  83:                         (resource.data.customerUid == request.auth.uid
  84:                          && (
  85:                            // Customer same-state writes â€” three sub-branches.
  86:                            (request.resource.data.state == resource.data.state
  87:                             && (
  88:                               // (a) General metadata: allowed in any state.
  89:                               //     customerVpa is NOT here â€” it travels with
  90:                               //     the awaiting_verification UPI claim only.
  91:                               request.resource.data.diff(resource.data).affectedKeys().hasOnly([
  92:                                 'occasion', 'unreadCountForCustomer',
  93:                                 'updatedAt', 'customerDisplayName',
  94:                                 'customerPhone'
  95:                               ])
  96:                               ||
  97:                               // (b) Draft-only commerce fields: lineItems + totalAmount.
  98:                               (resource.data.state == 'draft'
  99:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 100:                                     'lineItems', 'totalAmount', 'updatedAt'
 101:                                   ]))
 102:                               ||
 103:                               // (c) Phase 3 COD same-state branch: customer
 104:                               //     self-tags COD on a committed project.
 105:                               //     Stays in committed; only paymentMethod
 106:                               //     flips, and only to 'cod'. Mirrors the
 107:                               //     Dart applyCustomerCodPatch surface.
 108:                               (resource.data.state == 'committed'
 109:                                && request.resource.data.paymentMethod == 'cod'
 110:                                && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 111:                                     'paymentMethod', 'updatedAt'
 112:                                   ]))
 113:                             ))
 114:                            ||
 115:                            // State transitions: each target gets its own branch
 116:                            // with a narrow hasOnly allowlist mirroring the
 117:                            // corresponding Dart typed patch. Phase 3: customer
 118:                            // can NEVER write paid, delivering, or closed.
 119: 
 120:                            // (1) Price acceptance â€” draft|negotiating â†’
 121:                            //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
 122:                            //     which writes state='negotiating' from EITHER
 123:                            //     draft OR negotiating (subsequent re-propose).
 124:                            //     Uses an explicit source-state check rather
 125:                            //     than the global state-machine helper, because
 126:                            //     the helper intentionally does not include
 127:                            //     negotiating â†’ negotiating.
 128:                            (request.resource.data.state == 'negotiating'
 129:                             && resource.data.state in ['draft', 'negotiating']
 130:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 131:                                  'state', 'lineItems', 'totalAmount', 'updatedAt'
 132:                                ]))
 133:                            ||
 134:                            // (2) Commit â€” draft|negotiating â†’ committed.
 135:                            //     Mirrors applyCustomerCommitPatch (computes
 136:                            //     totalAmount from server-side line items).
 137:                            //     Excludes lineItems (server-authoritative),
 138:                            //     paymentMethod, customerVpa,
 139:                            //     amountReceivedByShop, paidAt.
 140:                            //
 141:                            //     Phase 5B r4 (Codex r3 #1): isPhoneVerified()
 142:                            //     is the OTP-at-commit gate (Five Truths #2 â€”
 143:                            //     "Anon â†’ Phone OTP at commit â†’ silent
 144:                            //     forever"). Without it, an anonymous caller
 145:                            //     who created a draft via the Phase 5B path
 146:                            //     could immediately commit it via REST,
 147:                            //     bypassing the OTP requirement that the Dart
 148:                            //     applyCustomerCommitPatch enforces
 149:                            //     client-side. The check is defensive against
 150:                            //     REST clients that bypass Dart.
 151:                            (request.resource.data.state == 'committed'
 152:                             && isPhoneVerified()
 153:                             && isValidProjectStateTransition(
 154:                                  resource.data.state,
 155:                                  request.resource.data.state
 156:                                )
 157:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 158:                                  'state', 'totalAmount',
 159:                                  'customerPhone', 'committedAt',
 160:                                  'customerDisplayName', 'updatedAt'
 161:                                ]))
 162:                            ||
 163:                            // (3) UPI / bank-transfer claim â€” committed â†’
 164:                            //     awaiting_verification. Mirrors
 165:                            //     applyCustomerPaymentPatch (UPI) +
 166:                            //     applyCustomerBankTransferPatch.
 167:                            //     paymentMethod must be in {upi,bank_transfer};
 168:                            //     cod has its own same-state branch above.
 169:                            (request.resource.data.state == 'awaiting_verification'
 170:                             && isValidProjectStateTransition(
 171:                                  resource.data.state,
 172:                                  request.resource.data.state
 173:                                )
 174:                             && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
 175:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 176:                                  'state', 'paymentMethod', 'customerVpa', 'updatedAt'
 177:                                ]))
 178:                            ||
 179:                            // (4) Cancel â€” anything reachable â†’ cancelled.
 180:                            //     Mirrors applyCustomerCancelPatch.
 181:                            //     Dart writes only {state: 'cancelled'} + repo
 182:                            //     adds updatedAt. No audit fields today.
 183:                            (request.resource.data.state == 'cancelled'
 184:                             && isValidProjectStateTransition(
 185:                                  resource.data.state,
 186:                                  request.resource.data.state
 187:                                )
 188:                             && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 189:                                  'state', 'updatedAt'
 190:                                ]))
 191:                          ))
 192:                         ||
 193:                         // --- Operator updates ---
 194:                         // Allowed fields: ProjectOperatorPatch + revert fields +
 195:                         // transitional last-message-preview fields (Phase 3 CF target).
 196:                         // Identity fields (projectId, customerId, shopId, customerUid) frozen.
 197:                         //
 198:                         // lastMessagePreview / lastMessageAt: written client-side by
 199:                         // shopkeeper_chat_screen.dart after voice-note send until Phase 3
 200:                         // routes this to a Cloud Function.
 201:                         //
 202:                         // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
 203:                         // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
 204:                         (isShopOperator(shopId)
 205:                          && request.resource.data.shopId == resource.data.shopId
 206:                          && request.resource.data.customerUid == resource.data.customerUid
 207:                          && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
 208:                          && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
 209:                          && (
 210:                            // Same-state OR forward state transition through the
 211:                            // canonical state machine (excluding any â†’ draft).
 212:                            request.resource.data.state == resource.data.state
 213:                            || (isValidProjectStateTransition(
 214:                                  resource.data.state,
 215:                                  request.resource.data.state
 216:                                )
 217:                                && request.resource.data.state != 'draft')
 218:                            ||
 219:                            // Phase 6 revert path. Target state is 'draft'. Source
 220:                            // is enumerated explicitly â€” only states with semantic
 221:                            // operator-revertability. `cancelled` is terminal and
 222:                            // is intentionally excluded (Codex Phase 6 r1 #1):
 223:                            // a cancelled project that has no outgoing state-
 224:                            // machine transition should not be implicitly
 225:                            // resurrected via revert. Lifts the
 226:                            // isValidProjectStateTransition restriction so the
 227:                            // operator may revert from paid / delivering / closed
 228:                            // / awaiting_verification (which the helper alone
 229:                            // would block).
 230:                            //
 231:                            // Strict required fields:
 232:                            //   - revertedByUid == caller (audit identity)
 233:                            //   - revertReason present
 234:                            //   - amountReceivedByShop == 0   (Triple Zero reset)
 235:                            //   - paidAt / committedAt / deliveredAt / closedAt
 236:                            //     all == null
 237:                            // The audit row at /shops/{shopId}/system/
 238:                            // project_reverts/history/{auditId} is best-effort
 239:                            // (see that rule); rules cannot force its creation.
 240:                            (request.resource.data.state == 'draft'
 241:                             && resource.data.state in [
 242:                                  'negotiating', 'committed', 'paid',
 243:                                  'delivering', 'closed',
 244:                                  'awaiting_verification'
 245:                                ]
 246:                             && request.resource.data.revertedByUid == request.auth.uid
 247:                             // Phase 6 r3 (Codex r3 #2): revertReason must be a
 248:                             // non-empty string, not just present. The previous
 249:                             // `'revertReason' in request.resource.data` accepted
 250:                             // a null value AND let a stale revertReason from a
 251:                             // prior revert/recommit cycle satisfy the check
 252:                             // without the operator writing a fresh reason.
 253:                             // Rules cannot enforce "freshly written" cleanly,
 254:                             // but requiring `is string` + `size() > 0` rules
 255:                             // out null/empty/wrong-type values from REST
 256:                             // bypassers and matches what the Dart layer already
 257:                             // writes (always a non-empty string).
 258:                             && request.resource.data.revertReason is string
 259:                             && request.resource.data.revertReason.size() > 0
 260:                             && request.resource.data.amountReceivedByShop == 0

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$start=690; $lines=140; $i=$start; Get-Content -Path firestore.rules | Select-Object -Skip ($start-1) -First $lines | ForEach-Object { '"'{0,4}: {1}' -f "'$i, $_; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 471ms:
 690:                             && request.resource.data.amountReceivedByShop == 0
 691:                             && request.resource.data.paidAt == null
 692:                             && request.resource.data.committedAt == null
 693:                             && request.resource.data.deliveredAt == null
 694:                             && request.resource.data.closedAt == null
 695:                             // Phase 6 r2 (Codex r2 #1): customer-payment
 696:                             // metadata must also be cleared. Without this,
 697:                             // a draft inherits a stale paymentMethod /
 698:                             // customerVpa from a previous paid lifecycle
 699:                             // and the mark-paid flow's `?? 'cash'` fallback
 700:                             // applies it to a new payment.
 701:                             && request.resource.data.paymentMethod == null
 702:                             && request.resource.data.customerVpa == null)
 703:                          )
 704:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 705:                               // ProjectOperatorPatch fields
 706:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
 707:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
 708:                               'customerDisplayName', 'customerPhone', 'customerVpa',
 709:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
 710:                               'unreadCountForShopkeeper',
 711:                               // ProjectOperatorRevertPatch audit fields
 712:                               'revertedByUid', 'revertReason',
 713:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
 714:                               'updatedAt',
 715:                               // Phase 3 migration targets: voice-note preview written client-side
 716:                               'lastMessagePreview', 'lastMessageAt'
 717:                             ]))
 718:                       );
 719: 
 720:         // Customers can delete their own DRAFT projects (removing last item).
 721:         // Non-draft projects are never deleted (audit trail requirement).
 722:         allow delete: if isSignedIn()
 723:                       && resource.data.customerUid == request.auth.uid
 724:                       && resource.data.state == 'draft';
 725:       }
 726: 
 727:       // ---------------------------------------------------------------------
 728:       // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
 729:       // 1:1 chat per project (threadId == projectId).
 730:       // Metadata doc: participantUids, unread counts, last message preview.
 731:       // ---------------------------------------------------------------------
 732: 
 733:       match /chatThreads/{threadId} {
 734:         // Read: customer reads their own thread via customerUid match (works for
 735:         // anonymous users who have no shopId claim); operators read all threads
 736:         // in their shop via isShopOperator (which checks the shopId token claim).
 737:         // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
 738:         // able to read shop A's threads before this fix.
 739:         allow read: if isSignedIn()
 740:                     && (resource.data.customerUid == request.auth.uid
 741:                         || isShopOperator(shopId));
 742: 
 743:         // Create: thread owner must be the caller; cross-shop callers blocked.
 744:         // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
 745:         allow create: if isSignedIn()
 746:                       && shopIdMatches(shopId)
 747:                       && shopIsWritable(shopId)
 748:                       && request.resource.data.customerUid == request.auth.uid
 749:                       && callerShopMatchesOrUnset(shopId);
 750: 
 751:         // Update: participants may update metadata fields only.
 752:         // shopId/customerUid/threadId are ownership fields â€” not in allowlist.
 753:         allow update: if isSignedIn()
 754:                       && shopIsWritable(shopId)
 755:                       && (resource.data.customerUid == request.auth.uid
 756:                           || isShopOperator(shopId))
 757:                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 758:                            'unreadCountForCustomer', 'unreadCountForOperator',
 759:                            'lastMessagePreview', 'lastMessageAt', 'updatedAt'
 760:                          ]);
 761: 
 762:         allow delete: if false;
 763: 
 764:         // -----------------------------------------------------------------
 765:         // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
 766:         // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
 767:         // Messages are immutable after create â€” only readByUids can update.
 768:         // -----------------------------------------------------------------
 769: 
 770:         match /messages/{messageId} {
 771:           // Read: look up the parent thread's customerUid to allow the thread
 772:           // owner (including anonymous users who have no shopId claim) and
 773:           // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
 774:           allow read: if isSignedIn()
 775:                       && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 776:                           || isShopOperator(shopId));
 777: 
 778:           // Create: only the thread's customerUid or a shop operator may post.
 779:           // authorUid must match the caller. shopIsWritable prevents writes
 780:           // into deactivated shops. The get() on the parent thread verifies
 781:           // membership without a separate collection lookup.
 782:           allow create: if isSignedIn()
 783:                         && shopIsWritable(shopId)
 784:                         && request.resource.data.authorUid == request.auth.uid
 785:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 786:                             || isShopOperator(shopId));
 787: 
 788:           // Update: ONLY readByUids (read-tracking). Caller must be the thread
 789:           // owner or a shop operator â€” same membership check as create.
 790:           allow update: if isSignedIn()
 791:                         && shopIsWritable(shopId)
 792:                         && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
 793:                             || isShopOperator(shopId))
 794:                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
 795: 
 796:           // Messages are immutable â€” never delete.
 797:           allow delete: if false;
 798:         }
 799:       }
 800: 
 801:       // ---------------------------------------------------------------------
 802:       // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
 803:       // Customer profile doc created during anonymous auth, upgraded on
 804:       // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
 805:       // ---------------------------------------------------------------------
 806: 
 807:       match /customers/{customerId} {
 808:         // Read: self (customer reads own doc) OR operator (for customer info
 809:         // display in project detail, memory, etc.).
 810:         allow read: if isSignedIn()
 811:                     && (request.auth.uid == customerId
 812:                         || isShopOperator(shopId));
 813: 
 814:         // Create: customer creates own doc during onboarding.
 815:         // CustomerRepo.createAnonymous() is idempotent via transaction.
 816:         allow create: if isSignedIn()
 817:                       && shopIdMatches(shopId)
 818:                       && request.resource.data.customerId == request.auth.uid
 819:                       && shopIsWritable(shopId);
 820: 
 821:         // Update: partitioned into customer-self and operator branches.
 822:         // shopId and customerId are ownership fields â€” immutable after create.
 823:         // isPhoneVerified and previousProjectIds are CF-only fields: they must
 824:         // never be set by clients (Admin SDK from Cloud Functions is the only
 825:         // authorised writer for those fields).
 826:         allow update: if isSignedIn()
 827:                       && shopIsWritable(shopId)
 828:                       && request.resource.data.shopId == resource.data.shopId
 829:                       && request.resource.data.customerId == resource.data.customerId

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages/lib_core/lib/src/repositories/project_repo.dart | ForEach-Object { if($i -ge 1 -and $i -le 260){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=260; Get-Content packages/lib_core/lib/src/repositories/project_repo.dart | Select-Object -Skip 259 -First 150 | ForEach-Object { '"'{0,4}: {1}' -f "'$i, $_; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 441ms:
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
 295:   /// Operator's typed revert: any reachable post-draft state â†’ draft.
 296:   ///
 297:   /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
 298:   /// revertReason} via applyOperatorPatch" path with a transactional method
 299:   /// that nulls every downstream timestamp + the Triple Zero field, and
 300:   /// writes a best-effort audit row to
 301:   /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
 302:   /// transaction as the project state change.
 303:   ///
 304:   /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
 305:   /// authoritative. A cooperating operator using this method produces both
 306:   /// writes atomically. A hostile operator reaching the Firestore REST API
 307:   /// directly can write the project state change without writing the audit
 308:   /// row â€” security rules cannot force creation of a sibling document.
 309:   /// Append-only protections (`update, delete: if false` on the history
 310:   /// collection) make tampering with existing rows impossible. If
 311:   /// authoritative audit is required, plan a Firestore-trigger Cloud
 312:   /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
 313:   ///
 314:   /// Throws [ProjectRepoException] with codes:
 315:   ///   - 'not-found': project does not exist
 316:   ///   - 'invalid-state-transition': source state is already draft
 317:   Future<void> applyOperatorRevertPatch(
 318:     String projectId,
 319:     ProjectOperatorRevertPatch patch,
 320:   ) async {
 321:     final ref = _projectsCollection().doc(projectId);
 322:     final auditRef = _firestore
 323:         .collection('shops')
 324:         .doc(_shopIdProvider.shopId)
 325:         .collection('system')
 326:         .doc('project_reverts')
 327:         .collection('history')
 328:         .doc();
 329: 
 330:     String? previousState;
 331:     await _firestore.runTransaction((txn) async {
 332:       final snap = await txn.get(ref);
 333:       if (!snap.exists) {
 334:         throw const ProjectRepoException('not-found', 'Project does not exist');
 335:       }
 336:       final data = snap.data()!;
 337:       final currentState = data['state'] as String?;
 338:       // Codex Phase 6 r1 #1: enumerate revertable source states explicitly.
 339:       // `cancelled` is terminal â€” no outgoing transition in the state
 340:       // machine â€” and must not be silently resurrected via revert. `draft`
 341:       // is the target state; reverting from draft is a no-op.
 342:       const revertableSourceStates = <String>{
 343:         'negotiating',
 344:         'committed',
 345:         'paid',
 346:         'delivering',
 347:         'closed',
 348:         'awaiting_verification',
 349:       };
 350:       if (!revertableSourceStates.contains(currentState)) {
 351:         throw ProjectRepoException(
 352:           'invalid-state-transition',
 353:           'Cannot revert from $currentState â€” '
 354:               'allowed source states: ${revertableSourceStates.join(", ")}',
 355:         );
 356:       }
 357:       previousState = currentState;
 358: 
 359:       final revertMap = patch.toFirestoreMap();
 360:       revertMap['updatedAt'] = FieldValue.serverTimestamp();
 361:       txn.set(ref, revertMap, SetOptions(merge: true));
 362: 
 363:       txn.set(auditRef, <String, dynamic>{
 364:         'auditId': auditRef.id,
 365:         'projectId': projectId,
 366:         'shopId': _shopIdProvider.shopId,
 367:         'revertedByUid': patch.revertedByUid,
 368:         'reason': patch.reason,
 369:         'previousState': currentState,
 370:         'previousAmountReceivedByShop':
 371:             (data['amountReceivedByShop'] as num?)?.toInt() ?? 0,
 372:         'revertedAt': FieldValue.serverTimestamp(),
 373:       });
 374:     });
 375:     _log.info('operator revert: projectId=$projectId '
 376:         'previousState=$previousState by=${patch.revertedByUid}');
 377:   }
 378: 
 379:   /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
 380:   /// `committed`; the operator advances state when cash is collected at
 381:   /// delivery via `applyOperatorMarkPaidPatch` (committed â†’ paid).
 382:   Future<void> applyCustomerCodPatch(
 383:     String projectId,
 384:     ProjectCustomerCodPatch patch,
 385:   ) async {
 386:     final ref = _projectsCollection().doc(projectId);
 387:     await _firestore.runTransaction((txn) async {
 388:       final snap = await txn.get(ref);
 389:       if (!snap.exists) {
 390:         throw const ProjectRepoException('not-found', 'Project does not exist');
 391:       }
 392:       final currentState = snap.data()!['state'] as String?;
 393:       if (currentState != 'committed') {
 394:         throw ProjectRepoException(
 395:           'invalid-state-transition',
 396:           'Cannot select COD in state $currentState â€” only committed allowed',
 397:         );
 398:       }
 399:       final map = patch.toFirestoreMap();
 400:       map['updatedAt'] = FieldValue.serverTimestamp();
 401:       txn.set(ref, map, SetOptions(merge: true));
 402:     });
 403:     _log.info('customer COD tag applied (state stays committed): $projectId');
 404:   }
 405: 
 406:   /// Typed customer cross-partition bank transfer â€” committed â†’ awaiting_verification
 407:   /// per C3.7. The shopkeeper must manually verify and move to `paid`.
 408:   Future<void> applyCustomerBankTransferPatch(
 409:     String projectId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules -TotalCount 130 | ForEach-Object { '"'{0,4}: {1}' -f "'$i, $_; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 410ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "function isValidProjectStateTransition" -Context 0,60 | ForEach-Object { $_.Context.PreContext + $_.Line + $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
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
        //
        // Phase 5B hardening (PR #4):
        //   1. customerId == auth.uid   — closes the customerUid/customerId
        //      mismatch attack via REST API where one identity field bypassed
        //      the partition check while the other tagged the doc to a victim.
        //   2. keys().hasOnly([...])    — exact-keys allowlist. Settlement
        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
        //      upiTransactionId cannot be pre-set at create — they belong to
        //      operator-update or system-patch flows.
        //   3. amountReceivedByShop IS allowed at create but constrained to
        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
        //      non-zero value at create is money-state pre-pollution and is
        //      rejected; the Triple Zero invariant remains enforced at the
        //      paid/closed state transitions in `allow update` below.
        //   4. shopIsWritable(shopId) — Phase 5B r3 (Codex r2 #1).
        //      Honours the ADR-013 lifecycle freeze for anonymous callers
        //      too. Previously omitted on the (incorrect) premise that
        //      shopIsWritable's internal get() required the caller's
        //      shopId claim — it does not. Without this gate, an anonymous
        //      caller could create projects in a missing or deactivated
        //      shop, bypassing the documented write-freeze.
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && callerShopMatchesOrUnset(shopId)
                      && shopIsWritable(shopId)
                      && request.resource.data.customerUid == request.auth.uid
                      && request.resource.data.customerId == request.auth.uid
                      && request.resource.data.state == 'draft'

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Filter '*project_patch*' packages/lib_core/lib/src/models | Select-Object FullName" in C:\Alok\Business Projects\Almira-Project
 succeeded in 413ms:

FullName                                                                                            
--------                                                                                            
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart        
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "applyOperatorRevertPatch|ProjectOperatorRevertPatch" -n .' in C:\Alok\Business Projects\Almira-Project
 succeeded in 383ms:
.\CONTRIBUTING.md:41:- `ProjectOperatorRevertPatch` — the operator cross-partition mutation (committed → draft with audit log)
.\CONTRIBUTING.md:57:- `shopkeeper_app` imports **only** `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
.\firestore.rules:711:                              // ProjectOperatorRevertPatch audit fields
.\firestore.rules:992:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\firestore.rules:996:      // operator using applyOperatorRevertPatch produces both the project
.\packages\lib_core\test\repositories\project_repo_test.dart:979:  // applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
.\packages\lib_core\test\repositories\project_repo_test.dart:989:  group('applyOperatorRevertPatch', () {
.\packages\lib_core\test\repositories\project_repo_test.dart:1005:      await repo.applyOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1007:        const ProjectOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1049:      await repo.applyOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1051:        const ProjectOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1079:      await repo.applyOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1081:        const ProjectOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1107:        () => repo.applyOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1109:          const ProjectOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1134:        () => repo.applyOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1136:          const ProjectOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1164:        () => repo.applyOperatorRevertPatch(
.\packages\lib_core\test\repositories\project_repo_test.dart:1166:          const ProjectOperatorRevertPatch(
.\packages\lib_core\test\cross_tenant_integrity_test.dart:296:          'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
.\packages\lib_core\test\cross_tenant_integrity_test.dart:299:        // applyOperatorRevertPatch must live under the SAME shopId path
.\packages\lib_core\test\cross_tenant_integrity_test.dart:319:        await repo.applyOperatorRevertPatch(
.\packages\lib_core\test\cross_tenant_integrity_test.dart:321:          const ProjectOperatorRevertPatch(
.\_bmad-output\planning-artifacts\session-handoff-sprint-2-complete.md:153:9. **Triple Zero invariant** — at `Project.state == 'paid'`, `amountReceivedByShop` must equal `totalAmount` exactly. No commission, no MDR, no interposition. Verified by CI integrity test (when it exists) and by the ProjectOperatorRevertPatch resetting it to 0 on revert.
.\_bmad-output\planning-artifacts\prd.md:478:2. Operator rejects a commit (`state: committed → draft`) — allowed via `ProjectOperatorRevertPatch` with an audit-log entry written to `shops/{shopId}/audit/{eventId}`.
.\packages\lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
.\packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-20260428-1942-p3.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1937-pass.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1933-clean.md:1425:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\tools\audit_project_patch_imports.sh:51:# or ProjectOperatorRevertPatch.
.\tools\audit_project_patch_imports.sh:63:  'ProjectOperatorRevertPatch' \
.\docs\reviews\codex-20260428-1919-final.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1919-final.md:8073://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\tools\src\cross_tenant_integrity.test.ts:2378:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-20260428-1857-rerun.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1806.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1806.md:7575:packages/lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-20260428-1806.md:7581:packages/lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
.\docs\architecture-source-of-truth.md:1157:- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1959-p0final.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1959-p0final.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 272667)
.\docs\reviews\codex-20260428-2010-p0final3.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1956-p0only.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\packages\lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
.\packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
.\packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
.\packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-20260428-1949-final2.md:1476:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-1949-final2.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 297122)
.\docs\reviews\codex-20260428-2006-p0final2.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\reviews\codex-20260428-2016-p0final4.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:27:- Phase 3 D.9 deferrals (lastMessagePreview Cloud Function migration; PSP webhook for verified UPI; typed `applyOperatorRevertPatch`). These remain on the Phase 3 plan's "Out of scope" section and are tracked as future phases — NOT Phase 4.
.\docs\superpowers\plans\2026-05-01-phase4-cleanup.md:1150:3. Phase 3 D.9 deferrals: lastMessagePreview Cloud Function migration (Phase 5 candidate), PSP webhook for verified UPI auto-paid (Phase 6 candidate), typed `applyOperatorRevertPatch` (Phase 5 candidate).
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:80:- The `applyOperatorRevertPatch` audit-log write to `/shops/{shopId}/audit/{eventId}` referenced in `project_patch.dart:259` is still on the deferred backlog and is not added here.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1173:> **Implementer note on the revert path:** `ProjectOperatorRevertPatch` (`project_patch.dart:269`) writes `amountReceivedByShop: 0`, `paidAt: null`, `closedAt: null` as part of resetting a project to draft. Today there is no `applyOperatorRevertPatch` repo method; the revert flow is on the deferred backlog. If/when it ships, it must use a dedicated typed method (mirroring mark-paid / close) — NOT route through `applyOperatorPatch` — exactly because of this guard. Document this with an inline comment in `project_patch.dart` so the future implementer of revert sees the constraint.
.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:2387:> **Implementer note:** read the script first to match its style. It may be a single grep with an extended regex like `ProjectOperatorPatch|ProjectOperatorRevertPatch` — in which case the alternation extends to `ProjectOperatorPatch|ProjectOperatorRevertPatch|ProjectOperatorMarkPaidPatch|ProjectOperatorClosePatch`. If it's separate `grep ... && exit 1` lines per symbol, mirror that style. Either is fine; consistency with the existing pattern matters more.
.\docs\reviews\codex-phase-6-r3.md:114:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r3.md:118:+      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r3.md:163:@@ -350,6 +350,14 @@ class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r3.md:208:+  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:210:+    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r3.md:282:+      test('applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)', () async {
.\docs\reviews\codex-phase-6-r3.md:284:+        // applyOperatorRevertPatch must live under the SAME shopId path
.\docs\reviews\codex-phase-6-r3.md:304:+        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:306:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:348:+  // applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
.\docs\reviews\codex-phase-6-r3.md:358:+  group('applyOperatorRevertPatch', () {
.\docs\reviews\codex-phase-6-r3.md:374:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:376:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:418:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:420:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:448:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:450:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:476:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:478:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:503:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:505:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:533:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:535:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r3.md:964:690:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r3.md:1099:331:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r3.md:1100:332:  const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r3.md:1103:335:  }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r3.md:1105:337:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r3.md:1194:32://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r3.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 102310)
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:28:> - **Phase 6 step ordering:** Moved Step 6.9 (cross-tenant integrity shape test for `applyOperatorRevertPatch`) to BEFORE Step 6.8 (full verification run). Adding a new test then asserting "all tests pass" without first writing the test is incoherent. r3 reorders so the shape test is added first, then the full suite is run.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:46:**Architecture:** Four sequential phases, each with a hard blast-radius boundary. Phase 5 lands rule-layer tightening (DecisionCircle orphan/cross-customer create tightening + project-create field allowlist) plus the precondition step of committing the Phase 0.1 lint fix and Phase 1 storage rules + tests that currently sit in the working tree uncommitted. Phase 5 does NOT close the full anonymous pre-OTP write surface — that is a Phase 9+ App Check + CF slice. Phase 6 introduces `applyOperatorRevertPatch` so the existing typed `ProjectOperatorRevertPatch` class actually has a transactional repo path. Phase 7 migrates `lastMessagePreview` / `lastMessageAt` writes to a Firestore-trigger Cloud Function and removes those two fields from the operator allowlist. Phase 8 is a future-state PSP webhook path for verified UPI; the plan documents the design but no code lands until merchant onboarding is signed off.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:94:| 4 | Typed operator revert path | **6** | Defense-in-depth gap — `ProjectOperatorRevertPatch` typed class exists at `packages/lib_core/lib/src/models/project_patch.dart:330-358` with audit fields, but no `ProjectRepo.applyOperatorRevertPatch()` method exists. The operator allowlist in `firestore.rules:569-570` permits `revertedByUid` + `revertReason`, so a malicious operator could reach the REST API and write a state-revert with arbitrary timestamps **without** the typed class's null-everything-downstream discipline | `packages/lib_core/lib/src/repositories/project_repo.dart`, `packages/lib_core/test/repositories/project_repo_test.dart`, `firestore.rules` (operator branch — narrow the revert sub-branch), `tools/src/cross_tenant_integrity.test.ts` | No customer-app changes. No new revert UI surface in shopkeeper_app — the typed method is merely added; an actual "Revert" button is a future story. |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:160:`ProjectOperatorRevertPatch` doc-comment says: "Writes an audit log entry to `shops/{shopId}/audit/{eventId}` as part of the same transaction." That audit subcollection does NOT exist in `firestore.rules` today and there are no callsites. **Decision:** Phase 6 writes the audit entry to `shops/{shopId}/system/project_reverts/history/{auditId}` — per-shop scoped (the project's foundational invariant). **Rejected alternative:** put audit in a top-level `/system/project_reverts/history/*` collection. **Rejected** because per-shop scoping is the project's foundational invariant — every audit row belongs to a tenant.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:167:- A **cooperating** operator who uses `ProjectRepo.applyOperatorRevertPatch` will produce both the project state change and the audit row atomically.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:242:| 6 | `packages/lib_core/lib/src/repositories/project_repo.dart` | M | Add `applyOperatorRevertPatch` method + audit subcollection write. |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:246:| 6 | `packages/lib_core/lib/src/lib_core.dart` | M | Re-export `ProjectOperatorRevertPatch` if not already (it's exported via models barrel). |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:247:| 6 | `packages/lib_core/test/cross_tenant_integrity_test.dart` | M | Add ProjectRepo.applyOperatorRevertPatch shape test. |
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:979:> **r2 honesty note:** The audit subcollection added in this phase is **best-effort, append-only telemetry / defense-in-depth — NOT authoritative regulatory audit.** A cooperating operator who calls `ProjectRepo.applyOperatorRevertPatch` produces both the project state change and the audit row atomically. A hostile or buggy operator who reaches the Firestore REST API directly can write the project state change without writing the audit row, because no rule can force creation of a sibling document. Append-only protections (`update, delete: if false`) make tampering with existing rows impossible, but cannot enforce that rows exist. If authoritative audit is required, a Firestore-trigger Cloud Function on `/projects` `onDocumentUpdated` that detects revert transitions and writes audit rows server-side is the correct mechanism — that is queued as Phase 9+ and explicitly NOT in this slice.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:982:- Modify: `packages/lib_core/lib/src/repositories/project_repo.dart` (add `applyOperatorRevertPatch`).
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:988:- [ ] **Step 6.1: Write failing unit tests for ProjectRepo.applyOperatorRevertPatch**
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:993:group('applyOperatorRevertPatch', () {
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1015:    await repo.applyOperatorRevertPatch(
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1017:      const ProjectOperatorRevertPatch(
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1049:    await repo.applyOperatorRevertPatch(
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1051:      const ProjectOperatorRevertPatch(revertedByUid: 'op-bob', reason: 'wrong customer'),
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1069:      () => repo.applyOperatorRevertPatch(
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1071:        const ProjectOperatorRevertPatch(revertedByUid: 'op', reason: 'r'),
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1089:      () => repo.applyOperatorRevertPatch(
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1091:        const ProjectOperatorRevertPatch(revertedByUid: 'op', reason: 'r'),
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1099:- [ ] **Step 6.2: Run them — confirm 4 failures (`applyOperatorRevertPatch` does not exist yet)**
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1102:cd packages/lib_core; dart pub run test test/repositories/project_repo_test.dart -N applyOperatorRevertPatch
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1107:- [ ] **Step 6.3: Implement `applyOperatorRevertPatch` in `project_repo.dart`**
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1121:  Future<void> applyOperatorRevertPatch(
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1123:    ProjectOperatorRevertPatch patch,
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1170:cd packages/lib_core; dart pub run test test/repositories/project_repo_test.dart -N applyOperatorRevertPatch
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1183:// by ProjectRepo.applyOperatorRevertPatch in the same transaction as the
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1275:In `packages/lib_core/test/cross_tenant_integrity_test.dart`, add a test that verifies `ProjectRepo.applyOperatorRevertPatch` exists and returns the right shape (similar to the existing tests for `applyOperatorMarkPaidPatch`). r3 reordering: this step runs BEFORE the full verification step so that the verification can legitimately assert "all 22 cross-tenant tests pass." Adding the test only after the verification step (as r2 had it) would mean the verification step ran with 21 tests, then a new test was added without a re-run — Codex r2 flagged this as incoherent.
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1298:- Add ProjectRepo.applyOperatorRevertPatch — transaction nulls
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1310:A cooperating operator using applyOperatorRevertPatch produces
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1317:Closes the defense-in-depth gap where ProjectOperatorRevertPatch
.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1325:**Verification gate (Phase 6):** 154 rules + 428 unit + 22 cross-tenant tests all green (r3). ProjectRepo.applyOperatorRevertPatch is reachable from shopkeeper_app imports. **Audit scope check:** The PR description and commit message both explicitly call out that the audit is best-effort, NOT authoritative — Codex r3 will flag a missing disclosure.
.\docs\reviews\codex-phase-5b-r2.md:929:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r2.md:1330:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:94:| 4 | Typed operator revert path | **6** | Defense-in-depth gap — `ProjectOperatorRevertPatch` typed class exists at `packages/lib_core/lib/src/models/project_patch.dart:330-358` with audit fields, but no `ProjectRepo.applyOperatorRevertPatch()` method exists. The operator allowlist in `firestore.rules:569-570` permits `revertedByUid` + `revertReason`, so a malicious operator could reach the REST API and write a state-revert with arbitrary timestamps **without** the typed class's null-everything-downstream discipline | `packages/lib_core/lib/src/repositories/project_repo.dart`, `packages/lib_core/test/repositories/project_repo_test.dart`, `firestore.rules` (operator branch — narrow the revert sub-branch), `tools/src/cross_tenant_integrity.test.ts` | No customer-app changes. No new revert UI surface in shopkeeper_app — the typed method is merely added; an actual "Revert" button is a future story. |
.\docs\reviews\codex-phase-5b-r2.md:1335:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:167:- A **cooperating** operator who uses `ProjectRepo.applyOperatorRevertPatch` will produce both the project state change and the audit row atomically.
.\docs\reviews\codex-phase-5b-r2.md:1338:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:247:| 6 | `packages/lib_core/test/cross_tenant_integrity_test.dart` | M | Add ProjectRepo.applyOperatorRevertPatch shape test. |
.\docs\reviews\codex-phase-5b-r2.md:1371:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:979:> **r2 honesty note:** The audit subcollection added in this phase is **best-effort, append-only telemetry / defense-in-depth — NOT authoritative regulatory audit.** A cooperating operator who calls `ProjectRepo.applyOperatorRevertPatch` produces both the project state change and the audit row atomically. A hostile or buggy operator who reaches the Firestore REST API directly can write the project state change without writing the audit row, because no rule can force creation of a sibling document. Append-only protections (`update, delete: if false`) make tampering with existing rows impossible, but cannot enforce that rows exist. If authoritative audit is required, a Firestore-trigger Cloud Function on `/projects` `onDocumentUpdated` that detects revert transitions and writes audit rows server-side is the correct mechanism — that is queued as Phase 9+ and explicitly NOT in this slice.
.\docs\reviews\codex-phase-5b-r2.md:1372:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:988:- [ ] **Step 6.1: Write failing unit tests for ProjectRepo.applyOperatorRevertPatch**
.\docs\reviews\codex-phase-5b-r2.md:1388:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1183:// by ProjectRepo.applyOperatorRevertPatch in the same transaction as the
.\docs\reviews\codex-phase-5b-r2.md:1393:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1275:In `packages/lib_core/test/cross_tenant_integrity_test.dart`, add a test that verifies `ProjectRepo.applyOperatorRevertPatch` exists and returns the right shape (similar to the existing tests for `applyOperatorMarkPaidPatch`). r3 reordering: this step runs BEFORE the full verification step so that the verification can legitimately assert "all 22 cross-tenant tests pass." Adding the test only after the verification step (as r2 had it) would mean the verification step ran with 21 tests, then a new test was added without a re-run — Codex r2 flagged this as incoherent.
.\docs\reviews\codex-phase-5b-r2.md:1395:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1298:- Add ProjectRepo.applyOperatorRevertPatch — transaction nulls
.\docs\reviews\codex-phase-5b-r2.md:1398:.\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1325:**Verification gate (Phase 6):** 154 rules + 428 unit + 22 cross-tenant tests all green (r3). ProjectRepo.applyOperatorRevertPatch is reachable from shopkeeper_app imports. **Audit scope check:** The PR description and commit message both explicitly call out that the audit is best-effort, NOT authoritative — Codex r3 will flag a missing disclosure.
.\docs\reviews\codex-phase-5b-r2.md:1554:.\docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:1173:> **Implementer note on the revert path:** `ProjectOperatorRevertPatch` (`project_patch.dart:269`) writes `amountReceivedByShop: 0`, `paidAt: null`, `closedAt: null` as part of resetting a project to draft. Today there is no `applyOperatorRevertPatch` repo method; the revert flow is on the deferred backlog. If/when it ships, it must use a dedicated typed method (mirroring mark-paid / close) — NOT route through `applyOperatorPatch` — exactly because of this guard. Document this with an inline comment in `project_patch.dart` so the future implementer of revert sees the constraint.
.\docs\reviews\codex-phase-5b-r2.md:2389:.\_bmad-output\planning-artifacts\session-handoff-sprint-2-complete.md:153:9. **Triple Zero invariant** — at `Project.state == 'paid'`, `amountReceivedByShop` must equal `totalAmount` exactly. No commission, no MDR, no interposition. Verified by CI integrity test (when it exists) and by the ProjectOperatorRevertPatch resetting it to 0 on revert.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:886:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:948:The only change is adding `'draft'` to enable `ProjectOperatorRevertPatch`.
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1002:                              // ProjectOperatorRevertPatch additional audit fields
.\docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1112:**Type consistency** — `ProjectOperatorPatch` fields used in rule allowlist match `project_patch.dart:ProjectOperatorPatch.toFirestoreMap()` output exactly. `revertedByUid` and `revertReason` from `ProjectOperatorRevertPatch` included. ✓
.\docs\reviews\codex-phase-6-r5.md:375:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r5.md:533:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r5.md:537:+      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r5.md:667: class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r5.md:668:   const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r5.md:671:   }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r5.md:673:   const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r5.md:838:+  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:840:+    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r5.md:1348:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r5.md:1466:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r5.md:1470:+      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r5.md:1605: class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r5.md:1606:   const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r5.md:1609:   }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r5.md:1611:   const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r5.md:1781:+  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:1783:+    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r5.md:2084:+          'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
.\docs\reviews\codex-phase-6-r5.md:2087:+        // applyOperatorRevertPatch must live under the SAME shopId path
.\docs\reviews\codex-phase-6-r5.md:2107:+        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:2109:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:2889:+  // applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
.\docs\reviews\codex-phase-6-r5.md:2899:+  group('applyOperatorRevertPatch', () {
.\docs\reviews\codex-phase-6-r5.md:2915:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:2917:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:2959:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:2961:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:2989:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:2991:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:3017:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:3019:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:3044:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:3046:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:3074:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:3076:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:3144:     test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r5.md:3966: 711:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r5.md:4121:  33: //   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r5.md:4410: 317:   Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r5.md:4412: 319:     ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r5.md:4715:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "applyOperatorRevertPatch|ProjectOperatorRevertPatch" -n .' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-5b-r5.md:1118:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r5.md:1769: 644:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r5.md:1929:  33: //   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-5b-r5.md:2848: 569:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r5.md:5060:2071: test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-5a-r2.md:1179:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r4.md:122:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r4.md:126:+      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r4.md:171:@@ -350,6 +350,14 @@ class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r4.md:216:+  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:218:+    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r4.md:300:+          'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
.\docs\reviews\codex-phase-6-r4.md:303:+        // applyOperatorRevertPatch must live under the SAME shopId path
.\docs\reviews\codex-phase-6-r4.md:323:+        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:325:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:500:+  // applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
.\docs\reviews\codex-phase-6-r4.md:510:+  group('applyOperatorRevertPatch', () {
.\docs\reviews\codex-phase-6-r4.md:526:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:528:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:570:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:572:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:600:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:602:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:628:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:630:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:655:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:657:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:685:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:687:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:1055:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r4.md:1056:  const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r4.md:1059:  }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r4.md:1061:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r4.md:1155://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:1439:  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:1441:    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r4.md:1808:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r4.md:2003:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r4.md:2007:      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r4.md:2289:> //   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:2417://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
.\docs\reviews\codex-phase-6-r4.md:2782:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r4.md:2864:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r4.md:2992:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -Include *.dart,*.ts,*.tsx,*.js,*.jsx | Select-String -Pattern "applyOperatorRevertPatch|ProjectOperatorRevertPatch|revertReason|revertedByUid"' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-6-r4.md:2996:`ProjectOperatorRevertPatch`
.\docs\reviews\codex-phase-6-r4.md:2997:packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
.\docs\reviews\codex-phase-6-r4.md:2998:_$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r4.md:2999:packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r4.md:3001:packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r4.md:3002:packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r4.md:3005:packages\lib_core\lib\src\models\project_patch.freezed.dart:1472:mixin _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r4.md:3008:packages\lib_core\lib\src\models\project_patch.freezed.dart:1476:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:3010:$ProjectOperatorRevertPatchCopyWith<ProjectOperatorRevertPatch>
.\docs\reviews\codex-phase-6-r4.md:3012:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r4.md:3014:$ProjectOperatorRevertPatchCopyWith(ProjectOperatorRevertPatch value,
.\docs\reviews\codex-phase-6-r4.md:3015:packages\lib_core\lib\src\models\project_patch.freezed.dart:1486:          $Res Function(ProjectOperatorRevertPatch) 
.\docs\reviews\codex-phase-6-r4.md:3017:packages\lib_core\lib\src\models\project_patch.freezed.dart:1487:      _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r4.md:3018:packages\lib_core\lib\src\models\project_patch.freezed.dart:1488:          ProjectOperatorRevertPatch>;
.\docs\reviews\codex-phase-6-r4.md:3020:packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r4.md:3021:packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:        $Val extends ProjectOperatorRevertPatch>
.\docs\reviews\codex-phase-6-r4.md:3023:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r4.md:3025:_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
.\docs\reviews\codex-phase-6-r4.md:3026:packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:3033:_$$ProjectOperatorRevertPatchImplCopyWith<$Res>
.\docs\reviews\codex-phase-6-r4.md:3035:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r4.md:3036:packages\lib_core\lib\src\models\project_patch.freezed.dart:1528:  factory _$$ProjectOperatorRevertPatchImplCopyWith(
.\docs\reviews\codex-phase-6-r4.md:3037:packages\lib_core\lib\src\models\project_patch.freezed.dart:1529:          _$ProjectOperatorRevertPatchImpl value,
.\docs\reviews\codex-phase-6-r4.md:3039:Function(_$ProjectOperatorRevertPatchImpl) then) =
.\docs\reviews\codex-phase-6-r4.md:3041:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>;
.\docs\reviews\codex-phase-6-r4.md:3044:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>
.\docs\reviews\codex-phase-6-r4.md:3046:_$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r4.md:3047:packages\lib_core\lib\src\models\project_patch.freezed.dart:1540:        _$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r4.md:3049:_$$ProjectOperatorRevertPatchImplCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r4.md:3050:packages\lib_core\lib\src\models\project_patch.freezed.dart:1542:  __$$ProjectOperatorRevertPatchImplCopyWithImpl(
.\docs\reviews\codex-phase-6-r4.md:3051:packages\lib_core\lib\src\models\project_patch.freezed.dart:1543:      _$ProjectOperatorRevertPatchImpl _value,
.\docs\reviews\codex-phase-6-r4.md:3052:packages\lib_core\lib\src\models\project_patch.freezed.dart:1544:      $Res Function(_$ProjectOperatorRevertPatchImpl) 
.\docs\reviews\codex-phase-6-r4.md:3054:packages\lib_core\lib\src\models\project_patch.freezed.dart:1547:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:3056:packages\lib_core\lib\src\models\project_patch.freezed.dart:1555:    return _then(_$ProjectOperatorRevertPatchImpl(
.\docs\reviews\codex-phase-6-r4.md:3061:packages\lib_core\lib\src\models\project_patch.freezed.dart:1570:class _$ProjectOperatorRevertPatchImpl extends 
.\docs\reviews\codex-phase-6-r4.md:3062:_ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r4.md:3063:packages\lib_core\lib\src\models\project_patch.freezed.dart:1571:  const _$ProjectOperatorRevertPatchImpl(
.\docs\reviews\codex-phase-6-r4.md:3067:packages\lib_core\lib\src\models\project_patch.freezed.dart:1582:    return 'ProjectOperatorRevertPatch(revertedByUid: 
.\docs\reviews\codex-phase-6-r4.md:3069:packages\lib_core\lib\src\models\project_patch.freezed.dart:1589:            other is _$ProjectOperatorRevertPatchImpl 
.\docs\reviews\codex-phase-6-r4.md:3077:packages\lib_core\lib\src\models\project_patch.freezed.dart:1598:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:3079:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r4.md:3081:__$$ProjectOperatorRevertPatchImplCopyWithImpl<
.\docs\reviews\codex-phase-6-r4.md:3082:packages\lib_core\lib\src\models\project_patch.freezed.dart:1605:          _$ProjectOperatorRevertPatchImpl>(this, 
.\docs\reviews\codex-phase-6-r4.md:3084:packages\lib_core\lib\src\models\project_patch.freezed.dart:1608:abstract class _ProjectOperatorRevertPatch extends 
.\docs\reviews\codex-phase-6-r4.md:3085:ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r4.md:3086:packages\lib_core\lib\src\models\project_patch.freezed.dart:1609:  const factory _ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3089:_$ProjectOperatorRevertPatchImpl;
.\docs\reviews\codex-phase-6-r4.md:3090:packages\lib_core\lib\src\models\project_patch.freezed.dart:1612:  const _ProjectOperatorRevertPatch._() : super._();
.\docs\reviews\codex-phase-6-r4.md:3092:packages\lib_core\lib\src\models\project_patch.freezed.dart:1619:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:3094:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r4.md:3096:ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r4.md:3101:packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3102:packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r4.md:3106:packages\lib_core\test\repositories\project_repo_test.dart:979:  // applyOperatorRevertPatch — Phase 6 (operator's 
.\docs\reviews\codex-phase-6-r4.md:3108:packages\lib_core\test\repositories\project_repo_test.dart:989:  group('applyOperatorRevertPatch', () {
.\docs\reviews\codex-phase-6-r4.md:3109:packages\lib_core\test\repositories\project_repo_test.dart:1005:      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3110:packages\lib_core\test\repositories\project_repo_test.dart:1007:        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3115:packages\lib_core\test\repositories\project_repo_test.dart:1049:      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3116:packages\lib_core\test\repositories\project_repo_test.dart:1051:        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3118:packages\lib_core\test\repositories\project_repo_test.dart:1079:      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3119:packages\lib_core\test\repositories\project_repo_test.dart:1081:        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3122:packages\lib_core\test\repositories\project_repo_test.dart:1107:        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3123:packages\lib_core\test\repositories\project_repo_test.dart:1109:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3125:packages\lib_core\test\repositories\project_repo_test.dart:1134:        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3126:packages\lib_core\test\repositories\project_repo_test.dart:1136:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3128:packages\lib_core\test\repositories\project_repo_test.dart:1164:        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3129:packages\lib_core\test\repositories\project_repo_test.dart:1166:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3131:packages\lib_core\test\cross_tenant_integrity_test.dart:296:          'applyOperatorRevertPatch writes audit row 
.\docs\reviews\codex-phase-6-r4.md:3133:packages\lib_core\test\cross_tenant_integrity_test.dart:299:        // applyOperatorRevertPatch must live under the 
.\docs\reviews\codex-phase-6-r4.md:3135:packages\lib_core\test\cross_tenant_integrity_test.dart:319:        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3136:packages\lib_core\test\cross_tenant_integrity_test.dart:321:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:3139:(ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r4.md:3172:(ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r4.md:3346:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart test packages/lib_core/test/repositories/project_repo_test.dart --plain-name applyOperatorRevertPatch' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-6-r4.md:3645:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r4.md:4820:(ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r4.md:5598:          'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
.\docs\reviews\codex-phase-6-r4.md:5601:        // applyOperatorRevertPatch must live under the SAME shopId path
.\docs\reviews\codex-phase-6-r4.md:5621:        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:5623:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r4.md:5645:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path tools -Recurse -File | Select-String -Pattern \"applyOperatorRevertPatch|exactly three|applyOperatorPatch\\(|ProjectRepo\"" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-6-r4.md:5678:firestore.rules:983:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r4.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 331410)
.\docs\reviews\codex-phase-5b-r4.md:1052:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r4.md:7541:  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can revert committed project to draft (ProjectOperatorRevertPatch)
.\docs\reviews\codex-phase-5b-r4.md:9389:(ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-5b-r4.md:9701://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
.\docs\reviews\codex-phase-6-r2.md:98:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r2.md:102:+      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r2.md:173:+  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:175:+    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r2.md:247:+      test('applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)', () async {
.\docs\reviews\codex-phase-6-r2.md:249:+        // applyOperatorRevertPatch must live under the SAME shopId path
.\docs\reviews\codex-phase-6-r2.md:269:+        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:271:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:313:+  // applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
.\docs\reviews\codex-phase-6-r2.md:323:+  group('applyOperatorRevertPatch', () {
.\docs\reviews\codex-phase-6-r2.md:339:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:341:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:373:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:375:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:401:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:403:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:428:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:430:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:458:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:460:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:712:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/src/repositories/project_repo.dart -Pattern "class ProjectOperatorRevertPatch|ProjectOperatorRevertPatch|toFirestoreMap|class ProjectOperatorPatch" -Context 0,80' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-6-r2.md:716:ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:1073:  packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:1075:> packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r2.md:1463:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/src/models/project_patch.dart -Pattern "ProjectOperatorRevertPatch|ProjectOperatorPatch|amountReceivedByShop|revertedByUid|revertReason|toFirestoreMap" -Context 5,40' in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-6-r2.md:1476:`ProjectOperatorRevertPatch`
.\docs\reviews\codex-phase-6-r2.md:1894:> packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
.\docs\reviews\codex-phase-6-r2.md:1895:_$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r2.md:1896:> packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r2.md:1899:> packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r2.md:1901:> packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r2.md:2092: 682:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r2.md:2218: 963:       // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r2.md:2222: 967:       // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r2.md:2500: 644:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r2.md:3001:  packages\lib_core\test\cross_tenant_integrity_test.dart:295:      test('applyOperatorRevertPatch writes audit row 
.\docs\reviews\codex-phase-6-r2.md:3005:  packages\lib_core\test\cross_tenant_integrity_test.dart:297:        // applyOperatorRevertPatch must live under the 
.\docs\reviews\codex-phase-6-r2.md:3028:  packages\lib_core\test\cross_tenant_integrity_test.dart:317:        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:3030:  packages\lib_core\test\cross_tenant_integrity_test.dart:319:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5242:(ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r2.md:5643:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern \"ProjectOperatorPatch\\(|ProjectOperatorRevertPatch|applyOperatorRevertPatch|applyOperatorPatch\\(\" -Context 0,3" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-6-r2.md:5668:`ProjectOperatorRevertPatch`
.\docs\reviews\codex-phase-6-r2.md:5683:> packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
.\docs\reviews\codex-phase-6-r2.md:5684:_$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r2.md:5685:> packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r2.md:5688:> packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r2.md:5690:> packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r2.md:5706:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1472:mixin _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r2.md:5712:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1476:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:5718:$ProjectOperatorRevertPatchCopyWith<ProjectOperatorRevertPatch>
.\docs\reviews\codex-phase-6-r2.md:5724:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r2.md:5726:$ProjectOperatorRevertPatchCopyWith(ProjectOperatorRevertPatch value,
.\docs\reviews\codex-phase-6-r2.md:5727:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1486:          $Res Function(ProjectOperatorRevertPatch) 
.\docs\reviews\codex-phase-6-r2.md:5729:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1487:      _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r2.md:5730:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1488:          ProjectOperatorRevertPatch>;
.\docs\reviews\codex-phase-6-r2.md:5734:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r2.md:5735:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:        $Val extends ProjectOperatorRevertPatch>
.\docs\reviews\codex-phase-6-r2.md:5737:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r2.md:5739:_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
.\docs\reviews\codex-phase-6-r2.md:5743:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:5749:_$$ProjectOperatorRevertPatchImplCopyWith<$Res>
.\docs\reviews\codex-phase-6-r2.md:5751:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r2.md:5752:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1528:  factory _$$ProjectOperatorRevertPatchImplCopyWith(
.\docs\reviews\codex-phase-6-r2.md:5753:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1529:          _$ProjectOperatorRevertPatchImpl value,
.\docs\reviews\codex-phase-6-r2.md:5755:Function(_$ProjectOperatorRevertPatchImpl) then) =
.\docs\reviews\codex-phase-6-r2.md:5757:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>;
.\docs\reviews\codex-phase-6-r2.md:5762:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>
.\docs\reviews\codex-phase-6-r2.md:5764:_$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r2.md:5765:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1540:        _$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r2.md:5767:_$$ProjectOperatorRevertPatchImplCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r2.md:5768:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1542:  __$$ProjectOperatorRevertPatchImplCopyWithImpl(
.\docs\reviews\codex-phase-6-r2.md:5769:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1543:      _$ProjectOperatorRevertPatchImpl _value,
.\docs\reviews\codex-phase-6-r2.md:5771:Function(_$ProjectOperatorRevertPatchImpl) _then)
.\docs\reviews\codex-phase-6-r2.md:5774:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1547:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:5779:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1555:    return _then(_$ProjectOperatorRevertPatchImpl(
.\docs\reviews\codex-phase-6-r2.md:5784:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1570:class _$ProjectOperatorRevertPatchImpl extends 
.\docs\reviews\codex-phase-6-r2.md:5785:_ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r2.md:5786:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1571:  const _$ProjectOperatorRevertPatchImpl(
.\docs\reviews\codex-phase-6-r2.md:5792:'ProjectOperatorRevertPatch(revertedByUid: $revertedByUid, reason: $reason)';
.\docs\reviews\codex-phase-6-r2.md:5797:_$ProjectOperatorRevertPatchImpl &&
.\docs\reviews\codex-phase-6-r2.md:5804:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1598:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:5811:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r2.md:5813:__$$ProjectOperatorRevertPatchImplCopyWithImpl<
.\docs\reviews\codex-phase-6-r2.md:5814:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1605:          _$ProjectOperatorRevertPatchImpl>(this, 
.\docs\reviews\codex-phase-6-r2.md:5818:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1608:abstract class _ProjectOperatorRevertPatch extends 
.\docs\reviews\codex-phase-6-r2.md:5819:ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r2.md:5820:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1609:  const factory _ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5823:_$ProjectOperatorRevertPatchImpl;
.\docs\reviews\codex-phase-6-r2.md:5824:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1612:  const _ProjectOperatorRevertPatch._() : super._();
.\docs\reviews\codex-phase-6-r2.md:5828:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1619:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:5835:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r2.md:5852:ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:5871:> packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5873:> packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r2.md:5946:> packages\lib_core\test\repositories\project_repo_test.dart:963:  // applyOperatorRevertPatch — Phase 6 (operator's 
.\docs\reviews\codex-phase-6-r2.md:5953:> packages\lib_core\test\repositories\project_repo_test.dart:973:  group('applyOperatorRevertPatch', () {
.\docs\reviews\codex-phase-6-r2.md:5958:> packages\lib_core\test\repositories\project_repo_test.dart:989:      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5960:> packages\lib_core\test\repositories\project_repo_test.dart:991:        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5964:> packages\lib_core\test\repositories\project_repo_test.dart:1023:      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5966:> packages\lib_core\test\repositories\project_repo_test.dart:1025:        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5970:> packages\lib_core\test\repositories\project_repo_test.dart:1051:        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5972:> packages\lib_core\test\repositories\project_repo_test.dart:1053:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5976:> packages\lib_core\test\repositories\project_repo_test.dart:1078:        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5978:> packages\lib_core\test\repositories\project_repo_test.dart:1080:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5982:> packages\lib_core\test\repositories\project_repo_test.dart:1108:        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5984:> packages\lib_core\test\repositories\project_repo_test.dart:1110:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:5999:> packages\lib_core\test\cross_tenant_integrity_test.dart:295:      test('applyOperatorRevertPatch writes audit row 
.\docs\reviews\codex-phase-6-r2.md:6003:> packages\lib_core\test\cross_tenant_integrity_test.dart:297:        // applyOperatorRevertPatch must live under the 
.\docs\reviews\codex-phase-6-r2.md:6010:> packages\lib_core\test\cross_tenant_integrity_test.dart:317:        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:6012:> packages\lib_core\test\cross_tenant_integrity_test.dart:319:          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:6054://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r2.md:7067:  packages\lib_core\test\repositories\project_repo_test.dart:989:      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r2.md:8011:  When reverting a paid or awaiting-verification project, existing `paymentMethod` and `customerVpa` are not cleared by `ProjectOperatorRevertPatch.toFirestoreMap()`, and this merge only writes that map, so those fields survive on the resulting draft. `Project.paymentMethod` is documented as null for drafts, and after the customer recommits the mark-paid flow passes `project.paymentMethod ?? 'cash'`, so a stale UPI/COD/bank-transfer value can be applied to a new payment; clear this payment metadata in the revert map and require it in the rules.
.\docs\reviews\codex-phase-6-r2.md:8019:  When reverting a paid or awaiting-verification project, existing `paymentMethod` and `customerVpa` are not cleared by `ProjectOperatorRevertPatch.toFirestoreMap()`, and this merge only writes that map, so those fields survive on the resulting draft. `Project.paymentMethod` is documented as null for drafts, and after the customer recommits the mark-paid flow passes `project.paymentMethod ?? 'cash'`, so a stale UPI/COD/bank-transfer value can be applied to a new payment; clear this payment metadata in the revert map and require it in the rules.
.\docs\reviews\codex-phase-5b-r1.md:867:607	                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r1.md:1330:33	//   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:95:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r1.md:99:+      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r1.md:159:+  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:161:+    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r1.md:220:+      test('applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)', () async {
.\docs\reviews\codex-phase-6-r1.md:222:+        // applyOperatorRevertPatch must live under the SAME shopId path
.\docs\reviews\codex-phase-6-r1.md:242:+        await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:244:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:286:+  // applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
.\docs\reviews\codex-phase-6-r1.md:296:+  group('applyOperatorRevertPatch', () {
.\docs\reviews\codex-phase-6-r1.md:312:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:314:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:346:+      await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:348:+        const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:374:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:376:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:401:+        () => repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:403:+          const ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:706:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r1.md:812:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r1.md:816:      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r1.md:879:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path packages\\lib_core\\lib\\src\\**\\*.dart -Pattern \"ProjectOperatorRevertPatch|class ProjectOperatorPatch|toFirestoreMap\" -Context 2,8" in C:\Alok\Business Projects\Almira-Project
.\docs\reviews\codex-phase-6-r1.md:923:`ProjectOperatorRevertPatch`
.\docs\reviews\codex-phase-6-r1.md:1068:> packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
.\docs\reviews\codex-phase-6-r1.md:1069:_$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r1.md:1070:> packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r1.md:1073:> packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r1.md:1075:> packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r1.md:1103:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1472:mixin _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r1.md:1109:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1476:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:1115:$ProjectOperatorRevertPatchCopyWith<ProjectOperatorRevertPatch>
.\docs\reviews\codex-phase-6-r1.md:1122:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r1.md:1124:$ProjectOperatorRevertPatchCopyWith(ProjectOperatorRevertPatch value,
.\docs\reviews\codex-phase-6-r1.md:1125:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1486:          $Res Function(ProjectOperatorRevertPatch) 
.\docs\reviews\codex-phase-6-r1.md:1127:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1487:      _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r1.md:1128:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1488:          ProjectOperatorRevertPatch>;
.\docs\reviews\codex-phase-6-r1.md:1134:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r1.md:1135:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:        $Val extends ProjectOperatorRevertPatch>
.\docs\reviews\codex-phase-6-r1.md:1137:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r1.md:1139:_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
.\docs\reviews\codex-phase-6-r1.md:1146:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:1159:_$$ProjectOperatorRevertPatchImplCopyWith<$Res>
.\docs\reviews\codex-phase-6-r1.md:1161:$ProjectOperatorRevertPatchCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r1.md:1162:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1528:  factory _$$ProjectOperatorRevertPatchImplCopyWith(
.\docs\reviews\codex-phase-6-r1.md:1163:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1529:          _$ProjectOperatorRevertPatchImpl value,
.\docs\reviews\codex-phase-6-r1.md:1165:Function(_$ProjectOperatorRevertPatchImpl) then) =
.\docs\reviews\codex-phase-6-r1.md:1167:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>;
.\docs\reviews\codex-phase-6-r1.md:1175:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>
.\docs\reviews\codex-phase-6-r1.md:1177:_$ProjectOperatorRevertPatchCopyWithImpl<$Res,
.\docs\reviews\codex-phase-6-r1.md:1178:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1540:        _$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r1.md:1180:_$$ProjectOperatorRevertPatchImplCopyWith<$Res> {
.\docs\reviews\codex-phase-6-r1.md:1181:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1542:  __$$ProjectOperatorRevertPatchImplCopyWithImpl(
.\docs\reviews\codex-phase-6-r1.md:1182:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1543:      _$ProjectOperatorRevertPatchImpl _value,
.\docs\reviews\codex-phase-6-r1.md:1184:Function(_$ProjectOperatorRevertPatchImpl) _then)
.\docs\reviews\codex-phase-6-r1.md:1187:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1547:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:1196:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1555:    return _then(_$ProjectOperatorRevertPatchImpl(
.\docs\reviews\codex-phase-6-r1.md:1209:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1570:class _$ProjectOperatorRevertPatchImpl extends 
.\docs\reviews\codex-phase-6-r1.md:1210:_ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r1.md:1211:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1571:  const _$ProjectOperatorRevertPatchImpl(
.\docs\reviews\codex-phase-6-r1.md:1224:'ProjectOperatorRevertPatch(revertedByUid: $revertedByUid, reason: $reason)';
.\docs\reviews\codex-phase-6-r1.md:1232:_$ProjectOperatorRevertPatchImpl &&
.\docs\reviews\codex-phase-6-r1.md:1245:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1598:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:1253:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r1.md:1255:__$$ProjectOperatorRevertPatchImplCopyWithImpl<
.\docs\reviews\codex-phase-6-r1.md:1256:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1605:          _$ProjectOperatorRevertPatchImpl>(this, 
.\docs\reviews\codex-phase-6-r1.md:1260:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1608:abstract class _ProjectOperatorRevertPatch extends 
.\docs\reviews\codex-phase-6-r1.md:1261:ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r1.md:1262:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1609:  const factory _ProjectOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:1265:_$ProjectOperatorRevertPatchImpl;
.\docs\reviews\codex-phase-6-r1.md:1266:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1612:  const _ProjectOperatorRevertPatch._() : super._();
.\docs\reviews\codex-phase-6-r1.md:1273:> packages\lib_core\lib\src\models\project_patch.freezed.dart:1619:  /// Create a copy of ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:1280:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
.\docs\reviews\codex-phase-6-r1.md:1355:ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:1429:  packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:1431:> packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r1.md:1564:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
.\docs\reviews\codex-phase-6-r1.md:1565:  const factory ProjectOperatorRevertPatch({
.\docs\reviews\codex-phase-6-r1.md:1568:  }) = _ProjectOperatorRevertPatch;
.\docs\reviews\codex-phase-6-r1.md:1570:  const ProjectOperatorRevertPatch._();
.\docs\reviews\codex-phase-6-r1.md:1634:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r1.md:1687:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r1.md:1925://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-6-r1.md:2213:  Future<void> applyOperatorRevertPatch(
.\docs\reviews\codex-phase-6-r1.md:2215:    ProjectOperatorRevertPatch patch,
.\docs\reviews\codex-phase-6-r1.md:3466:(ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r1.md:3743:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-6-r1.md:3932:CONTRIBUTING.md:41:- `ProjectOperatorRevertPatch` — the operator cross-partition mutation (committed → draft with 
.\docs\reviews\codex-phase-6-r1.md:3934:CONTRIBUTING.md:57:- `shopkeeper_app` imports **only** `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
.\docs\reviews\codex-phase-6-r1.md:3958:firestore.rules:671:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-6-r1.md:3962:firestore.rules:952:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.\docs\reviews\codex-phase-6-r1.md:3963:firestore.rules:956:      // operator using applyOperatorRevertPatch produces both the project
.\docs\reviews\codex-phase-6-r1.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 273771)
.\docs\reviews\codex-phase-5b-r3.md:1024: 621:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r3.md:2392:  33: //   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-5b-r3.md:23811:  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can revert committed project to draft (ProjectOperatorRevertPatch)
.\docs\reviews\codex-phase-5b-r3.md:26831:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:28:> - **Phase 6 step ordering:** Moved Step 6.9 (cross-tenant integrity shape test for `applyOperatorRevertPatch`) to BEFORE Step 6.8 (full verification run). Adding a new test then asserting "all tests pass" without first writing the test is incoherent. r3 reorders so the shape test is added first, then the full suite is run.
.\docs\reviews\codex-phase-5b-r3.md:26864:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:94:| 4 | Typed operator revert path | **6** | Defense-in-depth gap — `ProjectOperatorRevertPatch` typed class exists at `packages/lib_core/lib/src/models/project_patch.dart:330-358` with audit fields, but no `ProjectRepo.applyOperatorRevertPatch()` method exists. The operator allowlist in `firestore.rules:569-570` permits `revertedByUid` + `revertReason`, so a malicious operator could reach the REST API and write a state-revert with arbitrary timestamps **without** the typed class's null-everything-downstream discipline | `packages/lib_core/lib/src/repositories/project_repo.dart`, `packages/lib_core/test/repositories/project_repo_test.dart`, `firestore.rules` (operator branch — narrow the revert sub-branch), `tools/src/cross_tenant_integrity.test.ts` | No customer-app changes. No new revert UI surface in shopkeeper_app — the typed method is merely added; an actual "Revert" button is a future story. |
.\docs\reviews\codex-phase-5b-r3.md:26918:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:242:| 6 | `packages/lib_core/lib/src/repositories/project_repo.dart` | M | Add `applyOperatorRevertPatch` method + audit subcollection write. |
.\docs\reviews\codex-phase-5b-r3.md:27189:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:1049:    await repo.applyOperatorRevertPatch(
.\docs\reviews\codex-phase-5b-r3.md:27639:1986:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
.\docs\reviews\codex-phase-5b-r7.md:1547:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r7.md:2092: 644:                               // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r7.md:2924:                              // ProjectOperatorRevertPatch audit fields
.\docs\reviews\codex-phase-5b-r7.md:3387://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
.\docs\reviews\codex-phase-5b-r7.md:8884:  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can revert committed project to draft (ProjectOperatorRevertPatch)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem docs/reviews | Where-Object {$_.Name -like '"'*phase-6*'} | Select-Object Name,Length,LastWriteTime" in C:\Alok\Business Projects\Almira-Project
 succeeded in 461ms:

Name                               Length LastWriteTime      
----                               ------ -------------      
.phase-6-dart-cross-tenant.log       2962 5/1/2026 8:40:20 PM
.phase-6-dart-test.log             187289 5/1/2026 8:40:46 PM
.phase-6-full-rules.log            107246 5/1/2026 8:40:42 PM
.phase-6-r1-dart-cross-tenant.log    2962 5/1/2026 8:53:01 PM
.phase-6-r1-full-rules.log         110572 5/1/2026 8:53:12 PM
.phase-6-r1-revert-unit.log           760 5/1/2026 8:52:59 PM
.phase-6-r2-dart-cross-tenant.log    2962 5/1/2026 9:04:49 PM
.phase-6-r2-full-rules.log         111642 5/1/2026 9:05:05 PM
.phase-6-r2-revert-unit.log           876 5/1/2026 9:04:48 PM
.phase-6-r3-full-rules.log         113865 5/1/2026 9:28:32 PM
.phase-6-r3-unit-full.log            4473 5/1/2026 9:28:14 PM
.phase-6-r4-full-rules.log         113982 5/1/2026 9:39:47 PM
.phase-6-tdd-green.log                585 5/1/2026 8:36:19 PM
.phase-6-tdd-red.log                 4266 5/1/2026 8:35:32 PM
codex-phase-6-r1.md                549206 5/1/2026 8:50:50 PM
codex-phase-6-r2.md                570754 5/1/2026 9:02:26 PM
codex-phase-6-r3.md               1471463 5/1/2026 9:26:47 PM
codex-phase-6-r4.md                495186 5/1/2026 9:38:12 PM
codex-phase-6-r5.md                221452 5/1/2026 9:42:25 PM



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/.phase-6-r4-full-rules.log -Tail 40; Get-Content docs/reviews/.phase-6-r3-unit-full.log -Tail 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 417ms:
      âˆš Phase 6 â€” operator revert audit row update is denied (append-only) (77 ms)
      âˆš Phase 6 r3 (Codex r3 #2) â€” operator revert with null revertReason is denied (89 ms)
      âˆš Phase 6 r3 (Codex r3 #2) â€” operator revert with empty-string revertReason is denied (81 ms)
      âˆš Phase 6 r2 (Codex r2 #1) â€” operator revert leaving paymentMethod set is denied (83 ms)
      âˆš Phase 6 r1 (Codex r1 #1) â€” operator cannot revert a cancelled project (terminal state) (83 ms)
      âˆš Phase 6 r1 (Codex r1 #2) â€” audit row create with missing required field denied (69 ms)
      âˆš Phase 6 r1 (Codex r1 #2) â€” audit row create with auditId mismatch to path denied (52 ms)
      âˆš Phase 6 r4 (Codex r4 #1) â€” operator without yugmaAdmin claim CAN read audit row (55 ms)
      âˆš Phase 6 â€” audit row read by anonymous user is denied (101 ms)

PASS src/cross_tenant_storage.test.ts
  Storage rules â€” voice_notes
    âˆš shop_1 operator cannot upload voice note to shop_0 path (cross-tenant) (304 ms)
    âˆš customer (phone sign-in) cannot upload voice note (operator-only path) (47 ms)
    âˆš upload to deactivated shop is rejected (lifecycle freeze) (116 ms)
    âˆš upload with wrong content type is rejected (must be audio/*) (45 ms)
    âˆš same-shop operator can upload valid voice note (no false positive) (45 ms)
  Storage rules â€” branding
    âˆš shop_1 operator cannot upload branding to shop_0 path (cross-tenant) (37 ms)
    âˆš customer (phone sign-in) cannot upload branding (operator-only path) (33 ms)
    âˆš upload to deactivated shop is rejected (lifecycle freeze) (61 ms)
    âˆš upload with wrong content type is rejected (must be image/*) (40 ms)
    âˆš same-shop operator can upload valid branding image (no false positive) (60 ms)
  Storage rules â€” unauthenticated and catch-all
    âˆš unauthenticated upload is rejected (37 ms)
    âˆš path outside /shops/* is denied (33 ms)
    âˆš branding read is public (marketing site path) (48 ms)

Test Suites: 2 passed, 2 total
Tests:       196 passed, 196 total
Snapshots:   0 total
Time:        20.418 s
Ran all test suites.
[32m[1m+ [22m[39m Script exited successfully (code 0)
[36m[1mi  emulators:[22m[39m Shutting down emulators.
[36m[1mi  firestore:[22m[39m Stopping Firestore Emulator
[33m[1m! [22m[39m Firestore Emulator has exited upon receiving signal: SIGINT
[36m[1mi  storage:[22m[39m Stopping Storage Emulator
[36m[1mi  hub:[22m[39m Stopping emulator hub
[36m[1mi  logging:[22m[39m Stopping Logging Emulator
00:00 +7: applyCustomerPaymentPatch UPI claim transitions committed â†’ awaiting_verification
00:00 +8: applyCustomerPaymentPatch rejects UPI claim from non-committed state (e.g. paid already)
00:00 +9: applyCustomerPaymentPatch rejects UPI claim on draft Project
00:00 +10: applyCustomerCodPatch COD selection sets paymentMethod and does not advance state
00:00 +11: applyCustomerCodPatch COD selection rejects on non-committed state (e.g. draft)
00:00 +12: applyOperatorMarkPaidPatch committed â†’ paid sets state, paidAt, amountReceivedByShop, paymentMethod
00:00 +13: applyOperatorMarkPaidPatch awaiting_verification â†’ paid succeeds (operator confirms UPI/bank)
00:00 +14: applyOperatorMarkPaidPatch rejects mark-paid from draft state
00:00 +15: applyOperatorMarkPaidPatch rejects mark-paid from already-paid state
00:00 +16: applyOperatorMarkPaidPatch rejects unknown payment method
00:00 +17: applyOperatorMarkPaidPatch throws on non-existent project
00:00 +18: applyOperatorClosePatch paid â†’ closed sets closedAt and back-fills deliveredAt
00:00 +19: applyOperatorClosePatch delivering â†’ closed: repo does NOT overwrite deliveredAt when set
00:00 +20: applyOperatorClosePatch rejects close when Triple Zero violated
00:00 +21: applyOperatorClosePatch rejects close from committed state
00:00 +22: applyOperatorPatch runtime guards rejects state=paid via generic operator patch (use typed method)
00:00 +23: applyOperatorPatch runtime guards rejects state=closed via generic operator patch
00:00 +24: applyOperatorPatch runtime guards rejects amountReceivedByShop write via generic operator patch
00:00 +25: applyOperatorPatch runtime guards rejects paidAt write via generic operator patch
00:00 +26: applyOperatorPatch runtime guards rejects closedAt write via generic operator patch
00:00 +27: applyOperatorPatch runtime guards rejects paymentMethod write via generic operator patch
00:00 +28: applyOperatorPatch runtime guards allows state=delivering via generic operator patch (no guard)
00:00 +29: applyOperatorPatch runtime guards allows customer-info fields via generic operator patch (no guard)
00:00 +30: Phase 2 new methods createDraft stores document with correct fields
00:00 +31: Phase 2 new methods applyCustomerDraftLineItemPatch updates lineItems and totalAmount on draft
00:00 +32: Phase 2 new methods applyCustomerDraftLineItemPatch throws on non-draft (committed)
00:00 +33: Phase 2 new methods applyCustomerDraftLineItemPatch throws on non-draft (paid)
00:00 +34: Phase 2 new methods deleteDraft removes a draft project
00:00 +35: Phase 2 new methods deleteDraft throws on non-draft (committed)
00:00 +36: Phase 2 new methods deleteDraft throws on non-draft (delivering)
00:00 +37: Phase 2 new methods applyCustomerPriceAcceptancePatch updates finalPrice, totalAmount, and state
00:00 +38: Phase 2 new methods applyCustomerPriceAcceptancePatch throws when line item not found
00:00 +39: Phase 2 new methods applyCustomerPriceAcceptancePatch throws on non-draft/negotiating state
00:00 +40: applyOperatorRevertPatch reverts a paid project to draft, nulling all downstream timestamps
00:00 +41: applyOperatorRevertPatch r2 (Codex r2 #1) clears paymentMethod and customerVpa on revert (paid â†’ draft)
00:00 +42: applyOperatorRevertPatch writes audit row to /system/project_reverts/history/* in same transaction
00:00 +43: applyOperatorRevertPatch throws ProjectRepoException("not-found") when project does not exist
00:00 +44: applyOperatorRevertPatch throws ProjectRepoException("invalid-state-transition") when project is already in draft
00:00 +45: applyOperatorRevertPatch r1 (Codex Phase 6 r1 #1) throws ProjectRepoException("invalid-state-transition") when project is cancelled (terminal state, not revertable)
00:00 +46: All tests passed!

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages/lib_core/lib/src/models/project_patch.dart | ForEach-Object { if($i -le 380){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
   1: // =============================================================================
   2: // Project patches â€” the three partition-scoped patch types for Project writes.
   3: //
   4: // This file is the compile-time enforcement of PRD Standing Rule 11 and
   5: // SAD v1.0.4 Â§9 field-partition discipline.
   6: //
   7: // **Critical design note â€” why three SEPARATE classes, not one sealed union:**
   8: //
   9: // If these were variants of a single sealed `ProjectPatch` class, a customer_app
  10: // import of `ProjectPatch` would let the compiler accept `ProjectPatch.operator(...)`
  11: // calls â€” which is exactly the bug we're trying to prevent. By making them three
  12: // independent classes, the Dart import graph becomes the enforcement mechanism:
  13: //
  14: //   - `customer_app` imports ONLY `ProjectCustomerPatch` + `ProjectCustomerCancelPatch`
  15: //   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
  16: //   - Cloud Functions import ONLY `ProjectSystemPatch`
  17: //
  18: // Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI
  19: // (PRD I6.12 AC #3) and by the negative compilation test at
  20: // `test/fails_to_compile/customer_app_constructs_operator_patch.dart`.
  21: //
  22: // The `ChatThread` and `UdhaarLedger` patches in `chat_thread_patch.dart` and
  23: // `udhaar_ledger_patch.dart` follow the identical pattern.
  24: // =============================================================================
  25: 
  26: import 'package:freezed_annotation/freezed_annotation.dart';
  27: 
  28: import 'line_item.dart';
  29: import 'project.dart';
  30: 
  31: part 'project_patch.freezed.dart';
  32: 
  33: // -----------------------------------------------------------------------------
  34: // Customer-owned patches
  35: // -----------------------------------------------------------------------------
  36: 
  37: /// Fields the customer_app is allowed to mutate on a Project document.
  38: ///
  39: /// Partition per SAD Â§9 v1.0.4: customer-owned = `occasion` (at creation only),
  40: /// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
  41: /// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
  42: @freezed
  43: class ProjectCustomerPatch with _$ProjectCustomerPatch {
  44:   const factory ProjectCustomerPatch({
  45:     /// Write-once at Project creation. Attempting to change after the Project
  46:     /// is no longer in `draft` state is rejected by the security rule.
  47:     String? occasion,
  48: 
  49:     /// Reset to 0 by customer on project open. Monotonic â€” cannot increase
  50:     /// from customer side (the incrementing happens via new-message Cloud
  51:     /// Function writing to the operator's unread field, not the customer's).
  52:     int? unreadCountForCustomer,
  53:   }) = _ProjectCustomerPatch;
  54: 
  55:   const ProjectCustomerPatch._();
  56: 
  57:   /// Converts to a Firestore-ready map with only the non-null fields set.
  58:   Map<String, Object?> toFirestoreMap() {
  59:     final out = <String, Object?>{};
  60:     if (occasion != null) out['occasion'] = occasion;
  61:     if (unreadCountForCustomer != null) {
  62:       out['unreadCountForCustomer'] = unreadCountForCustomer;
  63:     }
  64:     return out;
  65:   }
  66: }
  67: 
  68: /// The one cross-partition customer mutation: cancelling a draft Project.
  69: /// Gated by a security rule that checks `resource.data.state == 'draft'`
  70: /// (PRD I6.12 edge case #1). If the Project has advanced past draft, this
  71: /// patch is rejected at the rule layer.
  72: @freezed
  73: class ProjectCustomerCancelPatch with _$ProjectCustomerCancelPatch {
  74:   const factory ProjectCustomerCancelPatch({
  75:     @Default(ProjectState.cancelled) ProjectState state,
  76:   }) = _ProjectCustomerCancelPatch;
  77: 
  78:   const ProjectCustomerCancelPatch._();
  79: 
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
 131: /// The third cross-partition customer mutation: recording a UPI payment claim.
 132: ///
 133: /// **Phase 3 (2026-04-30):** customer self-attestation cannot move a project to
 134: /// `paid` without an operator confirmation or a verified PSP webhook (future).
 135: /// The claim parks the project in `awaiting_verification`; the operator then
 136: /// verifies and runs `applyOperatorMarkPaidPatch` to advance to `paid`.
 137: ///
 138: /// Security rule gate (D.2 branch (3)): source state == 'committed', target
 139: /// state == 'awaiting_verification', paymentMethod âˆˆ {upi, bank_transfer},
 140: /// affectedKeys âŠ† {state, paymentMethod, customerVpa, updatedAt}.
 141: @freezed
 142: class ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {
 143:   const factory ProjectCustomerPaymentPatch({
 144:     /// UPI VPA the customer used (captured from the UPI intent return).
 145:     String? customerVpa,
 146:   }) = _ProjectCustomerPaymentPatch;
 147: 
 148:   const ProjectCustomerPaymentPatch._();
 149: 
 150:   Map<String, Object?> toFirestoreMap() {
 151:     // Phase 3: customer self-attestation parks at awaiting_verification.
 152:     // Operator's typed mark-paid is the only path to `paid`.
 153:     return <String, Object?>{
 154:       'state': 'awaiting_verification',
 155:       'paymentMethod': 'upi',
 156:       if (customerVpa != null) 'customerVpa': customerVpa,
 157:     };
 158:   }
 159: }
 160: 
 161: /// Customer self-tags COD on a committed project.
 162: ///
 163: /// **Phase 3 (2026-04-30):** COD is a payment-method tag only â€” state stays
 164: /// `committed`. The project sits in the operator's queue with a "à¤¨à¤•à¤¦ â€”
 165: /// à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤ªà¤°" badge; the operator marks paid (and increments
 166: /// amountReceivedByShop) when cash is collected at handoff via
 167: /// `applyOperatorMarkPaidPatch`.
 168: ///
 169: /// Security rule gate (D.1 same-state COD branch): source state == 'committed',
 170: /// target state == 'committed', paymentMethod == 'cod', affectedKeys âŠ†
 171: /// {paymentMethod, updatedAt}.
 172: @freezed
 173: class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {
 174:   const factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;
 175: 
 176:   const ProjectCustomerCodPatch._();
 177: 
 178:   Map<String, Object?> toFirestoreMap() {
 179:     // Phase 3: paymentMethod-only; no state change.
 180:     return <String, Object?>{
 181:       'paymentMethod': 'cod',
 182:     };
 183:   }
 184: }
 185: 
 186: /// The fifth cross-partition customer mutation: self-reporting bank transfer.
 187: ///
 188: /// PRD C3.7 â€” committed â†’ awaiting_verification transition. The shopkeeper
 189: /// must manually verify the transfer and move to `paid`.
 190: /// Security rule gate: `state == 'committed' &&
 191: /// request.auth.uid == resource.data.customerUid`.
 192: @freezed
 193: class ProjectCustomerBankTransferPatch with _$ProjectCustomerBankTransferPatch {
 194:   const factory ProjectCustomerBankTransferPatch() =
 195:       _ProjectCustomerBankTransferPatch;
 196: 
 197:   const ProjectCustomerBankTransferPatch._();
 198: 
 199:   Map<String, Object?> toFirestoreMap() {
 200:     return <String, Object?>{
 201:       'state': 'awaiting_verification',
 202:       'paymentMethod': 'bank_transfer',
 203:     };
 204:   }
 205: }
 206: 
 207: // -----------------------------------------------------------------------------
 208: // Operator-owned patches
 209: // -----------------------------------------------------------------------------
 210: 
 211: /// Fields the shopkeeper_app is allowed to mutate on a Project document.
 212: ///
 213: /// Partition per SAD Â§9 v1.0.4. Includes the Triple Zero invariant field
 214: /// `amountReceivedByShop` which customer code paths MUST NOT write.
 215: @freezed
 216: class ProjectOperatorPatch with _$ProjectOperatorPatch {
 217:   const factory ProjectOperatorPatch({
 218:     ProjectState? state,
 219:     int? totalAmount,
 220: 
 221:     /// Triple Zero invariant â€” at `paid` state, must equal `totalAmount`.
 222:     /// CI cross-tenant integrity test verifies this invariant every PR.
 223:     int? amountReceivedByShop,
 224:     List<LineItem>? lineItems,
 225:     DateTime? committedAt,
 226:     DateTime? paidAt,
 227:     DateTime? deliveredAt,
 228:     DateTime? closedAt,
 229:     String? customerDisplayName,
 230:     String? customerPhone,
 231:     String? customerVpa,
 232:     String? decisionCircleId,
 233:     String? paymentMethod,
 234:     String? udhaarLedgerId,
 235:     int? unreadCountForShopkeeper,
 236:   }) = _ProjectOperatorPatch;
 237: 
 238:   const ProjectOperatorPatch._();
 239: 
 240:   Map<String, Object?> toFirestoreMap() {
 241:     final out = <String, Object?>{};
 242:     if (state != null) out['state'] = state!.name;
 243:     if (totalAmount != null) out['totalAmount'] = totalAmount;
 244:     if (amountReceivedByShop != null) {
 245:       out['amountReceivedByShop'] = amountReceivedByShop;
 246:     }
 247:     if (lineItems != null) {
 248:       out['lineItems'] = lineItems!.map((e) => e.toJson()).toList();
 249:     }
 250:     if (committedAt != null) out['committedAt'] = committedAt;
 251:     if (paidAt != null) out['paidAt'] = paidAt;
 252:     if (deliveredAt != null) out['deliveredAt'] = deliveredAt;
 253:     if (closedAt != null) out['closedAt'] = closedAt;
 254:     if (customerDisplayName != null) {
 255:       out['customerDisplayName'] = customerDisplayName;
 256:     }
 257:     if (customerPhone != null) out['customerPhone'] = customerPhone;
 258:     if (customerVpa != null) out['customerVpa'] = customerVpa;
 259:     if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;
 260:     if (paymentMethod != null) out['paymentMethod'] = paymentMethod;
 261:     if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
 262:     if (unreadCountForShopkeeper != null) {
 263:       out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
 264:     }
 265:     return out;
 266:   }
 267: }
 268: 
 269: /// Operator's typed payment confirmation. Per Phase 3 (2026-04-30), this is
 270: /// the ONLY repo path that can move a project to `paid`. The repo transaction:
 271: ///   1. Asserts state âˆˆ {committed, awaiting_verification}
 272: ///   2. Asserts paymentMethod âˆˆ {cash, upi, cod, bank_transfer}
 273: ///   3. Reads totalAmount from server snapshot
 274: ///   4. Writes state=paid, amountReceivedByShop=totalAmount, paidAt=server,
 275: ///      paymentMethod=arg in one atomic write.
 276: ///
 277: /// Triple Zero invariant becomes non-trivial: the field flips from 0 to
 278: /// totalAmount only at this moment, and only by an authenticated operator.
 279: @freezed
 280: class ProjectOperatorMarkPaidPatch with _$ProjectOperatorMarkPaidPatch {
 281:   const factory ProjectOperatorMarkPaidPatch({
 282:     /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
 283:     required String paymentMethod,
 284:   }) = _ProjectOperatorMarkPaidPatch;
 285: 
 286:   const ProjectOperatorMarkPaidPatch._();
 287: 
 288:   static const _allowedMethods = {'cash', 'upi', 'cod', 'bank_transfer'};
 289: 
 290:   bool get hasValidMethod => _allowedMethods.contains(paymentMethod);
 291: 
 292:   /// The repo supplies `totalAmount` from the server snapshot â€” never the
 293:   /// client. Mirrors the commit patch's totalAmount-from-snapshot pattern.
 294:   Map<String, Object?> toFirestoreMap({
 295:     required int totalAmount,
 296:   }) {
 297:     return <String, Object?>{
 298:       'state': 'paid',
 299:       'amountReceivedByShop': totalAmount,
 300:       'paymentMethod': paymentMethod,
 301:     };
 302:   }
 303: }
 304: 
 305: /// Operator's typed close patch. Phase 3: re-asserts the Triple Zero
 306: /// invariant transactionally before writing closedAt. Replaces the generic
 307: /// applyOperatorPatch(state: closed) callsite.
 308: @freezed
 309: class ProjectOperatorClosePatch with _$ProjectOperatorClosePatch {
 310:   const factory ProjectOperatorClosePatch() = _ProjectOperatorClosePatch;
 311: 
 312:   const ProjectOperatorClosePatch._();
 313: 
 314:   Map<String, Object?> toFirestoreMap() => <String, Object?>{
 315:         'state': 'closed',
 316:       };
 317: }
 318: 
 319: /// Operator cross-partition mutation: reverting a committed Project back to
 320: /// `draft` (PRD I6.12 edge case #2). Writes an audit log entry to
 321: /// `shops/{shopId}/audit/{eventId}` as part of the same transaction.
 322: ///
 323: /// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALL
 324: /// downstream state timestamps AND the Triple Zero invariant field must
 325: /// be nulled when reverting, otherwise a Project that was paid/delivered/
 326: /// closed and then reverted to draft would carry stale timestamps from
 327: /// its prior state machine path. The security rule at Â§6 enforces
 328: /// `state == 'draft'` â†’ `paidAt == null AND deliveredAt == null AND
 329: /// closedAt == null AND amountReceivedByShop == 0`.
 330: @freezed
 331: class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
 332:   const factory ProjectOperatorRevertPatch({
 333:     required String revertedByUid,
 334:     required String reason,
 335:   }) = _ProjectOperatorRevertPatch;
 336: 
 337:   const ProjectOperatorRevertPatch._();
 338: 
 339:   Map<String, Object?> toFirestoreMap() => <String, Object?>{
 340:         'state': 'draft',
 341:         // Null every downstream timestamp â€” the revert returns the Project
 342:         // to the draft state machine root, so any paidAt/deliveredAt/
 343:         // closedAt recorded under the committed subtree is now invalid.
 344:         'committedAt': null,
 345:         'paidAt': null,
 346:         'deliveredAt': null,
 347:         'closedAt': null,
 348:         // Reset the Triple Zero invariant field. A paid Project reverted
 349:         // to draft must not carry a non-zero amountReceivedByShop because
 350:         // the `paid` state is no longer reachable from `draft` without
 351:         // going through C3.5 UPI payment flow again.
 352:         'amountReceivedByShop': 0,
 353:         // Phase 6 r2 (Codex r2 #1): null the customer-payment metadata too.
 354:         // Without this, a paid project reverted to draft retains
 355:         // paymentMethod ('upi'/'cod'/'bank_transfer') and customerVpa, and
 356:         // when the customer re-commits the mark-paid flow falls back via
 357:         // `project.paymentMethod ?? 'cash'` â€” applying a stale method to
 358:         // a new payment. paymentMethod is documented as null for drafts.
 359:         'paymentMethod': null,
 360:         'customerVpa': null,
 361:         // Audit trail â€” who reverted and why (written alongside the
 362:         // transaction that modifies the Project doc).
 363:         'revertedByUid': revertedByUid,
 364:         'revertReason': reason,
 365:       };
 366: }
 367: 
 368: // -----------------------------------------------------------------------------
 369: // System-owned patches (Cloud Functions only)
 370: // -----------------------------------------------------------------------------
 371: 
 372: /// Fields only Cloud Functions are allowed to mutate on a Project document.
 373: /// All three fields maintain monotonic invariants â€” `lastMessageAt` uses
 374: /// `FieldValue.serverTimestamp()` + transactional get per SAD Â§9 invariant #3.
 375: @freezed
 376: class ProjectSystemPatch with _$ProjectSystemPatch {
 377:   const factory ProjectSystemPatch({
 378:     String? lastMessagePreview,
 379:     DateTime? lastMessageAt,
 380:     DateTime? updatedAt,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-6-r5.md -Tail 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 387ms:
 304: 
 305: /// Operator's typed close patch. Phase 3: re-asserts the Triple Zero
 306: /// invariant transactionally before writing closedAt. Replaces the generic
 307: /// applyOperatorPatch(state: closed) callsite.
 308: @freezed
 309: class ProjectOperatorClosePatch with _$ProjectOperatorClosePatch {
 310:   const factory ProjectOperatorClosePatch() = _ProjectOperatorClosePatch;
 311: 
 312:   const ProjectOperatorClosePatch._();
 313: 
 314:   Map<String, Object?> toFirestoreMap() => <String, Object?>{
 315:         'state': 'closed',
 316:       };
 317: }
 318: 
 319: /// Operator cross-partition mutation: reverting a committed Project back to
 320: /// `draft` (PRD I6.12 edge case #2). Writes an audit log entry to
 321: /// `shops/{shopId}/audit/{eventId}` as part of the same transaction.
 322: ///
 323: /// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALL
 324: /// downstream state timestamps AND the Triple Zero invariant field must
 325: /// be nulled when reverting, otherwise a Project that was paid/delivered/
 326: /// closed and then reverted to draft would carry stale timestamps from
 327: /// its prior state machine path. The security rule at Ã‚Â§6 enforces
 328: /// `state == 'draft'` Ã¢â€ â€™ `paidAt == null AND deliveredAt == null AND
 329: /// closedAt == null AND amountReceivedByShop == 0`.
 330: @freezed
 331: class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
 332:   const factory ProjectOperatorRevertPatch({
 333:     required String revertedByUid,
 334:     required String reason,
 335:   }) = _ProjectOperatorRevertPatch;
 336: 
 337:   const ProjectOperatorRevertPatch._();
 338: 
 339:   Map<String, Object?> toFirestoreMap() => <String, Object?>{
 340:         'state': 'draft',
 341:         // Null every downstream timestamp Ã¢â‚¬â€ the revert returns the Project
 342:         // to the draft state machine root, so any paidAt/deliveredAt/
 343:         // closedAt recorded under the committed subtree is now invalid.
 344:         'committedAt': null,
 345:         'paidAt': null,
 346:         'deliveredAt': null,
 347:         'closedAt': null,
 348:         // Reset the Triple Zero invariant field. A paid Project reverted
 349:         // to draft must not carry a non-zero amountReceivedByShop because
 350:         // the `paid` state is no longer reachable from `draft` without
 351:         // going through C3.5 UPI payment flow again.
 352:         'amountReceivedByShop': 0,
 353:         // Phase 6 r2 (Codex r2 #1): null the customer-payment metadata too.
 354:         // Without this, a paid project reverted to draft retains
 355:         // paymentMethod ('upi'/'cod'/'bank_transfer') and customerVpa, and
 356:         // when the customer re-commits the mark-paid flow falls back via
 357:         // `project.paymentMethod ?? 'cash'` Ã¢â‚¬â€ applying a stale method to
 358:         // a new payment. paymentMethod is documented as null for drafts.
 359:         'paymentMethod': null,
 360:         'customerVpa': null,
 361:         // Audit trail Ã¢â‚¬â€ who reverted and why (written alongside the
 362:         // transaction that modifies the Project doc).
 363:         'revertedByUid': revertedByUid,
 364:         'revertReason': reason,
 365:       };
 366: }
 367: 
 368: // -----------------------------------------------------------------------------
 369: // System-owned patches (Cloud Functions only)
 370: // -----------------------------------------------------------------------------
 371: 
 372: /// Fields only Cloud Functions are allowed to mutate on a Project document.
 373: /// All three fields maintain monotonic invariants Ã¢â‚¬â€ `lastMessageAt` uses
 374: /// `FieldValue.serverTimestamp()` + transactional get per SAD Ã‚Â§9 invariant #3.
 375: @freezed
 376: class ProjectSystemPatch with _$ProjectSystemPatch {
 377:   const factory ProjectSystemPatch({
 378:     String? lastMessagePreview,
 379:     DateTime? lastMessageAt,
 380:     DateTime? updatedAt,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-6-r5.md -Tail 80' in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content docs/reviews/codex-phase-6-r5.md -TotalCount 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 404ms:
OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de658-213a-7c91-9f9f-c0b43582962e
--------
user
changes against 'enterprise-hardening/phase-5b'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 4a928454801d4cabb0df9c1ca4513d50451768f9; git diff --name-status 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
 .remember/remember.md                              |  14 +
 firestore.rules                                    | 124 +++++++-
 .../lib_core/lib/src/models/project_patch.dart     |   8 +
 .../lib/src/repositories/project_repo.dart         |  87 +++++-
 .../lib_core/test/cross_tenant_integrity_test.dart |  56 ++++
 .../test/repositories/project_repo_test.dart       | 245 ++++++++++++++-
 snap_now2.png                                      | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts           | 335 +++++++++++++++++++++
 8 files changed, 849 insertions(+), 20 deletions(-)
M	.remember/remember.md
M	firestore.rules
M	packages/lib_core/lib/src/models/project_patch.dart
M	packages/lib_core/lib/src/repositories/project_repo.dart
M	packages/lib_core/test/cross_tenant_integrity_test.dart
M	packages/lib_core/test/repositories/project_repo_test.dart
M	snap_now2.png
M	tools/src/cross_tenant_integrity.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=80 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules packages/lib_core/lib/src/models/project_patch.dart packages/lib_core/lib/src/repositories/project_repo.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:
diff --git a/firestore.rules b/firestore.rules
index e2aa9d6..0c98707 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -64,162 +64,171 @@ service cloud.firestore {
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-6-r5.md -Pattern '\"findings\"|overall_correctness|\\[P' -Context 0,3 | Select-Object -First 20 | ForEach-Object { "'$_.Line; $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 450ms:
+  /// Throws [ProjectRepoException] with codes:
+  ///   - 'not-found': project does not exist
+  ///   - 'invalid-state-transition': source state is already draft
+  Future<void> applyOperatorRevertPatch(
   /// Throws [ProjectRepoException] if the precondition fails.
   Future<void> applyCustomerCommitPatch(
     String projectId,
     ProjectCustomerCommitPatch patch,
+  /// Throws [ProjectRepoException] with codes:
+  ///   - 'not-found': project does not exist
+  ///   - 'invalid-state-transition': source state is already draft
+  Future<void> applyOperatorRevertPatch(
   /// Throws [ProjectRepoException] if the precondition fails.
   Future<void> applyCustomerCommitPatch(
     String projectId,
     ProjectCustomerCommitPatch patch,
 314:   /// Throws [ProjectRepoException] with codes:
 315:   ///   - 'not-found': project does not exist
 316:   ///   - 'invalid-state-transition': source state is already draft
 317:   Future<void> applyOperatorRevertPatch(
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-6-r5.md -Pattern '\"findings\"|overall_correctness|\\[P' -Context 0,3 | Select-Object -First 20 | ForEach-Object { "'$_.Line; $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --no-ext-diff --unified=20 4a928454801d4cabb0df9c1ca4513d50451768f9 -- .remember/remember.md' in C:\Alok\Business Projects\Almira-Project
 succeeded in 382ms:
diff --git a/.remember/remember.md b/.remember/remember.md
index 2358bf5..68f5fb1 100644
--- a/.remember/remember.md
+++ b/.remember/remember.md
@@ -1,15 +1,29 @@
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
 CI green on commit `14e63da` (WS6 format). Flutter CI ✅ + Cross-tenant ✅. WS1-WS6 + WS5.1-5.9 all complete. Two plans: `modular-shimmying-deer.md` and `shiny-swimming-kitten.md`.
 
 ## Next
 1. **WS9** — shop #2 pilot (3-5d + 7d soak): run provisionNewShop against staging, smoke test deep link on 5-device matrix, cross-tenant 3-way isolation, 7-day soak. Requires the 4 ops steps first.
 2. **WS7** — 3 missing runbooks: shop_provisioning.md, shop_deactivation_full_lifecycle.md, per_shop_cost_anomaly_response.md. Optional before WS9. ~2.5d. See shiny-swimming-kitten WS7.
 3. **WS8** — Mary's enterprise-posture.md (7-axis posture-with-trigger-events). ~1.5-2d. See shiny-swimming-kitten WS8. Alok writes in Mary's persona.
 
 ## Context
 - Repo: https://github.com/aloktiwarigit/sunil_trading_comp (public, CI green)
 - 4 ops steps still blocking WS9: JOIN_TOKEN_HMAC_SECRET, App Check Console, GitHub branch protection, DPDP 30d ratification.
 - WS6 shipped: per-shop Crashlytics/Analytics tagging, per-shop SMS quota counter + graduated response, aggregateCostAttribution CF + Firestore rule. 64 Node + 344 Dart tests green.
 - Gate of No Return: WS5.1-5.9 ✅, WS1 ✅, WS2 ✅, WS3 ✅, WS4 ✅, WS6 ✅. WS7+WS8 docs-only. WS9 needs ops steps.
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/shop_id_provider.dart | %{$_}' in C:\Alok\Business Projects\Almira-Project
 succeeded in 420ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/lib_core.dart | Select-String -Pattern "project_patch|ProjectRepo|models" -Context 0,0' in C:\Alok\Business Projects\Almira-Project
 succeeded in 488ms:

///   - Freezed data models (Shop, Project, etc.) with partition discipline
/// classes directly from `src/models/project_patch.dart` with `show` clauses
/// `tools/audit_project_patch_imports.sh` CI script enforces this.
// ---------- Models ----------
export 'src/models/shop.dart';
export 'src/models/customer.dart';
export 'src/models/line_item.dart';
export 'src/models/project.dart';
export 'src/models/chat_thread.dart';
export 'src/models/message.dart';
export 'src/models/decision_circle.dart';
export 'src/models/udhaar_ledger.dart';
export 'src/models/customer_memory.dart';
export 'src/models/operator.dart';
export 'src/models/inventory_sku.dart';
export 'src/models/curated_shortlist.dart';
export 'src/models/voice_note.dart';
export 'src/models/project_patch.dart';
export 'src/models/chat_thread_patch.dart';
export 'src/models/udhaar_ledger_patch.dart';



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/lib_core.dart | Select-String -Pattern "repository|repo|ProjectRepo" -Context 0,5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 457ms:

> ///   - Firestore repositories (partition-scoped write methods only)
  ///   - Theme + locale + feature flags
  ///   - Firebase client wrapper + shopId provider
  ///
  /// **Partition import discipline (PRD Standing Rule 11 + I6.12):**
  /// This barrel file re-exports ALL patch classes for convenience in tests
> // ---------- Repositories ----------
> export 'src/repositories/shop_repo.dart';
> export 'src/repositories/project_repo.dart';
> export 'src/repositories/chat_thread_repo.dart';
> export 'src/repositories/udhaar_ledger_repo.dart';
> export 'src/repositories/customer_repo.dart';
> export 'src/repositories/customer_memory_repo.dart';
> export 'src/repositories/operator_repo.dart';
> export 'src/repositories/inventory_sku_repo.dart';
> export 'src/repositories/curated_shortlist_repo.dart';
> export 'src/repositories/voice_note_repo.dart';
  
  // ---------- Components (Phase 2.1 â€” widget library) ----------
  export 'src/components/bharosa_landing/bharosa_landing_barrel.dart';
  export 'src/components/voice_note_player.dart';
  export 'src/components/browse/browse_barrel.dart';
> // ---------- Services (orchestration over adapters + repositories) ----------
  export 'src/services/phone_upgrade_coordinator.dart';
  export 'src/services/read_budget_meter.dart';
  export 'src/services/session_bootstrap.dart';
  export 'src/services/tenant_resolver.dart';
  export 'src/services/upi_intent_builder.dart';



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"ProjectState\\.draft|state:\\s*ProjectState\\.draft|state.*draft|applyOperatorPatch\\(\" -n apps packages | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 437ms:
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:40:      expect(isMarkPaidVisibleFor(ProjectState.draft), isFalse);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:97:      expect(isMarkDeliveredVisibleFor(ProjectState.draft), isFalse);
packages\lib_core\test\repositories\project_repo_test.dart:40:    String state = 'draft',
packages\lib_core\test\repositories\project_repo_test.dart:377:    test('COD selection rejects on non-committed state (e.g. draft)', () async {
packages\lib_core\test\repositories\project_repo_test.dart:384:        'state': 'draft',
packages\lib_core\test\repositories\project_repo_test.dart:462:      final projectId = await seedProject(state: 'draft');
packages\lib_core\test\repositories\project_repo_test.dart:648:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:663:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:679:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:694:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:709:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:724:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:739:      await repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:750:      await repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:792:      expect(data['state'], equals('draft'));
packages\lib_core\test\repositories\project_repo_test.dart:915:        'state': 'draft',
packages\lib_core\test\repositories\project_repo_test.dart:943:        'state': 'draft',
packages\lib_core\test\repositories\project_repo_test.dart:981:  // Reverts any reachable post-draft state back to draft, nulling every
packages\lib_core\test\repositories\project_repo_test.dart:1015:      expect(data['state'], 'draft');
packages\lib_core\test\repositories\project_repo_test.dart:1122:        'throws ProjectRepoException("invalid-state-transition") when project is already in draft',
packages\lib_core\test\repositories\project_repo_test.dart:1128:        'state': 'draft',
packages\lib_core\test\cross_tenant_integrity_test.dart:361:          'state': 'draft',
packages\lib_core\test\cross_tenant_integrity_test.dart:385:        expect(snap.data()!['state'], equals('draft'));
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:170:  Future<void> applyOperatorPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:12://   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   — shopkeeper_app
packages\lib_core\lib\src\repositories\project_repo.dart:18://      Gated by a security rule on `resource.data.state == 'draft'`.
packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> applyOperatorPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:165:          'applyOperatorPatch(projectId=$projectId) with empty patch — skipping');
packages\lib_core\lib\src\repositories\project_repo.dart:247:  /// the generic applyOperatorPatch(state: closed) callsite.
packages\lib_core\lib\src\repositories\project_repo.dart:295:  /// Operator's typed revert: any reachable post-draft state → draft.
packages\lib_core\lib\src\repositories\project_repo.dart:316:  ///   - 'invalid-state-transition': source state is already draft
packages\lib_core\lib\src\repositories\project_repo.dart:341:      // is the target state; reverting from draft is a no-op.
packages\lib_core\lib\src\repositories\project_repo.dart:473:  /// transition. Security rules enforce `state in ['draft', 'negotiating']
packages\lib_core\lib\src\repositories\project_repo.dart:478:  ///   2. Asserts state is 'draft' or 'negotiating'
packages\lib_core\lib\src\repositories\project_repo.dart:563:      'state': 'draft',
packages\lib_core\lib\src\repositories\project_repo.dart:580:  /// Transaction-backed: verifies the document exists and state == 'draft'
packages\lib_core\lib\src\repositories\project_repo.dart:613:  /// Deletes a draft Project (state must be 'draft').
packages\lib_core\lib\src\repositories\project_repo.dart:615:  /// Transaction-backed: verifies the document exists and state == 'draft'
packages\lib_core\lib\src\repositories\project_repo.dart:638:  /// Transaction: reads the project, verifies state is draft or negotiating,
packages\lib_core\lib\src\repositories\project_repo.dart:700:  /// security rule checking `resource.data.state == 'draft'`. Runs in a
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:57:          'state': 'draft',
packages\lib_core\test\adapters\comms_channel_whatsapp_test.dart:176:            'state': 'draft',
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:292:                      await repo.applyOperatorPatch(
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:463:    await repo.applyOperatorPatch(
apps\customer_app\test\features\project\draft_controller_test.dart:339:    state: ProjectState.draft,
packages\lib_core\lib\src\adapters\auth_provider.dart:189:///   3. Run any state migration (Decision Circle / Project draft / chat
packages\lib_core\lib\src\models\project_patch.dart:69:/// Gated by a security rule that checks `resource.data.state == 'draft'`
packages\lib_core\lib\src\models\project_patch.dart:91:/// Security rule gate: `state in ['draft', 'negotiating'] &&
packages\lib_core\lib\src\models\project_patch.dart:307:/// applyOperatorPatch(state: closed) callsite.
packages\lib_core\lib\src\models\project_patch.dart:328:/// `state == 'draft'` → `paidAt == null AND deliveredAt == null AND
packages\lib_core\lib\src\models\project_patch.dart:340:        'state': 'draft',
packages\lib_core\lib\src\models\project_patch.dart:350:        // the `paid` state is no longer reachable from `draft` without
packages\lib_core\lib\src\models\project.dart:83:    @Default(ProjectState.draft) ProjectState state,
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:262:      ProjectState.draft => 'Draft',
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await projectRepo.applyOperatorPatch(
apps\customer_app\lib\features\orders\order_list_screen.dart:223:        ProjectState.draft => strings.stateBadgeDraft,
apps\customer_app\lib\features\project\draft_controller.dart:8://          with state="draft"
apps\customer_app\lib\features\project\draft_controller.dart:89:          .where('state', isEqualTo: 'draft')
apps\customer_app\lib\features\project\draft_controller.dart:282:      'state': 'draft',
apps\customer_app\lib\features\project\draft_controller.dart:331:      state: ProjectState.draft,
apps\customer_app\lib\features\project\draft_controller.dart:348:    // allow customer writes to lineItems when state == 'draft'. We write
apps\customer_app\lib\features\project\draft_controller.dart:376:  /// removed. The security rule allows customer delete when state == 'draft'.
apps\customer_app\lib\features\project\commit_controller.dart:8://   AC #1: Prominent commit button when state is draft/negotiating
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:222:            p.state != ProjectState.draft && p.state != ProjectState.cancelled)
apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:232:            p.state != ProjectState.draft &&
apps\customer_app\lib\features\chat\chat_controller.dart:249:  /// allow customer writes to these fields when state in ['draft', 'negotiating'].

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=700; Get-Content apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart | Select-Object -Skip 700 -First 80 | ForEach-Object { '"'{0,4}: {1}' -f "'$i, $_; $i++ }; $i=440; Get-Content apps/shopkeeper_app/lib/features/udhaar/udhaar_detail_screen.dart | Select-Object -Skip 440 -First 50 | ForEach-Object { '"'{0,4}: {1}' -f "'$i, $_; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 455ms:
 700:     Project project,
 701:     AppStrings strings,
 702:   ) {
 703:     showDialog<void>(
 704:       context: context,
 705:       builder: (ctx) => AlertDialog(
 706:         title: Text(
 707:           'à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¶à¥à¤°à¥‚',
 708:           style: TextStyle(
 709:             fontFamily: YugmaFonts.devaBody,
 710:             fontSize: YugmaTypeScale.bodyLarge,
 711:             fontWeight: FontWeight.w600,
 712:           ),
 713:         ),
 714:         content: Text(
 715:           'à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¶à¥à¤°à¥‚ à¤•à¤°à¥‡à¤‚ â€” à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥ˆ?',
 716:           style: TextStyle(fontFamily: YugmaFonts.devaBody),
 717:         ),
 718:         actions: [
 719:           TextButton(
 720:             onPressed: () => Navigator.of(ctx).pop(),
 721:             child: Text(strings.draftQtyHighCancel),
 722:           ),
 723:           ElevatedButton(
 724:             onPressed: () async {
 725:               Navigator.of(ctx).pop();
 726: 
 727:               try {
 728:                 // Phase 4 G3: repo from provider so widget tests can override
 729:                 // firestore.
 730:                 final projectRepo = ref.read(projectRepoProvider);
 731:                 await projectRepo.applyOperatorPatch(
 732:                   project.projectId,
 733:                   const ProjectOperatorPatch(state: ProjectState.delivering),
 734:                 );
 735:                 if (context.mounted) {
 736:                   ScaffoldMessenger.of(context).showSnackBar(
 737:                     const SnackBar(
 738:                       content: Text('à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¶à¥à¤°à¥‚ à¤¹à¥‹ à¤—à¤ˆ'),
 739:                     ),
 740:                   );
 741:                 }
 742:               } catch (e) {
 743:                 if (context.mounted) {
 744:                   ScaffoldMessenger.of(context).showSnackBar(
 745:                     SnackBar(content: Text(e.toString())),
 746:                   );
 747:                 }
 748:               }
 749:             },
 750:             style: ElevatedButton.styleFrom(
 751:               backgroundColor: YugmaColors.primary,
 752:               foregroundColor: YugmaColors.textOnPrimary,
 753:             ),
 754:             child: Text(strings.draftQtyHighConfirm),
 755:           ),
 756:         ],
 757:       ),
 758:     );
 759:   }
 760: 
 761:   /// Mark as Paid â€” committed â†’ paid state transition.
 762:   /// Shows Hindi confirmation dialog before writing.
 763:   void _confirmMarkPaid(
 764:     BuildContext context,
 765:     WidgetRef ref,
 766:     Project project,
 767:     AppStrings strings,
 768:   ) {
 769:     showDialog<void>(
 770:       context: context,
 771:       builder: (ctx) => AlertDialog(
 772:         title: Text(
 773:           'à¤­à¥à¤—à¤¤à¤¾à¤¨ à¤®à¤¿à¤²à¤¾',
 774:           style: TextStyle(
 775:             fontFamily: YugmaFonts.devaBody,
 776:             fontSize: YugmaTypeScale.bodyLarge,
 777:             fontWeight: FontWeight.w600,
 778:           ),
 779:         ),
 440:             onPressed: currentCadence < 30
 441:                 ? () => _updateCadence(ref, currentCadence + 1)
 442:                 : null,
 443:             icon: Icon(
 444:               Icons.add_circle_outline,
 445:               color: currentCadence < 30
 446:                   ? YugmaColors.primary
 447:                   : YugmaColors.textMuted,
 448:             ),
 449:           ),
 450:         ],
 451:       ),
 452:     );
 453:   }
 454: 
 455:   Future<void> _updateCadence(WidgetRef ref, int newCadence) async {
 456:     final repo = UdhaarLedgerRepo(
 457:       firestore: FirebaseFirestore.instance,
 458:       shopIdProvider: ShopIdProvider(
 459:         ref.read(shopIdProviderProvider).shopId,
 460:       ),
 461:     );
 462:     await repo.applyOperatorPatch(
 463:       ledgerId,
 464:       UdhaarLedgerOperatorPatch(reminderCadenceDays: newCadence),
 465:     );
 466:   }
 467: }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "udhaarLedgerId|decisionCircleId|revert" docs/superpowers/plans/2026-05-01-enterprise-hardening-phases-5-through-8.md -n | Select-Object -First 100' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:
44:**Goal:** Close six enterprise-grade gaps left behind after Phases 1–4: (1) orphan / cross-customer DecisionCircle creation sub-surface (NOT the full anonymous pre-OTP write surface — that remains open by PRD P2.1 and is queued for Phase 9+ App Check + CF migration), (2) `/projects` create identity & money-state constraints, (3) `lastMessagePreview` Cloud Function migration, (4) typed operator revert path, (5) PSP webhook for verified UPI, (6) the pre-existing storage rules test failures (Phase 0.1 + Phase 1 work uncommitted in working tree).
83:The two large customer_app rewrites (`chat_controller.dart`, `draft_controller.dart`) are NOT obviously associated with any of the six gaps. They look like exploratory work. They are **out of scope** for this plan — they should be either (a) reverted, (b) committed as a separate disposition PR with their own justification, or (c) moved to a feature branch — but NOT bundled into Phases 5–8.
94:| 4 | Typed operator revert path | **6** | Defense-in-depth gap — `ProjectOperatorRevertPatch` typed class exists at `packages/lib_core/lib/src/models/project_patch.dart:330-358` with audit fields, but no `ProjectRepo.applyOperatorRevertPatch()` method exists. The operator allowlist in `firestore.rules:569-570` permits `revertedByUid` + `revertReason`, so a malicious operator could reach the REST API and write a state-revert with arbitrary timestamps **without** the typed class's null-everything-downstream discipline | `packages/lib_core/lib/src/repositories/project_repo.dart`, `packages/lib_core/test/repositories/project_repo_test.dart`, `firestore.rules` (operator branch — narrow the revert sub-branch), `tools/src/cross_tenant_integrity.test.ts` | No customer-app changes. No new revert UI surface in shopkeeper_app — the typed method is merely added; an actual "Revert" button is a future story. |
104:- **5 before 6:** Phase 5C tightens the DC create rule. Phase 6 adds revert. Both touch `firestore.rules`. Sequencing them avoids a noisy three-way merge in `tools/src/cross_tenant_integrity.test.ts`.
106:- **6 before 7:** Phase 6 narrows the operator allowlist sub-branch for the `→ draft` revert path. Phase 7 removes two fields from the allowlist. Doing 6 first gives Phase 7 a cleaner starting state.
109:**Anti-bundling note.** Resist the temptation to combine 5A + 5B + 5C into one PR. Each is a separately-verifiable, separately-revertable rule change. Codex review on three small PRs is cheaper than Codex review on one big PR.
117:`apps/customer_app/lib/features/chat/chat_controller.dart` and `apps/customer_app/lib/features/project/draft_controller.dart` show large `git diff` deletions (-86 lines each) that are not associated with any documented Phase 0.1, 1, 2, 3, 4, or 5 work. **Decision:** Phase 5A `git stash` these two files, commits and pushes the actual Phase 0.1 + Phase 1 work, then `git stash pop`s them and either (a) opens an exploratory branch, (b) reverts cleanly, or (c) opens a separate disposition PR. **The plan does not choose disposition** — that requires the user's read on whether those deletions are real work or noise. The plan only ensures Phase 0.1 + Phase 1 land cleanly without dragging unrelated work along.
129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
158:### D5. Phase 6 — typed revert: where the audit row goes (and what kind of audit it is)
160:`ProjectOperatorRevertPatch` doc-comment says: "Writes an audit log entry to `shops/{shopId}/audit/{eventId}` as part of the same transaction." That audit subcollection does NOT exist in `firestore.rules` today and there are no callsites. **Decision:** Phase 6 writes the audit entry to `shops/{shopId}/system/project_reverts/history/{auditId}` — per-shop scoped (the project's foundational invariant). **Rejected alternative:** put audit in a top-level `/system/project_reverts/history/*` collection. **Rejected** because per-shop scoping is the project's foundational invariant — every audit row belongs to a tenant.
164:The Phase 6 audit row is written **client-side** by the operator in the same transaction as the project doc revert. This is **best-effort, append-only telemetry / defense-in-depth — NOT authoritative regulatory audit.**
171:**If authoritative audit is required** — i.e., we want a guarantee that every revert produces exactly one audit row — the implementation must move to a Firestore-trigger Cloud Function on `/projects/{projectId}` `onDocumentUpdated` that detects state-revert transitions and writes the audit row server-side via Admin SDK. **This is queued as a Phase 9+ slice** and explicitly NOT part of Phase 6. The Phase 6 plan ships the typed Dart method + the best-effort audit because (a) the typed method's main value is correctness discipline (null every downstream timestamp, Triple Zero reset) which Codex r1 did not contest, and (b) authoritative audit is a separately-justified slice with its own design (CF deploy, retry/idempotency, latency budget).
244:| 6 | `firestore.rules` | M | `/shops/{shopId}/system/project_reverts/history/{auditId}` rule. Tighten operator branch: revert sub-branch requires `revertedByUid + reason` and nulls downstream. |
245:| 6 | `tools/src/cross_tenant_integrity.test.ts` | M | 5 new tests (revert without revertedByUid denied, revert that doesn't null paidAt denied, revert audit row create works, audit row update denied, audit row read by yugmaAdmin only). |
432:Tell the user: "These two files (`apps/customer_app/lib/features/chat/chat_controller.dart` and `apps/customer_app/lib/features/project/draft_controller.dart`) have large rewrites in working tree that don't match any of the six gaps in this plan. They look like exploratory work. Please decide: (a) revert and drop, (b) commit on a separate exploratory branch with own justification, or (c) merge into a future phase with proper TDD."
440:**Rollback:** `git revert HEAD~2..HEAD` restores the pre-Phase-5A state. Storage rules revert leaves no callers broken because client storage writes don't depend on `shopIsWritable` — they depend on the shop being active, which is the pre-Phase-1 baseline.
610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
648:  + revertReason + lastMessagePreview + lastMessageAt + upiTransactionId
666:**Rollback:** `git revert HEAD` restores the 4-line allowlist. No data shape changes. No client code change. Safe revert.
971:**Rollback:** `git revert HEAD` removes the `exists()` + `get()` clauses. The original rule remains in git history. No data shape changes.
977:## Phase 6 — Typed operator revert path (with best-effort audit)
979:> **r2 honesty note:** The audit subcollection added in this phase is **best-effort, append-only telemetry / defense-in-depth — NOT authoritative regulatory audit.** A cooperating operator who calls `ProjectRepo.applyOperatorRevertPatch` produces both the project state change and the audit row atomically. A hostile or buggy operator who reaches the Firestore REST API directly can write the project state change without writing the audit row, because no rule can force creation of a sibling document. Append-only protections (`update, delete: if false`) make tampering with existing rows impossible, but cannot enforce that rows exist. If authoritative audit is required, a Firestore-trigger Cloud Function on `/projects` `onDocumentUpdated` that detects revert transitions and writes audit rows server-side is the correct mechanism — that is queued as Phase 9+ and explicitly NOT in this slice.
984:- Modify: `firestore.rules` (operator branch: tighten revert sub-branch + add `/system/project_reverts/history/*` rule).
994:  test('reverts a paid project to draft, nulling all downstream timestamps', () async {
1018:        revertedByUid: 'op-alice',
1031:    expect(data['revertedByUid'], 'op-alice');
1032:    expect(data['revertReason'], 'Customer disputed payment');
1035:  test('writes audit row to /system/project_reverts/history/* in same transaction', () async {
1051:      const ProjectOperatorRevertPatch(revertedByUid: 'op-bob', reason: 'wrong customer'),
1055:        .collection('shops/shop_1/system/project_reverts/history')
1060:    expect(audit['revertedByUid'], 'op-bob');
1071:        const ProjectOperatorRevertPatch(revertedByUid: 'op', reason: 'r'),
1091:        const ProjectOperatorRevertPatch(revertedByUid: 'op', reason: 'r'),
1112:  /// Operator's typed revert: any reachable post-draft state → draft.
1113:  /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
1114:  /// revertReason} via applyOperatorPatch" path with a transactional method
1130:        .doc('project_reverts')
1144:          'Cannot revert from $currentState — project is already in draft',
1148:      final revertMap = patch.toFirestoreMap();
1149:      revertMap['updatedAt'] = FieldValue.serverTimestamp();
1150:      txn.set(ref, revertMap, SetOptions(merge: true));
1156:        'revertedByUid': patch.revertedByUid,
1160:        'revertedAt': FieldValue.serverTimestamp(),
1163:    _log.info('operator revert: projectId=$projectId previousState=...');
1175:- [ ] **Step 6.5: Add the `/shops/{shopId}/system/project_reverts/history/*` rule**
1181:// /shops/{shopId}/system/project_reverts/history/{auditId} — Phase 6
1182:// Append-only audit trail for operator revert events. Written client-side
1187:match /system/project_reverts {
1195:                  && request.resource.data.revertedByUid == request.auth.uid
1197:                       'auditId', 'projectId', 'shopId', 'revertedByUid',
1199:                       'previousAmountReceivedByShop', 'revertedAt'
1206:- [ ] **Step 6.6: Tighten the operator revert sub-branch in /projects update rule**
1208:The current allowlist (`firestore.rules:562-575`) permits `revertedByUid` + `revertReason` in any operator update. We narrow this: when transitioning to `draft`, those fields are REQUIRED and the downstream timestamps + Triple Zero field MUST be nulled.
1210:In `firestore.rules`, inside the `/projects/{projectId}` `allow update` operator branch (after line 561's state-transition validity check), add a narrow sub-branch for the revert path:
1220:  // Requires: revertedByUid == caller, revertReason present,
1225:   && request.resource.data.revertedByUid == request.auth.uid
1226:   && 'revertReason' in request.resource.data
1235:- [ ] **Step 6.7: Add 5 new revert tests in cross_tenant_integrity.test.ts**
1238:describe('Phase 6 — operator revert path', () => {
1239:  test('operator revert without revertedByUid is denied', async () => {
1258:        // revertedByUid intentionally absent
1259:        revertReason: 'wrong customer',
1264:  test('operator revert that does not null paidAt is denied', async () => { /* … */ });
1265:  test('operator revert audit row create succeeds when caller is operator', async () => { /* … */ });
1266:  test('operator revert audit row update is denied (append-only)', async () => { /* … */ });
1296:feat(phase6): typed operator revert path + best-effort audit subcollection
1300:  to /shops/{shopId}/system/project_reverts/history/{auditId}.
1302:  revert sub-branch requires revertedByUid == caller + revertReason
1304:- New /shops/{shopId}/system/project_reverts/history/* rule:
1327:**Rollback:** `git revert HEAD` removes the new method (no callsites yet) and reverts the rule changes. Audit subcollection becomes inaccessible (rule = `read,write: if false`) which is safe.
1670:- 7c rollback: revert the operator-allowlist change. Trivial.
1672:- 7a rollback: `firebase functions:delete updateMessagePreview` + `git revert`. CF stops firing; client-side write would resume IF 7b hasn't shipped yet.
1772:`firebase functions:delete verifyUpiPayment` + `git revert`. CF stops processing webhooks; PSP falls back to retries (up to 24h per Razorpay default), then operator manually marks paid via existing `applyOperatorMarkPaidPatch` path (which still works — Phase 8 does not remove the manual path).

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content packages/lib_core/lib/src/models/project.dart | Select-Object -First 160 | ForEach-Object { '"'{0,4}: {1}' -f "'$i, $_; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "udhaarLedgerId" -n apps packages docs | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
2026-05-02T01:45:25.457355Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1000:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-20260428-1806.md:7539:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-1857-rerun.md:8845:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1857-rerun.md:8969:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1857-rerun.md:9033:    String? udhaarLedgerId,
docs\reviews\codex-20260428-1857-rerun.md:9169:_bmad-output/planning-artifacts/solution-architecture.md-893-  udhaarLedgerId: "ud_<ulid>" | null,
docs\reviews\codex-20260428-1857-rerun.md:9292:_bmad-output/planning-artifacts/solution-architecture.md:2649:| `decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs\reviews\codex-20260428-2006-p0final2.md:7563:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:8042:docs\reviews\codex-20260428-1857-rerun.md:8845:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:8052:docs\reviews\codex-20260428-1857-rerun.md:8969:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:8066:docs\reviews\codex-20260428-1857-rerun.md:9292:_bmad-output/planning-artifacts/solution-architecture.md:2649:| `decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
docs\reviews\codex-20260428-2006-p0final2.md:8837:docs\reviews\codex-20260428-1956-p0only.md:6549:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9354:docs\reviews\codex-20260428-1919-final.md:6962:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9667:docs\reviews\codex-20260428-1942-p3.md:7109:packages/lib_core/lib/src/models/project.dart-52-///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9684:docs\reviews\codex-20260428-1942-p3.md:7742:packages/lib_core/lib/src/models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs\reviews\codex-20260428-2006-p0final2.md:9747:_bmad-output\planning-artifacts\solution-architecture.md:2649:| `decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
docs\reviews\codex-20260428-1919-final.md:6962:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1919-final.md:7472:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1919-final.md:7512:        'udhaarLedgerId': ledgerRef.id,
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:993:The guard rejects two attack vectors on the generic patch: (a) state transitions to `paid`/`closed` (must go through typed mark-paid / close), and (b) any direct write of money-settlement fields — `amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod` — outside the typed methods. Settlement fields are only legitimately written atomically with the typed paid/close transactions; allowing the generic patch to set them silently re-opens audit-trail gaps. The generic patch retains: state transitions to `delivering`, customer-info fields (`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), the `lineItems`/`totalAmount` revert paths, and `committedAt`/`deliveredAt` timestamps used outside the typed methods, plus the Phase 2 `lastMessagePreview`/`lastMessageAt` transitional write (which goes through `applyOperatorPatch`-equivalent set, not through this method directly).
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-20260428-1956-p0only.md:6549:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1956-p0only.md:6613:    String? udhaarLedgerId,
docs\reviews\codex-20260428-1942-p3.md:7048:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-1942-p3.md:7109:packages/lib_core/lib/src/models/project.dart-52-///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1942-p3.md:7728:packages/lib_core/lib/src/models\project_patch.dart-223-    String? udhaarLedgerId,
docs\reviews\codex-20260428-1942-p3.md:7736:packages/lib_core/lib/src/models\project_patch.dart-250-    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-20260428-1942-p3.md:7742:packages/lib_core/lib/src/models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-5a-r2.md:1177:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:373:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:1346:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:3696:  16:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:3964: 709:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:4679:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:5597: 234:     String? udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:5624: 261:     if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-phase-6-r5.md:6321:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "udhaarLedgerId|decisionCircleId|revert" docs/superpowers/plans/2026-05-01-enterprise-hardening-phases-5-through-8.md -n | Select-Object -First 100' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-phase-6-r5.md:6330:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\reviews\codex-phase-6-r5.md:6339:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\reviews\codex-phase-6-r5.md:6340:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-phase-6-r5.md:6452:  52: ///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-6-r5.md:6516: 116:     String? udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:6549:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "udhaarLedgerId" -n apps packages docs | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-20260428-1937-pass.md:8642:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1937-pass.md:8682:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-phase-6-r4.md:1806:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r4.md:2636:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md:2663:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-phase-6-r4.md:2780:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r4.md:2862:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r4.md:2945:  firestore.rules:437:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md:3395:`udhaarLedgerId`,
docs\reviews\codex-phase-6-r4.md:3425:  packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md:3483:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-6-r4.md:3547:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 331410)
docs\reviews\codex-phase-6-r3.md:962:688:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r3.md:1029:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-phase-6-r3.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 102310)
docs\reviews\codex-phase-5b-r3.md:109:+        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-5b-r3.md:785: 426:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-5b-r3.md:1022: 619:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-5b-r3.md:26306:  52: ///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-5b-r3.md:26370: 116:     String? udhaarLedgerId,
docs\reviews\codex-phase-5b-r3.md:26879:> C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\reviews\codex-phase-5b-r3.md:27060:> C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\reviews\codex-phase-5b-r3.md:27084:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-phase-5b-r3.md:27499: 610: Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist â€” they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\reviews\codex-phase-5b-r3.md:27536: 647:   + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
docs\reviews\codex-phase-6-r2.md:1763:  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:1798:  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
docs\reviews\codex-phase-6-r2.md:1799:udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:2090: 680:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r2.md:2498: 642:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r2.md:2592:  firestore.rules:437:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:5698:paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
docs\reviews\codex-phase-6-r2.md:6354:  packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6365:  packages\lib_core\lib\src\models\project.freezed.dart:72:  String? get udhaarLedgerId => throw 
docs\reviews\codex-phase-6-r2.md:6371:  packages\lib_core\lib\src\models\project.freezed.dart:124:      String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6378:  packages\lib_core\lib\src\models\project.freezed.dart:166:    Object? udhaarLedgerId = freezed,
docs\reviews\codex-phase-6-r2.md:6390:  packages\lib_core\lib\src\models\project.freezed.dart:250:      udhaarLedgerId: freezed == udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6391:  packages\lib_core\lib\src\models\project.freezed.dart:251:          ? _value.udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6392:  packages\lib_core\lib\src\models\project.freezed.dart:252:          : udhaarLedgerId // ignore: 
docs\reviews\codex-phase-6-r2.md:6397:  packages\lib_core\lib\src\models\project.freezed.dart:305:      String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6404:  packages\lib_core\lib\src\models\project.freezed.dart:345:    Object? udhaarLedgerId = freezed,
docs\reviews\codex-phase-6-r2.md:6416:  packages\lib_core\lib\src\models\project.freezed.dart:429:      udhaarLedgerId: freezed == udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6417:  packages\lib_core\lib\src\models\project.freezed.dart:430:          ? _value.udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6418:  packages\lib_core\lib\src\models\project.freezed.dart:431:          : udhaarLedgerId // ignore: 
docs\reviews\codex-phase-6-r2.md:6423:  packages\lib_core\lib\src\models\project.freezed.dart:480:      this.udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6435:  packages\lib_core\lib\src\models\project.freezed.dart:573:  final String? udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:6443:$decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
docs\reviews\codex-phase-6-r2.md:6457:  packages\lib_core\lib\src\models\project.freezed.dart:642:            (identical(other.udhaarLedgerId, 
docs\reviews\codex-phase-6-r2.md:6458:udhaarLedgerId) ||
docs\reviews\codex-phase-6-r2.md:6459:  packages\lib_core\lib\src\models\project.freezed.dart:643:                other.udhaarLedgerId == udhaarLedgerId) &&
docs\reviews\codex-phase-6-r2.md:6466:  packages\lib_core\lib\src\models\project.freezed.dart:680:        udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6473:  packages\lib_core\lib\src\models\project.freezed.dart:725:      final String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6485:  packages\lib_core\lib\src\models\project.freezed.dart:802:  String? get udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:6489:  packages\lib_core\lib\src\models\project.g.dart:44:      udhaarLedgerId: json['udhaarLedgerId'] as String?,
docs\reviews\codex-phase-6-r2.md:6497:  packages\lib_core\lib\src\models\project.g.dart:78:      'udhaarLedgerId': instance.udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6553:  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6563:  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
docs\reviews\codex-phase-6-r2.md:6564:udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:6615:  packages\lib_core\lib\src\models\project_patch.freezed.dart:805:  String? get udhaarLedgerId => throw 
docs\reviews\codex-phase-6-r2.md:6624:  packages\lib_core\lib\src\models\project_patch.freezed.dart:835:      String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6631:  packages\lib_core\lib\src\models\project_patch.freezed.dart:868:    Object? udhaarLedgerId = freezed,
docs\reviews\codex-phase-6-r2.md:6643:  packages\lib_core\lib\src\models\project_patch.freezed.dart:924:      udhaarLedgerId: freezed == udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6644:  packages\lib_core\lib\src\models\project_patch.freezed.dart:925:          ? _value.udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6645:  packages\lib_core\lib\src\models\project_patch.freezed.dart:926:          : udhaarLedgerId // ignore: 
docs\reviews\codex-phase-6-r2.md:6650:  packages\lib_core\lib\src\models\project_patch.freezed.dart:958:      String? udhaarLedgerId,

 exited 1 in 447ms:
docs\superpowers\plans\2026-04-30-phase2-project-write-boundary.md:1000:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-20260428-1806.md:7539:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-1857-rerun.md:8845:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1857-rerun.md:8969:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1857-rerun.md:9033:    String? udhaarLedgerId,
docs\reviews\codex-20260428-1857-rerun.md:9169:_bmad-output/planning-artifacts/solution-architecture.md-893-  udhaarLedgerId: "ud_<ulid>" | null,
docs\reviews\codex-20260428-1857-rerun.md:9292:_bmad-output/planning-artifacts/solution-architecture.md:2649:| `decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs\reviews\codex-20260428-2006-p0final2.md:7563:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:8042:docs\reviews\codex-20260428-1857-rerun.md:8845:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:8052:docs\reviews\codex-20260428-1857-rerun.md:8969:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:8066:docs\reviews\codex-20260428-1857-rerun.md:9292:_bmad-output/planning-artifacts/solution-architecture.md:2649:| `decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
docs\reviews\codex-20260428-2006-p0final2.md:8837:docs\reviews\codex-20260428-1956-p0only.md:6549:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9354:docs\reviews\codex-20260428-1919-final.md:6962:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9667:docs\reviews\codex-20260428-1942-p3.md:7109:packages/lib_core/lib/src/models/project.dart-52-///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9684:docs\reviews\codex-20260428-1942-p3.md:7742:packages/lib_core/lib/src/models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs\reviews\codex-20260428-2006-p0final2.md:9747:_bmad-output\planning-artifacts\solution-architecture.md:2649:| `decisionCircleId`, `udhaarLedgerId` | Operator | Ops app |
docs\reviews\codex-20260428-1919-final.md:6962:packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1919-final.md:7472:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1919-final.md:7512:        'udhaarLedgerId': ledgerRef.id,
docs\superpowers\plans\2026-04-30-phase3-payment-correctness.md:993:The guard rejects two attack vectors on the generic patch: (a) state transitions to `paid`/`closed` (must go through typed mark-paid / close), and (b) any direct write of money-settlement fields — `amountReceivedByShop`, `paidAt`, `closedAt`, `paymentMethod` — outside the typed methods. Settlement fields are only legitimately written atomically with the typed paid/close transactions; allowing the generic patch to set them silently re-opens audit-trail gaps. The generic patch retains: state transitions to `delivering`, customer-info fields (`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), the `lineItems`/`totalAmount` revert paths, and `committedAt`/`deliveredAt` timestamps used outside the typed methods, plus the Phase 2 `lastMessagePreview`/`lastMessageAt` transitional write (which goes through `applyOperatorPatch`-equivalent set, not through this method directly).
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-20260428-1956-p0only.md:6549:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1956-p0only.md:6613:    String? udhaarLedgerId,
docs\reviews\codex-20260428-1942-p3.md:7048:apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
docs\reviews\codex-20260428-1942-p3.md:7109:packages/lib_core/lib/src/models/project.dart-52-///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-20260428-1942-p3.md:7728:packages/lib_core/lib/src/models\project_patch.dart-223-    String? udhaarLedgerId,
docs\reviews\codex-20260428-1942-p3.md:7736:packages/lib_core/lib/src/models\project_patch.dart-250-    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-20260428-1942-p3.md:7742:packages/lib_core/lib/src/models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-5a-r2.md:1177:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:373:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:1346:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:3696:  16:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:3964: 709:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r5.md:4679:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:5597: 234:     String? udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:5624: 261:     if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-phase-6-r5.md:6321:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "udhaarLedgerId|decisionCircleId|revert" docs/superpowers/plans/2026-05-01-enterprise-hardening-phases-5-through-8.md -n | Select-Object -First 100' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-phase-6-r5.md:6330:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\reviews\codex-phase-6-r5.md:6339:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\reviews\codex-phase-6-r5.md:6340:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-phase-6-r5.md:6452:  52: ///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-6-r5.md:6516: 116:     String? udhaarLedgerId,
docs\reviews\codex-phase-6-r5.md:6549:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "udhaarLedgerId" -n apps packages docs | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
docs\reviews\codex-20260428-1937-pass.md:8642:  /// to the project by setting `Project.udhaarLedgerId` in the same
docs\reviews\codex-20260428-1937-pass.md:8682:        'udhaarLedgerId': ledgerRef.id,
docs\reviews\codex-phase-6-r4.md:1806:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r4.md:2636:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md:2663:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-phase-6-r4.md:2780:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r4.md:2862:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r4.md:2945:  firestore.rules:437:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md:3395:`udhaarLedgerId`,
docs\reviews\codex-phase-6-r4.md:3425:  packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md:3483:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-6-r4.md:3547:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r4.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 331410)
docs\reviews\codex-phase-6-r3.md:962:688:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r3.md:1029:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
docs\reviews\codex-phase-6-r3.md: WARNING: stopped searching binary file after match (found "\0" byte around offset 102310)
docs\reviews\codex-phase-5b-r3.md:109:+        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-5b-r3.md:785: 426:         //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-5b-r3.md:1022: 619:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-5b-r3.md:26306:  52: ///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
docs\reviews\codex-phase-5b-r3.md:26370: 116:     String? udhaarLedgerId,
docs\reviews\codex-phase-5b-r3.md:26879:> C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:129:The full allowlist becomes: { projectId, shopId, customerId, customerUid, state, totalAmount, **amountReceivedByShop** (must be 0), lineItemsCount, lineItems, unreadCountForCustomer, unreadCountForShopkeeper, createdAt, updatedAt, occasion, customerDisplayName, customerPhone }. Settlement timestamps (`paidAt` / `deliveredAt` / `closedAt` / `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. **Rejected alternative:** exclude `amountReceivedByShop` from the allowlist entirely. **Rejected** because it breaks `ProjectRepo.createDraft` without a corresponding repo change, and Codex r1 flagged this as the bug.
docs\reviews\codex-phase-5b-r3.md:27060:> C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:610:Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist — they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\reviews\codex-phase-5b-r3.md:27084:  C:\Alok\Business Projects\Almira-Project\docs\superpowers\plans\2026-05-01-enterprise-hardening-phases-5-through-8.md:647:  + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
docs\reviews\codex-phase-5b-r3.md:27499: 610: Note: `keys().hasOnly()` is the Firestore rules helper for "exactly these keys, no extras." Settlement timestamps (`paidAt`, `closedAt`, `deliveredAt`, `committedAt`), `paymentMethod`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `revertedByUid`, `revertReason`, `lastMessagePreview`, `lastMessageAt`, `upiTransactionId` are NOT in the allowlist â€” they can only be set by operator update or system patch. `amountReceivedByShop` IS in the allowlist but pinned to `== 0`.
docs\reviews\codex-phase-5b-r3.md:27536: 647:   + customerVpa + decisionCircleId + udhaarLedgerId + revertedByUid
packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
docs\reviews\codex-phase-6-r2.md:1763:  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:1798:  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
docs\reviews\codex-phase-6-r2.md:1799:udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:2090: 680:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r2.md:2498: 642:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
docs\reviews\codex-phase-6-r2.md:2592:  firestore.rules:437:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:5698:paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
docs\reviews\codex-phase-6-r2.md:6354:  packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6365:  packages\lib_core\lib\src\models\project.freezed.dart:72:  String? get udhaarLedgerId => throw 
docs\reviews\codex-phase-6-r2.md:6371:  packages\lib_core\lib\src\models\project.freezed.dart:124:      String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6378:  packages\lib_core\lib\src\models\project.freezed.dart:166:    Object? udhaarLedgerId = freezed,
docs\reviews\codex-phase-6-r2.md:6390:  packages\lib_core\lib\src\models\project.freezed.dart:250:      udhaarLedgerId: freezed == udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6391:  packages\lib_core\lib\src\models\project.freezed.dart:251:          ? _value.udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6392:  packages\lib_core\lib\src\models\project.freezed.dart:252:          : udhaarLedgerId // ignore: 
docs\reviews\codex-phase-6-r2.md:6397:  packages\lib_core\lib\src\models\project.freezed.dart:305:      String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6404:  packages\lib_core\lib\src\models\project.freezed.dart:345:    Object? udhaarLedgerId = freezed,
docs\reviews\codex-phase-6-r2.md:6416:  packages\lib_core\lib\src\models\project.freezed.dart:429:      udhaarLedgerId: freezed == udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6417:  packages\lib_core\lib\src\models\project.freezed.dart:430:          ? _value.udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6418:  packages\lib_core\lib\src\models\project.freezed.dart:431:          : udhaarLedgerId // ignore: 
docs\reviews\codex-phase-6-r2.md:6423:  packages\lib_core\lib\src\models\project.freezed.dart:480:      this.udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6435:  packages\lib_core\lib\src\models\project.freezed.dart:573:  final String? udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:6443:$decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
docs\reviews\codex-phase-6-r2.md:6457:  packages\lib_core\lib\src\models\project.freezed.dart:642:            (identical(other.udhaarLedgerId, 
docs\reviews\codex-phase-6-r2.md:6458:udhaarLedgerId) ||
docs\reviews\codex-phase-6-r2.md:6459:  packages\lib_core\lib\src\models\project.freezed.dart:643:                other.udhaarLedgerId == udhaarLedgerId) &&
docs\reviews\codex-phase-6-r2.md:6466:  packages\lib_core\lib\src\models\project.freezed.dart:680:        udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6473:  packages\lib_core\lib\src\models\project.freezed.dart:725:      final String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6485:  packages\lib_core\lib\src\models\project.freezed.dart:802:  String? get udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:6489:  packages\lib_core\lib\src\models\project.g.dart:44:      udhaarLedgerId: json['udhaarLedgerId'] as String?,
docs\reviews\codex-phase-6-r2.md:6497:  packages\lib_core\lib\src\models\project.g.dart:78:      'udhaarLedgerId': instance.udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6553:  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6563:  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
docs\reviews\codex-phase-6-r2.md:6564:udhaarLedgerId;
docs\reviews\codex-phase-6-r2.md:6615:  packages\lib_core\lib\src\models\project_patch.freezed.dart:805:  String? get udhaarLedgerId => throw 
docs\reviews\codex-phase-6-r2.md:6624:  packages\lib_core\lib\src\models\project_patch.freezed.dart:835:      String? udhaarLedgerId,
docs\reviews\codex-phase-6-r2.md:6631:  packages\lib_core\lib\src\models\project_patch.freezed.dart:868:    Object? udhaarLedgerId = freezed,
docs\reviews\codex-phase-6-r2.md:6643:  packages\lib_core\lib\src\models\project_patch.freezed.dart:924:      udhaarLedgerId: freezed == udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6644:  packages\lib_core\lib\src\models\project_patch.freezed.dart:925:          ? _value.udhaarLedgerId
docs\reviews\codex-phase-6-r2.md:6645:  packages\lib_core\lib\src\models\project_patch.freezed.dart:926:          : udhaarLedgerId // ignore: 
docs\reviews\codex-phase-6-r2.md:6650:  packages\lib_core\lib\src\models\project_patch.freezed.dart:958:      String? udhaarLedgerId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-6-r4.md -Pattern '\"title\"|\\[P[0-3]\\]' -Context 0,2 | Select-Object -Last 20 | ForEach-Object { "'$_.Line; $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
- [P2] Use a safe admin-claim lookup for audit reads — C:\Alok\Business Projects\Almira-Project\firestore.rules:1001-1001
  For normal shop-operator tokens that do not include a `yugmaAdmin` custom claim, `isYugmaAdmin()` reads `request.auth.token.yugmaAdmin` directly and can error before the `|| isShopOperator(shopId)` branch is considered. In that scenario the new audit history is denied to the very operators this rule intends to allow; make the admin helper use `request.auth.token.get('yugmaAdmin', false)` or otherwise avoid evaluating an absent claim first.
2026-05-02T01:38:12.782757Z ERROR codex_core::session: failed to record rollout items: thread 019de64d-d137-7272-9c50-05155ccf0316 not found
- [P2] Use a safe admin-claim lookup for audit reads — C:\Alok\Business Projects\Almira-Project\firestore.rules:1001-1001
  For normal shop-operator tokens that do not include a `yugmaAdmin` custom claim, `isYugmaAdmin()` reads `request.auth.token.yugmaAdmin` directly and can error before the `|| isShopOperator(shopId)` branch is considered. In that scenario the new audit history is denied to the very operators this rule intends to allow; make the admin helper use `request.auth.token.get('yugmaAdmin', false)` or otherwise avoid evaluating an absent claim first.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-6-r5.md -Pattern '"'^- '"\\[P|\"findings\"|overall_correctness' -Context 0,2 | Select-Object -Last 30 | ForEach-Object { "'$_.Line; $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-6-r5.md -Pattern '\"findings\"|overall_correctness|\\[P' -Context 0,3 | Select-Object -First 20 | ForEach-Object { "'$_.Line; $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 450ms:
+  /// Throws [ProjectRepoException] with codes:
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-6-r5.md -Pattern '\"findings\"|overall_correctness|\\[P' -Context 0,3 | Select-Object -First 20 | ForEach-Object { "'$_.Line; $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project

exec
- [P2] Use a safe admin-claim lookup for audit reads — C:\Alok\Business Projects\Almira-Project\firestore.rules:1001-1001
  For normal shop-operator tokens that do not include a `yugmaAdmin` custom claim, `isYugmaAdmin()` reads `request.auth.token.yugmaAdmin` directly and can error before the `|| isShopOperator(shopId)` branch is considered. In that scenario the new audit history is denied to the very operators this rule intends to allow; make the admin helper use `request.auth.token.get('yugmaAdmin', false)` or otherwise avoid evaluating an absent claim first.
2026-05-02T01:38:12.782757Z ERROR codex_core::session: failed to record rollout items: thread 019de64d-d137-7272-9c50-05155ccf0316 not found
- [P2] Use a safe admin-claim lookup for audit reads — C:\Alok\Business Projects\Almira-Project\firestore.rules:1001-1001
  For normal shop-operator tokens that do not include a `yugmaAdmin` custom claim, `isYugmaAdmin()` reads `request.auth.token.yugmaAdmin` directly and can error before the `|| isShopOperator(shopId)` branch is considered. In that scenario the new audit history is denied to the very operators this rule intends to allow; make the admin helper use `request.auth.token.get('yugmaAdmin', false)` or otherwise avoid evaluating an absent claim first.

"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-6-r5.md -Pattern '"'^- '"\\[P|\"findings\"|overall_correctness' -Context 0,2 | Select-Object -Last 30 | ForEach-Object { "'$_.Line; $_.Context.PostContext }' in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "FirebaseAuth|currentUser|auth.uid|revertedByUid" packages/lib_core apps/shopkeeper_app -n | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 436ms:
packages/lib_core\test\services\session_bootstrap_test.dart:26:      final mockAuth = MockFirebaseAuth(signedIn: false);
packages/lib_core\test\services\session_bootstrap_test.dart:39:      final mockAuth = MockFirebaseAuth(
packages/lib_core\test\services\session_bootstrap_test.dart:58:      final mockAuth = MockFirebaseAuth(
packages/lib_core\test\services\session_bootstrap_test.dart:81:      final mockAuth = MockFirebaseAuth(
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:68:  final MockFirebaseAuth _anonymousMockAuth;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:70:  AppUser? _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:89:  AppUser? get currentUser => _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:94:    _currentUser = AppUser(
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:100:    return _currentUser!;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:119:    final sourceUid = _currentUser?.uid ?? 'unknown-source';
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:128:    _currentUser = destinationUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:142:    _currentUser = null;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:162:  AppUser? _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:165:  Stream<AppUser?> get authStateChanges => Stream.value(_currentUser);
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:168:  AppUser? get currentUser => _currentUser;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:172:    _currentUser = const AppUser(
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:178:    return _currentUser!;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:193:    _currentUser = const AppUser(
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:200:    return _currentUser!;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:207:  Future<void> signOut() async => _currentUser = null;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:244:      final anonUidBefore = authProvider.currentUser!.uid;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:275:    late MockFirebaseAuth anonymousMockAuth;
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:284:      anonymousMockAuth = MockFirebaseAuth(signedIn: false);
packages/lib_core\test\services\phone_upgrade_coordinator_test.dart:467:      final mockAuth = MockFirebaseAuth(signedIn: false);
apps/shopkeeper_app\lib\main.dart:41:        firebaseAuth: fb.FirebaseAuth.instance,
packages/lib_core\test\repositories\project_repo_test.dart:1008:          revertedByUid: 'op-alice',
packages/lib_core\test\repositories\project_repo_test.dart:1026:      expect(data['revertedByUid'], 'op-alice');
packages/lib_core\test\repositories\project_repo_test.dart:1052:          revertedByUid: 'op-alice',
packages/lib_core\test\repositories\project_repo_test.dart:1082:          revertedByUid: 'op-bob',
packages/lib_core\test\repositories\project_repo_test.dart:1098:      expect(audit['revertedByUid'], 'op-bob');
packages/lib_core\test\repositories\project_repo_test.dart:1110:            revertedByUid: 'op-x',
packages/lib_core\test\repositories\project_repo_test.dart:1137:            revertedByUid: 'op-y',
packages/lib_core\test\repositories\project_repo_test.dart:1167:            revertedByUid: 'op-z',
packages/lib_core\test\cross_tenant_integrity_test.dart:322:            revertedByUid: 'op-shape',
packages/lib_core\lib\src\services\session_bootstrap.dart:19://   - On first launch: currentUser is null. No event fired.
packages/lib_core\lib\src\services\session_bootstrap.dart:20://   - On subsequent launch with persisted refresh token: currentUser is
packages/lib_core\lib\src\services\session_bootstrap.dart:103:    final user = authProvider.currentUser;
packages/lib_core\lib\src\services\phone_upgrade_coordinator.dart:220:    final sourceUser = _authProvider.currentUser;
packages/lib_core\test\components\chat_bubble_test.dart:116:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:144:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:165:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:185:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:205:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:226:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:244:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:261:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:278:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:327:            currentUserUid: _customerUid,
packages/lib_core\test\components\chat_bubble_test.dart:347:            currentUserUid: _customerUid,
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:40:    final currentUser = authProvider.currentUser;
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:42:    if (currentUser == null) {
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:93:                  currentUserUid: currentUser.uid,
packages/lib_core\lib\src\repositories\project_repo.dart:297:  /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
packages/lib_core\lib\src\repositories\project_repo.dart:367:        'revertedByUid': patch.revertedByUid,
packages/lib_core\lib\src\repositories\project_repo.dart:376:        'previousState=$previousState by=${patch.revertedByUid}');
packages/lib_core\lib\src\repositories\project_repo.dart:474:  /// && request.auth.uid == resource.data.customerUid`.
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:115:    final user = authProvider.currentUser;
apps/shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:183:    final user = authProvider.currentUser;
apps/shopkeeper_app\lib\features\auth\auth_controller.dart:84:    final currentUser = authProvider.currentUser;
apps/shopkeeper_app\lib\features\auth\auth_controller.dart:86:    if (currentUser == null ||
apps/shopkeeper_app\lib\features\auth\auth_controller.dart:87:        currentUser.tier == AuthTier.signedOut ||
apps/shopkeeper_app\lib\features\auth\auth_controller.dart:88:        currentUser.isAnonymous) {
apps/shopkeeper_app\lib\features\auth\auth_controller.dart:93:    return _resolveOperator(currentUser);
packages/lib_core\test\adapters\auth_provider_stubs_test.dart:22:  late MockFirebaseAuth mockAuth;
packages/lib_core\test\adapters\auth_provider_stubs_test.dart:26:    mockAuth = MockFirebaseAuth();
packages/lib_core\test\adapters\auth_provider_stubs_test.dart:74:      expect(stub.currentUser, isNull);
packages/lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:28:  AppUser? get currentUser => _firebase.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_email_magic_link.dart:59:    // TODO(R8-last-resort): use FirebaseAuth.sendSignInLinkToEmail
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:4:// Uses firebase_auth_mocks for the FirebaseAuth dependency. Covers:
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:10://   - Error normalization (FirebaseAuthException → AuthException)
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:23:    late MockFirebaseAuth mockAuth;
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:27:      mockAuth = MockFirebaseAuth();
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:52:      test('currentUser reflects the signed-in anonymous user', () async {
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:53:        expect(provider.currentUser, isNull);
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:57:        expect(provider.currentUser, isNotNull);
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:58:        expect(provider.currentUser!.uid, equals(user.uid));
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:92:          expect(provider.currentUser, isNotNull);
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:96:          expect(provider.currentUser, isNull);
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:111:          // MockFirebaseAuth ships a stubbed phone-credential flow.
packages/lib_core\test\adapters\auth_provider_firebase_test.dart:112:          mockAuth = MockFirebaseAuth(
packages/lib_core\lib\src\adapters\auth_provider.dart:254:  AppUser? get currentUser;
packages/lib_core\test\adapters\auth_provider_factory_test.dart:24:  late MockFirebaseAuth mockAuth;
packages/lib_core\test\adapters\auth_provider_factory_test.dart:28:    mockAuth = MockFirebaseAuth();
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:23:  /// callers should pass `fb.FirebaseAuth.instance` and a default `GoogleSignIn`.
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:30:    required fb.FirebaseAuth auth,
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:40:  final fb.FirebaseAuth _auth;
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:51:  AppUser? get currentUser => _toAppUser(_auth.currentUser);
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:60:    final existing = _auth.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:76:    } on fb.FirebaseAuthException catch (e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:134:        verificationFailed: (fb.FirebaseAuthException e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:152:    } on fb.FirebaseAuthException catch (e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:169:    final existing = _auth.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:187:      } on fb.FirebaseAuthException catch (e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:229:          } on fb.FirebaseAuthException catch (recoveryError) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:255:    } on fb.FirebaseAuthException catch (e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:267:    // FirebaseAuthException; they are platform exceptions that must be
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:305:    // only step that legitimately throws FirebaseAuthException.
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:322:    } on fb.FirebaseAuthException catch (e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:340:    } on fb.FirebaseAuthException catch (e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:353:    final user = _auth.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:455:  AuthException _normalize(fb.FirebaseAuthException e) {
packages/lib_core\lib\src\adapters\auth_provider_firebase.dart:482:            'Unmapped FirebaseAuthException: ${e.code} — ${e.message}');
packages/lib_core\lib\src\adapters\auth_provider_msg91.dart:41:  AppUser? get currentUser => _firebase.currentUser;
packages/lib_core\lib\src\adapters\auth_provider_factory.dart:52:    required fb.FirebaseAuth firebaseAuth,
packages/lib_core\lib\src\adapters\auth_provider_upi_only.dart:29:  AppUser? get currentUser => _firebase.currentUser;
packages/lib_core\lib\src\models\project_patch.dart:92:/// request.auth.uid == resource.data.customerUid`.
packages/lib_core\lib\src\models\project_patch.dart:191:/// request.auth.uid == resource.data.customerUid`.
packages/lib_core\lib\src\models\project_patch.dart:333:    required String revertedByUid,
packages/lib_core\lib\src\models\project_patch.dart:363:        'revertedByUid': revertedByUid,
packages/lib_core\lib\src\components\chat\chat_screen.dart:54:    required this.currentUserUid,
packages/lib_core\lib\src\components\chat\chat_screen.dart:73:  final String currentUserUid;
packages/lib_core\lib\src\components\chat\chat_screen.dart:259:          currentUserUid: widget.currentUserUid,
packages/lib_core\lib\src\components\chat\chat_bubble.dart:52:    required this.currentUserUid,
packages/lib_core\lib\src\components\chat\chat_bubble.dart:74:  final String currentUserUid;
packages/lib_core\lib\src\components\chat\chat_bubble.dart:101:  bool get _isCustomerMessage => message.authorUid == currentUserUid;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"paymentMethod \\?\\?|ProjectOperatorMarkPaidPatch|mark-paid|MarkPaid\" apps packages -n | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 454ms:
packages\lib_core\test\invoice\invoice_template_test.dart:70:      paymentMethod: paymentMethod ?? 'upi',
packages\lib_core\test\repositories\project_repo_test.dart:131:      // applyOperatorMarkPaidPatch. Use ?? 0 to tolerate fake_cloud_firestore
packages\lib_core\test\repositories\project_repo_test.dart:360:      // delivery and runs applyOperatorMarkPaidPatch then.
packages\lib_core\test\repositories\project_repo_test.dart:406:  // applyOperatorMarkPaidPatch — Phase 3 (operator's typed payment confirmation)
packages\lib_core\test\repositories\project_repo_test.dart:409:  group('applyOperatorMarkPaidPatch', () {
packages\lib_core\test\repositories\project_repo_test.dart:435:      await repo.applyOperatorMarkPaidPatch(
packages\lib_core\test\repositories\project_repo_test.dart:437:        const ProjectOperatorMarkPaidPatch(paymentMethod: 'cod'),
packages\lib_core\test\repositories\project_repo_test.dart:451:      await repo.applyOperatorMarkPaidPatch(
packages\lib_core\test\repositories\project_repo_test.dart:453:        const ProjectOperatorMarkPaidPatch(paymentMethod: 'upi'),
packages\lib_core\test\repositories\project_repo_test.dart:461:    test('rejects mark-paid from draft state', () async {
packages\lib_core\test\repositories\project_repo_test.dart:464:        () => repo.applyOperatorMarkPaidPatch(
packages\lib_core\test\repositories\project_repo_test.dart:466:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
packages\lib_core\test\repositories\project_repo_test.dart:476:    test('rejects mark-paid from already-paid state', () async {
packages\lib_core\test\repositories\project_repo_test.dart:482:        () => repo.applyOperatorMarkPaidPatch(
packages\lib_core\test\repositories\project_repo_test.dart:484:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
packages\lib_core\test\repositories\project_repo_test.dart:493:        () => repo.applyOperatorMarkPaidPatch(
packages\lib_core\test\repositories\project_repo_test.dart:495:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'crypto'),
packages\lib_core\test\repositories\project_repo_test.dart:507:        () => repo.applyOperatorMarkPaidPatch(
packages\lib_core\test\repositories\project_repo_test.dart:509:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
packages\lib_core\test\repositories\project_repo_test.dart:1022:      // so the next mark-paid flow's `?? 'cash'` fallback does not apply
packages\lib_core\test\repositories\project_repo_test.dart:1034:      // re-commit + mark-paid flow could read via `?? 'cash'` fallback.
packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:6:// `ProjectOperatorMarkPaidPatch` or `ProjectOperatorClosePatch` via a
packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:41:  // final illegalMarkPaid = ProjectOperatorMarkPaidPatch(paymentMethod: 'cash');
packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:48:  // ProjectOperatorMarkPaidPatch / ProjectOperatorClosePatch and fails the
packages\lib_core\lib\src\repositories\project_repo.dart:142:            'applyOperatorMarkPaidPatch / applyOperatorClosePatch',
packages\lib_core\lib\src\repositories\project_repo.dart:146:    // typed mark-paid / close transactions. Catching them here closes the
packages\lib_core\lib\src\repositories\project_repo.dart:158:            'paymentMethod) require applyOperatorMarkPaidPatch / '
packages\lib_core\lib\src\repositories\project_repo.dart:199:  Future<void> applyOperatorMarkPaidPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:201:    ProjectOperatorMarkPaidPatch patch,
packages\lib_core\lib\src\repositories\project_repo.dart:241:    _log.info('operator mark-paid: projectId=$projectId '
packages\lib_core\lib\src\repositories\project_repo.dart:381:  /// delivery via `applyOperatorMarkPaidPatch` (committed → paid).
packages\lib_core\lib\src\repositories\project_repo.dart:434:  /// must confirm the payment via `applyOperatorMarkPaidPatch` before the
packages\lib_core\lib\src\repositories\project_repo.dart:484:  /// commit; only `applyOperatorMarkPaidPatch` (run by an authenticated
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:9:// the screen's stream providers + the typed mark-paid write all see the
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:16://   3. The confirm flow calls applyOperatorMarkPaidPatch under the hood
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:109:          reason: 'mark-paid dialog must surface a confirm button');
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:113:      // 4. Read back the Firestore doc and verify the typed mark-paid
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:123:          reason: 'mark-paid must transition state to paid');
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:125:          reason: 'mark-paid must preserve customer-claimed paymentMethod');
apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:129:          reason: 'mark-paid must stamp paidAt');
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:17://   `applyOperatorMarkPaidPatch` test
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:27:  group('isMarkPaidVisibleFor — Phase 3 awaiting_verification fix', () {
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:29:      expect(isMarkPaidVisibleFor(ProjectState.committed), isTrue);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:36:      expect(isMarkPaidVisibleFor(ProjectState.awaitingVerification), isTrue);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:40:      expect(isMarkPaidVisibleFor(ProjectState.draft), isFalse);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:44:      expect(isMarkPaidVisibleFor(ProjectState.negotiating), isFalse);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:48:      expect(isMarkPaidVisibleFor(ProjectState.paid), isFalse);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:52:      expect(isMarkPaidVisibleFor(ProjectState.delivering), isFalse);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:56:      expect(isMarkPaidVisibleFor(ProjectState.closed), isFalse);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:60:      expect(isMarkPaidVisibleFor(ProjectState.cancelled), isFalse);
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:75:      // skip the typed mark-paid path and end up with amountReceivedByShop
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:105:  group('paymentMethod handoff to applyOperatorMarkPaidPatch', () {
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:106:    // The screen's _confirmMarkPaid forwards `project.paymentMethod ?? 'cash'`
apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:107:    // into ProjectOperatorMarkPaidPatch. The repo asserts the method is in
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:139:/// `applyOperatorMarkPaidPatch` accepts both source states; the rule layer
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:141:bool isMarkPaidVisibleFor(ProjectState state) =>
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:561:        // The predicate is extracted as `isMarkPaidVisibleFor` for direct
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:562:        // unit testing. The mark-paid call forwards project.paymentMethod
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:566:        if (isMarkPaidVisibleFor(project.state)) ...[
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:570:              onPressed: () => _confirmMarkPaid(context, ref, project, strings),
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:764:  void _confirmMarkPaid(
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:795:                // Phase 4 G3: repo from provider. Phase 3: typed mark-paid
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:800:                await projectRepo.applyOperatorMarkPaidPatch(
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:802:                  ProjectOperatorMarkPaidPatch(
apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:803:                    paymentMethod: project.paymentMethod ?? 'cash',
packages\lib_core\lib\src\models\project_patch.dart:97:/// transfer received via `applyOperatorMarkPaidPatch`. Pre-setting it here
packages\lib_core\lib\src\models\project_patch.dart:136:/// verifies and runs `applyOperatorMarkPaidPatch` to advance to `paid`.
packages\lib_core\lib\src\models\project_patch.dart:152:    // Operator's typed mark-paid is the only path to `paid`.
packages\lib_core\lib\src\models\project_patch.dart:167:/// `applyOperatorMarkPaidPatch`.
packages\lib_core\lib\src\models\project_patch.dart:280:class ProjectOperatorMarkPaidPatch with _$ProjectOperatorMarkPaidPatch {
packages\lib_core\lib\src\models\project_patch.dart:281:  const factory ProjectOperatorMarkPaidPatch({
packages\lib_core\lib\src\models\project_patch.dart:284:  }) = _ProjectOperatorMarkPaidPatch;
packages\lib_core\lib\src\models\project_patch.dart:286:  const ProjectOperatorMarkPaidPatch._();
packages\lib_core\lib\src\models\project_patch.dart:356:        // when the customer re-commits the mark-paid flow falls back via
packages\lib_core\lib\src\models\project_patch.dart:357:        // `project.paymentMethod ?? 'cash'` — applying a stale method to
packages\lib_core\lib\src\locale\strings_hi.dart:289:  String get bankTransferMarkPaid => 'भेज दिया — पुष्टि कीजिए';
packages\lib_core\lib\src\locale\strings_en.dart:284:  String get bankTransferMarkPaid => 'I have sent it — confirm';
packages\lib_core\lib\src\locale\strings_base.dart:334:  String get bankTransferMarkPaid;
apps\customer_app\lib\features\project\payment_controller.dart:12://          applyOperatorMarkPaidPatch (operator-only path to ProjectState.paid).
apps\customer_app\lib\features\project\payment_controller.dart:31:///     still confirm via `applyOperatorMarkPaidPatch`)
apps\customer_app\lib\features\project\payment_screen.dart:697:                    child: Text(strings.bankTransferMarkPaid),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/audit_project_patch_imports.sh | Select-String -Pattern "ProjectOperatorRevertPatch|MarkPaid|Close|allowed" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 439ms:

  # -----------------------------------------------------------------------------
  # customer_app must NOT import ProjectOperatorPatch, ProjectSystemPatch,
> # or ProjectOperatorRevertPatch.
  # -----------------------------------------------------------------------------
  
  forbid_pattern_in_dir "$CUSTOMER_APP" \
    'ProjectOperatorPatch' \
  
  forbid_pattern_in_dir "$CUSTOMER_APP" \
>   'ProjectOperatorRevertPatch' \
    'customer_app cannot construct revert patches (PRD I6.12 edge case #2)'
  
> # Phase 3 (2026-04-30): typed mark-paid + close patches are operator-only.
  forbid_pattern_in_dir "$CUSTOMER_APP" \
>   'ProjectOperatorMarkPaidPatch' \
    'customer_app cannot construct mark-paid patches (Phase 3 â€” operator confirms payment)'
  
  forbid_pattern_in_dir "$CUSTOMER_APP" \
>   'ProjectOperatorClosePatch' \
>   'customer_app cannot construct close patches (Phase 3 â€” operator closes after Triple Zero)'
  
  # -----------------------------------------------------------------------------
  # shopkeeper_app must NOT import ProjectCustomerPatch, ProjectSystemPatch,
  # or ProjectCustomerCancelPatch.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/audit_project_patch_imports.sh | Select-Object -Skip 55 -First 60' in C:\Alok\Business Projects\Almira-Project
 succeeded in 430ms:
  'customer_app cannot construct operator patches (PRD Standing Rule 11)'

forbid_pattern_in_dir "$CUSTOMER_APP" \
  'ProjectSystemPatch' \
  'customer_app cannot construct system patches (PRD Standing Rule 11)'

forbid_pattern_in_dir "$CUSTOMER_APP" \
  'ProjectOperatorRevertPatch' \
  'customer_app cannot construct revert patches (PRD I6.12 edge case #2)'

# Phase 3 (2026-04-30): typed mark-paid + close patches are operator-only.
forbid_pattern_in_dir "$CUSTOMER_APP" \
  'ProjectOperatorMarkPaidPatch' \
  'customer_app cannot construct mark-paid patches (Phase 3 â€” operator confirms payment)'

forbid_pattern_in_dir "$CUSTOMER_APP" \
  'ProjectOperatorClosePatch' \
  'customer_app cannot construct close patches (Phase 3 â€” operator closes after Triple Zero)'

# -----------------------------------------------------------------------------
# shopkeeper_app must NOT import ProjectCustomerPatch, ProjectSystemPatch,
# or ProjectCustomerCancelPatch.
# -----------------------------------------------------------------------------

forbid_pattern_in_dir "$SHOPKEEPER_APP" \
  'ProjectCustomerPatch' \
  'shopkeeper_app cannot construct customer patches (PRD Standing Rule 11)'

forbid_pattern_in_dir "$SHOPKEEPER_APP" \
  'ProjectSystemPatch' \
  'shopkeeper_app cannot construct system patches (PRD Standing Rule 11)'

forbid_pattern_in_dir "$SHOPKEEPER_APP" \
  'ProjectCustomerCancelPatch' \
  'shopkeeper_app cannot construct customer-cancel patches (PRD I6.12 edge case #1)'

# -----------------------------------------------------------------------------
# Neither app may use an unrestricted import of project_patch.dart.
# Every import MUST use `show` to limit the symbols.
# -----------------------------------------------------------------------------

for app_dir in "$CUSTOMER_APP" "$SHOPKEEPER_APP"; do
  if [ ! -d "$app_dir" ]; then
    continue
  fi
  # Find any import of project_patch.dart that does NOT include `show`.
  unrestricted=$(grep -rn --include='*.dart' \
    "import.*project_patch\.dart" "$app_dir" | grep -v ' show ' || true)
  if [ -n "$unrestricted" ]; then
    echo "âŒ FORBIDDEN unrestricted import of project_patch.dart in $app_dir:"
    echo "   (every import must use 'show' to limit symbols per PRD I6.12 AC #3)"
    echo "$unrestricted"
    FAIL=1
  fi
done

# -----------------------------------------------------------------------------
# Same audit for chat_thread_patch.dart and udhaar_ledger_patch.dart
# -----------------------------------------------------------------------------


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
 M .remember/remember.md
 M snap_now2.png
?? .remember/ai-workflow.md
?? .remember/product-journeys.md
?? .remember/project-map.md
?? .remember/recovery-status.md
?? .remember/ui-quality-bar.md
?? .tmp-config/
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
?? docs/reviews/.phase-5b-r5-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r5-full-rules.log
?? docs/reviews/.phase-5b-r5-verify.log
?? docs/reviews/.phase-5b-tdd-green.log
?? docs/reviews/.phase-5b-tdd-red.log
?? docs/reviews/.phase-5c-dart-cross-tenant.log
?? docs/reviews/.phase-5c-full-rules.log
?? docs/reviews/.phase-5c-r2-dart-cross-tenant.log
?? docs/reviews/.phase-5c-r2-full-rules.log
?? docs/reviews/.phase-5c-r2-verify.log
?? docs/reviews/.phase-5c-verify.log
?? docs/reviews/.phase-6-dart-cross-tenant.log
?? docs/reviews/.phase-6-dart-test.log
?? docs/reviews/.phase-6-full-rules.log
?? docs/reviews/.phase-6-r1-dart-cross-tenant.log
?? docs/reviews/.phase-6-r1-full-rules.log
?? docs/reviews/.phase-6-r1-revert-unit.log
?? docs/reviews/.phase-6-r2-dart-cross-tenant.log
?? docs/reviews/.phase-6-r2-full-rules.log
?? docs/reviews/.phase-6-r2-revert-unit.log
?? docs/reviews/.phase-6-r3-full-rules.log
?? docs/reviews/.phase-6-r3-unit-full.log
?? docs/reviews/.phase-6-r4-full-rules.log
?? docs/reviews/.phase-6-tdd-green.log
?? docs/reviews/.phase-6-tdd-red.log
?? docs/reviews/codex-phase-5a-r1.md
?? docs/reviews/codex-phase-5a-r2.md
?? docs/reviews/codex-phase-5a-r3.md
?? docs/reviews/codex-phase-5b-r1.md
?? docs/reviews/codex-phase-5b-r2.md
?? docs/reviews/codex-phase-5b-r3.md
?? docs/reviews/codex-phase-5b-r4.md
?? docs/reviews/codex-phase-5b-r5.md
?? docs/reviews/codex-phase-5b-r6.md
?? docs/reviews/codex-phase-5b-r7.md
?? docs/reviews/codex-phase-6-r1.md
?? docs/reviews/codex-phase-6-r2.md
?? docs/reviews/codex-phase-6-r3.md
?? docs/reviews/codex-phase-6-r4.md
?? docs/reviews/codex-phase-6-r5.md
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

codex
No discrete blocking issues were found in the changed code. The new revert path, rule updates, and accompanying tests appear consistent with the intended Phase 6 behavior.
2026-05-02T01:49:02.172313Z ERROR codex_core::session: failed to record rollout items: thread 019de658-21e3-7b43-9401-47ef22793afb not found
2026-05-02T01:49:02.247046Z ERROR codex_core::session: failed to record rollout items: thread 019de658-213a-7c91-9f9f-c0b43582962e not found
No discrete blocking issues were found in the changed code. The new revert path, rule updates, and accompanying tests appear consistent with the intended Phase 6 behavior.
