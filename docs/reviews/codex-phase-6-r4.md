OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de64d-d08b-7570-92a7-935b194b9682
--------
user
changes against 'enterprise-hardening/phase-5b'
  → Inspect diff against merge base
  • Analyze changed code paths for regressions
  • Produce JSON review findings
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9 --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 492ms:
 .remember/remember.md                              |  14 +
 firestore.rules                                    | 113 +++++++-
 .../lib_core/lib/src/models/project_patch.dart     |   8 +
 .../lib/src/repositories/project_repo.dart         |  87 +++++-
 .../lib_core/test/cross_tenant_integrity_test.dart |  56 ++++
 .../test/repositories/project_repo_test.dart       | 245 ++++++++++++++++-
 snap_now2.png                                      | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts           | 304 +++++++++++++++++++++
 8 files changed, 808 insertions(+), 19 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules packages/lib_core/lib/src/models/project_patch.dart packages/lib_core/lib/src/repositories/project_repo.dart packages/lib_core/test/cross_tenant_integrity_test.dart packages/lib_core/test/repositories/project_repo_test.dart tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 506ms:
diff --git a/firestore.rules b/firestore.rules
index e2aa9d6..b3bf8ba 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -628,11 +628,69 @@ service cloud.firestore {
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
@@ -917,6 +975,53 @@ service cloud.firestore {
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
index 4e79998..023658a 100644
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
@@ -379,7 +463,8 @@ class ProjectRepo {
       // Note: NO paidAt write here — payment is not confirmed yet.
       txn.set(ref, map, SetOptions(merge: true));
     });
-    _log.info('customer UPI claim recorded (awaiting_verification): $projectId');
+    _log.info(
+        'customer UPI claim recorded (awaiting_verification): $projectId');
   }
 
   /// Typed customer cross-partition commit — the draft/negotiating → committed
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
index 5277ab3..33ad65c 100644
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
@@ -958,4 +974,205 @@ void main() {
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
index 27dc2c9..66c6aeb 100644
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
@@ -3042,4 +3045,305 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/models/project_patch.dart -TotalCount 430 | Select-Object -Skip 300' in C:\Alok\Business Projects\Almira-Project
 succeeded in 550ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/repositories/project_repo.dart -TotalCount 520' in C:\Alok\Business Projects\Almira-Project
 succeeded in 569ms:
// =============================================================================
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
      }
      final currentState = snap.data()!['state'] as String?;
      if (currentState != 'committed') {
        throw ProjectRepoException(
          'invalid-state-transition',
          'Cannot select COD in state $currentState â€” only committed allowed',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer COD tag applied (state stays committed): $projectId');
  }

  /// Typed customer cross-partition bank transfer â€” committed â†’ awaiting_verification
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
          'Cannot select bank transfer in state $currentState â€” only committed',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info('customer bank transfer patch applied: projectId=$projectId');
  }

  /// Customer's UPI self-attestation. Per PRD C3.5 + Phase 3 hardening, this
  /// transitions `committed â†’ awaiting_verification` (NOT paid). The operator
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
          'Cannot claim UPI payment in state $currentState â€” '
              'only committed can transition to awaiting_verification',
        );
      }
      final map = patch.toFirestoreMap();
      map['updatedAt'] = FieldValue.serverTimestamp();
      // Note: NO paidAt write here â€” payment is not confirmed yet.
      txn.set(ref, map, SetOptions(merge: true));
    });
    _log.info(
        'customer UPI claim recorded (awaiting_verification): $projectId');
  }

  /// Typed customer cross-partition commit â€” the draft/negotiating â†’ committed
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Skip 540 -First 250' in C:\Alok\Business Projects\Almira-Project
 succeeded in 537ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Skip 880 -First 170' in C:\Alok\Business Projects\Almira-Project
 succeeded in 449ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules -TotalCount 180' in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 4a928454801d4cabb0df9c1ca4513d50451768f9:packages/lib_core/lib/src/repositories/project_repo.dart | Select-String -Pattern "applyOperatorRevert|ProjectOperatorRevert|applyOperatorPatch" -Context 8,20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 465ms:

  // Per PRD I6.12 AC #2 and Standing Rule 11: this repository exposes
  // partition-scoped typed write methods — there is no generic
  // `updateProject(Map<String, dynamic>)` method. Static analysis enforces
  // that nowhere in the codebase does a Firestore `.update({...})` call target
  // the `projects` path.
  //
  // Typed partition-write methods:
  //   1. applyCustomerPatch(projectId, ProjectCustomerPatch)   — customer_app
> //   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   — shopkeeper_app
  //   3. applySystemPatch(projectId, ProjectSystemPatch)       — Cloud Functions
  //
  // Typed cross-partition exception methods (PRD I6.12 edge cases #1 + #2):
  //   4. applyCustomerCancelPatch(projectId, ProjectCustomerCancelPatch)
  //      — the one customer cross-partition mutation: draft → cancelled.
  //      Gated by a security rule on `resource.data.state == 'draft'`.
  //      Wrapped in a Firestore transaction that re-verifies server-side.
  //
  // **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly
  // three write methods". The spirit of the rule is "no generic Map-based
  // update method that defeats partition enforcement" — and that spirit is
  // fully preserved here (every method takes a typed patch, no Maps). The
  // 4th method covers the explicit PRD edge case #1 and is itself typed.
  // The count discrepancy is acknowledged as a Sprint 2.1 code-review
  // clarification — see queued PRD patch note to bump AC #2 wording from
  // "exactly three" to "exactly three partition writes + one typed
  // cross-partition cancel for edge case #1".
  //
  // Partition enforcement:
  //   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch
> //   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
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
      await _projectsCollection()
          .doc(projectId)
          .set(map, SetOptions(merge: true));
      _log.info(
          'customer patch applied: projectId=$projectId fields=${map.keys.toList()}');
    }
  
    /// Operator-owned field writes. Called only from `shopkeeper_app`.
>   Future<void> applyOperatorPatch(
      String projectId,
      ProjectOperatorPatch patch,
    ) async {
      // Phase 3 (2026-04-30): state-transitions to `paid` and `closed` must go
      // through the typed transactional patches that enforce Triple Zero
      // atomically. The generic patch is for non-money state moves (e.g.
      // paid → delivering), customer-info fields, the revert path, and the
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
          'settlement fields (amountReceivedByShop, paidAt, closedAt, '
              'paymentMethod) require applyOperatorMarkPaidPatch / '
              'applyOperatorClosePatch',
        );
      }
      final map = patch.toFirestoreMap();
      if (map.isEmpty) {
        _log.fine(
>           'applyOperatorPatch(projectId=$projectId) with empty patch — skipping');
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
        txn.set(ref, map, SetOptions(merge: true));
      });
      _log.info('operator mark-paid: projectId=$projectId '
          'method=${patch.paymentMethod}');
    }
  
    /// Operator's typed close patch. Phase 3 (2026-04-30): re-asserts the
    /// Triple Zero invariant transactionally before writing closedAt. Replaces
>   /// the generic applyOperatorPatch(state: closed) callsite.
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



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/models/project_patch.dart -TotalCount 330' in C:\Alok\Business Projects\Almira-Project
 succeeded in 396ms:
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
      'paymentMethod': 'cod',
    };
  }
}

/// The fifth cross-partition customer mutation: self-reporting bank transfer.
///
/// PRD C3.7 â€” committed â†’ awaiting_verification transition. The shopkeeper
/// must manually verify the transfer and move to `paid`.
/// Security rule gate: `state == 'committed' &&
/// request.auth.uid == resource.data.customerUid`.
@freezed
class ProjectCustomerBankTransferPatch with _$ProjectCustomerBankTransferPatch {
  const factory ProjectCustomerBankTransferPatch() =
      _ProjectCustomerBankTransferPatch;

  const ProjectCustomerBankTransferPatch._();

  Map<String, Object?> toFirestoreMap() {
    return <String, Object?>{
      'state': 'awaiting_verification',
      'paymentMethod': 'bank_transfer',
    };
  }
}

// -----------------------------------------------------------------------------
// Operator-owned patches
// -----------------------------------------------------------------------------

/// Fields the shopkeeper_app is allowed to mutate on a Project document.
///
/// Partition per SAD Â§9 v1.0.4. Includes the Triple Zero invariant field
/// `amountReceivedByShop` which customer code paths MUST NOT write.
@freezed
class ProjectOperatorPatch with _$ProjectOperatorPatch {
  const factory ProjectOperatorPatch({
    ProjectState? state,
    int? totalAmount,

    /// Triple Zero invariant â€” at `paid` state, must equal `totalAmount`.
    /// CI cross-tenant integrity test verifies this invariant every PR.
    int? amountReceivedByShop,
    List<LineItem>? lineItems,
    DateTime? committedAt,
    DateTime? paidAt,
    DateTime? deliveredAt,
    DateTime? closedAt,
    String? customerDisplayName,
    String? customerPhone,
    String? customerVpa,
    String? decisionCircleId,
    String? paymentMethod,
    String? udhaarLedgerId,
    int? unreadCountForShopkeeper,
  }) = _ProjectOperatorPatch;

  const ProjectOperatorPatch._();

