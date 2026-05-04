OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de940-90ca-7c10-9dd7-bc81d62bbf1d
--------
user
changes against 'origin/main'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff c8f1b583de23bd2831d752569aa4be6f4237e57d' in C:\Alok\Business Projects\Almira-Project
 succeeded in 617ms:
diff --git a/firestore.rules b/firestore.rules
index e2aa9d6..0c98707 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -141,8 +141,17 @@ service cloud.firestore {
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
@@ -628,11 +637,69 @@ service cloud.firestore {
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
@@ -917,6 +984,53 @@ service cloud.firestore {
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
diff --git a/packages/lib_core/lib/src/models/project_patch.dart b/packages/lib_core/lib/src/models/project_patch.dart
index f37a378..4c2ed0f 100644
--- a/packages/lib_core/lib/src/models/project_patch.dart
+++ b/packages/lib_core/lib/src/models/project_patch.dart
@@ -350,6 +350,14 @@ class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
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
diff --git a/packages/lib_core/lib/src/repositories/project_repo.dart b/packages/lib_core/lib/src/repositories/project_repo.dart
index d6ac6f0..023658a 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -292,6 +292,90 @@ class ProjectRepo {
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
diff --git a/packages/lib_core/test/cross_tenant_integrity_test.dart b/packages/lib_core/test/cross_tenant_integrity_test.dart
index b34d946..fd9022f 100644
--- a/packages/lib_core/test/cross_tenant_integrity_test.dart
+++ b/packages/lib_core/test/cross_tenant_integrity_test.dart
@@ -292,6 +292,62 @@ void main() {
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
diff --git a/packages/lib_core/test/repositories/project_repo_test.dart b/packages/lib_core/test/repositories/project_repo_test.dart
index c500d31..33ad65c 100644
--- a/packages/lib_core/test/repositories/project_repo_test.dart
+++ b/packages/lib_core/test/repositories/project_repo_test.dart
@@ -974,4 +974,205 @@ void main() {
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
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index 27dc2c9..cc1a404 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -2410,6 +2410,9 @@ describe('Cross-tenant integrity (rules.test)', () => {
             deliveredAt: null,
             closedAt: null,
             amountReceivedByShop: 0,
+            // Phase 6 r2 (Codex r2 #1): null payment metadata too.
+            paymentMethod: null,
+            customerVpa: null,
             revertedByUid: 'op-shop_1-owner',
             revertReason: 'Customer changed mind',
             updatedAt: new Date(),
@@ -3042,4 +3045,336 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules -TotalCount 760 | Select-Object -Skip 560 | Select-Object -First 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 609ms:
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
                           // Same-state OR forward state transition through the
                           // canonical state machine (excluding any â†’ draft).
                           request.resource.data.state == resource.data.state
                           || (isValidProjectStateTransition(
                                 resource.data.state,
                                 request.resource.data.state
                               )
                               && request.resource.data.state != 'draft')
                           ||
                           // Phase 6 revert path. Target state is 'draft'. Source
                           // is enumerated explicitly â€” only states with semantic
                           // operator-revertability. `cancelled` is terminal and
                           // is intentionally excluded (Codex Phase 6 r1 #1):
                           // a cancelled project that has no outgoing state-
                           // machine transition should not be implicitly
                           // resurrected via revert. Lifts the
                           // isValidProjectStateTransition restriction so the
                           // operator may revert from paid / delivering / closed
                           // / awaiting_verification (which the helper alone
                           // would block).
                           //
                           // Strict required fields:
                           //   - revertedByUid == caller (audit identity)
                           //   - revertReason present
                           //   - amountReceivedByShop == 0   (Triple Zero reset)
                           //   - paidAt / committedAt / deliveredAt / closedAt
                           //     all == null
                           // The audit row at /shops/{shopId}/system/
                           // project_reverts/history/{auditId} is best-effort
                           // (see that rule); rules cannot force its creation.
                           (request.resource.data.state == 'draft'
                            && resource.data.state in [
                                 'negotiating', 'committed', 'paid',
                                 'delivering', 'closed',
                                 'awaiting_verification'
                               ]
                            && request.resource.data.revertedByUid == request.auth.uid
                            // Phase 6 r3 (Codex r3 #2): revertReason must be a
                            // non-empty string, not just present. The previous
                            // `'revertReason' in request.resource.data` accepted
                            // a null value AND let a stale revertReason from a
                            // prior revert/recommit cycle satisfy the check
                            // without the operator writing a fresh reason.
                            // Rules cannot enforce "freshly written" cleanly,
                            // but requiring `is string` + `size() > 0` rules
                            // out null/empty/wrong-type values from REST
                            // bypassers and matches what the Dart layer already
                            // writes (always a non-empty string).
                            && request.resource.data.revertReason is string
                            && request.resource.data.revertReason.size() > 0
                            && request.resource.data.amountReceivedByShop == 0
                            && request.resource.data.paidAt == null
                            && request.resource.data.committedAt == null
                            && request.resource.data.deliveredAt == null
                            && request.resource.data.closedAt == null
                            // Phase 6 r2 (Codex r2 #1): customer-payment
                            // metadata must also be cleared. Without this,
                            // a draft inherits a stale paymentMethod /
                            // customerVpa from a previous paid lifecycle
                            // and the mark-paid flow's `?? 'cash'` fallback
                            // applies it to a new payment.
                            && request.resource.data.paymentMethod == null
                            && request.resource.data.customerVpa == null)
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules -TotalCount 190 | Select-Object -Skip 100 | Select-Object -First 90' in C:\Alok\Business Projects\Almira-Project
 succeeded in 601ms:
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
    //
    // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
    // Phase 5B's callerShopId â€” `request.auth.token.yugmaAdmin` THROWS on
    // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
    // short-circuit on the new project-revert audit read rule and on the
    // pre-existing /system/audit_results read rules. Defensive Map.get()
    // returns false safely for tokens without the claim. No behavior change
    // for admins (their claim still resolves to true).
    function isYugmaAdmin() {
      return isSignedIn()
          && request.auth.token.get('yugmaAdmin', false) == true;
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/models/project_patch.dart -TotalCount 430 | Select-Object -Skip 250 | Select-Object -First 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 549ms:
    if (paidAt != null) out['paidAt'] = paidAt;
    if (deliveredAt != null) out['deliveredAt'] = deliveredAt;
    if (closedAt != null) out['closedAt'] = closedAt;
    if (customerDisplayName != null) {
      out['customerDisplayName'] = customerDisplayName;
    }
    if (customerPhone != null) out['customerPhone'] = customerPhone;
    if (customerVpa != null) out['customerVpa'] = customerVpa;
    if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;
    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;
    if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
    if (unreadCountForShopkeeper != null) {
      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
    }
    return out;
  }
}

/// Operator's typed payment confirmation. Per Phase 3 (2026-04-30), this is
/// the ONLY repo path that can move a project to `paid`. The repo transaction:
///   1. Asserts state âˆˆ {committed, awaiting_verification}
///   2. Asserts paymentMethod âˆˆ {cash, upi, cod, bank_transfer}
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

  /// The repo supplies `totalAmount` from the server snapshot â€” never the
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
/// its prior state machine path. The security rule at Â§6 enforces
/// `state == 'draft'` â†’ `paidAt == null AND deliveredAt == null AND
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
        // Null every downstream timestamp â€” the revert returns the Project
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
        // Phase 6 r2 (Codex r2 #1): null the customer-payment metadata too.
        // Without this, a paid project reverted to draft retains
        // paymentMethod ('upi'/'cod'/'bank_transfer') and customerVpa, and
        // when the customer re-commits the mark-paid flow falls back via
        // `project.paymentMethod ?? 'cash'` â€” applying a stale method to
        // a new payment. paymentMethod is documented as null for drafts.
        'paymentMethod': null,
        'customerVpa': null,
        // Audit trail â€” who reverted and why (written alongside the
        // transaction that modifies the Project doc).
        'revertedByUid': revertedByUid,
        'revertReason': reason,
      };
}

// -----------------------------------------------------------------------------
// System-owned patches (Cloud Functions only)
// -----------------------------------------------------------------------------

/// Fields only Cloud Functions are allowed to mutate on a Project document.
/// All three fields maintain monotonic invariants â€” `lastMessageAt` uses
/// `FieldValue.serverTimestamp()` + transactional get per SAD Â§9 invariant #3.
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/repositories/project_repo.dart -TotalCount 390 | Select-Object -Skip 1 | Select-Object -First 389' in C:\Alok\Business Projects\Almira-Project
 succeeded in 578ms:
// ProjectRepo â€” the ONLY way to write to the /shops/{shopId}/projects/* path.
//
// Per PRD I6.12 AC #2 and Standing Rule 11: this repository exposes
// partition-scoped typed write methods â€” there is no generic
// `updateProject(Map<String, dynamic>)` method. Static analysis enforces
// that nowhere in the codebase does a Firestore `.update({...})` call target
// the `projects` path.
//
// Typed partition-write methods:
//   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   â€” customer_app
//   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   â€” shopkeeper_app
//   3. applySystemPatch(projectId, ProjectSystemPatch)       â€” Cloud Functions
//
// Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):
//   4. applyCustomerCancelPatch(projectId, ProjectCustomerCancelPatch)
//      â€” the one customer cross-partition mutation: draft â†’ cancelled.
//      Gated by a security rule on `resource.data.state == 'draft'`.
//      Wrapped in a Firestore transaction that re-verifies server-side.
//
// **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly
// three write methods". The spirit of the rule is "no generic Map-based
// update method that defeats partition enforcement" â€” and that spirit is
// fully preserved here (every method takes a typed patch, no Maps). The
// 4th method covers the explicit PRD edge case #1 and is itself typed.
// The count discrepancy is acknowledged as a Sprint 2.1 code-review
// clarification â€” see queued PRD patch note to bump AC #2 wording from
// "exactly three" to "exactly three partition writes + one typed
// cross-partition cancel for edge case #1".
//
// Partition enforcement:
//   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch
//   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
//   Cloud Functions import only ProjectSystemPatch
//
// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/line_item.dart';
import '../models/project.dart';
import '../models/project_patch.dart';
import '../services/read_budget_meter.dart';
import '../shop_id_provider.dart';

/// Exceptions thrown when a patch violates a runtime invariant that the type
/// system couldn't catch (e.g. transaction failure, cross-partition attempt
/// from a reflection-based code path, forbidden state transition).
class ProjectRepoException implements Exception {
  const ProjectRepoException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'ProjectRepoException($code): $message';
}

/// The Project repository.
///
/// Construct with a [FirebaseFirestore] + [ShopIdProvider] pair. The
/// `shopId` is resolved from the provider at every write so there is no
/// risk of a repository instance leaking between tenants in the test suite.
class ProjectRepo {
  ProjectRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
    ReadBudgetMeter? meter,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider,
        _meter = meter;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  final ReadBudgetMeter? _meter;
  static final Logger _log = Logger('ProjectRepo');

  CollectionReference<Map<String, dynamic>> _projectsCollection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('projects');

  /// Read a single Project document.
  Future<Project?> getById(String projectId) async {
    _meter?.trackRead();
    final snap = await _projectsCollection().doc(projectId).get();
    if (!snap.exists) return null;
    return Project.fromJson(<String, dynamic>{
      ...snap.data()!,
      'projectId': projectId,
    });
  }

  /// Stream a Project document for reactive reads.
  Stream<Project?> watchById(String projectId) =>
      _projectsCollection().doc(projectId).snapshots().map((snap) {
        if (!snap.exists) return null;
        return Project.fromJson(<String, dynamic>{
          ...snap.data()!,
          'projectId': projectId,
        });
      });

  // ---------------------------------------------------------------------------
  // The three â€” and only three â€” write methods.
  // ---------------------------------------------------------------------------

  /// Customer-owned field writes. Called only from `customer_app`.
  Future<void> applyCustomerPatch(
    String projectId,
    ProjectCustomerPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) {
      _log.fine(
          'applyCustomerPatch(projectId=$projectId) with empty patch â€” skipping');
      return;
    }
    map['updatedAt'] = FieldValue.serverTimestamp();
    await _projectsCollection()
        .doc(projectId)
        .set(map, SetOptions(merge: true));
    _log.info(
        'customer patch applied: projectId=$projectId fields=${map.keys.toList()}');
  }

  /// Operator-owned field writes. Called only from `shopkeeper_app`.
  Future<void> applyOperatorPatch(
    String projectId,
    ProjectOperatorPatch patch,
  ) async {
    // Phase 3 (2026-04-30): state-transitions to `paid` and `closed` must go
    // through the typed transactional patches that enforce Triple Zero
    // atomically. The generic patch is for non-money state moves (e.g.
    // paid â†’ delivering), customer-info fields, the revert path, and the
    // Phase 2 transitional last-message-preview write.
    if (patch.state == ProjectState.paid ||
        patch.state == ProjectState.closed) {
      throw ProjectRepoException(
        'use-typed-method',
        'state=${patch.state!.name} requires '
            'applyOperatorMarkPaidPatch / applyOperatorClosePatch',
      );
    }
    // Phase 3: settlement fields can only be written atomically by the
    // typed mark-paid / close transactions. Catching them here closes the
    // attack vector where a generic patch silently sets paidAt or
    // amountReceivedByShop without the matching state move + Triple Zero
    // re-check. The typed methods build their Firestore maps directly via
    // txn.set(...), so they bypass this guard by construction.
    if (patch.amountReceivedByShop != null ||
        patch.paidAt != null ||
        patch.closedAt != null ||
        patch.paymentMethod != null) {
      throw const ProjectRepoException(
        'use-typed-method',
        'settlement fields (amountReceivedByShop, paidAt, closedAt, '
            'paymentMethod) require applyOperatorMarkPaidPatch / '
            'applyOperatorClosePatch',
      );
    }
    final map = patch.toFirestoreMap();
    if (map.isEmpty) {
      _log.fine(
          'applyOperatorPatch(projectId=$projectId) with empty patch â€” skipping');
      return;
    }
    map['updatedAt'] = FieldValue.serverTimestamp();
    await _projectsCollection()
        .doc(projectId)
        .set(map, SetOptions(merge: true));
    _log.info(
        'operator patch applied: projectId=$projectId fields=${map.keys.toList()}');
  }

  /// System-owned field writes. Called only from Cloud Functions.
  Future<void> applySystemPatch(
    String projectId,
    ProjectSystemPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    map['updatedAt'] = FieldValue.serverTimestamp();
    await _projectsCollection()
        .doc(projectId)
        .set(map, SetOptions(merge: true));
  }

  /// Operator's typed payment confirmation. Phase 3 (2026-04-30): the only
  /// repo path that can move a project to `paid`. Atomically writes
  /// state=paid, amountReceivedByShop=totalAmount, paidAt=server,
  /// paymentMethod=arg.
  ///
  /// Throws ProjectRepoException with codes:
  ///   - 'not-found': project does not exist
  ///   - 'invalid-state-transition': source state â‰  committed/awaiting_verification
  ///   - 'invalid-payment-method': method not in {cash, upi, cod, bank_transfer}
  ///   - 'zero-amount': totalAmount â‰¤ 0
  Future<void> applyOperatorMarkPaidPatch(
    String projectId,
    ProjectOperatorMarkPaidPatch patch,
  ) async {
    if (!patch.hasValidMethod) {
      throw ProjectRepoException(
        'invalid-payment-method',
        'paymentMethod=${patch.paymentMethod} is not in '
            '{cash, upi, cod, bank_transfer}',
      );
    }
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
      if (currentState != 'committed' &&
          currentState != 'awaiting_verification') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot mark paid in state $currentState â€” '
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
  ///   - 'invalid-state-transition': source state â‰  paid/delivering
  ///   - 'triple-zero-violation': amountReceivedByShop â‰  totalAmount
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
          'Cannot close in state $currentState â€” '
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
      // project â€” i.e. the customer picked up at the shop without a
      // separate delivery leg.
      if (data['deliveredAt'] == null) {
        map['deliveredAt'] = FieldValue.serverTimestamp();
      }
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('operator close: projectId=$projectId');
  }

  /// Operator's typed revert: any reachable post-draft state â†’ draft.
  ///
  /// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
  /// revertReason} via applyOperatorPatch" path with a transactional method
  /// that nulls every downstream timestamp + the Triple Zero field, and
  /// writes a best-effort audit row to
  /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
  /// transaction as the project state change.
  ///
  /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
  /// authoritative. A cooperating operator using this method produces both
  /// writes atomically. A hostile operator reaching the Firestore REST API
  /// directly can write the project state change without writing the audit
  /// row â€” security rules cannot force creation of a sibling document.
  /// Append-only protections (`update, delete: if false` on the history
  /// collection) make tampering with existing rows impossible. If
  /// authoritative audit is required, plan a Firestore-trigger Cloud
  /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
  ///
  /// Throws [ProjectRepoException] with codes:
  ///   - 'not-found': project does not exist
  ///   - 'invalid-state-transition': source state is already draft
  Future<void> applyOperatorRevertPatch(
    String projectId,
    ProjectOperatorRevertPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    final auditRef = _firestore
        .collection('shops')
        .doc(_shopIdProvider.shopId)
        .collection('system')
        .doc('project_reverts')
        .collection('history')
        .doc();

    String? previousState;
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');
      }
      final data = snap.data()!;
      final currentState = data['state'] as String?;
      // Codex Phase 6 r1 #1: enumerate revertable source states explicitly.
      // `cancelled` is terminal â€” no outgoing transition in the state
      // machine â€” and must not be silently resurrected via revert. `draft`
      // is the target state; reverting from draft is a no-op.
      const revertableSourceStates = <String>{
        'negotiating',
        'committed',
        'paid',
        'delivering',
        'closed',
        'awaiting_verification',
      };
      if (!revertableSourceStates.contains(currentState)) {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot revert from $currentState â€” '
              'allowed source states: ${revertableSourceStates.join(", ")}',
        );
      }
      previousState = currentState;

      final revertMap = patch.toFirestoreMap();
      revertMap['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, revertMap, SetOptions(merge: true));

      txn.set(auditRef, <String, dynamic>{
        'auditId': auditRef.id,
        'projectId': projectId,
        'shopId': _shopIdProvider.shopId,
        'revertedByUid': patch.revertedByUid,
        'reason': patch.reason,
        'previousState': currentState,
        'previousAmountReceivedByShop':
            (data['amountReceivedByShop'] as num?)?.toInt() ?? 0,
        'revertedAt': FieldValue.serverTimestamp(),
      });
    });
    _log.info('operator revert: projectId=$projectId '
        'previousState=$previousState by=${patch.revertedByUid}');
  }

  /// Customer self-tags the project as cash-on-delivery. Phase 3: state stays
  /// `committed`; the operator advances state when cash is collected at
  /// delivery via `applyOperatorMarkPaidPatch` (committed â†’ paid).
  Future<void> applyCustomerCodPatch(
    String projectId,
    ProjectCustomerCodPatch patch,
  ) async {
    final ref = _projectsCollection().doc(projectId);
    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw const ProjectRepoException('not-found', 'Project does not exist');

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -Include *.dart,*.ts,*.js,*.rules -File | Select-String -Pattern "ProjectOperatorRevertPatch|applyOperatorRevertPatch|revertReason|revertedByUid" | ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line.Trim())" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 46530ms:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:332:const factory ProjectOperatorRevertPatch({
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:333:required String revertedByUid,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:335:}) = _ProjectOperatorRevertPatch;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:337:const ProjectOperatorRevertPatch._();
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:363:'revertedByUid': revertedByUid,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:364:'revertReason': reason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1472:mixin _$ProjectOperatorRevertPatch {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1473:String get revertedByUid => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1476:/// Create a copy of ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1479:$ProjectOperatorRevertPatchCopyWith<ProjectOperatorRevertPatch>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1484:abstract class $ProjectOperatorRevertPatchCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1485:factory $ProjectOperatorRevertPatchCopyWith(ProjectOperatorRevertPatch value,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1486:$Res Function(ProjectOperatorRevertPatch) then) =
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1487:_$ProjectOperatorRevertPatchCopyWithImpl<$Res,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1488:ProjectOperatorRevertPatch>;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1490:$Res call({String revertedByUid, String reason});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:$Val extends ProjectOperatorRevertPatch>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1496:implements $ProjectOperatorRevertPatchCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1497:_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:/// Create a copy of ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1509:Object? revertedByUid = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1513:revertedByUid: null == revertedByUid
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1514:? _value.revertedByUid
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1515:: revertedByUid // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1526:abstract class _$$ProjectOperatorRevertPatchImplCopyWith<$Res>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1527:implements $ProjectOperatorRevertPatchCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1528:factory _$$ProjectOperatorRevertPatchImplCopyWith(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1529:_$ProjectOperatorRevertPatchImpl value,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1530:$Res Function(_$ProjectOperatorRevertPatchImpl) then) =
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1531:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1534:$Res call({String revertedByUid, String reason});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1538:class __$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1539:extends _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1540:_$ProjectOperatorRevertPatchImpl>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1541:implements _$$ProjectOperatorRevertPatchImplCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1542:__$$ProjectOperatorRevertPatchImplCopyWithImpl(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1543:_$ProjectOperatorRevertPatchImpl _value,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1544:$Res Function(_$ProjectOperatorRevertPatchImpl) _then)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1547:/// Create a copy of ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1552:Object? revertedByUid = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1555:return _then(_$ProjectOperatorRevertPatchImpl(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1556:revertedByUid: null == revertedByUid
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1557:? _value.revertedByUid
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1558:: revertedByUid // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1570:class _$ProjectOperatorRevertPatchImpl extends _ProjectOperatorRevertPatch {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1571:const _$ProjectOperatorRevertPatchImpl(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1572:{required this.revertedByUid, required this.reason})
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1576:final String revertedByUid;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1582:return 'ProjectOperatorRevertPatch(revertedByUid: $revertedByUid, reason: $reason)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1589:other is _$ProjectOperatorRevertPatchImpl &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1590:(identical(other.revertedByUid, revertedByUid) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1591:other.revertedByUid == revertedByUid) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1596:int get hashCode => Object.hash(runtimeType, revertedByUid, reason);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1598:/// Create a copy of ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1603:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1604:get copyWith => __$$ProjectOperatorRevertPatchImplCopyWithImpl<
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1605:_$ProjectOperatorRevertPatchImpl>(this, _$identity);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1608:abstract class _ProjectOperatorRevertPatch extends ProjectOperatorRevertPatch {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1609:const factory _ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1610:{required final String revertedByUid,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1611:required final String reason}) = _$ProjectOperatorRevertPatchImpl;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1612:const _ProjectOperatorRevertPatch._() : super._();
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1615:String get revertedByUid;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1619:/// Create a copy of ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1623:_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:297:/// Phase 6: replaces the implicit "operator can write {state, revertedByUid,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:298:/// revertReason} via applyOperatorPatch" path with a transactional method
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:317:Future<void> applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:319:ProjectOperatorRevertPatch patch,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:367:'revertedByUid': patch.revertedByUid,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:376:'previousState=$previousState by=${patch.revertedByUid}');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:979:// applyOperatorRevertPatch — Phase 6 (operator's typed revert + audit row)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:989:group('applyOperatorRevertPatch', () {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1005:await repo.applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1007:const ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1008:revertedByUid: 'op-alice',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1026:expect(data['revertedByUid'], 'op-alice');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1027:expect(data['revertReason'], 'Customer disputed payment');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1049:await repo.applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1051:const ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1052:revertedByUid: 'op-alice',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1079:await repo.applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1081:const ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1082:revertedByUid: 'op-bob',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1098:expect(audit['revertedByUid'], 'op-bob');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1107:() => repo.applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1109:const ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1110:revertedByUid: 'op-x',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1134:() => repo.applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1136:const ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1137:revertedByUid: 'op-y',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1164:() => repo.applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1166:const ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart:1167:revertedByUid: 'op-z',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:296:'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:299:// applyOperatorRevertPatch must live under the SAME shopId path
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:319:await repo.applyOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:321:const ProjectOperatorRevertPatch(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:322:revertedByUid: 'op-shape',
C:\Alok\Business Projects\Almira-Project\tools\dist\cross_tenant_integrity.test.js:1980:test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\dist\cross_tenant_integrity.test.js:2014:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\dist\cross_tenant_integrity.test.js:2015:revertReason: 'Customer changed mind',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2378:test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2416:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2417:revertReason: 'Customer changed mind',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3053:// require revertedByUid==caller, revertReason present, and all downstream
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3082:test('Phase 6 — operator revert without revertedByUid is denied', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3093:// revertedByUid intentionally absent
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3094:revertReason: 'wrong customer',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3112:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3113:revertReason: 'wrong customer',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3136:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3137:revertReason: 'Customer disputed payment',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3152:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3171:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3186:test('Phase 6 r3 (Codex r3 #2) — operator revert with null revertReason is denied', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3187:// The original 'revertReason' in body check accepted null values.
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3201:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3202:revertReason: null, // null value — must be denied
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3208:test('Phase 6 r3 (Codex r3 #2) — operator revert with empty-string revertReason is denied', async () => {
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3221:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3222:revertReason: '', // empty string — must be denied
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3250:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3251:revertReason: 'should fail',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3273:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3274:revertReason: 'should not work',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3292:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3313:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3336:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3364:revertedByUid: 'op-shop_1-owner',
C:\Alok\Business Projects\Almira-Project\firestore.rules:447://      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
C:\Alok\Business Projects\Almira-Project\firestore.rules:662://   - revertedByUid == caller (audit identity)
C:\Alok\Business Projects\Almira-Project\firestore.rules:663://   - revertReason present
C:\Alok\Business Projects\Almira-Project\firestore.rules:676:&& request.resource.data.revertedByUid == request.auth.uid
C:\Alok\Business Projects\Almira-Project\firestore.rules:677:// Phase 6 r3 (Codex r3 #2): revertReason must be a
C:\Alok\Business Projects\Almira-Project\firestore.rules:679:// `'revertReason' in request.resource.data` accepted
C:\Alok\Business Projects\Almira-Project\firestore.rules:680:// a null value AND let a stale revertReason from a
C:\Alok\Business Projects\Almira-Project\firestore.rules:688:&& request.resource.data.revertReason is string
C:\Alok\Business Projects\Almira-Project\firestore.rules:689:&& request.resource.data.revertReason.size() > 0
C:\Alok\Business Projects\Almira-Project\firestore.rules:711:// ProjectOperatorRevertPatch audit fields
C:\Alok\Business Projects\Almira-Project\firestore.rules:712:'revertedByUid', 'revertReason',
C:\Alok\Business Projects\Almira-Project\firestore.rules:992:// client-side by ProjectRepo.applyOperatorRevertPatch in the same
C:\Alok\Business Projects\Almira-Project\firestore.rules:996:// operator using applyOperatorRevertPatch produces both the project
C:\Alok\Business Projects\Almira-Project\firestore.rules:1020:&& request.resource.data.revertedByUid == request.auth.uid
C:\Alok\Business Projects\Almira-Project\firestore.rules:1022:'auditId', 'projectId', 'shopId', 'revertedByUid',
C:\Alok\Business Projects\Almira-Project\firestore.rules:1027:'auditId', 'projectId', 'shopId', 'revertedByUid',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path tools -Force; if (Test-Path tools/package.json) { Get-Content tools/package.json } else { Get-Content package.json }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 645ms:


    Directory: C:\Alok\Business Projects\Almira-Project\tools


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/30/2026   4:53 PM                dist                                                                 
d-----          5/1/2026   6:10 PM                node_modules                                                         
d-----          5/2/2026  11:13 AM                src                                                                  
-a----          5/1/2026   1:09 AM           3077 audit_phase3_doc_drift.sh                                            
-a----         4/30/2026  11:25 PM           5235 audit_project_patch_imports.sh                                       
-a----         4/11/2026   6:53 PM           9514 generate_devanagari_subset.sh                                        
-a----          5/2/2026  10:42 AM            593 jest.config.js                                                       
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
 succeeded in 2476ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run test:rules -- --runInBand' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T15:15:19.204947Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 7.1 seconds
Total output lines: 4157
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
      at initializeTestEnvironment (../node_mo…40102 tokens truncated…enant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r2 (Codex r2 #1) — operator revert leaving paymentMethod set is denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #1) — operator cannot revert a cancelled project (terminal state)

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with missing required field denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with auditId mismatch to path denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r4 (Codex r4 #1) — operator without yugmaAdmin claim CAN read audit row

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — audit row read by anonymous user is denied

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
Tests:       196 failed, 196 total
Snapshots:   0 total
Time:        4.14 s, estimated 24 s
Ran all test suites.

 exited 1 in 7123ms:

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r2/r4 (Codex r1 #1, narrowed by r4) — Google-signed user without shopId claim cannot create project (operator pre-claim window)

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT shopId claim can create draft (returning customer flow)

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create denied when no project owns the dcId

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create denied when project is owned by a different uid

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create succeeds when caller owns the matching project (no false positive)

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC body projectId mismatch denied (path bound, body lies)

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC body primaryCustomerUid != caller denied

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC create with extra unexpected field denied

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can read own DC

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can update own DC personas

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



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — no-claim customer cannot read DC owned by different primaryCustomerUid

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert without revertedByUid is denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert that does not null paidAt is denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator can revert from paid (any reachable post-draft state, no false positive)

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert audit row create succeeds when caller is operator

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert audit row update is denied (append-only)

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r3 (Codex r3 #2) — operator revert with null revertReason is denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r3 (Codex r3 #2) — operator revert with empty-string revertReason is denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r2 (Codex r2 #1) — operator revert leaving paymentMethod set is denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #1) — operator cannot revert a cancelled project (terminal state)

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with missing required field denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with auditId mismatch to path denied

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r4 (Codex r4 #1) — operator without yugmaAdmin claim CAN read audit row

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



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — audit row read by anonymous user is denied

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
Tests:       196 failed, 196 total
Snapshots:   0 total
Time:        4.14 s, estimated 24 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "function isValidProjectStateTransition|function isShopOperator|function isShopMember|callerShopId|shopId" -Context 2,12 | Select-Object -First 100 | ForEach-Object { $_.ToString() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 760ms:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:7:// against this file on every PR — see ADR-012, R9.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:8://
> C:\Alok\Business Projects\Almira-Project\firestore.rules:9:// Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:10:// Per-collection rules expand as Sprints 2–6 ship the corresponding stories.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:11:// =============================================================================
  C:\Alok\Business Projects\Almira-Project\firestore.rules:12:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:13:service cloud.firestore {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:14:  match /databases/{database}/documents {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:15:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:16:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:17:    // Helper functions
  C:\Alok\Business Projects\Almira-Project\firestore.rules:18:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:19:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:20:    function isSignedIn() {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:21:      return request.auth != null;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:34:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:35:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:36:    // Phase 5B: defensive read of the shopId custom claim.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:37:    //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:38:    // Firestore rules `Map.foo` member-access THROWS when the key is absent
  C:\Alok\Business Projects\Almira-Project\firestore.rules:39:    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:40:    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
  C:\Alok\Business Projects\Almira-Project\firestore.rules:41:    // /projects create rule is documented as allowing them. Returning null
> C:\Alok\Business Projects\Almira-Project\firestore.rules:42:    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
  C:\Alok\Business Projects\Almira-Project\firestore.rules:43:    // anonymous users instead of erroring and forcing the rule into deny.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:44:    // No behavior change for authenticated callers (operator + phone-OTP).
> C:\Alok\Business Projects\Almira-Project\firestore.rules:45:    function callerShopId() {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:46:      return request.auth.token.get('shopId', null);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:47:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:48:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:49:    function callerRole() {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:50:      return request.auth.token.role;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:51:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:52:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:53:    // True when the caller's shopId claim matches the target shopId, OR the
> C:\Alok\Business Projects\Almira-Project\firestore.rules:54:    // caller is a customer (anonymous OR phone-verified) without a shopId
  C:\Alok\Business Projects\Almira-Project\firestore.rules:55:    // claim. Customers are the documented missing-claim path: only operators
> C:\Alok\Business Projects\Almira-Project\firestore.rules:56:    // (bhaiya/beta/munshi) receive a shopId custom claim — issued by
  C:\Alok\Business Projects\Almira-Project\firestore.rules:57:    // provisionNewShop / signupNewOperator. Customers — both anonymous
  C:\Alok\Business Projects\Almira-Project\firestore.rules:58:    // pre-OTP (PRD P2.1) and returning phone-verified — never get a claim;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:59:    // they identify themselves via `customerUid == auth.uid` on the document
  C:\Alok\Business Projects\Almira-Project\firestore.rules:60:    // itself, enforced by the per-collection rules above this layer.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:61:    //
> C:\Alok\Business Projects\Almira-Project\firestore.rules:62:    // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
  C:\Alok\Business Projects\Almira-Project\firestore.rules:63:    // gate the null-claim branch on isAnonymous(), closing the cross-tenant
  C:\Alok\Business Projects\Almira-Project\firestore.rules:64:    // pollution path for non-anonymous-non-customer signed-in users.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:65:    //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:66:    // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:67:    // without a claim. A returning customer who completed phone-OTP has
> C:\Alok\Business Projects\Almira-Project\firestore.rules:68:    // sign_in_provider='phone' but still no shopId claim (no auth-flow
  C:\Alok\Business Projects\Almira-Project\firestore.rules:69:    // code path issues one for customer UIDs); without this branch they
  C:\Alok\Business Projects\Almira-Project\firestore.rules:70:    // were blocked from creating new drafts, chat threads, and decision
> C:\Alok\Business Projects\Almira-Project\firestore.rules:71:    // circles. Google-signed callers without a shopId claim remain
  C:\Alok\Business Projects\Almira-Project\firestore.rules:72:    // rejected — operators must have their claim provisioned before they
  C:\Alok\Business Projects\Almira-Project\firestore.rules:73:    // reach a write rule.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:74:    function callerShopMatchesOrUnset(shopId) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:75:      return callerShopId() == shopId
> C:\Alok\Business Projects\Almira-Project\firestore.rules:76:          || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:77:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:78:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:79:    function isShopMember(shopId) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:80:      return isSignedIn() && callerShopId() == shopId;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:81:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:82:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:83:    function isShopOperator(shopId) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:84:      return isShopMember(shopId) && isGoogleSignedIn() &&
  C:\Alok\Business Projects\Almira-Project\firestore.rules:85:        (callerRole() == 'bhaiya'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:86:         || callerRole() == 'beta'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:87:         || callerRole() == 'munshi');
  C:\Alok\Business Projects\Almira-Project\firestore.rules:88:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:89:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:90:    // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
  C:\Alok\Business Projects\Almira-Project\firestore.rules:91:    // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD §5
  C:\Alok\Business Projects\Almira-Project\firestore.rules:92:    // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
  C:\Alok\Business Projects\Almira-Project\firestore.rules:93:    // to `shopkeeper / son / munshi` — now aligned. The `signupNewOperator`
  C:\Alok\Business Projects\Almira-Project\firestore.rules:94:    // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
  C:\Alok\Business Projects\Almira-Project\firestore.rules:95:    // with the same canonical names.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:96:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:97:    function hasShopId(data) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:98:      return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:99:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:100:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:101:    function shopIdMatches(shopId) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:102:      return hasShopId(request.resource.data)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:103:          && request.resource.data.shopId == shopId;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:104:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:105:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:106:    // App Check enforcement: callable Cloud Functions enforce it via
  C:\Alok\Business Projects\Almira-Project\firestore.rules:107:    // `enforceAppCheck: true` in their onCall options (functions/src/
  C:\Alok\Business Projects\Almira-Project\firestore.rules:108:    // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
  C:\Alok\Business Projects\Almira-Project\firestore.rules:109:    // Storage, App Check enforcement must be toggled on in the Firebase
  C:\Alok\Business Projects\Almira-Project\firestore.rules:110:    // Console (Project Settings → App Check); the rule layer additionally
> C:\Alok\Business Projects\Almira-Project\firestore.rules:111:    // gates writes via the shopId token claim issued through auth flows.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:112:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:113:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:114:    // Shop lifecycle write-freeze helper (SAD §6 v1.0.4 + ADR-013 + R16/DPDP)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:115:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:116:    // Freezes ALL client writes as soon as shopLifecycle leaves "active".
  C:\Alok\Business Projects\Almira-Project\firestore.rules:117:    // Reads continue so customers/operators can access their data during the
  C:\Alok\Business Projects\Almira-Project\firestore.rules:118:    // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
  C:\Alok\Business Projects\Almira-Project\firestore.rules:119:    // mutations while the shop is not active, including scoped deletion at
  C:\Alok\Business Projects\Almira-Project\firestore.rules:120:    // retention expiry. Every allow create/update/delete below AND-gates on
  C:\Alok\Business Projects\Almira-Project\firestore.rules:121:    // this helper per the non-optional I6.4 acceptance criterion.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:122:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:123:    function shopIsWritable(shopId) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:124:      return exists(/databases/$(database)/documents/shops/$(shopId))
> C:\Alok\Business Projects\Almira-Project\firestore.rules:125:          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
  C:\Alok\Business Projects\Almira-Project\firestore.rules:126:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:127:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:128:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:129:    // Role helpers (Phase 6 addition — aligned with SAD §6 naming)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:130:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:131:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:132:    function isOperatorOf(shopId) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:133:      return isShopOperator(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:134:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:135:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:136:    function isCustomerOf(shopId) {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:137:      return isShopMember(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:138:          && (isAnonymous() || isPhoneVerified());
  C:\Alok\Business Projects\Almira-Project\firestore.rules:139:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:140:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:141:    // Yugma Labs platform admin — issued only via Admin SDK to Yugma engineers.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:142:    // Never issued to shop-level operators (bhaiya/beta/munshi).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:143:    // Required for cross-shop audit reads at /system/*.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:144:    //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:145:    // Phase 6 r4 (Codex r4 #1): same dot-access bug class as
> C:\Alok\Business Projects\Almira-Project\firestore.rules:146:    // Phase 5B's callerShopId — `request.auth.token.yugmaAdmin` THROWS on
> C:\Alok\Business Projects\Almira-Project\firestore.rules:147:    // missing claim, which broke the `isYugmaAdmin() || isShopOperator(shopId)`
  C:\Alok\Business Projects\Almira-Project\firestore.rules:148:    // short-circuit on the new project-revert audit read rule and on the
  C:\Alok\Business Projects\Almira-Project\firestore.rules:149:    // pre-existing /system/audit_results read rules. Defensive Map.get()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:150:    // returns false safely for tokens without the claim. No behavior change
  C:\Alok\Business Projects\Almira-Project\firestore.rules:151:    // for admins (their claim still resolves to true).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:152:    function isYugmaAdmin() {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:153:      return isSignedIn()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:154:          && request.auth.token.get('yugmaAdmin', false) == true;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:155:    }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:156:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:157:    // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule
  C:\Alok\Business Projects\Almira-Project\firestore.rules:158:    // actually needs to distinguish bhaiya from other operator roles
  C:\Alok\Business Projects\Almira-Project\firestore.rules:159:    // (currently isShopOperator covers all 3 roles uniformly). Add in
  C:\Alok\Business Projects\Almira-Project\firestore.rules:160:    // Sprint 3+ when S4.19 shop deactivation introduces bhaiya-only access.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:161:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:162:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:163:    // Forbidden vocabulary on Udhaar Ledger (ADR-010, RBI-defensive)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:164:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:165:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:166:    function hasForbiddenUdhaarFields(data) {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:167:      return data.keys().hasAny([
  C:\Alok\Business Projects\Almira-Project\firestore.rules:168:        'interest',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:169:        'interestRate',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:186:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:187:    // -------------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:188:    // /shops/{shopId} — Shop document
  C:\Alok\Business Projects\Almira-Project\firestore.rules:189:    // Read: any signed-in user (including anonymous customers).
> C:\Alok\Business Projects\Almira-Project\firestore.rules:190:    // Anonymous users don't have shopId custom claims, but they need read
  C:\Alok\Business Projects\Almira-Project\firestore.rules:191:    // access for onboarding (B1.1) and browsing (B1.4/B1.5).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:192:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:193:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:194:    match /shops/{shopId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:195:      allow read: if isSignedIn();
  C:\Alok\Business Projects\Almira-Project\firestore.rules:196:      allow create: if false; // shops are created server-side via admin SDK
> C:\Alok\Business Projects\Almira-Project\firestore.rules:197:      allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:198:      allow delete: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:199:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:200:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:201:      // /shops/{shopId}/theme/{docId} — ShopThemeTokens current doc
  C:\Alok\Business Projects\Almira-Project\firestore.rules:202:      // Read by customer app at onboarding, written by shopkeeper settings.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:203:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:204:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:205:      match /theme/{themeDocId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:206:        allow read: if isSignedIn();
> C:\Alok\Business Projects\Almira-Project\firestore.rules:207:        allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:208:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:209:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:210:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:211:      // /shops/{shopId}/featureFlags/{flagId} — Remote Config mirror
  C:\Alok\Business Projects\Almira-Project\firestore.rules:212:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:213:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:214:      match /featureFlags/{flagId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:215:        allow read: if isSignedIn();
  C:\Alok\Business Projects\Almira-Project\firestore.rules:216:        allow write: if false; // managed via Remote Config console only
  C:\Alok\Business Projects\Almira-Project\firestore.rules:217:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:218:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:219:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:220:      // Sub-collections expand in Sprints 2–6 as stories ship:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:221:      //   projects/, customers/, chatThreads/, customer_memory/, decisionCircles/
  C:\Alok\Business Projects\Almira-Project\firestore.rules:222:      //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:223:      // Phase 1.9 code review cleanup (Agent A finding #1): the Phase 1.5
  C:\Alok\Business Projects\Almira-Project\firestore.rules:232:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:233:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:234:      // /shops/{shopId}/operators/{uid} — per PRD S4.1 + S4.2.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:235:      // Phase 1.9 add.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:236:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:237:      // Read: any signed-in operator of the shop (they may need to see
  C:\Alok\Business Projects\Almira-Project\firestore.rules:238:      //       other operators' roles for the S4.12 Settings list).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:239:      // Create/update/delete: bhaiya-only (PRD S4.2 AC + SAD §5 permissions).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:240:      // The `signupNewOperator` Cloud Function bypasses rules via admin SDK
  C:\Alok\Business Projects\Almira-Project\firestore.rules:241:      // for the very first operator (PRD PQ-C locked answer).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:242:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:243:      match /operators/{operatorUid} {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:244:        allow read: if isShopOperator(shopId);
> C:\Alok\Business Projects\Almira-Project\firestore.rules:245:        allow create, update: if isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:246:                              && callerRole() == 'bhaiya'
> C:\Alok\Business Projects\Almira-Project\firestore.rules:247:                              && shopIdMatches(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:248:                              && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:249:        // Self-delete forbidden — enforces the "can't remove yourself as
  C:\Alok\Business Projects\Almira-Project\firestore.rules:250:        // bhaiya" posture in SAD §6 rule table. Bhaiya can delete OTHER
  C:\Alok\Business Projects\Almira-Project\firestore.rules:251:        // operators but not their own doc.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:252:        allow delete: if isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:253:                      && callerRole() == 'bhaiya'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:254:                      && request.auth.uid != operatorUid
> C:\Alok\Business Projects\Almira-Project\firestore.rules:255:                      && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:256:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:257:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:258:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:259:      // /shops/{shopId}/inventory/{skuId} — per PRD B1.4/B1.5/S4.3/S4.4/S4.5.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:260:      // Phase 1.9 add.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:261:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:262:      // Read: public to any shop member (customer + operator) — SKUs are
  C:\Alok\Business Projects\Almira-Project\firestore.rules:263:      //       the catalog and must be visible to the customer app without
  C:\Alok\Business Projects\Almira-Project\firestore.rules:264:      //       extra auth gates.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:265:      // Write: operator-only. B1.5 AC #7 notes `negotiableDownTo` is
  C:\Alok\Business Projects\Almira-Project\firestore.rules:266:      //       operator-only — the rule permits the field (the model has
  C:\Alok\Business Projects\Almira-Project\firestore.rules:267:      //       it) but customer reads never surface it in UI because the
  C:\Alok\Business Projects\Almira-Project\firestore.rules:268:      //       customer_app layer filters at render time.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:269:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:270:      match /inventory/{skuId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:271:        allow read: if isSignedIn();
> C:\Alok\Business Projects\Almira-Project\firestore.rules:272:        allow create, update: if isShopOperator(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:273:                              && shopIdMatches(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:274:                              && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:275:        // Soft-delete only per PRD PQ-D — `isActive: false` via update.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:276:        // Hard-delete forbidden in v1.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:277:        allow delete: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:278:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:279:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:280:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:281:      // /shops/{shopId}/voiceNotes/{voiceNoteId} — per PRD B1.6/B1.7/B1.8/B1.10.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:282:      // Phase 1.9 add.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:283:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:284:      // Read: public to any shop member — customers hear voice notes
  C:\Alok\Business Projects\Almira-Project\firestore.rules:285:      //       inline on B1.3 greeting, B1.5 SKU detail, B1.7 chat messages,
  C:\Alok\Business Projects\Almira-Project\firestore.rules:286:      //       B1.10 away banner. The audio file itself is in Cloud Storage
  C:\Alok\Business Projects\Almira-Project\firestore.rules:287:      //       and is governed by storage.rules (Sprint 3+ delta).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:288:      // Write: operator-only. Only bhaiya + beta record voice notes per
  C:\Alok\Business Projects\Almira-Project\firestore.rules:289:      //       VoiceNoteAuthorRole enum. Munshi cannot.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:290:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:291:      match /voiceNotes/{voiceNoteId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:292:        allow read: if isSignedIn();
> C:\Alok\Business Projects\Almira-Project\firestore.rules:293:        allow create, update: if isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:294:                              && callerRole() != 'munshi'
> C:\Alok\Business Projects\Almira-Project\firestore.rules:295:                              && shopIdMatches(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:296:                              && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:297:        // Voice notes are append-only per SAD §5 — no delete path.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:298:        allow delete: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:299:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:300:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:301:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:302:      // /shops/{shopId}/curatedShortlists/{shortlistId} — per PRD B1.4/B1.12.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:303:      // Phase 1.9 add.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:304:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:305:      // Read: public to any shop member — customers browse shortlists on
  C:\Alok\Business Projects\Almira-Project\firestore.rules:306:      //       B1.4.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:307:      // Write: operator-only (bhaiya + beta can curate; munshi cannot).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:308:      //       Finite cap of 6 per UX Spec §4.3 is enforced in the Dart
  C:\Alok\Business Projects\Almira-Project\firestore.rules:309:      //       CuratedShortlistRepo, not here — the rule layer doesn't know
  C:\Alok\Business Projects\Almira-Project\firestore.rules:310:      //       about the SKU count invariant (would require a list-length
  C:\Alok\Business Projects\Almira-Project\firestore.rules:311:      //       check on `request.resource.data.skuIdsInOrder` which is
  C:\Alok\Business Projects\Almira-Project\firestore.rules:312:      //       possible but adds rule complexity). Defense-in-depth via
  C:\Alok\Business Projects\Almira-Project\firestore.rules:313:      //       repo + security rule would require a future `hasAtMost(6)`
  C:\Alok\Business Projects\Almira-Project\firestore.rules:314:      //       helper; queued as Phase 2+ refinement.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:316:      match /curatedShortlists/{shortlistId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:317:        allow read: if isSignedIn();
> C:\Alok\Business Projects\Almira-Project\firestore.rules:318:        allow create, update: if isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:319:                              && callerRole() != 'munshi'
> C:\Alok\Business Projects\Almira-Project\firestore.rules:320:                              && shopIdMatches(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:321:                              && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:322:        // Soft-delete via `isActive: false` update — hard delete forbidden.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:323:        allow delete: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:324:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:325:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:326:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:327:      // /shops/{shopId}/cost_attribution/{month} — WS6.3 MediaSpendTile source
  C:\Alok\Business Projects\Almira-Project\firestore.rules:328:      // Written daily by aggregateCostAttribution Cloud Function (admin SDK).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:329:      // Read: operator only — cost data is internal to the shop.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:330:      // Write: Cloud Function only (admin SDK bypasses rules).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:331:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:332:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:333:      match /cost_attribution/{month} {
> C:\Alok\Business Projects\Almira-Project\firestore.rules:334:        allow read: if isShopOperator(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:335:        allow write: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:336:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:337:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:338:      // Sprint 1 stub for udhaarLedger — present so the cross-tenant test
  C:\Alok\Business Projects\Almira-Project\firestore.rules:339:      // can assert the forbidden-field guard works from day one. Writes
  C:\Alok\Business Projects\Almira-Project\firestore.rules:340:      // freeze automatically when shopLifecycle != 'active' per ADR-013.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:341:      match /udhaarLedger/{ledgerId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:342:        // Read: operator sees all; customer sees only own ledgers.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:343:        allow read: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:344:                    && (isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:345:                        || resource.data.customerId == request.auth.uid);
> C:\Alok\Business Projects\Almira-Project\firestore.rules:346:        allow create: if isShopOperator(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:347:                      && shopIdMatches(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:348:                      && !hasForbiddenUdhaarFields(request.resource.data)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:349:                      && shopIsWritable(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:350:        // Update: operator only + forbidden vocabulary + RBI reminder caps.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:351:        // reminderCountLifetime capped at 3 per PRD S4.10 AC #8.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:352:        // reminderCadenceDays must be 7–30 per PRD S4.10 AC #9.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:353:        // DI005 fix: guard checks with field existence to avoid null comparison
  C:\Alok\Business Projects\Almira-Project\firestore.rules:354:        // failures on ledgers created without these optional fields.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:355:        allow update: if isShopOperator(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:356:                      && shopIdMatches(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:357:                      && !hasForbiddenUdhaarFields(request.resource.data)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:358:                      && shopIsWritable(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:359:                      && (!('reminderCountLifetime' in request.resource.data)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:360:                          || request.resource.data.reminderCountLifetime <= 3)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:361:                      && (!('reminderCadenceDays' in request.resource.data)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:362:                          || (request.resource.data.reminderCadenceDays >= 7
  C:\Alok\Business Projects\Almira-Project\firestore.rules:363:                              && request.resource.data.reminderCadenceDays <= 30));
  C:\Alok\Business Projects\Almira-Project\firestore.rules:364:        allow delete: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:365:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:366:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:367:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:368:      // v1.0.4 patch — feedback sub-collection (SAD §6 + S4.17 NPS + burnout)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:369:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:370:      // Customers create their own customer_nps / customer_csat documents.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:376:      match /feedback/{feedbackId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:377:        allow read: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:378:                    && (isShopOperator(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:379:                        || (resource.data.authorUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:380:                            && resource.data.authorRole == 'customer'));
> C:\Alok\Business Projects\Almira-Project\firestore.rules:381:        // Uses shopIdMatches() helper for consistency with udhaarLedger
  C:\Alok\Business Projects\Almira-Project\firestore.rules:382:        // rule. Sprint 2.3 cleanup per code review finding Agent A 🟡 #1.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:383:        allow create: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:384:                      && shopIdMatches(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:385:                      && request.resource.data.authorUid == request.auth.uid
> C:\Alok\Business Projects\Almira-Project\firestore.rules:386:                      && shopIsWritable(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:387:                      && (
  C:\Alok\Business Projects\Almira-Project\firestore.rules:388:                           (request.resource.data.type in ['customer_nps', 'customer_csat']
> C:\Alok\Business Projects\Almira-Project\firestore.rules:389:                            && isCustomerOf(shopId))
  C:\Alok\Business Projects\Almira-Project\firestore.rules:390:                           ||
  C:\Alok\Business Projects\Almira-Project\firestore.rules:391:                           (request.resource.data.type in ['shopkeeper_burnout_self_report', 'shopkeeper_usage_sample']
> C:\Alok\Business Projects\Almira-Project\firestore.rules:392:                            && isOperatorOf(shopId))
  C:\Alok\Business Projects\Almira-Project\firestore.rules:393:                         );
  C:\Alok\Business Projects\Almira-Project\firestore.rules:394:        allow update, delete: if false;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:395:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:396:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:397:      // =====================================================================
  C:\Alok\Business Projects\Almira-Project\firestore.rules:398:      // Sprint A — 5 missing collection rules (per deep architecture review)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:399:      // Without these, all Project, Chat, Customer, Memory, and Decision
  C:\Alok\Business Projects\Almira-Project\firestore.rules:400:      // Circle writes fall through to the catch-all deny and fail with
  C:\Alok\Business Projects\Almira-Project\firestore.rules:401:      // permission-denied at runtime.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:402:      // =====================================================================
  C:\Alok\Business Projects\Almira-Project\firestore.rules:403:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:404:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:406:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:407:
> C:\Alok\Business Projects\Almira-Project\firestore.rules:408:      function isValidProjectStateTransition(fromState, toState) {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:409:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
  C:\Alok\Business Projects\Almira-Project\firestore.rules:410:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
  C:\Alok\Business Projects\Almira-Project\firestore.rules:411:            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled', 'draft'])
  C:\Alok\Business Projects\Almira-Project\firestore.rules:412:            || (fromState == 'paid' && toState in ['delivering', 'closed'])
  C:\Alok\Business Projects\Almira-Project\firestore.rules:413:            || (fromState == 'delivering' && toState in ['closed'])
  C:\Alok\Business Projects\Almira-Project\firestore.rules:414:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:415:      }
  C:\Alok\Business Projects\Almira-Project\firestore.rules:416:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:417:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:418:      // /shops/{shopId}/projects/{projectId} — per PRD C3.1–C3.12, SAD §9
  C:\Alok\Business Projects\Almira-Project\firestore.rules:419:      // Core commerce collection: project lifecycle from draft to closed.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:420:      // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
  C:\Alok\Business Projects\Almira-Project\firestore.rules:421:      // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
  C:\Alok\Business Projects\Almira-Project\firestore.rules:422:      // classes + CI import audit. At the rule layer we enforce:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:423:      //   1. Identity: who is writing (customer vs operator)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:424:      //   2. State machine: which transitions are valid for each role
> C:\Alok\Business Projects\Almira-Project\firestore.rules:425:      //   3. shopId scoping + lifecycle freeze
  C:\Alok\Business Projects\Almira-Project\firestore.rules:426:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:427:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:428:      match /projects/{projectId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:429:        // Read: customer sees only own projects; operator sees all.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:430:        // BE002 fix: restrict customer reads to their own projects to
  C:\Alok\Business Projects\Almira-Project\firestore.rules:431:        // prevent PII leakage (phone, VPA, name) of other customers.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:432:        allow read: if isSignedIn()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:433:                    && (resource.data.customerUid == request.auth.uid
> C:\Alok\Business Projects\Almira-Project\firestore.rules:434:                        || isShopOperator(shopId));
  C:\Alok\Business Projects\Almira-Project\firestore.rules:435:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:436:        // Create: customer creates draft. Anonymous or phone-verified.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:437:        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
  C:\Alok\Business Projects\Almira-Project\firestore.rules:438:        // authenticated users from another shop are blocked.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:439:        //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:440:        // Phase 5B hardening (PR #4):
  C:\Alok\Business Projects\Almira-Project\firestore.rules:441:        //   1. customerId == auth.uid   — closes the customerUid/customerId
  C:\Alok\Business Projects\Almira-Project\firestore.rules:442:        //      mismatch attack via REST API where one identity field bypassed
  C:\Alok\Business Projects\Almira-Project\firestore.rules:443:        //      the partition check while the other tagged the doc to a victim.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:444:        //   2. keys().hasOnly([...])    — exact-keys allowlist. Settlement
  C:\Alok\Business Projects\Almira-Project\firestore.rules:445:        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
  C:\Alok\Business Projects\Almira-Project\firestore.rules:446:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
  C:\Alok\Business Projects\Almira-Project\firestore.rules:453:        //      rejected; the Triple Zero invariant remains enforced at the
  C:\Alok\Business Projects\Almira-Project\firestore.rules:454:        //      paid/closed state transitions in `allow update` below.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:455:        //   4. shopIsWritable(shopId) — Phase 5B r3 (Codex r2 #1).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:456:        //      Honours the ADR-013 lifecycle freeze for anonymous callers
  C:\Alok\Business Projects\Almira-Project\firestore.rules:457:        //      too. Previously omitted on the (incorrect) premise that
  C:\Alok\Business Projects\Almira-Project\firestore.rules:458:        //      shopIsWritable's internal get() required the caller's
> C:\Alok\Business Projects\Almira-Project\firestore.rules:459:        //      shopId claim — it does not. Without this gate, an anonymous
  C:\Alok\Business Projects\Almira-Project\firestore.rules:460:        //      caller could create projects in a missing or deactivated
  C:\Alok\Business Projects\Almira-Project\firestore.rules:461:        //      shop, bypassing the documented write-freeze.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:462:        allow create: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:463:                      && shopIdMatches(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:464:                      && callerShopMatchesOrUnset(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:465:                      && shopIsWritable(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:466:                      && request.resource.data.customerUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:467:                      && request.resource.data.customerId == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:468:                      && request.resource.data.state == 'draft'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:469:                      && (
  C:\Alok\Business Projects\Almira-Project\firestore.rules:470:                        !('amountReceivedByShop' in request.resource.data)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:471:                        || request.resource.data.amountReceivedByShop == 0
  C:\Alok\Business Projects\Almira-Project\firestore.rules:472:                      )
  C:\Alok\Business Projects\Almira-Project\firestore.rules:473:                      && request.resource.data.keys().hasOnly([
> C:\Alok\Business Projects\Almira-Project\firestore.rules:474:                           'projectId', 'shopId', 'customerUid', 'customerId',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:475:                           'state', 'totalAmount', 'amountReceivedByShop',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:476:                           'lineItems', 'lineItemsCount',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:477:                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:478:                           'occasion', 'customerDisplayName', 'customerPhone',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:479:                           'createdAt', 'updatedAt'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:480:                         ]);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:481:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:482:        // Update: partitioned by identity + state machine + field restriction.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:483:        // SEC004 fix: customer updates are now field-restricted via
  C:\Alok\Business Projects\Almira-Project\firestore.rules:484:        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
  C:\Alok\Business Projects\Almira-Project\firestore.rules:485:        // typed-patch classes. Without this, a malicious client could set
  C:\Alok\Business Projects\Almira-Project\firestore.rules:486:        // totalAmount: 0 via the Firebase REST API.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:500:        // diverge transiently.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:501:        allow update: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:502:                      && shopIsWritable(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:503:                      && (
  C:\Alok\Business Projects\Almira-Project\firestore.rules:504:                        !(request.resource.data.state in ['paid', 'closed'])
  C:\Alok\Business Projects\Almira-Project\firestore.rules:505:                        || request.resource.data.amountReceivedByShop
  C:\Alok\Business Projects\Almira-Project\firestore.rules:506:                             == request.resource.data.totalAmount
  C:\Alok\Business Projects\Almira-Project\firestore.rules:507:                      )
  C:\Alok\Business Projects\Almira-Project\firestore.rules:508:                      && (
  C:\Alok\Business Projects\Almira-Project\firestore.rules:509:                        // --- Customer updates ---
  C:\Alok\Business Projects\Almira-Project\firestore.rules:510:                        // Customer can update ONLY customer-partition fields.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:511:                        // Field allowlist enforces the partition discipline at
  C:\Alok\Business Projects\Almira-Project\firestore.rules:512:                        // the security-rule layer, not just the Dart layer.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:513:                        (resource.data.customerUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:514:                         && (
  C:\Alok\Business Projects\Almira-Project\firestore.rules:624:                        // Allowed fields: ProjectOperatorPatch + revert fields +
  C:\Alok\Business Projects\Almira-Project\firestore.rules:625:                        // transitional last-message-preview fields (Phase 3 CF target).
> C:\Alok\Business Projects\Almira-Project\firestore.rules:626:                        // Identity fields (projectId, customerId, shopId, customerUid) frozen.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:627:                        //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:628:                        // lastMessagePreview / lastMessageAt: written client-side by
  C:\Alok\Business Projects\Almira-Project\firestore.rules:629:                        // shopkeeper_chat_screen.dart after voice-note send until Phase 3
  C:\Alok\Business Projects\Almira-Project\firestore.rules:630:                        // routes this to a Cloud Function.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:631:                        //
  C:\Alok\Business Projects\Almira-Project\firestore.rules:632:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
  C:\Alok\Business Projects\Almira-Project\firestore.rules:633:                        // write. Stays in allowlist until Phase 4 CF-only timestamp cleanup.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:634:                        (isShopOperator(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:635:                         && request.resource.data.shopId == resource.data.shopId
  C:\Alok\Business Projects\Almira-Project\firestore.rules:636:                         && request.resource.data.customerUid == resource.data.customerUid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:637:                         && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:638:                         && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:639:                         && (
  C:\Alok\Business Projects\Almira-Project\firestore.rules:640:                           // Same-state OR forward state transition through the
  C:\Alok\Business Projects\Almira-Project\firestore.rules:641:                           // canonical state machine (excluding any → draft).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:642:                           request.resource.data.state == resource.data.state
  C:\Alok\Business Projects\Almira-Project\firestore.rules:643:                           || (isValidProjectStateTransition(
  C:\Alok\Business Projects\Almira-Project\firestore.rules:644:                                 resource.data.state,
  C:\Alok\Business Projects\Almira-Project\firestore.rules:645:                                 request.resource.data.state
  C:\Alok\Business Projects\Almira-Project\firestore.rules:646:                               )
  C:\Alok\Business Projects\Almira-Project\firestore.rules:647:                               && request.resource.data.state != 'draft')
  C:\Alok\Business Projects\Almira-Project\firestore.rules:665:                           //   - paidAt / committedAt / deliveredAt / closedAt
  C:\Alok\Business Projects\Almira-Project\firestore.rules:666:                           //     all == null
> C:\Alok\Business Projects\Almira-Project\firestore.rules:667:                           // The audit row at /shops/{shopId}/system/
  C:\Alok\Business Projects\Almira-Project\firestore.rules:668:                           // project_reverts/history/{auditId} is best-effort
  C:\Alok\Business Projects\Almira-Project\firestore.rules:669:                           // (see that rule); rules cannot force its creation.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:670:                           (request.resource.data.state == 'draft'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:671:                            && resource.data.state in [
  C:\Alok\Business Projects\Almira-Project\firestore.rules:672:                                 'negotiating', 'committed', 'paid',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:673:                                 'delivering', 'closed',
  C:\Alok\Business Projects\Almira-Project\firestore.rules:674:                                 'awaiting_verification'
  C:\Alok\Business Projects\Almira-Project\firestore.rules:675:                               ]
  C:\Alok\Business Projects\Almira-Project\firestore.rules:676:                            && request.resource.data.revertedByUid == request.auth.uid
  C:\Alok\Business Projects\Almira-Project\firestore.rules:677:                            // Phase 6 r3 (Codex r3 #2): revertReason must be a
  C:\Alok\Business Projects\Almira-Project\firestore.rules:678:                            // non-empty string, not just present. The previous
  C:\Alok\Business Projects\Almira-Project\firestore.rules:679:                            // `'revertReason' in request.resource.data` accepted
  C:\Alok\Business Projects\Almira-Project\firestore.rules:726:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:727:      // ---------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\firestore.rules:728:      // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
  C:\Alok\Business Projects\Almira-Project\firestore.rules:729:      // 1:1 chat per project (threadId == projectId).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:730:      // Metadata doc: participantUids, unread counts, last message preview.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:731:      // ---------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\firestore.rules:732:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:733:      match /chatThreads/{threadId} {
  C:\Alok\Business Projects\Almira-Project\firestore.rules:734:        // Read: customer reads their own thread via customerUid match (works for
> C:\Alok\Business Projects\Almira-Project\firestore.rules:735:        // anonymous users who have no shopId claim); operators read all threads
> C:\Alok\Business Projects\Almira-Project\firestore.rules:736:        // in their shop via isShopOperator (which checks the shopId token claim).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:737:        // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
  C:\Alok\Business Projects\Almira-Project\firestore.rules:738:        // able to read shop A's threads before this fix.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:739:        allow read: if isSignedIn()
  C:\Alok\Business Projects\Almira-Project\firestore.rules:740:                    && (resource.data.customerUid == request.auth.uid
> C:\Alok\Business Projects\Almira-Project\firestore.rules:741:                        || isShopOperator(shopId));
  C:\Alok\Business Projects\Almira-Project\firestore.rules:742:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:743:        // Create: thread owner must be the caller; cross-shop callers blocked.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:744:        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
  C:\Alok\Business Projects\Almira-Project\firestore.rules:745:        allow create: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:746:                      && shopIdMatches(shopId)
> C:\Alok\Business Projects\Almira-Project\firestore.rules:747:                      && shopIsWritable(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:748:                      && request.resource.data.customerUid == request.auth.uid
> C:\Alok\Business Projects\Almira-Project\firestore.rules:749:                      && callerShopMatchesOrUnset(shopId);
  C:\Alok\Business Projects\Almira-Project\firestore.rules:750:
  C:\Alok\Business Projects\Almira-Project\firestore.rules:751:        // Update: participants may update metadata fields only.
> C:\Alok\Business Projects\Almira-Project\firestore.rules:752:        // shopId/customerUid/threadId are ownership fields — not in allowlist.
  C:\Alok\Business Projects\Almira-Project\firestore.rules:753:        allow update: if isSignedIn()
> C:\Alok\Business Projects\Almira-Project\firestore.rules:754:                      && shopIsWritable(shopId)
  C:\Alok\Business Projects\Almira-Project\firestore.rules:755:                      && (resource.data.customerUid == request.auth.uid

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path apps,packages -Recurse -Include *.dart -File | Select-String -Pattern "revert|Revert|ProjectOperatorRevertPatch|draft" | ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line.Trim())" } | Select-Object -First 300' in C:\Alok\Business Projects\Almira-Project
 succeeded in 6165ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:24:import 'package:customer_app/features/project/draft_controller.dart';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:248:/// (same pattern as DraftController._updateDraftLineItems) — security rules
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:249:/// allow customer writes to these fields when state in ['draft', 'negotiating'].
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:254:/// CR #8: invalidates draftControllerProvider after success.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:295:// Only allow acceptance in draft or negotiating state.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:296:if (currentState != 'draft' && currentState != 'negotiating') return;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:371:// CR #8: invalidate draft controller so isAccepted updates.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\chat_controller.dart:372:ref.invalidate(draftControllerProvider);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\customer_chat_screen.dart:17:import 'package:customer_app/features/project/draft_controller.dart';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\customer_chat_screen.dart:121:// C3.3: Build proposal metadata from draft line items.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\customer_chat_screen.dart:122:final draftState = ref.watch(draftControllerProvider).valueOrNull;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\chat\customer_chat_screen.dart:127:final lineItem = draftState?.lineItems
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:342:// If no entries (draft only), show the draft state
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:345:label: strings.timelineDraft,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_list_screen.dart:223:ProjectState.draft => strings.stateBadgeDraft,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_controller.dart:8://   AC #1: Prominent commit button when state is draft/negotiating
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:5://   AC #1: Prominent oxblood "ऑर्डर पक्का कीजिए" button from draft view
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:21:import 'package:customer_app/features/project/draft_controller.dart';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:57:final draftAsync = ref.watch(draftControllerProvider);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:79:_buildOrderSummary(context, theme, draftAsync),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:99:AsyncValue<DraftState> draftAsync,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:101:return draftAsync.when(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:106:data: (draftState) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:107:if (draftState.isEmpty) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:110:widget.strings.emptyDraftList,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\commit_screen.dart:117:final items = draftState.lineItems;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:2:// DraftController — Riverpod controller managing project draft state +
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:6://   AC #1: From SKU detail, tapping "add to list" creates a Project draft
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:8://          with state="draft"
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:11://   AC #5: Draft is visible in a "My List" section from landing
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:14:// The draft creation uses a direct Firestore set (creating the document),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:15:// which is permitted because the customer is the author of a new draft.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:29:/// State for the active draft project.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:30:class DraftState {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:31:const DraftState({
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:36:/// The underlying Project document (may be null if no draft exists yet).
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:39:/// Current line items in the draft. Kept in sync with Project.lineItems
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:44:/// True if no draft exists yet.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:47:/// The draft project ID, or null if no draft.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:50:DraftState copyWith({
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:54:return DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:61:/// Provider for the draft controller.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:62:final draftControllerProvider =
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:63:AsyncNotifierProvider<DraftController, DraftState>(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:64:DraftController.new,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:67:class DraftController extends AsyncNotifier<DraftState> {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:69:Future<DraftState> build() async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:70:// On build, check if there's an existing draft for this customer.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:74:return const DraftState(project: null, lineItems: []);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:80:// Query for existing draft projects by this customer.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:81:debugPrint('[DRAFT] querying drafts for uid=${user.uid}, shopId=$shopId');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:89:.where('state', isEqualTo: 'draft')
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:93:debugPrint('[DRAFT] query succeeded, docs=${query.docs.length}');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:95:debugPrint('[DRAFT] query FAILED: $e');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:96:debugPrint('[DRAFT] stack: $st');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:112:return DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:118:return const DraftState(project: null, lineItems: []);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:121:/// Add a SKU to the draft. Creates the Project document if it doesn't
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:129:// Check if SKU is already in the draft.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:148:// Create a new draft project.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:149:await _createDraftProject(updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:151:// Update the existing draft with the new line item.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:152:await _updateDraftLineItems(current.project!.projectId, updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:158:/// Remove a line item from the draft by lineItemId.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:161:/// document and resets draft state.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:175:state = const AsyncData(DraftState(project: null, lineItems: []));
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:186:await _updateDraftLineItems(current.project!.projectId, updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:213:await _updateDraftLineItems(current.project!.projectId, updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:219:/// (last-item removal), this re-creates the draft project.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:231:await _createDraftProject(updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:233:await _updateDraftLineItems(current.project!.projectId, updatedItems);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:237:/// Cancel the draft project entirely (draft -> cancelled).
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:238:Future<void> cancelDraft() async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:253:// Reset draft state.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:254:state = const AsyncData(DraftState(project: null, lineItems: []));
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:261:Future<void> _createDraftProject(List<LineItem> items) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:282:'state': 'draft',
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:331:state: ProjectState.draft,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:336:state = AsyncData(DraftState(project: project, lineItems: items));
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:339:Future<void> _updateDraftLineItems(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:347:// draft state, the customer is building their list. The security rules
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:348:// allow customer writes to lineItems when state == 'draft'. We write
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:376:/// removed. The security rule allows customer delete when state == 'draft'.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:2:// DraftListScreen — shows current draft line items with remove/quantity controls.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:4:// Per C3.1 AC #5: Draft is visible in a "My List" section accessible from
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:10:import 'package:customer_app/features/project/draft_controller.dart';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:16:/// Screen showing the customer's draft project line items.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:20:class DraftListScreen extends ConsumerWidget {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:21:/// Create the draft list screen.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:22:const DraftListScreen({
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:45:final draftAsync = ref.watch(draftControllerProvider);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:59:body: draftAsync.when(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:64:data: (draftState) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:65:if (draftState.isEmpty) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:68:return _buildItemsList(context, ref, theme, draftState);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:74:static int _computeTotal(DraftState draftState) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:75:return draftState.lineItems.fold<int>(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:96:strings.emptyDraftList,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:134:DraftState draftState,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:136:final items = draftState.lineItems;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:166:.read(draftControllerProvider.notifier)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:171:strings.draftItemRemoved(removedItem.skuName),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:174:label: strings.draftUndoRemove,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:181:.read(draftControllerProvider.notifier)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:188:child: _DraftLineItemTile(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:194:.read(draftControllerProvider.notifier)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:204:strings.draftQtyHighTitle,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:208:strings.draftQtyHighBody(qty, item.skuName),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:215:strings.draftQtyHighCancel,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:224:strings.draftQtyHighConfirm,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:237:.read(draftControllerProvider.notifier)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:246:_buildBottomBar(context, ref, theme, draftState),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:255:DraftState draftState,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:276:strings.draftTotalLabel,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:282:'\u20B9${formatInr(_computeTotal(draftState))}',
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:341:/// Individual line item tile in the draft list.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:342:class _DraftLineItemTile extends StatelessWidget {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_list_screen.dart:343:const _DraftLineItemTile({
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:15://   /draft                  → DraftListScreen + dock
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:46:import 'package:customer_app/features/project/draft_controller.dart';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:47:import 'package:customer_app/features/project/draft_list_screen.dart';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:180:onMyListTap: () => context.push('/draft'),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:261:onMyListTap: () => context.go('/draft'),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:272:// C3.1 — "My List" draft screen
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:274:path: '/draft',
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:284:child: DraftListScreen(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:288:// Navigate to chat once a draft project exists.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:289:final draftState =
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:290:ref.read(draftControllerProvider).valueOrNull;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:291:final projectId = draftState?.projectId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:298:final draftState =
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:299:ref.read(draftControllerProvider).valueOrNull;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:300:final projectId = draftState?.projectId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:573:.read(draftControllerProvider.notifier)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:576:context.push('/draft');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:581:final draft = innerRef
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:582:.read(draftControllerProvider)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:584:final projectId = draft?.projectId;
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:589:.read(draftControllerProvider.notifier)
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\routes\router.dart:592:context.push('/draft');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:2:// DraftController logic tests — C3.1 draft state management.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:4:// Tests the DraftState data class and pure logic. The Firestore-dependent
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:9://   1. DraftState.isEmpty when no project and no line items
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:10://   2. DraftState.isEmpty is false when line items are present
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:11://   3. DraftState.projectId returns correct value
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:12://   4. DraftState.copyWith preserves fields correctly
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:20:import 'package:customer_app/features/project/draft_controller.dart';
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:23:group('DraftState', () {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:25:const state = DraftState(project: null, lineItems: []);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:31:final state = DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:40:final original = DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:54:final original = DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:106:// C3.2 — Edit line items in draft
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:168:final state = DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:178:// The controller should reset to empty DraftState.
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:179:const emptyState = DraftState(project: null, lineItems: []);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:184:final state = DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:202:final state = DraftState(
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:213:const state = DraftState(project: null, lineItems: []);
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:339:state: ProjectState.draft,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:222:p.state != ProjectState.draft && p.state != ProjectState.cancelled)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:232:p.state != ProjectState.draft &&
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:10://   #1: SKU in active draft — snapshot preserved, new price for future drafts
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:52:// Exclude drafts and cancelled — shopkeeper only sees active orders.
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:262:ProjectState.draft => 'Draft',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:722:child: Text(strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:755:child: Text(strings.draftQtyHighConfirm),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:788:child: Text(strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:825:child: Text(strings.draftQtyHighConfirm),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:858:child: Text(strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:892:child: Text(strings.draftQtyHighConfirm),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:949:child: Text(strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1054:child: Text(strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:441:child: Text(_strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:566:child: Text(_strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:625:child: Text(_strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:343:child: Text(strings.draftQtyHighCancel),
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:39:test('draft → hidden', () {
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:40:expect(isMarkPaidVisibleFor(ProjectState.draft), isFalse);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:96:test('draft → hidden', () {
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:97:expect(isMarkDeliveredVisibleFor(ProjectState.draft), isFalse);
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:103://    `strings.draftQtyHighConfirm` which resolves to 'हाँ, जोड़िए'.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:189:///   3. Run any state migration (Decision Circle / Project draft / chat
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\auth_provider.dart:275:/// via `linkWithCredential` so the customer's draft Project, Decision
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\components\bharosa_landing\shopkeeper_presence_dock.dart:24:/// Called when the "My List" (draft) navigation target is tapped.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:185:// §4b — C3.1 + P2.4 + P2.5 Chat + Draft (Sprint 4)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:192:/// "My list" title for the draft list screen.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:211:// §4c — C3.2 Draft line item editing (Sprint 7)
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:216:String draftItemRemoved(String skuName);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:219:String get draftUndoRemove;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:222:String get draftQtyHighTitle;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:226:String draftQtyHighBody(int qty, String skuName);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:229:String get draftQtyHighConfirm;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:232:String get draftQtyHighCancel;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:234:/// Total amount label shown at bottom of draft list.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:235:String get draftTotalLabel;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:396:/// Empty draft / cart.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:397:String get emptyDraftList;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:772:/// Timeline: draft state.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:773:String get timelineDraft;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:791:/// State badge: draft.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:792:String get stateBadgeDraft;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:141:// ---- §4b C3.1 + P2.4 + P2.5 Chat + Draft ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:165:// ---- §4c C3.2 Draft line item editing ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:168:String draftItemRemoved(String skuName) => '$skuName removed';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:171:String get draftUndoRemove => 'Undo';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:174:String get draftQtyHighTitle => 'More than 10?';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:177:String draftQtyHighBody(int qty, String skuName) =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:181:String get draftQtyHighConfirm => 'Yes, add';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:184:String get draftQtyHighCancel => 'No';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:187:String get draftTotalLabel => 'Total';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:344:String get emptyDraftList =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:687:String get timelineDraft => 'Draft';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:720:String get stateBadgeDraft => 'Draft';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:147:// ---- §4b C3.1 + P2.4 + P2.5 Chat + Draft ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:171:// ---- §4c C3.2 Draft line item editing ----
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:174:String draftItemRemoved(String skuName) => '$skuName हटाई गई';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:177:String get draftUndoRemove => 'वापस लाइए';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:180:String get draftQtyHighTitle => '10 से ज़्यादा?';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:183:String draftQtyHighBody(int qty, String skuName) =>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:187:String get draftQtyHighConfirm => 'हाँ, जोड़िए';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:190:String get draftQtyHighCancel => 'नहीं';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:193:String get draftTotalLabel => 'कुल';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:349:String get emptyDraftList => 'आपकी सूची अभी खाली है। नीचे से कुछ चुनिए।';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:690:String get timelineDraft => 'ड्राफ़्ट';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:723:String get stateBadgeDraft => 'ड्राफ़्ट';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:18:/// except for the special `draft → cancelled` transition, gated by rule).
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:20:@JsonValue('draft')
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:21:draft,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:81:/// (special-cased `draft → cancelled` by customer is allowed via
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:83:@Default(ProjectState.draft) ProjectState state,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:112:/// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:37:/// (special-cased `draft → cancelled` by customer is allowed via
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:68:/// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:467:this.state = ProjectState.draft,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:513:/// (special-cased `draft → cancelled` by customer is allowed via
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:567:/// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:753:/// (special-cased `draft → cancelled` by customer is allowed via
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:796:/// One of: "upi", "cod", "bank_transfer", "udhaar". Null for draft.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:19:ProjectState.draft,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:87:ProjectState.draft: 'draft',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:46:/// is no longer in `draft` state is rejected by the security rule.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:68:/// The one cross-partition customer mutation: cancelling a draft Project.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:69:/// Gated by a security rule that checks `resource.data.state == 'draft'`
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:70:/// (PRD I6.12 edge case #1). If the Project has advanced past draft, this
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:85:/// The second cross-partition customer mutation: committing a draft Project.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:91:/// Security rule gate: `state in ['draft', 'negotiating'] &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:319:/// Operator cross-partition mutation: reverting a committed Project back to
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:320:/// `draft` (PRD I6.12 edge case #2). Writes an audit log entry to
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:323:/// **Revert discipline (fixed Sprint 2.1 code review finding B1):** ALL
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:325:/// be nulled when reverting, otherwise a Project that was paid/delivered/
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:326:/// closed and then reverted to draft would carry stale timestamps from
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:328:/// `state == 'draft'` → `paidAt == null AND deliveredAt == null AND
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:332:const factory ProjectOperatorRevertPatch({
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:333:required String revertedByUid,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:335:}) = _ProjectOperatorRevertPatch;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:337:const ProjectOperatorRevertPatch._();
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:340:'state': 'draft',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:341:// Null every downstream timestamp — the revert returns the Project
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:342:// to the draft state machine root, so any paidAt/deliveredAt/
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:348:// Reset the Triple Zero invariant field. A paid Project reverted
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:349:// to draft must not carry a non-zero amountReceivedByShop because
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:350:// the `paid` state is no longer reachable from `draft` without
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:354:// Without this, a paid project reverted to draft retains
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:358:// a new payment. paymentMethod is documented as null for drafts.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:361:// Audit trail — who reverted and why (written alongside the
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:363:'revertedByUid': revertedByUid,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:364:'revertReason': reason,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:20:/// is no longer in `draft` state is rejected by the security rule.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:123:/// is no longer in `draft` state is rejected by the security rule.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:171:/// is no longer in `draft` state is rejected by the security rule.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1472:mixin _$ProjectOperatorRevertPatch {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1473:String get revertedByUid => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1476:/// Create a copy of ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1479:$ProjectOperatorRevertPatchCopyWith<ProjectOperatorRevertPatch>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1484:abstract class $ProjectOperatorRevertPatchCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1485:factory $ProjectOperatorRevertPatchCopyWith(ProjectOperatorRevertPatch value,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1486:$Res Function(ProjectOperatorRevertPatch) then) =
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1487:_$ProjectOperatorRevertPatchCopyWithImpl<$Res,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1488:ProjectOperatorRevertPatch>;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1490:$Res call({String revertedByUid, String reason});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:$Val extends ProjectOperatorRevertPatch>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1496:implements $ProjectOperatorRevertPatchCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1497:_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:/// Create a copy of ProjectOperatorRevertPatch
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1509:Object? revertedByUid = null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1513:revertedByUid: null == revertedByUid
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1514:? _value.revertedByUid
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1515:: revertedByUid // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1526:abstract class _$$ProjectOperatorRevertPatchImplCopyWith<$Res>
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1527:implements $ProjectOperatorRevertPatchCopyWith<$Res> {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1528:factory _$$ProjectOperatorRevertPatchImplCopyWith(
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1529:_$ProjectOperatorRevertPatchImpl value,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1530:$Res Function(_$ProjectOperatorRevertPatchImpl) then) =
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1531:__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1534:$Res call({String revertedByUid, String reason});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1538:class __$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart -Pattern "applyOperator|Revert|revert|state: ProjectState.draft|draft" -Context 4,6 | ForEach-Object { $_.ToString() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 644ms:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:135:/// Mark Paid is the operator's only path to ProjectState.paid. It's available
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:136:/// for `committed` (operator collects cash / takes UPI in person) AND for
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:137:/// `awaitingVerification` (customer has claimed UPI/bank transfer; operator
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:138:/// confirms the receipt before tapping). The repo's
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:139:/// `applyOperatorMarkPaidPatch` accepts both source states; the rule layer
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:140:/// requires Triple Zero in the same write.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:141:bool isMarkPaidVisibleFor(ProjectState state) =>
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:142:    state == ProjectState.committed ||
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:143:    state == ProjectState.awaitingVerification;
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:144:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:145:/// Mark Delivered (close) is only available after Mark Paid has run, i.e.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:258:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:259:  Widget _buildHeader(Project project, AppStrings strings) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:260:    // CR #6: correct state labels — paid ≠ pending payment, cancelled ≠ action.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:261:    final stateLabel = switch (project.state) {
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:262:      ProjectState.draft => 'Draft',
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:263:      ProjectState.negotiating => strings.filterNegotiating,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:264:      ProjectState.committed => strings.filterCommitted,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:265:      ProjectState.paid => 'Paid',
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:266:      ProjectState.delivering => strings.filterDelivering,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:267:      ProjectState.awaitingVerification => strings.filterPendingPayment,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:268:      ProjectState.closed => strings.filterClosed,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:718:        ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:719:        actions: [
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:720:          TextButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:721:            onPressed: () => Navigator.of(ctx).pop(),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:722:            child: Text(strings.draftQtyHighCancel),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:723:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:724:          ElevatedButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:725:            onPressed: () async {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:726:              Navigator.of(ctx).pop();
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:727:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:728:              try {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:729:                // Phase 4 G3: repo from provider so widget tests can override
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:730:                // firestore.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:731:                final projectRepo = ref.read(projectRepoProvider);
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await projectRepo.applyOperatorPatch(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:733:                  project.projectId,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:734:                  const ProjectOperatorPatch(state: ProjectState.delivering),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:735:                );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:736:                if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:737:                  ScaffoldMessenger.of(context).showSnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:738:                    const SnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:751:            style: ElevatedButton.styleFrom(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:752:              backgroundColor: YugmaColors.primary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:753:              foregroundColor: YugmaColors.textOnPrimary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:754:            ),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:755:            child: Text(strings.draftQtyHighConfirm),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:756:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:757:        ],
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:758:      ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:759:    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:760:  }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:761:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:784:        ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:785:        actions: [
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:786:          TextButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:787:            onPressed: () => Navigator.of(ctx).pop(),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:788:            child: Text(strings.draftQtyHighCancel),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:789:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:790:          ElevatedButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:791:            onPressed: () async {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:792:              Navigator.of(ctx).pop();
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:793:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:794:              try {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:796:                // patch atomically sets state, paidAt, amountReceivedByShop,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:797:                // and paymentMethod inside a transaction that re-asserts
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:798:                // the Triple Zero invariant.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:799:                final projectRepo = ref.read(projectRepoProvider);
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:800:                await projectRepo.applyOperatorMarkPaidPatch(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:801:                  project.projectId,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:802:                  ProjectOperatorMarkPaidPatch(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:803:                    paymentMethod: project.paymentMethod ?? 'cash',
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:804:                  ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:805:                );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:806:                if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:821:            style: ElevatedButton.styleFrom(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:822:              backgroundColor: YugmaColors.primary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:823:              foregroundColor: YugmaColors.textOnPrimary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:824:            ),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:825:            child: Text(strings.draftQtyHighConfirm),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:826:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:827:        ],
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:828:      ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:829:    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:830:  }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:831:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:854:        ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:855:        actions: [
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:856:          TextButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:857:            onPressed: () => Navigator.of(ctx).pop(),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:858:            child: Text(strings.draftQtyHighCancel),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:859:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:860:          ElevatedButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:861:            onPressed: () async {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:862:              Navigator.of(ctx).pop();
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:863:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:864:              try {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:865:                // Phase 4 G3: repo from provider. Phase 3: typed close patch
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:866:                // re-asserts Triple Zero transactionally and back-fills
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:867:                // deliveredAt if needed.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:868:                final projectRepo = ref.read(projectRepoProvider);
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:869:                await projectRepo.applyOperatorClosePatch(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:870:                  project.projectId,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:871:                  const ProjectOperatorClosePatch(),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:872:                );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:873:                if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:874:                  ScaffoldMessenger.of(context).showSnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:875:                    SnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:888:            style: ElevatedButton.styleFrom(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:889:              backgroundColor: YugmaColors.primary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:890:              foregroundColor: YugmaColors.textOnPrimary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:891:            ),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:892:            child: Text(strings.draftQtyHighConfirm),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:893:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:894:        ],
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:895:      ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:896:    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:897:  }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:898:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:945:        ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:946:        actions: [
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:947:          TextButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:948:            onPressed: () => Navigator.of(ctx).pop(),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:949:            child: Text(strings.draftQtyHighCancel),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:950:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:951:          ElevatedButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:952:            onPressed: () async {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:953:              final balance = int.tryParse(balanceController.text.trim()) ?? 0;
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:954:              if (balance <= 0) return;
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:955:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1050:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1051:          actions: [
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1052:            TextButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1053:              onPressed: () => Navigator.of(ctx).pop(),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1054:              child: Text(strings.draftQtyHighCancel),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1055:            ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1056:            ElevatedButton(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1057:              onPressed: () async {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1058:                final amount = int.tryParse(amountController.text.trim()) ?? 0;
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1059:                if (amount <= 0) return;
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1060:

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path apps,packages -Recurse -Include *.dart -File | Select-String -Pattern \"ProjectOperatorPatch\\(["'^'"\\)]*state:\\s*ProjectState\\.draft|state:\\s*ProjectState\\.draft\" | ForEach-Object { \""'$($_.Path):$($_.LineNumber):$($_.Line.Trim())" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 6460ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\draft_controller.dart:331:state: ProjectState.draft,
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\draft_controller_test.dart:339:state: ProjectState.draft,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 492ms:
?? docs/reviews/codex-phase-6-r6-final.md
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show c8f1b583de23bd2831d752569aa4be6f4237e57d:firestore.rules | Select-String -Pattern "Operator updates" -Context 0,100 | ForEach-Object { $_.ToString() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 610ms:
>                         // --- Operator updates ---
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path apps,packages,tools -Recurse -Include *.dart,*.ts -File | Select-String -Pattern "udhaarLedgerId|decisionCircleId|customerVpa|paymentMethod" | ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line.Trim())" } | Select-Object -First 250' in C:\Alok\Business Projects\Almira-Project
 succeeded in 6525ms:
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\orders\order_detail_screen.dart:276:final label = project.udhaarLedgerId != null
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:262:Future<void> confirmPayment({String? customerVpa}) async {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart:277:ProjectCustomerPaymentPatch(customerVpa: customerVpa),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_screen.dart:421:flowState.project?.paymentMethod == 'cod') {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\lib\features\project\payment_screen.dart:434:flowState.project?.paymentMethod == 'cod')) {
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:10://   2. selectCod → stays committed, paymentMethod=cod, no money write
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:59:const ProjectCustomerPaymentPatch(customerVpa: 'sunita@okicici'),
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:63:expect(data['paymentMethod'], 'upi');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:76:expect(data['paymentMethod'], 'cod');
C:\Alok\Business Projects\Almira-Project\apps\customer_app\test\features\project\payment_controller_test.dart:94:expect(data['paymentMethod'], 'bank_transfer');
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:1363:paymentMethodErrors?: any;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:1374:interface PaymentMethodChangeEventInit extends PaymentRequestUpdateEventInit {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:1379:interface PaymentMethodData {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:10193:createEvent(eventInterface: "PaymentMethodChangeEvent"): PaymentMethodChangeEvent;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22834:* The **`PaymentMethodChangeEvent`** interface of the Payment Request API describes the PaymentRequest/paymentmethodchange_event event which is fired by some payment handlers when the user switches payment instruments (e.g., a user selects a 'store' card to make a purchase while using Apple Pay).
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22837:* [MDN Reference](https://developer.mozilla.org/docs/Web/API/PaymentMethodChangeEvent)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22839:interface PaymentMethodChangeEvent extends PaymentRequestUpdateEvent {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22841:* The read-only **`methodDetails`** property of the PaymentMethodChangeEvent interface is an object containing any data the payment handler may provide to describe the change the user has made to their payment method.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22843:* [MDN Reference](https://developer.mozilla.org/docs/Web/API/PaymentMethodChangeEvent/methodDetails)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22847:* The read-only **`methodName`** property of the PaymentMethodChangeEvent interface is a string which uniquely identifies the payment handler currently selected by the user.
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22849:* [MDN Reference](https://developer.mozilla.org/docs/Web/API/PaymentMethodChangeEvent/methodName)
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22854:declare var PaymentMethodChangeEvent: {
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22855:prototype: PaymentMethodChangeEvent;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22856:new(type: string, eventInitDict?: PaymentMethodChangeEventInit): PaymentMethodChangeEvent;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22860:"paymentmethodchange": PaymentMethodChangeEvent;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22878:/** [MDN Reference](https://developer.mozilla.org/docs/Web/API/PaymentRequest/paymentmethodchange_event) */
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22879:onpaymentmethodchange: ((this: PaymentRequest, ev: PaymentMethodChangeEvent) => any) | null;
C:\Alok\Business Projects\Almira-Project\apps\marketing_site\node_modules\typescript\lib\lib.dom.d.ts:22939:new(methodData: PaymentMethodData[], details: PaymentDetailsInit, options?: PaymentOptions): PaymentRequest;
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:242:(p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:317:project.paymentMethod == 'cod') ...[
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:429:if (project.customerVpa != null) ...[
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:432:project.customerVpa!,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:562:// unit testing. The mark-paid call forwards project.paymentMethod
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:616:// sets paymentMethod=cod + amountReceivedByShop=totalAmount), then
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:640:if (project.udhaarLedgerId != null) ...[
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:668:project.udhaarLedgerId == null) ...[
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:797:// and paymentMethod inside a transaction that re-asserts
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:803:paymentMethod: project.paymentMethod ?? 'cash',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1034:labelText: strings.udhaarPaymentMethodLabel,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1072:ledgerId: project.udhaarLedgerId!,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:323:labelText: strings.udhaarPaymentMethodLabel,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:33:.where('udhaarLedgerId', isEqualTo: ledger.ledgerId)
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:105:group('paymentMethod handoff to applyOperatorMarkPaidPatch', () {
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:106:// The screen's _confirmMarkPaid forwards `project.paymentMethod ?? 'cash'`
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:112:String resolveMethod(String? projectPaymentMethod) =>
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:113:projectPaymentMethod ?? 'cash';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:13://   1. An awaiting_verification project with paymentMethod=upi renders the
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:18://   4. The Firestore doc reflects state=paid, paymentMethod=upi,
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:60:'paymentMethod': 'upi',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:61:'customerVpa': 'sunita@okicici',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:124:expect(data['paymentMethod'], 'upi',
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:125:reason: 'mark-paid must preserve customer-claimed paymentMethod');
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\invoice\invoice_template.dart:114:final paymentMethodLabel = switch (project.paymentMethod) {
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\invoice\invoice_template.dart:194:if (paymentMethodLabel.isNotEmpty) ...[
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\invoice\invoice_template.dart:200:pw.Text(paymentMethodLabel, style: captionStyle),
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_base.dart:690:String get udhaarPaymentMethodLabel;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_en.dart:619:String get udhaarPaymentMethodLabel => 'Payment method';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\locale\strings_hi.dart:623:String get udhaarPaymentMethodLabel => 'किस तरह?';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, `udhaarLedgerId`,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:106:String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:109:String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:113:String? paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.dart:116:String? udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:62:String? get customerVpa => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:65:String? get decisionCircleId => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:69:String? get paymentMethod => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:72:String? get udhaarLedgerId => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:121:String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:122:String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:123:String? paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:124:String? udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:163:Object? customerVpa = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:164:Object? decisionCircleId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:165:Object? paymentMethod = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:166:Object? udhaarLedgerId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:238:customerVpa: freezed == customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:239:? _value.customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:240:: customerVpa // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:242:decisionCircleId: freezed == decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:243:? _value.decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:244:: decisionCircleId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:246:paymentMethod: freezed == paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:247:? _value.paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:248:: paymentMethod // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:250:udhaarLedgerId: freezed == udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:251:? _value.udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:252:: udhaarLedgerId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:302:String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:303:String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:304:String? paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:305:String? udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:342:Object? customerVpa = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:343:Object? decisionCircleId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:344:Object? paymentMethod = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:345:Object? udhaarLedgerId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:417:customerVpa: freezed == customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:418:? _value.customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:419:: customerVpa // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:421:decisionCircleId: freezed == decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:422:? _value.decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:423:: decisionCircleId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:425:paymentMethod: freezed == paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:426:? _value.paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:427:: paymentMethod // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:429:udhaarLedgerId: freezed == udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:430:? _value.udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:431:: udhaarLedgerId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:477:this.customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:478:this.decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:479:this.paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:480:this.udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:560:final String? customerVpa;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:564:final String? decisionCircleId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:569:final String? paymentMethod;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:573:final String? udhaarLedgerId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:599:return 'Project(projectId: $projectId, shopId: $shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: $updatedAt, createdAt: $createdAt)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:636:(identical(other.customerVpa, customerVpa) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:637:other.customerVpa == customerVpa) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:638:(identical(other.decisionCircleId, decisionCircleId) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:639:other.decisionCircleId == decisionCircleId) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:640:(identical(other.paymentMethod, paymentMethod) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:641:other.paymentMethod == paymentMethod) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:642:(identical(other.udhaarLedgerId, udhaarLedgerId) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:643:other.udhaarLedgerId == udhaarLedgerId) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:677:customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:678:decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:679:paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:680:udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:722:final String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:723:final String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:724:final String? paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:725:final String? udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:789:String? get customerVpa;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:793:String? get decisionCircleId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:798:String? get paymentMethod;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.freezed.dart:802:String? get udhaarLedgerId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:41:customerVpa: json['customerVpa'] as String?,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:42:decisionCircleId: json['decisionCircleId'] as String?,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:43:paymentMethod: json['paymentMethod'] as String?,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:44:udhaarLedgerId: json['udhaarLedgerId'] as String?,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:75:'customerVpa': instance.customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:76:'decisionCircleId': instance.decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:77:'paymentMethod': instance.paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project.g.dart:78:'udhaarLedgerId': instance.udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:139:/// state == 'awaiting_verification', paymentMethod ∈ {upi, bank_transfer},
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:140:/// affectedKeys ⊆ {state, paymentMethod, customerVpa, updatedAt}.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:145:String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:155:'paymentMethod': 'upi',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:156:if (customerVpa != null) 'customerVpa': customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:170:/// target state == 'committed', paymentMethod == 'cod', affectedKeys ⊆
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:171:/// {paymentMethod, updatedAt}.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:179:// Phase 3: paymentMethod-only; no state change.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:181:'paymentMethod': 'cod',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:202:'paymentMethod': 'bank_transfer',
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:231:String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:232:String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:233:String? paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:234:String? udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:258:if (customerVpa != null) out['customerVpa'] = customerVpa;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:259:if (decisionCircleId != null) out['decisionCircleId'] = decisionCircleId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:260:if (paymentMethod != null) out['paymentMethod'] = paymentMethod;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:261:if (udhaarLedgerId != null) out['udhaarLedgerId'] = udhaarLedgerId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:272:///   2. Asserts paymentMethod ∈ {cash, upi, cod, bank_transfer}
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:275:///      paymentMethod=arg in one atomic write.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:283:required String paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:290:bool get hasValidMethod => _allowedMethods.contains(paymentMethod);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:300:'paymentMethod': paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:355:// paymentMethod ('upi'/'cod'/'bank_transfer') and customerVpa, and
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:357:// `project.paymentMethod ?? 'cash'` — applying a stale method to
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:358:// a new payment. paymentMethod is documented as null for drafts.
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:359:'paymentMethod': null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart:360:'customerVpa': null,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:497:String? get customerVpa => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:514:$Res call({String? customerVpa});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:533:Object? customerVpa = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:536:customerVpa: freezed == customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:537:? _value.customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:538:: customerVpa // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:553:$Res call({String? customerVpa});
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:571:Object? customerVpa = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:574:customerVpa: freezed == customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:575:? _value.customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:576:: customerVpa // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:585:const _$ProjectCustomerPaymentPatchImpl({this.customerVpa}) : super._();
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:589:final String? customerVpa;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:593:return 'ProjectCustomerPaymentPatch(customerVpa: $customerVpa)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:601:(identical(other.customerVpa, customerVpa) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:602:other.customerVpa == customerVpa));
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:606:int get hashCode => Object.hash(runtimeType, customerVpa);
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:620:const factory _ProjectCustomerPaymentPatch({final String? customerVpa}) =
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:626:String? get customerVpa;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:802:String? get customerVpa => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:803:String? get decisionCircleId => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:804:String? get paymentMethod => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:805:String? get udhaarLedgerId => throw _privateConstructorUsedError;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:832:String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:833:String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:834:String? paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:835:String? udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:865:Object? customerVpa = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:866:Object? decisionCircleId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:867:Object? paymentMethod = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:868:Object? udhaarLedgerId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:912:customerVpa: freezed == customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:913:? _value.customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:914:: customerVpa // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:916:decisionCircleId: freezed == decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:917:? _value.decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:918:: decisionCircleId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:920:paymentMethod: freezed == paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:921:? _value.paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:922:: paymentMethod // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:924:udhaarLedgerId: freezed == udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:925:? _value.udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:926:: udhaarLedgerId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:955:String? customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:956:String? decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:957:String? paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:958:String? udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:985:Object? customerVpa = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:986:Object? decisionCircleId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:987:Object? paymentMethod = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:988:Object? udhaarLedgerId = freezed,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1032:customerVpa: freezed == customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1033:? _value.customerVpa
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1034:: customerVpa // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1036:decisionCircleId: freezed == decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1037:? _value.decisionCircleId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1038:: decisionCircleId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1040:paymentMethod: freezed == paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1041:? _value.paymentMethod
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1042:: paymentMethod // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1044:udhaarLedgerId: freezed == udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1045:? _value.udhaarLedgerId
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1046:: udhaarLedgerId // ignore: cast_nullable_to_non_nullable
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1070:this.customerVpa,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1071:this.decisionCircleId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1072:this.paymentMethod,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1073:this.udhaarLedgerId,
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1110:final String? customerVpa;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1112:final String? decisionCircleId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1114:final String? paymentMethod;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1116:final String? udhaarLedgerId;
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1122:return 'ProjectOperatorPatch(state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1148:(identical(other.customerVpa, customerVpa) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1149:other.customerVpa == customerVpa) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1150:(identical(other.decisionCircleId, decisionCircleId) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1151:other.decisionCircleId == decisionCircleId) &&
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1152:(identical(other.paymentMethod, paymentMethod) ||
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\models\project_patch.freezed.dart:1153:other.paymentMethod == paymentMethod) &&

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/models/project.dart -TotalCount 150' in C:\Alok\Business Projects\Almira-Project
 succeeded in 543ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart -Pattern "udhaarLedgerId|applyOperatorPatch|createUdhaar|udhaar" -Context 3,6 | ForEach-Object { $_.ToString() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 561ms:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:636:              ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:637:            ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:638:          ),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:639:        // C3.9: Record payment — visible when udhaar ledger exists.
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:640:        if (project.udhaarLedgerId != null) ...[
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:641:          const SizedBox(height: YugmaSpacing.s2),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:642:          SizedBox(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:643:            height: YugmaSpacing.s12,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:644:            child: OutlinedButton.icon(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:645:              onPressed: () =>
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:646:                  _showRecordPaymentDialog(context, ref, project, strings),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:647:              icon: const Icon(Icons.payments_outlined, size: 20),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:648:              label: Text(strings.udhaarRecordPaymentButton),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:649:              style: OutlinedButton.styleFrom(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:650:                foregroundColor: YugmaColors.accent,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:651:                side: BorderSide(color: YugmaColors.accent),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:652:                textStyle: TextStyle(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:653:                  fontFamily: YugmaFonts.devaBody,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:654:                  fontSize: YugmaTypeScale.body,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:661:            ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:662:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:663:        ],
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:664:        // C3.8: Udhaar khaata button — visible for committed/paid projects
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:665:        // that don't already have a ledger.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:666:        if ((project.state == ProjectState.committed ||
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:667:                project.state == ProjectState.paid) &&
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:668:            project.udhaarLedgerId == null) ...[
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:669:          const SizedBox(height: YugmaSpacing.s2),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:670:          SizedBox(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:671:            height: YugmaSpacing.s12,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:672:            child: OutlinedButton.icon(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:673:              onPressed: () =>
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:674:                  _showUdhaarDialog(context, ref, project, strings),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:675:              icon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:676:              label: Text(strings.udhaarStartButton),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:677:              style: OutlinedButton.styleFrom(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:678:                foregroundColor: YugmaColors.accent,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:679:                side: BorderSide(color: YugmaColors.accent),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:680:                textStyle: TextStyle(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:681:                  fontFamily: YugmaFonts.devaBody,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:682:                  fontSize: YugmaTypeScale.body,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:729:                // Phase 4 G3: repo from provider so widget tests can override
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:730:                // firestore.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:731:                final projectRepo = ref.read(projectRepoProvider);
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await projectRepo.applyOperatorPatch(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:733:                  project.projectId,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:734:                  const ProjectOperatorPatch(state: ProjectState.delivering),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:735:                );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:736:                if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:737:                  ScaffoldMessenger.of(context).showSnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:738:                    const SnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:896:    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:897:  }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:898:
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:899:  void _showUdhaarDialog(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:900:    BuildContext context,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:901:    WidgetRef ref,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:902:    Project project,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:903:    AppStrings strings,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:904:  ) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:905:    final todayController = TextEditingController();
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:912:      context: context,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:913:      builder: (ctx) => AlertDialog(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:914:        title: Text(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:915:          strings.udhaarStartButton,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:916:          style: TextStyle(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:917:            fontFamily: YugmaFonts.devaBody,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:918:            fontSize: YugmaTypeScale.bodyLarge,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:919:            fontWeight: FontWeight.w600,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:920:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:921:        ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:926:              controller: todayController,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:927:              keyboardType: TextInputType.number,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:928:              decoration: InputDecoration(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:929:                labelText: strings.udhaarTodayPaymentLabel,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:930:                labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:931:                prefixText: '₹ ',
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:932:              ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:933:            ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:934:            const SizedBox(height: YugmaSpacing.s3),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:935:            TextField(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:936:              controller: balanceController,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:937:              keyboardType: TextInputType.number,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:938:              decoration: InputDecoration(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:939:                labelText: strings.udhaarBalanceLabel,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:940:                labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:941:                prefixText: '₹ ',
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:942:              ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:943:            ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:944:          ],
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:945:        ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:955:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:956:              Navigator.of(ctx).pop();
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:957:
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:958:              final repo = UdhaarLedgerRepo(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:959:                firestore: FirebaseFirestore.instance,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:960:                shopIdProvider: ShopIdProvider(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:961:                  ref.read(shopIdProviderProvider).shopId,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:962:                ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:963:              );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:964:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:971:                );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:972:                if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:973:                  ScaffoldMessenger.of(context).showSnackBar(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:974:                    SnackBar(content: Text(strings.udhaarCreatedSuccess)),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:975:                  );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:976:                }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:977:              } catch (e) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:978:                if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:979:                  ScaffoldMessenger.of(context).showSnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:980:                    SnackBar(content: Text(e.toString())),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:986:              backgroundColor: YugmaColors.primary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:987:              foregroundColor: YugmaColors.textOnPrimary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:988:            ),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:989:            child: Text(strings.udhaarConfirmButton),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:990:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:991:        ],
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:992:      ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:993:    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:994:  }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:995:
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:996:  /// C3.9: Record a partial payment on the udhaar ledger.
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:997:  void _showRecordPaymentDialog(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:998:    BuildContext context,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:999:    WidgetRef ref,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1000:    Project project,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1001:    AppStrings strings,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1002:  ) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1008:      builder: (ctx) => StatefulBuilder(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1009:        builder: (ctx, setDialogState) => AlertDialog(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1010:          title: Text(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1011:            strings.udhaarRecordPaymentButton,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1012:            style: TextStyle(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1013:              fontFamily: YugmaFonts.devaBody,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1014:              fontSize: YugmaTypeScale.bodyLarge,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1015:              fontWeight: FontWeight.w600,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1016:            ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1017:          ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1022:                controller: amountController,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1023:                keyboardType: TextInputType.number,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1024:                decoration: InputDecoration(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1025:                  labelText: strings.udhaarAmountPaidLabel,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1026:                  labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1027:                  prefixText: '₹ ',
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1028:                ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1029:              ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1030:              const SizedBox(height: YugmaSpacing.s3),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1031:              DropdownButtonFormField<String>(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1032:                value: selectedMethod,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1033:                decoration: InputDecoration(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1034:                  labelText: strings.udhaarPaymentMethodLabel,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1035:                  labelStyle: TextStyle(fontFamily: YugmaFonts.devaBody),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1036:                ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1037:                items: const [
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1038:                  DropdownMenuItem(value: 'cash', child: Text('नकद')),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1039:                  DropdownMenuItem(value: 'upi', child: Text('UPI')),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1040:                  DropdownMenuItem(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1060:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1061:                Navigator.of(ctx).pop();
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1062:
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1063:                final repo = UdhaarLedgerRepo(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1064:                  firestore: FirebaseFirestore.instance,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1065:                  shopIdProvider: ShopIdProvider(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1066:                    ref.read(shopIdProviderProvider).shopId,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1067:                  ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1068:                );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1069:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1070:                try {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1071:                  await repo.recordPayment(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1072:                    ledgerId: project.udhaarLedgerId!,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1073:                    amount: amount,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1074:                    method: selectedMethod,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1075:                  );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1076:                  if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1077:                    ScaffoldMessenger.of(context).showSnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1078:                      SnackBar(
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1079:                        content: Text(strings.udhaarPaymentRecordedSuccess),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1080:                      ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1081:                    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1082:                  }
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1083:                } on UdhaarLedgerRepoException catch (e) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1084:                  if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1085:                    final msg = e.code == 'overpayment'
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1086:                        ? strings.udhaarOverpaymentError
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1087:                        : e.message;
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1088:                    ScaffoldMessenger.of(context).showSnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1089:                      SnackBar(content: Text(msg)),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1090:                    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1091:                  }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1092:                }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1095:                backgroundColor: YugmaColors.primary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1096:                foregroundColor: YugmaColors.textOnPrimary,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1097:              ),
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1098:              child: Text(strings.udhaarConfirmButton),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1099:            ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1100:          ],
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1101:        ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1102:      ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1103:    );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1104:  }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart -TotalCount 1000 | Select-Object -Skip 948 | Select-Object -First 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 624ms:
            child: Text(strings.draftQtyHighCancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final balance = int.tryParse(balanceController.text.trim()) ?? 0;
              if (balance <= 0) return;

              Navigator.of(ctx).pop();

              final repo = UdhaarLedgerRepo(
                firestore: FirebaseFirestore.instance,
                shopIdProvider: ShopIdProvider(
                  ref.read(shopIdProviderProvider).shopId,
                ),
              );

              try {
                await repo.createLedger(
                  projectId: project.projectId,
                  customerId: project.customerUid,
                  recordedAmount: balance,
                  runningBalance: balance,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(strings.udhaarCreatedSuccess)),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: YugmaColors.primary,
              foregroundColor: YugmaColors.textOnPrimary,
            ),
            child: Text(strings.udhaarConfirmButton),
          ),
        ],
      ),
    );
  }

  /// C3.9: Record a partial payment on the udhaar ledger.
  void _showRecordPaymentDialog(
    BuildContext context,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path packages,apps -Recurse -Include *.dart -File | Select-String -Pattern \"class UdhaarLedgerRepo|createLedger\\(\" -Context 4,12 | ForEach-Object { "'$_.ToString() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 5547ms:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:12:import '../models/udhaar_ledger.dart';
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:13:import '../models/udhaar_ledger_patch.dart';
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:14:import '../shop_id_provider.dart';
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:15:
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:16:class UdhaarLedgerRepoException implements Exception {
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:17:  const UdhaarLedgerRepoException(this.code, this.message);
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:18:  final String code;
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:19:  final String message;
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:20:  @override
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:21:  String toString() => 'UdhaarLedgerRepoException($code): $message';
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:22:}
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:23:
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:24:class UdhaarLedgerRepo {
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:25:  UdhaarLedgerRepo({
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:26:    required FirebaseFirestore firestore,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:27:    required ShopIdProvider shopIdProvider,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:28:  })  : _firestore = firestore,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:29:        _shopIdProvider = shopIdProvider;
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:30:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:31:  final FirebaseFirestore _firestore;
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:32:  final ShopIdProvider _shopIdProvider;
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:33:  static final Logger _log = Logger('UdhaarLedgerRepo');
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:34:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:35:  CollectionReference<Map<String, dynamic>> _collection() => _firestore
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:36:      .collection('shops')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:58:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:59:  /// Create a new udhaar ledger entry. Operator-only. Links the ledger
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:60:  /// to the project by setting `Project.udhaarLedgerId` in the same
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:61:  /// Firestore transaction (C3.8 AC #5 + #6).
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:62:  Future<String> createLedger({
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:63:    required String projectId,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:64:    required String customerId,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:65:    required int recordedAmount,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:66:    required int runningBalance,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:67:  }) async {
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:68:    final ledgerRef = _collection().doc();
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:69:    final projectRef = _firestore
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:70:        .collection('shops')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:71:        .doc(_shopIdProvider.shopId)
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:72:        .collection('projects')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:73:        .doc(projectId);
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:74:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:962:                ),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:963:              );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:964:
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:965:              try {
> C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:966:                await repo.createLedger(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:967:                  projectId: project.projectId,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:968:                  customerId: project.customerUid,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:969:                  recordedAmount: balance,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:970:                  runningBalance: balance,
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:971:                );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:972:                if (context.mounted) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:973:                  ScaffoldMessenger.of(context).showSnackBar(
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:974:                    SnackBar(content: Text(strings.udhaarCreatedSuccess)),
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:975:                  );
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:976:                }
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:977:              } catch (e) {
  C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:978:                if (context.mounted) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/repositories/udhaar_ledger_repo.dart -TotalCount 150 | Select-Object -Skip 58 | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 640ms:
  /// Create a new udhaar ledger entry. Operator-only. Links the ledger
  /// to the project by setting `Project.udhaarLedgerId` in the same
  /// Firestore transaction (C3.8 AC #5 + #6).
  Future<String> createLedger({
    required String projectId,
    required String customerId,
    required int recordedAmount,
    required int runningBalance,
  }) async {
    final ledgerRef = _collection().doc();
    final projectRef = _firestore
        .collection('shops')
        .doc(_shopIdProvider.shopId)
        .collection('projects')
        .doc(projectId);

    await _firestore.runTransaction((txn) async {
      final projectSnap = await txn.get(projectRef);
      if (!projectSnap.exists) {
        throw UdhaarLedgerRepoException(
          'project-not-found',
          'Project $projectId does not exist',
        );
      }

      // Create the ledger document.
      txn.set(ledgerRef, {
        'ledgerId': ledgerRef.id,
        'shopId': _shopIdProvider.shopId,
        'customerId': customerId,
        'recordedAmount': recordedAmount,
        'runningBalance': runningBalance,
        'partialPaymentReferences': <String>[],
        'reminderOptInByBhaiya': false,
        'reminderCountLifetime': 0,
        'reminderCadenceDays': 14,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Link to the project.
      txn.update(projectRef, {
        'udhaarLedgerId': ledgerRef.id,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    _log.info('udhaar ledger created: ${ledgerRef.id} for project=$projectId');
    return ledgerRef.id;
  }

  /// Record a partial payment. Decrements `runningBalance` atomically.
  /// If balance reaches 0, sets `closedAt`. (C3.9 AC #4 + #5)
  Future<void> recordPayment({
    required String ledgerId,
    required int amount,
    required String method,
    String? notes,
  }) async {
    final ref = _collection().doc(ledgerId);

    await _firestore.runTransaction((txn) async {
      final snap = await txn.get(ref);
      if (!snap.exists) {
        throw UdhaarLedgerRepoException(
          'not-found',
          'Ledger $ledgerId does not exist',
        );
      }

      final data = snap.data()!;
      final currentBalance = (data['runningBalance'] as num?)?.toInt() ?? 0;

      // C3.9 Edge #1: reject overpayment.
      if (amount > currentBalance) {
        throw UdhaarLedgerRepoException(
          'overpayment',
          'Payment $amount exceeds balance $currentBalance',
        );
      }


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/test/cross_tenant_integrity_test.dart -TotalCount 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 567ms:
// =============================================================================
// cross_tenant_integrity_test.dart
//
// Dart-side SHAPE test that complements the TS rules test at
// `tools/src/cross_tenant_integrity.test.ts`.
//
// Division of responsibility:
//   - THE actual Firestore security rule enforcement test is the TS one
//     (uses @firebase/rules-unit-testing against the emulator to verify the
//     real rule file rejects cross-tenant reads/writes). SAD Â§6 v1.0.4.
//   - This Dart test verifies SHAPE invariants of the model + repository
//     layer that cannot be expressed in rules: every model has a `shopId`
//     field, every repository write method takes a typed patch (not a
//     `Map<String, dynamic>`), no model exposes a public raw-map setter,
//     Project has the `amountReceivedByShop` invariant, and the three
//     partition patch classes exist and are distinct types.
//
// The two tests run together in CI (`ci-cross-tenant-test.yml`). Either
// failing blocks the build. Both are mandatory per PRD I6.4 + I6.12.
// =============================================================================

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lib_core/src/models/chat_thread.dart';
import 'package:lib_core/src/models/customer.dart';
import 'package:lib_core/src/models/customer_memory.dart';
import 'package:lib_core/src/models/line_item.dart';
import 'package:lib_core/src/models/project.dart';
import 'package:lib_core/src/models/project_patch.dart';
import 'package:lib_core/src/models/shop.dart';
import 'package:lib_core/src/models/udhaar_ledger.dart';
import 'package:lib_core/src/models/udhaar_ledger_patch.dart';
import 'package:lib_core/src/repositories/project_repo.dart';
import 'package:lib_core/src/shop_id_provider.dart';

void main() {
  group('Cross-tenant integrity â€” SHAPE invariants', () {
    // -------------------------------------------------------------------------
    // Every model has a shopId field (per ADR-003 multi-tenant scoping)
    // -------------------------------------------------------------------------

    group('every model carries shopId', () {
      test('Shop has shopId', () {
        final now = DateTime.now();
        final shop = Shop(
          shopId: 'sunil-trading-company',
          brandName: 'Sunil Trading Company',
          brandNameDevanagari: 'à¤¸à¥à¤¨à¥€à¤² à¤Ÿà¥à¤°à¥‡à¤¡à¤¿à¤‚à¤— à¤•à¤‚à¤ªà¤¨à¥€',
          ownerUid: 'op-1',
          market: 'Harringtonganj, Ayodhya',
          createdAt: now,
          activeFromDay: now,
        );
        expect(shop.shopId, isNotEmpty);
      });

      test('Customer has shopId', () {
        final cust = Customer(
          shopId: 'sunil-trading-company',
          customerId: 'c1',
          createdAt: DateTime.now(),
        );
        expect(cust.shopId, isNotEmpty);
        expect(cust.previousProjectIds, isEmpty);
      });

      test('Project has shopId', () {
        final proj = Project(
          projectId: 'p1',
          shopId: 'sunil-trading-company',
          customerId: 'c1',
          customerUid: 'uid-1',
          createdAt: DateTime.now(),
        );
        expect(proj.shopId, isNotEmpty);
      });

      test('ChatThread has shopId', () {
        final thread = ChatThread(
          threadId: 't1',
          shopId: 'sunil-trading-company',
          projectId: 'p1',
          customerUid: 'uid-1',
          customerDisplayName: 'Test',
          participantUids: const ['uid-1'],
          createdAt: DateTime.now(),
        );
        expect(thread.shopId, isNotEmpty);
      });

      // S4.9 AC #4: CustomerMemory has shopId + customer cannot read it
      test('CustomerMemory has shopId', () {
        final mem = CustomerMemory(
          customerUid: 'cust_001',
          shopId: 'sunil-trading-company',
          notes: 'test',
        );
        expect(mem.shopId, isNotEmpty);
      });

      test('UdhaarLedger has shopId', () {
        final udh = UdhaarLedger(
          ledgerId: 'u1',
          shopId: 'sunil-trading-company',
          customerId: 'c1',
          recordedAmount: 10000,
          runningBalance: 10000,
        );
        expect(udh.shopId, isNotEmpty);
      });
    });

    // -------------------------------------------------------------------------
    // Shop lifecycle (ADR-013) â€” only `active` is writable from client
    // -------------------------------------------------------------------------

    group('Shop lifecycle state machine', () {
      test('active is writable', () {
        final shop = _minimalShop(lifecycle: ShopLifecycle.active);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/test/cross_tenant_integrity_test.dart -Pattern "fakeFirestore|repo|shopIdProvider" -Context 2,5 | Select-Object -First 50 | ForEach-Object { $_.ToString() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 516ms:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:9://     (uses @firebase/rules-unit-testing against the emulator to verify the
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:10://     real rule file rejects cross-tenant reads/writes). SAD §6 v1.0.4.
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:11://   - This Dart test verifies SHAPE invariants of the model + repository
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:12://     layer that cannot be expressed in rules: every model has a `shopId`
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:13://     field, every repository write method takes a typed patch (not a
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:14://     `Map<String, dynamic>`), no model exposes a public raw-map setter,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:15://     Project has the `amountReceivedByShop` invariant, and the three
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:16://     partition patch classes exist and are distinct types.
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:17://
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:18:// The two tests run together in CI (`ci-cross-tenant-test.yml`). Either
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:32:import 'package:lib_core/src/models/udhaar_ledger.dart';
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:33:import 'package:lib_core/src/models/udhaar_ledger_patch.dart';
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:34:import 'package:lib_core/src/repositories/project_repo.dart';
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:35:import 'package:lib_core/src/shop_id_provider.dart';
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:36:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:37:void main() {
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:38:  group('Cross-tenant integrity — SHAPE invariants', () {
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:39:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:278:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:279:    // -------------------------------------------------------------------------
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:280:    // ProjectRepo partition enforcement — fake_cloud_firestore shape test
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:281:    // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:282:
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:283:    group('ProjectRepo enforces partition at write time', () {
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:284:      late FakeFirebaseFirestore fakeFirestore;
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:285:      late ProjectRepo repo;
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:286:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:287:      setUp(() {
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:288:        fakeFirestore = FakeFirebaseFirestore();
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:289:        repo = ProjectRepo(
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:290:          firestore: fakeFirestore,
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:291:          shopIdProvider: const ShopIdProvider('sunil-trading-company'),
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:292:        );
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:293:      });
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:294:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:295:      test(
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:296:          'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:299:        // applyOperatorRevertPatch must live under the SAME shopId path
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:300:        // that the project does. Proves the new method respects the
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:301:        // tenant scoping that the rest of ProjectRepo enforces.
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:302:        const shopId = 'sunil-trading-company';
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:303:        await fakeFirestore
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:304:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:305:            .doc(shopId)
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:306:            .collection('projects')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:307:            .doc('p-revert-shape')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:308:            .set(<String, Object?>{
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:317:        });
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:318:
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:319:        await repo.applyOperatorRevertPatch(
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:320:          'p-revert-shape',
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:321:          const ProjectOperatorRevertPatch(
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:322:            revertedByUid: 'op-shape',
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:323:            reason: 'shape test',
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:324:          ),
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:326:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:327:        // Audit row must exist in this tenant's namespace.
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:328:        final ownAudits = await fakeFirestore
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:329:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:330:            .doc(shopId)
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:331:            .collection('system')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:332:            .doc('project_reverts')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:333:            .collection('history')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:339:
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:340:        // No audit row leaks into a foreign tenant's namespace.
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:341:        final foreignAudits = await fakeFirestore
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:342:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:343:            .doc('shop_intruder')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:344:            .collection('system')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:345:            .doc('project_reverts')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:346:            .collection('history')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:351:      test('applyCustomerPatch only writes customer-owned fields', () async {
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:352:        // Seed a project first.
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:353:        await fakeFirestore
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:354:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:355:            .doc('sunil-trading-company')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:356:            .collection('projects')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:357:            .doc('p1')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:358:            .set(<String, Object?>{
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:364:        });
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:365:
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:366:        await repo.applyCustomerPatch(
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:367:          'p1',
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:368:          const ProjectCustomerPatch(
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:369:            occasion: 'shaadi',
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:370:            unreadCountForCustomer: 0,
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:371:          ),
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:372:        );
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:373:
> C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:374:        final snap = await fakeFirestore
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:375:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:376:            .doc('sunil-trading-company')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:377:            .collection('projects')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:378:            .doc('p1')
  C:\Alok\Business Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart:379:            .get();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path packages/lib_core -Force | Select-Object Name; Get-Content packages/lib_core/pubspec.yaml -TotalCount 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 536ms:

Name                         
----                         
.dart_tool                   
build                        
lib                          
test                         
.flutter-plugins-dependencies
analysis_options.yaml        
build.yaml                   
melos_lib_core.iml           
pubspec.lock                 
pubspec.yaml                 
README.md                    
name: lib_core
description: Yugma Dukaan shared core â€” models, adapters, repositories, theme, locale.
version: 0.1.0
publish_to: none

environment:
  sdk: ^3.5.0
  flutter: ">=3.24.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # ---- Firebase ----
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
  firebase_storage: ^12.3.4
  firebase_remote_config: ^5.1.3
  firebase_app_check: ^0.3.1+5
  firebase_crashlytics: ^4.1.3
  firebase_analytics: ^11.3.3
  firebase_performance: ^0.10.0+8
  cloud_functions: ^5.1.3

  # ---- Auth helpers ----
  google_sign_in: ^6.2.1

  # ---- State + DI ----
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # ---- Models / codegen ----
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

  # ---- Routing ----
  go_router: ^14.3.0

  # ---- Localization ----
  intl: ^0.20.2

  # ---- Networking ----
  http: ^1.2.2

  # ---- PDF generation (B1.13 Devanagari receipt â€” client-side per ADR-015) ----
  pdf: ^3.11.1

  # ---- Connectivity (D-8 offline banner) ----
  connectivity_plus: ^6.0.0

  # ---- Shimmer (loading skeletons) ----
  shimmer: ^3.0.0

  # ---- Deep linking (WS1: TenantResolver) ----
  app_links: ^6.3.4

  # ---- Persistence (WS1: TenantResolver) ----
  shared_preferences: ^2.3.3

  # ---- Logging ----
  logging: ^1.2.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

  # ---- Codegen ----
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  riverpod_generator: ^2.4.3
  custom_lint: ^0.7.3
  riverpod_lint: ^2.3.13

  # ---- Test mocks ----
  mocktail: ^1.0.4



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'flutter test test/repositories/project_repo_test.dart' in C:\Alok\Business Projects\Almira-Project\packages\lib_core
2026-05-02T15:19:27.337757Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120284 milliseconds

 exited 124 in 120284ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules -TotalCount 20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 595ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts -TotalCount 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 540ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/src/cross_tenant_integrity.test.ts -Pattern "function ctxAs|ctxAsShopOperator|authenticatedContext" -Context 0,10 | ForEach-Object { $_.ToString() }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 525ms:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:305:function ctxAsShopOperator(shopId: string) {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:306:  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:307:    shopId,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:308:    // Canonical role per Dart enum + rule helper (drift §15.2.C).
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:309:    role: 'bhaiya',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:310:    firebase: { sign_in_provider: 'google.com' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:311:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:312:}
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:313:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:314:function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:315:  return testEnv.authenticatedContext(uid, {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:316:    shopId,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:317:    firebase: { sign_in_provider: 'phone' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:318:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:319:}
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:320:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:321:async function setShopLifecycle(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:322:  shopId: string,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:323:  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:324:): Promise<void> {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:325:  await testEnv.withSecurityRulesDisabled(async (ctx) => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:378:        const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:379:        await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:380:          db.collection('shops').doc('shop_0').collection(collection).get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:381:        );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:382:      },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:383:    );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:384:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:385:    test.each(PUBLIC_SUB_COLLECTIONS)(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:386:      'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:387:      async (collection) => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:388:        // Theme + feature-flag mirrors are intentionally signed-in-readable
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:393:        const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:394:        await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:395:          db.collection('shops').doc('shop_0').collection(collection).get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:396:        );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:397:      },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:398:    );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:399:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:400:    test('shop_1 operator CAN read /shops/shop_0 doc (public by design)',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:401:      async () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:402:        // The shop doc itself (brandName, ownerUid, lifecycle) is public
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:403:        // for marketing site discovery. PII lives under shop-scoped
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:406:        const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:407:        await assertSucceeds(db.collection('shops').doc('shop_0').get());
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:408:      },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:409:    );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:410:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:411:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:412:  // ---- AC #6: cross-tenant WRITE rejection ----
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:413:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:414:  describe('shop_1 operator → shop_0 writes', () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:415:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', async () => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:416:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:417:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:418:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:419:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:420:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:421:          .collection('udhaarLedger')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:422:          .add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:423:            shopId: 'shop_0',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:424:            customerId: 'malicious',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:425:            recordedAmount: 999,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:426:            runningBalance: 999,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:432:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:433:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:434:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:435:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:436:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:437:          .collection('theme')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:438:          .doc('current')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:439:          .update({ primaryColor: '#FF0000' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:440:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:441:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:442:  });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:448:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:449:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:450:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:451:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:452:    test('shop_1 operator can read /shops/shop_1/theme/current', async () => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:453:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:454:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:455:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:456:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:457:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:458:          .collection('theme')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:459:          .doc('current')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:460:          .get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:461:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:462:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:463:  });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:482:        const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:483:        await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:484:          db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:485:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:486:            .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:487:            .collection('udhaarLedger')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:488:            .add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:489:              shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:490:              customerId: 'cust-1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:491:              recordedAmount: 10000,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:492:              runningBalance: 10000,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:500:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:501:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:502:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:503:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:504:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:505:          .collection('udhaarLedger')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:506:          .add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:507:            shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:508:            customerId: 'cust-1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:509:            recordedAmount: 5000,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:510:            runningBalance: 5000,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:522:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:523:      await assertFails(db.collection('martian_data').doc('any').get());
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:524:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:525:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:526:    test('unauthenticated user cannot read any shop', async () => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:527:      const db = testEnv.unauthenticatedContext().firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:528:      await assertFails(db.collection('shops').doc('shop_1').get());
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:529:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:530:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:531:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:532:  // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:533:  // SAD v1.0.4 ADR-013 — Shop lifecycle write-freeze (R16 / DPDP Act)
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:534:  // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:535:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:536:  describe('shop lifecycle write-freeze (ADR-013)', () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:537:    test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:541:        const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:542:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:543:        await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:544:          db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:545:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:546:            .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:547:            .collection('udhaarLedger')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:548:            .add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:549:              shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:550:              customerId: 'cust-1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:551:              recordedAmount: 5000,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:560:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:561:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:562:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:563:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:564:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:565:          .collection('udhaarLedger')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:566:          .add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:567:            shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:568:            customerId: 'cust-1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:569:            recordedAmount: 5000,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:570:            runningBalance: 5000,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:577:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:578:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:579:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:580:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:581:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:582:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:583:          .collection('theme')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:584:          .doc('current')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:585:          .update({ primaryColor: '#FF0000' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:586:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:587:    });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:591:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:592:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:593:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:594:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:595:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:596:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:597:  // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:598:  // PRD I6.12 AC #5(b) + #5(c) + #6 — partition-discipline rule enforcement
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:599:  // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:600:  //
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:601:  // These tests verify that the Firestore security rule layer (not just the
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:621:        const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:622:        // Walk through every forbidden field individually — confirms that
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:623:        // the rule's hasForbiddenUdhaarFields() helper is exhaustive AND
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:624:        // that the rule layer rejects regardless of the operator's tier.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:625:        // This is the multi-day offline replay invariant: even if a
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:626:        // compromised client construction bypasses the Dart partition
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:627:        // patches and builds a raw Map with forbidden fields, the rule
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:628:        // layer blocks it.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:629:        for (const field of [
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:630:          'interest',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:631:          'interestRate',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:660:        const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:661:        await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:662:          db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:663:            .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:664:            .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:665:            .collection('udhaarLedger')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:666:            .add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:667:              shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:668:              customerId: 'cust-1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:669:              recordedAmount: 10000,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:670:              runningBalance: 7500,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:756:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:757:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:758:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:759:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:760:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:761:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:762:          .doc('p-tz-ok')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:763:          .update({ state: 'closed', updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:764:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:765:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:766:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:769:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:770:      // The threat model: a REST client bypassing the Dart typed patches
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:771:      // tries to close while the shop received less than totalAmount.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:772:      // Dart-side `Project.zeroCommissionSatisfied` would catch this in
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:773:      // the in-process patch path; this assertion proves the rule layer
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:774:      // catches it independently.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:775:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:776:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:777:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:778:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:779:          .collection('projects')
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:787:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:788:      // Same write that closes also corrects amountReceivedByShop to
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:789:      // match totalAmount → invariant satisfied at write time.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:790:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:791:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:792:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:793:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:794:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:795:          .doc('p-tz-fix')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:796:          .update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:797:            state: 'closed',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:809:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:810:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:811:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:812:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:813:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:814:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:815:          .doc('p-tz-draft')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:816:          .update({ totalAmount: 26000, updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:817:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:818:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:819:  });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:823:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:824:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:825:        db.collection('shops').doc('shop_0').collection('feedback').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:826:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:827:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:828:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:829:    test('shop_1 operator can read own shop_1 feedback', async () => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:830:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:831:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:832:        db.collection('shops').doc('shop_1').collection('feedback').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:833:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:834:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:835:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:836:    test('customer can create own customer_nps feedback', async () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:837:      const uid = 'cust-shop_1-uid';
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:838:      const db = ctxAsCustomer('shop_1', uid).firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:839:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:840:      await assertSucceeds(
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:900:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:901:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:902:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:903:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:904:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:905:          .collection('feedback')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:906:          .doc('fb-seed-nps')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:907:          .update({ score: 1 }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:908:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:909:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:910:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:912:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:913:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:914:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:915:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:916:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:917:          .collection('feedback')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:918:          .doc('fb-seed-nps')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:919:          .delete(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:920:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:921:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:922:  });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:932:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:933:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:934:        db.collection('shops').doc('shop_0').collection('chatThreads').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:935:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:936:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:937:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:938:    test('shop_1 operator can read /shops/shop_1/chatThreads (own shop — no false positive)', async () => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:939:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:940:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:941:        db.collection('shops').doc('shop_1').collection('chatThreads').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:942:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:943:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:944:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:945:    test('shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)', async () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:946:      // Simulates an anonymous customer (pre-OTP) who has no shopId token
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:947:      // claim but whose UID matches the customerUid stored on the thread.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:948:      const uid = 'cust-shop_0-uid';
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:949:      const db = testEnv
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:950:        .authenticatedContext(uid, {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:951:          firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:952:          // Intentionally no shopId claim — anonymous users don't have it.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:953:        })
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:954:        .firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:955:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:956:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:957:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:958:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:959:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:960:          .doc('thread-p1')
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:974:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:975:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:976:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:977:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:978:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:979:          .collection('decision_circles')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:980:          .get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:981:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:982:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:983:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:984:    test('shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)', async () => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:985:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:986:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:987:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:988:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:989:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:990:          .collection('decision_circles')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:991:          .get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:992:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:993:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:994:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:995:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1006:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1007:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1008:        db.collection('system').doc('audit_results').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1009:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1010:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1011:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1012:    test('anonymous customer cannot read /system/audit_results', async () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1013:      const db = testEnv
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1014:        .authenticatedContext('anon-cust-1', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1015:          firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1016:          // No shopId, no yugmaAdmin — anonymous customers have neither.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1017:        })
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1018:        .firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1019:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1020:        db.collection('system').doc('audit_results').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1021:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1022:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1023:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1024:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1103:        const db = ctxAsShopOperator('shop_2').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1104:        await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1105:          db.collection('shops').doc('shop_0').collection(collection).get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1106:        );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1107:      },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1108:    );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1109:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1110:    test.each(PRIVATE_SUB_COLLECTIONS)(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1111:      'shop_2 operator cannot read /shops/shop_1/%s',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1112:      async (collection) => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1113:        const db = ctxAsShopOperator('shop_2').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1114:        await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1115:          db.collection('shops').doc('shop_1').collection(collection).get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1116:        );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1117:      },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1118:    );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1119:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1120:    test('shop_2 operator can read own /shops/shop_2 doc (no false positive)', async () => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1121:      const db = ctxAsShopOperator('shop_2').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1122:      await assertSucceeds(db.collection('shops').doc('shop_2').get());
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1123:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1124:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1125:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1126:  // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1127:  // Phase 1 — cross-tenant write hardening
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1128:  // These tests are RED against the pre-Phase-1 rules. Each asserts a write
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1129:  // that must be denied but was previously allowed due to missing guards.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1130:  // -------------------------------------------------------------------------
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1131:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1136:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1137:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1138:        db.collection('shops').doc('shop_0').collection('projects').add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1139:          shopId: 'shop_0',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1140:          customerUid: 'op-shop_1-owner',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1141:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1142:          totalAmount: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1143:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1144:          lineItems: [],
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1145:          createdAt: new Date(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1146:        }),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1151:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1152:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1153:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1154:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1155:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1156:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1157:          .doc('proj-seed')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1158:          .update({ shopId: 'shop_1', updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1159:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1160:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1161:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1163:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1164:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1165:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1166:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1167:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1168:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1169:          .doc('proj-seed')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1170:          .update({ customerUid: 'op-shop_0-owner', updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1171:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1172:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1173:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1185:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1186:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1187:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1188:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1189:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1190:        db.doc('shops/shop_1/projects/p1').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1191:          projectId: 'p1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1192:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1193:          customerUid: 'alice', // matches caller
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1194:          customerId: 'mallory', // does NOT match caller — should be rejected
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1195:          state: 'draft',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1209:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1210:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1211:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1212:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1213:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1214:        db.doc('shops/shop_1/projects/p2').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1215:          projectId: 'p2',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1216:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1217:          customerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1218:          customerId: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1219:          state: 'draft',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1236:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1237:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1238:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1239:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1240:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1241:        db.doc('shops/shop_1/projects/p2b').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1242:          projectId: 'p2b',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1243:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1244:          customerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1245:          customerId: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1246:          state: 'draft',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1260:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1261:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1262:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1263:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1264:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1265:        db.doc('shops/shop_1/projects/p3').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1266:          projectId: 'p3',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1267:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1268:          customerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1269:          customerId: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1270:          state: 'draft',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1291:      const ctx = testEnv.authenticatedContext('google-no-claim', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1292:        firebase: { sign_in_provider: 'google.com' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1293:        // Intentionally NO shopId claim — simulates a Google-signed
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1294:        // operator before provisionNewShop / signupNewOperator finishes
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1295:        // issuing their claim, or a random Google user trying to write.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1296:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1297:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1298:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1299:        db.doc('shops/shop_1/projects/p-noclaim').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1300:          projectId: 'p-noclaim',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1301:          shopId: 'shop_1',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1325:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1326:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1327:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1328:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1329:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1330:        db.doc('shops/shop_2/projects/p-frozen').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1331:          projectId: 'p-frozen',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1332:          shopId: 'shop_2',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1333:          customerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1334:          customerId: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1335:          state: 'draft',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1379:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1380:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1381:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1382:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1383:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1384:        db.doc('shops/shop_1/projects/p-anon-commit').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1385:          state: 'committed',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1386:          committedAt: new Date(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1387:          updatedAt: new Date(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1388:        }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1389:      );
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1401:      const ctx = testEnv.authenticatedContext('returning-customer', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1402:        firebase: { sign_in_provider: 'phone' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1403:        // Intentionally NO shopId claim — auth flow does not issue one
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1404:        // for customer UIDs. This is the production state for any
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1405:        // customer who signed in via OTP after browsing anonymously.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1406:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1407:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1408:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1409:        db.doc('shops/shop_1/projects/p-returning').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1410:          projectId: 'p-returning',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1411:          shopId: 'shop_1',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1431:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1432:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1433:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1434:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1435:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1436:        db.doc('shops/shop_1/projects/p4').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1437:          projectId: 'p4',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1438:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1439:          customerId: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1440:          customerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1441:          state: 'draft',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1457:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1458:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1459:        db.collection('shops').doc('shop_0').collection('chatThreads').add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1460:          shopId: 'shop_0',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1461:          customerUid: 'op-shop_1-owner',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1462:          participantUids: [],
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1463:          createdAt: new Date(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1464:        }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1465:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1466:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1467:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1494:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1495:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1496:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1497:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1498:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1499:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1500:          .doc('thread-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1501:          .update({ shopId: 'shop_1' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1502:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1503:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1504:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1506:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1507:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1508:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1509:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1510:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1511:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1512:          .doc('thread-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1513:          .update({ customerUid: 'attacker-uid' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1514:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1515:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1516:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1519:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1520:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1521:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1522:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1523:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1524:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1525:          .doc('thread-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1527:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1528:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1529:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1531:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1532:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1533:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1534:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1535:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1536:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1537:          .doc('thread-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1539:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1540:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1541:  });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1545:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1546:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1547:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1548:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1549:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1550:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1551:          .doc('thread-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1552:          .collection('messages')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1553:          .add({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1554:            authorUid: 'op-shop_1-owner',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1555:            text: 'Intruder message',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1565:        .authenticatedContext('stranger-uid', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1566:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1567:          firebase: { sign_in_provider: 'phone' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1568:        })
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1569:        .firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1570:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1571:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1572:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1573:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1574:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1575:          .doc('thread-p1')
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1709:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1710:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1711:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1712:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1713:      // No /projects/proj-1 exists. DC create with dcId == 'proj-1' must be denied.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1714:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1715:        db.doc('shops/shop_1/decision_circles/proj-1').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1716:          projectId: 'proj-1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1717:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1718:          primaryCustomerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1719:          participants: [],
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1738:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1739:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1740:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1741:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1742:      // Project owned by bob; alice tries to create DC for it. Denied.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1743:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1744:        db.doc('shops/shop_1/decision_circles/proj-2').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1745:          projectId: 'proj-2',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1746:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1747:          primaryCustomerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1748:          participants: [],
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1767:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1768:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1769:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1770:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1771:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1772:        db.doc('shops/shop_1/decision_circles/proj-3').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1773:          projectId: 'proj-3',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1774:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1775:          primaryCustomerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1776:          participants: [],
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1777:          createdAt: new Date(),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1795:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1796:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1797:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1798:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1799:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1800:        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1801:          projectId: 'someone-elses-project', // body lies about projectId
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1802:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1803:          primaryCustomerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1804:          participants: [],
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1805:          createdAt: new Date(),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1823:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1824:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1825:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1826:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1827:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1828:        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1829:          projectId: 'proj-r3b',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1830:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1831:          primaryCustomerUid: 'mallory', // body claims a different primary
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1832:          participants: [],
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1833:          createdAt: new Date(),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1851:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1852:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1853:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1854:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1855:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1856:        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1857:          projectId: 'proj-r3c',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1858:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1859:          primaryCustomerUid: 'alice',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1860:          participants: [],
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1861:          createdAt: new Date(),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1871:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1872:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1873:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1874:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1875:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1876:          .collection('decision_circles')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1877:          .doc('dc-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1878:          .update({ creatorUid: 'attacker', shopId: 'shop_0' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1879:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1880:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1881:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1883:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1884:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1885:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1886:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1887:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1888:          .collection('decision_circles')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1889:          .doc('dc-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1890:          .update({ shopId: 'shop_1', personas: [] }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1891:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1892:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1893:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1941:      const ctx = testEnv.authenticatedContext('returning-customer', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1942:        firebase: { sign_in_provider: 'phone' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1943:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1944:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1945:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1946:        db.doc('shops/shop_1/decision_circles/dc-r2-read').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1947:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1948:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1949:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1950:    test('Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can update own DC personas', async () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1951:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1973:      const ctx = testEnv.authenticatedContext('returning-customer', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1974:        firebase: { sign_in_provider: 'phone' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1975:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1976:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1977:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1978:        db.doc('shops/shop_1/decision_circles/dc-r2-upd').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1979:          personas: [{ role: 'mummy-ji', uid: 'returning-customer' }],
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1980:          updatedAt: new Date(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1981:        }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1982:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:1983:    });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2008:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2009:        firebase: { sign_in_provider: 'phone' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2010:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2011:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2012:      // alice (no claim) tries to read bob's DC — must fail (neither
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2013:      // isShopMember nor primaryCustomerUid match holds).
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2014:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2015:        db.doc('shops/shop_1/decision_circles/dc-r2-other').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2016:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2017:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2018:  });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2055:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2056:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2057:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2058:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2059:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2060:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2061:          .doc('thread-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2062:          .collection('messages')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2063:          .doc(MESSAGE_ID)
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2064:          .update({ readByUids: ['op-shop_1-owner'] }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2065:      );
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2072:        .authenticatedContext('stranger-uid', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2073:          shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2074:          firebase: { sign_in_provider: 'phone' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2075:        })
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2076:        .firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2077:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2078:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2079:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2080:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2081:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2082:          .doc('thread-p1')
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2105:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2106:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2107:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2108:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2109:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2110:          .collection('chatThreads')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2111:          .doc('thread-p1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2112:          .collection('messages')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2113:          .doc(MESSAGE_ID)
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2114:          .update({ readByUids: ['op-shop_1-owner'] }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2115:      );
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2167:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2168:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2169:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2170:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2171:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2172:          .collection('customers')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2173:          .doc('cust-shop_1-uid')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2174:          .update({ displayName: 'Sunita ji', updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2175:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2176:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2177:  });
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2297:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2298:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2299:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2300:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2301:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2302:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2303:          .doc('proj-seed')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2304:          .update({ projectId: 'injected-id', state: 'draft' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2305:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2306:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2307:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2309:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2310:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2311:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2312:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2313:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2314:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2315:          .doc('proj-seed')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2316:          .update({ customerId: 'attacker-uid', state: 'draft' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2317:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2318:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2319:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2324:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2325:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2326:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2327:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2328:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2329:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2330:          .doc('proj-seed')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2331:          .update({ lastMessagePreview: '🎤 आवाज़ नोट', updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2332:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2333:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2334:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2336:      const db = ctxAsShopOperator('shop_0').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2337:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2338:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2339:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2340:          .doc('shop_0')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2341:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2342:          .doc('proj-seed')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2343:          .update({ lastMessageAt: new Date(), updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2344:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2345:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2346:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2367:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2368:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2369:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2370:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2371:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2372:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2373:          .doc('p2-committed')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2374:          .update({ state: 'paid', paidAt: new Date(), updatedAt: new Date() }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2375:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2376:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2377:
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2399:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2400:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2401:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2402:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2403:          .doc('shop_1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2404:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2405:          .doc('p2-revert')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2406:          .update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2407:            state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2408:            committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2409:            paidAt: null,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2991:      const db = ctxAsShopOperator(shopId).firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2992:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2993:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2994:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2995:          .doc(shopId)
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2996:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2997:          .doc('p3-op-paid-bad')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2998:          .update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:2999:            state: 'paid',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3000:            amountReceivedByShop: 14000, // != totalAmount 15000
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3001:            paidAt: new Date(),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3011:      const db = ctxAsShopOperator(shopId).firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3012:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3013:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3014:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3015:          .doc(shopId)
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3016:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3017:          .doc('p3-op-paid-ok')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3018:          .update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3019:            state: 'paid',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3020:            amountReceivedByShop: 15000,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3021:            paidAt: new Date(),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3031:      const db = ctxAsShopOperator(shopId).firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3032:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3033:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3034:          .collection('shops')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3035:          .doc(shopId)
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3036:          .collection('projects')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3037:          .doc('p3-av-confirm')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3038:          .update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3039:            state: 'paid',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3040:            amountReceivedByShop: 15000,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3041:            paidAt: new Date(),
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3084:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3085:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3086:        db.doc('shops/shop_1/projects/r1').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3087:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3088:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3089:          paidAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3090:          committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3091:          deliveredAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3092:          closedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3093:          // revertedByUid intentionally absent
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3094:          revertReason: 'wrong customer',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3102:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3103:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3104:        db.doc('shops/shop_1/projects/r2').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3105:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3106:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3107:          // paidAt left non-null — must be denied
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3108:          paidAt: new Date(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3109:          committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3110:          deliveredAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3111:          closedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3112:          revertedByUid: 'op-shop_1-owner',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3124:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3125:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3126:        db.doc('shops/shop_1/projects/r2-paid').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3127:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3128:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3129:          paidAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3130:          committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3131:          deliveredAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3132:          closedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3133:          // Phase 6 r2 (Codex r2 #1): null payment metadata too.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3134:          paymentMethod: null,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3144:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3145:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3146:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3147:          .doc('shops/shop_1/system/project_reverts/history/audit-1')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3148:          .set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3149:            auditId: 'audit-1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3150:            projectId: 'r4',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3151:            shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3152:            revertedByUid: 'op-shop_1-owner',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3153:            reason: 'Customer disputed payment',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3154:            previousState: 'paid',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3178:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3179:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3180:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3181:          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3182:          .update({ reason: 'tampered reason' }),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3183:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3184:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3185:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3186:    test('Phase 6 r3 (Codex r3 #2) — operator revert with null revertReason is denied', async () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3187:      // The original 'revertReason' in body check accepted null values.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3188:      // r3 tightened to `is string && size() > 0`.
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3190:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3191:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3192:        db.doc('shops/shop_1/projects/r-null-reason').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3193:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3194:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3195:          paidAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3196:          committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3197:          deliveredAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3198:          closedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3199:          paymentMethod: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3200:          customerVpa: null,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3210:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3211:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3212:        db.doc('shops/shop_1/projects/r-empty-reason').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3213:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3214:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3215:          paidAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3216:          committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3217:          deliveredAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3218:          closedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3219:          paymentMethod: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3220:          customerVpa: null,
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3240:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3241:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3242:        db.doc('shops/shop_1/projects/r-paymeta').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3243:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3244:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3245:          paidAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3246:          committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3247:          deliveredAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3248:          closedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3249:          // paymentMethod intentionally NOT nulled — must reject.
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3250:          revertedByUid: 'op-shop_1-owner',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3264:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3265:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3266:        db.doc('shops/shop_1/projects/r-cancelled').update({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3267:          state: 'draft',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3268:          amountReceivedByShop: 0,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3269:          paidAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3270:          committedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3271:          deliveredAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3272:          closedAt: null,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3273:          revertedByUid: 'op-shop_1-owner',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3274:          revertReason: 'should not work',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3284:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3285:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3286:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3287:          .doc('shops/shop_1/system/project_reverts/history/audit-incomplete')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3288:          .set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3289:            auditId: 'audit-incomplete',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3290:            projectId: 'rX',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3291:            shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3292:            revertedByUid: 'op-shop_1-owner',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3293:            // reason intentionally absent
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3294:            previousState: 'paid',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3305:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3306:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3307:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3308:          .doc('shops/shop_1/system/project_reverts/history/audit-path-X')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3309:          .set({
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3310:            auditId: 'audit-body-Y', // body lies about its audit identity
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3311:            projectId: 'rY',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3312:            shopId: 'shop_1',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3313:            revertedByUid: 'op-shop_1-owner',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3314:            reason: 'mismatched',
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3315:            previousState: 'paid',
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3345:      const db = ctxAsShopOperator('shop_1').firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3346:      await assertSucceeds(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3347:        db
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3348:          .doc('shops/shop_1/system/project_reverts/history/audit-op-read')
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3349:          .get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3350:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3351:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3352:
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3353:    test('Phase 6 — audit row read by anonymous user is denied', async () => {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3354:      // Seed an audit row, then try to read as anonymous (no shopId claim,
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3355:      // not yugmaAdmin).
> C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3371:      const ctx = testEnv.authenticatedContext('alice', {
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3372:        firebase: { sign_in_provider: 'anonymous' },
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3373:      });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3374:      const db = ctx.firestore();
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3375:      await assertFails(
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3376:        db.doc('shops/shop_1/system/project_reverts/history/audit-3').get(),
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3377:      );
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3378:    });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3379:  });
  C:\Alok\Business Projects\Almira-Project\tools\src\cross_tenant_integrity.test.ts:3380:});

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --name-only c8f1b583de23bd2831d752569aa4be6f4237e57d' in C:\Alok\Business Projects\Almira-Project
 succeeded in 563ms:
firestore.rules
packages/lib_core/lib/src/models/project_patch.dart
packages/lib_core/lib/src/repositories/project_repo.dart
packages/lib_core/test/cross_tenant_integrity_test.dart
packages/lib_core/test/repositories/project_repo_test.dart
tools/src/cross_tenant_integrity.test.ts
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/lib_core.dart; Get-ChildItem -Path apps/shopkeeper_app/lib -Recurse -Include *.dart -File | Select-String -Pattern "package:lib_core/lib_core.dart|project_repo.dart|project_patch.dart" | Select-Object -First 30 | ForEach-Object { "$($_.Path):$($_.LineNumber):$($_.Line.Trim())" }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 704ms:
/// Yugma Dukaan shared core library.
///
/// Exports:
///   - The Three Adapters (AuthProvider, CommsChannel, MediaStore)
///   - Freezed data models (Shop, Project, etc.) with partition discipline
///   - Firestore repositories (partition-scoped write methods only)
///   - Theme + locale + feature flags
///   - Firebase client wrapper + shopId provider
///
/// **Partition import discipline (PRD Standing Rule 11 + I6.12):**
/// This barrel file re-exports ALL patch classes for convenience in tests
/// and Cloud Functions. App code (customer_app + shopkeeper_app) MUST NOT
/// use this barrel file â€” they MUST import the specific partition patch
/// classes directly from `src/models/project_patch.dart` with `show` clauses
/// that restrict the imported symbols to their partition only. The
/// `tools/audit_project_patch_imports.sh` CI script enforces this.
library lib_core;

// ---------- Adapters ----------
export 'src/adapters/auth_provider.dart';
export 'src/adapters/auth_provider_firebase.dart';
export 'src/adapters/auth_provider_msg91.dart';
export 'src/adapters/auth_provider_email_magic_link.dart';
export 'src/adapters/auth_provider_upi_only.dart';
export 'src/adapters/auth_provider_factory.dart';
export 'src/adapters/media_store.dart';
export 'src/adapters/media_store_cloudinary_firebase.dart';
export 'src/adapters/media_store_r2.dart';
export 'src/adapters/media_store_factory.dart';
export 'src/adapters/comms_channel.dart';
export 'src/adapters/comms_channel_firestore.dart';
export 'src/adapters/comms_channel_whatsapp.dart';
export 'src/adapters/comms_channel_factory.dart';

// ---------- Infrastructure ----------
export 'src/firebase_client.dart';
export 'src/firestore_provider.dart';
export 'src/shop_id_provider.dart';
export 'src/feature_flags/remote_config_loader.dart';
export 'src/feature_flags/feature_flags.dart';
export 'src/feature_flags/runtime_feature_flags.dart';
export 'src/feature_flags/kill_switch_listener.dart';
export 'src/feature_flags/feature_flag_service.dart';

// ---------- Locale ----------
export 'src/locale/strings_base.dart';
export 'src/locale/strings_hi.dart';
export 'src/locale/strings_en.dart';
export 'src/locale/locale_resolver.dart';

// ---------- Theme (Phase 2.0 Wave 1) ----------
export 'src/theme/tokens.dart';
export 'src/theme/shop_theme_tokens.dart';
export 'src/theme/yugma_theme_extension.dart';

// ---------- Observability ----------
export 'src/observability/analytics_events.dart';
export 'src/observability/observability.dart';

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

// ---------- Partition patches (see library-level doc comment above) ----------
export 'src/models/project_patch.dart';
export 'src/models/chat_thread_patch.dart';
export 'src/models/udhaar_ledger_patch.dart';

// ---------- Repositories ----------
export 'src/repositories/shop_repo.dart';
export 'src/repositories/project_repo.dart';
export 'src/repositories/chat_thread_repo.dart';
export 'src/repositories/udhaar_ledger_repo.dart';
export 'src/repositories/customer_repo.dart';
export 'src/repositories/customer_memory_repo.dart';
export 'src/repositories/operator_repo.dart';
export 'src/repositories/inventory_sku_repo.dart';
export 'src/repositories/curated_shortlist_repo.dart';
export 'src/repositories/voice_note_repo.dart';

// ---------- Components (Phase 2.1 â€” widget library) ----------
export 'src/components/bharosa_landing/bharosa_landing_barrel.dart';
export 'src/components/voice_note_player.dart';
export 'src/components/browse/browse_barrel.dart';
export 'src/components/chat/chat_barrel.dart';
export 'src/components/yugma_skeleton_card.dart';
export 'src/components/yugma_error_banner.dart';
export 'src/components/yugma_connectivity_banner.dart';
export 'src/components/yugma_alert_dialog.dart';
export 'src/components/yugma_empty_state.dart';

// ---------- Invoice (B1.13 Devanagari receipt â€” client-side PDF) ----------
export 'src/invoice/invoice_template.dart';

// ---------- Routing (shared page transitions) ----------
export 'src/routing/yugma_page_transition.dart';

// ---------- Services (orchestration over adapters + repositories) ----------
export 'src/services/phone_upgrade_coordinator.dart';
export 'src/services/read_budget_meter.dart';
export 'src/services/session_bootstrap.dart';
export 'src/services/tenant_resolver.dart';
export 'src/services/upi_intent_builder.dart';

// ---------- Utilities ----------
export 'src/utils/firestore_helpers.dart';
export 'src/utils/format_inr.dart';
export 'src/utils/retry_with_backoff.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\auth\auth_controller.dart:17:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\auth\role_gate.dart:16:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\auth\sign_in_screen.dart:15:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_controller.dart:18:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\chat\shopkeeper_chat_screen.dart:18:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\curation\curation_screen.dart:17:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:18:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\home_dashboard.dart:20:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\media_spend_tile.dart:12:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\nps_card.dart:14:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\dashboard\todays_task_card.dart:23:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\create_sku_controller.dart:17:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\create_sku_screen.dart:24:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\edit_sku_screen.dart:18:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\golden_hour_capture_screen.dart:19:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\inventory\inventory_list_screen.dart:22:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_controller.dart:12:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:18:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:22:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\presence\presence_toggle_screen.dart:14:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\settings_screen.dart:18:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\settings\shop_deactivation_screen.dart:12:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:15:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:19:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\voice\greeting_management_screen.dart:16:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\features\voice\voice_recorder_widget.dart:19:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\routes\router.dart:20:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\app.dart:12:import 'package:lib_core/lib_core.dart';
C:\Alok\Business Projects\Almira-Project\apps\shopkeeper_app\lib\main.dart:19:import 'package:lib_core/lib_core.dart';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 592ms:
?? docs/reviews/codex-phase-6-r6-final.md
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check c8f1b583de23bd2831d752569aa4be6f4237e57d' in C:\Alok\Business Projects\Almira-Project
 succeeded in 530ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Command firebase -ErrorAction SilentlyContinue | Format-List -Property Source,Version; Get-ChildItem -Force -Path . | Where-Object Name -like 'firebase*' | Select-Object Name" in C:\Alok\Business Projects\Almira-Project
 succeeded in 650ms:


Source  : C:\Users\alokt\AppData\Roaming\npm\firebase.ps1
Version : 




Name              
----              
firebase-debug.log
firebase.json     



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'firebase deploy --only firestore:rules --dry-run' in C:\Alok\Business Projects\Almira-Project
2026-05-02T15:20:53.244247Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 1.2 seconds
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

 exited 1 in 1150ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Join-Path (Get-Location) '"'.tmp-config'); firebase deploy --only firestore:rules --dry-run" in C:\Alok\Business Projects\Almira-Project
2026-05-02T15:20:59.826156Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 3.3 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.

[1m[31mError:[39m[22m Failed to authenticate, have you run [1mfirebase login[22m?
(node:40700) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 3268ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.

[1m[31mError:[39m[22m Failed to authenticate, have you run [1mfirebase login[22m?
(node:40700) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$env:XDG_CONFIG_HOME=(Join-Path (Get-Location) '"'.tmp-config'); firebase emulators:exec --only firestore \"cd tools && npm test -- --runInBand src/cross_tenant_integrity.test.ts -t Phase\"" in C:\Alok\Business Projects\Almira-Project
2026-05-02T15:21:10.447435Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 2.8 seconds
Output:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:43236) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

 exited 1 in 2782ms:
[33m[1m! [22m[39m Unable to fetch the CLI MOTD and remote config. This is not a fatal error, but may indicate an issue with your network connection.
[33m[1m!  emulators:[22m[39m You are not currently authenticated so some features may not work correctly. Please run [1mfirebase login[22m to authenticate the CLI.
[36m[1mi  emulators:[22m[39m Shutting down emulators.

[1m[31mError:[39m[22m Could not spawn `java -version`. Please make sure Java is installed and on your system PATH.
(node:43236) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"ProjectOperatorRevertPatch\\|revertReason\\|revertedByUid\" c8f1b583de23bd2831d752569aa4be6f4237e57d -- ." in C:\Alok\Business Projects\Almira-Project
 succeeded in 866ms:
c8f1b583de23bd2831d752569aa4be6f4237e57d:CONTRIBUTING.md:41:- `ProjectOperatorRevertPatch` — the operator cross-partition mutation (committed → draft with audit log)
c8f1b583de23bd2831d752569aa4be6f4237e57d:CONTRIBUTING.md:57:- `shopkeeper_app` imports **only** `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
c8f1b583de23bd2831d752569aa4be6f4237e57d:_bmad-output/planning-artifacts/prd.md:478:2. Operator rejects a commit (`state: committed → draft`) — allowed via `ProjectOperatorRevertPatch` with an audit-log entry written to `shops/{shopId}/audit/{eventId}`.
c8f1b583de23bd2831d752569aa4be6f4237e57d:_bmad-output/planning-artifacts/session-handoff-sprint-2-complete.md:153:9. **Triple Zero invariant** — at `Project.state == 'paid'`, `amountReceivedByShop` must equal `totalAmount` exactly. No commission, no MDR, no interposition. Verified by CI integrity test (when it exists) and by the ProjectOperatorRevertPatch resetting it to 0 on revert.
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/architecture-source-of-truth.md:1157:- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1806.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1806.md:7575:packages/lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1806.md:7581:packages/lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1857-rerun.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1919-final.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1919-final.md:8073://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1933-clean.md:1425:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1937-pass.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1942-p3.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:1476:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:6334:PatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCo
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:6341:rojectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorR
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:6342:evertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorReve
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:6343:rtPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSys
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:6347:ertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dart
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:9047:eratorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerP
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:9064:rtPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopy
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:9065:With__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedBy
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:9066:Uid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithIm
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:9072:rRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:10654:eratorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerP
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:10671:rtPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopy
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:10672:With__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedBy
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:10673:Uid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithIm
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:10679:rRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:11338:eratorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerP
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:11355:rtPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopy
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:11356:With__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedBy
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:11357:Uid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithIm
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1949-final2.md:11363:rRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1956-p0only.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:5336:PatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCo
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:5343:rojectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorR
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:5344:evertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorReve
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:5345:rtPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSys
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:5349:ertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dart
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:11083:hProjectCustomerCancelPatchProjectOperatorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$P
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:11090:ratorPatch(state: _ProjectOperatorPatch_$ProjectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperator
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:11091:RevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$Project
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:11092:OperatorRevertPatchImplProjectOperatorRevertPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPa
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:11096:&_$ProjectOperatorPatch_ProjectOperatorRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$Proj
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12128:PatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCo
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12135:rojectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorR
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12136:evertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorReve
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12137:rtPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSys
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12141:ertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dart
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12464:ectOperatorRevertPatchrevertedByUidreasonrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCopyW
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12471:ectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorReve
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12472:rtPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertP
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12473:atch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystem
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:12477:Patch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dartSho
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:13167:vertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCopyWith_$ProjectCustome
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:13174:tch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopyWith
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:13175:__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedByUid:
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:13176: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithImpl_$
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-1959-p0final.md:13179:$ProjectCustomerCancelPatch_ProjectOperatorPatch&Object&_$ProjectOperatorPatch_ProjectOperatorRevertPatch&Object&_$Proj
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-2006-p0final2.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-2010-p0final3.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:docs/reviews/codex-20260428-2016-p0final4.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
c8f1b583de23bd2831d752569aa4be6f4237e57d:firestore.rules:438:        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
c8f1b583de23bd2831d752569aa4be6f4237e57d:firestore.rules:644:                              // ProjectOperatorRevertPatch audit fields
c8f1b583de23bd2831d752569aa4be6f4237e57d:firestore.rules:645:                              'revertedByUid', 'revertReason',
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:331:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:333:    required String revertedByUid,
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:337:  const ProjectOperatorRevertPatch._();
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:355:        'revertedByUid': revertedByUid,
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/models/project_patch.dart:356:        'revertReason': reason,
c8f1b583de23bd2831d752569aa4be6f4237e57d:packages/lib_core/lib/src/repositories/project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
c8f1b583de23bd2831d752569aa4be6f4237e57d:tools/audit_project_patch_imports.sh:51:# or ProjectOperatorRevertPatch.
c8f1b583de23bd2831d752569aa4be6f4237e57d:tools/audit_project_patch_imports.sh:63:  'ProjectOperatorRevertPatch' \
c8f1b583de23bd2831d752569aa4be6f4237e57d:tools/src/cross_tenant_integrity.test.ts:2378:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
c8f1b583de23bd2831d752569aa4be6f4237e57d:tools/src/cross_tenant_integrity.test.ts:2413:            revertedByUid: 'op-shop_1-owner',
c8f1b583de23bd2831d752569aa4be6f4237e57d:tools/src/cross_tenant_integrity.test.ts:2414:            revertReason: 'Customer changed mind',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules -TotalCount 1040 | Select-Object -Skip 880 | Select-Object -First 170' in C:\Alok\Business Projects\Almira-Project
 succeeded in 595ms:
        //       do) could create a DC but immediately hit
        //       permission-denied reading it.
        //
        // WS5.2: replaced bare isSignedIn() â€” any signed-in user of shop B
        // was able to read shop A's decision circles before this fix.
        // Phase 5C r2 (Codex r6 #1): added customer-owned read path so the
        // returning-customer flow surfaced by Phase 5B's null-claim widening
        // can actually use the DC document it created.
        allow read: if isShopMember(shopId)
                    || (resource.data.primaryCustomerUid == request.auth.uid
                        && callerShopMatchesOrUnset(shopId));

        // Create: authenticated users whose shopId claim matches (or is
        // unset for anonymous / phone-verified customers who don't receive
        // a claim â€” see callerShopMatchesOrUnset for the policy).
        //
        // Phase 5C (Codex r5 #1, bundled into PR #4): path + body binding.
        //   Path: dcId must equal an existing project in this shop, and that
        //         project must be owned by the caller. Closes orphan
        //         (no project) and cross-customer (other-uid project) DC
        //         creation.
        //   Body: projectId / shopId / primaryCustomerUid match path + caller,
        //         and keys().hasOnly([...]) restricts to the 5 fields the
        //         actual create body writes (draft_controller.dart:312-323).
        //         Closes the variant where path is bound but the body
        //         internally claims a different identity.
        //
        // Cost: one rule get() per DC create â€” once-per-draft under PRD P2.1
        // auto-create-on-first-draft, well within 30-read budget.
        //
        // OUT OF SCOPE â€” full anonymous-write-surface closure remains a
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
        // shopId / projectId / primaryCustomerUid are ownership fields â€”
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

      // ---------------------------------------------------------------------
      // /shops/{shopId}/system/project_reverts/history/{auditId} â€” Phase 6
      //
      // Append-only audit trail for operator revert events. Written
      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
      // transaction as the project state change.
      //
      // BEST-EFFORT defense-in-depth â€” NOT authoritative. A cooperating
      // operator using applyOperatorRevertPatch produces both the project
      // state change AND the audit row atomically. A hostile operator
      // reaching the REST API directly can write the project state change
      // without writing the audit row â€” rules cannot force creation of a
      // sibling document. Append-only protections (`update, delete: if
      // false`) make tampering with existing rows impossible. Authoritative
      // audit requires a Firestore-trigger Cloud Function on /projects
      // onDocumentUpdated; queued for Phase 9+.
      // ---------------------------------------------------------------------

      match /system/project_reverts {
        allow read, write: if false;

        match /history/{auditId} {
          allow read: if isYugmaAdmin() || isShopOperator(shopId);
          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
          // not require presence; combine with hasAll to require the full
          // 8-field shape, and verify auditId matches the path. Append-only
          // means malformed rows cannot be repaired, so reject incomplete
          // writes at create time.
          allow create: if isShopOperator(shopId)
                        && shopIsWritable(shopId)
                        && request.resource.data.auditId == auditId
                        && request.resource.data.shopId == shopId
                        && request.resource.data.revertedByUid == request.auth.uid
                        && request.resource.data.keys().hasAll([
                             'auditId', 'projectId', 'shopId', 'revertedByUid',
                             'reason', 'previousState',
                             'previousAmountReceivedByShop', 'revertedAt'
                           ])
                        && request.resource.data.keys().hasOnly([
                             'auditId', 'projectId', 'shopId', 'revertedByUid',
                             'reason', 'previousState',
                             'previousAmountReceivedByShop', 'revertedAt'
                           ]);
          allow update, delete: if false;
        }
      }
    }

    // -------------------------------------------------------------------------
    // /system/{docId} â€” Audit trail and system state (SEC006 fix)
    // Written exclusively by Cloud Functions via Admin SDK.
    // Readable by bhaiya for operational visibility (admin dashboard).
    // -------------------------------------------------------------------------

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content firestore.rules -TotalCount 1120 | Select-Object -Skip 1030 | Select-Object -First 90' in C:\Alok\Business Projects\Almira-Project
 succeeded in 579ms:
          allow update, delete: if false;
        }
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/test/repositories/project_repo_test.dart -TotalCount 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 558ms:
// =============================================================================
// ProjectRepo tests Ã¢â‚¬â€ commit transaction + Triple Zero invariant (C3.4 AC #4).
//
// Tests applyCustomerCommitPatch against fake_cloud_firestore to verify:
//   1. Happy path: draft Ã¢â€ â€™ committed transition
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
  // applyCustomerCommitPatch Ã¢â‚¬â€ happy path
  // ===========================================================================

  group('applyCustomerCommitPatch', () {
    test('transitions draft Ã¢â€ â€™ committed with correct totalAmount', () async {
      final projectId = await seedDraftProject(
        lineItems: [
          {
            'lineItemId': 'li-1',
            'skuId': 'sku-1',
            'skuName': 'Ã Â¤Â¶Ã Â¥â‚¬Ã Â¤Â¶Ã Â¤Â® Ã Â¤â€¦Ã Â¤Â²Ã Â¤Â®Ã Â¥â‚¬Ã Â¤Â°Ã Â¤Â¾',
            'quantity': 2,
            'unitPriceInr': 15000,
          },
          {
            'lineItemId': 'li-2',
            'skuId': 'sku-2',
            'skuName': 'Ã Â¤Â¸Ã Â¤Â¾Ã Â¤â€”Ã Â¤ÂµÃ Â¤Â¾Ã Â¤Â¨ Ã Â¤Â¡Ã Â¤Â¬Ã Â¤Â² Ã Â¤Â¡Ã Â¥â€¹Ã Â¤Â°',
            'quantity': 1,
            'unitPriceInr': 22000,
          },
        ],
      );

      await repo.applyCustomerCommitPatch(
        projectId,
        const ProjectCustomerCommitPatch(
          customerPhone: '+919876543210',
          customerDisplayName: 'Sunita',
        ),
      );

      final snap = await projectsCol.doc(projectId).get();
      final data = snap.data()!;

      expect(data['state'], 'committed');
      expect(data['totalAmount'], 52000); // 2*15000 + 1*22000
      expect(data['customerPhone'], '+919876543210');
      expect(data['customerDisplayName'], 'Sunita');
    });

    // =========================================================================
    // C3.4 AC #4 Ã¢â‚¬â€ Triple Zero invariant (machine-verifiable)
    // =========================================================================

    test('Triple Zero invariant: amountReceivedByShop == totalAmount at commit',
        () async {
      final projectId = await seedDraftProject(
        lineItems: [
          {
            'lineItemId': 'li-1',
            'skuId': 'sku-1',
            'skuName': 'Ã Â¤Â¶Ã Â¥â‚¬Ã Â¤Â¶Ã Â¤Â® Ã Â¤â€¦Ã Â¤Â²Ã Â¤Â®Ã Â¥â‚¬Ã Â¤Â°Ã Â¤Â¾',
            'quantity': 1,
            'unitPriceInr': 18000,
          },
        ],
      );

      await repo.applyCustomerCommitPatch(
        projectId,
        const ProjectCustomerCommitPatch(),
      );

      final snap = await projectsCol.doc(projectId).get();
      final data = snap.data()!;

      // Phase 3: amountReceivedByShop is NOT set by the commit patch. The
      // field stays at whatever createDraft seeded (0). The Triple Zero
      // invariant is now non-trivial â€” it is only satisfied when the
      // operator confirms the money has actually been received via
      // applyOperatorMarkPaidPatch. Use ?? 0 to tolerate fake_cloud_firestore
      // merge behavior where unwritten fields may surface as null.
      expect((data['amountReceivedByShop'] as num?)?.toInt() ?? 0, 0);
      expect(data['totalAmount'], 18000);
      // Critical: must NOT equal totalAmount (the Phase 2 bug).
      expect(data['amountReceivedByShop'], isNot(equals(data['totalAmount'])));
    });

    test('rejects commit on Project in committed state', () async {
      final projectId = await seedDraftProject(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/audit_project_patch_imports.sh -TotalCount 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 606ms:
#!/usr/bin/env bash
# =============================================================================
# audit_project_patch_imports.sh â€” PRD I6.12 AC #3 import discipline guard
#
# Verifies that:
#   1. customer_app code imports ONLY ProjectCustomerPatch + Cancel variant
#   2. shopkeeper_app code imports ONLY ProjectOperatorPatch + Revert variant
#   3. functions/ code imports ONLY ProjectSystemPatch (via JS/TS in future;
#      for now we just verify no Dart cross-imports)
#   4. No file in any app uses `unrestricted` imports of `project_patch.dart`
#      (i.e., every import must use `show` to limit the imported symbols)
#
# Runs in CI on every PR (.github/workflows/ci-cross-tenant-test.yml).
# Exit 0 on pass, exit 1 on any violation.
# =============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CUSTOMER_APP="$REPO_ROOT/apps/customer_app"
SHOPKEEPER_APP="$REPO_ROOT/apps/shopkeeper_app"

FAIL=0

# -----------------------------------------------------------------------------
# Helper: grep for a pattern in a directory, exit 1 on any match
# -----------------------------------------------------------------------------

forbid_pattern_in_dir() {
  local dir="$1"
  local pattern="$2"
  local reason="$3"

  if [ ! -d "$dir" ]; then
    # Directory doesn't exist yet (Sprint 1 â€” apps/ not yet scaffolded).
    return 0
  fi

  local hits
  hits=$(grep -rn --include='*.dart' -E "$pattern" "$dir" || true)
  if [ -n "$hits" ]; then
    echo "âŒ FORBIDDEN import in $dir:"
    echo "   reason: $reason"
    echo "$hits"
    FAIL=1
  fi
}

# -----------------------------------------------------------------------------
# customer_app must NOT import ProjectOperatorPatch, ProjectSystemPatch,
# or ProjectOperatorRevertPatch.
# -----------------------------------------------------------------------------

forbid_pattern_in_dir "$CUSTOMER_APP" \
  'ProjectOperatorPatch' \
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

forbid_pattern_in_dir "$CUSTOMER_APP" \
  'ChatThreadOperatorPatch' \
  'customer_app cannot construct chat thread operator patches'

forbid_pattern_in_dir "$CUSTOMER_APP" \
  'UdhaarLedgerOperatorPatch' \
  'customer_app cannot construct udhaar operator patches (ADR-010, customers never write udhaar)'

# -----------------------------------------------------------------------------
# Verdict
# -----------------------------------------------------------------------------

if [ $FAIL -eq 0 ]; then
  echo "âœ“ project_patch import audit PASSED"
  exit 0
else
  echo ""
  echo "âœ— project_patch import audit FAILED â€” fix the violations above."
  echo "  See PRD v1.0.5 I6.12 AC #3 and Standing Rule 11."
  exit 1
fi

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/shop_id_provider.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 533ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart analyze lib/src/repositories/project_repo.dart lib/src/models/project_patch.dart test/repositories/project_repo_test.dart test/cross_tenant_integrity_test.dart' in C:\Alok\Business Projects\Almira-Project\packages\lib_core
2026-05-02T15:24:56.152937Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.3 seconds
Output:
command timed out after 120319 milliseconds

 exited 124 in 120319ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/customer_app/lib/features/orders/order_detail_screen.dart -TotalCount 320 | Select-Object -Skip 250 | Select-Object -First 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 527ms:
            ),
          ],
        ],
      ),
    );
  }

  /// Build timeline entries based on which states the project has visited.
  /// C3.10 edge case #1: only visited states show.
  List<_TimelineEntry> _buildTimelineEntries(Project project) {
    final entries = <_TimelineEntry>[];
    final currentState = project.state;

    // Committed
    if (project.committedAt != null) {
      entries.add(_TimelineEntry(
        label: strings.timelineCommitted,
        timestamp: project.committedAt,
        isActive: true,
        isCurrent: currentState == ProjectState.committed,
      ));
    }

    // Paid or Udhaar started
    if (project.paidAt != null) {
      final label = project.udhaarLedgerId != null
          ? strings.timelineUdhaarStarted
          : strings.timelinePaid;
      entries.add(_TimelineEntry(
        label: label,
        timestamp: project.paidAt,
        isActive: true,
        isCurrent: currentState == ProjectState.paid,
      ));
    }

    // Awaiting verification (bank transfer â€” C3.7)
    // CR F4: handle awaitingVerification state in timeline.
    if (currentState == ProjectState.awaitingVerification) {
      entries.add(_TimelineEntry(
        label: strings.timelineBankTransferPending,
        timestamp: null,
        isActive: true,
        isCurrent: true,
      ));
    }

    // Delivering
    if (currentState == ProjectState.delivering ||
        project.deliveredAt != null ||

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart -TotalCount 710 | Select-Object -Skip 600 | Select-Object -First 90' in C:\Alok\Business Projects\Almira-Project
 succeeded in 558ms:
                textStyle: TextStyle(
                  fontFamily: YugmaFonts.devaBody,
                  fontSize: YugmaTypeScale.body,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
              ),
            ),
          ),
          const SizedBox(height: YugmaSpacing.s2),
        ],
        // C3.11 + Phase 3: Delivery confirmation visible only for paid /
        // delivering. For COD, the operator first runs Mark Paid (which
        // sets paymentMethod=cod + amountReceivedByShop=totalAmount), then
        // Mark Delivered. Predicate extracted for unit testing.
        if (isMarkDeliveredVisibleFor(project.state))
          SizedBox(
            height: YugmaSpacing.s12,
            child: OutlinedButton.icon(
              onPressed: () => _confirmDelivery(context, ref, project, strings),
              icon: const Icon(Icons.local_shipping_outlined, size: 20),
              label: Text(strings.markDeliveredButton),
              style: OutlinedButton.styleFrom(
                foregroundColor: YugmaColors.primary,
                side: BorderSide(color: YugmaColors.primary),
                textStyle: TextStyle(
                  fontFamily: YugmaFonts.devaBody,
                  fontSize: YugmaTypeScale.body,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
              ),
            ),
          ),
        // C3.9: Record payment â€” visible when udhaar ledger exists.
        if (project.udhaarLedgerId != null) ...[
          const SizedBox(height: YugmaSpacing.s2),
          SizedBox(
            height: YugmaSpacing.s12,
            child: OutlinedButton.icon(
              onPressed: () =>
                  _showRecordPaymentDialog(context, ref, project, strings),
              icon: const Icon(Icons.payments_outlined, size: 20),
              label: Text(strings.udhaarRecordPaymentButton),
              style: OutlinedButton.styleFrom(
                foregroundColor: YugmaColors.accent,
                side: BorderSide(color: YugmaColors.accent),
                textStyle: TextStyle(
                  fontFamily: YugmaFonts.devaBody,
                  fontSize: YugmaTypeScale.body,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
              ),
            ),
          ),
        ],
        // C3.8: Udhaar khaata button â€” visible for committed/paid projects
        // that don't already have a ledger.
        if ((project.state == ProjectState.committed ||
                project.state == ProjectState.paid) &&
            project.udhaarLedgerId == null) ...[
          const SizedBox(height: YugmaSpacing.s2),
          SizedBox(
            height: YugmaSpacing.s12,
            child: OutlinedButton.icon(
              onPressed: () =>
                  _showUdhaarDialog(context, ref, project, strings),
              icon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
              label: Text(strings.udhaarStartButton),
              style: OutlinedButton.styleFrom(
                foregroundColor: YugmaColors.accent,
                side: BorderSide(color: YugmaColors.accent),
                textStyle: TextStyle(
                  fontFamily: YugmaFonts.devaBody,
                  fontSize: YugmaTypeScale.body,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YugmaRadius.md),
                ),
              ),
            ),
          ),