  Map<String, Object?> toFirestoreMap() {
    final out = <String, Object?>{};
    if (state != null) out['state'] = state!.name;
    if (totalAmount != null) out['totalAmount'] = totalAmount;
    if (amountReceivedByShop != null) {
      out['amountReceivedByShop'] = amountReceivedByShop;
    }
    if (lineItems != null) {
      out['lineItems'] = lineItems!.map((e) => e.toJson()).toList();
    }
    if (committedAt != null) out['committedAt'] = committedAt;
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 4a928454801d4cabb0df9c1ca4513d50451768f9:firestore.rules | Select-Object -Skip 600 -First 80' in C:\Alok\Business Projects\Almira-Project
2026-05-02T01:30:10.494031Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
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

 exited 1 in 428ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "function isValidProjectStateTransition" -Context 0,80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:

> firestore.rules:399:      function isValidProjectStateTransition(fromState, toState) {
  firestore.rules:400:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
  firestore.rules:401:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
  firestore.rules:402:            || (fromState == 'committed' && toState in ['paid', 'delivering', 
'awaiting_verification', 'cancelled', 'draft'])
  firestore.rules:403:            || (fromState == 'paid' && toState in ['delivering', 'closed'])
  firestore.rules:404:            || (fromState == 'delivering' && toState in ['closed'])
  firestore.rules:405:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
  firestore.rules:406:      }
  firestore.rules:407:
  firestore.rules:408:      // ---------------------------------------------------------------------
  firestore.rules:409:      // /shops/{shopId}/projects/{projectId} — per PRD C3.1–C3.12, SAD §9
  firestore.rules:410:      // Core commerce collection: project lifecycle from draft to closed.
  firestore.rules:411:      // Field-partition discipline (ProjectCustomerPatch / ProjectOperatorPatch
  firestore.rules:412:      // / ProjectSystemPatch) is enforced at Dart compile-time via typed patch
  firestore.rules:413:      // classes + CI import audit. At the rule layer we enforce:
  firestore.rules:414:      //   1. Identity: who is writing (customer vs operator)
  firestore.rules:415:      //   2. State machine: which transitions are valid for each role
  firestore.rules:416:      //   3. shopId scoping + lifecycle freeze
  firestore.rules:417:      // ---------------------------------------------------------------------
  firestore.rules:418:
  firestore.rules:419:      match /projects/{projectId} {
  firestore.rules:420:        // Read: customer sees only own projects; operator sees all.
  firestore.rules:421:        // BE002 fix: restrict customer reads to their own projects to
  firestore.rules:422:        // prevent PII leakage (phone, VPA, name) of other customers.
  firestore.rules:423:        allow read: if isSignedIn()
  firestore.rules:424:                    && (resource.data.customerUid == request.auth.uid
  firestore.rules:425:                        || isShopOperator(shopId));
  firestore.rules:426:
  firestore.rules:427:        // Create: customer creates draft. Anonymous or phone-verified.
  firestore.rules:428:        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
  firestore.rules:429:        // authenticated users from another shop are blocked.
  firestore.rules:430:        //
  firestore.rules:431:        // Phase 5B hardening (PR #4):
  firestore.rules:432:        //   1. customerId == auth.uid   — closes the customerUid/customerId
  firestore.rules:433:        //      mismatch attack via REST API where one identity field bypassed
  firestore.rules:434:        //      the partition check while the other tagged the doc to a victim.
  firestore.rules:435:        //   2. keys().hasOnly([...])    — exact-keys allowlist. Settlement
  firestore.rules:436:        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
  firestore.rules:437:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
  firestore.rules:438:        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
  firestore.rules:439:        //      upiTransactionId cannot be pre-set at create — they belong to
  firestore.rules:440:        //      operator-update or system-patch flows.
  firestore.rules:441:        //   3. amountReceivedByShop IS allowed at create but constrained to
  firestore.rules:442:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
  firestore.rules:443:        //      non-zero value at create is money-state pre-pollution and is
  firestore.rules:444:        //      rejected; the Triple Zero invariant remains enforced at the
  firestore.rules:445:        //      paid/closed state transitions in `allow update` below.
  firestore.rules:446:        //   4. shopIsWritable(shopId) — Phase 5B r3 (Codex r2 #1).
  firestore.rules:447:        //      Honours the ADR-013 lifecycle freeze for anonymous callers
  firestore.rules:448:        //      too. Previously omitted on the (incorrect) premise that
  firestore.rules:449:        //      shopIsWritable's internal get() required the caller's
  firestore.rules:450:        //      shopId claim — it does not. Without this gate, an anonymous
  firestore.rules:451:        //      caller could create projects in a missing or deactivated
  firestore.rules:452:        //      shop, bypassing the documented write-freeze.
  firestore.rules:453:        allow create: if isSignedIn()
  firestore.rules:454:                      && shopIdMatches(shopId)
  firestore.rules:455:                      && callerShopMatchesOrUnset(shopId)
  firestore.rules:456:                      && shopIsWritable(shopId)
  firestore.rules:457:                      && request.resource.data.customerUid == request.auth.uid
  firestore.rules:458:                      && request.resource.data.customerId == request.auth.uid
  firestore.rules:459:                      && request.resource.data.state == 'draft'
  firestore.rules:460:                      && (
  firestore.rules:461:                        !('amountReceivedByShop' in request.resource.data)
  firestore.rules:462:                        || request.resource.data.amountReceivedByShop == 0
  firestore.rules:463:                      )
  firestore.rules:464:                      && request.resource.data.keys().hasOnly([
  firestore.rules:465:                           'projectId', 'shopId', 'customerUid', 'customerId',
  firestore.rules:466:                           'state', 'totalAmount', 'amountReceivedByShop',
  firestore.rules:467:                           'lineItems', 'lineItemsCount',
  firestore.rules:468:                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
  firestore.rules:469:                           'occasion', 'customerDisplayName', 'customerPhone',
  firestore.rules:470:                           'createdAt', 'updatedAt'
  firestore.rules:471:                         ]);
  firestore.rules:472:
  firestore.rules:473:        // Update: partitioned by identity + state machine + field restriction.
  firestore.rules:474:        // SEC004 fix: customer updates are now field-restricted via
  firestore.rules:475:        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
  firestore.rules:476:        // typed-patch classes. Without this, a malicious client could set
  firestore.rules:477:        // totalAmount: 0 via the Firebase REST API.
  firestore.rules:478:        //
  firestore.rules:479:        // §15.1.B Triple Zero invariant — the close-state predicate.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -Include *.dart,*.ts,*.tsx,*.js,*.jsx | Select-String -Pattern "applyOperatorRevertPatch|ProjectOperatorRevertPatch|revertReason|revertedByUid"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 23297ms:

packages\lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + 
`ProjectOperatorRevertPatch`
packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
_$ProjectOperatorRevertPatch {
packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
packages\lib_core\lib\src\models\project_patch.dart:333:    required String revertedByUid,
packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
packages\lib_core\lib\src\models\project_patch.dart:363:        'revertedByUid': revertedByUid,
packages\lib_core\lib\src\models\project_patch.dart:364:        'revertReason': reason,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1472:mixin _$ProjectOperatorRevertPatch {
packages\lib_core\lib\src\models\project_patch.freezed.dart:1473:  String get revertedByUid => throw 
_privateConstructorUsedError;
packages\lib_core\lib\src\models\project_patch.freezed.dart:1476:  /// Create a copy of ProjectOperatorRevertPatch
packages\lib_core\lib\src\models\project_patch.freezed.dart:1479:  
$ProjectOperatorRevertPatchCopyWith<ProjectOperatorRevertPatch>
packages\lib_core\lib\src\models\project_patch.freezed.dart:1484:abstract class 
$ProjectOperatorRevertPatchCopyWith<$Res> {
packages\lib_core\lib\src\models\project_patch.freezed.dart:1485:  factory 
$ProjectOperatorRevertPatchCopyWith(ProjectOperatorRevertPatch value,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1486:          $Res Function(ProjectOperatorRevertPatch) 
then) =
packages\lib_core\lib\src\models\project_patch.freezed.dart:1487:      _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1488:          ProjectOperatorRevertPatch>;
packages\lib_core\lib\src\models\project_patch.freezed.dart:1490:  $Res call({String revertedByUid, String reason});
packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:        $Val extends ProjectOperatorRevertPatch>
packages\lib_core\lib\src\models\project_patch.freezed.dart:1496:    implements 
$ProjectOperatorRevertPatchCopyWith<$Res> {
packages\lib_core\lib\src\models\project_patch.freezed.dart:1497:  
_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:  /// Create a copy of ProjectOperatorRevertPatch
packages\lib_core\lib\src\models\project_patch.freezed.dart:1509:    Object? revertedByUid = null,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1513:      revertedByUid: null == revertedByUid
packages\lib_core\lib\src\models\project_patch.freezed.dart:1514:          ? _value.revertedByUid
packages\lib_core\lib\src\models\project_patch.freezed.dart:1515:          : revertedByUid // ignore: 
cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\project_patch.freezed.dart:1526:abstract class 
_$$ProjectOperatorRevertPatchImplCopyWith<$Res>
packages\lib_core\lib\src\models\project_patch.freezed.dart:1527:    implements 
$ProjectOperatorRevertPatchCopyWith<$Res> {
packages\lib_core\lib\src\models\project_patch.freezed.dart:1528:  factory _$$ProjectOperatorRevertPatchImplCopyWith(
packages\lib_core\lib\src\models\project_patch.freezed.dart:1529:          _$ProjectOperatorRevertPatchImpl value,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1530:          $Res 
Function(_$ProjectOperatorRevertPatchImpl) then) =
packages\lib_core\lib\src\models\project_patch.freezed.dart:1531:      
__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>;
packages\lib_core\lib\src\models\project_patch.freezed.dart:1534:  $Res call({String revertedByUid, String reason});
packages\lib_core\lib\src\models\project_patch.freezed.dart:1538:class 
__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>
packages\lib_core\lib\src\models\project_patch.freezed.dart:1539:    extends 
_$ProjectOperatorRevertPatchCopyWithImpl<$Res,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1540:        _$ProjectOperatorRevertPatchImpl>
packages\lib_core\lib\src\models\project_patch.freezed.dart:1541:    implements 
_$$ProjectOperatorRevertPatchImplCopyWith<$Res> {
packages\lib_core\lib\src\models\project_patch.freezed.dart:1542:  __$$ProjectOperatorRevertPatchImplCopyWithImpl(
packages\lib_core\lib\src\models\project_patch.freezed.dart:1543:      _$ProjectOperatorRevertPatchImpl _value,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1544:      $Res Function(_$ProjectOperatorRevertPatchImpl) 
_then)
packages\lib_core\lib\src\models\project_patch.freezed.dart:1547:  /// Create a copy of ProjectOperatorRevertPatch
packages\lib_core\lib\src\models\project_patch.freezed.dart:1552:    Object? revertedByUid = null,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1555:    return _then(_$ProjectOperatorRevertPatchImpl(
packages\lib_core\lib\src\models\project_patch.freezed.dart:1556:      revertedByUid: null == revertedByUid
packages\lib_core\lib\src\models\project_patch.freezed.dart:1557:          ? _value.revertedByUid
packages\lib_core\lib\src\models\project_patch.freezed.dart:1558:          : revertedByUid // ignore: 
cast_nullable_to_non_nullable
packages\lib_core\lib\src\models\project_patch.freezed.dart:1570:class _$ProjectOperatorRevertPatchImpl extends 
_ProjectOperatorRevertPatch {
packages\lib_core\lib\src\models\project_patch.freezed.dart:1571:  const _$ProjectOperatorRevertPatchImpl(
packages\lib_core\lib\src\models\project_patch.freezed.dart:1572:      {required this.revertedByUid, required 
this.reason})
packages\lib_core\lib\src\models\project_patch.freezed.dart:1576:  final String revertedByUid;
packages\lib_core\lib\src\models\project_patch.freezed.dart:1582:    return 'ProjectOperatorRevertPatch(revertedByUid: 
$revertedByUid, reason: $reason)';
packages\lib_core\lib\src\models\project_patch.freezed.dart:1589:            other is _$ProjectOperatorRevertPatchImpl 
&&
packages\lib_core\lib\src\models\project_patch.freezed.dart:1590:            (identical(other.revertedByUid, 
revertedByUid) ||
packages\lib_core\lib\src\models\project_patch.freezed.dart:1591:                other.revertedByUid == revertedByUid) 
&&
packages\lib_core\lib\src\models\project_patch.freezed.dart:1596:  int get hashCode => Object.hash(runtimeType, 
revertedByUid, reason);
packages\lib_core\lib\src\models\project_patch.freezed.dart:1598:  /// Create a copy of ProjectOperatorRevertPatch
packages\lib_core\lib\src\models\project_patch.freezed.dart:1603:  
_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
packages\lib_core\lib\src\models\project_patch.freezed.dart:1604:      get copyWith => 
__$$ProjectOperatorRevertPatchImplCopyWithImpl<
packages\lib_core\lib\src\models\project_patch.freezed.dart:1605:          _$ProjectOperatorRevertPatchImpl>(this, 
_$identity);
packages\lib_core\lib\src\models\project_patch.freezed.dart:1608:abstract class _ProjectOperatorRevertPatch extends 
ProjectOperatorRevertPatch {
packages\lib_core\lib\src\models\project_patch.freezed.dart:1609:  const factory _ProjectOperatorRevertPatch(
packages\lib_core\lib\src\models\project_patch.freezed.dart:1610:      {required final String revertedByUid,
packages\lib_core\lib\src\models\project_patch.freezed.dart:1611:      required final String reason}) = 
_$ProjectOperatorRevertPatchImpl;
packages\lib_core\lib\src\models\project_patch.freezed.dart:1612:  const _ProjectOperatorRevertPatch._() : super._();
packages\lib_core\lib\src\models\project_patch.freezed.dart:1615:  String get revertedByUid;
packages\lib_core\lib\src\models\project_patch.freezed.dart:1619:  /// Create a copy of ProjectOperatorRevertPatch
packages\lib_core\lib\src\models\project_patch.freezed.dart:1623:  
_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
packages\lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + 
ProjectOperatorRevertPatch
packages\lib_core\lib\src\repositories\project_repo.dart:297:  /// Phase 6: replaces the implicit "operator can write 
{state, revertedByUid,
packages\lib_core\lib\src\repositories\project_repo.dart:298:  /// revertReason} via applyOperatorPatch" path with a 
transactional method
packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
packages\lib_core\lib\src\repositories\project_repo.dart:367:        'revertedByUid': patch.revertedByUid,
packages\lib_core\lib\src\repositories\project_repo.dart:376:        'previousState=$previousState 
by=${patch.revertedByUid}');
packages\lib_core\test\repositories\project_repo_test.dart:979:  // applyOperatorRevertPatch — Phase 6 (operator's 
typed revert + audit row)
packages\lib_core\test\repositories\project_repo_test.dart:989:  group('applyOperatorRevertPatch', () {
packages\lib_core\test\repositories\project_repo_test.dart:1005:      await repo.applyOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1007:        const ProjectOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1008:          revertedByUid: 'op-alice',
packages\lib_core\test\repositories\project_repo_test.dart:1026:      expect(data['revertedByUid'], 'op-alice');
packages\lib_core\test\repositories\project_repo_test.dart:1027:      expect(data['revertReason'], 'Customer disputed 
payment');
packages\lib_core\test\repositories\project_repo_test.dart:1049:      await repo.applyOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1051:        const ProjectOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1052:          revertedByUid: 'op-alice',
packages\lib_core\test\repositories\project_repo_test.dart:1079:      await repo.applyOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1081:        const ProjectOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1082:          revertedByUid: 'op-bob',
packages\lib_core\test\repositories\project_repo_test.dart:1098:      expect(audit['revertedByUid'], 'op-bob');
packages\lib_core\test\repositories\project_repo_test.dart:1107:        () => repo.applyOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1109:          const ProjectOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1110:            revertedByUid: 'op-x',
packages\lib_core\test\repositories\project_repo_test.dart:1134:        () => repo.applyOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1136:          const ProjectOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1137:            revertedByUid: 'op-y',
packages\lib_core\test\repositories\project_repo_test.dart:1164:        () => repo.applyOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1166:          const ProjectOperatorRevertPatch(
packages\lib_core\test\repositories\project_repo_test.dart:1167:            revertedByUid: 'op-z',
packages\lib_core\test\cross_tenant_integrity_test.dart:296:          'applyOperatorRevertPatch writes audit row 
scoped to caller shopId (Phase 6)',
packages\lib_core\test\cross_tenant_integrity_test.dart:299:        // applyOperatorRevertPatch must live under the 
SAME shopId path
packages\lib_core\test\cross_tenant_integrity_test.dart:319:        await repo.applyOperatorRevertPatch(
packages\lib_core\test\cross_tenant_integrity_test.dart:321:          const ProjectOperatorRevertPatch(
packages\lib_core\test\cross_tenant_integrity_test.dart:322:            revertedByUid: 'op-shape',
tools\dist\cross_tenant_integrity.test.js:1980:        test('operator can revert committed project to draft 
(ProjectOperatorRevertPatch)', async () => {
tools\dist\cross_tenant_integrity.test.js:2017:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2018:                revertReason: 'Customer changed mind',
tools\dist\cross_tenant_integrity.test.js:2540:    // require revertedByUid==caller, revertReason present, and all 
downstream
tools\dist\cross_tenant_integrity.test.js:2563:        test('Phase 6 — operator revert without revertedByUid is 
denied', async () => {
tools\dist\cross_tenant_integrity.test.js:2573:                // revertedByUid intentionally absent
tools\dist\cross_tenant_integrity.test.js:2574:                revertReason: 'wrong customer',
tools\dist\cross_tenant_integrity.test.js:2589:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2590:                revertReason: 'wrong customer',
tools\dist\cross_tenant_integrity.test.js:2610:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2611:                revertReason: 'Customer disputed payment',
tools\dist\cross_tenant_integrity.test.js:2623:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2640:                    revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2652:        test('Phase 6 r3 (Codex r3 #2) — operator revert with null 
revertReason is denied', async () => {
tools\dist\cross_tenant_integrity.test.js:2653:            // The original 'revertReason' in body check accepted null 
values.
tools\dist\cross_tenant_integrity.test.js:2666:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2667:                revertReason: null, // null value — must be denied
tools\dist\cross_tenant_integrity.test.js:2671:        test('Phase 6 r3 (Codex r3 #2) — operator revert with 
empty-string revertReason is denied', async () => {
tools\dist\cross_tenant_integrity.test.js:2683:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2684:                revertReason: '', // empty string — must be denied
tools\dist\cross_tenant_integrity.test.js:2709:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2710:                revertReason: 'should fail',
tools\dist\cross_tenant_integrity.test.js:2729:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2730:                revertReason: 'should not work',
tools\dist\cross_tenant_integrity.test.js:2745:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2763:                revertedByUid: 'op-shop_1-owner',
tools\dist\cross_tenant_integrity.test.js:2781:                    revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:2378:    test('operator can revert committed project to draft 
(ProjectOperatorRevertPatch)', async () => {
tools\src\cross_tenant_integrity.test.ts:2416:            revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:2417:            revertReason: 'Customer changed mind',
tools\src\cross_tenant_integrity.test.ts:3053:  // require revertedByUid==caller, revertReason present, and all 
downstream
tools\src\cross_tenant_integrity.test.ts:3082:    test('Phase 6 — operator revert without revertedByUid is denied', 
async () => {
tools\src\cross_tenant_integrity.test.ts:3093:          // revertedByUid intentionally absent
tools\src\cross_tenant_integrity.test.ts:3094:          revertReason: 'wrong customer',
tools\src\cross_tenant_integrity.test.ts:3112:          revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3113:          revertReason: 'wrong customer',
tools\src\cross_tenant_integrity.test.ts:3136:          revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3137:          revertReason: 'Customer disputed payment',
tools\src\cross_tenant_integrity.test.ts:3152:            revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3171:            revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3186:    test('Phase 6 r3 (Codex r3 #2) — operator revert with null 
revertReason is denied', async () => {
tools\src\cross_tenant_integrity.test.ts:3187:      // The original 'revertReason' in body check accepted null values.
tools\src\cross_tenant_integrity.test.ts:3201:          revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3202:          revertReason: null, // null value — must be denied
tools\src\cross_tenant_integrity.test.ts:3208:    test('Phase 6 r3 (Codex r3 #2) — operator revert with empty-string 
revertReason is denied', async () => {
tools\src\cross_tenant_integrity.test.ts:3221:          revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3222:          revertReason: '', // empty string — must be denied
tools\src\cross_tenant_integrity.test.ts:3250:          revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3251:          revertReason: 'should fail',
tools\src\cross_tenant_integrity.test.ts:3273:          revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3274:          revertReason: 'should not work',
tools\src\cross_tenant_integrity.test.ts:3292:            revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3313:            revertedByUid: 'op-shop_1-owner',
tools\src\cross_tenant_integrity.test.ts:3333:            revertedByUid: 'op-shop_1-owner',



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9 --name-status' in C:\Alok\Business Projects\Almira-Project
 succeeded in 394ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Force' in C:\Alok\Business Projects\Almira-Project
 succeeded in 540ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
d--h--          5/1/2026   9:29 PM                .git                                                                 
d-----         4/11/2026  12:45 PM                .github                                                              
d-----         4/30/2026   3:19 PM                .idea                                                                
d-----         4/29/2026  10:33 PM                .remember                                                            
d-----         4/26/2026  11:51 PM                .serena                                                              
d-----          5/1/2026   8:03 PM                .tmp-config                                                          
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
-a----          5/1/2026   9:28 PM         301556 firestore-debug.log                                                  
-a----         4/12/2026   8:42 PM           1578 firestore.indexes.json                                               
-a----          5/1/2026   9:27 PM          58413 firestore.rules                                                      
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



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart test packages/lib_core/test/repositories/project_repo_test.dart --plain-name applyOperatorRevertPatch' in C:\Alok\Business Projects\Almira-Project
2026-05-02T01:33:11.408906Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.2 seconds
Output:
command timed out after 120206 milliseconds

 exited 124 in 120206ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 367ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/src/models/project.dart -Pattern "paymentMethod|customerVpa|paidAt|committedAt|reverted|upi" -Context 2,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:

  packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
  packages\lib_core\lib\src\models\project.dart:49:///   Operator-owned: `state`, `totalAmount`, 
`amountReceivedByShop`,
> packages\lib_core\lib\src\models\project.dart:50:///                   `lineItems`, `committedAt`, `paidAt`, 
`deliveredAt`,
  packages\lib_core\lib\src\models\project.dart:51:///                   `closedAt`, `customerDisplayName`, 
`customerPhone`,
> packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
  packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
  packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  packages\lib_core\lib\src\models\project.dart:55:///                   (Cloud Function writes only)
  packages\lib_core\lib\src\models\project.dart:96:
  packages\lib_core\lib\src\models\project.dart:97:    /// Operator-owned. Set when customer enters phone OTP at 
commit.
> packages\lib_core\lib\src\models\project.dart:98:    DateTime? committedAt,
> packages\lib_core\lib\src\models\project.dart:99:    DateTime? paidAt,
  packages\lib_core\lib\src\models\project.dart:100:    DateTime? deliveredAt,
  packages\lib_core\lib\src\models\project.dart:101:    DateTime? closedAt,
  packages\lib_core\lib\src\models\project.dart:102:
> packages\lib_core\lib\src\models\project.dart:103:    /// Operator-owned. Read from customer_memory or UPI intent 
return.
  packages\lib_core\lib\src\models\project.dart:104:    String? customerDisplayName,
  packages\lib_core\lib\src\models\project.dart:105:    String? customerPhone,
> packages\lib_core\lib\src\models\project.dart:106:    String? customerVpa,
  packages\lib_core\lib\src\models\project.dart:107:
  packages\lib_core\lib\src\models\project.dart:108:    /// Operator-owned. Links to the Pariwar pillar 
(feature-flagged).
  packages\lib_core\lib\src\models\project.dart:109:    String? decisionCircleId,
  packages\lib_core\lib\src\models\project.dart:110:
  packages\lib_core\lib\src\models\project.dart:111:    /// Operator-owned. Payment method chosen by customer at 
checkout.
> packages\lib_core\lib\src\models\project.dart:112:    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for 
draft.
> packages\lib_core\lib\src\models\project.dart:113:    String? paymentMethod,
  packages\lib_core\lib\src\models\project.dart:114:
  packages\lib_core\lib\src\models\project.dart:115:    /// Operator-owned. Links to the ADR-010 accounting mirror.
  packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/models/project.dart -TotalCount 160' in C:\Alok\Business Projects\Almira-Project
 succeeded in 393ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/src/repositories/project_repo.dart -Pattern "committedAt" -Context 3,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 432ms:

  packages\lib_core\lib\src\repositories\project_repo.dart:477:  ///   1. Reads the current Project snapshot
  packages\lib_core\lib\src\repositories\project_repo.dart:478:  ///   2. Asserts state is 'draft' or 'negotiating'
  packages\lib_core\lib\src\repositories\project_repo.dart:479:  ///   3. Computes totalAmount from 
sum(lineItems[].quantity * unitPriceInr)
> packages\lib_core\lib\src\repositories\project_repo.dart:480:  ///   4. Sets state = 'committed' + committedAt + 
customerPhone/DisplayName
  packages\lib_core\lib\src\repositories\project_repo.dart:481:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:482:  /// **Phase 3 (2026-04-30):** the commit deliberately 
does NOT set
  packages\lib_core\lib\src\repositories\project_repo.dart:483:  /// `amountReceivedByShop`. The field stays at 0 from 
creation through
  packages\lib_core\lib\src\repositories\project_repo.dart:534:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:535:
  packages\lib_core\lib\src\repositories\project_repo.dart:536:      final map = patch.toFirestoreMap(totalAmount: 
totalAmount);
> packages\lib_core\lib\src\repositories\project_repo.dart:537:      map['committedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:538:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:539:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:540:    });



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path tools/src/cross_tenant_integrity.test.ts | Select-Object -Skip 2340 -First 110' in C:\Alok\Business Projects\Almira-Project
 succeeded in 431ms:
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
            // Phase 6 r2 (Codex r2 #1): null payment metadata too.
            paymentMethod: null,
            customerVpa: null,
            revertedByUid: 'op-shop_1-owner',
            revertReason: 'Customer changed mind',
            updatedAt: new Date(),
          }),
      );
    });
  });

  // -------------------------------------------------------------------------
  // Phase 3 â€” payment correctness: customer cannot write state=paid/delivering/
  // closed, cannot mutate amountReceivedByShop or paidAt; operator paid/closed
  // require Triple Zero in same write; D.2 four-branch transition isolation;
  // explicit source-state check on price-acceptance; COD same-state branch.
  // -------------------------------------------------------------------------

  describe('Phase 3 â€” payment-state hardening', () => {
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Skip 470 -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 425ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "isYugmaAdmin" -Context 0,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 443ms:

> firestore.rules:144:    function isYugmaAdmin() {
  firestore.rules:145:      return isSignedIn() && request.auth.token.yugmaAdmin == true;
  firestore.rules:146:    }
> firestore.rules:1001:          allow read: if isYugmaAdmin() || isShopOperator(shopId);
  firestore.rules:1002:          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
  firestore.rules:1003:          // not require presence; combine with hasAll to require the full
> firestore.rules:1034:      allow read: if isYugmaAdmin();
  firestore.rules:1035:      allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
  firestore.rules:1036:
> firestore.rules:1038:        allow read: if isYugmaAdmin();
  firestore.rules:1039:        allow write: if false;
  firestore.rules:1040:      }



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/src/cross_tenant_integrity.test.ts -Pattern "ctxAsShopOperator|op-shop" -Context 0,20 | Select-Object -First 80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 521ms:

> tools\src\cross_tenant_integrity.test.ts:305:function ctxAsShopOperator(shopId: string) {
  tools\src\cross_tenant_integrity.test.ts:306:  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
  tools\src\cross_tenant_integrity.test.ts:307:    shopId,
  tools\src\cross_tenant_integrity.test.ts:308:    // Canonical role per Dart enum + rule helper (drift §15.2.C).
  tools\src\cross_tenant_integrity.test.ts:309:    role: 'bhaiya',
  tools\src\cross_tenant_integrity.test.ts:310:    firebase: { sign_in_provider: 'google.com' },
  tools\src\cross_tenant_integrity.test.ts:311:  });
  tools\src\cross_tenant_integrity.test.ts:312:}
  tools\src\cross_tenant_integrity.test.ts:313:
  tools\src\cross_tenant_integrity.test.ts:314:function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
  tools\src\cross_tenant_integrity.test.ts:315:  return testEnv.authenticatedContext(uid, {
  tools\src\cross_tenant_integrity.test.ts:316:    shopId,
  tools\src\cross_tenant_integrity.test.ts:317:    firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:318:  });
  tools\src\cross_tenant_integrity.test.ts:319:}
  tools\src\cross_tenant_integrity.test.ts:320:
  tools\src\cross_tenant_integrity.test.ts:321:async function setShopLifecycle(
  tools\src\cross_tenant_integrity.test.ts:322:  shopId: string,
  tools\src\cross_tenant_integrity.test.ts:323:  lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',
  tools\src\cross_tenant_integrity.test.ts:324:): Promise<void> {
  tools\src\cross_tenant_integrity.test.ts:325:  await testEnv.withSecurityRulesDisabled(async (ctx) => {
> tools\src\cross_tenant_integrity.test.ts:378:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:379:        await assertFails(
  tools\src\cross_tenant_integrity.test.ts:380:          
db.collection('shops').doc('shop_0').collection(collection).get(),
  tools\src\cross_tenant_integrity.test.ts:381:        );
  tools\src\cross_tenant_integrity.test.ts:382:      },
  tools\src\cross_tenant_integrity.test.ts:383:    );
  tools\src\cross_tenant_integrity.test.ts:384:
  tools\src\cross_tenant_integrity.test.ts:385:    test.each(PUBLIC_SUB_COLLECTIONS)(
  tools\src\cross_tenant_integrity.test.ts:386:      'shop_1 operator CAN read /shops/shop_0/%s (public by design)',
  tools\src\cross_tenant_integrity.test.ts:387:      async (collection) => {
  tools\src\cross_tenant_integrity.test.ts:388:        // Theme + feature-flag mirrors are intentionally 
signed-in-readable
  tools\src\cross_tenant_integrity.test.ts:389:        // so the marketing site and customer apps can render any shop's
  tools\src\cross_tenant_integrity.test.ts:390:        // branding without per-shop auth. Cross-tenant READ here is 
design,
  tools\src\cross_tenant_integrity.test.ts:391:        // not a leak — write paths remain shop-scoped (see operator 
write
  tools\src\cross_tenant_integrity.test.ts:392:        // rejection tests below).
> tools\src\cross_tenant_integrity.test.ts:393:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:394:        await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:395:          
db.collection('shops').doc('shop_0').collection(collection).get(),
  tools\src\cross_tenant_integrity.test.ts:396:        );
  tools\src\cross_tenant_integrity.test.ts:397:      },
  tools\src\cross_tenant_integrity.test.ts:398:    );
  tools\src\cross_tenant_integrity.test.ts:399:
  tools\src\cross_tenant_integrity.test.ts:400:    test('shop_1 operator CAN read /shops/shop_0 doc (public by 
design)',
  tools\src\cross_tenant_integrity.test.ts:401:      async () => {
  tools\src\cross_tenant_integrity.test.ts:402:        // The shop doc itself (brandName, ownerUid, lifecycle) is 
public
  tools\src\cross_tenant_integrity.test.ts:403:        // for marketing site discovery. PII lives under shop-scoped
  tools\src\cross_tenant_integrity.test.ts:404:        // sub-collections (customers/, customer_memory/, udhaarLedger/)
  tools\src\cross_tenant_integrity.test.ts:405:        // which are tenant-private — see PRIVATE_SUB_COLLECTIONS tests.
> tools\src\cross_tenant_integrity.test.ts:406:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:407:        await 
assertSucceeds(db.collection('shops').doc('shop_0').get());
  tools\src\cross_tenant_integrity.test.ts:408:      },
  tools\src\cross_tenant_integrity.test.ts:409:    );
  tools\src\cross_tenant_integrity.test.ts:410:  });
  tools\src\cross_tenant_integrity.test.ts:411:
  tools\src\cross_tenant_integrity.test.ts:412:  // ---- AC #6: cross-tenant WRITE rejection ----
  tools\src\cross_tenant_integrity.test.ts:413:
  tools\src\cross_tenant_integrity.test.ts:414:  describe('shop_1 operator → shop_0 writes', () => {
  tools\src\cross_tenant_integrity.test.ts:415:    test('shop_1 operator cannot create a doc in shop_0/udhaarLedger', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:416:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:417:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:418:        db
  tools\src\cross_tenant_integrity.test.ts:419:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:420:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:421:          .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:422:          .add({
  tools\src\cross_tenant_integrity.test.ts:423:            shopId: 'shop_0',
  tools\src\cross_tenant_integrity.test.ts:424:            customerId: 'malicious',
  tools\src\cross_tenant_integrity.test.ts:425:            recordedAmount: 999,
  tools\src\cross_tenant_integrity.test.ts:426:            runningBalance: 999,
  tools\src\cross_tenant_integrity.test.ts:427:          }),
  tools\src\cross_tenant_integrity.test.ts:428:      );
  tools\src\cross_tenant_integrity.test.ts:429:    });
  tools\src\cross_tenant_integrity.test.ts:430:
  tools\src\cross_tenant_integrity.test.ts:431:    test('shop_1 operator cannot update shop_0/theme/current', async () 
=> {
> tools\src\cross_tenant_integrity.test.ts:432:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:433:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:434:        db
  tools\src\cross_tenant_integrity.test.ts:435:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:436:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:437:          .collection('theme')
  tools\src\cross_tenant_integrity.test.ts:438:          .doc('current')
  tools\src\cross_tenant_integrity.test.ts:439:          .update({ primaryColor: '#FF0000' }),
  tools\src\cross_tenant_integrity.test.ts:440:      );
  tools\src\cross_tenant_integrity.test.ts:441:    });
  tools\src\cross_tenant_integrity.test.ts:442:  });
  tools\src\cross_tenant_integrity.test.ts:443:
  tools\src\cross_tenant_integrity.test.ts:444:  // ---- Sanity: same-shop reads/writes succeed (no false positives) 
----
  tools\src\cross_tenant_integrity.test.ts:445:
  tools\src\cross_tenant_integrity.test.ts:446:  describe('shop_1 operator → shop_1 reads (must succeed)', () => {
  tools\src\cross_tenant_integrity.test.ts:447:    test('shop_1 operator can read /shops/shop_1', async () => {
> tools\src\cross_tenant_integrity.test.ts:448:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:449:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
  tools\src\cross_tenant_integrity.test.ts:450:    });
  tools\src\cross_tenant_integrity.test.ts:451:
  tools\src\cross_tenant_integrity.test.ts:452:    test('shop_1 operator can read /shops/shop_1/theme/current', async 
() => {
> tools\src\cross_tenant_integrity.test.ts:453:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:454:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:455:        db
  tools\src\cross_tenant_integrity.test.ts:456:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:457:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:458:          .collection('theme')
  tools\src\cross_tenant_integrity.test.ts:459:          .doc('current')
  tools\src\cross_tenant_integrity.test.ts:460:          .get(),
  tools\src\cross_tenant_integrity.test.ts:461:      );
  tools\src\cross_tenant_integrity.test.ts:462:    });
  tools\src\cross_tenant_integrity.test.ts:463:  });
  tools\src\cross_tenant_integrity.test.ts:464:
  tools\src\cross_tenant_integrity.test.ts:465:  // ---- AC #7: udhaar forbidden vocabulary (ADR-010) ----
  tools\src\cross_tenant_integrity.test.ts:466:
  tools\src\cross_tenant_integrity.test.ts:467:  describe('udhaar ledger forbidden vocabulary (ADR-010)', () => {
  tools\src\cross_tenant_integrity.test.ts:468:    const FORBIDDEN_FIELDS = [
  tools\src\cross_tenant_integrity.test.ts:469:      'interest',
  tools\src\cross_tenant_integrity.test.ts:470:      'interestRate',
  tools\src\cross_tenant_integrity.test.ts:471:      'overdueFee',
  tools\src\cross_tenant_integrity.test.ts:472:      'dueDate',
  tools\src\cross_tenant_integrity.test.ts:473:      'lendingTerms',
> tools\src\cross_tenant_integrity.test.ts:482:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:483:        await assertFails(
  tools\src\cross_tenant_integrity.test.ts:484:          db
  tools\src\cross_tenant_integrity.test.ts:485:            .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:486:            .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:487:            .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:488:            .add({
  tools\src\cross_tenant_integrity.test.ts:489:              shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:490:              customerId: 'cust-1',
  tools\src\cross_tenant_integrity.test.ts:491:              recordedAmount: 10000,
  tools\src\cross_tenant_integrity.test.ts:492:              runningBalance: 10000,
  tools\src\cross_tenant_integrity.test.ts:493:              [forbiddenField]: 'malicious-value',
  tools\src\cross_tenant_integrity.test.ts:494:            }),
  tools\src\cross_tenant_integrity.test.ts:495:        );
  tools\src\cross_tenant_integrity.test.ts:496:      },
  tools\src\cross_tenant_integrity.test.ts:497:    );
  tools\src\cross_tenant_integrity.test.ts:498:
  tools\src\cross_tenant_integrity.test.ts:499:    test('allows udhaar write with only permitted fields', async () => {
> tools\src\cross_tenant_integrity.test.ts:500:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:501:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:502:        db
  tools\src\cross_tenant_integrity.test.ts:503:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:504:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:505:          .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:506:          .add({
  tools\src\cross_tenant_integrity.test.ts:507:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:508:            customerId: 'cust-1',
  tools\src\cross_tenant_integrity.test.ts:509:            recordedAmount: 5000,
  tools\src\cross_tenant_integrity.test.ts:510:            runningBalance: 5000,
  tools\src\cross_tenant_integrity.test.ts:511:            acknowledgedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:512:            partialPaymentReferences: [],
  tools\src\cross_tenant_integrity.test.ts:513:          }),
  tools\src\cross_tenant_integrity.test.ts:514:      );
  tools\src\cross_tenant_integrity.test.ts:515:    });
  tools\src\cross_tenant_integrity.test.ts:516:  });
  tools\src\cross_tenant_integrity.test.ts:517:
  tools\src\cross_tenant_integrity.test.ts:518:  // ---- Default deny ----
  tools\src\cross_tenant_integrity.test.ts:519:
  tools\src\cross_tenant_integrity.test.ts:520:  describe('catch-all default deny', () => {
> tools\src\cross_tenant_integrity.test.ts:522:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:523:      await assertFails(db.collection('martian_data').doc('any').get());
  tools\src\cross_tenant_integrity.test.ts:524:    });
  tools\src\cross_tenant_integrity.test.ts:525:
  tools\src\cross_tenant_integrity.test.ts:526:    test('unauthenticated user cannot read any shop', async () => {
  tools\src\cross_tenant_integrity.test.ts:527:      const db = testEnv.unauthenticatedContext().firestore();
  tools\src\cross_tenant_integrity.test.ts:528:      await assertFails(db.collection('shops').doc('shop_1').get());
  tools\src\cross_tenant_integrity.test.ts:529:    });
  tools\src\cross_tenant_integrity.test.ts:530:  });
  tools\src\cross_tenant_integrity.test.ts:531:
  tools\src\cross_tenant_integrity.test.ts:532:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:533:  // SAD v1.0.4 ADR-013 — Shop lifecycle write-freeze (R16 / DPDP Act)
  tools\src\cross_tenant_integrity.test.ts:534:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:535:
  tools\src\cross_tenant_integrity.test.ts:536:  describe('shop lifecycle write-freeze (ADR-013)', () => {
  tools\src\cross_tenant_integrity.test.ts:537:    test.each(['deactivating', 'purge_scheduled', 'purged'] as const)(
  tools\src\cross_tenant_integrity.test.ts:538:      'shopLifecycle=%s rejects operator writes to udhaarLedger',
  tools\src\cross_tenant_integrity.test.ts:539:      async (lifecycle) => {
  tools\src\cross_tenant_integrity.test.ts:540:        await setShopLifecycle('shop_1', lifecycle);
> tools\src\cross_tenant_integrity.test.ts:541:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:542:
  tools\src\cross_tenant_integrity.test.ts:543:        await assertFails(
  tools\src\cross_tenant_integrity.test.ts:544:          db
  tools\src\cross_tenant_integrity.test.ts:545:            .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:546:            .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:547:            .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:548:            .add({
  tools\src\cross_tenant_integrity.test.ts:549:              shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:550:              customerId: 'cust-1',
  tools\src\cross_tenant_integrity.test.ts:551:              recordedAmount: 5000,
  tools\src\cross_tenant_integrity.test.ts:552:              runningBalance: 5000,
  tools\src\cross_tenant_integrity.test.ts:553:            }),
  tools\src\cross_tenant_integrity.test.ts:554:        );
  tools\src\cross_tenant_integrity.test.ts:555:      },
  tools\src\cross_tenant_integrity.test.ts:556:    );
  tools\src\cross_tenant_integrity.test.ts:557:
  tools\src\cross_tenant_integrity.test.ts:558:    test('shopLifecycle=active allows operator writes to udhaarLedger', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:559:      // Sanity: with active state, same write succeeds (no false 
positive)
> tools\src\cross_tenant_integrity.test.ts:560:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:561:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:562:        db
  tools\src\cross_tenant_integrity.test.ts:563:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:564:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:565:          .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:566:          .add({
  tools\src\cross_tenant_integrity.test.ts:567:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:568:            customerId: 'cust-1',
  tools\src\cross_tenant_integrity.test.ts:569:            recordedAmount: 5000,
  tools\src\cross_tenant_integrity.test.ts:570:            runningBalance: 5000,
  tools\src\cross_tenant_integrity.test.ts:571:          }),
  tools\src\cross_tenant_integrity.test.ts:572:      );
  tools\src\cross_tenant_integrity.test.ts:573:    });
  tools\src\cross_tenant_integrity.test.ts:574:
  tools\src\cross_tenant_integrity.test.ts:575:    test('shopLifecycle=deactivating rejects theme/current writes', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:576:      await setShopLifecycle('shop_1', 'deactivating');
> tools\src\cross_tenant_integrity.test.ts:577:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:578:
  tools\src\cross_tenant_integrity.test.ts:579:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:580:        db
  tools\src\cross_tenant_integrity.test.ts:581:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:582:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:583:          .collection('theme')
  tools\src\cross_tenant_integrity.test.ts:584:          .doc('current')
  tools\src\cross_tenant_integrity.test.ts:585:          .update({ primaryColor: '#FF0000' }),
  tools\src\cross_tenant_integrity.test.ts:586:      );
  tools\src\cross_tenant_integrity.test.ts:587:    });
  tools\src\cross_tenant_integrity.test.ts:588:
  tools\src\cross_tenant_integrity.test.ts:589:    test('shopLifecycle=deactivating still allows reads (DPDP retention 
window)', async () => {
  tools\src\cross_tenant_integrity.test.ts:590:      await setShopLifecycle('shop_1', 'deactivating');
> tools\src\cross_tenant_integrity.test.ts:591:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:592:
  tools\src\cross_tenant_integrity.test.ts:593:      await assertSucceeds(db.collection('shops').doc('shop_1').get());
  tools\src\cross_tenant_integrity.test.ts:594:    });
  tools\src\cross_tenant_integrity.test.ts:595:  });
  tools\src\cross_tenant_integrity.test.ts:596:
  tools\src\cross_tenant_integrity.test.ts:597:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:598:  // PRD I6.12 AC #5(b) + #5(c) + #6 — partition-discipline rule 
enforcement
  tools\src\cross_tenant_integrity.test.ts:599:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:600:  //
  tools\src\cross_tenant_integrity.test.ts:601:  // These tests verify that the Firestore security rule layer (not 
just the
  tools\src\cross_tenant_integrity.test.ts:602:  // Dart type system) rejects cross-partition writes. This is critical
  tools\src\cross_tenant_integrity.test.ts:603:  // because a malicious customer_app build could bypass the Dart 
sealed-union
  tools\src\cross_tenant_integrity.test.ts:604:  // partition and write raw Maps directly to Firestore — the rule 
layer is
  tools\src\cross_tenant_integrity.test.ts:605:  // the last line of defense.
  tools\src\cross_tenant_integrity.test.ts:606:  //
  tools\src\cross_tenant_integrity.test.ts:607:  // Added in Sprint 2.3 cleanup per code review finding Agent B 🟡 #4.
  tools\src\cross_tenant_integrity.test.ts:608:  // Note: the v1 firestore.rules does NOT yet have Project/ChatThread/
  tools\src\cross_tenant_integrity.test.ts:609:  // UdhaarLedger sub-collection rules because those stories land in 
Sprint
  tools\src\cross_tenant_integrity.test.ts:610:  // 4+ (C3.1, P2.4, P2.5). These tests use the existing `udhaarLedger`
  tools\src\cross_tenant_integrity.test.ts:611:  // sub-collection as the partition test surface because it's the only
> tools\src\cross_tenant_integrity.test.ts:621:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:622:        // Walk through every forbidden field individually — confirms 
that
  tools\src\cross_tenant_integrity.test.ts:623:        // the rule's hasForbiddenUdhaarFields() helper is exhaustive 
AND
  tools\src\cross_tenant_integrity.test.ts:624:        // that the rule layer rejects regardless of the operator's 
tier.
  tools\src\cross_tenant_integrity.test.ts:625:        // This is the multi-day offline replay invariant: even if a
  tools\src\cross_tenant_integrity.test.ts:626:        // compromised client construction bypasses the Dart partition
  tools\src\cross_tenant_integrity.test.ts:627:        // patches and builds a raw Map with forbidden fields, the rule
  tools\src\cross_tenant_integrity.test.ts:628:        // layer blocks it.
  tools\src\cross_tenant_integrity.test.ts:629:        for (const field of [
  tools\src\cross_tenant_integrity.test.ts:630:          'interest',
  tools\src\cross_tenant_integrity.test.ts:631:          'interestRate',
  tools\src\cross_tenant_integrity.test.ts:632:          'overdueFee',
  tools\src\cross_tenant_integrity.test.ts:633:          'dueDate',
  tools\src\cross_tenant_integrity.test.ts:634:          'lendingTerms',
  tools\src\cross_tenant_integrity.test.ts:635:          'borrowerObligation',
  tools\src\cross_tenant_integrity.test.ts:636:          'defaultStatus',
  tools\src\cross_tenant_integrity.test.ts:637:          'collectionAttempt',
  tools\src\cross_tenant_integrity.test.ts:638:        ]) {
  tools\src\cross_tenant_integrity.test.ts:639:          await assertFails(
  tools\src\cross_tenant_integrity.test.ts:640:            db
  tools\src\cross_tenant_integrity.test.ts:641:              .collection('shops')
> tools\src\cross_tenant_integrity.test.ts:660:        const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:661:        await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:662:          db
  tools\src\cross_tenant_integrity.test.ts:663:            .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:664:            .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:665:            .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:666:            .add({
  tools\src\cross_tenant_integrity.test.ts:667:              shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:668:              customerId: 'cust-1',
  tools\src\cross_tenant_integrity.test.ts:669:              recordedAmount: 10000,
  tools\src\cross_tenant_integrity.test.ts:670:              runningBalance: 7500,
  tools\src\cross_tenant_integrity.test.ts:671:              acknowledgedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:672:              partialPaymentReferences: ['txn-1', 'txn-2'],
  tools\src\cross_tenant_integrity.test.ts:673:              // SAD v1.0.4 RBI guardrail fields (not forbidden)
  tools\src\cross_tenant_integrity.test.ts:674:              reminderOptInByBhaiya: true,
  tools\src\cross_tenant_integrity.test.ts:675:              reminderCountLifetime: 1,
  tools\src\cross_tenant_integrity.test.ts:676:              reminderCadenceDays: 14,
  tools\src\cross_tenant_integrity.test.ts:677:            }),
  tools\src\cross_tenant_integrity.test.ts:678:        );
  tools\src\cross_tenant_integrity.test.ts:679:      },
  tools\src\cross_tenant_integrity.test.ts:680:    );
> tools\src\cross_tenant_integrity.test.ts:756:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:757:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:758:        db
  tools\src\cross_tenant_integrity.test.ts:759:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:760:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:761:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:762:          .doc('p-tz-ok')
  tools\src\cross_tenant_integrity.test.ts:763:          .update({ state: 'closed', updatedAt: new Date() }),
  tools\src\cross_tenant_integrity.test.ts:764:      );
  tools\src\cross_tenant_integrity.test.ts:765:    });
  tools\src\cross_tenant_integrity.test.ts:766:
  tools\src\cross_tenant_integrity.test.ts:767:    test('operator close with mismatched amounts is REJECTED', async () 
=> {
  tools\src\cross_tenant_integrity.test.ts:768:      await seedProjectInDelivering('shop_1', 'p-tz-bad', 25000, 24000);
> tools\src\cross_tenant_integrity.test.ts:769:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:770:      // The threat model: a REST client bypassing the Dart typed 
patches
  tools\src\cross_tenant_integrity.test.ts:771:      // tries to close while the shop received less than totalAmount.
  tools\src\cross_tenant_integrity.test.ts:772:      // Dart-side `Project.zeroCommissionSatisfied` would catch this in
  tools\src\cross_tenant_integrity.test.ts:773:      // the in-process patch path; this assertion proves the rule layer
  tools\src\cross_tenant_integrity.test.ts:774:      // catches it independently.
  tools\src\cross_tenant_integrity.test.ts:775:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:776:        db
  tools\src\cross_tenant_integrity.test.ts:777:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:778:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:779:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:780:          .doc('p-tz-bad')
  tools\src\cross_tenant_integrity.test.ts:781:          .update({ state: 'closed', updatedAt: new Date() }),
  tools\src\cross_tenant_integrity.test.ts:782:      );
  tools\src\cross_tenant_integrity.test.ts:783:    });
  tools\src\cross_tenant_integrity.test.ts:784:
  tools\src\cross_tenant_integrity.test.ts:785:    test('operator close where mismatch is repaired in same write 
succeeds', async () => {
  tools\src\cross_tenant_integrity.test.ts:786:      await seedProjectInDelivering('shop_1', 'p-tz-fix', 25000, 24000);
> tools\src\cross_tenant_integrity.test.ts:787:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:788:      // Same write that closes also corrects amountReceivedByShop to
  tools\src\cross_tenant_integrity.test.ts:789:      // match totalAmount → invariant satisfied at write time.
  tools\src\cross_tenant_integrity.test.ts:790:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:791:        db
  tools\src\cross_tenant_integrity.test.ts:792:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:793:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:794:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:795:          .doc('p-tz-fix')
  tools\src\cross_tenant_integrity.test.ts:796:          .update({
  tools\src\cross_tenant_integrity.test.ts:797:            state: 'closed',
  tools\src\cross_tenant_integrity.test.ts:798:            amountReceivedByShop: 25000,
  tools\src\cross_tenant_integrity.test.ts:799:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:800:          }),
  tools\src\cross_tenant_integrity.test.ts:801:      );
  tools\src\cross_tenant_integrity.test.ts:802:    });
  tools\src\cross_tenant_integrity.test.ts:803:
  tools\src\cross_tenant_integrity.test.ts:804:    test('non-close state transitions still allow transient mismatch', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:805:      // Earlier states (draft → negotiating, etc.) are allowed to have
  tools\src\cross_tenant_integrity.test.ts:806:      // amountReceivedByShop != totalAmount. The invariant is only
  tools\src\cross_tenant_integrity.test.ts:807:      // enforced AT close.
> tools\src\cross_tenant_integrity.test.ts:809:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:810:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:811:        db
  tools\src\cross_tenant_integrity.test.ts:812:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:813:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:814:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:815:          .doc('p-tz-draft')
  tools\src\cross_tenant_integrity.test.ts:816:          .update({ totalAmount: 26000, updatedAt: new Date() }),
  tools\src\cross_tenant_integrity.test.ts:817:      );
  tools\src\cross_tenant_integrity.test.ts:818:    });
  tools\src\cross_tenant_integrity.test.ts:819:  });
  tools\src\cross_tenant_integrity.test.ts:820:
  tools\src\cross_tenant_integrity.test.ts:821:  describe('feedback collection (S4.17, SAD v1.0.4)', () => {
  tools\src\cross_tenant_integrity.test.ts:822:    test('shop_1 operator cannot read shop_0 feedback (cross-tenant)', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:823:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:824:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:825:        
db.collection('shops').doc('shop_0').collection('feedback').get(),
  tools\src\cross_tenant_integrity.test.ts:826:      );
  tools\src\cross_tenant_integrity.test.ts:827:    });
  tools\src\cross_tenant_integrity.test.ts:828:
  tools\src\cross_tenant_integrity.test.ts:829:    test('shop_1 operator can read own shop_1 feedback', async () => {
> tools\src\cross_tenant_integrity.test.ts:830:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:831:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:832:        
db.collection('shops').doc('shop_1').collection('feedback').get(),
  tools\src\cross_tenant_integrity.test.ts:833:      );
  tools\src\cross_tenant_integrity.test.ts:834:    });
  tools\src\cross_tenant_integrity.test.ts:835:
  tools\src\cross_tenant_integrity.test.ts:836:    test('customer can create own customer_nps feedback', async () => {
  tools\src\cross_tenant_integrity.test.ts:837:      const uid = 'cust-shop_1-uid';
  tools\src\cross_tenant_integrity.test.ts:838:      const db = ctxAsCustomer('shop_1', uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:839:
  tools\src\cross_tenant_integrity.test.ts:840:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:841:        db
  tools\src\cross_tenant_integrity.test.ts:842:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:843:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:844:          .collection('feedback')
  tools\src\cross_tenant_integrity.test.ts:845:          .add({
  tools\src\cross_tenant_integrity.test.ts:846:            feedbackId: 'fb-new-1',
  tools\src\cross_tenant_integrity.test.ts:847:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:848:            type: 'customer_nps',
  tools\src\cross_tenant_integrity.test.ts:849:            authorUid: uid,
  tools\src\cross_tenant_integrity.test.ts:850:            authorRole: 'customer',
> tools\src\cross_tenant_integrity.test.ts:900:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:901:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:902:        db
  tools\src\cross_tenant_integrity.test.ts:903:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:904:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:905:          .collection('feedback')
  tools\src\cross_tenant_integrity.test.ts:906:          .doc('fb-seed-nps')
  tools\src\cross_tenant_integrity.test.ts:907:          .update({ score: 1 }),
  tools\src\cross_tenant_integrity.test.ts:908:      );
  tools\src\cross_tenant_integrity.test.ts:909:    });
  tools\src\cross_tenant_integrity.test.ts:910:
  tools\src\cross_tenant_integrity.test.ts:911:    test('feedback is not deletable', async () => {
> tools\src\cross_tenant_integrity.test.ts:912:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:913:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:914:        db
  tools\src\cross_tenant_integrity.test.ts:915:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:916:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:917:          .collection('feedback')
  tools\src\cross_tenant_integrity.test.ts:918:          .doc('fb-seed-nps')
  tools\src\cross_tenant_integrity.test.ts:919:          .delete(),
  tools\src\cross_tenant_integrity.test.ts:920:      );
  tools\src\cross_tenant_integrity.test.ts:921:    });
  tools\src\cross_tenant_integrity.test.ts:922:  });
  tools\src\cross_tenant_integrity.test.ts:923:
  tools\src\cross_tenant_integrity.test.ts:924:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:925:  // WS5.1 — chatThreads cross-tenant isolation (PR gate for shop #2)
  tools\src\cross_tenant_integrity.test.ts:926:  // Verifies that the bare `isSignedIn()` read rule has been replaced 
with
  tools\src\cross_tenant_integrity.test.ts:927:  // a tenant-scoped predicate (customerUid match OR 
isShopOperator(shopId)).
  tools\src\cross_tenant_integrity.test.ts:928:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:929:
  tools\src\cross_tenant_integrity.test.ts:930:  describe('WS5.1 — chatThreads cross-tenant isolation', () => {
  tools\src\cross_tenant_integrity.test.ts:931:    test('shop_1 operator cannot read /shops/shop_0/chatThreads 
(cross-tenant leak)', async () => {
> tools\src\cross_tenant_integrity.test.ts:932:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:933:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:934:        
db.collection('shops').doc('shop_0').collection('chatThreads').get(),
  tools\src\cross_tenant_integrity.test.ts:935:      );
  tools\src\cross_tenant_integrity.test.ts:936:    });
  tools\src\cross_tenant_integrity.test.ts:937:
  tools\src\cross_tenant_integrity.test.ts:938:    test('shop_1 operator can read /shops/shop_1/chatThreads (own shop 
— no false positive)', async () => {
> tools\src\cross_tenant_integrity.test.ts:939:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:940:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:941:        
db.collection('shops').doc('shop_1').collection('chatThreads').get(),
  tools\src\cross_tenant_integrity.test.ts:942:      );
  tools\src\cross_tenant_integrity.test.ts:943:    });
  tools\src\cross_tenant_integrity.test.ts:944:
  tools\src\cross_tenant_integrity.test.ts:945:    test('shop_0 customer can read their own chatThread doc without 
shopId claim (anonymous path)', async () => {
  tools\src\cross_tenant_integrity.test.ts:946:      // Simulates an anonymous customer (pre-OTP) who has no shopId 
token
  tools\src\cross_tenant_integrity.test.ts:947:      // claim but whose UID matches the customerUid stored on the 
thread.
  tools\src\cross_tenant_integrity.test.ts:948:      const uid = 'cust-shop_0-uid';
  tools\src\cross_tenant_integrity.test.ts:949:      const db = testEnv
  tools\src\cross_tenant_integrity.test.ts:950:        .authenticatedContext(uid, {
  tools\src\cross_tenant_integrity.test.ts:951:          firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:952:          // Intentionally no shopId claim — anonymous users don't have 
it.
  tools\src\cross_tenant_integrity.test.ts:953:        })
  tools\src\cross_tenant_integrity.test.ts:954:        .firestore();
  tools\src\cross_tenant_integrity.test.ts:955:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:956:        db
  tools\src\cross_tenant_integrity.test.ts:957:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:958:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:959:          .collection('chatThreads')
> tools\src\cross_tenant_integrity.test.ts:974:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:975:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:976:        db
  tools\src\cross_tenant_integrity.test.ts:977:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:978:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:979:          .collection('decision_circles')
  tools\src\cross_tenant_integrity.test.ts:980:          .get(),
  tools\src\cross_tenant_integrity.test.ts:981:      );
  tools\src\cross_tenant_integrity.test.ts:982:    });
  tools\src\cross_tenant_integrity.test.ts:983:
  tools\src\cross_tenant_integrity.test.ts:984:    test('shop_1 operator can read /shops/shop_1/decision_circles (own 
shop — no false positive)', async () => {
> tools\src\cross_tenant_integrity.test.ts:985:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:986:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:987:        db
  tools\src\cross_tenant_integrity.test.ts:988:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:989:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:990:          .collection('decision_circles')
  tools\src\cross_tenant_integrity.test.ts:991:          .get(),
  tools\src\cross_tenant_integrity.test.ts:992:      );
  tools\src\cross_tenant_integrity.test.ts:993:    });
  tools\src\cross_tenant_integrity.test.ts:994:  });
  tools\src\cross_tenant_integrity.test.ts:995:
  tools\src\cross_tenant_integrity.test.ts:996:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:997:  // WS5.3 — /system/* reads restricted to isYugmaAdmin (PR gate for 
shop #2)
  tools\src\cross_tenant_integrity.test.ts:998:  // Any bhaiya from any shop could previously read all of /system/* 
because
  tools\src\cross_tenant_integrity.test.ts:999:  // the rule checked `callerRole() == 'bhaiya'` without requiring the
  tools\src\cross_tenant_integrity.test.ts:1000:  // yugmaAdmin custom claim. Now only Yugma Labs admins (claim 
yugmaAdmin==true)
  tools\src\cross_tenant_integrity.test.ts:1001:  // may client-read these docs. Cloud Functions use Admin SDK and are 
unaffected.
  tools\src\cross_tenant_integrity.test.ts:1002:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1003:
  tools\src\cross_tenant_integrity.test.ts:1004:  describe('WS5.3 — /system/* reads restricted to isYugmaAdmin', () => 
{
  tools\src\cross_tenant_integrity.test.ts:1005:    test('shop_1 operator cannot read /system/audit_results (bhaiya 
claim, not yugmaAdmin)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1006:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1007:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1008:        db.collection('system').doc('audit_results').get(),
  tools\src\cross_tenant_integrity.test.ts:1009:      );
  tools\src\cross_tenant_integrity.test.ts:1010:    });
  tools\src\cross_tenant_integrity.test.ts:1011:
  tools\src\cross_tenant_integrity.test.ts:1012:    test('anonymous customer cannot read /system/audit_results', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:1013:      const db = testEnv
  tools\src\cross_tenant_integrity.test.ts:1014:        .authenticatedContext('anon-cust-1', {
  tools\src\cross_tenant_integrity.test.ts:1015:          firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1016:          // No shopId, no yugmaAdmin — anonymous customers have 
neither.
  tools\src\cross_tenant_integrity.test.ts:1017:        })
  tools\src\cross_tenant_integrity.test.ts:1018:        .firestore();
  tools\src\cross_tenant_integrity.test.ts:1019:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1020:        db.collection('system').doc('audit_results').get(),
  tools\src\cross_tenant_integrity.test.ts:1021:      );
  tools\src\cross_tenant_integrity.test.ts:1022:    });
  tools\src\cross_tenant_integrity.test.ts:1023:  });
  tools\src\cross_tenant_integrity.test.ts:1024:
  tools\src\cross_tenant_integrity.test.ts:1025:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1026:  // WS5.4 — multiTenantAudit missing-shopId detection
> tools\src\cross_tenant_integrity.test.ts:1103:        const db = ctxAsShopOperator('shop_2').firestore();
  tools\src\cross_tenant_integrity.test.ts:1104:        await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1105:          
db.collection('shops').doc('shop_0').collection(collection).get(),
  tools\src\cross_tenant_integrity.test.ts:1106:        );
  tools\src\cross_tenant_integrity.test.ts:1107:      },
  tools\src\cross_tenant_integrity.test.ts:1108:    );
  tools\src\cross_tenant_integrity.test.ts:1109:
  tools\src\cross_tenant_integrity.test.ts:1110:    test.each(PRIVATE_SUB_COLLECTIONS)(
  tools\src\cross_tenant_integrity.test.ts:1111:      'shop_2 operator cannot read /shops/shop_1/%s',
  tools\src\cross_tenant_integrity.test.ts:1112:      async (collection) => {
> tools\src\cross_tenant_integrity.test.ts:1113:        const db = ctxAsShopOperator('shop_2').firestore();
  tools\src\cross_tenant_integrity.test.ts:1114:        await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1115:          
db.collection('shops').doc('shop_1').collection(collection).get(),
  tools\src\cross_tenant_integrity.test.ts:1116:        );
  tools\src\cross_tenant_integrity.test.ts:1117:      },
  tools\src\cross_tenant_integrity.test.ts:1118:    );
  tools\src\cross_tenant_integrity.test.ts:1119:
  tools\src\cross_tenant_integrity.test.ts:1120:    test('shop_2 operator can read own /shops/shop_2 doc (no false 
positive)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1121:      const db = ctxAsShopOperator('shop_2').firestore();
  tools\src\cross_tenant_integrity.test.ts:1122:      await assertSucceeds(db.collection('shops').doc('shop_2').get());
  tools\src\cross_tenant_integrity.test.ts:1123:    });
  tools\src\cross_tenant_integrity.test.ts:1124:  });
  tools\src\cross_tenant_integrity.test.ts:1125:
  tools\src\cross_tenant_integrity.test.ts:1126:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1127:  // Phase 1 — cross-tenant write hardening
  tools\src\cross_tenant_integrity.test.ts:1128:  // These tests are RED against the pre-Phase-1 rules. Each asserts a 
write
  tools\src\cross_tenant_integrity.test.ts:1129:  // that must be denied but was previously allowed due to missing 
guards.
  tools\src\cross_tenant_integrity.test.ts:1130:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1131:
  tools\src\cross_tenant_integrity.test.ts:1132:  describe('Phase 1 — projects: cross-tenant create + ownership 
immutability', () => {
  tools\src\cross_tenant_integrity.test.ts:1133:    test('shop_1 operator cannot create project under shop_0 (missing 
callerShopId check)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1134:      // shop_1 op has shopId:'shop_1' claim — they must not be able 
to write
  tools\src\cross_tenant_integrity.test.ts:1135:      // into another shop's projects namespace even by setting shopId 
in data.
> tools\src\cross_tenant_integrity.test.ts:1136:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1137:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1138:        
db.collection('shops').doc('shop_0').collection('projects').add({
  tools\src\cross_tenant_integrity.test.ts:1139:          shopId: 'shop_0',
> tools\src\cross_tenant_integrity.test.ts:1140:          customerUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:1141:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1142:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1143:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1144:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1145:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1146:        }),
  tools\src\cross_tenant_integrity.test.ts:1147:      );
  tools\src\cross_tenant_integrity.test.ts:1148:    });
  tools\src\cross_tenant_integrity.test.ts:1149:
  tools\src\cross_tenant_integrity.test.ts:1150:    test('operator cannot mutate shopId on own project (ownership 
immutability)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1151:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:1152:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1153:        db
  tools\src\cross_tenant_integrity.test.ts:1154:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1155:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:1156:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:1157:          .doc('proj-seed')
  tools\src\cross_tenant_integrity.test.ts:1158:          .update({ shopId: 'shop_1', updatedAt: new Date() }),
  tools\src\cross_tenant_integrity.test.ts:1159:      );
  tools\src\cross_tenant_integrity.test.ts:1160:    });
  tools\src\cross_tenant_integrity.test.ts:1161:
  tools\src\cross_tenant_integrity.test.ts:1162:    test('operator cannot mutate customerUid on own project (ownership 
immutability)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1163:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:1164:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1165:        db
  tools\src\cross_tenant_integrity.test.ts:1166:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1167:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:1168:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:1169:          .doc('proj-seed')
> tools\src\cross_tenant_integrity.test.ts:1170:          .update({ customerUid: 'op-shop_0-owner', updatedAt: new 
Date() }),
  tools\src\cross_tenant_integrity.test.ts:1171:      );
  tools\src\cross_tenant_integrity.test.ts:1172:    });
  tools\src\cross_tenant_integrity.test.ts:1173:
  tools\src\cross_tenant_integrity.test.ts:1174:    // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1175:    // Phase 5B — /projects create identity + money-state allowlist
  tools\src\cross_tenant_integrity.test.ts:1176:    //
  tools\src\cross_tenant_integrity.test.ts:1177:    // Adds three negative tests (customerId mismatch, 
amountReceivedByShop
  tools\src\cross_tenant_integrity.test.ts:1178:    // pre-pollution, settlement-field pre-set) and two green-path 
tests
  tools\src\cross_tenant_integrity.test.ts:1179:    // (amountReceivedByShop == 0 minimal body, full 
ProjectRepo.createDraft
  tools\src\cross_tenant_integrity.test.ts:1180:    // body — guards against the rule accidentally rejecting the live 
customer
  tools\src\cross_tenant_integrity.test.ts:1181:    // flow). See 
docs/superpowers/plans/2026-05-01-enterprise-hardening-...
  tools\src\cross_tenant_integrity.test.ts:1182:    // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1183:
  tools\src\cross_tenant_integrity.test.ts:1184:    test('Phase 5B — project create rejects customerId mismatch', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:1185:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1186:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1187:      });
  tools\src\cross_tenant_integrity.test.ts:1188:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1189:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1190:        db.doc('shops/shop_1/projects/p1').set({
> tools\src\cross_tenant_integrity.test.ts:1457:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1458:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1459:        
db.collection('shops').doc('shop_0').collection('chatThreads').add({
  tools\src\cross_tenant_integrity.test.ts:1460:          shopId: 'shop_0',
> tools\src\cross_tenant_integrity.test.ts:1461:          customerUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:1462:          participantUids: [],
  tools\src\cross_tenant_integrity.test.ts:1463:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1464:        }),
  tools\src\cross_tenant_integrity.test.ts:1465:      );
  tools\src\cross_tenant_integrity.test.ts:1466:    });
  tools\src\cross_tenant_integrity.test.ts:1467:
  tools\src\cross_tenant_integrity.test.ts:1468:    test('chatThread create requires customerUid to match caller uid', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:1469:      const db = ctxAsCustomer('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1470:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1471:        
db.collection('shops').doc('shop_1').collection('chatThreads').add({
  tools\src\cross_tenant_integrity.test.ts:1472:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1473:          customerUid: 'some-other-user',
  tools\src\cross_tenant_integrity.test.ts:1474:          participantUids: [],
  tools\src\cross_tenant_integrity.test.ts:1475:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1476:        }),
  tools\src\cross_tenant_integrity.test.ts:1477:      );
  tools\src\cross_tenant_integrity.test.ts:1478:    });
  tools\src\cross_tenant_integrity.test.ts:1479:
  tools\src\cross_tenant_integrity.test.ts:1480:    test('chatThread create is frozen when shop is deactivating', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:1481:      await setShopLifecycle('shop_1', 'deactivating');
> tools\src\cross_tenant_integrity.test.ts:1494:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:1495:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1496:        db
  tools\src\cross_tenant_integrity.test.ts:1497:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1498:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:1499:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:1500:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:1501:          .update({ shopId: 'shop_1' }),
  tools\src\cross_tenant_integrity.test.ts:1502:      );
  tools\src\cross_tenant_integrity.test.ts:1503:    });
  tools\src\cross_tenant_integrity.test.ts:1504:
  tools\src\cross_tenant_integrity.test.ts:1505:    test('chatThread update cannot mutate customerUid (field 
allowlist)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1506:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:1507:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1508:        db
  tools\src\cross_tenant_integrity.test.ts:1509:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1510:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:1511:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:1512:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:1513:          .update({ customerUid: 'attacker-uid' }),
  tools\src\cross_tenant_integrity.test.ts:1514:      );
  tools\src\cross_tenant_integrity.test.ts:1515:    });
  tools\src\cross_tenant_integrity.test.ts:1516:
  tools\src\cross_tenant_integrity.test.ts:1517:    test('chatThread update is frozen when shop is deactivating', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:1518:      await setShopLifecycle('shop_1', 'deactivating');
> tools\src\cross_tenant_integrity.test.ts:1519:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1520:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1521:        db
  tools\src\cross_tenant_integrity.test.ts:1522:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1523:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:1524:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:1525:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:1526:          .update({ unreadCountForOperator: 0 }),
  tools\src\cross_tenant_integrity.test.ts:1527:      );
  tools\src\cross_tenant_integrity.test.ts:1528:    });
  tools\src\cross_tenant_integrity.test.ts:1529:
  tools\src\cross_tenant_integrity.test.ts:1530:    test('chatThread update of allowed field succeeds (no false 
positive)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1531:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1532:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1533:        db
  tools\src\cross_tenant_integrity.test.ts:1534:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1535:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:1536:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:1537:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:1538:          .update({ unreadCountForOperator: 0, updatedAt: new Date() 
}),
  tools\src\cross_tenant_integrity.test.ts:1539:      );
  tools\src\cross_tenant_integrity.test.ts:1540:    });
  tools\src\cross_tenant_integrity.test.ts:1541:  });
  tools\src\cross_tenant_integrity.test.ts:1542:
  tools\src\cross_tenant_integrity.test.ts:1543:  describe('Phase 1 — messages: cross-tenant create + thread 
membership', () => {
  tools\src\cross_tenant_integrity.test.ts:1544:    test('shop_1 operator cannot create message in shop_0 thread 
(cross-tenant)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1545:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1546:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1547:        db
  tools\src\cross_tenant_integrity.test.ts:1548:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1549:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:1550:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:1551:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:1552:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:1553:          .add({
> tools\src\cross_tenant_integrity.test.ts:1554:            authorUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:1555:            text: 'Intruder message',
  tools\src\cross_tenant_integrity.test.ts:1556:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1557:          }),
  tools\src\cross_tenant_integrity.test.ts:1558:      );
  tools\src\cross_tenant_integrity.test.ts:1559:    });
  tools\src\cross_tenant_integrity.test.ts:1560:
  tools\src\cross_tenant_integrity.test.ts:1561:    test('non-member (wrong uid, same shop) cannot send message in a 
thread they do not own', async () => {
  tools\src\cross_tenant_integrity.test.ts:1562:      // stranger-uid has shopId:'shop_1' claim but is NOT thread-p1's 
customerUid
  tools\src\cross_tenant_integrity.test.ts:1563:      // and is not an operator (phone sign-in). Must be denied.
  tools\src\cross_tenant_integrity.test.ts:1564:      const db = testEnv
  tools\src\cross_tenant_integrity.test.ts:1565:        .authenticatedContext('stranger-uid', {
  tools\src\cross_tenant_integrity.test.ts:1566:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1567:          firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:1568:        })
  tools\src\cross_tenant_integrity.test.ts:1569:        .firestore();
  tools\src\cross_tenant_integrity.test.ts:1570:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1571:        db
  tools\src\cross_tenant_integrity.test.ts:1572:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1573:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:1574:          .collection('chatThreads')
> tools\src\cross_tenant_integrity.test.ts:1871:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:1872:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1873:        db
  tools\src\cross_tenant_integrity.test.ts:1874:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1875:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:1876:          .collection('decision_circles')
  tools\src\cross_tenant_integrity.test.ts:1877:          .doc('dc-p1')
  tools\src\cross_tenant_integrity.test.ts:1878:          .update({ creatorUid: 'attacker', shopId: 'shop_0' }),
  tools\src\cross_tenant_integrity.test.ts:1879:      );
  tools\src\cross_tenant_integrity.test.ts:1880:    });
  tools\src\cross_tenant_integrity.test.ts:1881:
  tools\src\cross_tenant_integrity.test.ts:1882:    test('DC update cannot mutate shopId (ownership immutability)', 
async () => {
> tools\src\cross_tenant_integrity.test.ts:1883:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:1884:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1885:        db
  tools\src\cross_tenant_integrity.test.ts:1886:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1887:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:1888:          .collection('decision_circles')
  tools\src\cross_tenant_integrity.test.ts:1889:          .doc('dc-p1')
  tools\src\cross_tenant_integrity.test.ts:1890:          .update({ shopId: 'shop_1', personas: [] }),
  tools\src\cross_tenant_integrity.test.ts:1891:      );
  tools\src\cross_tenant_integrity.test.ts:1892:    });
  tools\src\cross_tenant_integrity.test.ts:1893:
  tools\src\cross_tenant_integrity.test.ts:1894:    test('DC update of personas succeeds (no false positive)', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:1895:      const uid = 'cust-shop_1-uid';
  tools\src\cross_tenant_integrity.test.ts:1896:      const db = ctxAsCustomer('shop_1', uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:1897:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1898:        db
  tools\src\cross_tenant_integrity.test.ts:1899:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1900:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:1901:          .collection('decision_circles')
  tools\src\cross_tenant_integrity.test.ts:1902:          .doc('dc-p1')
  tools\src\cross_tenant_integrity.test.ts:1903:          .update({ personas: [{ role: 'mummy-ji', uid }], updatedAt: 
new Date() }),
> tools\src\cross_tenant_integrity.test.ts:2055:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:2056:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2057:        db
  tools\src\cross_tenant_integrity.test.ts:2058:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2059:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:2060:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:2061:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:2062:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:2063:          .doc(MESSAGE_ID)
> tools\src\cross_tenant_integrity.test.ts:2064:          .update({ readByUids: ['op-shop_1-owner'] }),
  tools\src\cross_tenant_integrity.test.ts:2065:      );
  tools\src\cross_tenant_integrity.test.ts:2066:    });
  tools\src\cross_tenant_integrity.test.ts:2067:
  tools\src\cross_tenant_integrity.test.ts:2068:    test('same-shop stranger (not thread owner, not operator) cannot 
update readByUids', async () => {
  tools\src\cross_tenant_integrity.test.ts:2069:      // stranger-uid has shopId:'shop_1' claim but is not thread-p1's 
customerUid
  tools\src\cross_tenant_integrity.test.ts:2070:      // and is not a shop operator (phone sign-in).
  tools\src\cross_tenant_integrity.test.ts:2071:      const db = testEnv
  tools\src\cross_tenant_integrity.test.ts:2072:        .authenticatedContext('stranger-uid', {
  tools\src\cross_tenant_integrity.test.ts:2073:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:2074:          firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:2075:        })
  tools\src\cross_tenant_integrity.test.ts:2076:        .firestore();
  tools\src\cross_tenant_integrity.test.ts:2077:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2078:        db
  tools\src\cross_tenant_integrity.test.ts:2079:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2080:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2081:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:2082:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:2083:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:2084:          .doc(MESSAGE_ID)
> tools\src\cross_tenant_integrity.test.ts:2105:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:2106:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2107:        db
  tools\src\cross_tenant_integrity.test.ts:2108:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2109:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2110:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:2111:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:2112:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:2113:          .doc(MESSAGE_ID)
> tools\src\cross_tenant_integrity.test.ts:2114:          .update({ readByUids: ['op-shop_1-owner'] }),
  tools\src\cross_tenant_integrity.test.ts:2115:      );
  tools\src\cross_tenant_integrity.test.ts:2116:    });
  tools\src\cross_tenant_integrity.test.ts:2117:  });
  tools\src\cross_tenant_integrity.test.ts:2118:
  tools\src\cross_tenant_integrity.test.ts:2119:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2120:  // Phase 1 correction B — customers: field allowlist
  tools\src\cross_tenant_integrity.test.ts:2121:  // The original customer update rule protected shopId/customerId but 
allowed
  tools\src\cross_tenant_integrity.test.ts:2122:  // arbitrary field mutation — including isPhoneVerified and 
previousProjectIds
  tools\src\cross_tenant_integrity.test.ts:2123:  // which must only be managed by Cloud Functions (Admin SDK).
  tools\src\cross_tenant_integrity.test.ts:2124:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2125:
  tools\src\cross_tenant_integrity.test.ts:2126:  describe('Phase 1 correction B — customers: field allowlist 
enforcement', () => {
  tools\src\cross_tenant_integrity.test.ts:2127:    test('customer cannot self-set isPhoneVerified (CF-only field)', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:2128:      const uid = 'cust-shop_0-uid';
  tools\src\cross_tenant_integrity.test.ts:2129:      const db = ctxAsCustomer('shop_0', uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2130:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2131:        db
  tools\src\cross_tenant_integrity.test.ts:2132:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2133:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:2134:          .collection('customers')
> tools\src\cross_tenant_integrity.test.ts:2167:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:2168:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2169:        db
  tools\src\cross_tenant_integrity.test.ts:2170:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2171:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2172:          .collection('customers')
  tools\src\cross_tenant_integrity.test.ts:2173:          .doc('cust-shop_1-uid')
  tools\src\cross_tenant_integrity.test.ts:2174:          .update({ displayName: 'Sunita ji', updatedAt: new Date() }),
  tools\src\cross_tenant_integrity.test.ts:2175:      );
  tools\src\cross_tenant_integrity.test.ts:2176:    });
  tools\src\cross_tenant_integrity.test.ts:2177:  });
  tools\src\cross_tenant_integrity.test.ts:2178:
  tools\src\cross_tenant_integrity.test.ts:2179:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2180:  // Phase 2 — customer same-state lineItems gate: draft-only
  tools\src\cross_tenant_integrity.test.ts:2181:  // lineItems and totalAmount must only be customer-writable in draft 
state.
  tools\src\cross_tenant_integrity.test.ts:2182:  // Committed/paid/delivering projects must not accept customer 
line-item edits
  tools\src\cross_tenant_integrity.test.ts:2183:  // even when the customer matches and state does not change.
  tools\src\cross_tenant_integrity.test.ts:2184:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2185:
  tools\src\cross_tenant_integrity.test.ts:2186:  describe('Phase 2 — customer lineItems/totalAmount: draft-only 
gate', () => {
  tools\src\cross_tenant_integrity.test.ts:2187:    async function seedCustomerProject(
> tools\src\cross_tenant_integrity.test.ts:2297:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:2298:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2299:        db
  tools\src\cross_tenant_integrity.test.ts:2300:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2301:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:2302:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2303:          .doc('proj-seed')
  tools\src\cross_tenant_integrity.test.ts:2304:          .update({ projectId: 'injected-id', state: 'draft' }),
  tools\src\cross_tenant_integrity.test.ts:2305:      );
  tools\src\cross_tenant_integrity.test.ts:2306:    });
  tools\src\cross_tenant_integrity.test.ts:2307:
  tools\src\cross_tenant_integrity.test.ts:2308:    test('operator cannot mutate customerId (identity field)', async 
() => {
> tools\src\cross_tenant_integrity.test.ts:2309:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:2310:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2311:        db
  tools\src\cross_tenant_integrity.test.ts:2312:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2313:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:2314:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2315:          .doc('proj-seed')
  tools\src\cross_tenant_integrity.test.ts:2316:          .update({ customerId: 'attacker-uid', state: 'draft' }),
  tools\src\cross_tenant_integrity.test.ts:2317:      );
  tools\src\cross_tenant_integrity.test.ts:2318:    });
  tools\src\cross_tenant_integrity.test.ts:2319:
  tools\src\cross_tenant_integrity.test.ts:2320:    test('operator CAN write lastMessagePreview (transitional — Phase 
3 CF target)', async () => {
  tools\src\cross_tenant_integrity.test.ts:2321:      // shopkeeper_chat_screen.dart writes this client-side after 
voice-note send.
  tools\src\cross_tenant_integrity.test.ts:2322:      // Included in allowlist until Phase 3 CF migration. This 
assertSucceeds
  tools\src\cross_tenant_integrity.test.ts:2323:      // documents the current intentional policy.
> tools\src\cross_tenant_integrity.test.ts:2324:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:2325:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2326:        db
  tools\src\cross_tenant_integrity.test.ts:2327:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2328:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:2329:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2330:          .doc('proj-seed')
  tools\src\cross_tenant_integrity.test.ts:2331:          .update({ lastMessagePreview: '🎤 आवाज़ नोट', updatedAt: new 
Date() }),
  tools\src\cross_tenant_integrity.test.ts:2332:      );
  tools\src\cross_tenant_integrity.test.ts:2333:    });
  tools\src\cross_tenant_integrity.test.ts:2334:
  tools\src\cross_tenant_integrity.test.ts:2335:    test('operator CAN write lastMessageAt (transitional — Phase 3 CF 
target)', async () => {
> tools\src\cross_tenant_integrity.test.ts:2336:      const db = ctxAsShopOperator('shop_0').firestore();
  tools\src\cross_tenant_integrity.test.ts:2337:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2338:        db
  tools\src\cross_tenant_integrity.test.ts:2339:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2340:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:2341:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2342:          .doc('proj-seed')
  tools\src\cross_tenant_integrity.test.ts:2343:          .update({ lastMessageAt: new Date(), updatedAt: new Date() 
}),
  tools\src\cross_tenant_integrity.test.ts:2344:      );
  tools\src\cross_tenant_integrity.test.ts:2345:    });
  tools\src\cross_tenant_integrity.test.ts:2346:
  tools\src\cross_tenant_integrity.test.ts:2347:    test('operator can update state + paidAt + updatedAt (no false 
positive)', async () => {
  tools\src\cross_tenant_integrity.test.ts:2348:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:2349:        await ctx
  tools\src\cross_tenant_integrity.test.ts:2350:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:2351:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2352:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2353:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2354:          .doc('p2-committed')
  tools\src\cross_tenant_integrity.test.ts:2355:          .set({
  tools\src\cross_tenant_integrity.test.ts:2356:            shopId: 'shop_1',
> tools\src\cross_tenant_integrity.test.ts:2367:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:2368:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2369:        db
  tools\src\cross_tenant_integrity.test.ts:2370:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2371:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2372:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2373:          .doc('p2-committed')
  tools\src\cross_tenant_integrity.test.ts:2374:          .update({ state: 'paid', paidAt: new Date(), updatedAt: new 
Date() }),
  tools\src\cross_tenant_integrity.test.ts:2375:      );
  tools\src\cross_tenant_integrity.test.ts:2376:    });
  tools\src\cross_tenant_integrity.test.ts:2377:
  tools\src\cross_tenant_integrity.test.ts:2378:    test('operator can revert committed project to draft 
(ProjectOperatorRevertPatch)', async () => {
  tools\src\cross_tenant_integrity.test.ts:2379:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:2380:        await ctx
  tools\src\cross_tenant_integrity.test.ts:2381:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:2382:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2383:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2384:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2385:          .doc('p2-revert')
  tools\src\cross_tenant_integrity.test.ts:2386:          .set({
  tools\src\cross_tenant_integrity.test.ts:2387:            shopId: 'shop_1',
> tools\src\cross_tenant_integrity.test.ts:2399:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:2400:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2401:        db
  tools\src\cross_tenant_integrity.test.ts:2402:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2403:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2404:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2405:          .doc('p2-revert')
  tools\src\cross_tenant_integrity.test.ts:2406:          .update({
  tools\src\cross_tenant_integrity.test.ts:2407:            state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:2408:            committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:2409:            paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:2410:            deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:2411:            closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:2412:            amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:2413:            // Phase 6 r2 (Codex r2 #1): null payment metadata too.
  tools\src\cross_tenant_integrity.test.ts:2414:            paymentMethod: null,
  tools\src\cross_tenant_integrity.test.ts:2415:            customerVpa: null,
> tools\src\cross_tenant_integrity.test.ts:2416:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:2417:            revertReason: 'Customer changed mind',
  tools\src\cross_tenant_integrity.test.ts:2418:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2419:          }),
  tools\src\cross_tenant_integrity.test.ts:2420:      );
  tools\src\cross_tenant_integrity.test.ts:2421:    });
  tools\src\cross_tenant_integrity.test.ts:2422:  });
  tools\src\cross_tenant_integrity.test.ts:2423:
  tools\src\cross_tenant_integrity.test.ts:2424:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2425:  // Phase 3 — payment correctness: customer cannot write 
state=paid/delivering/
  tools\src\cross_tenant_integrity.test.ts:2426:  // closed, cannot mutate amountReceivedByShop or paidAt; operator 
paid/closed
  tools\src\cross_tenant_integrity.test.ts:2427:  // require Triple Zero in same write; D.2 four-branch transition 
isolation;
  tools\src\cross_tenant_integrity.test.ts:2428:  // explicit source-state check on price-acceptance; COD same-state 
branch.
  tools\src\cross_tenant_integrity.test.ts:2429:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2430:
  tools\src\cross_tenant_integrity.test.ts:2431:  describe('Phase 3 — payment-state hardening', () => {
  tools\src\cross_tenant_integrity.test.ts:2432:    async function seedCustomerProject(
  tools\src\cross_tenant_integrity.test.ts:2433:      shopId: string,
  tools\src\cross_tenant_integrity.test.ts:2434:      projectId: string,
  tools\src\cross_tenant_integrity.test.ts:2435:      state: string,
  tools\src\cross_tenant_integrity.test.ts:2436:      overrides: Record<string, unknown> = {},
> tools\src\cross_tenant_integrity.test.ts:2991:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:2992:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2993:        db
  tools\src\cross_tenant_integrity.test.ts:2994:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2995:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:2996:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2997:          .doc('p3-op-paid-bad')
  tools\src\cross_tenant_integrity.test.ts:2998:          .update({
  tools\src\cross_tenant_integrity.test.ts:2999:            state: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3000:            amountReceivedByShop: 14000, // != totalAmount 15000
  tools\src\cross_tenant_integrity.test.ts:3001:            paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3002:            paymentMethod: 'cash',
  tools\src\cross_tenant_integrity.test.ts:3003:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3004:          }),
  tools\src\cross_tenant_integrity.test.ts:3005:      );
  tools\src\cross_tenant_integrity.test.ts:3006:    });
  tools\src\cross_tenant_integrity.test.ts:3007:
  tools\src\cross_tenant_integrity.test.ts:3008:    test('operator mark-paid SUCCEEDS with matched Triple Zero', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:3009:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:3010:      await seedCustomerProject(shopId, 'p3-op-paid-ok', 'committed');
> tools\src\cross_tenant_integrity.test.ts:3011:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:3012:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3013:        db
  tools\src\cross_tenant_integrity.test.ts:3014:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:3015:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:3016:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:3017:          .doc('p3-op-paid-ok')
  tools\src\cross_tenant_integrity.test.ts:3018:          .update({
  tools\src\cross_tenant_integrity.test.ts:3019:            state: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3020:            amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:3021:            paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3022:            paymentMethod: 'cash',
  tools\src\cross_tenant_integrity.test.ts:3023:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3024:          }),
  tools\src\cross_tenant_integrity.test.ts:3025:      );
  tools\src\cross_tenant_integrity.test.ts:3026:    });
  tools\src\cross_tenant_integrity.test.ts:3027:
  tools\src\cross_tenant_integrity.test.ts:3028:    test('operator mark-paid from awaiting_verification succeeds', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:3029:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:3030:      await seedCustomerProject(shopId, 'p3-av-confirm', 
'awaiting_verification');
> tools\src\cross_tenant_integrity.test.ts:3031:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:3032:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3033:        db
  tools\src\cross_tenant_integrity.test.ts:3034:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:3035:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:3036:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:3037:          .doc('p3-av-confirm')
  tools\src\cross_tenant_integrity.test.ts:3038:          .update({
  tools\src\cross_tenant_integrity.test.ts:3039:            state: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3040:            amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:3041:            paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3042:            paymentMethod: 'upi',
  tools\src\cross_tenant_integrity.test.ts:3043:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3044:          }),
  tools\src\cross_tenant_integrity.test.ts:3045:      );
  tools\src\cross_tenant_integrity.test.ts:3046:    });
  tools\src\cross_tenant_integrity.test.ts:3047:  });
  tools\src\cross_tenant_integrity.test.ts:3048:
  tools\src\cross_tenant_integrity.test.ts:3049:  // 
===========================================================================
  tools\src\cross_tenant_integrity.test.ts:3050:  // Phase 6 — operator revert path (rule + best-effort audit 
subcollection)
  tools\src\cross_tenant_integrity.test.ts:3051:  //
> tools\src\cross_tenant_integrity.test.ts:3084:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3085:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3086:        db.doc('shops/shop_1/projects/r1').update({
  tools\src\cross_tenant_integrity.test.ts:3087:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3088:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3089:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3090:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3091:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3092:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3093:          // revertedByUid intentionally absent
  tools\src\cross_tenant_integrity.test.ts:3094:          revertReason: 'wrong customer',
  tools\src\cross_tenant_integrity.test.ts:3095:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3096:        }),
  tools\src\cross_tenant_integrity.test.ts:3097:      );
  tools\src\cross_tenant_integrity.test.ts:3098:    });
  tools\src\cross_tenant_integrity.test.ts:3099:
  tools\src\cross_tenant_integrity.test.ts:3100:    test('Phase 6 — operator revert that does not null paidAt is 
denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3101:      await seedProject('shop_1', 'r2', 'paid');
> tools\src\cross_tenant_integrity.test.ts:3102:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3103:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3104:        db.doc('shops/shop_1/projects/r2').update({
  tools\src\cross_tenant_integrity.test.ts:3105:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3106:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3107:          // paidAt left non-null — must be denied
  tools\src\cross_tenant_integrity.test.ts:3108:          paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3109:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3110:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3111:          closedAt: null,
> tools\src\cross_tenant_integrity.test.ts:3112:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3113:          revertReason: 'wrong customer',
  tools\src\cross_tenant_integrity.test.ts:3114:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3115:        }),
  tools\src\cross_tenant_integrity.test.ts:3116:      );
  tools\src\cross_tenant_integrity.test.ts:3117:    });
  tools\src\cross_tenant_integrity.test.ts:3118:
  tools\src\cross_tenant_integrity.test.ts:3119:    test('Phase 6 — operator can revert from paid (any reachable 
post-draft state, no false positive)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3120:      // Pre-Phase-6, paid → draft was blocked by 
isValidProjectStateTransition
  tools\src\cross_tenant_integrity.test.ts:3121:      // (only paid → delivering/closed allowed). Phase 6 lifts that 
for the
  tools\src\cross_tenant_integrity.test.ts:3122:      // revert path.
  tools\src\cross_tenant_integrity.test.ts:3123:      await seedProject('shop_1', 'r2-paid', 'paid');
> tools\src\cross_tenant_integrity.test.ts:3124:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3125:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3126:        db.doc('shops/shop_1/projects/r2-paid').update({
  tools\src\cross_tenant_integrity.test.ts:3127:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3128:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3129:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3130:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3131:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3132:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3133:          // Phase 6 r2 (Codex r2 #1): null payment metadata too.
  tools\src\cross_tenant_integrity.test.ts:3134:          paymentMethod: null,
  tools\src\cross_tenant_integrity.test.ts:3135:          customerVpa: null,
> tools\src\cross_tenant_integrity.test.ts:3136:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3137:          revertReason: 'Customer disputed payment',
  tools\src\cross_tenant_integrity.test.ts:3138:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3139:        }),
  tools\src\cross_tenant_integrity.test.ts:3140:      );
  tools\src\cross_tenant_integrity.test.ts:3141:    });
  tools\src\cross_tenant_integrity.test.ts:3142:
  tools\src\cross_tenant_integrity.test.ts:3143:    test('Phase 6 — operator revert audit row create succeeds when 
caller is operator', async () => {
> tools\src\cross_tenant_integrity.test.ts:3144:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3145:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3146:        db
  tools\src\cross_tenant_integrity.test.ts:3147:          .doc('shops/shop_1/system/project_reverts/history/audit-1')
  tools\src\cross_tenant_integrity.test.ts:3148:          .set({
  tools\src\cross_tenant_integrity.test.ts:3149:            auditId: 'audit-1',
  tools\src\cross_tenant_integrity.test.ts:3150:            projectId: 'r4',
  tools\src\cross_tenant_integrity.test.ts:3151:            shopId: 'shop_1',
> tools\src\cross_tenant_integrity.test.ts:3152:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3153:            reason: 'Customer disputed payment',
  tools\src\cross_tenant_integrity.test.ts:3154:            previousState: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3155:            previousAmountReceivedByShop: 100,
  tools\src\cross_tenant_integrity.test.ts:3156:            revertedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3157:          }),
  tools\src\cross_tenant_integrity.test.ts:3158:      );
  tools\src\cross_tenant_integrity.test.ts:3159:    });
  tools\src\cross_tenant_integrity.test.ts:3160:
  tools\src\cross_tenant_integrity.test.ts:3161:    test('Phase 6 — operator revert audit row update is denied 
(append-only)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3162:      // Seed an audit row (with rules disabled), then attempt to 
mutate it.
  tools\src\cross_tenant_integrity.test.ts:3163:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3164:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3165:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3166:          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  tools\src\cross_tenant_integrity.test.ts:3167:          .set({
  tools\src\cross_tenant_integrity.test.ts:3168:            auditId: 'audit-2',
  tools\src\cross_tenant_integrity.test.ts:3169:            projectId: 'r5',
  tools\src\cross_tenant_integrity.test.ts:3170:            shopId: 'shop_1',
> tools\src\cross_tenant_integrity.test.ts:3171:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3172:            reason: 'original reason',
  tools\src\cross_tenant_integrity.test.ts:3173:            previousState: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3174:            previousAmountReceivedByShop: 100,
  tools\src\cross_tenant_integrity.test.ts:3175:            revertedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3176:          });
  tools\src\cross_tenant_integrity.test.ts:3177:      });
> tools\src\cross_tenant_integrity.test.ts:3178:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3179:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3180:        db
  tools\src\cross_tenant_integrity.test.ts:3181:          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  tools\src\cross_tenant_integrity.test.ts:3182:          .update({ reason: 'tampered reason' }),
  tools\src\cross_tenant_integrity.test.ts:3183:      );
  tools\src\cross_tenant_integrity.test.ts:3184:    });
  tools\src\cross_tenant_integrity.test.ts:3185:
  tools\src\cross_tenant_integrity.test.ts:3186:    test('Phase 6 r3 (Codex r3 #2) — operator revert with null 
revertReason is denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3187:      // The original 'revertReason' in body check accepted null 
values.
  tools\src\cross_tenant_integrity.test.ts:3188:      // r3 tightened to `is string && size() > 0`.
  tools\src\cross_tenant_integrity.test.ts:3189:      await seedProject('shop_1', 'r-null-reason', 'paid');
> tools\src\cross_tenant_integrity.test.ts:3190:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3191:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3192:        db.doc('shops/shop_1/projects/r-null-reason').update({
  tools\src\cross_tenant_integrity.test.ts:3193:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3194:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3195:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3196:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3197:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3198:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3199:          paymentMethod: null,
  tools\src\cross_tenant_integrity.test.ts:3200:          customerVpa: null,
> tools\src\cross_tenant_integrity.test.ts:3201:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3202:          revertReason: null, // null value — must be denied
  tools\src\cross_tenant_integrity.test.ts:3203:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3204:        }),
  tools\src\cross_tenant_integrity.test.ts:3205:      );
  tools\src\cross_tenant_integrity.test.ts:3206:    });
  tools\src\cross_tenant_integrity.test.ts:3207:
  tools\src\cross_tenant_integrity.test.ts:3208:    test('Phase 6 r3 (Codex r3 #2) — operator revert with empty-string 
revertReason is denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3209:      await seedProject('shop_1', 'r-empty-reason', 'paid');
> tools\src\cross_tenant_integrity.test.ts:3210:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3211:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3212:        db.doc('shops/shop_1/projects/r-empty-reason').update({
  tools\src\cross_tenant_integrity.test.ts:3213:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3214:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3215:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3216:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3217:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3218:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3219:          paymentMethod: null,
  tools\src\cross_tenant_integrity.test.ts:3220:          customerVpa: null,
> tools\src\cross_tenant_integrity.test.ts:3221:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3222:          revertReason: '', // empty string — must be denied
  tools\src\cross_tenant_integrity.test.ts:3223:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3224:        }),
  tools\src\cross_tenant_integrity.test.ts:3225:      );
  tools\src\cross_tenant_integrity.test.ts:3226:    });
  tools\src\cross_tenant_integrity.test.ts:3227:
  tools\src\cross_tenant_integrity.test.ts:3228:    test('Phase 6 r2 (Codex r2 #1) — operator revert leaving 
paymentMethod set is denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3229:      // The revert sub-branch now requires paymentMethod / 
customerVpa to
  tools\src\cross_tenant_integrity.test.ts:3230:      // be nulled too. Without it, a draft inherits stale payment 
metadata
  tools\src\cross_tenant_integrity.test.ts:3231:      // and the next mark-paid flow misuses the `?? "cash"` fallback.
  tools\src\cross_tenant_integrity.test.ts:3232:      await seedProject('shop_1', 'r-paymeta', 'paid');
  tools\src\cross_tenant_integrity.test.ts:3233:      // Add stale payment metadata to the seed.
  tools\src\cross_tenant_integrity.test.ts:3234:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3235:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3236:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3237:          .doc('shops/shop_1/projects/r-paymeta')
  tools\src\cross_tenant_integrity.test.ts:3238:          .update({ paymentMethod: 'upi', customerVpa: 'alice@upi' });
  tools\src\cross_tenant_integrity.test.ts:3239:      });
> tools\src\cross_tenant_integrity.test.ts:3240:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3241:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3242:        db.doc('shops/shop_1/projects/r-paymeta').update({
  tools\src\cross_tenant_integrity.test.ts:3243:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3244:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3245:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3246:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3247:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3248:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3249:          // paymentMethod intentionally NOT nulled — must reject.
> tools\src\cross_tenant_integrity.test.ts:3250:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3251:          revertReason: 'should fail',
  tools\src\cross_tenant_integrity.test.ts:3252:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3253:        }),
  tools\src\cross_tenant_integrity.test.ts:3254:      );
  tools\src\cross_tenant_integrity.test.ts:3255:    });
  tools\src\cross_tenant_integrity.test.ts:3256:
  tools\src\cross_tenant_integrity.test.ts:3257:    test('Phase 6 r1 (Codex r1 #1) — operator cannot revert a 
cancelled project (terminal state)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3258:      // cancelled is excluded from the explicit revertable 
source-state set
  tools\src\cross_tenant_integrity.test.ts:3259:      // because it is a terminal state with no outgoing transition. 
Without
  tools\src\cross_tenant_integrity.test.ts:3260:      // the explicit enumeration, the previous predicate (state != 
"draft")
  tools\src\cross_tenant_integrity.test.ts:3261:      // would have allowed cancelled → draft, silently resurrecting 
the
  tools\src\cross_tenant_integrity.test.ts:3262:      // project.
  tools\src\cross_tenant_integrity.test.ts:3263:      await seedProject('shop_1', 'r-cancelled', 'cancelled');
> tools\src\cross_tenant_integrity.test.ts:3264:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3265:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3266:        db.doc('shops/shop_1/projects/r-cancelled').update({
  tools\src\cross_tenant_integrity.test.ts:3267:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3268:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3269:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3270:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3271:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3272:          closedAt: null,
> tools\src\cross_tenant_integrity.test.ts:3273:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3274:          revertReason: 'should not work',
  tools\src\cross_tenant_integrity.test.ts:3275:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3276:        }),
  tools\src\cross_tenant_integrity.test.ts:3277:      );
  tools\src\cross_tenant_integrity.test.ts:3278:    });
  tools\src\cross_tenant_integrity.test.ts:3279:
  tools\src\cross_tenant_integrity.test.ts:3280:    test('Phase 6 r1 (Codex r1 #2) — audit row create with missing 
required field denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3281:      // hasOnly restricts the SET of keys but does not require their
  tools\src\cross_tenant_integrity.test.ts:3282:      // presence. After r1 the create rule combines hasAll + hasOnly, 
so
  tools\src\cross_tenant_integrity.test.ts:3283:      // omitting any required field rejects the write.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path apps packages -Recurse -Include *.dart | Select-String -Pattern \"ProjectState\\.draft|state:\\s*ProjectState\\.draft|state\\s*:\\s*ProjectState\\.draft|applyOperatorPatch\\(\" -Context 0,5" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2366ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -Include *.dart | Select-String -Pattern "applyOperatorPatch"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 4398ms:

apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await 
projectRepo.applyOperatorPatch(
apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:463:    await repo.applyOperatorPatch(
apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:292:                      await 
repo.applyOperatorPatch(
packages\lib_core\lib\src\models\project_patch.dart:307:/// applyOperatorPatch(state: closed) callsite.
packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:12://   2. applyOperatorPatch(projectId, 
ProjectOperatorPatch)   — shopkeeper_app
packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> applyOperatorPatch(
packages\lib_core\lib\src\repositories\project_repo.dart:165:          'applyOperatorPatch(projectId=$projectId) with 
empty patch — skipping');
packages\lib_core\lib\src\repositories\project_repo.dart:247:  /// the generic applyOperatorPatch(state: closed) 
callsite.
packages\lib_core\lib\src\repositories\project_repo.dart:298:  /// revertReason} via applyOperatorPatch" path with a 
transactional method
packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:170:  Future<void> applyOperatorPatch(
packages\lib_core\test\fails_to_compile\customer_app_constructs_udhaar_operator_patch.dart:50:  // OperatorPatch via 
UdhaarLedgerRepo.applyOperatorPatch.
packages\lib_core\test\repositories\project_repo_test.dart:624:  // applyOperatorPatch runtime guards — Phase 3 
(defense-in-depth)
packages\lib_core\test\repositories\project_repo_test.dart:627:  group('applyOperatorPatch runtime guards', () {
packages\lib_core\test\repositories\project_repo_test.dart:648:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:663:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:679:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:694:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:709:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:724:        () => repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:739:      await repo.applyOperatorPatch(
packages\lib_core\test\repositories\project_repo_test.dart:750:      await repo.applyOperatorPatch(



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart | Select-Object -Skip 700 -First 60; Get-Content apps/shopkeeper_app/lib/features/udhaar/udhaar_detail_screen.dart | Select-Object -Skip 440 -First 40; Get-Content apps/shopkeeper_app/lib/features/udhaar/udhaar_list_screen.dart | Select-Object -Skip 270 -First 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:
    Project project,
    AppStrings strings,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¶à¥à¤°à¥‚',
          style: TextStyle(
            fontFamily: YugmaFonts.devaBody,
            fontSize: YugmaTypeScale.bodyLarge,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¶à¥à¤°à¥‚ à¤•à¤°à¥‡à¤‚ â€” à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥ˆ?',
          style: TextStyle(fontFamily: YugmaFonts.devaBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings.draftQtyHighCancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();

              try {
                // Phase 4 G3: repo from provider so widget tests can override
                // firestore.
                final projectRepo = ref.read(projectRepoProvider);
                await projectRepo.applyOperatorPatch(
                  project.projectId,
                  const ProjectOperatorPatch(state: ProjectState.delivering),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('à¤¡à¤¿à¤²à¥€à¤µà¤°à¥€ à¤¶à¥à¤°à¥‚ à¤¹à¥‹ à¤—à¤ˆ'),
                    ),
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
            child: Text(strings.draftQtyHighConfirm),
          ),
        ],
      ),
    );
  }
            onPressed: currentCadence < 30
                ? () => _updateCadence(ref, currentCadence + 1)
                : null,
            icon: Icon(
              Icons.add_circle_outline,
              color: currentCadence < 30
                  ? YugmaColors.primary
                  : YugmaColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateCadence(WidgetRef ref, int newCadence) async {
    final repo = UdhaarLedgerRepo(
      firestore: FirebaseFirestore.instance,
      shopIdProvider: ShopIdProvider(
        ref.read(shopIdProviderProvider).shopId,
      ),
    );
    await repo.applyOperatorPatch(
      ledgerId,
      UdhaarLedgerOperatorPatch(reminderCadenceDays: newCadence),
    );
  }
}
                children: [
                  Expanded(
                    child: Text(
                      strings.udhaarReminderOptInPrompt,
                      style: TextStyle(
                        fontFamily: YugmaFonts.devaBody,
                        fontSize: YugmaTypeScale.caption,
                        color: YugmaColors.textSecondary,
                      ),
                    ),
                  ),
                  Switch(
                    value: ledger.reminderOptInByBhaiya,
                    activeColor: YugmaColors.primary,
                    onChanged: (value) async {
                      final repo = UdhaarLedgerRepo(
                        firestore: FirebaseFirestore.instance,
                        shopIdProvider: ShopIdProvider(
                          ref.read(shopIdProviderProvider).shopId,
                        ),
                      );
                      await repo.applyOperatorPatch(
                        ledger.ledgerId,
                        UdhaarLedgerOperatorPatch(
                          reminderOptInByBhaiya: value,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/test/repositories/project_repo_test.dart | Select-Object -Skip 730 -First 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 411ms:
          'use-typed-method',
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/test/repositories/project_repo_test.dart -TotalCount 60; Get-Content packages/lib_core/test/cross_tenant_integrity_test.dart -TotalCount 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 376ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9 -- .remember/remember.md' in C:\Alok\Business Projects\Almira-Project
 succeeded in 363ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=0; Get-Content firestore.rules | ForEach-Object { $i++; if ($i -ge 995 -and $i -le 1005) { '"'{0}:{1}' -f "'$i,$_ } }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
995:      // ---------------------------------------------------------------------
996:
997:      match /system/project_reverts {
998:        allow read, write: if false;
999:
1000:        match /history/{auditId} {
1001:          allow read: if isYugmaAdmin() || isShopOperator(shopId);
1002:          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
1003:          // not require presence; combine with hasAll to require the full
1004:          // 8-field shape, and verify auditId matches the path. Append-only
1005:          // means malformed rows cannot be repaired, so reject incomplete

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9 --check' in C:\Alok\Business Projects\Almira-Project
 succeeded in 404ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/test/cross_tenant_integrity_test.dart | Select-Object -Skip 240 -First 100' in C:\Alok\Business Projects\Almira-Project
 succeeded in 437ms:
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
    // ProjectRepo partition enforcement â€” fake_cloud_firestore shape test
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

      test(
          'applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)',
          () async {
        // Cross-tenant shape invariant: the audit row written by
        // applyOperatorRevertPatch must live under the SAME shopId path
        // that the project does. Proves the new method respects the
        // tenant scoping that the rest of ProjectRepo enforces.
        const shopId = 'sunil-trading-company';
        await fakeFirestore
            .collection('shops')
            .doc(shopId)
            .collection('projects')
            .doc('p-revert-shape')
            .set(<String, Object?>{
          'projectId': 'p-revert-shape',
          'shopId': shopId,
          'customerUid': 'alice',
          'customerId': 'alice',
          'state': 'committed',
          'totalAmount': 500,
          'amountReceivedByShop': 0,
          'committedAt': DateTime.now(),
        });

        await repo.applyOperatorRevertPatch(
          'p-revert-shape',
          const ProjectOperatorRevertPatch(
            revertedByUid: 'op-shape',
            reason: 'shape test',
          ),
        );

        // Audit row must exist in this tenant's namespace.
        final ownAudits = await fakeFirestore
            .collection('shops')
            .doc(shopId)
            .collection('system')
            .doc('project_reverts')
            .collection('history')
            .get();
        expect(ownAudits.docs.length, equals(1));
        expect(ownAudits.docs.first.data()['shopId'], equals(shopId));
        expect(
            ownAudits.docs.first.data()['projectId'], equals('p-revert-shape'));

        // No audit row leaks into a foreign tenant's namespace.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Path tools -Recurse -File | Select-String -Pattern \"applyOperatorRevertPatch|exactly three|applyOperatorPatch\\(|ProjectRepo\"" in C:\Alok\Business Projects\Almira-Project
 succeeded in 16899ms:

tools\dist\cross_tenant_integrity.test.js:954:        // (amountReceivedByShop == 0 minimal body, full 
ProjectRepo.createDraft
tools\dist\cross_tenant_integrity.test.js:977:            // (it is part of the existing ProjectRepo.createDraft body) 
but
tools\dist\cross_tenant_integrity.test.js:1003:            // ProjectRepo.createDraft body (which writes 0).
tools\dist\cross_tenant_integrity.test.js:1177:        test('Phase 5B — project create succeeds with full 
ProjectRepo.createDraft body (no false positive)', async () => {
tools\dist\cross_tenant_integrity.test.js:1178:            // Mirrors the EXACT body that ProjectRepo.createDraft 
writes
tools\node_modules\@google-cloud\firestore\build\protos\google\protobuf\descriptor.proto:1123:    // Always has 
exactly three or four elements: start line, start column,
tools\node_modules\google-gax\build\protos\google\protobuf\descriptor.proto:1129:    // Always has exactly three or 
four elements: start line, start column,
tools\src\cross_tenant_integrity.test.ts:1179:    // (amountReceivedByShop == 0 minimal body, full 
ProjectRepo.createDraft
tools\src\cross_tenant_integrity.test.ts:1206:      // (it is part of the existing ProjectRepo.createDraft body) but
tools\src\cross_tenant_integrity.test.ts:1235:      // ProjectRepo.createDraft body (which writes 0).
tools\src\cross_tenant_integrity.test.ts:1427:    test('Phase 5B — project create succeeds with full 
ProjectRepo.createDraft body (no false positive)', async () => {
tools\src\cross_tenant_integrity.test.ts:1428:      // Mirrors the EXACT body that ProjectRepo.createDraft writes



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path . -Recurse -File | Where-Object { $_.FullName -notmatch '"'\\\\node_modules\\\\|\\\\.git\\\\|\\\\.dart_tool\\\\' } | Select-String -Pattern \"ProjectRepo\" | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2734ms:

firestore.rules:442:        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
firestore.rules:623:                        // updatedAt: written by ProjectRepo.applyOperatorPatch() on every
firestore.rules:704:                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
firestore.rules:983:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
.serena\cache\dart\document_symbols.pkl:44:        ),��        actions: [��          TextButton(��5            
onPressed: () => Navigator.of(ctx).pop(),��4            child: Text(strings.draftQtyHighCancel),��          ),��     
     ElevatedButton(��!            onPressed: () async {��&              Navigator.of(ctx).pop();�h?�'              
final repo = ProjectRepo(��6                firestore: FirebaseFirestore.instance,��/                shopIdProvider: 
ShopIdProvider(��:                  ref.read(shopIdProviderProvider).shopId,��                ),��              
);�h?�              try {��E                // CR F1+F3: use server timestamps, include closedAt.��<                
final patchMap = const ProjectOperatorPatch(��-                  state: ProjectState.closed,��#                
).toFirestoreMap();��G                patchMap['deliveredAt'] = FieldValue.serverTimestamp();��D                
patchMap['closedAt'] = FieldValue.serverTimestamp();��E                patchMap['updatedAt'] = 
FieldValue.serverTimestamp();�h?�0                await FirebaseFirestore.instance��(                    
.collection('shops')��A                    .doc(ref.read(shopIdProviderProvider).shopId)��+                    
.collection('projects')��+                    .doc(project.projectId)��<                    .set(patchMap, 
SetOptions(merge: true));��&                if (context.mounted) {��=                  
ScaffoldMessenger.of(context).showSnackBar(��                    SnackBar(��?                      content: 
Text(strings.deliveryConfirmed),��                    ),��                  );��                }��              } 
catch (e) {��&                if (context.mounted) {��=                  
ScaffoldMessenger.of(context).showSnackBar(��:                    SnackBar(content: Text(e.toString())),��            
      );��                }��              }��            },��,            style: ElevatedButton.styleFrom(��3      
        backgroundColor: YugmaColors.primary,��9              foregroundColor: YugmaColors.textOnPrimary,��           
 ),��5            child: Text(strings.draftQtyHighConfirm),��          ),��
.serena\cache\dart\document_symbols.pkl:1237:      return;��    }�h?�K    state = AsyncData(current.copyWith(stage: 
CommitFlowStage.committing));�h?�@    final authProvider = ref.read(authProviderInstanceProvider);��;    final shopId 
= ref.read(shopIdProviderProvider).shopId;��&    final customerRepo = CustomerRepo(��,      firestore: 
FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�0    final coordinator = 
PhoneUpgradeCoordinator(��!      authProvider: authProvider,��!      customerRepo: customerRepo,��    );�h?�	    try 
{��?      final result = await coordinator.upgradeAnonymousToPhone(��0        verificationId: 
current.verificationId!,��        otpCode: otpCode,��&        phoneE164: current.phoneE164!,��      );�h?�,      // 
Log analytics for the upgrade path.��'      Observability.analytics.logEvent(��0        name: 
AnalyticsEvents.authPhoneVerified,��B        parameters: PhoneUpgradeAnalyticsParams.forResult(result),��      
);�h?�,      // Now execute the commit transaction.��      await _executeCommit(��)        customerPhone: 
current.phoneE164,��5        customerDisplayName: result.user.displayName,��      );��"    } on AuthException catch 
(e) {��,      _log.warning('OTP verify failed: $e');��(      state = AsyncData(CommitFlowState(��%        stage: 
CommitFlowStage.error,��'        errorMessage: _mapAuthError(e),��/        verificationId: current.verificationId,��%  
      phoneE164: current.phoneE164,��	      ));��    }��  }�h?�?  /// Execute the Firestore commit transaction via 
ProjectRepo.��  Future<void> _executeCommit({��    String? customerPhone,��     String? customerDisplayName,��  }) 
async {��&    final current = state.valueOrNull;��&    state = AsyncData(CommitFlowState(��(      stage: 
CommitFlowStage.committing,��.      verificationId: current?.verificationId,��5      phoneE164: current?.phoneE164 ?? 
customerPhone,��    ));�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = 
ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    
);�h?�	    try {��1      await projectRepo.applyCustomerCommitPatch(��        _projectId,��#        
ProjectCustomerCommitPatch(��'          customerPhone: customerPhone,��3          customerDisplayName: 
customerDisplayName,��
.serena\cache\dart\document_symbols.pkl:1238:        ),��      );�h?�@      // Read the committed project for the 
confirmation screen.��M      // If this read fails, the commit still succeeded — show confirmation��$      // with 
whatever data we have.��      Project? committed;��      try {��:        committed = await 
projectRepo.getById(_projectId);��       } on Exception catch (e) {��G        _log.warning('post-commit read failed 
(commit succeeded): $e');��      }�h?�2      _log.info('project committed: $_projectId');�h?�(      state = 
AsyncData(CommitFlowState(��)        stage: CommitFlowStage.committed,��!        phoneE164: customerPhone,��$        
committedProject: committed,��	      ));��)    } on ProjectRepoException catch (e) {��4      _log.warning('commit 
transaction failed: $e');��(      state = AsyncData(CommitFlowState(��%        stage: CommitFlowStage.error,��         
errorMessage: e.message,��!        phoneE164: customerPhone,��	      ));��    } on Exception catch (e) {��:      
_log.warning('commit failed (network/unknown): $e');��(      state = AsyncData(CommitFlowState(��%        stage: 
CommitFlowStage.error,��         errorMessage: 'unknown',��!        phoneE164: customerPhone,��	      ));��    }��  
}�h?�.  /// Reset to idle so the customer can retry.��  void retry() {��J    state = const 
AsyncData(CommitFlowState(stage: CommitFlowStage.idle));��  }�h?�9  /// Start a 60-second cooldown preventing OTP 
re-sends.��  void _startCooldown() {��    _otpCooldownSeconds = 60;��    _cooldownTimer?.cancel();��I    
_cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {��      _otpCooldownSeconds--;��%      if 
(_otpCooldownSeconds <= 0) {��        timer.cancel();��         _otpCooldownSeconds = 0;��      }��@      // Trigger 
state rebuild so the UI reflects the countdown.��(      final current = state.valueOrNull;��      if (current != 
null) {��#        state = AsyncData(current);��      }��    });��  }�h?�8  /// Map AuthException codes to 
user-facing error keys.��.  /// The caller renders these via AppStrings.��0  static String _mapAuthError(AuthException 
e) {��    return switch (e.code) {��4      AuthErrorCode.invalidCode => 'otpInvalidCode',��4      
AuthErrorCode.codeExpired => 'otpCodeExpired',��?      AuthErrorCode.invalidPhoneNumber => 'invalidPhoneNumber',��)    
  AuthErrorCode.network => 'network',��7      AuthErrorCode.quotaExhausted => 'quotaExhausted',��      _ => 
'unknown',��    };��  }�hNh?ehtKhuKhvKhwKubhxj{m  hy]�u}�(jm  �j�m  K
.serena\cache\dart\document_symbols.pkl:1274:        );��      }��      return item;��    }).toList();�h?�    // 
Optimistic update.��A    state = AsyncData(current.copyWith(lineItems: updatedItems));�h?�J    await 
_updateDraftLineItems(current.project!.projectId, updatedItems);��  }�h?�P  /// Re-insert a previously removed line 
item (undo action from swipe dismiss).��  ///��H  /// C3.2 AC #2: supports the undo snackbar. If the project was 
deleted��=  /// (last-item removal), this re-creates the draft project.��8  Future<void> undoRemoveLineItem(LineItem 
item) async {��&    final current = state.valueOrNull;��     if (current == null) return;�h?�6    final updatedItems = 
[...current.lineItems, item];�h?�    // Optimistic update.��A    state = AsyncData(current.copyWith(lineItems: 
updatedItems));�h?�"    if (current.project == null) {��D      // The project was deleted (AC #5 triggered) — 
re-create it.��.      await _createDraftProject(updatedItems);��    } else {��L      await 
_updateDraftLineItems(current.project!.projectId, updatedItems);��    }��  }�h?�=  /// Cancel the draft project 
entirely (draft -> cancelled).��$  Future<void> cancelDraft() async {��&    final current = state.valueOrNull;��;    
if (current == null || current.project == null) return;�h?�;    final shopId = 
ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: 
FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�/    await 
projectRepo.applyCustomerCancelPatch(��!      current.project!.projectId,��)      const 
ProjectCustomerCancelPatch(),��    );�h?�    // Reset draft state.��F    state = const AsyncData(DraftState(project: 
null, lineItems: []));��  }�h?�P  // ---------------------------------------------------------------------------��  
// Private helpers��P  // ---------------------------------------------------------------------------�h?�@  
Future<void> _createDraftProject(List<LineItem> items) async {��@    final authProvider = 
ref.read(authProviderInstanceProvider);��*    final user = authProvider.currentUser;��    if (user == null) 
return;�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��1    final firestore = 
FirebaseFirestore.instance;�h?�$    final projectId = _generateId();��    final now = DateTime.now();�h?�H    // C3.2 
AC #3: denormalize lineItemsCount + totalAmount at creation.��(    final totalAmount = items.fold<int>(��      0,��-  
    (sum, item) => sum + item.lineTotalInr,��    );��*    final projectData = <String, dynamic>{��      'projectId': 
projectId,��      'shopId': shopId,��      'customerId': user.uid,��      'customerUid': user.uid,��      'state': 
'draft',��!      'totalAmount': totalAmount,��       'amountReceivedByShop': 0,��%      'lineItemsCount': 
items.length,��9      'lineItems': items.map((e) => e.toJson()).toList(),��"      'unreadCountForCustomer': 0,��$      
'unreadCountForShopkeeper': 0,��0      'createdAt': FieldValue.serverTimestamp(),��0      'updatedAt': 
FieldValue.serverTimestamp(),��    };�h?�    await firestore��        .collection('shops')��        
.doc(shopId)��        .collection('projects')��        .doc(projectId)��        .set(projectData);�h?�K    // P2.1 
AC #1: auto-create DecisionCircle when feature flag is enabled.��E    // decisionCircleEnabled is a Remote Config flag 
(default: true).��/    // Check via FirebaseRemoteConfig.instance.��3    final dcEnabled = 
FirebaseRemoteConfig.instance��5        .getBool(FeatureFlags.decisionCircleEnabled);��    if (dcEnabled) {��      
await firestore��          .collection('shops')��          .doc(shopId)��)          
.collection('decision_circles')��          .doc(projectId)��!          .set(<String, dynamic>{��        'projectId': 
projectId,��        'shopId': shopId,��'        'primaryCustomerUid': user.uid,��        'participants': [��        
  {��"            'sessionId': user.uid,��(            'personaLabel': 'मैं',��7            'lastSeenAt': 
FieldValue.serverTimestamp(),��          },��
.serena\cache\dart\document_symbols.pkl:1292:�name��idle��range�}�(�end�}�(�	character�K�line�Ku�start�}�(jz  
Kjz  Kuu�selectionRange�}�(jz  }�(jz  Kjz  Kujz  }�(jz  Kjz  Kuuh"}�(h$�qfile:///C:/Alok/Business%20Proje
cts/Almira-Project/apps/customer_app/lib/features/project/payment_controller.dart�h&jz  h'�gC:\Alok\Business Projects\
Almira-Project\apps\customer_app\lib\features\project\payment_controller.dart�h)�>apps\customer_app\lib\features\projec
t\payment_controller.dart�uh*h,)��}�(h/]�(�P// 
=============================================================================��P// PaymentController — Riverpod 
controller managing the C3.5 UPI payment flow.��//��V// State machine: idle → launching → awaitingReturn → recording 
→ paid | error��//��// Per C3.5:��9//   AC #1: UPI primary CTA + "other ways" secondary link��*//   AC #2: UPI deep 
link via url_launcher��N//   AC #5: committed → paid Firestore transaction (Triple Zero re-verified)��N//   AC #8: 
Triple Zero UPI invariant (am= == totalAmount, pa= == shop.upiVpa)��P// 
=============================================================================�h?�import 'dart:async';�h?�6import 
'package:cloud_firestore/cloud_firestore.dart';��8import 'package:flutter_riverpod/flutter_riverpod.dart';��(import 
'package:lib_core/lib_core.dart';��&import 'package:logging/logging.dart';��0import 
'package:url_launcher/url_launcher.dart';�h?�(import 'package:customer_app/main.dart';�h?�/// Stages of the payment 
flow.��enum PaymentFlowStage {��#  /// Ready — UPI button visible.��  idle,�h?�  /// UPI intent launching.��  
launching,�h?�<  /// UPI app opened — waiting for the customer to return.��  awaitingReturn,�h?�%  /// Recording 
payment in Firestore.��  recording,�h?�0  /// Payment succeeded — Project is now paid.��  paid,�h?�  /// Something 
failed.��  error,�hNh?�)/// Immutable state for the payment flow.��class PaymentFlowState {��  const 
PaymentFlowState({��    required this.stage,��    this.project,��    this.errorMessage,��  });�h?�  final 
PaymentFlowStage stage;��  final Project? project;��  final String? errorMessage;�h?�  PaymentFlowState 
copyWith({��    PaymentFlowStage? stage,��    Project? project,��    String? errorMessage,��  }) {��    return 
PaymentFlowState(��!      stage: stage ?? this.stage,��'      project: project ?? this.project,��6      errorMessage: 
errorMessage ?? this.errorMessage,��    );��  }�hNh?�F/// Provider for the payment controller, scoped to a specific 
project.��?final paymentControllerProvider = AsyncNotifierProvider.family<��1    PaymentController, PaymentFlowState, 
String>(��  PaymentController.new,��);�h?�Oclass PaymentController extends FamilyAsyncNotifier<PaymentFlowState, 
String> {��9  static final Logger _log = Logger('PaymentController');�h?�  @override��4  Future<PaymentFlowState> 
build(String arg) async {��"    // Load the committed project.��;    final shopId = 
ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: 
FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );��3    final project = await 
projectRepo.getById(arg);�h?�    return PaymentFlowState(��#      stage: PaymentFlowStage.idle,��      project: 
project,��    );��  }�h?�  String get _projectId => arg;�h?�I  /// Launch UPI intent. Constructs the deep link per 
C3.5 AC #2 + AC #8.��!  Future<void> launchUpiPayment({��    required String shopVpa,��    required String 
shopName,��    required int totalAmount,��  }) async {��'    state = AsyncData(PaymentFlowState(��(      stage: 
PaymentFlowStage.launching,��*      project: state.valueOrNull?.project,��    ));�h?�K    // Build the UPI URI — 
Triple Zero invariant enforced by the builder.��*    final upiUri = UpiIntentBuilder.build(��      shopVpa: 
shopVpa,��      shopName: shopName,��      totalAmount: totalAmount,��      projectId: _projectId,��    );�h?�/    
_log.info('launching UPI intent: $upiUri');�h?�	    try {��3      final canLaunch = await canLaunchUrl(upiUri);��     
 if (!canLaunch) {��3        // C3.5 edge case #1: no UPI app installed.��+        state = 
AsyncData(PaymentFlowState(��(          stage: PaymentFlowStage.error,��.          project: 
state.valueOrNull?.project,��#          errorMessage: 'noUpiApp',��        ));��        return;��      }�h?�D      
await launchUrl(upiUri, mode: LaunchMode.externalApplication);�h?�:      // After launching, we transition to 
awaitingReturn.��C      // When the customer returns to the app, they tap "I paid" to��E      // trigger the Firestore 
transition. (Full UPI callback parsing��G      // is a depth-story enhancement — WS uses manual confirmation.)��)      
state = AsyncData(PaymentFlowState(��/        stage: PaymentFlowStage.awaitingReturn,��,        project: 
state.valueOrNull?.project,��	      ));��    } on Exception catch (e) {��,      _log.warning('UPI launch failed: 
$e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: 
state.valueOrNull?.project,��%        errorMessage: 'launchFailed',��	      ));��    }��  }�h?�G  /// Customer 
selects COD. Transition committed → delivering (C3.6).��"  Future<void> selectCod() async {��'    state = 
AsyncData(PaymentFlowState(��(      stage: PaymentFlowStage.recording,��*      project: state.valueOrNull?.project,�� 
   ));�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      
firestore: FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�	    try {��.      
await projectRepo.applyCustomerCodPatch(��        _projectId,��(        const ProjectCustomerCodPatch(),��      
);��<      final updated = await projectRepo.getById(_projectId);��-      _log.info('COD selected: $_projectId');��)   
   state = AsyncData(PaymentFlowState(��%        stage: PaymentFlowStage.paid,��        project: updated,��	      
));��)    } on ProjectRepoException catch (e) {��/      _log.warning('COD selection failed: $e');��)      state = 
AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��  
       errorMessage: e.message,��	      ));��    } on Exception catch (e) {��7      _log.warning('COD failed 
(network/unknown): $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,       
 project: state.valueOrNull?.project,��         errorMessage: 'unknown',��	      ));��    }��  }�h?�a  /// Customer 
self-reports bank transfer. Transition committed → awaiting_verification (C3.7).��+  Future<void> selectBankTransfer() 
async {��'    state = AsyncData(PaymentFlowState(��(      stage: PaymentFlowStage.recording,��*      project: 
state.valueOrNull?.project,��    ));�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��$    final 
projectRepo = ProjectRepo(��,      firestore: FirebaseFirestore.instance,��-      shopIdProvider: 
ShopIdProvider(shopId),��    );�h?�	    try {��7      await projectRepo.applyCustomerBankTransferPatch(��        
_projectId,��1        const ProjectCustomerBankTransferPatch(),��      );��<      final updated = await 
projectRepo.getById(_projectId);��7      _log.info('bank transfer reported: $_projectId');��)      state = 
AsyncData(PaymentFlowState(��%        stage: PaymentFlowStage.paid,��        project: updated,��	      ));��)    } on 
ProjectRepoException catch (e) {��/      _log.warning('bank transfer failed: $e');��)      state = 
AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��  
       errorMessage: e.message,��	      ));��    } on Exception catch (e) {��A      _log.warning('bank transfer 
failed (network/unknown): $e');��)      state = AsyncData(PaymentFlowState(��&        stage: 
PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��         errorMessage: 'unknown',��	      
));��    }��  }�h?�H  /// Customer confirms UPI payment was successful. Record in Firestore.��<  Future<void> 
confirmPayment({String? customerVpa}) async {��'    state = AsyncData(PaymentFlowState(��(      stage: 
PaymentFlowStage.recording,��*      project: state.valueOrNull?.project,��    ));�h?�;    final shopId = 
ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = ProjectRepo(��,      firestore: 
FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),��    );�h?�	    try {��2      await 
projectRepo.applyCustomerPaymentPatch(��        _projectId,��>        ProjectCustomerPaymentPatch(customerVpa: 
customerVpa),��      );�h?�0      // Read the paid project for confirmation.��9      final paid = await 
projectRepo.getById(_projectId);�h?�1      _log.info('payment recorded: $_projectId');�h?�)      state = 
AsyncData(PaymentFlowState(��%        stage: PaymentFlowStage.paid,��        project: paid,��	      ));��)    } on 
ProjectRepoException catch (e) {��3      _log.warning('payment recording failed: $e');��)      state = 
AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,        project: state.valueOrNull?.project,��  
       errorMessage: e.message,��	      ));��    } on Exception catch (e) {��;      _log.warning('payment failed 
(network/unknown): $e');��)      state = AsyncData(PaymentFlowState(��&        stage: PaymentFlowStage.error,��,       
 project: state.valueOrNull?.project,��         errorMessage: 'unknown',��	      ));��    }��  }�h?�  /// Reset to 
idle for retry.��  void retry() {��'    state = AsyncData(PaymentFlowState(��#      stage: 
PaymentFlowStage.idle,��       �*      project: state.valueOrNull?.project,��    ));��  
}�hNh?ehtKhuKhvKhwKubhxj�y  hy]�u}�(j�y  �j�y  K
.serena\cache\dart\document_symbols.pkl:4924:deprecated���detail��1({String? occasion, int? 
unreadCountForCustomer})��kind�K	�name��ProjectCustomerPatch��range�}�(�end�}�(�	character�K�line�K4u�start�}�(
j� Kj� K+uu�selectionRange�}�(j� }�(j� K$j� K+uj� }�(j� Kj� K+uuh"}�(h$�ffile:///C:/Alok/Business%20
Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Projects\Almira
-Project\packages\lib_core\lib\src\models\project_patch.dart�h)�3packages\lib_core\lib\src\models\project_patch.dart�uh
*h,)��}�(h/]�(�P// =============================================================================��Q// Project patches 
— the three partition-scoped patch types for Project writes.��//��H// This file is the compile-time enforcement of 
PRD Standing Rule 11 and��-// SAD v1.0.4 §9 field-partition discipline.��//��Q// **Critical design note — why three 
SEPARATE classes, not one sealed union:**��//��Q// If these were variants of a single sealed `ProjectPatch` class, a 
customer_app��V// import of `ProjectPatch` would let the compiler accept `ProjectPatch.operator(...)`��S// calls — 
which is exactly the bug we're trying to prevent. By making them three��P// independent classes, the Dart import graph 
becomes the enforcement mechanism:��//��X//   - `customer_app` imports ONLY `ProjectCustomerPatch` + 
`ProjectCustomerCancelPatch`��Z//   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + 
`ProjectOperatorRevertPatch`��7//   - Cloud Functions import ONLY `ProjectSystemPatch`��//��K// Cross-imports are 
caught by `tools/audit_project_patch_imports.sh` in CI��<// (PRD I6.12 AC #3) and by the negative compilation test 
at��G// `test/fails_to_compile/customer_app_constructs_operator_patch.dart`.��//��N// The `ChatThread` and 
`UdhaarLedger` patches in `chat_thread_patch.dart` and��;// `udhaar_ledger_patch.dart` follow the identical 
pattern.��P// =============================================================================�h?�<import 
'package:freezed_annotation/freezed_annotation.dart';�h?�import 'line_item.dart';��import 'project.dart';�h?�"part 
'project_patch.freezed.dart';�h?�P// 
-----------------------------------------------------------------------------��// Customer-owned patches��P// 
-----------------------------------------------------------------------------�h?�G/// Fields the customer_app is 
allowed to mutate on a Project document.��///��Q/// Partition per SAD §9 v1.0.4: customer-owned = `occasion` (at 
creation only),��O/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay��O/// because 
`occasion` is write-once and `unreadCountForCustomer` is monotonic.��@freezed��8class ProjectCustomerPatch with 
_$ProjectCustomerPatch {��&  const factory ProjectCustomerPatch({��N    /// Write-once at Project creation. Attempting 
to change after the Project��G    /// is no longer in `draft` state is rejected by the security rule.��    String? 
occasion,�h?�M    /// Reset to 0 by customer on project open. Monotonic — cannot increase��J    /// from customer side 
(the incrementing happens via new-message Cloud��M    /// Function writing to the operator's unread field, not the 
customer's).��     int? unreadCountForCustomer,��  }) = _ProjectCustomerPatch;�h?�!  const 
ProjectCustomerPatch._();�h?�J  /// Converts to a Firestore-ready map with only the non-null fields set.��)  
Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��5    if (occasion != null) 
out['occasion'] = occasion;��)    if (unreadCountForCustomer != null) {��=      out['unreadCountForCustomer'] = 
unreadCountForCustomer;��    }��    return out;��  }�hNh?�J/// The one cross-partition customer mutation: 
cancelling a draft Project.��I/// Gated by a security rule that checks `resource.data.state == 'draft'`��J/// (PRD 
I6.12 edge case #1). If the Project has advanced past draft, this��(/// patch is rejected at the rule 
layer.��@freezed��Dclass ProjectCustomerCancelPatch with _$ProjectCustomerCancelPatch {��,  const factory 
ProjectCustomerCancelPatch({��8    @Default(ProjectState.cancelled) ProjectState state,��#  }) = 
_ProjectCustomerCancelPatch;�h?�'  const ProjectCustomerCancelPatch._();�h?�=  Map<String, Object?> toFirestoreMap() 
=> <String, Object?>{��        'state': 'cancelled',��      };�hNh?�M/// The second cross-partition customer 
mutation: committing a draft Project.��///��P/// This is the PRD C3.4 "promote-to-operator-patch" — the customer_app 
writes��N/// operator-partition fields (`state`, `committedAt`, `amountReceivedByShop`,��J/// `customerPhone`, 
`customerDisplayName`) for this ONE gated transition.��///��=/// Security rule gate: `state in ['draft', 
'negotiating'] &&��3/// request.auth.uid == resource.data.customerUid`.��///��K/// The repo method computes 
`totalAmount` from line items and enforces the��P/// Triple Zero invariant (`amountReceivedByShop == totalAmount`) at 
write time.��@freezed��Dclass ProjectCustomerCommitPatch with _$ProjectCustomerCommitPatch {��,  const factory 
ProjectCustomerCommitPatch({��J    /// E.164 phone number from the OTP upgrade (null if OTP was skipped).��    
String? customerPhone,�h?�H    /// Display name captured during the OTP flow (null if unavailable).��     String? 
customerDisplayName,��#  }) = _ProjectCustomerCommitPatch;�h?�'  const ProjectCustomerCommitPatch._();�h?�P  /// Build 
the Firestore map. The caller (ProjectRepo.applyCustomerCommitPatch)��M  /// supplies `totalAmount` computed from line 
items — this patch does not��N  /// carry it because the repo transaction reads the authoritative line items��6  /// 
from the server snapshot, not from client state.��'  Map<String, Object?> toFirestoreMap({��    required int 
totalAmount,��  }) {��    return <String, Object?>{��      'state': 'committed',��B      // Triple Zero invariant — 
no commission, no platform fee.��!      'totalAmount': totalAmount,��*      'amountReceivedByShop': totalAmount,��@    
  if (customerPhone != null) 'customerPhone': customerPhone,��&      if (customerDisplayName != null)��3        
'customerDisplayName': customerDisplayName,��    };��  }�hNh?�G/// The third cross-partition customer mutation: 
recording UPI payment.��///��E/// PRD C3.5 "committed → paid" transition. The customer_app writes��I/// 
operator-partition fields (`state`, `paidAt`, `customerVpa`) for this��B/// gated transition. Security rule gate: 
`state == 'committed' &&��3/// request.auth.uid == resource.data.customerUid`.��///��C/// Triple Zero invariant 
re-verified: the repo transaction asserts��F/// `amountReceivedByShop == totalAmount` (set at commit time by 
C3.4)��J/// before allowing the transition. If they diverge, the transition fails.��@freezed��Fclass 
ProjectCustomerPaymentPatch with _$ProjectCustomerPaymentPatch {��-  const factory ProjectCustomerPaymentPatch({��H    
/// UPI VPA the customer used (captured from the UPI intent return).��    String? customerVpa,��$  }) = 
_ProjectCustomerPaymentPatch;�h?�(  const ProjectCustomerPaymentPatch._();�h?�)  Map<String, Object?> toFirestoreMap() 
{��    return <String, Object?>{��      'state': 'paid',��:      if (customerVpa != null) 'customerVpa': 
customerVpa,��    };��  }�hNh?�H/// The fourth cross-partition customer mutation: selecting COD payment.��///��R/// 
PRD C3.6 — committed → delivering transition. Skips `paid` state entirely;��B/// the shopkeeper marks `paid` after 
collecting cash on delivery.��0/// Security rule gate: `state == 'committed' &&��3/// request.auth.uid == 
resource.data.customerUid`.��@freezed��>class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch {��E  const 
factory ProjectCustomerCodPatch() = _ProjectCustomerCodPatch;�h?�$  const ProjectCustomerCodPatch._();�h?�)  
Map<String, Object?> toFirestoreMap() {��    return <String, Object?>{��      'state': 'delivering',��      
'paymentMethod': 'cod',��    };��  }�hNh?�N/// The fifth cross-partition customer mutation: self-reporting bank 
transfer.��///��O/// PRD C3.7 — committed → awaiting_verification transition. The shopkeeper��9/// must manually 
verify the transfer and move to `paid`.��0/// Security rule gate: `state == 'committed' &&��3/// request.auth.uid == 
resource.data.customerUid`.��@freezed��Pclass ProjectCustomerBankTransferPatch with 
_$ProjectCustomerBankTransferPatch {��4  const factory ProjectCustomerBankTransferPatch() =��(      
_ProjectCustomerBankTransferPatch;�h?�-  const ProjectCustomerBankTransferPatch._();�h?�)  Map<String, Object?> 
toFirestoreMap() {��    return <String, Object?>{��'      'state': 'awaiting_verification',��'      'paymentMethod': 
'bank_transfer',��    };��  }�hNh?�P// 
-----------------------------------------------------------------------------��// Operator-owned patches��P// 
-----------------------------------------------------------------------------�h?�I/// Fields the shopkeeper_app is 
allowed to mutate on a Project document.��///��J/// Partition per SAD §9 v1.0.4. Includes the Triple Zero invariant 
field��D/// `amountReceivedByShop` which customer code paths MUST NOT write.��@freezed��8class ProjectOperatorPatch 
with _$ProjectOperatorPatch {��&  const factory ProjectOperatorPatch({��    ProjectState? state,��    int? 
totalAmount,�h?�L    /// Triple Zero invariant — at `paid` state, must equal `totalAmount`.��H    /// CI cross-tenant 
integrity test verifies this invariant every PR.��    int? amountReceivedByShop,�h?�    List<LineItem>? 
lineItems,��    DateTime? committedAt,��    DateTime? paidAt,��    DateTime? deliveredAt,��    DateTime? 
closedAt,��     String? customerDisplayName,��    String? customerPhone,��    String? customerVpa,��    String? 
decisionCircleId,��    String? paymentMethod,��    String? udhaarLedgerId,��"    int? unreadCountForShopkeeper,��  
}) = _ProjectOperatorPatch;�h?�!  const ProjectOperatorPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��$    
final out = <String, Object?>{};��2    if (state != null) out['state'] = state!.name;��>    if (totalAmount != null) 
out['totalAmount'] = totalAmount;��'    if (amountReceivedByShop != null) {��9      out['amountReceivedByShop'] = 
amountReceivedByShop;��    }��    if (lineItems != null) {��D      out['lineItems'] = lineItems!.map((e) => 
e.toJson()).toList();��    }��>    if (committedAt != null) out['committedAt'] = committedAt;��/    if (paidAt != 
null) out['paidAt'] = paidAt;��>    if (deliveredAt != null) out['deliveredAt'] = deliveredAt;��5    if (closedAt != 
null) out['closedAt'] = closedAt;��&    if (customerDisplayName != null) {��7      out['customerDisplayName'] = 
customerDisplayName;��    }��D    if (customerPhone != null) out['customerPhone'] = customerPhone;��>    if 
(customerVpa != null) out['customerVpa'] = customerVpa;��M    if (decisionCircleId != null) out['decisionCircleId'] = 
decisionCircleId;��D    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;��G    if (udhaarLedgerId != 
null) out['udhaarLedgerId'] = udhaarLedgerId;��+    if (unreadCountForShopkeeper != null) {��A      
out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;��    }��    return out;��  }�hNh?�L/// Operator 
cross-partition mutation: reverting a committed Project back to��B/// `draft` (PRD I6.12 edge case #2). Writes an 
audit log entry to��E/// `shops/{shopId}/audit/{eventId}` as part of the same transaction.��///��H/// **Revert 
discipline (fixed Sprint 2.1 code review finding B1):** ALL��H/// downstream state timestamps AND the Triple Zero 
invariant field must��J/// be nulled when reverting, otherwise a Project that was paid/delivered/��G/// closed and 
then reverted to draft would carry stale timestamps from��C/// its prior state machine path. The security rule at §6 
enforces��F/// `state == 'draft'` → `paidAt == null AND deliveredAt == null AND��4/// closedAt == null AND 
amountReceivedByShop == 0`.��@freezed��Dclass ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {��,  
const factory ProjectOperatorRevertPatch({��"    required String revertedByUid,��    required String reason,��#  }) = 
_ProjectOperatorRevertPatch;�h?�'  const ProjectOperatorRevertPatch._();�h?�=  Map<String, Object?> toFirestoreMap() 
=> <String, Object?>{��        'state': 'draft',��M        // Null every downstream timestamp — the revert returns 
the Project��F        // to the draft state machine root, so any paidAt/deliveredAt/��H        // closedAt recorded 
under the committed subtree is now invalid.��        'committedAt': null,��        'paidAt': null,��        
'deliveredAt': null,��        'closedAt': null,��I        // Reset the Triple Zero invariant field. A paid Project 
reverted��J        // to draft must not carry a non-zero amountReceivedByShop because��G        // the `paid` state is 
no longer reachable from `draft` without��5        // going through C3.5 UPI payment flow again.��"        
'amountReceivedByShop': 0,��F        // Audit trail — who reverted and why (written alongside the��6        // 
transaction that modifies the Project doc).��'        'revertedByUid': revertedByUid,��        'revertReason': 
reason,��      };�hNh?�P// -----------------------------------------------------------------------------��.// 
System-owned patches (Cloud Functions only)��P// 
-----------------------------------------------------------------------------�h?�L/// Fields only Cloud Functions are 
allowed to mutate on a Project document.��K/// All three fields maintain monotonic invariants — `lastMessageAt` 
uses��P/// `FieldValue.serverTimestamp()` + transactional get per SAD §9 invariant #3.��@freezed��4class 
ProjectSystemPatch with _$ProjectSystemPatch {��$  const factory ProjectSystemPatch({��    String? 
lastMessagePreview,��    DateTime? lastMessageAt,��    DateTime? updatedAt,��  }) = _ProjectSystemPatch;�h?�  
const ProjectSystemPatch._();�h?�)  Map<String, Object?> toFirestoreMap() {��$    final out = <String, Object?>{};��%  
  if (lastMessagePreview != null) {��5      out['lastMessagePreview'] = lastMessagePreview;��    }��D    if 
(lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;��8    if (updatedAt != null) out['updatedAt'] = 
updatedAt;��    return out;��  }�hNh?ehtK+huKhvK4hwKubhxj� hy]�u}�(j� �j� �()�j� K	j� h�j� }�(j� }�(
j� K!j� K6uj� }�(j� Kj� K6uuj� }�(j� }�(j� Kj� K6uj� }�(j� Kj� K6uuh"}�(h$�ffile:///C:/Alok/
Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j� h'�\C:\Alok\Business Proj
ects\Almira-Project\packages\lib_core\lib\src\models\project_patch.dart�h)j� uh*h,)��}�(h/j� htK6huKhvK6hwK!ubhxj�
 hy]�u}�(j� �j� �()�j� Kj� �toFirestoreMap�j� }�(j� }�(j� Kj� K@uj� }�(j� Kj� K9uuj� }�(
j� }�(j� K%j� K9uj� }�(j� Kj� K9uuh"}�(h$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib
_core/lib/src/models/project_patch.dart�h&j  h'�\C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\m
odels\project_patch.dart�h)j� uh*h,)��}�(h/j� htK9huKhvK@hwKubhxj� hy]�uej� �j� Kj� �ProjectCustomerPat
ch�j� }�(j� }�(j� Kj� KAuj� }�(j� K j� K*uuj� }�(j� }�(j� Kj� K*uj� }�(j� Kj� K*uuh"}�(h
$�ffile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/models/project_patch.dart�h&j
.serena\cache\dart\document_symbols.pkl:4982:deprecated���detail��P({required FirebaseFirestore firestore, required 
ShopIdProvider shopIdProvider})��kind�K	�name��ChatThreadRepo��range�}�(�end�}�(�	character�K)�line�Ku�start�}�
(j�" Kj�" Kuu�selectionRange�}�(j�" }�(j�" Kj�" Kuj�" }�(j�" Kj�" Kuuh"}�(h$�ofile:///C:/Alok/Business%2
0Projects/Almira-Project/packages/lib_core/lib/src/repositories/chat_thread_repo.dart�h&j�" h'�eC:\Alok\Business Proje
cts\Almira-Project\packages\lib_core\lib\src\repositories\chat_thread_repo.dart�h)�<packages\lib_core\lib\src\repositor
ies\chat_thread_repo.dart�uh*h,)��}�(h/]�(�P// 
=============================================================================��?// ChatThreadRepo — same partition 
discipline as ProjectRepo.��//��H// Per PRD Standing Rule 11: participant (customer) / operator / system.��4// See 
`project_repo.dart` for the design rationale.��P// 
=============================================================================�h?�6import 
'package:cloud_firestore/cloud_firestore.dart';��&import 'package:logging/logging.dart';�h?�$import 
'../models/chat_thread.dart';��*import '../models/chat_thread_patch.dart';��"import 
'../shop_id_provider.dart';�h?�class ChatThreadRepo {��  ChatThreadRepo({��)    required FirebaseFirestore 
firestore,��+    required ShopIdProvider shopIdProvider,��  })  : _firestore = firestore,��)        _shopIdProvider = 
shopIdProvider;�h?�%  final FirebaseFirestore _firestore;��'  final ShopIdProvider _shopIdProvider;��6  static final 
Logger _log = Logger('ChatThreadRepo');�h?�<  CollectionReference<Map<String, dynamic>> _collection() =>��      
_firestore��          .collection('shops')��&          .doc(_shopIdProvider.shopId)��%          
.collection('chatThreads');�h?�6  Future<ChatThread?> getById(String threadId) async {��9    final snap = await 
_collection().doc(threadId).get();��"    if (!snap.exists) return null;��1    return ChatThread.fromJson(<String, 
dynamic>{��      ...snap.data()!,��      'threadId': threadId,��    });��  }�h?�3  Stream<ChatThread?> 
watchById(String threadId) =>��:      _collection().doc(threadId).snapshots().map((snap) {��&        if (!snap.exists) 
return null;��5        return ChatThread.fromJson(<String, dynamic>{��          ...snap.data()!,��          
'threadId': threadId,��        });��	      });�h?�%  Future<void> applyParticipantPatch(��    String threadId,��%    
ChatThreadParticipantPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) 
return;��H    await _collection().doc(threadId).set(map, SetOptions(merge: true));��?    _log.info('participant patch 
applied: threadId=$threadId');��  }�h?�"  Future<void> applyOperatorPatch(��    String threadId,��"    
ChatThreadOperatorPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) 
return;��H    await _collection().doc(threadId).set(map, SetOptions(merge: true));��<    _log.info('operator patch 
applied: threadId=$threadId');��  }�h?�   Future<void> applySystemPatch(��    String threadId,��     
ChatThreadSystemPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) return;��H 
   await _collection().doc(threadId).set(map, SetOptions(merge: true));��  
}�hNh?ehtKhuKhvKhwK)ubhxj�" hy]�u}�(j�" �j�" Kj�" �
.serena\cache\dart\document_symbols.pkl:5005:deprecated���detail��(this.code, this.message)��kind�K	
�name��ProjectRepoException��range�}�(�end�}�(�	character�K6�line�K2u�start�}�(j�+ Kj�+ K2uu�selectionRange�}
�(j�+ }�(j�+ Kj�+ K2uj�+ }�(j�+ Kj�+ K2uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/l
ib_core/lib/src/repositories/project_repo.dart�h&j�+ h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\li
b\src\repositories\project_repo.dart�h)�8packages\lib_core\lib\src\repositories\project_repo.dart�uh*h,)��}�(h/]�(�P// 
=============================================================================��P// ProjectRepo — the ONLY way to write 
to the /shops/{shopId}/projects/* path.��//��D// Per PRD I6.12 AC #2 and Standing Rule 11: this repository 
exposes��?// partition-scoped typed write methods — there is no generic��I// `updateProject(Map<String, dynamic>)` 
method. Static analysis enforces��M// that nowhere in the codebase does a Firestore `.update({...})` call target��// 
the `projects` path.��//��!// Typed partition-write methods:��N//   1. applyCustomerPatch(projectId, 
ProjectCustomerPatch)   — customer_app��P//   2. applyOperatorPatch(projectId, ProjectOperatorPatch)   — 
shopkeeper_app��Q//   3. applySystemPatch(projectId, ProjectSystemPatch)       — Cloud Functions��//��J// Typed 
cross-partition exception methods (PRD I6.12 edge cases #1 + #2):��G//   4. applyCustomerCancelPatch(projectId, 
ProjectCustomerCancelPatch)��K//      — the one customer cross-partition mutation: draft → cancelled.��E//      Gated 
by a security rule on `resource.data.state == 'draft'`.��H//      Wrapped in a Firestore transaction that re-verifies 
server-side.��//��I// **AC #2 interpretation note:** PRD I6.12 AC #2 literally says "exactly��H// three write 
methods". The spirit of the rule is "no generic Map-based��K// update method that defeats partition enforcement" — and 
that spirit is��H// fully preserved here (every method takes a typed patch, no Maps). The��G// 4th method covers the 
explicit PRD edge case #1 and is itself typed.��D// The count discrepancy is acknowledged as a Sprint 2.1 
code-review��I// clarification — see queued PRD patch note to bump AC #2 wording from��A// "exactly three" to "exactly 
three partition writes + one typed��,// cross-partition cancel for edge case #1".��//��// Partition 
enforcement:��P//   customer_app imports only ProjectCustomerPatch + ProjectCustomerCancelPatch��R//   shopkeeper_app 
imports only ProjectOperatorPatch + ProjectOperatorRevertPatch��3//   Cloud Functions import only 
ProjectSystemPatch��//��L// Cross-imports are caught by `tools/audit_project_patch_imports.sh` in CI.��P// 
=============================================================================�h?�6import 
'package:cloud_firestore/cloud_firestore.dart';��&import 'package:logging/logging.dart';�h?� import 
'../models/project.dart';��&import '../models/project_patch.dart';��,import 
'../services/read_budget_meter.dart';��"import '../shop_id_provider.dart';�h?�M/// Exceptions thrown when a patch 
violates a runtime invariant that the type��L/// system couldn't catch (e.g. transaction failure, cross-partition 
attempt��C/// from a reflection-based code path, forbidden state transition).��1class ProjectRepoException implements 
Exception {��6  const ProjectRepoException(this.code, this.message);��  final String code;��  final String 
message;��  @override��?  String toString() => 'ProjectRepoException($code): $message';�hNh?�/// The Project 
repository.��///��E/// Construct with a [FirebaseFirestore] + [ShopIdProvider] pair. The��H/// `shopId` is resolved 
from the provider at every write so there is no��L/// risk of a repository instance leaking between tenants in the 
test suite.��class ProjectRepo {��  ProjectRepo({��)    required FirebaseFirestore firestore,��+    required 
ShopIdProvider shopIdProvider,��    ReadBudgetMeter? meter,��  })  : _firestore = firestore,��)        
_shopIdProvider = shopIdProvider,��        _meter = meter;�h?�%  final FirebaseFirestore _firestore;��'  final 
ShopIdProvider _shopIdProvider;��   final ReadBudgetMeter? _meter;��3  static final Logger _log = 
Logger('ProjectRepo');�h?�D  CollectionReference<Map<String, dynamic>> _projectsCollection() =>��      _firestore��  
        .collection('shops')��&          .doc(_shopIdProvider.shopId)��"          .collection('projects');�h?�%  /// 
Read a single Project document.��4  Future<Project?> getById(String projectId) async {��    _meter?.trackRead();��B   
 final snap = await _projectsCollection().doc(projectId).get();��"    if (!snap.exists) return null;��.    return 
Project.fromJson(<String, dynamic>{��      ...snap.data()!,��      'projectId': projectId,��    });��  }�h?�3  /// 
Stream a Project document for reactive reads.��1  Stream<Project?> watchById(String projectId) =>��C      
_projectsCollection().doc(projectId).snapshots().map((snap) {��&        if (!snap.exists) return null;��2        
return Project.fromJson(<String, dynamic>{��          ...snap.data()!,��!          'projectId': projectId,��        
});��	      });�h?�P  // ---------------------------------------------------------------------------��4  // The three 
— and only three — write methods.��P  // 
---------------------------------------------------------------------------�h?�C  /// Customer-owned field writes. 
Called only from `customer_app`.��"  Future<void> applyCustomerPatch(��    String projectId,��    
ProjectCustomerPatch patch,��  ) async {��'    final map = patch.toFirestoreMap();��    if (map.isEmpty) {��Z      
_log.fine('applyCustomerPatch(projectId=$projectId) with empty patch — skipping');��
.serena\cache\dart\document_symbols.pkl:5007:      return;��    }��4    map['updatedAt'] = 
FieldValue.serverTimestamp();��    await _projectsCollection()��        .doc(projectId)��+        .set(map, 
SetOptions(merge: true));��Z    _log.info('operator patch applied: projectId=$projectId 
fields=${map.keys.toList()}');��  }�h?�B  /// System-owned field writes. Called only from Cloud Functions.��   
Future<void> applySystemPatch(��    String projectId,��    ProjectSystemPatch patch,��  ) async {��'    final map = 
patch.toFirestoreMap();��    if (map.isEmpty) return;��4    map['updatedAt'] = FieldValue.serverTimestamp();��    
await _projectsCollection()��        .doc(projectId)��+        .set(map, SetOptions(merge: true));��  }�h?�O  /// 
Typed customer cross-partition COD — committed → delivering per C3.6.��J  /// Skips `paid` state; the shopkeeper marks 
paid after collecting cash.��%  Future<void> applyCustomerCodPatch(��    String projectId,��"    
ProjectCustomerCodPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    await 
_firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��P        
throw const ProjectRepoException('not-found', 'Project does not exist');��      }��<      final currentState = 
snap.data()!['state'] as String?;��(      if (currentState != 'committed') {��#        throw ProjectRepoException(��%  
        'invalid-state-transition',��P          'Cannot select COD in state $currentState — only committed allowed',��
.serena\cache\dart\document_symbols.pkl:5008:        );��      }��)      final map = patch.toFirestoreMap();��6      
map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��B    
_log.info('customer COD patch applied: projectId=$projectId');��  }�h?�Z  /// Typed customer cross-partition bank 
transfer — committed → awaiting_verification��G  /// per C3.7. The shopkeeper must manually verify and move to 
`paid`.��.  Future<void> applyCustomerBankTransferPatch(��    String projectId,��+    
ProjectCustomerBankTransferPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    
await _firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��P  
      throw const ProjectRepoException('not-found', 'Project does not exist');��      }��<      final currentState = 
snap.data()!['state'] as String?;��(      if (currentState != 'committed') {��#        throw ProjectRepoException(��%  
        'invalid-state-transition',��R          'Cannot select bank transfer in state $currentState — only 
committed',��
.serena\cache\dart\document_symbols.pkl:5009:        );��      }��)      final map = patch.toFirestoreMap();��6      
map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��L    
_log.info('customer bank transfer patch applied: projectId=$projectId');��  }�h?�R  /// Typed customer 
cross-partition payment — the committed → paid transition��M  /// per PRD C3.5. Re-verifies the Triple Zero invariant 
at transition time:��N  /// `amountReceivedByShop == totalAmount` must hold (set at commit by C3.4).��  ///��G  /// 
Throws [ProjectRepoException] if the precondition fails or if the��(  /// Triple Zero invariant is violated.��)  
Future<void> applyCustomerPaymentPatch(��    String projectId,��&    ProjectCustomerPaymentPatch patch,��  ) async 
{��5    final ref = _projectsCollection().doc(projectId);��1    await _firestore.runTransaction((txn) async {��&      
final snap = await txn.get(ref);��      if (!snap.exists) {��)        throw const ProjectRepoException(��          
'not-found',��#          'Project does not exist',��
.serena\cache\dart\document_symbols.pkl:5010:        );��      }��       final data = snap.data()!;��4      final 
currentState = data['state'] as String?;��(      if (currentState != 'committed') {��#        throw 
ProjectRepoException(��%          'invalid-state-transition',��:          'Cannot pay Project in state $currentState — 
'��2          'only committed can transition to paid',��
.serena\cache\dart\document_symbols.pkl:5011:        );��      }�h?�I      // Re-verify Triple Zero invariant before 
allowing paid transition.��F      final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;��L      final 
received = (data['amountReceivedByShop'] as num?)?.toInt() ?? 0;��$      if (received != totalAmount) {��#        
throw ProjectRepoException(��"          'triple-zero-violation',��O          'amountReceivedByShop ($received) != 
totalAmount ($totalAmount) — '��E          'Triple Zero invariant violated, refusing paid transition',��
.serena\cache\dart\document_symbols.pkl:5012:        );��      }�h?�)      final map = patch.toFirestoreMap();��3     
 map['paidAt'] = FieldValue.serverTimestamp();��6      map['updatedAt'] = FieldValue.serverTimestamp();��1      
txn.set(ref, map, SetOptions(merge: true));��    });��F    _log.info('customer payment patch applied: 
projectId=$projectId');��  }�h?�S  /// Typed customer cross-partition commit — the draft/negotiating → committed��L  
/// transition per PRD C3.4. This is the "promote-to-operator-patch" path:��F  /// the customer writes 
operator-partition fields for this one gated��K  /// transition. Security rules enforce `state in ['draft', 
'negotiating']��8  /// && request.auth.uid == resource.data.customerUid`.��  ///��  /// The transaction:��-  ///   
1. Reads the current Project snapshot��4  ///   2. Asserts state is 'draft' or 'negotiating'��M  ///   3. Computes 
totalAmount from sum(lineItems[].quantity * unitPriceInr)��J  ///   4. Sets amountReceivedByShop = totalAmount (Triple 
Zero invariant)��M  ///   5. Sets state = 'committed' + committedAt + customerPhone/DisplayName��  ///��>  /// Throws 
[ProjectRepoException] if the precondition fails.��(  Future<void> applyCustomerCommitPatch(��    String 
projectId,��%    ProjectCustomerCommitPatch patch,��  ) async {��5    final ref = 
_projectsCollection().doc(projectId);��1    await _firestore.runTransaction((txn) async {��&      final snap = await 
txn.get(ref);��      if (!snap.exists) {��)        throw const ProjectRepoException(��          'not-found',��#      
    'Project does not exist',��
.serena\cache\dart\document_symbols.pkl:5013:        );��      }��       final data = snap.data()!;��4      final 
currentState = data['state'] as String?;��E      if (currentState != 'draft' && currentState != 'negotiating') {��#    
    throw ProjectRepoException(��%          'invalid-state-transition',��=          'Cannot commit Project in state 
$currentState — '��B          'only draft or negotiating can transition to committed',��
.serena\cache\dart\document_symbols.pkl:5014:        );��      }�h?�I      // Compute totalAmount from server-side 
line items (authoritative).��J      final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];��      if 
(rawItems.isEmpty) {��)        throw const ProjectRepoException(��          'empty-cart',��7          'Cannot commit 
a Project with no line items',��
.serena\cache\dart\document_symbols.pkl:5015:        );��      }��      var totalAmount = 0;��#      for (final raw 
in rawItems) {��1        final item = raw as Map<String, dynamic>;��=        final qty = (item['quantity'] as 
num?)?.toInt() ?? 1;��C        final price = (item['unitPriceInr'] as num?)?.toInt() ?? 0;��#        totalAmount += 
qty * price;��      }��      if (totalAmount <= 0) {��#        throw ProjectRepoException(��          
'zero-amount',��B          'Cannot commit a Project with totalAmount=$totalAmount',��
.serena\cache\dart\document_symbols.pkl:5016:        );��      }�h?�A      final map = 
patch.toFirestoreMap(totalAmount: totalAmount);��8      map['committedAt'] = FieldValue.serverTimestamp();��6      
map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��E    
_log.info('customer commit patch applied: projectId=$projectId');��  }�h?�G  /// Typed customer cross-partition 
cancel — the ONE cross-partition��K  /// mutation customers are allowed per PRD I6.12 edge case #1. Gated by a��H  /// 
security rule checking `resource.data.state == 'draft'`. Runs in a��J  /// Firestore transaction so the precondition 
is re-verified server-side��F  /// and the client cannot replay an offline cancel against a Project��(  /// that has 
already moved past draft.��  ///��J  /// Accepts [ProjectCustomerCancelPatch] (rather than bare projectId) to��H  /// 
stay consistent with the typed-patch discipline of the other write��I  /// methods — even though the patch is 
currently a zero-field marker.��E  /// Future extensions (e.g., a cancel reason field) go on the patch��3  /// class 
without changing this method signature.��(  Future<void> applyCustomerCancelPatch(��    String projectId,��%    
ProjectCustomerCancelPatch patch,��  ) async {��5    final ref = _projectsCollection().doc(projectId);��1    await 
_firestore.runTransaction((txn) async {��&      final snap = await txn.get(ref);��      if (!snap.exists) {��)        
throw const ProjectRepoException(��          'not-found',��#          'Project does not exist',��
.serena\cache\dart\document_symbols.pkl:5017:        );��      }��<      final currentState = snap.data()!['state'] 
as String?;��$      if (currentState != 'draft') {��#        throw ProjectRepoException(��%          
'invalid-state-transition',��=          'Cannot cancel Project in state $currentState — '��2          'only draft is 
cancellable by customer',��
.serena\cache\dart\document_symbols.pkl:5018:        );��      }��)      final map = patch.toFirestoreMap();��6      
map['updatedAt'] = FieldValue.serverTimestamp();��1      txn.set(ref, map, SetOptions(merge: true));��    });��E    
_log.info('customer cancel patch applied: projectId=$projectId');��  }�hNh?ehtK2huKhvK2hwK6ubhxj�+ hy]�u}�(j�+ �j�+
 Kj�+ �code�j�+ }�(j�+ }�(j�+ Kj�+ K3uj�+ }�(j�+ Kj�+ K3uuj�+ }�(j�+ }�(j�+ Kj�+ K3uj�+ }�(j�+ Kj�
+ K3uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.
dart�h&jV- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+
 uh*h,)��}�(h/j , htK3huKhvK3hwKubhxj�+ hy]�u}�(j�+ �j�+ Kj�+ �message�j�+ }�(j�+ }�(j�+ Kj�+ K4uj�+ }�
(j�+ Kj�+ K4uuj�+ }�(j�+ }�(j�+ Kj�+ K4uj�+ }�(j�+ Kj�+ K4uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Al
mira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&jd- h'�aC:\Alok\Business Projects\Almira-Proje
ct\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK4huKhvK4hwKubhxj�+ hy]�u}�(j
�+ �j�+ �()�j�+ Kj�+ �toString�j�+ }�(j�+ }�(j�+ K?j�+ K6uj�+ }�(j�+ Kj�+ K6uuj�+ }�(j�+ }�(j�+ Kj�+
 K6uj�+ }�(j�+ K	j�+ K6uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repo
sitories/project_repo.dart�h&js- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\p
roject_repo.dart�h)j�+ uh*h,)��}�(h/j , htK6huKhvK6hwK?ubhxj�+ hy]�uej�+ �j�+ Kj�+ �ProjectRepoException�j�+ 
}�(j�+ }�(j�+ Kj�+ K7uj�+ }�(j�+ K j�+ K1uuj�+ }�(j�+ }�(j�+ Kj�+ K1uj�+ }�(j�+ Kj�+ K1uuh"}�(h$�kfile:
///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Al
ok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , h
tK1huK hvK7hwKubhxj�+ u}�(j�+ ]�(}�(j�+ �j�+ �h({required FirebaseFirestore firestore, required ShopIdProvider 
shopIdProvider, ReadBudgetMeter? meter})�j�+ K	
j�+ �ProjectRepo�j�+ }�(j�+ }�(j�+ Kj�+ KEuj�+ }�(j�+ Kj�+ K?uuj�+ }�(j�+ }�(j�+ K
.serena\cache\dart\document_symbols.pkl:5020:_firestore�j�+ }�(j�+ }�(j�+ K$j�+ KGuj�+ }�(j�+ Kj�+ KGuuj�+ }�(
j�+ }�(j�+ K$j�+ KGuj�+ }�(j�+ Kj�+ KGuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib
_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\
src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKGhuKhvKGhwK$ubhxj�- hy]�u}�(j�+ �j�+ Kj�+ �_shopI
dProvider�j�+ }�(j�+ }�(j�+ K&j�+ KHuj�+ }�(j�+ Kj�+ KHuuj�+ }�(j�+ }�(j�+ K&j�+ KHuj�+ }�(j�+ Kj�+ KHu
uh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h
&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h
,)��}�(h/j , htKHhuKhvKHhwK&ubhxj�- hy]�u}�(j�+ �j�+ Kj�+ �_meter�j�+ }�(j�+ }�(j�+ Kj�+ KIuj�+ }�(j�+ K
j�+ KIuuj�+ }�(j�+ }�(j�+ Kj�+ KIuj�+ }�(j�+ Kj�+ KIuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Pr
oject/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\pack
ages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKIhuKhvKIhwKubhxj�- hy]�u}�(j�+ �j�
+ Kj�+ �_log�j�+ }�(j�+ }�(j�+ K2j�+ KJuj�+ }�(j�+ Kj�+ KJuuj�+ }�(j�+ }�(j�+ Kj�+ KJuj�+ }�(j�+ Kj
�+ KJuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo
.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�
+ uh*h,)��}�(h/j , htKJhuKhvKJhwK2ubhxj�- hy]�u}�(j�+ �j�+ �()�j�+ Kj�+ �_projectsCollection�j�+ }�(j�+ }�
(j�+ K"j�+ KPuj�+ }�(j�+ Kj�+ KLuuj�+ }�(j�+ }�(j�+ K?j�+ KLuj�+ }�(j�+ K,j�+ KLuuh"}�(h$�kfile:///C:/Alok
/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Busines
s Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKLhuKhvK
PhwK"ubhxj�- hy]�u}�(j�+ �j�+ �(String projectId)�j�+ Kj�+ �getById�j�+ }�(j�+ }�(j�+ Kj�+ K[uj�+ }�(j�+
 Kj�+ KSuuj�+ }�(j�+ }�(j�+ Kj�+ KSuj�+ }�(j�+ Kj�+ KSuuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-
Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\pa
ckages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKShuKhvK[hwKubhxj�- hy]�u}�(j�+ �
j�+ �(String projectId)�j�+ Kj�+ �	watchById�j�+ }�(j�+ }�(j�+ K	j�+ Keuj�+ }�(j�+ Kj�+ K^uuj�+ }�(j�+ }
�(j�+ Kj�+ K^uj�+ }�(j�+ Kj�+ K^uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/
lib/src/repositories/project_repo.dart�h&j�- h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\re
positories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK^huKhvKehwK	ubhxj�- hy]�u}�(j�+ �j�+ �.(String projectId, 
ProjectCustomerPatch patch)�j�+ Kj�+ �applyCustomerPatch�j�+ }�(j�+ }�(j�+ Kj�+ Kzuj�+ }�(j�+ Kj�+ Kluuj�+
 }�(j�+ }�(j�+ K!j�+ Kluj�+ }�(j�+ Kj�+ Kluuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/package
s/lib_core/lib/src/repositories/project_repo.dart�h&j. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core
\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htKlhuKhvKzhwKubhxj�- hy]�u}�(j�+ �j�+ �.(String 
projectId, ProjectOperatorPatch patch)�j�+ Kj�+ �applyOperatorPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj
�+ K}uuj�+ }�(j�+ }�(j�+ K!j�+ K}uj�+ }�(j�+ Kj�+ K}uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Proj
ect/packages/lib_core/lib/src/repositories/project_repo.dart�h&j. h'�aC:\Alok\Business Projects\Almira-Project\packag
es\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK}huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+
 �,(String projectId, ProjectSystemPatch patch)�j�+ Kj�+ �applySystemPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j
�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almi
ra-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j". h'�aC:\Alok\Business Projects\Almira-Project
\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK�huKhvK�hwKubhxj�- hy]�u}�(j�+
 �j�+ �1(String projectId, ProjectCustomerCodPatch patch)�j�+ Kj�+ �applyCustomerCodPatch�j�+ }�(j�+ }�(j�+ K
j�+ K�uj�+ }�(j�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ K$j�+ K�uj�+ }�(j�+ Kj�+ K�uuh"}�(h$�kfile:///C:/Alok/Busines
s%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j1. h'�aC:\Alok\Business Projec
ts\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK�huKhvK�hwKubh
xj�- hy]�u}�(j�+ �j�+ �:(String projectId, ProjectCustomerBankTransferPatch patch)�j�+ Kj�+ �applyCustomerBankTr
ansferPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ K-j�+ K�uj�+ }�(j�+ Kj�+ K
�uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart
�h&j@. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh
*h,)��}�(h/j , htK�huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+ �5(String projectId, ProjectCustomerPaymentPatch patch)�j�+
 Kj�+ �applyCustomerPaymentPatch�j�+ }�(j�+ }�(j�+ Kj�+ K�uj�+ }�(j�+ Kj�+ K�uuj�+ }�(j�+ }�(j�+ K(j�+
 K�uj�+ }�(j�+ Kj�+ K�uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repos
itories/project_repo.dart�h&jO. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\pr
oject_repo.dart�h)j�+ uh*h,)��}�(h/j , htK�huKhvK�hwKubhxj�- hy]�u}�(j�+ �j�+ �4(String projectId, 
ProjectCustomerCommitPatch patch)�j�+ Kj�+ �applyCustomerCommitPatch�j�+ }�(j�+ }�(j�+ Kj�+ M?uj�+ }�(j�+ K
j�+ Muuj�+ }�(j�+ }�(j�+ K'j�+ Muj�+ }�(j�+ Kj�+ Muuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira
-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&j^. h'�aC:\Alok\Business Projects\Almira-Project\p
ackages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htMhuKhvM?hwKubhxj�- hy]�u}�(j�+
 �j�+ �4(String projectId, ProjectCustomerCancelPatch patch)�j�+ Kj�+ �applyCustomerCancelPatch�j�+ }�(j�+ }�(j
�+ Kj�+ Mguj�+ }�(j�+ Kj�+ MMuuj�+ }�(j�+ }�(j�+ K'j�+ MMuj�+ }�(j�+ Kj�+ MMuuh"}�(h$�kfile:///C:/Al
ok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/repositories/project_repo.dart�h&jm. h'�aC:\Alok\Busin
ess Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htMMhuK
hvMghwKubhxj�- hy]�uej�+ �j�+ Kj�+ �ProjectRepo�j�+ }�(j�+ }�(j�+ Kj�+ Mhuj�+ }�(j�+ K j�+ K>uuj�+ }�
(j�+ }�(j�+ Kj�+ K>uj�+ }�(j�+ Kj�+ K>uuh"}�(h$�kfile:///C:/Alok/Business%20Projects/Almira-Project/packages/li
b_core/lib/src/repositories/project_repo.dart�h&jz. h'�aC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib
\src\repositories\project_repo.dart�h)j�+ uh*h,)��}�(h/j , htK>huK hvMhhwKubhxj�+ uehxjn" u}�(j5  �	shop_repo�j7
  j<  h&}�(j>  }�(j@  K jA  K ujB  }�(j@  KmjA  K uujD  j�. h"}�(h$�hfile:///C:/Alok/Business%20Projects/Almi
ra-Project/packages/lib_core/lib/src/repositories/shop_repo.dart�h&j�. h'�^C:\Alok\Business Projects\Almira-Project\pa
ckages\lib_core\lib\src\repositories\shop_repo.dart�h)�5packages\lib_core\lib\src\repositories\shop_repo.dart�uhy]�(}�(
�children�]�(}�(�
.serena\cache\dart\document_symbols.pkl:5021:deprecated���detail��(this.code, this.message)��kind�K	
�name��ShopRepoException��range�}�(�end�}�(�	character�K3�line�Ku�start�}�(j�. Kj�. Kuu�selectionRange�}�(j
�. }�(j�. Kj�. Kuj�. }�(j�. Kj�. Kuuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_
core/lib/src/repositories/shop_repo.dart�h&j�. h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\
repositories\shop_repo.dart�h)�5packages\lib_core\lib\src\repositories\shop_repo.dart�uh*h,)��}�(h/]�(�P// 
=============================================================================��5// ShopRepo — Firestore access for 
/shops/{shopId}.��//��M// The Shop document is the top-level tenant root. Unlike subcollection repos��G// 
(ProjectRepo, CustomerRepo, etc.) this repo reads from the top-level��M// `shops` collection directly — there is no 
ShopIdProvider scoping because��,// the Shop document IS the tenant document.��//��I// Sprint 2.1 scope: read-only 
surface for the session bootstrap flow and��I// lifecycle-aware UI (ADR-013). Write methods are Cloud 
Function–owned��@// (shopDeactivationSweep, Function 8) and are NOT exposed here.��P// 
=============================================================================�h?�6import 
'package:cloud_firestore/cloud_firestore.dart';��&import 'package:logging/logging.dart';�h?�import 
'../models/shop.dart';�h?�.class ShopRepoException implements Exception {��3  const ShopRepoException(this.code, 
this.message);��  final String code;��  final String message;��  @override��<  String toString() => 
'ShopRepoException($code): $message';�hNh?�/// The Shop repository.��///��I/// Construct with a [FirebaseFirestore] 
instance. No [ShopIdProvider] is��M/// needed because the Shop document IS the tenant root — the caller passes��)/// 
the `shopId` directly to each method.��class ShopRepo {��L  ShopRepo({required FirebaseFirestore firestore}) : 
_firestore = firestore;�h?�%  final FirebaseFirestore _firestore;��0  static final Logger _log = 
Logger('ShopRepo');�h?�<  CollectionReference<Map<String, dynamic>> _collection() =>��%      
_firestore.collection('shops');�h?�P  // ---------------------------------------------------------------------------��
.serena\cache\dart\document_symbols.pkl:5431:        );��	      });��    });�h?�P    // 
-------------------------------------------------------------------------��L    // ProjectRepo partition enforcement — 
fake_cloud_firestore shape test��P    // 
-------------------------------------------------------------------------�h?�>    group('ProjectRepo enforces 
partition at write time', () {��/      late FakeFirebaseFirestore fakeFirestore;��      late ProjectRepo repo;�h?�   
   setUp(() {��0        fakeFirestore = FakeFirebaseFirestore();��        repo = ProjectRepo(��#          firestore: 
fakeFirestore,��H          shopIdProvider: const ShopIdProvider('sunil-trading-company'),��
.serena\cache\dart\document_symbols.pkl:5484:b �jb Kjb �5group("ProjectRepo enforces partition at write 
time")��7      jb }�(jb }�(jb Kjb MJujb }�(jb Kjb Muujb }�(jb }�(jb K	jb Mujb }�(jb K
jb Muuh"}�(h$�jfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/cross_tenant_integrity_te
st.dart�h&j�d h'�`C:\Alok\Business 
Projects\Almira-Project\packages\lib_core\test\cross_tenant_integrity_test.dart�h)jb uh*h,)��}�(h/j 
b htMhuKhvMJhwKubhxjb uej
.serena\cache\dart\document_symbols.pkl:5592:�name��shopId��range�}�(�end�}�(�	character�K&�line�Ku�start�}�(j�u
 Kj�u Kuu�selectionRange�}�(j�u }�(j�u Kj�u Kuj�u }�(j�u Kj�u Kuuh"}�(h$�mfile:///C:/Alok/Business%20Pro
jects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�u h'�cC:\Alok\Business Projects\Al
mira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)�:packages\lib_core\test\repositories\project
_repo_test.dart�uh*h,)��}�(h/]�(�P// 
=============================================================================��Q// ProjectRepo tests — commit 
transaction + Triple Zero invariant (C3.4 AC #4).��//��I// Tests applyCustomerCommitPatch against 
fake_cloud_firestore to verify:��2//   1. Happy path: draft → committed transition��B//   2. Triple Zero invariant: 
amountReceivedByShop == totalAmount��@//   3. State precondition: rejects non-draft/negotiating states��9//   4. Total 
amount computed from server-side line items��P// 
=============================================================================�h?�6import 
'package:cloud_firestore/cloud_firestore.dart';��@import 
'package:fake_cloud_firestore/fake_cloud_firestore.dart';��0import 'package:flutter_test/flutter_test.dart';��2import 
'package:lib_core/src/models/project.dart';��8import 'package:lib_core/src/models/project_patch.dart';��=import 
'package:lib_core/src/repositories/project_repo.dart';��4import 
'package:lib_core/src/shop_id_provider.dart';�h?�'const shopId = 'sunil-trading-company';�h?�
.serena\cache\dart\document_symbols.pkl:5593:void main() {��'  late FakeFirebaseFirestore firestore;��  late 
ProjectRepo repo;��=  late CollectionReference<Map<String, dynamic>> projectsCol;�h?�  setUp(() {��(    firestore = 
FakeFirebaseFirestore();��    repo = ProjectRepo(��      firestore: firestore,��3      shopIdProvider: const 
ShopIdProvider(shopId),��    );��    projectsCol =��I        
firestore.collection('shops').doc(shopId).collection('projects');��  });�h?�3  /// Helper: seed a draft project with 
line items.��#  Future<String> seedDraftProject({��2    required List<Map<String, dynamic>> lineItems,��    String 
state = 'draft',��  }) async {��"    final ref = projectsCol.doc();��    await ref.set({��      'projectId': 
ref.id,��      'shopId': shopId,��(      'customerId': 'test-customer-uid',��)      'customerUid': 
'test-customer-uid',��      'state': state,��      'totalAmount': 0,��       'amountReceivedByShop': 0,��      
'lineItems': lineItems,��"      'unreadCountForCustomer': 0,��$      'unreadCountForShopkeeper': 0,��=      
'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),��    });��    return ref.id;��  }�h?�P  // 
===========================================================================��,  // applyCustomerCommitPatch — happy 
path��P  // ===========================================================================�h?�(  
group('applyCustomerCommitPatch', () {��O    test('transitions draft → committed with correct totalAmount', () async 
{��/      final projectId = await seedDraftProject(��        lineItems: [��          {��!            'lineItemId': 
'li-1',��            'skuId': 'sku-1',��9            'skuName': 'शीशम अलमीरा',��            'quantity': 2,��"        
    'unitPriceInr': 15000,��          },��          {��!            'lineItemId': 'li-2',��            'skuId': 
'sku-2',��@            'skuName': 'सागवान डबल डोर',��            'quantity': 1,��"            'unitPriceInr': 
22000,��          },��
.serena\cache\dart\document_symbols.pkl:5599:        ),��3        throwsA(isA<ProjectRepoException>().having(��       
   (e) => e.code,��          'code',��%          'invalid-state-transition',��        )),��      );��    });�h?�:  
  test('rejects commit on cancelled Project', () async {��/      final projectId = await seedDraftProject(��        
lineItems: [],��        state: 'cancelled',��      );�h?�
.serena\cache\dart\document_symbols.pkl:5601:        ),��-        throwsA(isA<ProjectRepoException>()),��      );��  
  });�h?�;    test('allows commit from negotiating state', () async {��/      final projectId = await 
seedDraftProject(��        lineItems: [��          {��!            'lineItemId': 'li-1',��            'skuId': 
'sku-1',��            'skuName': 'Test',��            'quantity': 3,��"            'unitPriceInr': 10000,��         
 },��
.serena\cache\dart\document_symbols.pkl:5604:        ),��3        throwsA(isA<ProjectRepoException>().having(��       
   (e) => e.code,��          'code',��          'not-found',��        )),��      );��    });�h?�L    
test('rejects commit with empty line items (code review P3)', () async {��>      final projectId = await 
seedDraftProject(lineItems: []);�h?�
.serena\cache\dart\document_symbols.pkl:5606:        ),��3        throwsA(isA<ProjectRepoException>().having(��       
   (e) => e.code,��          'code',��          'empty-cart',��        )),��      );��    });��  });�h?�P  // 
===========================================================================��'  // applyCustomerPaymentPatch — C3.5��P 
 // ===========================================================================�h?�)  
group('applyCustomerPaymentPatch', () {��5    /// Helper: seed a committed project (post-C3.4).��)    Future<String> 
seedCommittedProject({��      int totalAmount = 18000,��       int? amountReceivedByShop,��    }) async {��$      
final ref = projectsCol.doc();��      await ref.set({��        'projectId': ref.id,��        'shopId': shopId,��*   
     'customerId': 'test-customer-uid',��+        'customerUid': 'test-customer-uid',��        'state': 
'committed',��#        'totalAmount': totalAmount,��D        'amountReceivedByShop': amountReceivedByShop ?? 
totalAmount,��        'lineItems': [],��$        'unreadCountForCustomer': 0,��&        'unreadCountForShopkeeper': 
0,��?        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 12)),��	      });��      return ref.id;��    }�h?�5   
 test('transitions committed → paid', () async {��5      final projectId = await seedCommittedProject();�h?�+      
await repo.applyCustomerPaymentPatch(��        projectId,��I        const ProjectCustomerPaymentPatch(customerVpa: 
'sunita@okicici'),��      );�h?�:      final snap = await projectsCol.doc(projectId).get();��,      
expect(snap.data()!['state'], 'paid');��<      expect(snap.data()!['customerVpa'], 'sunita@okicici');��    });�h?�K   
 test('Triple Zero invariant re-verified at paid transition', () async {��G      final projectId = await 
seedCommittedProject(totalAmount: 22000);�h?�O      // The transaction internally asserts amountReceivedByShop == 
totalAmount��I      // before writing. If the invariant were violated, this would throw��H      // 
ProjectRepoException('triple-zero-violation'). The fact that it��#      // succeeds IS the assertion.��+      await 
repo.applyCustomerPaymentPatch(��        projectId,��,        const ProjectCustomerPaymentPatch(),��      );�h?�:    
  final snap = await projectsCol.doc(projectId).get();��,      expect(snap.data()!['state'], 'paid');��    });�h?�F   
 test('rejects paid transition if Triple Zero violated', () async {��*      // Artificially break the invariant.��3    
  final projectId = await seedCommittedProject(��        totalAmount: 22000,��D        amountReceivedByShop: 21000, 
// != totalAmount — violation��      );�h?�
.serena\cache\dart\document_symbols.pkl:5608:        ),��3        throwsA(isA<ProjectRepoException>().having(��       
   (e) => e.code,��          'code',��"          'triple-zero-violation',��        )),��      );��    });�h?�7    
test('rejects payment on draft Project', () async {��>      final projectId = await seedDraftProject(lineItems: 
[]);�h?�
.serena\cache\dart\document_symbols.pkl:5610:        ),��3        throwsA(isA<ProjectRepoException>().having(��       
   (e) => e.code,��          'code',��%          'invalid-state-transition',��        )),��      );��    });�h?�>  
  test('rejects payment on already-paid Project', () async {��$      final ref = projectsCol.doc();��      await 
ref.set({��        'projectId': ref.id,��        'shopId': shopId,��*        'customerId': 'test-customer-uid',��+   
     'customerUid': 'test-customer-uid',��        'state': 'paid',��        'totalAmount': 5000,��%        
'amountReceivedByShop': 5000,��        'lineItems': [],��?        'createdAt': Timestamp.fromDate(DateTime(2026, 4, 
12)),��	      });�h?�
.serena\cache\dart\document_symbols.pkl:5612:        ),��-        throwsA(isA<ProjectRepoException>()),��      );��  
  });��  });�hNh?ehtKhuKhvKhwK&ubhxj�u hy]�u}�(�children�]�(}�(j�u ��detail��I({required List<Map<String, 
dynamic>> lineItems, String state = 'draft'})�j�u Kj�u �seedDraftProject�j�u }�(j�u }�(j�u Kj�u K7uj�u }�(j�u
 Kj�u K$uuj�u }�(j�u }�(j�u K!j�u K$uj�u }�(j�u Kj�u K$uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira
-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j?w h'�cC:\Alok\Business Projects\Almira-Project
\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK$huKhvK7hwKubhxj8w hy]�u}�(j
9w ]�(}�(j�u �j�u Kj�u �@test("transitions draft → committed with correct totalAmount")�j�u }�(j�u }�(j�u Kj�u
 Kauj�u }�(j�u Kj�u K>uuj�u }�(j�u }�(j�u Kj�u K>uj�u }�(j�u Kj�u K>uuh"}�(h$�mfile:///C:/Alok/Business%2
0Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&jOw h'�cC:\Alok\Business Project
s\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK>huKhvKahwKub
hxjKw hy]�u}�(j�u �j�u Kj�u �Ltest("Triple Zero invariant: amountReceivedByShop == totalAmount at commit")�j�u }�
(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u Kguuj�u }�(j�u }�(j�u Kj�u Kguj�u }�(j�u Kj�u Kguuh"}�(h$�mfile://
/C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j]w h'�cC:\Al
ok\Business Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv
 htKghuKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u �4test("rejects commit on Project in committed state")�j�u }�(j�u
 }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/A
lok/Business%20Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&jkw h'�cC:\Alok\Bu
siness Projects\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�
huKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u �+test("rejects commit on cancelled Project")�j�u }�(j�u }�(j�u Kj�u
 K�uj�u }�(j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%2
0Projects/Almira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&jyw h'�cC:\Alok\Business Project
s\Almira-Project\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKub
hxjKw hy]�u}�(j�u �j�u Kj�u �,test("allows commit from negotiating state")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(
j�u Kj�u K�uuj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Alm
ira-Project/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Proj
ect\packages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�u}
�(j�u �j�u Kj�u �&test("throws on non-existent Project")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuj�u
 }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/package
s/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_co
re\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�u}�(j�u �j�u Kj�u
 �=test("rejects commit with empty line items (code review P3)")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�u
uj�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/pac
kages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\li
b_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxjKw hy]�uej�u �j�u Kj�
u �!group("applyCustomerCommitPatch")�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj�u K=uuj�u }�(j�u }�(j�u Kj�
u K=uj�u }�(j�u Kj�u K=uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/test/reposi
tories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\test\repositories\p
roject_repo_test.dart�h)jv uh*h,)��}�(h/jv htK=huKhvK�hwKubhxj8w u}�(j9w ]�(}�(j�u �j<w �6({int totalAmount 
= 18000, int? amountReceivedByShop})�j�u Kj�u �seedCommittedProject�j�u }�(j�u }�(j�u Kj�u K�uj�u }�(j�u Kj
�u K�uuj�u }�(j�u }�(j�u K'j�u K�uj�u }�(j�u Kj�u K�uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Proj
ect/packages/lib_core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\pack
ages\lib_core\test\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htK�huKhvK�hwKubhxj�w hy]�u}�(j�u �
j�u Kj�u �&test("transitions committed → paid")�j�u }�(j�u }�(j�u Kj�u Muj�u }�(j�u Kj�u M uuj�u }�(j�u
 }�(j�u Kj�u M uj�u }�(j�u Kj�u M uuh"}�(h$�mfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_
core/test/repositories/project_repo_test.dart�h&j�w h'�cC:\Alok\Business Projects\Almira-Project\packages\lib_core\tes
t\repositories\project_repo_test.dart�h)jv uh*h,)��}�(h/jv htM huKhvMhwKubhxj�w hy]�u}�(j�u �j�u Kj�u �<t
est("Triple Zero invariant re-verified at paid transition")�j�u }�(j�u }�(j�u Kj�u Muj�u }�(j�u Kj�u M
.serena\cache\dart\raw_document_symbols.pkl:3141:deprecated���detail��(this.code, this.message)��kind�K	
�name��ProjectRepoException��range�}�(�end�}�(�	character�K6�line�K2u�start�}�(j^i  Kj_i  K2uu�selectionRange�}
�(j\i  }�(j^i  Kj_i  K2uj`i  }�(j^i  Kj_i  K2uuu}�(jTi  �jWi  KjXi  �code�jZi  }�(j\i  }�(j^i  Kj_i  K3uj`i  }�(j^
i  Kj_i  K3uujbi  }�(j\i  }�(j^i  Kj_i  K3uj`i  }�(j^i  Kj_i  K3uuu}�(jTi  �jWi  KjXi  �message�jZi  }�(j\i  }�(j^
i  Kj_i  K4uj`i  }�(j^i  Kj_i  K4uujbi  }�(j\i  }�(j^i  Kj_i  K4uj`i  }�(j^i  Kj_i  K4uuu}�(jTi  �jUi  �()�jWi  K
jXi  �toString�jZi  }�(j\i  }�(j^i  K?j_i  K6uj`i  }�(j^i  Kj_i  K6uujbi  }�(j\i  }�(j^i  Kj_i  K6uj`i  }�(j^i  K	j_
i  K6uuuejTi  �jWi  KjXi  �ProjectRepoException�jZi  }�(j\i  }�(j^i  Kj_i  K7uj`i  }�(j^i  K j_i  K1uujbi  }�(j\i  }
�(j^i  Kj_i  K1uj`i  }�(j^i  Kj_i  K1uuu}�(jQi  ]�(}�(jTi  �jUi  �h({required FirebaseFirestore firestore, required 
ShopIdProvider shopIdProvider, ReadBudgetMeter? meter})�jWi  K	
jXi  �ProjectRepo�jZi  }�(j\i  }�(j^i  Kj_i  KEuj`i  }�(j^i  Kj_i  K?uujbi  }�(j\i  }�(j^i  K
.serena\cache\dart\raw_document_symbols.pkl:3143:_firestore�jZi  }�(j\i  }�(j^i  K$j_i  KGuj`i  }�(j^i  Kj_i  KGuujbi 
 }�(j\i  }�(j^i  K$j_i  KGuj`i  }�(j^i  Kj_i  KGuuu}�(jTi  �jWi  KjXi  �_shopIdProvider�jZi  }�(j\i  }�(j^i  K&j_i  
KHuj`i  }�(j^i  Kj_i  KHuujbi  }�(j\i  }�(j^i  K&j_i  KHuj`i  }�(j^i  Kj_i  KHuuu}�(jTi  �jWi  KjXi  �_meter�jZi  }
�(j\i  }�(j^i  Kj_i  KIuj`i  }�(j^i  Kj_i  KIuujbi  }�(j\i  }�(j^i  Kj_i  KIuj`i  }�(j^i  Kj_i  KIuuu}�(jTi  �jWi  
KjXi  �_log�jZi  }�(j\i  }�(j^i  K2j_i  KJuj`i  }�(j^i  Kj_i  KJuujbi  }�(j\i  }�(j^i  Kj_i  KJuj`i  }�(j^i  Kj_i 
 KJuuu}�(jTi  �jUi  �()�jWi  KjXi  �_projectsCollection�jZi  }�(j\i  }�(j^i  K"j_i  KPuj`i  }�(j^i  Kj_i  KLuujbi  
}�(j\i  }�(j^i  K?j_i  KLuj`i  }�(j^i  K,j_i  KLuuu}�(jTi  �jUi  �(String projectId)�jWi  KjXi  �getById�jZi  }�(j\i
  }�(j^i  Kj_i  K[uj`i  }�(j^i  Kj_i  KSuujbi  }�(j\i  }�(j^i  Kj_i  KSuj`i  }�(j^i  Kj_i  KSuuu}�(jTi  �jUi  �(St
ring projectId)�jWi  KjXi  �	watchById�jZi  }�(j\i  }�(j^i  K	
j_i  Keuj`i  }�(j^i  Kj_i  K^uujbi  }�(j\i  }�(j^i  Kj_i  K^uj`i  }�(j^i  Kj_i  K^uuu}�(jTi  �jUi  �.(String 
projectId, ProjectCustomerPatch patch)�jWi  KjXi  �applyCustomerPatch�jZi  }�(j\i  }�(j^i  Kj_i  Kzuj`i  }�(j^i  Kj
_i  Kluujbi  }�(j\i  }�(j^i  K!j_i  Kluj`i  }�(j^i  Kj_i  Kluuu}�(jTi  �jUi  �.(String projectId, 
ProjectOperatorPatch patch)�jWi  KjXi  �applyOperatorPatch�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K}uujbi
  }�(j\i  }�(j^i  K!j_i  K}uj`i  }�(j^i  Kj_i  K}uuu}�(jTi  �jUi  �,(String projectId, ProjectSystemPatch patch)�jWi  
KjXi  �applySystemPatch�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�
(j^i  Kj_i  K�uuu}�(jTi  �jUi  �1(String projectId, ProjectCustomerCodPatch patch)�jWi  KjXi  �applyCustomerCodPatch
�jZi  }�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  K$j_i  K�uj`i  }�(j^i  Kj_i  K�uuu}�(jTi 
 �jUi  �:(String projectId, ProjectCustomerBankTransferPatch patch)�jWi  KjXi  �applyCustomerBankTransferPatch�jZi  }
�(j\i  }�(j^i  Kj_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  K-j_i  K�uj`i  }�(j^i  Kj_i  K�uuu}�(jTi  �jUi  
�5(String projectId, ProjectCustomerPaymentPatch patch)�jWi  KjXi  �applyCustomerPaymentPatch�jZi  }�(j\i  }�(j^i  K
j_i  K�uj`i  }�(j^i  Kj_i  K�uujbi  }�(j\i  }�(j^i  K(j_i  K�uj`i  }�(j^i  Kj_i  K�uuu}�(jTi  �jUi  �4(String 
projectId, ProjectCustomerCommitPatch patch)�jWi  KjXi  �applyCustomerCommitPatch�jZi  }�(j\i  }�(j^i  Kj_i  M?uj`i
  }�(j^i  Kj_i  Muujbi  }�(j\i  }�(j^i  K'j_i  Muj`i  }�(j^i  Kj_i  Muuu}�(jTi  �jUi  �4(String projectId, 
ProjectCustomerCancelPatch patch)�jWi  KjXi  �applyCustomerCancelPatch�jZi  }�(j\i  }�(j^i  Kj_i  Mguj`i  }�(j^i  K
j_i  MMuujbi  }�(j\i  }�(j^i  K'j_i  MMuj`i  }�(j^i  Kj_i  MMuuuejTi  �jWi  KjXi  �ProjectRepo�jZi  }�(j\i  }�(j
^i  Kj_i  Mhuj`i  }�(j^i  K j_i  K>uujbi  }�(j\i  }�(j^i  Kj_i  K>uj`i  }�(j^i  Kj_i  K>uuue���5packages\lib_core\l
ib\src\repositories\shop_repo.dart�� 53aecb033f61c29b39290a4ce1e2df43�]�(}�(�children�]�(}�(�
.serena\cache\dart\raw_document_symbols.pkl:3440:jk|  M&ujl|  }�(jj|  Kjk|  M&uuuajb|  �jc|  Kjd|  �5group("Project
Repo enforces partition at write 
time")�jf|  }�(jh|  }�(jj|  Kjk|  MJujl|  }�(jj|  Kjk|  Muujn|  }�(jh|  }�(jj|  K	
jk|  Mujl|  }�(jj|  Kjk|  Muuuejb|  �jc|  Kjd|  �4group("Cross-tenant integrity — SHAPE invariants")�jf|  }�(jh| 
 }�(jj|  Kjk|  MKujl|  }�(jj|  Kjk|  K&uujn|  }�(jh|  }�(jj|  Kjk|  K&ujl|  }�(jj|  Kjk|  K&uuuajb|  ��detail��(
)�jc|  Kjd|  �main�jf|  }�(jh|  }�(jj|  Kjk|  MLujl|  }�(jj|  K jk|  K%uujn|  }�(jh|  }�(jj|  K	
jk|  K%ujl|  }�(jj|  Kjk|  K%uuu}�(jb|  �jM}  �2({ShopLifecycle lifecycle = ShopLifecycle.active})�jc|  Kjd|  �_mini
malShop�jf|  }�(jh|  }�(jj|  Kjk|  M^ujl|  }�(jj|  K jk|  MRuujn|  }�(jh|  }�(jj|  Kjk|  MRujl|  }�(jj|  Kjk|  MR
uuu}�(jb|  �jM}  �()�jc|  Kjd|  �_minimalProject�jf|  }�(jh|  }�(jj|  Kjk|  Mgujl|  }�(jj|  K jk|  M`uujn|  }�(j
h|  }�(jj|  Kjk|  M`ujl|  }�(jj|  Kjk|  M`uuue���_packages\lib_core\test\fails_to_compile\customer_app_constructs_c
hat_thread_operator_patch.dart�� 090b940120ca09732e2df14f86252c14�]�}�(�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26821:�=����7�Qƣl�ჾ�3�� ��3 � � 
��6g3wnr7aivhxxcljzng33padheix%Y���Q�����k�U�ix%Y���Q�����k�U �com.android.build.gradle.internal.tasks.PerModuleR
eportDependenciesTask_Decorated�d=Hx={��QU�p �com.android.build.gradle.internal.tasks.PerModuleReportDependencies
Task_Decorated�d=Hx={��QU�pe�moduleName�base�projectRepositories.$0 �com.android.build.gradle.internal.tasks.Per
ModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepositories.$0.name�Google�proj
ectRepositories.$0.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26822:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$1 �com.android.
build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRe
positories.$1.name�MavenRepo�projectRepositories.$1.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26823:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$10 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$10.name�MavenRepo5�projectRepositories.$10.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26824:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$11 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$11.name�Google6�projectRepositories.$11.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26825:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$12 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$12.name�MavenRepo6�projectRepositories.$12.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26826:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$13 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$13.name�Google7�projectRepositories.$13.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26827:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$14 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$14.name�MavenRepo7�projectRepositories.$14.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26828:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$15 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$15.name�Google8�projectRepositories.$15.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26829:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$16 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$16.name�MavenRepo8�projectRepositories.$16.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26830:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$17 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$17.name�Google9�projectRepositories.$17.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26831:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$18 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$18.name�MavenRepo9�projectRepositories.$18.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26832:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$19 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$19.name�Google10�projectRepositories.$19.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26833:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$2 �com.android.
build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRe
positories.$2.name�maven�projectRepositories.$2.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26834:�@Y�D��u�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt 2https://storage.googleapis.com/download.flutter.iox�projectRepositories.$20 �c
om.android.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�
p�projectRepositories.$20.name�MavenRepo10�projectRepositories.$20.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26835:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$21 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$21.name�Google11�projectRepositories.$21.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26836:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$22 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$22.name�MavenRepo11�projectRepositories.$22.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26837:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$23 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$23.name�Google12�projectRepositories.$23.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26838:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$24 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$24.name�MavenRepo12�projectRepositories.$24.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26839:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$25 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$25.name�Google13�projectRepositories.$25.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26840:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$26 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$26.name�MavenRepo13�projectRepositories.$26.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26841:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$27 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$27.name�Google14�projectRepositories.$27.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26842:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$28 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$28.name�MavenRepo14�projectRepositories.$28.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26843:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$29 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$29.name�Google15�projectRepositories.$29.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26844:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$3 �com.android.
build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRe
positories.$3.name�Google2�projectRepositories.$3.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26845:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$30 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$30.name�MavenRepo15�projectRepositories.$30.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26846:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$31 �com.android.bu
ild.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepo
sitories.$31.name�Google16�projectRepositories.$31.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26847:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$32 �com.android
.build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectR
epositories.$32.name�MavenRepo16�projectRepositories.$32.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26848:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$4 �com.android.bui
ld.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepos
itories.$4.name�MavenRepo2�projectRepositories.$4.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26849:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$5 �com.android.bui
ld.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepos
itories.$5.name�Google3�projectRepositories.$5.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26850:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$6 �com.android.
build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRe
positories.$6.name�MavenRepo3�projectRepositories.$6.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26851:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$7 �com.android.bui
ld.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepos
itories.$7.name�Google4�projectRepositories.$7.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26852:�@Y�D��k�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt (https://dl.google.com/dl/android/maven2/x�projectRepositories.$8 �com.android.
build.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRe
positories.$8.name�MavenRepo4�projectRepositories.$8.url<+�
apps\customer_app\android\.gradle\8.12\executionHistory\executionHistory.bin:26853:�@Y�D��h�� sr java.net.URI�x.C�I
� L stringt Ljava/lang/String;xpt %https://repo.maven.apache.org/maven2/x�projectRepositories.$9 �com.android.bui
ld.gradle.internal.tasks.PerModuleReportDependenciesTask$InternalRepositoryMetadata$Maven�d=Hx={��QU�p�projectRepos
itories.$9.name�Google5�projectRepositories.$9.url<+�
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:96862:  /// Execute the Firestore 
commit transaction via ProjectRepo.
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:96875:    final projectRepo = 
ProjectRepo(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:96881:      await 
projectRepo.applyCustomerCommitPatch(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:96894:        committed = await 
projectRepo.getById(_projectId);
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:96906:    } on ProjectRepoException 
catch (e) {
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:97918:    final projectRepo = 
ProjectRepo(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:97923:    await 
projectRepo.applyCustomerCancelPatch(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98645:    final projectRepo = 
ProjectRepo(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98649:    final project = await 
projectRepo.getById(arg);
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98720:    final projectRepo = 
ProjectRepo(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98726:      await 
projectRepo.applyCustomerCodPatch(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98730:      final updated = await 
projectRepo.getById(_projectId);
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98736:    } on ProjectRepoException 
catch (e) {
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98761:    final projectRepo = 
ProjectRepo(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98767:      await 
projectRepo.applyCustomerBankTransferPatch(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98771:      final updated = await 
projectRepo.getById(_projectId);
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98777:    } on ProjectRepoException 
catch (e) {
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98802:    final projectRepo = 
ProjectRepo(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98808:      await 
projectRepo.applyCustomerPaymentPatch(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98814:      final paid = await 
projectRepo.getById(_projectId);
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:98822:    } on ProjectRepoException 
catch (e) {
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:101326:� �� �� �)� �3� �>� �K� �X� �b�
 �s� ��� ��� ��� ��� ��� ��� ��� ��� ��� �� �� �E� �V� �`� �v� ��� ��� ��� ��� ��� ��� �� �� �"� �2� �E� �P� �h� �o
� ��� ��� ��� ��� ��� ��� ��� �CustomerAppkey$creationLocationd_0dea112b090073317d4buildcontextref[APP] 
CustomerApp.build() calledwrapWidthrouterwatch[APP] routerProvider watchedonboarding[APP] onboardingProvider watched — 
isLoading=isLoading, hasError=, 
hasValue=hasValueisElderisLargeTextelderTierActivethemeDatadata_buildThemethemeTokenstitleSunil Trading CompanydebugSho
wCheckedModeBannertheme_buildDefaultThemethemeAnimationDurationrouterConfigtokensisElderTierextuseMaterial3colorSchemes
eedColorprimaryColorHexreplaceFirst#radix|4278190080extensionsdefaultExt_curatedShortlistRepoProviderfirestoreshopIdPro
viderread_inventorySkuRepoProvidercuratedShortlistsPreviewProviderreposhortlistslistAllmapsoccasionTagoccasionoccasionL
abeltitleDevanagariskuCountskuIdsInOrderlengthtoListgrowablecuratedShortlistByOccasionProvidercallallShortlistscastfirs
tWhereorElsedependenciesnameshortlistSkusProvidershortlistfutureskuReposkusgetByIdsskuMap:sync-for-iteratoriteratormove
Nextcurrent[]=skuIdwhereidcontainsKey[]allActiveSkusProvideractiveisActiveinStocksortabbasePricecompareToskuByIdProvide
rwatchByIdChatStatemessagespendingMessageIdsthreadisLoadingOlderhasOlderMessagescopyWithChatController_log_messagesSub_
acceptingProposal_projectIdargonDisposecancelshopIdauthProviderusercurrentUserthreadRefcollectionshopsdocchatThreadsthr
eadSnapgetexiststhreadIdthreadDataprojectIdcustomerUiduidcustomerDisplayNamedisplayNameparticipantUidscreatedAtunreadCo
untForCustomerunreadCountForShopkeepersetchatThreadRepoapplyParticipantPatch_startMessageListenerinitialMessages_fetchM
essages>=sendTexttextstatemessageId_nowoptimisticMessageauthorUidauthorRoletypesentAttextBodyaddcustomerreadByUidsupdat
ednewPendingremoveacceptPriceProposalproposalMsgmisPriceProposalproposedPricetargetLineItemIdlineItemIdprojectRefprojec
tslineItemNotFoundrunTransactiontxnsnapcurrentStatedraftnegotiatingrawItemslineItemsupdatedItemsskuNametotalAmountlineI
temFoundrawitemfinalPriceeffectivePricetoIntunitPriceInrqtyquantity+*warningacceptPriceProposal: lineItemId= not found 
in project= — abortingupdateupdatedAtsysMsgRefsystem₹ पर  पक्का हुआmaxAttemptstimeoutacceptPriceProposal: surfacing 
lineItemNotFound to UIlineItemNotFound:invalidateinfoprice proposal accepted: messageId=eacceptPriceProposal failed: lo
gloadOlderMessagesoldestMessageisNotEmptyfirstqueryorderBydescendinglimitstartAftertoIso8601StringolderMessagesdocsmerg
edaddAlllimitToLastsnapshotsincludeMetadataChangessourcelistenanyrmcontainsconfirmedIdstoSetpendingMessagescancelOnErro
ronDoneonErrorchatControllerProviderfamilyCustomerChatScreenstringscreateState_CustomerChatScreenState_hasMarkedReadcha
tAsyncwidgetbackgroundColorshopBackgroundbodychildopsAppNotAuthorizedstylebodyDevaorderSuffixsubstring-toUpperCasethrea
dTitlechatThreadTitleWithOrderloadingappBarshopSurfaceiconThemecolorshopPrimaryshopAccenterrorerrchatStateaddPostFrameC
allbackmarkThreadAsReadcurrentUiddebugLabeldeliveryStatusesmsgdraftStateproposalMetadatalineItemliisAcceptedoriginalPri
cecurrentUserUidonSendTextnotifieronLoadOlderonBackonAcceptProposalReadTrackingControllerbatchbatchCount>commitreadTrac
kingProviderreadStatusLabelothersisEmptyreadStatusSeenreadStatusSeenByCountOnboardingStatelocaleCodeshopOnboardingContr
oller[ONBOARDING] build() ENTERED[ONBOARDING] authProvider OK[ONBOARDING] shopId=existing[ONBOARDING] 
currentUser=nullsignInAnonymousReading shop doc...shopDocactiveFromDayshopLifecycleChangedAtdpdpRetentionUntilShop doc 
read failed: Reading theme doc...themeDocTheme doc read failed: Firestore reads done, getting 
SharedPreferences...prefsSharedPreferences loaded, resolving locale...remoteConfiguserOverridegetStringOnboarding 
complete — locale=, shop=toggleLocalenewCodehiennewStringssetStringrefreshTheme_fallbackShopbrandNamebrandNameEnglishbr
andNameDevanagariownerUidmarketmarketArea_normalizeTimestampvaluetoDateonboardingControllerProvider_localePrefsKeySplas
hScreen_SplashScreenState_controller_fadeAnimation_scaleAnimationinitStatevsyncdurationcurvedparentcurvebeginendanimate
forwardfromdisposeopacityscalemainAxisAlignmentchildrenwidthheightdecorationshapegradientborder__SplashScreenState&Stat
e&SingleTickerProviderStateMixin_ticker_tickerModeNotifier was disposed with an active Ticker.runtimeType created a 
Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was 
still active. The Ticker must be disposed before calling super.dispose().describeForErrorThe offending ticker 
wasremoveListener_updateTickercreateTickeronTick is a SingleTickerProviderStateMixin but multiple tickers were 
created.A SingleTickerProviderStateMixin can only be used as a TickerProvider once.created by _updateTickerModeNotifier
activatemutednewNotifieraddListenerdebugFillPropertiespropertiestickerDescription#0#0#0#3#0#3#isSet#0#1#0#1#isSet#0#5#0
#5#isSet#0#7#0#7#isSetactive but mutedinactive and mutedinactivetickerdescriptionshowSeparatordefaultValuepwauthProvide
rInstanceProvider_TimelineEntrylabeltimestampisCurrentOrderDetailScreenprojectAsyncforegroundColorshopTextOnPrimaryorde
rsTitleh2DevafontSizebackgrounddecorationColordecorationStyledecorationThicknessfontFamilyfontFamilyFallbackfontFeature
sfontStylefontVariationsfontWeightforegroundinheritleadingDistributionletterSpacinglocaleoverflowpackageshadowstextBase
linewordSpacingprojectemptyOrdersList_buildDetailshortIdpaddingcrossAxisAlignmentborderRadiusboxShadowmonoNumeralshopTe
xtPrimaryorderItemCount · #fontFamilyEnglishBodyshopTextSecondaryorderStatusLabel_buildTimelineonPressed_generateAndSha
reInvoiceiconorderDownloadReceiptsidetextStylelineItemsHeader_buildLineItemsentries_buildTimelineEntriesi<entryisFirsti
sLastcommittedAttimelineCommittedpaidAtudhaarLedgerIdtimelineUdhaarStartedtimelinePaidtimelineBankTransferPendingdelive
redAttimelineDeliveringtimelineDeliveredclosedAttimelineClosedtimelineCancelledtimelineDraftshopDivider×mountedshowSnac
kBarcontentreceiptGeneratingsnackBarAnimationStyledevaDisplaydevaBodydevaBodyItalicmonotemplatedevaDisplayFontdevaBodyF
ontdevaBodyFontItalicmonoFontcontaineronboardingStatecustomerNamereceiptCustomerFallbackpayloadshopTokenspdfBytesgenera
tetempDirdatefileNamefilepath/writeAsBytesflushmodesubjectreceiptShareSubjectreceiptGenerationErrorshade700_TimelineRow
activeColortextColorshopTextMuted_formatDatehouramPmPMAMminminutetoStringpadLeft0day monthNamemonthyear, :customerProje
ctDetailProviderprojectCustomerUidlastMessageAtOrderListScreenprojectsAsyncnoOrdersYettextAlignonRefreshitemCountsepara
torBuilder__itemBuilderctx_OrderCardstateLabelonTap/orders/withValuesalphabluecolorSpacegreenredcaptionDevaâ‚¹lastMessa
gePreviewmaxLines_stateLabelstateBadgeDraftstateBadgeNegotiatingstateBadgeCommittedstateBadgePaidstateBadgeDeliveringst
ateBadgeAwaitingVerificationstateBadgeClosedstateBadgeCancelledcustomerProjectsProviderisEqualToarrayContainsarrayConta
insAnyisGreaterThanisGreaterThanOrEqualToisLessThanisLessThanOrEqualToisNotEqualToisNullwhereInwhereNotInisElderTierPro
viderpersonaStateLargeTextNotifier_loadgetBoollarge_text_enabledtogglesetBoolLargeTextTogglesizelargeTextToggleLabelonC
hangedlargeTextProviderPersonamemummyJipapaJibhabhidadichachaJiothervalues#index#name_enumToStringPersona._namePersonaS
tatepersonacustomLabeldisplayLabelPersonaNotifierindexgetIntpersona_indexpersona_custom_labelsetPersonasetIntcurrent_sh
op_idcurrent_user_uiddecision_circlescurrentActivePersonapersonaDisplayLabelmergePersonaToggleButtonguestModeEnabledgue
st_mode_enabled_showPersonaSheetmainAxisSizecustomLabelControllerbuildersetSheetStatepersonaSheetTitlespacingrunSpacing
pisSelectedselectedselectedColoronSelectedpopcontrollermaxLengthhintTextpersonaCustomLabelHinthintStyleonSubmittedtrimt
henPersonaAppBarIndicatorpersonaProviderCommitFlowStageidleenteringPhoneawaitingOtpcommittingcommittedCommitFlowStage.C
ommitFlowStatestageverificationIdphoneE164errorMessagecommittedProjectCommitController_cooldownTimer_otpCooldownSeconds
otpCooldownSecondsstartCommitneedsOtpisAnonymous_executeCommitcustomerPhonephoneNumbersendOtpresultrequestPhoneVerifica
tion_startCooldownOTP send failed: 
verifyOtpAndCommitotpCodecustomerRepocoordinatorupgradeAnonymousToPhonelogEventparameterscallOptionsOTP verify failed: 
projectRepoapplyCustomerCommitPatchgetByIdpost-commit read failed (commit succeeded): project committed: commit 
transaction failed: messagecommit failed (network/unknown): unknownretrytimer<=_mapAuthErrorcodeotpInvalidCodeotpCodeEx
piredinvalidPhoneNumbernetworkquotaExhaustedcommitControllerProviderCommitScreen_CommitScreenState_phoneController_otpC
ontroller_phoneFormKey_otpFormKeycommitAsyncdraftAsynccommitButtonPakkaelevationscrolledUnderElevationflowState_buildOr
derSummary_buildPhoneInput_buildOtpInput_buildCommitting_buildConfirmation_buildErroremptyDraftListitemstotal × ₹_build
CommitBartoporderTotalLabeltapTargetMinshopCommitfontFamilyDevanagariBodyotpPromptBhaiyaNeedsItkeyboardTypeautovalidate
ModevalidatordigitsreplaceAll[^0-9]validationRequirednormalizedstartsWith91labelTextphoneInputLabellabelStyleprefixText
+91 prefixStylefocusedBorderborderSidecooldownisCoolingDownvalidate+91disabledBackgroundColorwithOpacitydisabledForegro
undColorotpResendCountdownotpSendButtonotpCodeLabelcounterTextotpVerifyButtonwatchedStatetweensemanticLabelOrder 
confirmedcommitSuccessTitle/project//paymentproceedToPaymenterrorTextcommitFailedErrorDraftStateDraftController[DRAFT] 
querying drafts for uid=, shopId=[DRAFT] query succeeded, docs=st[DRAFT] query FAILED: [DRAFT] stack: addSkuskualreadyE
xistsnewItemnameDevanagari_createDraftProject_updateDraftLineItemsremoveLineItem_deleteProjectupdateQuantitynewQuantity
notesundoRemoveLineItemcancelDraftapplyCustomerCancelPatchfoldsumlineTotalInrprojectDatacustomerIdamountReceivedByShopl
ineItemsCounttoJsondcEnabledprimaryCustomerUidparticipantssessionIdpersonaLabelमैंlastSeenAtdelete_generateIddraftContr
ollerProviderDraftListScreenonBrowseonTalkToBhaiyaonCommitmyListTitle_buildEmptyState_buildItemsList_computeTotalskuAdd
ToListdirectionalignmentRemove itemonDismissedremovedItemdraftItemRemovedactiondraftUndoRemoveonRemoveonQuantityChanged
confirmeddraftQtyHighTitledraftQtyHighBodyactionsdraftQtyHighCanceldraftQtyHighConfirm_buildBottomBardraftTotalLabelsku
TalkToBhaiya_DraftLineItemTileDecrease quantityIncrease quantityconstraintsminWidthminHeight_QuantityButtonPaymentFlowS
tagelaunchingawaitingReturnrecordingpaidPaymentFlowStage.PaymentFlowStatePaymentControllerlaunchUpiPaymentshopVpashopNa
meupiUrilaunching UPI intent: canLaunchnoUpiAppUPI launch failed: launchFailedselectCodapplyCustomerCodPatchCOD 
selected: COD selection failed: COD failed (network/unknown): selectBankTransferapplyCustomerBankTransferPatchbank 
transfer reported: bank transfer failed: bank transfer failed (network/unknown): 
confirmPaymentcustomerVpaapplyCustomerPaymentPatchpayment recorded: payment recording failed: payment failed 
(network/unknown): paymentControllerProviderPaymentScreenpaymentAsyncupiPayButton_buildPaymentOptions_buildLoading_buil
dAwaitingReturn_buildSuccessupiVpa_showOtherMethodspaymentOtherMethodsPayment 
processingpaymentProcessingpaymentSuccessPakkaPayment 
successfulpaymentSuccessViewOrder/landingpaymentSuccessBackHomenoUpiAppFoundpaymentFailedPayment errorsheetContextcodOp
tion_showCodConfirmationhasBankDetailsbankTransferOption_showBankDetailsdialogContextcodConfirmNotecodConfirmButtonisSc
rollControlledbankAccountNumberLabelbankAccountNumberbankIfscLabelbankIfscbankAccountHolderLabelbankAccountHolderNameba
nkBranchLabelbankBranchUPIbankTransferMarkPaid_OtherMethodTile_BankDetailRowonLongPressCopiedDeactivationBannershopLife
cycleonFaqTaponExportTapretentionDaysdifferenceinDaysclampbannerTextshopPurgeScheduledBannershopDeactivatingBannerbotto
mshopDeactivationFaqTitledataExportCtaDeactivationFaqScreen_faqItemदुकान क्यों बंद हो रही है?मेरे पैसे का क्या 
होगा?मेरे ऑर्डर का क्या होगा?उधार खाता?मेरा डेटा कब तक सुरक्षित है?आपका डेटा  दिन तक सुरक्षित है। उसके बाद हटा दिया जाए
गा।questionanswerPresenceBannerpresenceStatuspresenceMessagereturnTimehasAwayVoiceNoteonPlayVoiceNoteavailableresolvedS
tringsreturnTextpresenceReturnBy_statusIcontooltippresenceListenVoiceCustomerUdhaarScreenledgersAsyncudhaarScreenTitlef
ontFamilyDevanagariDisplayledgersudhaarNoLedgersopenlisClosedclosed_buildSummaryCardudhaarOpenLedgersledger_buildLedger
CardudhaarClosedLedgersopenLedgerstotalBaakirunningBalanceudhaarTotalBaakiudhaarOpenAccountsCountudhaarOriginalAmountPr
efix: ₹recordedAmountudhaarSettledBadgeudhaarBaakiLabelpartialPaymentReferencesudhaarPartialPaymentCountreminderCountLi
fetimeudhaarRemindersSentCountledgerId_udhaarLedgerRepoProvider_customerUdhaarLedgersProviderwatchByCustomerFirebaseOpt
ionsdefaultTargetPlatformkIsWebTargetPlatformDefaultFirebaseOptionsandroidioscurrentPlatformDefaultFirebaseOptions are 
not supported for this platform.fbmainauthProviderInstanceProvider must be overridden in main.dartoptionsResolved 
shopId=firebaseAuthsetCustomKeysetUserPropertyanalyticscrashlyticsoverridesoverrideWithValueurinewShopIdshop re-bind 
requested:  (current=)stackrecordErrorfatalinformationprintDetailsreason_configureLogginglevelonRecordrecord[] 
loggerName: routerProviderinitialLocationredirectmatchedLocation/unresolved-shophasErrorisReadyisOnSplashisOnLandingrou
tesinnerRefpreviewsfeaturedProductslifecycledeactivationBanner/deactivation-faqpresenceBanneronShortlistTap/shortlist/o
nGreetingPlayautoPlayGreetingonPresenceVoiceNotepreviewShortlistshasGreetingVoiceNotegreetingVoiceNoteIdgreetingDuratio
nSecondscurrentLocaleCodeonLocaleToggleonMyListTap/draftonOrdersTap/ordersonUdhaarTap/udhaaronDeactivationFaqTaponProdu
ctTap/sku/shellRefshellOnboardingonVoiceNotepageBuilderpageKey/chat/commit/project/:id/commitpathParameters/project/:id
/payment/orders/:idretentionUntil/shortlist/:occasionTagshortlistAsyncskusAsyncemptyShortlistNotYetCuratedonSkuTap/sku/
:skuIdskuAsyncgoldenHourUrlfallbackPhotoUrlsworkingUrlgoldenHourPhotoUrlworkingLightPhotoUrlonAddToList/project/:id/cha
t_buildTransitionPagetransitionsBuilderanimationsecondaryAnimationpositiontransitionDurationfile:///C:/Alok/Business%20
Projects/Almira-Project/apps/customer_app/lib/app.dartMaterialAppsRGBfile:///C:/Alok/Business%20Projects/Almira-Project
/apps/customer_app/lib/features/chat/customer_chat_screen.dartTextCenterScaffoldAppBarCircularProgressIndicatorYugmaErr
orBannerpendingdeliveredChatScreenuser_locale_overridecentercircleयुTiro Devanagari Hindifile:///C:/Alok/Business%20Pro
jects/Almira-Project/apps/customer_app/lib/features/onboarding/splash_screen.dartContainerSizedBoxयुगम 
दुकानmaterialColumnScaleTransitionFadeTransitionTickers used by AnimationControllers should be disposed by calling 
dispose() on the AnimationController itself. Otherwise, the ticker will leak.If a State is used for multiple 
AnimationController objects, or if it is passed to other objects and those objects might use it more than one time in 
total, then instead of mixing in a SingleTickerProviderStateMixin, use a regular TickerProviderStateMixin.file:///C:/Al
ok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_detail_screen.dartstartExpandedRowdel
iveringMaterialIconsDownload receiptIconOutlinedButtonSingleChildScrollViewawaitingVerificationcancelledDividerPaddingS
nackBarIntrinsicHeightfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/orders/order_li
st_screen.dartYugmaListSkeletonListViewRefreshIndicatorSpacerellipsisInkWellfile:///C:/Alok/Business%20Projects/Almira-
Project/apps/customer_app/lib/features/pariwar/large_text_toggle.dartMuktaSwitchमम्मी जीपापा जीभाभीदादीचाचा जीकोई औरfil
e:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/pariwar/persona_toggle.dartMaterialnoneC
hoiceChipWrapsolidTextFieldStatefulBuilderNot signed inauth_phone_verifiedinvalidCodecodeExpiredfile:///C:/Alok/Busines
s%20Projects/Almira-Project/apps/customer_app/lib/features/project/commit_screen.dartstretchspaceBetweenElevatedButtonS
afeAreaonUserInteractionTextFormFieldFormBuilderTextButtonTransformTweenAnimationBuilderdecision_circle_enabledfile:///
C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/project/draft_list_screen.dartendToStartSnack
BarActionAlertDialogDismissibleIconButtonexternalApplicationfile:///C:/Alok/Business%20Projects/Almira-Project/apps/cus
tomer_app/lib/features/project/payment_screen.dartGestureDetectorpurgedfile:///C:/Alok/Business%20Projects/Almira-Proje
ct/apps/customer_app/lib/features/shop/deactivation_banner.dartpurgeScheduledसुनील भैया ने दुकान बंद करने का फ़ैसला 
किया है। यह उनका निजी फ़ैसला है।अगर आपने भुगतान किया है और ऑर्डर पूरा नहीं हुआ, तो आपका पैसा वापस आ जाएगा।चल रहे ऑर्डर 
रुक गए हैं। अगर सुनील भैया ने पहले ही बना दिया है, तो डिलीवरी होगी।आपका उधार खाता जैसा है वैसा रहेगा — रुका हुआ। कोई 
नया भुगतान नहीं माँगा जाएगा।file:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/features/shop/pres
ence_banner.dartawaybusyWithCustomeratEventfile:///C:/Alok/Business%20Projects/Almira-Project/apps/customer_app/lib/fea
tures/udhaar/customer_udhaar_screen.dartAIzaSyD9ISAvBP2PVJVSu9ggtDLeYw78gao7L_81:934939527575:android:f6700e7b887be9c29
8dcd2934939527575yugma-dukaan-devyugma-dukaan-dev.firebasestorage.appAIzaSyALRsfjo7C8QD1hODxP6YB9xrSK94mgCwk1:934939527
575:ios:b8d3e901fad2bab898dcd2com.yugmalabs.customerAppDefaultFirebaseOptions have not been configured for web - you 
can reconfigure this by running the FlutterFire CLI again.iOSmacOSDefaultFirebaseOptions have not been configured for 
macos - you can reconfigure this by running the FlutterFire CLI again.windowsDefaultFirebaseOptions have not been 
configured for windows - you can reconfigure this by running the FlutterFire CLI again.linuxDefaultFirebaseOptions 
have not been configured for linux - you can reconfigure this by running the FlutterFire CLI again.file:///C:/Alok/Busi
ness%20Projects/Almira-Project/apps/customer_app/lib/main.dartProviderScopeALLINFOfile:///C:/Alok/Business%20Projects/A
lmira-Project/apps/customer_app/lib/routes/router.dartBharosaLandingConsumerverticalmaxdownदुकान नहीं मिलीShop could 
not be resolved.
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:101327:Please re-open via the shop 
link.EB GaramondShopkeeperPresenceDockMissing route parameterShortlistScreenSkuDetailCardSlideTransitionpackage:custome
r_app/app.dart@methods@constructorspackage:customer_app/features/browse/shortlist_providers.dart@fields@getterspackage:
customer_app/features/chat/chat_controller.dart@setterspackage:customer_app/features/chat/customer_chat_screen.dartpack
age:customer_app/features/chat/read_tracking_controller.dartpackage:customer_app/features/onboarding/onboarding_control
ler.dartpackage:customer_app/features/onboarding/splash_screen.dartpackage:flutter/src/widgets/ticker_provider.dartpack
age:customer_app/features/orders/order_detail_screen.dartpackage:customer_app/features/orders/order_list_screen.dartpac
kage:customer_app/features/pariwar/elder_tier_provider.dartpackage:customer_app/features/pariwar/large_text_toggle.dart
package:customer_app/features/pariwar/persona_toggle.dartdart:corepackage:customer_app/features/project/commit_controll
er.dartpackage:customer_app/features/project/commit_screen.dartpackage:customer_app/features/project/draft_controller.d
artpackage:customer_app/features/project/draft_list_screen.dartpackage:customer_app/features/project/payment_controller
.dartpackage:customer_app/features/project/payment_screen.dartpackage:customer_app/features/shop/deactivation_banner.da
rtpackage:customer_app/features/shop/presence_banner.dartpackage:customer_app/features/udhaar/customer_udhaar_screen.da
rtpackage:customer_app/firebase_options.dartpackage:customer_app/main.dartpackage:customer_app/routes/router.dartpackag
e:flutter/material.dartpackage:flutter_riverpod/flutter_riverpod.dartpackage:lib_core/lib_core.dartpackage:flutter_rive
rpod/src/consumer.dartConsumerWidgetpackage:flutter/src/foundation/key.dartKeypackage:flutter/src/widgets/widget_inspec
tor.dart_LocationObjectpackage:flutter/src/widgets/framework.dartBuildContextWidgetRefWidgetpackage:flutter/src/foundat
ion/print.dartdebugPrintStringintpackage:go_router/src/router.dartGoRouterpackage:riverpod/src/framework.dartProviderLi
stenablepackage:riverpod/src/common.dartAsyncValueboolAsyncValueX|get#hasErrorpackage:flutter/src/material/theme_data.d
artThemeDataAsyncValueX|whenOrNullpackage:lib_core/src/theme/shop_theme_tokens.dartShopThemeTokenspackage:flutter/src/m
aterial/app.dartDurationpackage:lib_core/src/theme/yugma_theme_extension.dartYugmaThemeExtension@factoriesfromTokenspac
kage:flutter/src/material/color_scheme.dartColorSchemefromSeeddart:uiColorparse_ShopThemeTokens&Object&_$ShopThemeToken
sPattern_GrowableList_literal1ThemeExtensionsunilTradingCompanyDefaultpackage:cloud_firestore/cloud_firestore.dartpacka
ge:riverpod/src/provider.dartProviderpackage:lib_core/src/repositories/curated_shortlist_repo.dartCuratedShortlistRepoP
roviderRefFirebaseFirestoreinstancepackage:lib_core/src/shop_id_provider.dartShopIdProvidershopIdProviderProviderRefpac
kage:lib_core/src/repositories/inventory_sku_repo.dartInventorySkuRepopackage:riverpod/src/future_provider.dartFuturePr
oviderListpackage:lib_core/src/components/bharosa_landing/bharosa_landing.dartCuratedShortlistPreviewFutureProviderRefd
art:asyncFuturepackage:lib_core/src/models/curated_shortlist.dartCuratedShortlistEnumName|get#nameShortlistOccasion_Cur
atedShortlist&Object&_$CuratedShortlistIterableFutureProviderFamilypackage:riverpod/src/builders.dartFutureProviderFami
lyBuilder==ProviderOrFamilypackage:lib_core/src/models/inventory_sku.dartInventorySkuFamilyBaseAlwaysAliveRefreshableMa
pIterator_InventorySku&Object&_$InventorySkunumpackage:riverpod/src/stream_provider.dartStreamProviderFamilyStreamProvi
derFamilyBuilderStreamProviderRefStreampackage:logging/logging.dartpackage:lib_core/src/models/message.dartMessageSetpa
ckage:lib_core/src/models/chat_thread.dartChatThreadpackage:riverpod/src/async_notifier.dartAutoDisposeFamilyAsyncNotif
ierpackage:logging/src/logger.dartLoggerStreamSubscriptionQuerySnapshotAutoDisposeAsyncNotifierProviderRefBuildlessAuto
DisposeAsyncNotifierpackage:lib_core/src/adapters/auth_provider.dartAuthProviderAppUserDocumentReferenceCollectionRefer
enceDocumentSnapshotpackage:cloud_firestore_platform_interface/src/get_options.dartGetOptionsfromJsondart:collectionLin
kedHashMapofFieldValueserverTimestamppackage:cloud_firestore_platform_interface/src/set_options.dartSetOptions_$ChatThr
eadImplDateTimepackage:lib_core/src/repositories/chat_thread_repo.dartChatThreadRepopackage:lib_core/src/models/chat_th
read_patch.dart_$ChatThreadParticipantPatchImplChatThreadParticipantPatchAsyncValueX|get#valueOrNullAsyncNotifierBase_$
MessageImplMessageAuthorRoleMessageTypeAsyncDataLinkedHashSetIterableExtensions|get#firstOrNull_Message&Object&_$Messag
eTransactionStackTracepackage:lib_core/src/utils/format_inr.dartformatInrExceptionpackage:lib_core/src/observability/ob
servability.dartObservabilitypackage:firebase_crashlytics/firebase_crashlytics.dartFirebaseCrashlyticsQueryQueryDocumen
tSnapshotpackage:cloud_firestore_platform_interface/src/pigeon/messages.pigeon.dartListenSourceFunctionAutoDisposeAsync
NotifierProviderFamilyAutoDisposeAsyncNotifierProviderBuilderAutoDisposeAsyncNotifierProviderFamilyBuilderpackage:go_ro
uter/go_router.dartConsumerStatefulWidgetpackage:lib_core/src/locale/strings_base.dartAppStringsConsumerStateYugmaTheme
Context|get#yugmaThemeStateAutoDisposeFamilyAsyncNotifierProviderImplAutoDisposeNotifierFamilyBasepackage:flutter/src/m
aterial/scaffold.dartpackage:flutter/src/widgets/basic.dartpackage:flutter/src/widgets/text.dartpackage:flutter/src/pai
nting/text_style.dartTextStyleAsyncValueX|whenpackage:flutter/src/material/app_bar.dartpackage:flutter/src/widgets/icon
_theme_data.dartIconThemeDatapackage:flutter/src/material/progress_indicator.dartpackage:lib_core/src/components/yugma_
error_banner.dartpackage:lib_core/src/components/chat/chat_screen.dartpackage:flutter/src/widgets/binding.dartWidgetsBi
ndingpackage:flutter/src/scheduler/binding.dartSchedulerBindingpackage:lib_core/src/components/chat/chat_bubble.dartMes
sageDeliveryStatusProposalDisplayMetadatapackage:lib_core/src/models/line_item.dartLineItem_LineItem&Object&_$LineItemR
efreshablepackage:go_router/src/misc/extensions.dartGoRouterHelper|popWriteBatcharrayUnionpackage:lib_core/src/locale/s
trings_hi.dartAppStringsHipackage:flutter/foundation.dartpackage:firebase_remote_config/firebase_remote_config.dartpack
age:shared_preferences/shared_preferences.dartpackage:lib_core/src/models/shop.dartShopAsyncNotifierAsyncNotifierProvid
erRefBuildlessAsyncNotifierpackage:shared_preferences/src/shared_preferences_legacy.dartSharedPreferencesgetInstanceFir
ebaseRemoteConfigpackage:lib_core/src/locale/locale_resolver.dartLocaleResolverresolve_Shop&Object&_$ShopforCodefallbac
kForShopId_$ShopImplpackage:cloud_firestore_platform_interface/src/timestamp.dartTimestampAsyncNotifierProviderImplStat
efulWidgetpackage:flutter/src/animation/animation_controller.dartAnimationControllerpackage:flutter/src/animation/anima
tion.dartAnimationdoublepackage:flutter/src/animation/animations.dartCurvedAnimationpackage:flutter/src/animation/curve
s.dartCubicpackage:flutter/src/animation/tween.dartTweenAnimatablepackage:flutter/src/scheduler/ticker.dartTickerFuture
package:flutter/src/widgets/transitions.dartpackage:flutter/src/rendering/flex.dartMainAxisAlignment_literal5package:fl
utter/src/widgets/container.dartpackage:flutter/src/painting/box_decoration.dartBoxDecorationpackage:flutter/src/painti
ng/box_border.dartBoxShapepackage:flutter/src/painting/gradient.dartLinearGradientBorderallSingleTickerProviderStateMix
inTickerpackage:flutter/src/foundation/change_notifier.dartValueListenablepackage:flutter/src/foundation/assertions.dar
tFlutterErrorfromParts_literal4package:flutter/src/foundation/diagnostics.dartDiagnosticsNodeErrorSummaryErrorDescripti
onTypeErrorHintListenable_literal3describeIdentityTickerModegetNotifierDiagnosticPropertiesBuilderDiagnosticsPropertyda
rt:iopackage:path_provider/path_provider.dartpackage:pdf/widgets.dartpackage:share_plus/share_plus.dartpackage:lib_core
/src/models/project.dartProjectAutoDisposeStreamProviderFamilyAutoDisposeStreamProviderAutoDisposeFamilyBasePaintTextDe
corationTextDecorationStyleFontFeatureFontStyleFontVariationFontWeightTextLeadingDistributionLocalepackage:flutter/src/
painting/text_painter.dartTextOverflowShadowTextBaseline_Project&Object&_$Projectpackage:flutter/src/widgets/single_chi
ld_scroll_view.dartpackage:flutter/src/painting/edge_insets.dartEdgeInsetsCrossAxisAlignmentpackage:flutter/src/paintin
g/border_radius.dartBorderRadiuscircularpackage:lib_core/src/theme/tokens.dartYugmaShadowscardProjectState_literal2pack
age:flutter/src/material/outlined_button.dartpackage:flutter/src/widgets/icon.dartstyleFrompackage:flutter/src/painting
/borders.dartBorderSidepackage:flutter/src/material/divider.dartScaffoldMessengerpackage:flutter/src/material/snack_bar
.dartpackage:flutter/src/animation/animation_style.dartAnimationStyleScaffoldFeatureControllerSnackBarClosedReasonScaff
oldMessengerStatepackage:pdf/src/widgets/font.dartFonthelveticahelveticaObliquecourierpackage:lib_core/src/invoice/invo
ice_template.dartInvoiceTemplateProviderContainerpackage:flutter_riverpod/src/framework.dartcontainerOfInvoicePayloadda
rt:typed_dataUint8ListDirectorygetTemporaryDirectoryFileFileModeShareshareXFilespackage:cross_file/src/types/io.dartXFi
lepackage:flutter/src/material/colors.dartMaterialColorStatelessWidgetAutoDisposeStreamProviderBuilderAutoDisposeStream
ProviderFamilyBuilderAutoDisposeStreamProviderRefpackage:lib_core/src/components/yugma_skeleton_card.dartTextAlignpacka
ge:flutter/src/material/refresh_indicator.dartdelayedpackage:flutter/src/widgets/scroll_view.dartseparatedpackage:flutt
er/src/material/ink_well.dartGoRouterHelper|pushColorSpacepackage:flutter/src/widgets/spacer.dart_EmptyStreampackage:st
ate_notifier/state_notifier.dartStateNotifierpackage:flutter/src/widgets/icon_data.dartIconDatapackage:flutter/src/mate
rial/switch.dartpackage:riverpod/src/state_notifier_provider.dartStateNotifierProviderStateNotifierProviderRefpackage:f
lutter/services.dart_Enumpackage:flutter/src/material/material.dartMainAxisSizepackage:flutter/src/widgets/editable_tex
t.dartTextEditingControllerpackage:flutter/src/material/bottom_sheet.dartshowModalBottomSheetpackage:flutter/src/painti
ng/rounded_rectangle_border.dartRoundedRectangleBorderpackage:flutter/src/material/choice_chip.dartpackage:flutter/src/
services/haptic_feedback.dartHapticFeedbackselectionClickpackage:flutter/src/widgets/navigator.dartNavigatorNavigatorSt
atepackage:flutter/src/material/text_field.dartpackage:flutter/src/material/input_decorator.dartInputDecorationpackage:
flutter/src/material/input_border.dartOutlineInputBorderChangeNotifierFamilyAsyncNotifierTimerPhoneVerificationResultAu
thExceptionpackage:lib_core/src/repositories/customer_repo.dartCustomerRepopackage:lib_core/src/services/phone_upgrade_
coordinator.dartPhoneUpgradeCoordinatorPhoneUpgradeResultPhoneUpgradeAnalyticsParamsforResultpackage:firebase_analytics
_platform_interface/src/analytics_call_options.dartAnalyticsCallOptionspackage:firebase_analytics/firebase_analytics.da
rtFirebaseAnalyticspackage:lib_core/src/repositories/project_repo.dartProjectRepopackage:lib_core/src/models/project_pa
tch.dart_$ProjectCustomerCommitPatchImplProjectCustomerCommitPatchProjectRepoExceptionperiodicAuthErrorCodeAsyncNotifie
rProviderFamilyAsyncNotifierProviderFamilyBuilderGlobalKeypackage:flutter/src/widgets/form.dartFormStateFamilyAsyncNoti
fierProviderImplNotifierFamilyBaseRenderObjectWidgetpackage:flutter/src/widgets/safe_area.dartpackage:flutter/src/mater
ial/elevated_button.dartheavyImpact_literal6package:flutter/src/material/text_form_field.dartpackage:flutter/src/servic
es/text_input.dartTextInputTypeAutovalidateModeRegExp_literal8package:flutter/src/material/text_button.dartpackage:flut
ter/src/widgets/tween_animation_builder.dart_$LineItemImpl_$ProjectCustomerCancelPatchImplProjectCustomerCancelPatch_$P
rojectImplpackage:flutter/src/widgets/dismissible.dartValueKeyDismissDirectionpackage:flutter/src/painting/alignment.da
rtAlignmentmediumImpactpackage:flutter/src/material/dialog.dartshowDialogpackage:flutter/src/material/icon_button.dartp
ackage:flutter/src/rendering/box.dartBoxConstraintspackage:url_launcher/url_launcher.dartUripackage:lib_core/src/servic
es/upi_intent_builder.dartUpiIntentBuilderpackage:url_launcher/src/url_launcher_uri.dartcanLaunchUrllaunchUrlpackage:ur
l_launcher/src/types.dartLaunchMode_$ProjectCustomerCodPatchImplProjectCustomerCodPatch_$ProjectCustomerBankTransferPat
chImplProjectCustomerBankTransferPatch_$ProjectCustomerPaymentPatchImplProjectCustomerPaymentPatch_literal7GoRouterHelp
er|gopackage:flutter/src/widgets/gesture_detector.dartpackage:flutter/src/services/clipboard.dartClipboardsetDataClipbo
ardDataShopLifecyclepackage:lib_core/src/models/udhaar_ledger.dartUdhaarLedger_UdhaarLedger&Object&_$UdhaarLedgerpackag
e:lib_core/src/repositories/udhaar_ledger_repo.dartUdhaarLedgerRepopackage:firebase_core/firebase_core.dartpackage:fire
base_core_platform_interface/firebase_core_platform_interface.dartUnsupportedErrorpackage:flutter/src/foundation/platfo
rm.dartpackage:firebase_auth/firebase_auth.dartUnimplementedErrorrunZonedGuardedWidgetsFlutterBindingensureInitializedp
ackage:lib_core/src/firebase_client.dartFirebaseClientinitializepackage:lib_core/src/feature_flags/remote_config_loader
.dartRemoteConfigLoaderpackage:lib_core/src/services/tenant_resolver.dartTenantResolverresolveShopIdpackage:lib_core/sr
c/adapters/auth_provider_factory.dartAuthProviderFactoryFirebaseAuthpackage:lib_core/src/services/session_bootstrap.dar
tSessionBootstrapverifyPersistedUserrunAppOverride_InternalProvider&ProviderBase&OverrideWithValueMixinuriLinkStreampar
seTenantSlugunawaitedpersistShopIdrootpackage:logging/src/level.dartLevelpackage:logging/src/log_record.dartLogRecordpa
ckage:go_router/src/state.dartGoRouterStatepackage:go_router/src/route.dartRouteBaseGoRouteShellRoutepackage:lib_core/s
rc/components/bharosa_landing/shopkeeper_presence_dock.dartpackage:go_router/src/pages/custom_transition_page.dartCusto
mTransitionPagepackage:lib_core/src/components/browse/shortlist_screen.dartlightImpactStreamProviderpackage:lib_core/sr
c/components/browse/sku_detail_card.dartLocalKeyOffsetCurve_microseconds_ChatThreadParticipantPatch_ChatThreadParticipa
ntPatch&Object&_$ChatThreadParticipantPatchGradient_TextStyle&Object&DiagnosticableDiagnosticableTree_DiagnosticableTre
e&Object&DiagnosticableAlignSingleChildRenderObjectWidgetProgressIndicatorEdgeInsetsGeometryonlysymmetricshrinkRadiusel
lipticalBorderRadiusGeometry_RoundedRectangleBorder&OutlinedBorder&_RRectLikeBorderOutlinedBorderShapeBorderInputBorder
_ProjectCustomerCancelPatch_ProjectCustomerCancelPatch&Object&_$ProjectCustomerCancelPatch_ProjectCustomerCodPatch_Proj
ectCustomerCodPatch&Object&_$ProjectCustomerCodPatch_ProjectCustomerBankTransferPatch_ProjectCustomerBankTransferPatch&
Object&_$ProjectCustomerBankTransferPatchOffsetBaseFlexMultiChildRenderObjectWidget_Override_durationlinecolumnrgcdxyTi
leModetileModecolorsstopstransform_fontFamilyFallback_packagetextSpanstrutStyletextDirectionsoftWraptextScaleFactortext
ScalersemanticsLabelsemanticsIdentifiertextWidthBasistextHeightBehaviorselectionColor_locationwidthFactorheightFactor_A
ctivityIndicatorType_indicatorTypestrokeWidthstrokeAlignstrokeCaptrackGapyear2023valueColorsemanticsValueleftrightcodeP
ointfontPackagematchTextDirectionfillweightgradeopticalSizeapplyTextScalingblendModepackage:flutter/src/painting/colors
.dartColorSwatch_swatchcountcardHeightflexisBroadcasttopLefttopRightbottomLeftbottomRightBorderStylegapPaddingstackTrac
esigneddecimal_maskapiKeyappIdmessagingSenderIdauthDomaindatabaseURLstorageBucketmeasurementIdtrackingIddeepLinkURLSche
meandroidClientIdiosClientIdiosBundleIdappGroupIdpackage:flutter/src/painting/basic_types.dartAxisVerticalDirectionClip
verticalDirectionclipBehaviorAlignmentDirectionalpackage:flutter/src/gestures/recognizer.dartDragStartBehaviorextendBod
yextendBodyBehindAppBarfloatingActionButtonfloatingActionButtonLocationfloatingActionButtonAnimatorpersistentFooterButt
onspersistentFooterAlignmentdraweronDrawerChangedendDraweronEndDrawerChangeddrawerScrimColorbottomNavigationBarbottomSh
eetresizeToAvoidBottomInsetprimarydrawerDragStartBehaviordrawerEdgeDragWidthdrawerEnableOpenDragGestureendDrawerEnableO
penDragGesturerestorationId_dx_dyvm.call-site-attributes.metadata    p] `� �� �] �� �E  �]         l  �  G
_  XV  _  r�  ��  �+  �k  �G  �  �� ' ZJ �� �/ �� �K m � 8� ; A� p]    ����   |05589740ef      
   ! (  E ��  d ��  �� ��  �� ��  �� �r  �� ��  � �  �F �8  �e �  �� �&  L�F�چR)�I�`�S�D�A�����"�m�
h�m�����_�K�����7�$�7�)��L����2�C�s� �&�Հ���ʃ=���@�ׄ�,���ǀ����9�%��'����ȆE�4�1�z�����8�+�.�(�:�+���          
                  ��    ��     \a��  `��  	 xx� `jx`
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:910499:  /// Build the Firestore map. 
The caller (ProjectRepo.applyCustomerCommitPatch)
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:914761:// ChatThreadRepo — same 
partition discipline as ProjectRepo.
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915742:// ProjectRepo — the ONLY way to 
write to the /shops/{shopId}/projects/* path.
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915790:class ProjectRepoException 
implements Exception {
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915791:  const 
ProjectRepoException(this.code, this.message);
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915795:  String toString() => 
'ProjectRepoException($code): $message';
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915803:class ProjectRepo {
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915804:  ProjectRepo({
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915815:  static final Logger _log = 
Logger('ProjectRepo');
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915908:        throw const 
ProjectRepoException('not-found', 'Project does not exist');
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915912:        throw 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915934:        throw const 
ProjectRepoException('not-found', 'Project does not exist');
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915938:        throw 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915954:  /// Throws 
[ProjectRepoException] if the precondition fails or if the
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915964:        throw const 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915972:        throw 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:915983:        throw 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:916011:  /// Throws 
[ProjectRepoException] if the precondition fails.
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:916020:        throw const 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:916028:        throw 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:916038:        throw const 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:916051:        throw 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:916085:        throw const 
ProjectRepoException(
apps\customer_app\build\b908bd3e048116115fd6fc7c9ea42fdd.cache.dill.track.dill:916092:        throw 
ProjectRepoException(



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart -Pattern \"closed|applyOperatorClosePatch|FieldValue.serverTimestamp|collection\\('projects'\\)\" -Context 3,5" in C:\Alok\Business Projects\Almira-Project
 succeeded in 450ms:

  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:38:    'committedAt': 
_normalizeTimestamp(raw['committedAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:39:    'paidAt': 
_normalizeTimestamp(raw['paidAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:40:    'deliveredAt': 
_normalizeTimestamp(raw['deliveredAt']),
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:41:    'closedAt': 
_normalizeTimestamp(raw['closedAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:42:    'lastMessageAt': 
_normalizeTimestamp(raw['lastMessageAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:43:    'updatedAt': 
_normalizeTimestamp(raw['updatedAt']),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:44:  };
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:45:}
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:46:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:85:  return firestore
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:86:      .collection('shops')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:87:      .doc(shopId)
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:88:      .collection('projects')
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:89:      .doc(projectId)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:90:      .snapshots()
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:91:      .map((snap) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:92:    if (!snap.exists) return null;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:93:    final raw = snap.data()!;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:265:      ProjectState.paid => 'Paid',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:266:      ProjectState.delivering => 
strings.filterDelivering,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:267:      ProjectState.awaitingVerification => 
strings.filterPendingPayment,
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:268:      ProjectState.closed => 
strings.filterClosed,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:269:      ProjectState.cancelled => 'Cancelled',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:270:    };
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:271:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:272:    return Container(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:273:      padding: const 
EdgeInsets.all(YugmaSpacing.s4),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:830:  }
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:831:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:832:  /// C3.11 AC #1–3: One-tap delivery 
confirmation with optional photo.
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:833:  /// State transition: current → closed, 
deliveredAt set.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:834:  void _confirmDelivery(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:835:    BuildContext context,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:836:    WidgetRef ref,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:837:    Project project,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:838:    AppStrings strings,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:866:                // re-asserts Triple Zero 
transactionally and back-fills
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:867:                // deliveredAt if needed.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:868:                final projectRepo = 
ref.read(projectRepoProvider);
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:869:                await 
projectRepo.applyOperatorClosePatch(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:870:                  project.projectId,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:871:                  const 
ProjectOperatorClosePatch(),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:872:                );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:873:                if (context.mounted) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:874:                  
ScaffoldMessenger.of(context).showSnackBar(



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/lib_core.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 386ms:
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

  ✓ Inspect diff against merge base
  ✓ Analyze changed code paths for regressions
  → Produce JSON review findings
  ✓ Inspect diff against merge base
  ✓ Analyze changed code paths for regressions
  ✓ Produce JSON review findings
codex
The new revert audit read rule can block normal shop operators because of an unsafe admin-claim check, so the added audit trail is not readable by an intended role.

Review comment:

- [P2] Use a safe admin-claim lookup for audit reads — C:\Alok\Business Projects\Almira-Project\firestore.rules:1001-1001
  For normal shop-operator tokens that do not include a `yugmaAdmin` custom claim, `isYugmaAdmin()` reads `request.auth.token.yugmaAdmin` directly and can error before the `|| isShopOperator(shopId)` branch is considered. In that scenario the new audit history is denied to the very operators this rule intends to allow; make the admin helper use `request.auth.token.get('yugmaAdmin', false)` or otherwise avoid evaluating an absent claim first.
2026-05-02T01:38:12.782757Z ERROR codex_core::session: failed to record rollout items: thread 019de64d-d137-7272-9c50-05155ccf0316 not found
2026-05-02T01:38:12.843244Z ERROR codex_core::session: failed to record rollout items: thread 019de64d-d08b-7570-92a7-935b194b9682 not found
The new revert audit read rule can block normal shop operators because of an unsafe admin-claim check, so the added audit trail is not readable by an intended role.

Review comment:

- [P2] Use a safe admin-claim lookup for audit reads — C:\Alok\Business Projects\Almira-Project\firestore.rules:1001-1001
  For normal shop-operator tokens that do not include a `yugmaAdmin` custom claim, `isYugmaAdmin()` reads `request.auth.token.yugmaAdmin` directly and can error before the `|| isShopOperator(shopId)` branch is considered. In that scenario the new audit history is denied to the very operators this rule intends to allow; make the admin helper use `request.auth.token.get('yugmaAdmin', false)` or otherwise avoid evaluating an absent claim first.
