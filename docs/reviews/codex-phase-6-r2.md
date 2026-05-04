OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de62d-9e04-7d30-bc18-7557345ca2cb
--------
user
changes against 'enterprise-hardening/phase-5b'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 374ms:
 .remember/remember.md                              |  14 ++
 firestore.rules                                    |  93 ++++++++-
 .../lib/src/repositories/project_repo.dart         |  85 ++++++++
 .../lib_core/test/cross_tenant_integrity_test.dart |  53 +++++
 .../test/repositories/project_repo_test.dart       | 161 +++++++++++++++
 snap_now2.png                                      | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts           | 227 +++++++++++++++++++++
 7 files changed, 629 insertions(+), 4 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --find-renames --find-copies 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules packages/lib_core/lib/src/repositories/project_repo.dart packages/lib_core/test/cross_tenant_integrity_test.dart packages/lib_core/test/repositories/project_repo_test.dart tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
diff --git a/firestore.rules b/firestore.rules
index e2aa9d6..47031cf 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -628,11 +628,49 @@ service cloud.firestore {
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
+                            && 'revertReason' in request.resource.data
+                            && request.resource.data.amountReceivedByShop == 0
+                            && request.resource.data.paidAt == null
+                            && request.resource.data.committedAt == null
+                            && request.resource.data.deliveredAt == null
+                            && request.resource.data.closedAt == null)
                          )
                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                               // ProjectOperatorPatch fields
@@ -917,6 +955,53 @@ service cloud.firestore {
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
diff --git a/packages/lib_core/lib/src/repositories/project_repo.dart b/packages/lib_core/lib/src/repositories/project_repo.dart
index 4e79998..d3ed82f 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -292,6 +292,91 @@ class ProjectRepo {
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
+        throw const ProjectRepoException(
+            'not-found', 'Project does not exist');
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
index b34d946..57f4c93 100644
--- a/packages/lib_core/test/cross_tenant_integrity_test.dart
+++ b/packages/lib_core/test/cross_tenant_integrity_test.dart
@@ -292,6 +292,59 @@ void main() {
         );
       });
 
+      test('applyOperatorRevertPatch writes audit row scoped to caller shopId (Phase 6)', () async {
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
+        expect(ownAudits.docs.first.data()['projectId'], equals('p-revert-shape'));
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
index 5277ab3..56b6444 100644
--- a/packages/lib_core/test/repositories/project_repo_test.dart
+++ b/packages/lib_core/test/repositories/project_repo_test.dart
@@ -958,4 +958,165 @@ void main() {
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
+      expect(data['revertedByUid'], 'op-alice');
+      expect(data['revertReason'], 'Customer disputed payment');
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
index 27dc2c9..4fa74c8 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -3042,4 +3042,231 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/src/repositories/project_repo.dart -Pattern "class ProjectOperatorRevertPatch|ProjectOperatorRevertPatch|toFirestoreMap|class ProjectOperatorPatch" -Context 0,80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 482ms:

> packages\lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + 
ProjectOperatorRevertPatch
  packages\lib_core\lib\src\repositories\project_repo.dart:34://   Cloud Functions import only ProjectSystemPatch
  packages\lib_core\lib\src\repositories\project_repo.dart:35://
  packages\lib_core\lib\src\repositories\project_repo.dart:36:// Cross-imports are caught by 
`tools/audit_project_patch_imports.sh` in CI.
  packages\lib_core\lib\src\repositories\project_repo.dart:37:// 
=============================================================================
  packages\lib_core\lib\src\repositories\project_repo.dart:38:
  packages\lib_core\lib\src\repositories\project_repo.dart:39:import 'package:cloud_firestore/cloud_firestore.dart';
  packages\lib_core\lib\src\repositories\project_repo.dart:40:import 'package:logging/logging.dart';
  packages\lib_core\lib\src\repositories\project_repo.dart:41:
  packages\lib_core\lib\src\repositories\project_repo.dart:42:import '../models/line_item.dart';
  packages\lib_core\lib\src\repositories\project_repo.dart:43:import '../models/project.dart';
  packages\lib_core\lib\src\repositories\project_repo.dart:44:import '../models/project_patch.dart';
  packages\lib_core\lib\src\repositories\project_repo.dart:45:import '../services/read_budget_meter.dart';
  packages\lib_core\lib\src\repositories\project_repo.dart:46:import '../shop_id_provider.dart';
  packages\lib_core\lib\src\repositories\project_repo.dart:47:
  packages\lib_core\lib\src\repositories\project_repo.dart:48:/// Exceptions thrown when a patch violates a runtime 
invariant that the type
  packages\lib_core\lib\src\repositories\project_repo.dart:49:/// system couldn't catch (e.g. transaction failure, 
cross-partition attempt
  packages\lib_core\lib\src\repositories\project_repo.dart:50:/// from a reflection-based code path, forbidden state 
transition).
  packages\lib_core\lib\src\repositories\project_repo.dart:51:class ProjectRepoException implements Exception {
  packages\lib_core\lib\src\repositories\project_repo.dart:52:  const ProjectRepoException(this.code, this.message);
  packages\lib_core\lib\src\repositories\project_repo.dart:53:  final String code;
  packages\lib_core\lib\src\repositories\project_repo.dart:54:  final String message;
  packages\lib_core\lib\src\repositories\project_repo.dart:55:  @override
  packages\lib_core\lib\src\repositories\project_repo.dart:56:  String toString() => 'ProjectRepoException($code): 
$message';
  packages\lib_core\lib\src\repositories\project_repo.dart:57:}
  packages\lib_core\lib\src\repositories\project_repo.dart:58:
  packages\lib_core\lib\src\repositories\project_repo.dart:59:/// The Project repository.
  packages\lib_core\lib\src\repositories\project_repo.dart:60:///
  packages\lib_core\lib\src\repositories\project_repo.dart:61:/// Construct with a [FirebaseFirestore] + 
[ShopIdProvider] pair. The
  packages\lib_core\lib\src\repositories\project_repo.dart:62:/// `shopId` is resolved from the provider at every 
write so there is no
  packages\lib_core\lib\src\repositories\project_repo.dart:63:/// risk of a repository instance leaking between 
tenants in the test suite.
  packages\lib_core\lib\src\repositories\project_repo.dart:64:class ProjectRepo {
  packages\lib_core\lib\src\repositories\project_repo.dart:65:  ProjectRepo({
  packages\lib_core\lib\src\repositories\project_repo.dart:66:    required FirebaseFirestore firestore,
  packages\lib_core\lib\src\repositories\project_repo.dart:67:    required ShopIdProvider shopIdProvider,
  packages\lib_core\lib\src\repositories\project_repo.dart:68:    ReadBudgetMeter? meter,
  packages\lib_core\lib\src\repositories\project_repo.dart:69:  })  : _firestore = firestore,
  packages\lib_core\lib\src\repositories\project_repo.dart:70:        _shopIdProvider = shopIdProvider,
  packages\lib_core\lib\src\repositories\project_repo.dart:71:        _meter = meter;
  packages\lib_core\lib\src\repositories\project_repo.dart:72:
  packages\lib_core\lib\src\repositories\project_repo.dart:73:  final FirebaseFirestore _firestore;
  packages\lib_core\lib\src\repositories\project_repo.dart:74:  final ShopIdProvider _shopIdProvider;
  packages\lib_core\lib\src\repositories\project_repo.dart:75:  final ReadBudgetMeter? _meter;
  packages\lib_core\lib\src\repositories\project_repo.dart:76:  static final Logger _log = Logger('ProjectRepo');
  packages\lib_core\lib\src\repositories\project_repo.dart:77:
  packages\lib_core\lib\src\repositories\project_repo.dart:78:  CollectionReference<Map<String, dynamic>> 
_projectsCollection() => _firestore
  packages\lib_core\lib\src\repositories\project_repo.dart:79:      .collection('shops')
  packages\lib_core\lib\src\repositories\project_repo.dart:80:      .doc(_shopIdProvider.shopId)
  packages\lib_core\lib\src\repositories\project_repo.dart:81:      .collection('projects');
  packages\lib_core\lib\src\repositories\project_repo.dart:82:
  packages\lib_core\lib\src\repositories\project_repo.dart:83:  /// Read a single Project document.
  packages\lib_core\lib\src\repositories\project_repo.dart:84:  Future<Project?> getById(String projectId) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:85:    _meter?.trackRead();
  packages\lib_core\lib\src\repositories\project_repo.dart:86:    final snap = await 
_projectsCollection().doc(projectId).get();
  packages\lib_core\lib\src\repositories\project_repo.dart:87:    if (!snap.exists) return null;
  packages\lib_core\lib\src\repositories\project_repo.dart:88:    return Project.fromJson(<String, dynamic>{
  packages\lib_core\lib\src\repositories\project_repo.dart:89:      ...snap.data()!,
  packages\lib_core\lib\src\repositories\project_repo.dart:90:      'projectId': projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:91:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:92:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:93:
  packages\lib_core\lib\src\repositories\project_repo.dart:94:  /// Stream a Project document for reactive reads.
  packages\lib_core\lib\src\repositories\project_repo.dart:95:  Stream<Project?> watchById(String projectId) =>
  packages\lib_core\lib\src\repositories\project_repo.dart:96:      
_projectsCollection().doc(projectId).snapshots().map((snap) {
  packages\lib_core\lib\src\repositories\project_repo.dart:97:        if (!snap.exists) return null;
  packages\lib_core\lib\src\repositories\project_repo.dart:98:        return Project.fromJson(<String, dynamic>{
  packages\lib_core\lib\src\repositories\project_repo.dart:99:          ...snap.data()!,
  packages\lib_core\lib\src\repositories\project_repo.dart:100:          'projectId': projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:101:        });
  packages\lib_core\lib\src\repositories\project_repo.dart:102:      });
  packages\lib_core\lib\src\repositories\project_repo.dart:103:
  packages\lib_core\lib\src\repositories\project_repo.dart:104:  // 
---------------------------------------------------------------------------
  packages\lib_core\lib\src\repositories\project_repo.dart:105:  // The three — and only three — write methods.
  packages\lib_core\lib\src\repositories\project_repo.dart:106:  // 
---------------------------------------------------------------------------
  packages\lib_core\lib\src\repositories\project_repo.dart:107:
  packages\lib_core\lib\src\repositories\project_repo.dart:108:  /// Customer-owned field writes. Called only from 
`customer_app`.
  packages\lib_core\lib\src\repositories\project_repo.dart:109:  Future<void> applyCustomerPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:110:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:111:    ProjectCustomerPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:112:  ) async {
> packages\lib_core\lib\src\repositories\project_repo.dart:113:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:114:    if (map.isEmpty) {
  packages\lib_core\lib\src\repositories\project_repo.dart:115:      _log.fine(
  packages\lib_core\lib\src\repositories\project_repo.dart:116:          'applyCustomerPatch(projectId=$projectId) 
with empty patch — skipping');
  packages\lib_core\lib\src\repositories\project_repo.dart:117:      return;
  packages\lib_core\lib\src\repositories\project_repo.dart:118:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:119:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:120:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:121:        .doc(projectId)
  packages\lib_core\lib\src\repositories\project_repo.dart:122:        .set(map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:123:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:124:        'customer patch applied: projectId=$projectId 
fields=${map.keys.toList()}');
  packages\lib_core\lib\src\repositories\project_repo.dart:125:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:126:
  packages\lib_core\lib\src\repositories\project_repo.dart:127:  /// Operator-owned field writes. Called only from 
`shopkeeper_app`.
  packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:129:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:130:    ProjectOperatorPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:131:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:132:    // Phase 3 (2026-04-30): state-transitions to 
`paid` and `closed` must go
  packages\lib_core\lib\src\repositories\project_repo.dart:133:    // through the typed transactional patches that 
enforce Triple Zero
  packages\lib_core\lib\src\repositories\project_repo.dart:134:    // atomically. The generic patch is for non-money 
state moves (e.g.
  packages\lib_core\lib\src\repositories\project_repo.dart:135:    // paid → delivering), customer-info fields, the 
revert path, and the
  packages\lib_core\lib\src\repositories\project_repo.dart:136:    // Phase 2 transitional last-message-preview write.
  packages\lib_core\lib\src\repositories\project_repo.dart:137:    if (patch.state == ProjectState.paid ||
  packages\lib_core\lib\src\repositories\project_repo.dart:138:        patch.state == ProjectState.closed) {
  packages\lib_core\lib\src\repositories\project_repo.dart:139:      throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:140:        'use-typed-method',
  packages\lib_core\lib\src\repositories\project_repo.dart:141:        'state=${patch.state!.name} requires '
  packages\lib_core\lib\src\repositories\project_repo.dart:142:            'applyOperatorMarkPaidPatch / 
applyOperatorClosePatch',
  packages\lib_core\lib\src\repositories\project_repo.dart:143:      );
  packages\lib_core\lib\src\repositories\project_repo.dart:144:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:145:    // Phase 3: settlement fields can only be written 
atomically by the
  packages\lib_core\lib\src\repositories\project_repo.dart:146:    // typed mark-paid / close transactions. Catching 
them here closes the
  packages\lib_core\lib\src\repositories\project_repo.dart:147:    // attack vector where a generic patch silently 
sets paidAt or
  packages\lib_core\lib\src\repositories\project_repo.dart:148:    // amountReceivedByShop without the matching state 
move + Triple Zero
  packages\lib_core\lib\src\repositories\project_repo.dart:149:    // re-check. The typed methods build their 
Firestore maps directly via
  packages\lib_core\lib\src\repositories\project_repo.dart:150:    // txn.set(...), so they bypass this guard by 
construction.
  packages\lib_core\lib\src\repositories\project_repo.dart:151:    if (patch.amountReceivedByShop != null ||
  packages\lib_core\lib\src\repositories\project_repo.dart:152:        patch.paidAt != null ||
  packages\lib_core\lib\src\repositories\project_repo.dart:153:        patch.closedAt != null ||
  packages\lib_core\lib\src\repositories\project_repo.dart:154:        patch.paymentMethod != null) {
  packages\lib_core\lib\src\repositories\project_repo.dart:155:      throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:156:        'use-typed-method',
  packages\lib_core\lib\src\repositories\project_repo.dart:157:        'settlement fields (amountReceivedByShop, 
paidAt, closedAt, '
  packages\lib_core\lib\src\repositories\project_repo.dart:158:            'paymentMethod) require 
applyOperatorMarkPaidPatch / '
  packages\lib_core\lib\src\repositories\project_repo.dart:159:            'applyOperatorClosePatch',
  packages\lib_core\lib\src\repositories\project_repo.dart:160:      );
  packages\lib_core\lib\src\repositories\project_repo.dart:161:    }
> packages\lib_core\lib\src\repositories\project_repo.dart:162:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:163:    if (map.isEmpty) {
  packages\lib_core\lib\src\repositories\project_repo.dart:164:      _log.fine(
  packages\lib_core\lib\src\repositories\project_repo.dart:165:          'applyOperatorPatch(projectId=$projectId) 
with empty patch — skipping');
  packages\lib_core\lib\src\repositories\project_repo.dart:166:      return;
  packages\lib_core\lib\src\repositories\project_repo.dart:167:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:168:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:169:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:170:        .doc(projectId)
  packages\lib_core\lib\src\repositories\project_repo.dart:171:        .set(map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:172:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:173:        'operator patch applied: projectId=$projectId 
fields=${map.keys.toList()}');
  packages\lib_core\lib\src\repositories\project_repo.dart:174:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:175:
  packages\lib_core\lib\src\repositories\project_repo.dart:176:  /// System-owned field writes. Called only from Cloud 
Functions.
  packages\lib_core\lib\src\repositories\project_repo.dart:177:  Future<void> applySystemPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:178:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:179:    ProjectSystemPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:180:  ) async {
> packages\lib_core\lib\src\repositories\project_repo.dart:181:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:182:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\project_repo.dart:183:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:184:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:185:        .doc(projectId)
  packages\lib_core\lib\src\repositories\project_repo.dart:186:        .set(map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:187:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:188:
  packages\lib_core\lib\src\repositories\project_repo.dart:189:  /// Operator's typed payment confirmation. Phase 3 
(2026-04-30): the only
  packages\lib_core\lib\src\repositories\project_repo.dart:190:  /// repo path that can move a project to `paid`. 
Atomically writes
  packages\lib_core\lib\src\repositories\project_repo.dart:191:  /// state=paid, amountReceivedByShop=totalAmount, 
paidAt=server,
  packages\lib_core\lib\src\repositories\project_repo.dart:192:  /// paymentMethod=arg.
  packages\lib_core\lib\src\repositories\project_repo.dart:193:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:194:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:195:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:196:  ///   - 'invalid-state-transition': source state ≠ 
committed/awaiting_verification
  packages\lib_core\lib\src\repositories\project_repo.dart:197:  ///   - 'invalid-payment-method': method not in 
{cash, upi, cod, bank_transfer}
  packages\lib_core\lib\src\repositories\project_repo.dart:198:  ///   - 'zero-amount': totalAmount ≤ 0
  packages\lib_core\lib\src\repositories\project_repo.dart:199:  Future<void> applyOperatorMarkPaidPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:200:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:201:    ProjectOperatorMarkPaidPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:202:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:203:    if (!patch.hasValidMethod) {
  packages\lib_core\lib\src\repositories\project_repo.dart:204:      throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:205:        'invalid-payment-method',
  packages\lib_core\lib\src\repositories\project_repo.dart:206:        'paymentMethod=${patch.paymentMethod} is not in 
'
  packages\lib_core\lib\src\repositories\project_repo.dart:207:            '{cash, upi, cod, bank_transfer}',
  packages\lib_core\lib\src\repositories\project_repo.dart:208:      );
  packages\lib_core\lib\src\repositories\project_repo.dart:209:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:210:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:211:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:212:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:213:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:214:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:215:          'not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:216:          'Project does not exist',
  packages\lib_core\lib\src\repositories\project_repo.dart:217:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:218:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:219:      final data = snap.data()!;
  packages\lib_core\lib\src\repositories\project_repo.dart:220:      final currentState = data['state'] as String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:221:      if (currentState != 'committed' &&
  packages\lib_core\lib\src\repositories\project_repo.dart:222:          currentState != 'awaiting_verification') {
  packages\lib_core\lib\src\repositories\project_repo.dart:223:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:224:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:225:          'Cannot mark paid in state $currentState — '
  packages\lib_core\lib\src\repositories\project_repo.dart:226:              'only committed or awaiting_verification 
allowed',
  packages\lib_core\lib\src\repositories\project_repo.dart:227:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:228:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:229:      final totalAmount = (data['totalAmount'] as 
num?)?.toInt() ?? 0;
  packages\lib_core\lib\src\repositories\project_repo.dart:230:      if (totalAmount <= 0) {
  packages\lib_core\lib\src\repositories\project_repo.dart:231:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:232:          'zero-amount',
  packages\lib_core\lib\src\repositories\project_repo.dart:233:          'Cannot mark paid with 
totalAmount=$totalAmount',
  packages\lib_core\lib\src\repositories\project_repo.dart:234:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:235:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:236:      final map = patch.toFirestoreMap(totalAmount: 
totalAmount);
  packages\lib_core\lib\src\repositories\project_repo.dart:237:      map['paidAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:238:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:239:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:240:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:241:    _log.info('operator mark-paid: projectId=$projectId 
'
  packages\lib_core\lib\src\repositories\project_repo.dart:242:        'method=${patch.paymentMethod}');
  packages\lib_core\lib\src\repositories\project_repo.dart:243:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:244:
  packages\lib_core\lib\src\repositories\project_repo.dart:245:  /// Operator's typed close patch. Phase 3 
(2026-04-30): re-asserts the
  packages\lib_core\lib\src\repositories\project_repo.dart:246:  /// Triple Zero invariant transactionally before 
writing closedAt. Replaces
  packages\lib_core\lib\src\repositories\project_repo.dart:247:  /// the generic applyOperatorPatch(state: closed) 
callsite.
  packages\lib_core\lib\src\repositories\project_repo.dart:248:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:249:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:250:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:251:  ///   - 'invalid-state-transition': source state ≠ 
paid/delivering
  packages\lib_core\lib\src\repositories\project_repo.dart:252:  ///   - 'triple-zero-violation': amountReceivedByShop 
≠ totalAmount
  packages\lib_core\lib\src\repositories\project_repo.dart:253:  Future<void> applyOperatorClosePatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:254:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:255:    ProjectOperatorClosePatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:256:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:257:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:258:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:259:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:260:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:261:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:262:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:263:      final data = snap.data()!;
  packages\lib_core\lib\src\repositories\project_repo.dart:264:      final currentState = data['state'] as String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:265:      if (currentState != 'paid' && currentState != 
'delivering') {
  packages\lib_core\lib\src\repositories\project_repo.dart:266:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:267:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:268:          'Cannot close in state $currentState — '
  packages\lib_core\lib\src\repositories\project_repo.dart:269:              'only paid or delivering allowed',
  packages\lib_core\lib\src\repositories\project_repo.dart:270:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:271:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:272:      final totalAmount = (data['totalAmount'] as 
num?)?.toInt() ?? 0;
  packages\lib_core\lib\src\repositories\project_repo.dart:273:      final received = (data['amountReceivedByShop'] as 
num?)?.toInt() ?? 0;
  packages\lib_core\lib\src\repositories\project_repo.dart:274:      if (received != totalAmount) {
  packages\lib_core\lib\src\repositories\project_repo.dart:275:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:276:          'triple-zero-violation',
  packages\lib_core\lib\src\repositories\project_repo.dart:277:          'Cannot close: amountReceivedByShop 
($received) '
  packages\lib_core\lib\src\repositories\project_repo.dart:278:              '!= totalAmount ($totalAmount)',
  packages\lib_core\lib\src\repositories\project_repo.dart:279:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:280:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:281:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:282:      map['closedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:283:      // Back-fill deliveredAt if the operator closed a 
paid (not delivering)
  packages\lib_core\lib\src\repositories\project_repo.dart:284:      // project — i.e. the customer picked up at the 
shop without a
  packages\lib_core\lib\src\repositories\project_repo.dart:285:      // separate delivery leg.
  packages\lib_core\lib\src\repositories\project_repo.dart:286:      if (data['deliveredAt'] == null) {
  packages\lib_core\lib\src\repositories\project_repo.dart:287:        map['deliveredAt'] = 
FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:288:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:289:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:290:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:291:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:292:    _log.info('operator close: projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:293:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:294:
  packages\lib_core\lib\src\repositories\project_repo.dart:295:  /// Operator's typed revert: any reachable post-draft 
state → draft.
  packages\lib_core\lib\src\repositories\project_repo.dart:296:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:297:  /// Phase 6: replaces the implicit "operator can 
write {state, revertedByUid,
  packages\lib_core\lib\src\repositories\project_repo.dart:298:  /// revertReason} via applyOperatorPatch" path with a 
transactional method
  packages\lib_core\lib\src\repositories\project_repo.dart:299:  /// that nulls every downstream timestamp + the 
Triple Zero field, and
  packages\lib_core\lib\src\repositories\project_repo.dart:300:  /// writes a best-effort audit row to
  packages\lib_core\lib\src\repositories\project_repo.dart:301:  /// 
`/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
  packages\lib_core\lib\src\repositories\project_repo.dart:302:  /// transaction as the project state change.
  packages\lib_core\lib\src\repositories\project_repo.dart:303:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:304:  /// Audit subcollection scope: BEST-EFFORT 
defense-in-depth, NOT
  packages\lib_core\lib\src\repositories\project_repo.dart:305:  /// authoritative. A cooperating operator using this 
method produces both
  packages\lib_core\lib\src\repositories\project_repo.dart:306:  /// writes atomically. A hostile operator reaching 
the Firestore REST API
  packages\lib_core\lib\src\repositories\project_repo.dart:307:  /// directly can write the project state change 
without writing the audit
  packages\lib_core\lib\src\repositories\project_repo.dart:308:  /// row — security rules cannot force creation of a 
sibling document.
  packages\lib_core\lib\src\repositories\project_repo.dart:309:  /// Append-only protections (`update, delete: if 
false` on the history
  packages\lib_core\lib\src\repositories\project_repo.dart:310:  /// collection) make tampering with existing rows 
impossible. If
  packages\lib_core\lib\src\repositories\project_repo.dart:311:  /// authoritative audit is required, plan a 
Firestore-trigger Cloud
  packages\lib_core\lib\src\repositories\project_repo.dart:312:  /// Function on `/projects` `onDocumentUpdated` 
(Phase 9+).
  packages\lib_core\lib\src\repositories\project_repo.dart:313:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:314:  /// Throws [ProjectRepoException] with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:315:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:316:  ///   - 'invalid-state-transition': source state is 
already draft
  packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:318:    String projectId,
> packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:320:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:321:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:322:    final auditRef = _firestore
  packages\lib_core\lib\src\repositories\project_repo.dart:323:        .collection('shops')
  packages\lib_core\lib\src\repositories\project_repo.dart:324:        .doc(_shopIdProvider.shopId)
  packages\lib_core\lib\src\repositories\project_repo.dart:325:        .collection('system')
  packages\lib_core\lib\src\repositories\project_repo.dart:326:        .doc('project_reverts')
  packages\lib_core\lib\src\repositories\project_repo.dart:327:        .collection('history')
  packages\lib_core\lib\src\repositories\project_repo.dart:328:        .doc();
  packages\lib_core\lib\src\repositories\project_repo.dart:329:
  packages\lib_core\lib\src\repositories\project_repo.dart:330:    String? previousState;
  packages\lib_core\lib\src\repositories\project_repo.dart:331:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:332:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:333:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:334:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:335:            'not-found', 'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:336:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:337:      final data = snap.data()!;
  packages\lib_core\lib\src\repositories\project_repo.dart:338:      final currentState = data['state'] as String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:339:      // Codex Phase 6 r1 #1: enumerate revertable 
source states explicitly.
  packages\lib_core\lib\src\repositories\project_repo.dart:340:      // `cancelled` is terminal — no outgoing 
transition in the state
  packages\lib_core\lib\src\repositories\project_repo.dart:341:      // machine — and must not be silently resurrected 
via revert. `draft`
  packages\lib_core\lib\src\repositories\project_repo.dart:342:      // is the target state; reverting from draft is a 
no-op.
  packages\lib_core\lib\src\repositories\project_repo.dart:343:      const revertableSourceStates = <String>{
  packages\lib_core\lib\src\repositories\project_repo.dart:344:        'negotiating',
  packages\lib_core\lib\src\repositories\project_repo.dart:345:        'committed',
  packages\lib_core\lib\src\repositories\project_repo.dart:346:        'paid',
  packages\lib_core\lib\src\repositories\project_repo.dart:347:        'delivering',
  packages\lib_core\lib\src\repositories\project_repo.dart:348:        'closed',
  packages\lib_core\lib\src\repositories\project_repo.dart:349:        'awaiting_verification',
  packages\lib_core\lib\src\repositories\project_repo.dart:350:      };
  packages\lib_core\lib\src\repositories\project_repo.dart:351:      if 
(!revertableSourceStates.contains(currentState)) {
  packages\lib_core\lib\src\repositories\project_repo.dart:352:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:353:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:354:          'Cannot revert from $currentState — '
  packages\lib_core\lib\src\repositories\project_repo.dart:355:              'allowed source states: 
${revertableSourceStates.join(", ")}',
  packages\lib_core\lib\src\repositories\project_repo.dart:356:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:357:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:358:      previousState = currentState;
  packages\lib_core\lib\src\repositories\project_repo.dart:359:
> packages\lib_core\lib\src\repositories\project_repo.dart:360:      final revertMap = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:361:      revertMap['updatedAt'] = 
FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:362:      txn.set(ref, revertMap, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:363:
  packages\lib_core\lib\src\repositories\project_repo.dart:364:      txn.set(auditRef, <String, dynamic>{
  packages\lib_core\lib\src\repositories\project_repo.dart:365:        'auditId': auditRef.id,
  packages\lib_core\lib\src\repositories\project_repo.dart:366:        'projectId': projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:367:        'shopId': _shopIdProvider.shopId,
  packages\lib_core\lib\src\repositories\project_repo.dart:368:        'revertedByUid': patch.revertedByUid,
  packages\lib_core\lib\src\repositories\project_repo.dart:369:        'reason': patch.reason,
  packages\lib_core\lib\src\repositories\project_repo.dart:370:        'previousState': currentState,
  packages\lib_core\lib\src\repositories\project_repo.dart:371:        'previousAmountReceivedByShop':
  packages\lib_core\lib\src\repositories\project_repo.dart:372:            (data['amountReceivedByShop'] as 
num?)?.toInt() ?? 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:373:        'revertedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:374:      });
  packages\lib_core\lib\src\repositories\project_repo.dart:375:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:376:    _log.info('operator revert: projectId=$projectId '
  packages\lib_core\lib\src\repositories\project_repo.dart:377:        'previousState=$previousState 
by=${patch.revertedByUid}');
  packages\lib_core\lib\src\repositories\project_repo.dart:378:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:379:
  packages\lib_core\lib\src\repositories\project_repo.dart:380:  /// Customer self-tags the project as 
cash-on-delivery. Phase 3: state stays
  packages\lib_core\lib\src\repositories\project_repo.dart:381:  /// `committed`; the operator advances state when 
cash is collected at
  packages\lib_core\lib\src\repositories\project_repo.dart:382:  /// delivery via `applyOperatorMarkPaidPatch` 
(committed → paid).
  packages\lib_core\lib\src\repositories\project_repo.dart:383:  Future<void> applyCustomerCodPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:384:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:385:    ProjectCustomerCodPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:386:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:387:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:388:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:389:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:390:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:391:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:392:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:393:      final currentState = snap.data()!['state'] as 
String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:394:      if (currentState != 'committed') {
  packages\lib_core\lib\src\repositories\project_repo.dart:395:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:396:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:397:          'Cannot select COD in state $currentState — 
only committed allowed',
  packages\lib_core\lib\src\repositories\project_repo.dart:398:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:399:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:400:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:401:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:402:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:403:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:404:    _log.info('customer COD tag applied (state stays 
committed): $projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:405:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:406:
  packages\lib_core\lib\src\repositories\project_repo.dart:407:  /// Typed customer cross-partition bank transfer — 
committed → awaiting_verification
  packages\lib_core\lib\src\repositories\project_repo.dart:408:  /// per C3.7. The shopkeeper must manually verify and 
move to `paid`.
  packages\lib_core\lib\src\repositories\project_repo.dart:409:  Future<void> applyCustomerBankTransferPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:410:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:411:    ProjectCustomerBankTransferPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:412:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:413:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:414:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:415:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:416:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:417:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:418:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:419:      final currentState = snap.data()!['state'] as 
String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:420:      if (currentState != 'committed') {
  packages\lib_core\lib\src\repositories\project_repo.dart:421:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:422:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:423:          'Cannot select bank transfer in state 
$currentState — only committed',
  packages\lib_core\lib\src\repositories\project_repo.dart:424:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:425:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:426:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:427:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:428:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:429:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:430:    _log.info('customer bank transfer patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:431:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:432:
  packages\lib_core\lib\src\repositories\project_repo.dart:433:  /// Customer's UPI self-attestation. Per PRD C3.5 + 
Phase 3 hardening, this
  packages\lib_core\lib\src\repositories\project_repo.dart:434:  /// transitions `committed → awaiting_verification` 
(NOT paid). The operator
  packages\lib_core\lib\src\repositories\project_repo.dart:435:  /// must confirm the payment via 
`applyOperatorMarkPaidPatch` before the
  packages\lib_core\lib\src\repositories\project_repo.dart:436:  /// project moves to `paid`.
  packages\lib_core\lib\src\repositories\project_repo.dart:437:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:438:  /// Future PSP path: a Cloud Function with App Check 
+ signed receipt
  packages\lib_core\lib\src\repositories\project_repo.dart:439:  /// verification will write `state: paid` via 
`applySystemPatch`. That path
  packages\lib_core\lib\src\repositories\project_repo.dart:440:  /// does not exist yet; until it does, every customer 
claim is just a claim.
  packages\lib_core\lib\src\repositories\project_repo.dart:441:  Future<void> applyCustomerPaymentPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:442:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:443:    ProjectCustomerPaymentPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:444:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:445:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:446:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:447:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:448:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:449:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:450:          'not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:451:          'Project does not exist',
  packages\lib_core\lib\src\repositories\project_repo.dart:452:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:453:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:454:      final currentState = snap.data()!['state'] as 
String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:455:      if (currentState != 'committed') {
  packages\lib_core\lib\src\repositories\project_repo.dart:456:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:457:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:458:          'Cannot claim UPI payment in state 
$currentState — '
  packages\lib_core\lib\src\repositories\project_repo.dart:459:              'only committed can transition to 
awaiting_verification',
  packages\lib_core\lib\src\repositories\project_repo.dart:460:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:461:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:462:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:463:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:464:      // Note: NO paidAt write here — payment is not 
confirmed yet.
  packages\lib_core\lib\src\repositories\project_repo.dart:465:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:466:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:467:    _log.info('customer UPI claim recorded 
(awaiting_verification): $projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:468:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:469:
  packages\lib_core\lib\src\repositories\project_repo.dart:470:  /// Typed customer cross-partition commit — the 
draft/negotiating → committed
  packages\lib_core\lib\src\repositories\project_repo.dart:471:  /// transition per PRD C3.4. This is the 
"promote-to-operator-patch" path:
  packages\lib_core\lib\src\repositories\project_repo.dart:472:  /// the customer writes operator-partition fields for 
this one gated
  packages\lib_core\lib\src\repositories\project_repo.dart:473:  /// transition. Security rules enforce `state in 
['draft', 'negotiating']
  packages\lib_core\lib\src\repositories\project_repo.dart:474:  /// && request.auth.uid == resource.data.customerUid`.
  packages\lib_core\lib\src\repositories\project_repo.dart:475:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:476:  /// The transaction:
  packages\lib_core\lib\src\repositories\project_repo.dart:477:  ///   1. Reads the current Project snapshot
  packages\lib_core\lib\src\repositories\project_repo.dart:478:  ///   2. Asserts state is 'draft' or 'negotiating'
  packages\lib_core\lib\src\repositories\project_repo.dart:479:  ///   3. Computes totalAmount from 
sum(lineItems[].quantity * unitPriceInr)
  packages\lib_core\lib\src\repositories\project_repo.dart:480:  ///   4. Sets state = 'committed' + committedAt + 
customerPhone/DisplayName
  packages\lib_core\lib\src\repositories\project_repo.dart:481:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:482:  /// **Phase 3 (2026-04-30):** the commit deliberately 
does NOT set
  packages\lib_core\lib\src\repositories\project_repo.dart:483:  /// `amountReceivedByShop`. The field stays at 0 from 
creation through
  packages\lib_core\lib\src\repositories\project_repo.dart:484:  /// commit; only `applyOperatorMarkPaidPatch` (run by 
an authenticated
  packages\lib_core\lib\src\repositories\project_repo.dart:485:  /// operator) flips it to `totalAmount`. Pre-setting 
here would disarm
  packages\lib_core\lib\src\repositories\project_repo.dart:486:  /// the Triple Zero invariant on every later 
checkpoint — do not
  packages\lib_core\lib\src\repositories\project_repo.dart:487:  /// reintroduce. See 
`docs/superpowers/plans/2026-04-30-phase3-payment-correctness.md`
  packages\lib_core\lib\src\repositories\project_repo.dart:488:  /// audit finding F1.
  packages\lib_core\lib\src\repositories\project_repo.dart:489:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:490:  /// Throws [ProjectRepoException] if the precondition 
fails.
  packages\lib_core\lib\src\repositories\project_repo.dart:491:  Future<void> applyCustomerCommitPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:492:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:493:    ProjectCustomerCommitPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:494:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:495:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:496:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:497:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:498:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:499:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:500:          'not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:501:          'Project does not exist',
  packages\lib_core\lib\src\repositories\project_repo.dart:502:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:503:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:504:      final data = snap.data()!;
  packages\lib_core\lib\src\repositories\project_repo.dart:505:      final currentState = data['state'] as String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:506:      if (currentState != 'draft' && currentState != 
'negotiating') {
  packages\lib_core\lib\src\repositories\project_repo.dart:507:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:508:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:509:          'Cannot commit Project in state $currentState 
— '
  packages\lib_core\lib\src\repositories\project_repo.dart:510:              'only draft or negotiating can transition 
to committed',
  packages\lib_core\lib\src\repositories\project_repo.dart:511:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:512:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:513:
  packages\lib_core\lib\src\repositories\project_repo.dart:514:      // Compute totalAmount from server-side line 
items (authoritative).
  packages\lib_core\lib\src\repositories\project_repo.dart:515:      final rawItems = data['lineItems'] as 
List<dynamic>? ?? <dynamic>[];
  packages\lib_core\lib\src\repositories\project_repo.dart:516:      if (rawItems.isEmpty) {
  packages\lib_core\lib\src\repositories\project_repo.dart:517:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:518:          'empty-cart',
  packages\lib_core\lib\src\repositories\project_repo.dart:519:          'Cannot commit a Project with no line items',
  packages\lib_core\lib\src\repositories\project_repo.dart:520:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:521:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:522:      var totalAmount = 0;
  packages\lib_core\lib\src\repositories\project_repo.dart:523:      for (final raw in rawItems) {
  packages\lib_core\lib\src\repositories\project_repo.dart:524:        final item = raw as Map<String, dynamic>;
  packages\lib_core\lib\src\repositories\project_repo.dart:525:        final qty = (item['quantity'] as num?)?.toInt() 
?? 1;
  packages\lib_core\lib\src\repositories\project_repo.dart:526:        final price = (item['unitPriceInr'] as 
num?)?.toInt() ?? 0;
  packages\lib_core\lib\src\repositories\project_repo.dart:527:        totalAmount += qty * price;
  packages\lib_core\lib\src\repositories\project_repo.dart:528:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:529:      if (totalAmount <= 0) {
  packages\lib_core\lib\src\repositories\project_repo.dart:530:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:531:          'zero-amount',
  packages\lib_core\lib\src\repositories\project_repo.dart:532:          'Cannot commit a Project with 
totalAmount=$totalAmount',
  packages\lib_core\lib\src\repositories\project_repo.dart:533:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:534:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:535:
> packages\lib_core\lib\src\repositories\project_repo.dart:536:      final map = patch.toFirestoreMap(totalAmount: 
totalAmount);
  packages\lib_core\lib\src\repositories\project_repo.dart:537:      map['committedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:538:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:539:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:540:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:541:    _log.info('customer commit patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:542:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:543:
  packages\lib_core\lib\src\repositories\project_repo.dart:544:  // 
---------------------------------------------------------------------------
  packages\lib_core\lib\src\repositories\project_repo.dart:545:  // Phase 2 new methods — all callsites that were 
previously direct writes.
  packages\lib_core\lib\src\repositories\project_repo.dart:546:  // 
---------------------------------------------------------------------------
  packages\lib_core\lib\src\repositories\project_repo.dart:547:
  packages\lib_core\lib\src\repositories\project_repo.dart:548:  /// Creates a new draft Project document.
  packages\lib_core\lib\src\repositories\project_repo.dart:549:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:550:  /// Called only from customer_app via 
DraftController._createDraftProject.
  packages\lib_core\lib\src\repositories\project_repo.dart:551:  /// Returns the generated projectId (also stored as a 
field in the document).
  packages\lib_core\lib\src\repositories\project_repo.dart:552:  Future<String> createDraft({
  packages\lib_core\lib\src\repositories\project_repo.dart:553:    required String customerUid,
  packages\lib_core\lib\src\repositories\project_repo.dart:554:    required List<LineItem> items,
  packages\lib_core\lib\src\repositories\project_repo.dart:555:  }) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:556:    final projectId = 
_firestore.collection('_').doc().id;
  packages\lib_core\lib\src\repositories\project_repo.dart:557:    final totalAmount = items.fold<int>(0, (s, i) => s 
+ i.lineTotalInr);
  packages\lib_core\lib\src\repositories\project_repo.dart:558:    final data = <String, dynamic>{
  packages\lib_core\lib\src\repositories\project_repo.dart:559:      'projectId': projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:560:      'shopId': _shopIdProvider.shopId,
  packages\lib_core\lib\src\repositories\project_repo.dart:561:      'customerId': customerUid,
  packages\lib_core\lib\src\repositories\project_repo.dart:562:      'customerUid': customerUid,
  packages\lib_core\lib\src\repositories\project_repo.dart:563:      'state': 'draft',
  packages\lib_core\lib\src\repositories\project_repo.dart:564:      'totalAmount': totalAmount,
  packages\lib_core\lib\src\repositories\project_repo.dart:565:      'amountReceivedByShop': 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:566:      'lineItemsCount': items.length,
  packages\lib_core\lib\src\repositories\project_repo.dart:567:      'lineItems': items.map((e) => 
e.toJson()).toList(),
  packages\lib_core\lib\src\repositories\project_repo.dart:568:      'unreadCountForCustomer': 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:569:      'unreadCountForShopkeeper': 0,
  packages\lib_core\lib\src\repositories\project_repo.dart:570:      'createdAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:571:      'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:572:    };
  packages\lib_core\lib\src\repositories\project_repo.dart:573:    await 
_projectsCollection().doc(projectId).set(data);
  packages\lib_core\lib\src\repositories\project_repo.dart:574:    _log.info('createDraft: projectId=$projectId 
totalAmount=$totalAmount');
  packages\lib_core\lib\src\repositories\project_repo.dart:575:    return projectId;
  packages\lib_core\lib\src\repositories\project_repo.dart:576:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:577:
  packages\lib_core\lib\src\repositories\project_repo.dart:578:  /// Updates lineItems and totalAmount on a draft 
Project.
  packages\lib_core\lib\src\repositories\project_repo.dart:579:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:580:  /// Transaction-backed: verifies the document exists 
and state == 'draft'
  packages\lib_core\lib\src\repositories\project_repo.dart:581:  /// before writing. Throws [ProjectRepoException] if 
missing or non-draft.
  packages\lib_core\lib\src\repositories\project_repo.dart:582:  /// Does NOT write lineItemsCount (not in the 
customer update allowlist).
  packages\lib_core\lib\src\repositories\project_repo.dart:583:  Future<void> applyCustomerDraftLineItemPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:584:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:585:    List<LineItem> items,
  packages\lib_core\lib\src\repositories\project_repo.dart:586:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:587:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:588:    await _firestore.runTransaction((txn) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:589:      final snap = await txn.get(ref);
  packages\lib_core\lib\src\repositories\project_repo.dart:590:      if (!snap.exists) {
  packages\lib_core\lib\src\repositories\project_repo.dart:591:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:592:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:593:      final currentState = snap.data()!['state'] as 
String?;
  packages\lib_core\lib\src\repositories\project_repo.dart:594:      if (currentState != 'draft') {
  packages\lib_core\lib\src\repositories\project_repo.dart:595:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:596:          'invalid-state',
  packages\lib_core\lib\src\repositories\project_repo.dart:597:          'applyCustomerDraftLineItemPatch requires 
draft, got $currentState',
  packages\lib_core\lib\src\repositories\project_repo.dart:598:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:599:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:600:      final totalAmount = items.fold<int>(0, (s, i) => 
s + i.lineTotalInr);
  packages\lib_core\lib\src\repositories\project_repo.dart:601:      txn.update(ref, <String, dynamic>{
  packages\lib_core\lib\src\repositories\project_repo.dart:602:        'lineItems': items.map((e) => 
e.toJson()).toList(),
  packages\lib_core\lib\src\repositories\project_repo.dart:603:        'totalAmount': totalAmount,
  packages\lib_core\lib\src\repositories\project_repo.dart:604:        'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\project_repo.dart:605:      });
  packages\lib_core\lib\src\repositories\project_repo.dart:606:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:607:    _log.info(
  packages\lib_core\lib\src\repositories\project_repo.dart:608:      'applyCustomerDraftLineItemPatch: 
projectId=$projectId '
  packages\lib_core\lib\src\repositories\project_repo.dart:609:      'items=${items.length}',
  packages\lib_core\lib\src\repositories\project_repo.dart:610:    );
  packages\lib_core\lib\src\repositories\project_repo.dart:611:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:612:
  packages\lib_core\lib\src\repositories\project_repo.dart:613:  /// Deletes a draft Project (state must be 'draft').
  packages\lib_core\lib\src\repositories\project_repo.dart:614:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:615:  /// Transaction-backed: verifies the document exists 
and state == 'draft'
  packages\lib_core\lib\src\repositories\project_repo.dart:616:  /// before deleting. Throws [ProjectRepoException] if 
missing or non-draft.
> packages\lib_core\lib\src\repositories\project_repo.dart:731:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:732:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:733:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:734:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:735:    _log.info('customer cancel patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:736:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:737:}



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/lib/src/models/project_patch.dart -Pattern "ProjectOperatorRevertPatch|ProjectOperatorPatch|amountReceivedByShop|revertedByUid|revertReason|toFirestoreMap" -Context 5,40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 484ms:

  packages\lib_core\lib\src\models\project_patch.dart:10:// import of `ProjectPatch` would let the compiler accept 
`ProjectPatch.operator(...)`
  packages\lib_core\lib\src\models\project_patch.dart:11:// calls — which is exactly the bug we're trying to prevent. 
By making them three
  packages\lib_core\lib\src\models\project_patch.dart:12:// independent classes, the Dart import graph becomes the 
enforcement mechanism:
  packages\lib_core\lib\src\models\project_patch.dart:13://
  packages\lib_core\lib\src\models\project_patch.dart:14://   - `customer_app` imports ONLY `ProjectCustomerPatch` + 
`ProjectCustomerCancelPatch`
> packages\lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + 
`ProjectOperatorRevertPatch`
  packages\lib_core\lib\src\models\project_patch.dart:16://   - Cloud Functions import ONLY `ProjectSystemPatch`
  packages\lib_core\lib\src\models\project_patch.dart:17://
  packages\lib_core\lib\src\models\project_patch.dart:18:// Cross-imports are caught by 
`tools/audit_project_patch_imports.sh` in CI
  packages\lib_core\lib\src\models\project_patch.dart:19:// (PRD I6.12 AC #3) and by the negative compilation test at
  packages\lib_core\lib\src\models\project_patch.dart:20:// 
`test/fails_to_compile/customer_app_constructs_operator_patch.dart`.
  packages\lib_core\lib\src\models\project_patch.dart:21://
  packages\lib_core\lib\src\models\project_patch.dart:22:// The `ChatThread` and `UdhaarLedger` patches in 
`chat_thread_patch.dart` and
  packages\lib_core\lib\src\models\project_patch.dart:23:// `udhaar_ledger_patch.dart` follow the identical pattern.
  packages\lib_core\lib\src\models\project_patch.dart:24:// 
=============================================================================
  packages\lib_core\lib\src\models\project_patch.dart:25:
  packages\lib_core\lib\src\models\project_patch.dart:26:import 'package:freezed_annotation/freezed_annotation.dart';
  packages\lib_core\lib\src\models\project_patch.dart:27:
  packages\lib_core\lib\src\models\project_patch.dart:28:import 'line_item.dart';
  packages\lib_core\lib\src\models\project_patch.dart:29:import 'project.dart';
  packages\lib_core\lib\src\models\project_patch.dart:30:
  packages\lib_core\lib\src\models\project_patch.dart:31:part 'project_patch.freezed.dart';
  packages\lib_core\lib\src\models\project_patch.dart:32:
  packages\lib_core\lib\src\models\project_patch.dart:33:// 
-----------------------------------------------------------------------------
  packages\lib_core\lib\src\models\project_patch.dart:34:// Customer-owned patches
  packages\lib_core\lib\src\models\project_patch.dart:35:// 
-----------------------------------------------------------------------------
  packages\lib_core\lib\src\models\project_patch.dart:36:
  packages\lib_core\lib\src\models\project_patch.dart:37:/// Fields the customer_app is allowed to mutate on a Project 
document.
  packages\lib_core\lib\src\models\project_patch.dart:38:///
  packages\lib_core\lib\src\models\project_patch.dart:39:/// Partition per SAD §9 v1.0.4: customer-owned = `occasion` 
(at creation only),
  packages\lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are 
immutable-against-replay
  packages\lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and 
`unreadCountForCustomer` is monotonic.
  packages\lib_core\lib\src\models\project_patch.dart:42:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:43:class ProjectCustomerPatch with _$ProjectCustomerPatch {
  packages\lib_core\lib\src\models\project_patch.dart:44:  const factory ProjectCustomerPatch({
  packages\lib_core\lib\src\models\project_patch.dart:45:    /// Write-once at Project creation. Attempting to change 
after the Project
  packages\lib_core\lib\src\models\project_patch.dart:46:    /// is no longer in `draft` state is rejected by the 
security rule.
  packages\lib_core\lib\src\models\project_patch.dart:47:    String? occasion,
  packages\lib_core\lib\src\models\project_patch.dart:48:
  packages\lib_core\lib\src\models\project_patch.dart:49:    /// Reset to 0 by customer on project open. Monotonic — 
cannot increase
  packages\lib_core\lib\src\models\project_patch.dart:50:    /// from customer side (the incrementing happens via 
new-message Cloud
  packages\lib_core\lib\src\models\project_patch.dart:51:    /// Function writing to the operator's unread field, not 
the customer's).
  packages\lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
  packages\lib_core\lib\src\models\project_patch.dart:53:  }) = _ProjectCustomerPatch;
  packages\lib_core\lib\src\models\project_patch.dart:54:
  packages\lib_core\lib\src\models\project_patch.dart:55:  const ProjectCustomerPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:56:
  packages\lib_core\lib\src\models\project_patch.dart:57:  /// Converts to a Firestore-ready map with only the 
non-null fields set.
> packages\lib_core\lib\src\models\project_patch.dart:58:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:59:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\project_patch.dart:60:    if (occasion != null) out['occasion'] = occasion;
  packages\lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
  packages\lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
  packages\lib_core\lib\src\models\project_patch.dart:63:    }
  packages\lib_core\lib\src\models\project_patch.dart:64:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:65:  }
  packages\lib_core\lib\src\models\project_patch.dart:66:}
  packages\lib_core\lib\src\models\project_patch.dart:67:
  packages\lib_core\lib\src\models\project_patch.dart:68:/// The one cross-partition customer mutation: cancelling a 
draft Project.
  packages\lib_core\lib\src\models\project_patch.dart:69:/// Gated by a security rule that checks `resource.data.state 
== 'draft'`
  packages\lib_core\lib\src\models\project_patch.dart:70:/// (PRD I6.12 edge case #1). If the Project has advanced 
past draft, this
  packages\lib_core\lib\src\models\project_patch.dart:71:/// patch is rejected at the rule layer.
  packages\lib_core\lib\src\models\project_patch.dart:72:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:73:class ProjectCustomerCancelPatch with 
_$ProjectCustomerCancelPatch {
  packages\lib_core\lib\src\models\project_patch.dart:74:  const factory ProjectCustomerCancelPatch({
  packages\lib_core\lib\src\models\project_patch.dart:75:    @Default(ProjectState.cancelled) ProjectState state,
  packages\lib_core\lib\src\models\project_patch.dart:76:  }) = _ProjectCustomerCancelPatch;
  packages\lib_core\lib\src\models\project_patch.dart:77:
  packages\lib_core\lib\src\models\project_patch.dart:78:  const ProjectCustomerCancelPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:79:
> packages\lib_core\lib\src\models\project_patch.dart:80:  Map<String, Object?> toFirestoreMap() => <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:81:        'state': 'cancelled',
  packages\lib_core\lib\src\models\project_patch.dart:82:      };
  packages\lib_core\lib\src\models\project_patch.dart:83:}
  packages\lib_core\lib\src\models\project_patch.dart:84:
  packages\lib_core\lib\src\models\project_patch.dart:85:/// The second cross-partition customer mutation: committing 
a draft Project.
  packages\lib_core\lib\src\models\project_patch.dart:86:///
  packages\lib_core\lib\src\models\project_patch.dart:87:/// This is the PRD C3.4 "promote-to-operator-patch" — the 
customer_app writes
  packages\lib_core\lib\src\models\project_patch.dart:88:/// operator-partition fields (`state`, `totalAmount`, 
`committedAt`,
  packages\lib_core\lib\src\models\project_patch.dart:89:/// `customerPhone`, `customerDisplayName`) for this ONE 
gated transition.
  packages\lib_core\lib\src\models\project_patch.dart:90:///
  packages\lib_core\lib\src\models\project_patch.dart:91:/// Security rule gate: `state in ['draft', 'negotiating'] &&
  packages\lib_core\lib\src\models\project_patch.dart:92:/// request.auth.uid == resource.data.customerUid`.
  packages\lib_core\lib\src\models\project_patch.dart:93:///
  packages\lib_core\lib\src\models\project_patch.dart:94:/// **Phase 3 (2026-04-30):** the customer commit no longer 
pre-sets
> packages\lib_core\lib\src\models\project_patch.dart:95:/// `amountReceivedByShop`. That field stays at 0 from 
creation through
  packages\lib_core\lib\src\models\project_patch.dart:96:/// commit; it only becomes nonzero when the operator 
confirms cash/UPI/
  packages\lib_core\lib\src\models\project_patch.dart:97:/// transfer received via `applyOperatorMarkPaidPatch`. 
Pre-setting it here
  packages\lib_core\lib\src\models\project_patch.dart:98:/// would disarm the Triple Zero invariant on every later 
checkpoint.
  packages\lib_core\lib\src\models\project_patch.dart:99:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:100:class ProjectCustomerCommitPatch with 
_$ProjectCustomerCommitPatch {
  packages\lib_core\lib\src\models\project_patch.dart:101:  const factory ProjectCustomerCommitPatch({
  packages\lib_core\lib\src\models\project_patch.dart:102:    /// E.164 phone number from the OTP upgrade (null if OTP 
was skipped).
  packages\lib_core\lib\src\models\project_patch.dart:103:    String? customerPhone,
  packages\lib_core\lib\src\models\project_patch.dart:104:
  packages\lib_core\lib\src\models\project_patch.dart:105:    /// Display name captured during the OTP flow (null if 
unavailable).
  packages\lib_core\lib\src\models\project_patch.dart:106:    String? customerDisplayName,
  packages\lib_core\lib\src\models\project_patch.dart:107:  }) = _ProjectCustomerCommitPatch;
  packages\lib_core\lib\src\models\project_patch.dart:108:
  packages\lib_core\lib\src\models\project_patch.dart:109:  const ProjectCustomerCommitPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:110:
  packages\lib_core\lib\src\models\project_patch.dart:111:  /// Build the Firestore map. The caller 
(ProjectRepo.applyCustomerCommitPatch)
  packages\lib_core\lib\src\models\project_patch.dart:112:  /// supplies `totalAmount` computed from line items — this 
patch does not
  packages\lib_core\lib\src\models\project_patch.dart:113:  /// carry it because the repo transaction reads the 
authoritative line items
  packages\lib_core\lib\src\models\project_patch.dart:114:  /// from the server snapshot, not from client state.
> packages\lib_core\lib\src\models\project_patch.dart:115:  Map<String, Object?> toFirestoreMap({
  packages\lib_core\lib\src\models\project_patch.dart:116:    required int totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:117:  }) {
  packages\lib_core\lib\src\models\project_patch.dart:118:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:119:      'state': 'committed',
> packages\lib_core\lib\src\models\project_patch.dart:120:      // Phase 3: totalAmount is set at commit; 
amountReceivedByShop stays at
  packages\lib_core\lib\src\models\project_patch.dart:121:      // 0 until the operator confirms cash/UPI/transfer 
received. Setting it
  packages\lib_core\lib\src\models\project_patch.dart:122:      // here would disarm the Triple Zero invariant 
downstream.
  packages\lib_core\lib\src\models\project_patch.dart:123:      'totalAmount': totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:124:      if (customerPhone != null) 'customerPhone': 
customerPhone,
  packages\lib_core\lib\src\models\project_patch.dart:125:      if (customerDisplayName != null)
  packages\lib_core\lib\src\models\project_patch.dart:126:        'customerDisplayName': customerDisplayName,
  packages\lib_core\lib\src\models\project_patch.dart:127:    };
  packages\lib_core\lib\src\models\project_patch.dart:128:  }
  packages\lib_core\lib\src\models\project_patch.dart:129:}
  packages\lib_core\lib\src\models\project_patch.dart:130:
  packages\lib_core\lib\src\models\project_patch.dart:131:/// The third cross-partition customer mutation: recording a 
UPI payment claim.
  packages\lib_core\lib\src\models\project_patch.dart:132:///
  packages\lib_core\lib\src\models\project_patch.dart:133:/// **Phase 3 (2026-04-30):** customer self-attestation 
cannot move a project to
  packages\lib_core\lib\src\models\project_patch.dart:134:/// `paid` without an operator confirmation or a verified 
PSP webhook (future).
  packages\lib_core\lib\src\models\project_patch.dart:135:/// The claim parks the project in `awaiting_verification`; 
the operator then
  packages\lib_core\lib\src\models\project_patch.dart:136:/// verifies and runs `applyOperatorMarkPaidPatch` to 
advance to `paid`.
  packages\lib_core\lib\src\models\project_patch.dart:137:///
  packages\lib_core\lib\src\models\project_patch.dart:138:/// Security rule gate (D.2 branch (3)): source state == 
'committed', target
  packages\lib_core\lib\src\models\project_patch.dart:139:/// state == 'awaiting_verification', paymentMethod ∈ {upi, 
bank_transfer},
  packages\lib_core\lib\src\models\project_patch.dart:140:/// affectedKeys ⊆ {state, paymentMethod, customerVpa, 
updatedAt}.
  packages\lib_core\lib\src\models\project_patch.dart:141:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:142:class ProjectCustomerPaymentPatch with 
_$ProjectCustomerPaymentPatch {
  packages\lib_core\lib\src\models\project_patch.dart:143:  const factory ProjectCustomerPaymentPatch({
  packages\lib_core\lib\src\models\project_patch.dart:144:    /// UPI VPA the customer used (captured from the UPI 
intent return).
  packages\lib_core\lib\src\models\project_patch.dart:145:    String? customerVpa,
  packages\lib_core\lib\src\models\project_patch.dart:146:  }) = _ProjectCustomerPaymentPatch;
  packages\lib_core\lib\src\models\project_patch.dart:147:
  packages\lib_core\lib\src\models\project_patch.dart:148:  const ProjectCustomerPaymentPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:149:
> packages\lib_core\lib\src\models\project_patch.dart:150:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:151:    // Phase 3: customer self-attestation parks at 
awaiting_verification.
  packages\lib_core\lib\src\models\project_patch.dart:152:    // Operator's typed mark-paid is the only path to `paid`.
  packages\lib_core\lib\src\models\project_patch.dart:153:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:154:      'state': 'awaiting_verification',
  packages\lib_core\lib\src\models\project_patch.dart:155:      'paymentMethod': 'upi',
  packages\lib_core\lib\src\models\project_patch.dart:156:      if (customerVpa != null) 'customerVpa': customerVpa,
  packages\lib_core\lib\src\models\project_patch.dart:157:    };
  packages\lib_core\lib\src\models\project_patch.dart:158:  }
  packages\lib_core\lib\src\models\project_patch.dart:159:}
  packages\lib_core\lib\src\models\project_patch.dart:160:
  packages\lib_core\lib\src\models\project_patch.dart:161:/// Customer self-tags COD on a committed project.
  packages\lib_core\lib\src\models\project_patch.dart:162:///
  packages\lib_core\lib\src\models\project_patch.dart:163:/// **Phase 3 (2026-04-30):** COD is a payment-method tag 
only — state stays
  packages\lib_core\lib\src\models\project_patch.dart:164:/// `committed`. The project sits in the operator's queue 
with a "नकद —
  packages\lib_core\lib\src\models\project_patch.dart:165:/// डिलीवरी पर" badge; the operator marks paid (and 
increments
> packages\lib_core\lib\src\models\project_patch.dart:166:/// amountReceivedByShop) when cash is collected at handoff 
via
  packages\lib_core\lib\src\models\project_patch.dart:167:/// `applyOperatorMarkPaidPatch`.
  packages\lib_core\lib\src\models\project_patch.dart:168:///
  packages\lib_core\lib\src\models\project_patch.dart:169:/// Security rule gate (D.1 same-state COD branch): source 
state == 'committed',
  packages\lib_core\lib\src\models\project_patch.dart:170:/// target state == 'committed', paymentMethod == 'cod', 
affectedKeys ⊆
  packages\lib_core\lib\src\models\project_patch.dart:171:/// {paymentMethod, updatedAt}.
  packages\lib_core\lib\src\models\project_patch.dart:172:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:173:class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch 
{
  packages\lib_core\lib\src\models\project_patch.dart:174:  const factory ProjectCustomerCodPatch() = 
_ProjectCustomerCodPatch;
  packages\lib_core\lib\src\models\project_patch.dart:175:
  packages\lib_core\lib\src\models\project_patch.dart:176:  const ProjectCustomerCodPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:177:
> packages\lib_core\lib\src\models\project_patch.dart:178:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:179:    // Phase 3: paymentMethod-only; no state change.
  packages\lib_core\lib\src\models\project_patch.dart:180:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:181:      'paymentMethod': 'cod',
  packages\lib_core\lib\src\models\project_patch.dart:182:    };
  packages\lib_core\lib\src\models\project_patch.dart:183:  }
  packages\lib_core\lib\src\models\project_patch.dart:184:}
  packages\lib_core\lib\src\models\project_patch.dart:185:
  packages\lib_core\lib\src\models\project_patch.dart:186:/// The fifth cross-partition customer mutation: 
self-reporting bank transfer.
  packages\lib_core\lib\src\models\project_patch.dart:187:///
  packages\lib_core\lib\src\models\project_patch.dart:188:/// PRD C3.7 — committed → awaiting_verification transition. 
The shopkeeper
  packages\lib_core\lib\src\models\project_patch.dart:189:/// must manually verify the transfer and move to `paid`.
  packages\lib_core\lib\src\models\project_patch.dart:190:/// Security rule gate: `state == 'committed' &&
  packages\lib_core\lib\src\models\project_patch.dart:191:/// request.auth.uid == resource.data.customerUid`.
  packages\lib_core\lib\src\models\project_patch.dart:192:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:193:class ProjectCustomerBankTransferPatch with 
_$ProjectCustomerBankTransferPatch {
  packages\lib_core\lib\src\models\project_patch.dart:194:  const factory ProjectCustomerBankTransferPatch() =
  packages\lib_core\lib\src\models\project_patch.dart:195:      _ProjectCustomerBankTransferPatch;
  packages\lib_core\lib\src\models\project_patch.dart:196:
  packages\lib_core\lib\src\models\project_patch.dart:197:  const ProjectCustomerBankTransferPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:198:
> packages\lib_core\lib\src\models\project_patch.dart:199:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:200:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:201:      'state': 'awaiting_verification',
  packages\lib_core\lib\src\models\project_patch.dart:202:      'paymentMethod': 'bank_transfer',
  packages\lib_core\lib\src\models\project_patch.dart:203:    };
  packages\lib_core\lib\src\models\project_patch.dart:204:  }
  packages\lib_core\lib\src\models\project_patch.dart:205:}
  packages\lib_core\lib\src\models\project_patch.dart:206:
  packages\lib_core\lib\src\models\project_patch.dart:207:// 
-----------------------------------------------------------------------------
  packages\lib_core\lib\src\models\project_patch.dart:208:// Operator-owned patches
  packages\lib_core\lib\src\models\project_patch.dart:209:// 
-----------------------------------------------------------------------------
  packages\lib_core\lib\src\models\project_patch.dart:210:
  packages\lib_core\lib\src\models\project_patch.dart:211:/// Fields the shopkeeper_app is allowed to mutate on a 
Project document.
  packages\lib_core\lib\src\models\project_patch.dart:212:///
  packages\lib_core\lib\src\models\project_patch.dart:213:/// Partition per SAD §9 v1.0.4. Includes the Triple Zero 
invariant field
> packages\lib_core\lib\src\models\project_patch.dart:214:/// `amountReceivedByShop` which customer code paths MUST 
NOT write.
  packages\lib_core\lib\src\models\project_patch.dart:215:@freezed
> packages\lib_core\lib\src\models\project_patch.dart:216:class ProjectOperatorPatch with _$ProjectOperatorPatch {
> packages\lib_core\lib\src\models\project_patch.dart:217:  const factory ProjectOperatorPatch({
  packages\lib_core\lib\src\models\project_patch.dart:218:    ProjectState? state,
  packages\lib_core\lib\src\models\project_patch.dart:219:    int? totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:220:
  packages\lib_core\lib\src\models\project_patch.dart:221:    /// Triple Zero invariant — at `paid` state, must equal 
`totalAmount`.
  packages\lib_core\lib\src\models\project_patch.dart:222:    /// CI cross-tenant integrity test verifies this 
invariant every PR.
> packages\lib_core\lib\src\models\project_patch.dart:223:    int? amountReceivedByShop,
  packages\lib_core\lib\src\models\project_patch.dart:224:    List<LineItem>? lineItems,
  packages\lib_core\lib\src\models\project_patch.dart:225:    DateTime? committedAt,
  packages\lib_core\lib\src\models\project_patch.dart:226:    DateTime? paidAt,
  packages\lib_core\lib\src\models\project_patch.dart:227:    DateTime? deliveredAt,
  packages\lib_core\lib\src\models\project_patch.dart:228:    DateTime? closedAt,
  packages\lib_core\lib\src\models\project_patch.dart:229:    String? customerDisplayName,
  packages\lib_core\lib\src\models\project_patch.dart:230:    String? customerPhone,
  packages\lib_core\lib\src\models\project_patch.dart:231:    String? customerVpa,
  packages\lib_core\lib\src\models\project_patch.dart:232:    String? decisionCircleId,
  packages\lib_core\lib\src\models\project_patch.dart:233:    String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
> packages\lib_core\lib\src\models\project_patch.dart:236:  }) = _ProjectOperatorPatch;
  packages\lib_core\lib\src\models\project_patch.dart:237:
> packages\lib_core\lib\src\models\project_patch.dart:238:  const ProjectOperatorPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:239:
> packages\lib_core\lib\src\models\project_patch.dart:240:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:241:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\project_patch.dart:242:    if (state != null) out['state'] = state!.name;
  packages\lib_core\lib\src\models\project_patch.dart:243:    if (totalAmount != null) out['totalAmount'] = 
totalAmount;
> packages\lib_core\lib\src\models\project_patch.dart:244:    if (amountReceivedByShop != null) {
> packages\lib_core\lib\src\models\project_patch.dart:245:      out['amountReceivedByShop'] = amountReceivedByShop;
  packages\lib_core\lib\src\models\project_patch.dart:246:    }
  packages\lib_core\lib\src\models\project_patch.dart:247:    if (lineItems != null) {
  packages\lib_core\lib\src\models\project_patch.dart:248:      out['lineItems'] = lineItems!.map((e) => 
e.toJson()).toList();
  packages\lib_core\lib\src\models\project_patch.dart:249:    }
  packages\lib_core\lib\src\models\project_patch.dart:250:    if (committedAt != null) out['committedAt'] = 
committedAt;
  packages\lib_core\lib\src\models\project_patch.dart:251:    if (paidAt != null) out['paidAt'] = paidAt;
  packages\lib_core\lib\src\models\project_patch.dart:252:    if (deliveredAt != null) out['deliveredAt'] = 
deliveredAt;
  packages\lib_core\lib\src\models\project_patch.dart:253:    if (closedAt != null) out['closedAt'] = closedAt;
  packages\lib_core\lib\src\models\project_patch.dart:254:    if (customerDisplayName != null) {
  packages\lib_core\lib\src\models\project_patch.dart:255:      out['customerDisplayName'] = customerDisplayName;
  packages\lib_core\lib\src\models\project_patch.dart:256:    }
  packages\lib_core\lib\src\models\project_patch.dart:257:    if (customerPhone != null) out['customerPhone'] = 
customerPhone;
  packages\lib_core\lib\src\models\project_patch.dart:258:    if (customerVpa != null) out['customerVpa'] = 
customerVpa;
  packages\lib_core\lib\src\models\project_patch.dart:259:    if (decisionCircleId != null) out['decisionCircleId'] = 
decisionCircleId;
  packages\lib_core\lib\src\models\project_patch.dart:260:    if (paymentMethod != null) out['paymentMethod'] = 
paymentMethod;
  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
  packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.dart:264:    }
  packages\lib_core\lib\src\models\project_patch.dart:265:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:266:  }
  packages\lib_core\lib\src\models\project_patch.dart:267:}
  packages\lib_core\lib\src\models\project_patch.dart:268:
  packages\lib_core\lib\src\models\project_patch.dart:269:/// Operator's typed payment confirmation. Per Phase 3 
(2026-04-30), this is
  packages\lib_core\lib\src\models\project_patch.dart:270:/// the ONLY repo path that can move a project to `paid`. 
The repo transaction:
  packages\lib_core\lib\src\models\project_patch.dart:271:///   1. Asserts state ∈ {committed, awaiting_verification}
  packages\lib_core\lib\src\models\project_patch.dart:272:///   2. Asserts paymentMethod ∈ {cash, upi, cod, 
bank_transfer}
  packages\lib_core\lib\src\models\project_patch.dart:273:///   3. Reads totalAmount from server snapshot
> packages\lib_core\lib\src\models\project_patch.dart:274:///   4. Writes state=paid, 
amountReceivedByShop=totalAmount, paidAt=server,
  packages\lib_core\lib\src\models\project_patch.dart:275:///      paymentMethod=arg in one atomic write.
  packages\lib_core\lib\src\models\project_patch.dart:276:///
  packages\lib_core\lib\src\models\project_patch.dart:277:/// Triple Zero invariant becomes non-trivial: the field 
flips from 0 to
  packages\lib_core\lib\src\models\project_patch.dart:278:/// totalAmount only at this moment, and only by an 
authenticated operator.
  packages\lib_core\lib\src\models\project_patch.dart:279:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:280:class ProjectOperatorMarkPaidPatch with 
_$ProjectOperatorMarkPaidPatch {
  packages\lib_core\lib\src\models\project_patch.dart:281:  const factory ProjectOperatorMarkPaidPatch({
  packages\lib_core\lib\src\models\project_patch.dart:282:    /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
  packages\lib_core\lib\src\models\project_patch.dart:283:    required String paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:284:  }) = _ProjectOperatorMarkPaidPatch;
  packages\lib_core\lib\src\models\project_patch.dart:285:
  packages\lib_core\lib\src\models\project_patch.dart:286:  const ProjectOperatorMarkPaidPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:287:
  packages\lib_core\lib\src\models\project_patch.dart:288:  static const _allowedMethods = {'cash', 'upi', 'cod', 
'bank_transfer'};
  packages\lib_core\lib\src\models\project_patch.dart:289:
  packages\lib_core\lib\src\models\project_patch.dart:290:  bool get hasValidMethod => 
_allowedMethods.contains(paymentMethod);
  packages\lib_core\lib\src\models\project_patch.dart:291:
  packages\lib_core\lib\src\models\project_patch.dart:292:  /// The repo supplies `totalAmount` from the server 
snapshot — never the
  packages\lib_core\lib\src\models\project_patch.dart:293:  /// client. Mirrors the commit patch's 
totalAmount-from-snapshot pattern.
> packages\lib_core\lib\src\models\project_patch.dart:294:  Map<String, Object?> toFirestoreMap({
  packages\lib_core\lib\src\models\project_patch.dart:295:    required int totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:296:  }) {
  packages\lib_core\lib\src\models\project_patch.dart:297:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:298:      'state': 'paid',
> packages\lib_core\lib\src\models\project_patch.dart:299:      'amountReceivedByShop': totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:300:      'paymentMethod': paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:301:    };
  packages\lib_core\lib\src\models\project_patch.dart:302:  }
  packages\lib_core\lib\src\models\project_patch.dart:303:}
  packages\lib_core\lib\src\models\project_patch.dart:304:
  packages\lib_core\lib\src\models\project_patch.dart:305:/// Operator's typed close patch. Phase 3: re-asserts the 
Triple Zero
  packages\lib_core\lib\src\models\project_patch.dart:306:/// invariant transactionally before writing closedAt. 
Replaces the generic
  packages\lib_core\lib\src\models\project_patch.dart:307:/// applyOperatorPatch(state: closed) callsite.
  packages\lib_core\lib\src\models\project_patch.dart:308:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:309:class ProjectOperatorClosePatch with 
_$ProjectOperatorClosePatch {
  packages\lib_core\lib\src\models\project_patch.dart:310:  const factory ProjectOperatorClosePatch() = 
_ProjectOperatorClosePatch;
  packages\lib_core\lib\src\models\project_patch.dart:311:
  packages\lib_core\lib\src\models\project_patch.dart:312:  const ProjectOperatorClosePatch._();
  packages\lib_core\lib\src\models\project_patch.dart:313:
> packages\lib_core\lib\src\models\project_patch.dart:314:  Map<String, Object?> toFirestoreMap() => <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:315:        'state': 'closed',
  packages\lib_core\lib\src\models\project_patch.dart:316:      };
  packages\lib_core\lib\src\models\project_patch.dart:317:}
  packages\lib_core\lib\src\models\project_patch.dart:318:
  packages\lib_core\lib\src\models\project_patch.dart:319:/// Operator cross-partition mutation: reverting a committed 
Project back to
  packages\lib_core\lib\src\models\project_patch.dart:320:/// `draft` (PRD I6.12 edge case #2). Writes an audit log 
entry to
  packages\lib_core\lib\src\models\project_patch.dart:321:/// `shops/{shopId}/audit/{eventId}` as part of the same 
transaction.
  packages\lib_core\lib\src\models\project_patch.dart:322:///
  packages\lib_core\lib\src\models\project_patch.dart:323:/// **Revert discipline (fixed Sprint 2.1 code review 
finding B1):** ALL
  packages\lib_core\lib\src\models\project_patch.dart:324:/// downstream state timestamps AND the Triple Zero 
invariant field must
  packages\lib_core\lib\src\models\project_patch.dart:325:/// be nulled when reverting, otherwise a Project that was 
paid/delivered/
  packages\lib_core\lib\src\models\project_patch.dart:326:/// closed and then reverted to draft would carry stale 
timestamps from
  packages\lib_core\lib\src\models\project_patch.dart:327:/// its prior state machine path. The security rule at §6 
enforces
  packages\lib_core\lib\src\models\project_patch.dart:328:/// `state == 'draft'` → `paidAt == null AND deliveredAt == 
null AND
> packages\lib_core\lib\src\models\project_patch.dart:329:/// closedAt == null AND amountReceivedByShop == 0`.
  packages\lib_core\lib\src\models\project_patch.dart:330:@freezed
> packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
_$ProjectOperatorRevertPatch {
> packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
> packages\lib_core\lib\src\models\project_patch.dart:333:    required String revertedByUid,
  packages\lib_core\lib\src\models\project_patch.dart:334:    required String reason,
> packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
  packages\lib_core\lib\src\models\project_patch.dart:336:
> packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:338:
> packages\lib_core\lib\src\models\project_patch.dart:339:  Map<String, Object?> toFirestoreMap() => <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:340:        'state': 'draft',
  packages\lib_core\lib\src\models\project_patch.dart:341:        // Null every downstream timestamp — the revert 
returns the Project
  packages\lib_core\lib\src\models\project_patch.dart:342:        // to the draft state machine root, so any 
paidAt/deliveredAt/
  packages\lib_core\lib\src\models\project_patch.dart:343:        // closedAt recorded under the committed subtree is 
now invalid.
  packages\lib_core\lib\src\models\project_patch.dart:344:        'committedAt': null,
  packages\lib_core\lib\src\models\project_patch.dart:345:        'paidAt': null,
  packages\lib_core\lib\src\models\project_patch.dart:346:        'deliveredAt': null,
  packages\lib_core\lib\src\models\project_patch.dart:347:        'closedAt': null,
  packages\lib_core\lib\src\models\project_patch.dart:348:        // Reset the Triple Zero invariant field. A paid 
Project reverted
> packages\lib_core\lib\src\models\project_patch.dart:349:        // to draft must not carry a non-zero 
amountReceivedByShop because
  packages\lib_core\lib\src\models\project_patch.dart:350:        // the `paid` state is no longer reachable from 
`draft` without
  packages\lib_core\lib\src\models\project_patch.dart:351:        // going through C3.5 UPI payment flow again.
> packages\lib_core\lib\src\models\project_patch.dart:352:        'amountReceivedByShop': 0,
  packages\lib_core\lib\src\models\project_patch.dart:353:        // Audit trail — who reverted and why (written 
alongside the
  packages\lib_core\lib\src\models\project_patch.dart:354:        // transaction that modifies the Project doc).
> packages\lib_core\lib\src\models\project_patch.dart:355:        'revertedByUid': revertedByUid,
> packages\lib_core\lib\src\models\project_patch.dart:356:        'revertReason': reason,
  packages\lib_core\lib\src\models\project_patch.dart:357:      };
  packages\lib_core\lib\src\models\project_patch.dart:358:}
  packages\lib_core\lib\src\models\project_patch.dart:359:
  packages\lib_core\lib\src\models\project_patch.dart:360:// 
-----------------------------------------------------------------------------
  packages\lib_core\lib\src\models\project_patch.dart:361:// System-owned patches (Cloud Functions only)
  packages\lib_core\lib\src\models\project_patch.dart:362:// 
-----------------------------------------------------------------------------
  packages\lib_core\lib\src\models\project_patch.dart:363:
  packages\lib_core\lib\src\models\project_patch.dart:364:/// Fields only Cloud Functions are allowed to mutate on a 
Project document.
  packages\lib_core\lib\src\models\project_patch.dart:365:/// All three fields maintain monotonic invariants — 
`lastMessageAt` uses
  packages\lib_core\lib\src\models\project_patch.dart:366:/// `FieldValue.serverTimestamp()` + transactional get per 
SAD §9 invariant #3.
  packages\lib_core\lib\src\models\project_patch.dart:367:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:368:class ProjectSystemPatch with _$ProjectSystemPatch {
  packages\lib_core\lib\src\models\project_patch.dart:369:  const factory ProjectSystemPatch({
  packages\lib_core\lib\src\models\project_patch.dart:370:    String? lastMessagePreview,
  packages\lib_core\lib\src\models\project_patch.dart:371:    DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project_patch.dart:372:    DateTime? updatedAt,
  packages\lib_core\lib\src\models\project_patch.dart:373:  }) = _ProjectSystemPatch;
  packages\lib_core\lib\src\models\project_patch.dart:374:
  packages\lib_core\lib\src\models\project_patch.dart:375:  const ProjectSystemPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:376:
> packages\lib_core\lib\src\models\project_patch.dart:377:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:378:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\project_patch.dart:379:    if (lastMessagePreview != null) {
  packages\lib_core\lib\src\models\project_patch.dart:380:      out['lastMessagePreview'] = lastMessagePreview;
  packages\lib_core\lib\src\models\project_patch.dart:381:    }
  packages\lib_core\lib\src\models\project_patch.dart:382:    if (lastMessageAt != null) out['lastMessageAt'] = 
lastMessageAt;
  packages\lib_core\lib\src\models\project_patch.dart:383:    if (updatedAt != null) out['updatedAt'] = updatedAt;
  packages\lib_core\lib\src\models\project_patch.dart:384:    return out;
  packages\lib_core\lib\src\models\project_patch.dart:385:  }
  packages\lib_core\lib\src\models\project_patch.dart:386:}



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content firestore.rules; for($i=560;$i -le 720;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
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
 631:                            // Same-state OR forward state transition through the
 632:                            // canonical state machine (excluding any â†’ draft).
 633:                            request.resource.data.state == resource.data.state
 634:                            || (isValidProjectStateTransition(
 635:                                  resource.data.state,
 636:                                  request.resource.data.state
 637:                                )
 638:                                && request.resource.data.state != 'draft')
 639:                            ||
 640:                            // Phase 6 revert path. Target state is 'draft'. Source
 641:                            // is enumerated explicitly â€” only states with semantic
 642:                            // operator-revertability. `cancelled` is terminal and
 643:                            // is intentionally excluded (Codex Phase 6 r1 #1):
 644:                            // a cancelled project that has no outgoing state-
 645:                            // machine transition should not be implicitly
 646:                            // resurrected via revert. Lifts the
 647:                            // isValidProjectStateTransition restriction so the
 648:                            // operator may revert from paid / delivering / closed
 649:                            // / awaiting_verification (which the helper alone
 650:                            // would block).
 651:                            //
 652:                            // Strict required fields:
 653:                            //   - revertedByUid == caller (audit identity)
 654:                            //   - revertReason present
 655:                            //   - amountReceivedByShop == 0   (Triple Zero reset)
 656:                            //   - paidAt / committedAt / deliveredAt / closedAt
 657:                            //     all == null
 658:                            // The audit row at /shops/{shopId}/system/
 659:                            // project_reverts/history/{auditId} is best-effort
 660:                            // (see that rule); rules cannot force its creation.
 661:                            (request.resource.data.state == 'draft'
 662:                             && resource.data.state in [
 663:                                  'negotiating', 'committed', 'paid',
 664:                                  'delivering', 'closed',
 665:                                  'awaiting_verification'
 666:                                ]
 667:                             && request.resource.data.revertedByUid == request.auth.uid
 668:                             && 'revertReason' in request.resource.data
 669:                             && request.resource.data.amountReceivedByShop == 0
 670:                             && request.resource.data.paidAt == null
 671:                             && request.resource.data.committedAt == null
 672:                             && request.resource.data.deliveredAt == null
 673:                             && request.resource.data.closedAt == null)
 674:                          )
 675:                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 676:                               // ProjectOperatorPatch fields
 677:                               'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
 678:                               'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
 679:                               'customerDisplayName', 'customerPhone', 'customerVpa',
 680:                               'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
 681:                               'unreadCountForShopkeeper',
 682:                               // ProjectOperatorRevertPatch audit fields
 683:                               'revertedByUid', 'revertReason',
 684:                               // updatedAt: injected by ProjectRepo.applyOperatorPatch()
 685:                               'updatedAt',
 686:                               // Phase 3 migration targets: voice-note preview written client-side
 687:                               'lastMessagePreview', 'lastMessageAt'
 688:                             ]))
 689:                       );
 690: 
 691:         // Customers can delete their own DRAFT projects (removing last item).
 692:         // Non-draft projects are never deleted (audit trail requirement).
 693:         allow delete: if isSignedIn()
 694:                       && resource.data.customerUid == request.auth.uid
 695:                       && resource.data.state == 'draft';
 696:       }
 697: 
 698:       // ---------------------------------------------------------------------
 699:       // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
 700:       // 1:1 chat per project (threadId == projectId).
 701:       // Metadata doc: participantUids, unread counts, last message preview.
 702:       // ---------------------------------------------------------------------
 703: 
 704:       match /chatThreads/{threadId} {
 705:         // Read: customer reads their own thread via customerUid match (works for
 706:         // anonymous users who have no shopId claim); operators read all threads
 707:         // in their shop via isShopOperator (which checks the shopId token claim).
 708:         // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
 709:         // able to read shop A's threads before this fix.
 710:         allow read: if isSignedIn()
 711:                     && (resource.data.customerUid == request.auth.uid
 712:                         || isShopOperator(shopId));
 713: 
 714:         // Create: thread owner must be the caller; cross-shop callers blocked.
 715:         // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
 716:         allow create: if isSignedIn()
 717:                       && shopIdMatches(shopId)
 718:                       && shopIsWritable(shopId)
 719:                       && request.resource.data.customerUid == request.auth.uid
 720:                       && callerShopMatchesOrUnset(shopId);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content firestore.rules; for($i=880;$i -le 990;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 393ms:
 880:         // auto-create-on-first-draft, well within 30-read budget.
 881:         //
 882:         // OUT OF SCOPE â€” full anonymous-write-surface closure remains a
 883:         // Phase 9+ App Check + CF migration concern. This phase only closes
 884:         // the DC-specific orphan / cross-customer sub-surface.
 885:         allow create: if isSignedIn()
 886:                       && shopIdMatches(shopId)
 887:                       && shopIsWritable(shopId)
 888:                       && callerShopMatchesOrUnset(shopId)
 889:                       && exists(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId))
 890:                       && get(/databases/$(database)/documents/shops/$(shopId)/projects/$(dcId)).data.customerUid == request.auth.uid
 891:                       && request.resource.data.projectId == dcId
 892:                       && request.resource.data.shopId == shopId
 893:                       && request.resource.data.primaryCustomerUid == request.auth.uid
 894:                       && request.resource.data.keys().hasOnly([
 895:                            'projectId', 'shopId', 'primaryCustomerUid',
 896:                            'participants', 'createdAt'
 897:                          ]);
 898: 
 899:         // Update: shop members (operators) OR the DC's primary customer.
 900:         // shopId / projectId / primaryCustomerUid are ownership fields â€”
 901:         // not in allowlist; only personas / updatedAt / lastActivityAt /
 902:         // inviteState can change post-create.
 903:         //
 904:         // Phase 5C r2 (Codex r6 #1): added customer-owned update path so
 905:         // returning phone-verified customers (no shopId claim) can edit
 906:         // their own DC's personas/inviteState. Same callerShopMatchesOrUnset
 907:         // gate as the read rule above, plus the field-level allowlist still
 908:         // blocks identity rewrites.
 909:         allow update: if isSignedIn()
 910:                       && shopIdMatches(shopId)
 911:                       && shopIsWritable(shopId)
 912:                       && (
 913:                         isShopMember(shopId)
 914:                         || (resource.data.primaryCustomerUid == request.auth.uid
 915:                             && callerShopMatchesOrUnset(shopId))
 916:                       )
 917:                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 918:                            'personas', 'updatedAt', 'lastActivityAt', 'inviteState'
 919:                          ]);
 920: 
 921:         allow delete: if false;
 922:       }
 923: 
 924:       // ---------------------------------------------------------------------
 925:       // /shops/{shopId}/golden_hour_photos/{photoId} â€” per PRD S4.5
 926:       // Metadata for Golden Hour photo captures. Actual files in Cloudinary.
 927:       // ---------------------------------------------------------------------
 928: 
 929:       match /golden_hour_photos/{photoId} {
 930:         allow read: if isSignedIn();
 931:         allow create, update: if isShopOperator(shopId)
 932:                               && shopIdMatches(shopId)
 933:                               && shopIsWritable(shopId);
 934:         allow delete: if false;
 935:       }
 936: 
 937:       // ---------------------------------------------------------------------
 938:       // /shops/{shopId}/telemetry/{docId} â€” per PRD S4.16
 939:       // Media spend counters, usage metrics. Written by adapter + Cloud Fn.
 940:       // ---------------------------------------------------------------------
 941: 
 942:       match /telemetry/{docId} {
 943:         allow read: if isShopOperator(shopId);
 944:         allow write: if isShopOperator(shopId) && shopIsWritable(shopId);
 945:       }
 946: 
 947:       // ---------------------------------------------------------------------
 948:       // /shops/{shopId}/today_tasks/{taskId} â€” per PRD S4.13
 949:       // Per-operator daily task completion tracking.
 950:       // ---------------------------------------------------------------------
 951: 
 952:       match /today_tasks/{taskId} {
 953:         allow read: if isShopOperator(shopId);
 954:         allow create, update: if isShopOperator(shopId)
 955:                               && shopIsWritable(shopId);
 956:         allow delete: if false;
 957:       }
 958: 
 959:       // ---------------------------------------------------------------------
 960:       // /shops/{shopId}/system/project_reverts/history/{auditId} â€” Phase 6
 961:       //
 962:       // Append-only audit trail for operator revert events. Written
 963:       // client-side by ProjectRepo.applyOperatorRevertPatch in the same
 964:       // transaction as the project state change.
 965:       //
 966:       // BEST-EFFORT defense-in-depth â€” NOT authoritative. A cooperating
 967:       // operator using applyOperatorRevertPatch produces both the project
 968:       // state change AND the audit row atomically. A hostile operator
 969:       // reaching the REST API directly can write the project state change
 970:       // without writing the audit row â€” rules cannot force creation of a
 971:       // sibling document. Append-only protections (`update, delete: if
 972:       // false`) make tampering with existing rows impossible. Authoritative
 973:       // audit requires a Firestore-trigger Cloud Function on /projects
 974:       // onDocumentUpdated; queued for Phase 9+.
 975:       // ---------------------------------------------------------------------
 976: 
 977:       match /system/project_reverts {
 978:         allow read, write: if false;
 979: 
 980:         match /history/{auditId} {
 981:           allow read: if isYugmaAdmin() || isShopOperator(shopId);
 982:           // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
 983:           // not require presence; combine with hasAll to require the full
 984:           // 8-field shape, and verify auditId matches the path. Append-only
 985:           // means malformed rows cannot be repaired, so reject incomplete
 986:           // writes at create time.
 987:           allow create: if isShopOperator(shopId)
 988:                         && shopIsWritable(shopId)
 989:                         && request.resource.data.auditId == auditId
 990:                         && request.resource.data.shopId == shopId

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content firestore.rules; for($i=987;$i -le 1025;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
 987:           allow create: if isShopOperator(shopId)
 988:                         && shopIsWritable(shopId)
 989:                         && request.resource.data.auditId == auditId
 990:                         && request.resource.data.shopId == shopId
 991:                         && request.resource.data.revertedByUid == request.auth.uid
 992:                         && request.resource.data.keys().hasAll([
 993:                              'auditId', 'projectId', 'shopId', 'revertedByUid',
 994:                              'reason', 'previousState',
 995:                              'previousAmountReceivedByShop', 'revertedAt'
 996:                            ])
 997:                         && request.resource.data.keys().hasOnly([
 998:                              'auditId', 'projectId', 'shopId', 'revertedByUid',
 999:                              'reason', 'previousState',
1000:                              'previousAmountReceivedByShop', 'revertedAt'
1001:                            ]);
1002:           allow update, delete: if false;
1003:         }
1004:       }
1005:     }
1006: 
1007:     // -------------------------------------------------------------------------
1008:     // /system/{docId} â€” Audit trail and system state (SEC006 fix)
1009:     // Written exclusively by Cloud Functions via Admin SDK.
1010:     // Readable by bhaiya for operational visibility (admin dashboard).
1011:     // -------------------------------------------------------------------------
1012: 
1013:     match /system/{docId} {
1014:       allow read: if isYugmaAdmin();
1015:       allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
1016: 
1017:       match /{subcollection=**} {
1018:         allow read: if isYugmaAdmin();
1019:         allow write: if false;
1020:       }
1021:     }
1022: 
1023:     // -------------------------------------------------------------------------
1024:     // /operators/{uid} â€” Shopkeeper / son / munshi mapping
1025:     // Created by signupNewOperator Cloud Function only.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content firestore.rules; for($i=1;$i -le 180;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 4a928454801d4cabb0df9c1ca4513d50451768f9:firestore.rules | Select-Object -Index (620..690) | ForEach-Object -Begin {$i=621} -Process { '"'{0,4}: {1}' -f "'$i,$_ ; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 471ms:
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
 661:       // /shops/{shopId}/chatThreads/{threadId} — per PRD P2.4, SAD §5
 662:       // 1:1 chat per project (threadId == projectId).
 663:       // Metadata doc: participantUids, unread counts, last message preview.
 664:       // ---------------------------------------------------------------------
 665: 
 666:       match /chatThreads/{threadId} {
 667:         // Read: customer reads their own thread via customerUid match (works for
 668:         // anonymous users who have no shopId claim); operators read all threads
 669:         // in their shop via isShopOperator (which checks the shopId token claim).
 670:         // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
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
 685:         // shopId/customerUid/threadId are ownership fields — not in allowlist.
 686:         allow update: if isSignedIn()
 687:                       && shopIsWritable(shopId)
 688:                       && (resource.data.customerUid == request.auth.uid
 689:                           || isShopOperator(shopId))
 690:                       && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
 691:                            'unreadCountForCustomer', 'unreadCountForOperator',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "function isValidProjectStateTransition" -Context 0,80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:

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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command Get-ChildItem in C:\Alok\Business Projects\Almira-Project
 succeeded in 507ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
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
-a----          5/1/2026   8:53 PM         295058 firestore-debug.log                                                  
-a----         4/12/2026   8:42 PM           1578 firestore.indexes.json                                               
-a----          5/1/2026   8:51 PM          56896 firestore.rules                                                      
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9 -- .remember/remember.md' in C:\Alok\Business Projects\Almira-Project
 succeeded in 383ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content firestore.rules; for($i=473;$i -le 530;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 393ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/test/cross_tenant_integrity_test.dart -TotalCount 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 397ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path packages/lib_core/test/cross_tenant_integrity_test.dart -Pattern "fakeFirestore|repo =" -Context 5,20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 438ms:

  packages\lib_core\test\cross_tenant_integrity_test.dart:279:    // 
-------------------------------------------------------------------------
  packages\lib_core\test\cross_tenant_integrity_test.dart:280:    // ProjectRepo partition enforcement — 
fake_cloud_firestore shape test
  packages\lib_core\test\cross_tenant_integrity_test.dart:281:    // 
-------------------------------------------------------------------------
  packages\lib_core\test\cross_tenant_integrity_test.dart:282:
  packages\lib_core\test\cross_tenant_integrity_test.dart:283:    group('ProjectRepo enforces partition at write 
time', () {
> packages\lib_core\test\cross_tenant_integrity_test.dart:284:      late FakeFirebaseFirestore fakeFirestore;
  packages\lib_core\test\cross_tenant_integrity_test.dart:285:      late ProjectRepo repo;
  packages\lib_core\test\cross_tenant_integrity_test.dart:286:
  packages\lib_core\test\cross_tenant_integrity_test.dart:287:      setUp(() {
> packages\lib_core\test\cross_tenant_integrity_test.dart:288:        fakeFirestore = FakeFirebaseFirestore();
> packages\lib_core\test\cross_tenant_integrity_test.dart:289:        repo = ProjectRepo(
> packages\lib_core\test\cross_tenant_integrity_test.dart:290:          firestore: fakeFirestore,
  packages\lib_core\test\cross_tenant_integrity_test.dart:291:          shopIdProvider: const 
ShopIdProvider('sunil-trading-company'),
  packages\lib_core\test\cross_tenant_integrity_test.dart:292:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:293:      });
  packages\lib_core\test\cross_tenant_integrity_test.dart:294:
  packages\lib_core\test\cross_tenant_integrity_test.dart:295:      test('applyOperatorRevertPatch writes audit row 
scoped to caller shopId (Phase 6)', () async {
  packages\lib_core\test\cross_tenant_integrity_test.dart:296:        // Cross-tenant shape invariant: the audit row 
written by
  packages\lib_core\test\cross_tenant_integrity_test.dart:297:        // applyOperatorRevertPatch must live under the 
SAME shopId path
  packages\lib_core\test\cross_tenant_integrity_test.dart:298:        // that the project does. Proves the new method 
respects the
  packages\lib_core\test\cross_tenant_integrity_test.dart:299:        // tenant scoping that the rest of ProjectRepo 
enforces.
  packages\lib_core\test\cross_tenant_integrity_test.dart:300:        const shopId = 'sunil-trading-company';
> packages\lib_core\test\cross_tenant_integrity_test.dart:301:        await fakeFirestore
  packages\lib_core\test\cross_tenant_integrity_test.dart:302:            .collection('shops')
  packages\lib_core\test\cross_tenant_integrity_test.dart:303:            .doc(shopId)
  packages\lib_core\test\cross_tenant_integrity_test.dart:304:            .collection('projects')
  packages\lib_core\test\cross_tenant_integrity_test.dart:305:            .doc('p-revert-shape')
  packages\lib_core\test\cross_tenant_integrity_test.dart:306:            .set(<String, Object?>{
  packages\lib_core\test\cross_tenant_integrity_test.dart:307:          'projectId': 'p-revert-shape',
  packages\lib_core\test\cross_tenant_integrity_test.dart:308:          'shopId': shopId,
  packages\lib_core\test\cross_tenant_integrity_test.dart:309:          'customerUid': 'alice',
  packages\lib_core\test\cross_tenant_integrity_test.dart:310:          'customerId': 'alice',
  packages\lib_core\test\cross_tenant_integrity_test.dart:311:          'state': 'committed',
  packages\lib_core\test\cross_tenant_integrity_test.dart:312:          'totalAmount': 500,
  packages\lib_core\test\cross_tenant_integrity_test.dart:313:          'amountReceivedByShop': 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:314:          'committedAt': DateTime.now(),
  packages\lib_core\test\cross_tenant_integrity_test.dart:315:        });
  packages\lib_core\test\cross_tenant_integrity_test.dart:316:
  packages\lib_core\test\cross_tenant_integrity_test.dart:317:        await repo.applyOperatorRevertPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:318:          'p-revert-shape',
  packages\lib_core\test\cross_tenant_integrity_test.dart:319:          const ProjectOperatorRevertPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:320:            revertedByUid: 'op-shape',
  packages\lib_core\test\cross_tenant_integrity_test.dart:321:            reason: 'shape test',
  packages\lib_core\test\cross_tenant_integrity_test.dart:322:          ),
  packages\lib_core\test\cross_tenant_integrity_test.dart:323:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:324:
  packages\lib_core\test\cross_tenant_integrity_test.dart:325:        // Audit row must exist in this tenant's 
namespace.
> packages\lib_core\test\cross_tenant_integrity_test.dart:326:        final ownAudits = await fakeFirestore
  packages\lib_core\test\cross_tenant_integrity_test.dart:327:            .collection('shops')
  packages\lib_core\test\cross_tenant_integrity_test.dart:328:            .doc(shopId)
  packages\lib_core\test\cross_tenant_integrity_test.dart:329:            .collection('system')
  packages\lib_core\test\cross_tenant_integrity_test.dart:330:            .doc('project_reverts')
  packages\lib_core\test\cross_tenant_integrity_test.dart:331:            .collection('history')
  packages\lib_core\test\cross_tenant_integrity_test.dart:332:            .get();
  packages\lib_core\test\cross_tenant_integrity_test.dart:333:        expect(ownAudits.docs.length, equals(1));
  packages\lib_core\test\cross_tenant_integrity_test.dart:334:        expect(ownAudits.docs.first.data()['shopId'], 
equals(shopId));
  packages\lib_core\test\cross_tenant_integrity_test.dart:335:        expect(ownAudits.docs.first.data()['projectId'], 
equals('p-revert-shape'));
  packages\lib_core\test\cross_tenant_integrity_test.dart:336:
  packages\lib_core\test\cross_tenant_integrity_test.dart:337:        // No audit row leaks into a foreign tenant's 
namespace.
> packages\lib_core\test\cross_tenant_integrity_test.dart:338:        final foreignAudits = await fakeFirestore
  packages\lib_core\test\cross_tenant_integrity_test.dart:339:            .collection('shops')
  packages\lib_core\test\cross_tenant_integrity_test.dart:340:            .doc('shop_intruder')
  packages\lib_core\test\cross_tenant_integrity_test.dart:341:            .collection('system')
  packages\lib_core\test\cross_tenant_integrity_test.dart:342:            .doc('project_reverts')
  packages\lib_core\test\cross_tenant_integrity_test.dart:343:            .collection('history')
  packages\lib_core\test\cross_tenant_integrity_test.dart:344:            .get();
  packages\lib_core\test\cross_tenant_integrity_test.dart:345:        expect(foreignAudits.docs, isEmpty);
  packages\lib_core\test\cross_tenant_integrity_test.dart:346:      });
  packages\lib_core\test\cross_tenant_integrity_test.dart:347:
  packages\lib_core\test\cross_tenant_integrity_test.dart:348:      test('applyCustomerPatch only writes 
customer-owned fields', () async {
  packages\lib_core\test\cross_tenant_integrity_test.dart:349:        // Seed a project first.
> packages\lib_core\test\cross_tenant_integrity_test.dart:350:        await fakeFirestore
  packages\lib_core\test\cross_tenant_integrity_test.dart:351:            .collection('shops')
  packages\lib_core\test\cross_tenant_integrity_test.dart:352:            .doc('sunil-trading-company')
  packages\lib_core\test\cross_tenant_integrity_test.dart:353:            .collection('projects')
  packages\lib_core\test\cross_tenant_integrity_test.dart:354:            .doc('p1')
  packages\lib_core\test\cross_tenant_integrity_test.dart:355:            .set(<String, Object?>{
  packages\lib_core\test\cross_tenant_integrity_test.dart:356:          'shopId': 'sunil-trading-company',
  packages\lib_core\test\cross_tenant_integrity_test.dart:357:          'customerId': 'c1',
  packages\lib_core\test\cross_tenant_integrity_test.dart:358:          'state': 'draft',
  packages\lib_core\test\cross_tenant_integrity_test.dart:359:          'totalAmount': 25000,
  packages\lib_core\test\cross_tenant_integrity_test.dart:360:          'amountReceivedByShop': 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:361:        });
  packages\lib_core\test\cross_tenant_integrity_test.dart:362:
  packages\lib_core\test\cross_tenant_integrity_test.dart:363:        await repo.applyCustomerPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:364:          'p1',
  packages\lib_core\test\cross_tenant_integrity_test.dart:365:          const ProjectCustomerPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:366:            occasion: 'shaadi',
  packages\lib_core\test\cross_tenant_integrity_test.dart:367:            unreadCountForCustomer: 0,
  packages\lib_core\test\cross_tenant_integrity_test.dart:368:          ),
  packages\lib_core\test\cross_tenant_integrity_test.dart:369:        );
  packages\lib_core\test\cross_tenant_integrity_test.dart:370:
> packages\lib_core\test\cross_tenant_integrity_test.dart:371:        final snap = await fakeFirestore
  packages\lib_core\test\cross_tenant_integrity_test.dart:372:            .collection('shops')
  packages\lib_core\test\cross_tenant_integrity_test.dart:373:            .doc('sunil-trading-company')
  packages\lib_core\test\cross_tenant_integrity_test.dart:374:            .collection('projects')
  packages\lib_core\test\cross_tenant_integrity_test.dart:375:            .doc('p1')
  packages\lib_core\test\cross_tenant_integrity_test.dart:376:            .get();
  packages\lib_core\test\cross_tenant_integrity_test.dart:377:
  packages\lib_core\test\cross_tenant_integrity_test.dart:378:        expect(snap.data()!['occasion'], 
equals('shaadi'));
  packages\lib_core\test\cross_tenant_integrity_test.dart:379:        // Operator and system fields must not be 
touched.
  packages\lib_core\test\cross_tenant_integrity_test.dart:380:        expect(snap.data()!['totalAmount'], 
equals(25000));
  packages\lib_core\test\cross_tenant_integrity_test.dart:381:        expect(snap.data()!['amountReceivedByShop'], 
equals(0));
  packages\lib_core\test\cross_tenant_integrity_test.dart:382:        expect(snap.data()!['state'], equals('draft'));
  packages\lib_core\test\cross_tenant_integrity_test.dart:383:      });
  packages\lib_core\test\cross_tenant_integrity_test.dart:384:    });
  packages\lib_core\test\cross_tenant_integrity_test.dart:385:  });
  packages\lib_core\test\cross_tenant_integrity_test.dart:386:}
  packages\lib_core\test\cross_tenant_integrity_test.dart:387:
  packages\lib_core\test\cross_tenant_integrity_test.dart:388:// 
-----------------------------------------------------------------------------
  packages\lib_core\test\cross_tenant_integrity_test.dart:389:// Helpers
  packages\lib_core\test\cross_tenant_integrity_test.dart:390:// 
-----------------------------------------------------------------------------
  packages\lib_core\test\cross_tenant_integrity_test.dart:391:



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart test packages/lib_core/test/repositories/project_repo_test.dart -r expanded' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:57:43.069858Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.2 seconds
Output:
command timed out after 120210 milliseconds

 exited 124 in 120210ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/test/repositories/project_repo_test.dart -TotalCount 140' in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:
// =============================================================================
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

  group('applyCustomerCommitPatch', () {
    test('transitions draft â†’ committed with correct totalAmount', () async {
      final projectId = await seedDraftProject(
        lineItems: [
          {
            'lineItemId': 'li-1',
            'skuId': 'sku-1',
            'skuName': 'à¤¶à¥€à¤¶à¤® à¤…à¤²à¤®à¥€à¤°à¤¾',
            'quantity': 2,
            'unitPriceInr': 15000,
          },
          {
            'lineItemId': 'li-2',
            'skuId': 'sku-2',
            'skuName': 'à¤¸à¤¾à¤—à¤µà¤¾à¤¨ à¤¡à¤¬à¤² à¤¡à¥‹à¤°',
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
    // C3.4 AC #4 â€” Triple Zero invariant (machine-verifiable)
    // =========================================================================

    test('Triple Zero invariant: amountReceivedByShop == totalAmount at commit',
        () async {
      final projectId = await seedDraftProject(
        lineItems: [
          {
            'lineItemId': 'li-1',
            'skuId': 'sku-1',
            'skuName': 'à¤¶à¥€à¤¶à¤® à¤…à¤²à¤®à¥€à¤°à¤¾',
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
      // invariant is now non-trivial — it is only satisfied when the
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content tools/src/cross_tenant_integrity.test.ts -TotalCount 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path tools/src/cross_tenant_integrity.test.ts -Pattern "function ctxAsShopOperator|ctxAsShopOperator|authenticatedContext" -Context 0,30' in C:\Alok\Business Projects\Almira-Project
 succeeded in 547ms:

> tools\src\cross_tenant_integrity.test.ts:305:function ctxAsShopOperator(shopId: string) {
> tools\src\cross_tenant_integrity.test.ts:306:  return testEnv.authenticatedContext(`op-${shopId}-owner`, {
  tools\src\cross_tenant_integrity.test.ts:307:    shopId,
  tools\src\cross_tenant_integrity.test.ts:308:    // Canonical role per Dart enum + rule helper (drift §15.2.C).
  tools\src\cross_tenant_integrity.test.ts:309:    role: 'bhaiya',
  tools\src\cross_tenant_integrity.test.ts:310:    firebase: { sign_in_provider: 'google.com' },
  tools\src\cross_tenant_integrity.test.ts:311:  });
  tools\src\cross_tenant_integrity.test.ts:312:}
  tools\src\cross_tenant_integrity.test.ts:313:
  tools\src\cross_tenant_integrity.test.ts:314:function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
> tools\src\cross_tenant_integrity.test.ts:315:  return testEnv.authenticatedContext(uid, {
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
  tools\src\cross_tenant_integrity.test.ts:326:    await ctx
  tools\src\cross_tenant_integrity.test.ts:327:      .firestore()
  tools\src\cross_tenant_integrity.test.ts:328:      .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:329:      .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:330:      .update({ shopLifecycle: lifecycle });
  tools\src\cross_tenant_integrity.test.ts:331:  });
  tools\src\cross_tenant_integrity.test.ts:332:}
  tools\src\cross_tenant_integrity.test.ts:333:
  tools\src\cross_tenant_integrity.test.ts:334:// Sub-collections under /shops/{shopId} that contain PII / shop-private
  tools\src\cross_tenant_integrity.test.ts:335:// data and must NOT be readable across tenants.
  tools\src\cross_tenant_integrity.test.ts:336:// WS5.5: expanded from 4 to 10 — covers all shop-scoped subcollections
  tools\src\cross_tenant_integrity.test.ts:337:// whose read rules gate on isShopOperator/isShopMember/isCustomerOf 
rather
  tools\src\cross_tenant_integrity.test.ts:338:// than bare isSignedIn(). inventory/voiceNotes/curatedShortlists/
  tools\src\cross_tenant_integrity.test.ts:339:// golden_hour_photos all use isSignedIn() and are intentionally public.
  tools\src\cross_tenant_integrity.test.ts:340:const PRIVATE_SUB_COLLECTIONS = [
  tools\src\cross_tenant_integrity.test.ts:341:  'udhaarLedger',
  tools\src\cross_tenant_integrity.test.ts:342:  'feedback',
  tools\src\cross_tenant_integrity.test.ts:343:  'projects',
  tools\src\cross_tenant_integrity.test.ts:344:  'customers',
  tools\src\cross_tenant_integrity.test.ts:345:  'customer_memory',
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
  tools\src\cross_tenant_integrity.test.ts:474:      'borrowerObligation',
  tools\src\cross_tenant_integrity.test.ts:475:      'defaultStatus',
  tools\src\cross_tenant_integrity.test.ts:476:      'collectionAttempt',
  tools\src\cross_tenant_integrity.test.ts:477:    ];
  tools\src\cross_tenant_integrity.test.ts:478:
  tools\src\cross_tenant_integrity.test.ts:479:    test.each(FORBIDDEN_FIELDS)(
  tools\src\cross_tenant_integrity.test.ts:480:      'rejects udhaar write containing forbidden field: %s',
  tools\src\cross_tenant_integrity.test.ts:481:      async (forbiddenField) => {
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
  tools\src\cross_tenant_integrity.test.ts:521:    test('unknown top-level collection is denied for any user', async 
() => {
> tools\src\cross_tenant_integrity.test.ts:522:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:523:      await assertFails(db.collection('martian_data').doc('any').get());
  tools\src\cross_tenant_integrity.test.ts:524:    });
  tools\src\cross_tenant_integrity.test.ts:525:
  tools\src\cross_tenant_integrity.test.ts:526:    test('unauthenticated user cannot read any shop', async () => {
> tools\src\cross_tenant_integrity.test.ts:527:      const db = testEnv.unauthenticatedContext().firestore();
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
  tools\src\cross_tenant_integrity.test.ts:612:  // rule that ships with Sprint 1 and has forbidden-vocabulary 
discipline.
  tools\src\cross_tenant_integrity.test.ts:613:  // Sprint 4+ will add Project + ChatThread partition tests when those
  tools\src\cross_tenant_integrity.test.ts:614:  // rules exist.
  tools\src\cross_tenant_integrity.test.ts:615:
  tools\src\cross_tenant_integrity.test.ts:616:  describe('partition discipline at rule layer (PRD I6.12 AC 
#5(b)/#6)', () => {
  tools\src\cross_tenant_integrity.test.ts:617:    test(
  tools\src\cross_tenant_integrity.test.ts:618:      'udhaar forbidden-field write is rejected at rule layer even from 
' +
  tools\src\cross_tenant_integrity.test.ts:619:        'authenticated operator (PRD I6.12 AC #6 + ADR-010)',
  tools\src\cross_tenant_integrity.test.ts:620:      async () => {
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
  tools\src\cross_tenant_integrity.test.ts:642:              .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:643:              .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:644:              .add({
  tools\src\cross_tenant_integrity.test.ts:645:                shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:646:                customerId: 'cust-1',
  tools\src\cross_tenant_integrity.test.ts:647:                recordedAmount: 1000,
  tools\src\cross_tenant_integrity.test.ts:648:                runningBalance: 1000,
  tools\src\cross_tenant_integrity.test.ts:649:                [field]: 'any-value',
  tools\src\cross_tenant_integrity.test.ts:650:              }),
  tools\src\cross_tenant_integrity.test.ts:651:          );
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
  tools\src\cross_tenant_integrity.test.ts:681:
  tools\src\cross_tenant_integrity.test.ts:682:    test(
  tools\src\cross_tenant_integrity.test.ts:683:      'customer cannot write to udhaarLedger at all (ADR-010 ' +
  tools\src\cross_tenant_integrity.test.ts:684:        'shopkeeper-initiated only)',
  tools\src\cross_tenant_integrity.test.ts:685:      async () => {
  tools\src\cross_tenant_integrity.test.ts:686:        const db = ctxAsCustomer('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:687:        await assertFails(
  tools\src\cross_tenant_integrity.test.ts:688:          db
  tools\src\cross_tenant_integrity.test.ts:689:            .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:690:            .doc('shop_1')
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
  tools\src\cross_tenant_integrity.test.ts:808:      await seedProjectInDelivering('shop_1', 'p-tz-draft', 25000, 0);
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
  tools\src\cross_tenant_integrity.test.ts:851:            score: 8,
  tools\src\cross_tenant_integrity.test.ts:852:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:853:          }),
  tools\src\cross_tenant_integrity.test.ts:854:      );
  tools\src\cross_tenant_integrity.test.ts:855:    });
  tools\src\cross_tenant_integrity.test.ts:856:
  tools\src\cross_tenant_integrity.test.ts:857:    test('customer cannot create shopkeeper_burnout_self_report (wrong 
role)', async () => {
  tools\src\cross_tenant_integrity.test.ts:858:      const uid = 'cust-shop_1-uid';
  tools\src\cross_tenant_integrity.test.ts:859:      const db = ctxAsCustomer('shop_1', uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:860:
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
> tools\src\cross_tenant_integrity.test.ts:950:        .authenticatedContext(uid, {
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
  tools\src\cross_tenant_integrity.test.ts:960:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:961:          .get(),
  tools\src\cross_tenant_integrity.test.ts:962:      );
  tools\src\cross_tenant_integrity.test.ts:963:    });
  tools\src\cross_tenant_integrity.test.ts:964:  });
  tools\src\cross_tenant_integrity.test.ts:965:
  tools\src\cross_tenant_integrity.test.ts:966:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:967:  // WS5.2 — decision_circles cross-tenant isolation (PR gate for shop 
#2)
  tools\src\cross_tenant_integrity.test.ts:968:  // Verifies that the bare `isSignedIn()` read rule has been replaced 
with
  tools\src\cross_tenant_integrity.test.ts:969:  // isShopMember(shopId), which checks the shopId token claim.
  tools\src\cross_tenant_integrity.test.ts:970:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:971:
  tools\src\cross_tenant_integrity.test.ts:972:  describe('WS5.2 — decision_circles cross-tenant isolation', () => {
  tools\src\cross_tenant_integrity.test.ts:973:    test('shop_1 operator cannot read /shops/shop_0/decision_circles 
(cross-tenant leak)', async () => {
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
> tools\src\cross_tenant_integrity.test.ts:1014:        .authenticatedContext('anon-cust-1', {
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
  tools\src\cross_tenant_integrity.test.ts:1027:  // The CF's violation-detection condition must flag docs whose 
shopId field
  tools\src\cross_tenant_integrity.test.ts:1028:  // is entirely absent (undefined), not only docs with a wrong shopId 
value.
  tools\src\cross_tenant_integrity.test.ts:1029:  // The scheduled CF is not directly invocable from the emulator 
context, so
  tools\src\cross_tenant_integrity.test.ts:1030:  // we verify the condition logic: once by running it against a 
seeded doc,
  tools\src\cross_tenant_integrity.test.ts:1031:  // once as a pure-logic regression to document the old-vs-new 
behaviour.
  tools\src\cross_tenant_integrity.test.ts:1032:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1033:
  tools\src\cross_tenant_integrity.test.ts:1034:  describe('WS5.4 — multiTenantAudit missing-shopId detection', () => {
  tools\src\cross_tenant_integrity.test.ts:1035:    test('doc without shopId field is flagged by the fixed audit 
condition', async () => {
  tools\src\cross_tenant_integrity.test.ts:1036:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:1037:        await ctx
  tools\src\cross_tenant_integrity.test.ts:1038:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:1039:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1040:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:1041:          .collection('udhaarLedger')
  tools\src\cross_tenant_integrity.test.ts:1042:          .doc('udh-missing-shopid')
  tools\src\cross_tenant_integrity.test.ts:1043:          .set({
  tools\src\cross_tenant_integrity.test.ts:1044:            customerId: 'cust-x',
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
  tools\src\cross_tenant_integrity.test.ts:1140:          customerUid: 'op-shop_1-owner',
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
  tools\src\cross_tenant_integrity.test.ts:1170:          .update({ customerUid: 'op-shop_0-owner', updatedAt: new 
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
> tools\src\cross_tenant_integrity.test.ts:1185:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1186:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1187:      });
  tools\src\cross_tenant_integrity.test.ts:1188:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1189:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1190:        db.doc('shops/shop_1/projects/p1').set({
  tools\src\cross_tenant_integrity.test.ts:1191:          projectId: 'p1',
  tools\src\cross_tenant_integrity.test.ts:1192:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1193:          customerUid: 'alice', // matches caller
  tools\src\cross_tenant_integrity.test.ts:1194:          customerId: 'mallory', // does NOT match caller — should be 
rejected
  tools\src\cross_tenant_integrity.test.ts:1195:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1196:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1197:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1198:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1199:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1200:        }),
  tools\src\cross_tenant_integrity.test.ts:1201:      );
  tools\src\cross_tenant_integrity.test.ts:1202:    });
  tools\src\cross_tenant_integrity.test.ts:1203:
  tools\src\cross_tenant_integrity.test.ts:1204:    test('Phase 5B — project create rejects amountReceivedByShop != 
0', async () => {
  tools\src\cross_tenant_integrity.test.ts:1205:      // The Phase 5B rule allows amountReceivedByShop in the keys 
allowlist
  tools\src\cross_tenant_integrity.test.ts:1206:      // (it is part of the existing ProjectRepo.createDraft body) but
  tools\src\cross_tenant_integrity.test.ts:1207:      // constrains the value to == 0. Any non-zero value at create is
  tools\src\cross_tenant_integrity.test.ts:1208:      // money-state pre-pollution.
> tools\src\cross_tenant_integrity.test.ts:1209:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1210:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1211:      });
  tools\src\cross_tenant_integrity.test.ts:1212:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1213:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1214:        db.doc('shops/shop_1/projects/p2').set({
  tools\src\cross_tenant_integrity.test.ts:1215:          projectId: 'p2',
  tools\src\cross_tenant_integrity.test.ts:1216:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1217:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1218:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1219:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1220:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1221:          amountReceivedByShop: 99999, // non-zero pre-pollution — 
rejected
  tools\src\cross_tenant_integrity.test.ts:1222:          lineItemsCount: 0,
  tools\src\cross_tenant_integrity.test.ts:1223:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1224:          unreadCountForCustomer: 0,
  tools\src\cross_tenant_integrity.test.ts:1225:          unreadCountForShopkeeper: 0,
  tools\src\cross_tenant_integrity.test.ts:1226:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1227:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1228:        }),
  tools\src\cross_tenant_integrity.test.ts:1229:      );
  tools\src\cross_tenant_integrity.test.ts:1230:    });
  tools\src\cross_tenant_integrity.test.ts:1231:
  tools\src\cross_tenant_integrity.test.ts:1232:    test('Phase 5B — project create accepts amountReceivedByShop == 0 
(matches existing createDraft)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1233:      // Guards against accidentally tightening the rule to exclude
  tools\src\cross_tenant_integrity.test.ts:1234:      // amountReceivedByShop entirely, which would break the existing
  tools\src\cross_tenant_integrity.test.ts:1235:      // ProjectRepo.createDraft body (which writes 0).
> tools\src\cross_tenant_integrity.test.ts:1236:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1237:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1238:      });
  tools\src\cross_tenant_integrity.test.ts:1239:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1240:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1241:        db.doc('shops/shop_1/projects/p2b').set({
  tools\src\cross_tenant_integrity.test.ts:1242:          projectId: 'p2b',
  tools\src\cross_tenant_integrity.test.ts:1243:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1244:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1245:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1246:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1247:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1248:          amountReceivedByShop: 0, // explicitly 0 — must be allowed
  tools\src\cross_tenant_integrity.test.ts:1249:          lineItemsCount: 0,
  tools\src\cross_tenant_integrity.test.ts:1250:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1251:          unreadCountForCustomer: 0,
  tools\src\cross_tenant_integrity.test.ts:1252:          unreadCountForShopkeeper: 0,
  tools\src\cross_tenant_integrity.test.ts:1253:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1254:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1255:        }),
  tools\src\cross_tenant_integrity.test.ts:1256:      );
  tools\src\cross_tenant_integrity.test.ts:1257:    });
  tools\src\cross_tenant_integrity.test.ts:1258:
  tools\src\cross_tenant_integrity.test.ts:1259:    test('Phase 5B — project create rejects pre-set paidAt', async () 
=> {
> tools\src\cross_tenant_integrity.test.ts:1260:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1261:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1262:      });
  tools\src\cross_tenant_integrity.test.ts:1263:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1264:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1265:        db.doc('shops/shop_1/projects/p3').set({
  tools\src\cross_tenant_integrity.test.ts:1266:          projectId: 'p3',
  tools\src\cross_tenant_integrity.test.ts:1267:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1268:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1269:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1270:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1271:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1272:          paidAt: new Date(), // settlement field — should be rejected 
at create
  tools\src\cross_tenant_integrity.test.ts:1273:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1274:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1275:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1276:        }),
  tools\src\cross_tenant_integrity.test.ts:1277:      );
  tools\src\cross_tenant_integrity.test.ts:1278:    });
  tools\src\cross_tenant_integrity.test.ts:1279:
  tools\src\cross_tenant_integrity.test.ts:1280:    test('Phase 5B r2/r4 (Codex r1 #1, narrowed by r4) — Google-signed 
user without shopId claim cannot create project (operator pre-claim window)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1281:      // Regression test for the null-claim bypass. The original r1 
form
  tools\src\cross_tenant_integrity.test.ts:1282:      // `callerShopId() == null` allowed any missing-claim caller 
through;
  tools\src\cross_tenant_integrity.test.ts:1283:      // r2 narrowed to isAnonymous() only; r4 widened to also include
  tools\src\cross_tenant_integrity.test.ts:1284:      // isPhoneVerified() (returning customer flow — see the Phase 5B 
r5
  tools\src\cross_tenant_integrity.test.ts:1285:      // test below). What MUST remain rejected after r4 is the
  tools\src\cross_tenant_integrity.test.ts:1286:      // Google-signed caller without a shopId claim — that's the
  tools\src\cross_tenant_integrity.test.ts:1287:      // operator pre-claim window, where setCustomUserClaims has not 
yet
  tools\src\cross_tenant_integrity.test.ts:1288:      // been issued or the token has not refreshed. Letting this 
caller
  tools\src\cross_tenant_integrity.test.ts:1289:      // through would re-open the cross-tenant pollution path on
  tools\src\cross_tenant_integrity.test.ts:1290:      // /projects, /chatThreads, /decision_circles.
> tools\src\cross_tenant_integrity.test.ts:1291:      const ctx = testEnv.authenticatedContext('google-no-claim', {
  tools\src\cross_tenant_integrity.test.ts:1292:        firebase: { sign_in_provider: 'google.com' },
  tools\src\cross_tenant_integrity.test.ts:1293:        // Intentionally NO shopId claim — simulates a Google-signed
  tools\src\cross_tenant_integrity.test.ts:1294:        // operator before provisionNewShop / signupNewOperator 
finishes
  tools\src\cross_tenant_integrity.test.ts:1295:        // issuing their claim, or a random Google user trying to 
write.
  tools\src\cross_tenant_integrity.test.ts:1296:      });
  tools\src\cross_tenant_integrity.test.ts:1297:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1298:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1299:        db.doc('shops/shop_1/projects/p-noclaim').set({
  tools\src\cross_tenant_integrity.test.ts:1300:          projectId: 'p-noclaim',
  tools\src\cross_tenant_integrity.test.ts:1301:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1302:          customerUid: 'google-no-claim',
  tools\src\cross_tenant_integrity.test.ts:1303:          customerId: 'google-no-claim',
  tools\src\cross_tenant_integrity.test.ts:1304:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1305:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1306:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1307:          lineItemsCount: 0,
  tools\src\cross_tenant_integrity.test.ts:1308:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1309:          unreadCountForCustomer: 0,
  tools\src\cross_tenant_integrity.test.ts:1310:          unreadCountForShopkeeper: 0,
  tools\src\cross_tenant_integrity.test.ts:1311:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1312:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1313:        }),
  tools\src\cross_tenant_integrity.test.ts:1314:      );
  tools\src\cross_tenant_integrity.test.ts:1315:    });
  tools\src\cross_tenant_integrity.test.ts:1316:
  tools\src\cross_tenant_integrity.test.ts:1317:    test('Phase 5B r3 (Codex r2 #1) — anonymous user cannot create 
project when shop is deactivating', async () => {
  tools\src\cross_tenant_integrity.test.ts:1318:      // Regression test for the shopIsWritable() gate. Without it an
  tools\src\cross_tenant_integrity.test.ts:1319:      // anonymous caller could create /projects under a shop whose
  tools\src\cross_tenant_integrity.test.ts:1320:      // shopLifecycle != 'active', bypassing the ADR-013 write-freeze
  tools\src\cross_tenant_integrity.test.ts:1321:      // that the rest of the rule set honours. This test sets shop_2 
to
> tools\src\cross_tenant_integrity.test.ts:1325:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1326:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1327:      });
  tools\src\cross_tenant_integrity.test.ts:1328:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1329:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1330:        db.doc('shops/shop_2/projects/p-frozen').set({
  tools\src\cross_tenant_integrity.test.ts:1331:          projectId: 'p-frozen',
  tools\src\cross_tenant_integrity.test.ts:1332:          shopId: 'shop_2',
  tools\src\cross_tenant_integrity.test.ts:1333:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1334:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1335:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1336:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1337:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1338:          lineItemsCount: 0,
  tools\src\cross_tenant_integrity.test.ts:1339:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1340:          unreadCountForCustomer: 0,
  tools\src\cross_tenant_integrity.test.ts:1341:          unreadCountForShopkeeper: 0,
  tools\src\cross_tenant_integrity.test.ts:1342:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1343:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1344:        }),
  tools\src\cross_tenant_integrity.test.ts:1345:      );
  tools\src\cross_tenant_integrity.test.ts:1346:    });
  tools\src\cross_tenant_integrity.test.ts:1347:
  tools\src\cross_tenant_integrity.test.ts:1348:    test('Phase 5B r4 (Codex r3 #1) — anonymous user cannot commit own 
draft (Five Truths #2 OTP-at-commit gate)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1349:      // Regression test for the OTP-at-commit gate. Phase 5B r1 
enabled
  tools\src\cross_tenant_integrity.test.ts:1350:      // anonymous /projects create; without the isPhoneVerified() gate
  tools\src\cross_tenant_integrity.test.ts:1351:      // on the commit transition, the same anonymous caller could move
  tools\src\cross_tenant_integrity.test.ts:1352:      // draft -> committed via REST and bypass the OTP step that
  tools\src\cross_tenant_integrity.test.ts:1353:      // applyCustomerCommitPatch enforces client-side. Five Truths #2:
  tools\src\cross_tenant_integrity.test.ts:1354:      // "Anon -> Phone OTP at commit -> silent forever".
  tools\src\cross_tenant_integrity.test.ts:1355:      //
> tools\src\cross_tenant_integrity.test.ts:1379:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1380:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1381:      });
  tools\src\cross_tenant_integrity.test.ts:1382:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1383:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1384:        db.doc('shops/shop_1/projects/p-anon-commit').update({
  tools\src\cross_tenant_integrity.test.ts:1385:          state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:1386:          committedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1387:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1388:        }),
  tools\src\cross_tenant_integrity.test.ts:1389:      );
  tools\src\cross_tenant_integrity.test.ts:1390:    });
  tools\src\cross_tenant_integrity.test.ts:1391:
  tools\src\cross_tenant_integrity.test.ts:1392:    test('Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT 
shopId claim can create draft (returning customer flow)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1393:      // Regression test for the r4 customerShopMatchesOrUnset 
widening.
  tools\src\cross_tenant_integrity.test.ts:1394:      // Customer UIDs (anonymous or phone-verified) never receive a 
shopId
  tools\src\cross_tenant_integrity.test.ts:1395:      // custom claim — only operators do (provisionNewShop / 
signupNewOperator).
  tools\src\cross_tenant_integrity.test.ts:1396:      // The Phase 5B r2 form gated null-claim solely on isAnonymous(),
  tools\src\cross_tenant_integrity.test.ts:1397:      // breaking the returning-customer flow: post-OTP the 
sign_in_provider
  tools\src\cross_tenant_integrity.test.ts:1398:      // changes from 'anonymous' to 'phone' but the shopId claim never
  tools\src\cross_tenant_integrity.test.ts:1399:      // arrives, so create operations would 401. r4 widens the gate to
  tools\src\cross_tenant_integrity.test.ts:1400:      // (isAnonymous() OR isPhoneVerified()) without a claim.
> tools\src\cross_tenant_integrity.test.ts:1401:      const ctx = testEnv.authenticatedContext('returning-customer', {
  tools\src\cross_tenant_integrity.test.ts:1402:        firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:1403:        // Intentionally NO shopId claim — auth flow does not issue one
  tools\src\cross_tenant_integrity.test.ts:1404:        // for customer UIDs. This is the production state for any
  tools\src\cross_tenant_integrity.test.ts:1405:        // customer who signed in via OTP after browsing anonymously.
  tools\src\cross_tenant_integrity.test.ts:1406:      });
  tools\src\cross_tenant_integrity.test.ts:1407:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1408:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1409:        db.doc('shops/shop_1/projects/p-returning').set({
  tools\src\cross_tenant_integrity.test.ts:1410:          projectId: 'p-returning',
  tools\src\cross_tenant_integrity.test.ts:1411:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1412:          customerUid: 'returning-customer',
  tools\src\cross_tenant_integrity.test.ts:1413:          customerId: 'returning-customer',
  tools\src\cross_tenant_integrity.test.ts:1414:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1415:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1416:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1417:          lineItemsCount: 0,
  tools\src\cross_tenant_integrity.test.ts:1418:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1419:          unreadCountForCustomer: 0,
  tools\src\cross_tenant_integrity.test.ts:1420:          unreadCountForShopkeeper: 0,
  tools\src\cross_tenant_integrity.test.ts:1421:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1422:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1423:        }),
  tools\src\cross_tenant_integrity.test.ts:1424:      );
  tools\src\cross_tenant_integrity.test.ts:1425:    });
  tools\src\cross_tenant_integrity.test.ts:1426:
  tools\src\cross_tenant_integrity.test.ts:1427:    test('Phase 5B — project create succeeds with full 
ProjectRepo.createDraft body (no false positive)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1428:      // Mirrors the EXACT body that ProjectRepo.createDraft writes
  tools\src\cross_tenant_integrity.test.ts:1429:      // (apps/customer_app + packages/lib_core project_repo.dart). If 
this
  tools\src\cross_tenant_integrity.test.ts:1430:      // test fails, customer draft creation is broken in production.
> tools\src\cross_tenant_integrity.test.ts:1431:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1432:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1433:      });
  tools\src\cross_tenant_integrity.test.ts:1434:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1435:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1436:        db.doc('shops/shop_1/projects/p4').set({
  tools\src\cross_tenant_integrity.test.ts:1437:          projectId: 'p4',
  tools\src\cross_tenant_integrity.test.ts:1438:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1439:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1440:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1441:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1442:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1443:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1444:          lineItemsCount: 0,
  tools\src\cross_tenant_integrity.test.ts:1445:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1446:          unreadCountForCustomer: 0,
  tools\src\cross_tenant_integrity.test.ts:1447:          unreadCountForShopkeeper: 0,
  tools\src\cross_tenant_integrity.test.ts:1448:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1449:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1450:        }),
  tools\src\cross_tenant_integrity.test.ts:1451:      );
  tools\src\cross_tenant_integrity.test.ts:1452:    });
  tools\src\cross_tenant_integrity.test.ts:1453:  });
  tools\src\cross_tenant_integrity.test.ts:1454:
  tools\src\cross_tenant_integrity.test.ts:1455:  describe('Phase 1 — chatThreads: cross-tenant create + field 
allowlist + lifecycle', () => {
  tools\src\cross_tenant_integrity.test.ts:1456:    test('shop_1 operator cannot create chatThread under shop_0 
(cross-tenant)', async () => {
> tools\src\cross_tenant_integrity.test.ts:1457:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1458:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1459:        
db.collection('shops').doc('shop_0').collection('chatThreads').add({
  tools\src\cross_tenant_integrity.test.ts:1460:          shopId: 'shop_0',
  tools\src\cross_tenant_integrity.test.ts:1461:          customerUid: 'op-shop_1-owner',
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
  tools\src\cross_tenant_integrity.test.ts:1482:      const db = ctxAsCustomer('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:1483:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1484:        
db.collection('shops').doc('shop_1').collection('chatThreads').add({
  tools\src\cross_tenant_integrity.test.ts:1485:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1486:          customerUid: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:1487:          participantUids: [],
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
  tools\src\cross_tenant_integrity.test.ts:1554:            authorUid: 'op-shop_1-owner',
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
> tools\src\cross_tenant_integrity.test.ts:1565:        .authenticatedContext('stranger-uid', {
  tools\src\cross_tenant_integrity.test.ts:1566:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1567:          firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:1568:        })
  tools\src\cross_tenant_integrity.test.ts:1569:        .firestore();
  tools\src\cross_tenant_integrity.test.ts:1570:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1571:        db
  tools\src\cross_tenant_integrity.test.ts:1572:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1573:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:1574:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:1575:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:1576:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:1577:          .add({
  tools\src\cross_tenant_integrity.test.ts:1578:            authorUid: 'stranger-uid',
  tools\src\cross_tenant_integrity.test.ts:1579:            text: 'Sneaking in',
  tools\src\cross_tenant_integrity.test.ts:1580:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1581:          }),
  tools\src\cross_tenant_integrity.test.ts:1582:      );
  tools\src\cross_tenant_integrity.test.ts:1583:    });
  tools\src\cross_tenant_integrity.test.ts:1584:
  tools\src\cross_tenant_integrity.test.ts:1585:    test('thread owner can send message (no false positive)', async () 
=> {
  tools\src\cross_tenant_integrity.test.ts:1586:      const uid = 'cust-shop_1-uid';
  tools\src\cross_tenant_integrity.test.ts:1587:      const db = ctxAsCustomer('shop_1', uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:1588:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1589:        db
  tools\src\cross_tenant_integrity.test.ts:1590:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:1591:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:1592:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:1593:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:1594:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:1595:          .add({
> tools\src\cross_tenant_integrity.test.ts:1709:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1710:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1711:      });
  tools\src\cross_tenant_integrity.test.ts:1712:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1713:      // No /projects/proj-1 exists. DC create with dcId == 'proj-1' 
must be denied.
  tools\src\cross_tenant_integrity.test.ts:1714:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1715:        db.doc('shops/shop_1/decision_circles/proj-1').set({
  tools\src\cross_tenant_integrity.test.ts:1716:          projectId: 'proj-1',
  tools\src\cross_tenant_integrity.test.ts:1717:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1718:          primaryCustomerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1719:          participants: [],
  tools\src\cross_tenant_integrity.test.ts:1720:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1721:        }),
  tools\src\cross_tenant_integrity.test.ts:1722:      );
  tools\src\cross_tenant_integrity.test.ts:1723:    });
  tools\src\cross_tenant_integrity.test.ts:1724:
  tools\src\cross_tenant_integrity.test.ts:1725:    test('Phase 5C — anon DC create denied when project is owned by a 
different uid', async () => {
  tools\src\cross_tenant_integrity.test.ts:1726:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
  tools\src\cross_tenant_integrity.test.ts:1727:        await 
admCtx.firestore().doc('shops/shop_1/projects/proj-2').set({
  tools\src\cross_tenant_integrity.test.ts:1728:          projectId: 'proj-2',
  tools\src\cross_tenant_integrity.test.ts:1729:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1730:          customerUid: 'bob',
  tools\src\cross_tenant_integrity.test.ts:1731:          customerId: 'bob',
  tools\src\cross_tenant_integrity.test.ts:1732:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1733:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1734:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1735:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1736:        });
  tools\src\cross_tenant_integrity.test.ts:1737:      });
> tools\src\cross_tenant_integrity.test.ts:1738:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1739:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1740:      });
  tools\src\cross_tenant_integrity.test.ts:1741:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1742:      // Project owned by bob; alice tries to create DC for it. Denied.
  tools\src\cross_tenant_integrity.test.ts:1743:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1744:        db.doc('shops/shop_1/decision_circles/proj-2').set({
  tools\src\cross_tenant_integrity.test.ts:1745:          projectId: 'proj-2',
  tools\src\cross_tenant_integrity.test.ts:1746:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1747:          primaryCustomerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1748:          participants: [],
  tools\src\cross_tenant_integrity.test.ts:1749:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1750:        }),
  tools\src\cross_tenant_integrity.test.ts:1751:      );
  tools\src\cross_tenant_integrity.test.ts:1752:    });
  tools\src\cross_tenant_integrity.test.ts:1753:
  tools\src\cross_tenant_integrity.test.ts:1754:    test('Phase 5C — anon DC create succeeds when caller owns the 
matching project (no false positive)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1755:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
  tools\src\cross_tenant_integrity.test.ts:1756:        await 
admCtx.firestore().doc('shops/shop_1/projects/proj-3').set({
  tools\src\cross_tenant_integrity.test.ts:1757:          projectId: 'proj-3',
  tools\src\cross_tenant_integrity.test.ts:1758:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1759:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1760:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1761:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1762:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1763:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1764:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1765:        });
  tools\src\cross_tenant_integrity.test.ts:1766:      });
> tools\src\cross_tenant_integrity.test.ts:1767:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1768:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1769:      });
  tools\src\cross_tenant_integrity.test.ts:1770:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1771:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1772:        db.doc('shops/shop_1/decision_circles/proj-3').set({
  tools\src\cross_tenant_integrity.test.ts:1773:          projectId: 'proj-3',
  tools\src\cross_tenant_integrity.test.ts:1774:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1775:          primaryCustomerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1776:          participants: [],
  tools\src\cross_tenant_integrity.test.ts:1777:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1778:        }),
  tools\src\cross_tenant_integrity.test.ts:1779:      );
  tools\src\cross_tenant_integrity.test.ts:1780:    });
  tools\src\cross_tenant_integrity.test.ts:1781:
  tools\src\cross_tenant_integrity.test.ts:1782:    test('Phase 5C r3 — DC body projectId mismatch denied (path bound, 
body lies)', async () => {
  tools\src\cross_tenant_integrity.test.ts:1783:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
  tools\src\cross_tenant_integrity.test.ts:1784:        await 
admCtx.firestore().doc('shops/shop_1/projects/proj-r3a').set({
  tools\src\cross_tenant_integrity.test.ts:1785:          projectId: 'proj-r3a',
  tools\src\cross_tenant_integrity.test.ts:1786:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1787:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1788:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1789:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1790:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1791:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1792:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1793:        });
  tools\src\cross_tenant_integrity.test.ts:1794:      });
> tools\src\cross_tenant_integrity.test.ts:1795:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1796:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1797:      });
  tools\src\cross_tenant_integrity.test.ts:1798:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1799:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1800:        db.doc('shops/shop_1/decision_circles/proj-r3a').set({
  tools\src\cross_tenant_integrity.test.ts:1801:          projectId: 'someone-elses-project', // body lies about 
projectId
  tools\src\cross_tenant_integrity.test.ts:1802:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1803:          primaryCustomerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1804:          participants: [],
  tools\src\cross_tenant_integrity.test.ts:1805:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1806:        }),
  tools\src\cross_tenant_integrity.test.ts:1807:      );
  tools\src\cross_tenant_integrity.test.ts:1808:    });
  tools\src\cross_tenant_integrity.test.ts:1809:
  tools\src\cross_tenant_integrity.test.ts:1810:    test('Phase 5C r3 — DC body primaryCustomerUid != caller denied', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:1811:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
  tools\src\cross_tenant_integrity.test.ts:1812:        await 
admCtx.firestore().doc('shops/shop_1/projects/proj-r3b').set({
  tools\src\cross_tenant_integrity.test.ts:1813:          projectId: 'proj-r3b',
  tools\src\cross_tenant_integrity.test.ts:1814:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1815:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1816:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1817:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1818:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1819:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1820:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1821:        });
  tools\src\cross_tenant_integrity.test.ts:1822:      });
> tools\src\cross_tenant_integrity.test.ts:1823:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1824:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1825:      });
  tools\src\cross_tenant_integrity.test.ts:1826:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1827:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1828:        db.doc('shops/shop_1/decision_circles/proj-r3b').set({
  tools\src\cross_tenant_integrity.test.ts:1829:          projectId: 'proj-r3b',
  tools\src\cross_tenant_integrity.test.ts:1830:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1831:          primaryCustomerUid: 'mallory', // body claims a different 
primary
  tools\src\cross_tenant_integrity.test.ts:1832:          participants: [],
  tools\src\cross_tenant_integrity.test.ts:1833:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1834:        }),
  tools\src\cross_tenant_integrity.test.ts:1835:      );
  tools\src\cross_tenant_integrity.test.ts:1836:    });
  tools\src\cross_tenant_integrity.test.ts:1837:
  tools\src\cross_tenant_integrity.test.ts:1838:    test('Phase 5C r3 — DC create with extra unexpected field denied', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:1839:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
  tools\src\cross_tenant_integrity.test.ts:1840:        await 
admCtx.firestore().doc('shops/shop_1/projects/proj-r3c').set({
  tools\src\cross_tenant_integrity.test.ts:1841:          projectId: 'proj-r3c',
  tools\src\cross_tenant_integrity.test.ts:1842:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1843:          customerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1844:          customerId: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1845:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1846:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1847:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1848:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1849:        });
  tools\src\cross_tenant_integrity.test.ts:1850:      });
> tools\src\cross_tenant_integrity.test.ts:1851:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:1852:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:1853:      });
  tools\src\cross_tenant_integrity.test.ts:1854:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1855:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:1856:        db.doc('shops/shop_1/decision_circles/proj-r3c').set({
  tools\src\cross_tenant_integrity.test.ts:1857:          projectId: 'proj-r3c',
  tools\src\cross_tenant_integrity.test.ts:1858:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1859:          primaryCustomerUid: 'alice',
  tools\src\cross_tenant_integrity.test.ts:1860:          participants: [],
  tools\src\cross_tenant_integrity.test.ts:1861:          createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1862:          // Extra fields not in the create allowlist (these are 
update-only
  tools\src\cross_tenant_integrity.test.ts:1863:          // fields per the rule above) — keys().hasOnly() must reject.
  tools\src\cross_tenant_integrity.test.ts:1864:          personas: ['somePersona'],
  tools\src\cross_tenant_integrity.test.ts:1865:          inviteState: 'open',
  tools\src\cross_tenant_integrity.test.ts:1866:        }),
  tools\src\cross_tenant_integrity.test.ts:1867:      );
  tools\src\cross_tenant_integrity.test.ts:1868:    });
  tools\src\cross_tenant_integrity.test.ts:1869:
  tools\src\cross_tenant_integrity.test.ts:1870:    test('DC update cannot mutate creatorUid (ownership 
immutability)', async () => {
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
  tools\src\cross_tenant_integrity.test.ts:1904:      );
  tools\src\cross_tenant_integrity.test.ts:1905:    });
  tools\src\cross_tenant_integrity.test.ts:1906:
  tools\src\cross_tenant_integrity.test.ts:1907:    // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1908:    // Phase 5C r2 (Codex r6 #1) — DC read/update by no-claim primary 
customer
  tools\src\cross_tenant_integrity.test.ts:1909:    //
  tools\src\cross_tenant_integrity.test.ts:1910:    // Phase 5B's null-claim widening lets phone-verified customers 
(who never
  tools\src\cross_tenant_integrity.test.ts:1911:    // get a shopId claim — only operators do) reach DC create. 
Without these
  tools\src\cross_tenant_integrity.test.ts:1912:    // companion tests + rules, the same customer could create a DC but
  tools\src\cross_tenant_integrity.test.ts:1913:    // immediately hit permission-denied trying to read or update it. 
The
> tools\src\cross_tenant_integrity.test.ts:1941:      const ctx = testEnv.authenticatedContext('returning-customer', {
  tools\src\cross_tenant_integrity.test.ts:1942:        firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:1943:      });
  tools\src\cross_tenant_integrity.test.ts:1944:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1945:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1946:        db.doc('shops/shop_1/decision_circles/dc-r2-read').get(),
  tools\src\cross_tenant_integrity.test.ts:1947:      );
  tools\src\cross_tenant_integrity.test.ts:1948:    });
  tools\src\cross_tenant_integrity.test.ts:1949:
  tools\src\cross_tenant_integrity.test.ts:1950:    test('Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary 
can update own DC personas', async () => {
  tools\src\cross_tenant_integrity.test.ts:1951:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
  tools\src\cross_tenant_integrity.test.ts:1952:        await 
admCtx.firestore().doc('shops/shop_1/projects/dc-r2-upd').set({
  tools\src\cross_tenant_integrity.test.ts:1953:          projectId: 'dc-r2-upd',
  tools\src\cross_tenant_integrity.test.ts:1954:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1955:          customerUid: 'returning-customer',
  tools\src\cross_tenant_integrity.test.ts:1956:          customerId: 'returning-customer',
  tools\src\cross_tenant_integrity.test.ts:1957:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1958:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1959:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1960:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1961:        });
  tools\src\cross_tenant_integrity.test.ts:1962:        await admCtx
  tools\src\cross_tenant_integrity.test.ts:1963:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:1964:          .doc('shops/shop_1/decision_circles/dc-r2-upd')
  tools\src\cross_tenant_integrity.test.ts:1965:          .set({
  tools\src\cross_tenant_integrity.test.ts:1966:            projectId: 'dc-r2-upd',
  tools\src\cross_tenant_integrity.test.ts:1967:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1968:            primaryCustomerUid: 'returning-customer',
  tools\src\cross_tenant_integrity.test.ts:1969:            participants: [],
  tools\src\cross_tenant_integrity.test.ts:1970:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1971:          });
> tools\src\cross_tenant_integrity.test.ts:1973:      const ctx = testEnv.authenticatedContext('returning-customer', {
  tools\src\cross_tenant_integrity.test.ts:1974:        firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:1975:      });
  tools\src\cross_tenant_integrity.test.ts:1976:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:1977:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:1978:        db.doc('shops/shop_1/decision_circles/dc-r2-upd').update({
  tools\src\cross_tenant_integrity.test.ts:1979:          personas: [{ role: 'mummy-ji', uid: 'returning-customer' }],
  tools\src\cross_tenant_integrity.test.ts:1980:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:1981:        }),
  tools\src\cross_tenant_integrity.test.ts:1982:      );
  tools\src\cross_tenant_integrity.test.ts:1983:    });
  tools\src\cross_tenant_integrity.test.ts:1984:
  tools\src\cross_tenant_integrity.test.ts:1985:    test('Phase 5C r2 (Codex r6 #1) — no-claim customer cannot read DC 
owned by different primaryCustomerUid', async () => {
  tools\src\cross_tenant_integrity.test.ts:1986:      await testEnv.withSecurityRulesDisabled(async (admCtx) => {
  tools\src\cross_tenant_integrity.test.ts:1987:        await 
admCtx.firestore().doc('shops/shop_1/projects/dc-r2-other').set({
  tools\src\cross_tenant_integrity.test.ts:1988:          projectId: 'dc-r2-other',
  tools\src\cross_tenant_integrity.test.ts:1989:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:1990:          customerUid: 'bob',
  tools\src\cross_tenant_integrity.test.ts:1991:          customerId: 'bob',
  tools\src\cross_tenant_integrity.test.ts:1992:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:1993:          totalAmount: 0,
  tools\src\cross_tenant_integrity.test.ts:1994:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:1995:          lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:1996:        });
  tools\src\cross_tenant_integrity.test.ts:1997:        await admCtx
  tools\src\cross_tenant_integrity.test.ts:1998:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:1999:          .doc('shops/shop_1/decision_circles/dc-r2-other')
  tools\src\cross_tenant_integrity.test.ts:2000:          .set({
  tools\src\cross_tenant_integrity.test.ts:2001:            projectId: 'dc-r2-other',
  tools\src\cross_tenant_integrity.test.ts:2002:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:2003:            primaryCustomerUid: 'bob', // owned by bob
> tools\src\cross_tenant_integrity.test.ts:2008:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:2009:        firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:2010:      });
  tools\src\cross_tenant_integrity.test.ts:2011:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:2012:      // alice (no claim) tries to read bob's DC — must fail (neither
  tools\src\cross_tenant_integrity.test.ts:2013:      // isShopMember nor primaryCustomerUid match holds).
  tools\src\cross_tenant_integrity.test.ts:2014:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2015:        db.doc('shops/shop_1/decision_circles/dc-r2-other').get(),
  tools\src\cross_tenant_integrity.test.ts:2016:      );
  tools\src\cross_tenant_integrity.test.ts:2017:    });
  tools\src\cross_tenant_integrity.test.ts:2018:  });
  tools\src\cross_tenant_integrity.test.ts:2019:
  tools\src\cross_tenant_integrity.test.ts:2020:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2021:  // Phase 1 correction A — messages: update must verify thread 
membership
  tools\src\cross_tenant_integrity.test.ts:2022:  // The original message update rule only checked isSignedIn + 
shopIsWritable
  tools\src\cross_tenant_integrity.test.ts:2023:  // + readByUids allowlist. Any signed-in user who knew a message 
path could
  tools\src\cross_tenant_integrity.test.ts:2024:  // update readByUids cross-tenant.
  tools\src\cross_tenant_integrity.test.ts:2025:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2026:
  tools\src\cross_tenant_integrity.test.ts:2027:  describe('Phase 1 correction A — messages: update requires thread 
membership', () => {
  tools\src\cross_tenant_integrity.test.ts:2028:    const MESSAGE_ID = 'msg-seed-1';
  tools\src\cross_tenant_integrity.test.ts:2029:
  tools\src\cross_tenant_integrity.test.ts:2030:    beforeEach(async () => {
  tools\src\cross_tenant_integrity.test.ts:2031:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:2032:        for (const shopId of ['shop_0', 'shop_1']) {
  tools\src\cross_tenant_integrity.test.ts:2033:          await ctx
  tools\src\cross_tenant_integrity.test.ts:2034:            .firestore()
  tools\src\cross_tenant_integrity.test.ts:2035:            .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2036:            .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:2037:            .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:2038:            .doc('thread-p1')
> tools\src\cross_tenant_integrity.test.ts:2055:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:2056:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2057:        db
  tools\src\cross_tenant_integrity.test.ts:2058:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2059:          .doc('shop_0')
  tools\src\cross_tenant_integrity.test.ts:2060:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:2061:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:2062:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:2063:          .doc(MESSAGE_ID)
  tools\src\cross_tenant_integrity.test.ts:2064:          .update({ readByUids: ['op-shop_1-owner'] }),
  tools\src\cross_tenant_integrity.test.ts:2065:      );
  tools\src\cross_tenant_integrity.test.ts:2066:    });
  tools\src\cross_tenant_integrity.test.ts:2067:
  tools\src\cross_tenant_integrity.test.ts:2068:    test('same-shop stranger (not thread owner, not operator) cannot 
update readByUids', async () => {
  tools\src\cross_tenant_integrity.test.ts:2069:      // stranger-uid has shopId:'shop_1' claim but is not thread-p1's 
customerUid
  tools\src\cross_tenant_integrity.test.ts:2070:      // and is not a shop operator (phone sign-in).
  tools\src\cross_tenant_integrity.test.ts:2071:      const db = testEnv
> tools\src\cross_tenant_integrity.test.ts:2072:        .authenticatedContext('stranger-uid', {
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
  tools\src\cross_tenant_integrity.test.ts:2085:          .update({ readByUids: ['stranger-uid'] }),
  tools\src\cross_tenant_integrity.test.ts:2086:      );
  tools\src\cross_tenant_integrity.test.ts:2087:    });
  tools\src\cross_tenant_integrity.test.ts:2088:
  tools\src\cross_tenant_integrity.test.ts:2089:    test('thread owner (customerUid) can update readByUids (no false 
positive)', async () => {
  tools\src\cross_tenant_integrity.test.ts:2090:      const uid = 'cust-shop_1-uid';
  tools\src\cross_tenant_integrity.test.ts:2091:      const db = ctxAsCustomer('shop_1', uid).firestore();
  tools\src\cross_tenant_integrity.test.ts:2092:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2093:        db
  tools\src\cross_tenant_integrity.test.ts:2094:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2095:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2096:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:2097:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:2098:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:2099:          .doc(MESSAGE_ID)
  tools\src\cross_tenant_integrity.test.ts:2100:          .update({ readByUids: [uid] }),
  tools\src\cross_tenant_integrity.test.ts:2101:      );
  tools\src\cross_tenant_integrity.test.ts:2102:    });
> tools\src\cross_tenant_integrity.test.ts:2105:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:2106:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:2107:        db
  tools\src\cross_tenant_integrity.test.ts:2108:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2109:          .doc('shop_1')
  tools\src\cross_tenant_integrity.test.ts:2110:          .collection('chatThreads')
  tools\src\cross_tenant_integrity.test.ts:2111:          .doc('thread-p1')
  tools\src\cross_tenant_integrity.test.ts:2112:          .collection('messages')
  tools\src\cross_tenant_integrity.test.ts:2113:          .doc(MESSAGE_ID)
  tools\src\cross_tenant_integrity.test.ts:2114:          .update({ readByUids: ['op-shop_1-owner'] }),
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
  tools\src\cross_tenant_integrity.test.ts:2135:          .doc(uid)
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
  tools\src\cross_tenant_integrity.test.ts:2188:      shopId: string,
  tools\src\cross_tenant_integrity.test.ts:2189:      projectId: string,
  tools\src\cross_tenant_integrity.test.ts:2190:      state: string,
  tools\src\cross_tenant_integrity.test.ts:2191:    ): Promise<void> {
  tools\src\cross_tenant_integrity.test.ts:2192:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:2193:        await ctx
  tools\src\cross_tenant_integrity.test.ts:2194:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:2195:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2196:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:2197:          .collection('projects')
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
  tools\src\cross_tenant_integrity.test.ts:2357:            projectId: 'p2-committed',
  tools\src\cross_tenant_integrity.test.ts:2358:            customerId: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:2359:            customerUid: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:2360:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2361:            totalAmount: 15000,
  tools\src\cross_tenant_integrity.test.ts:2362:            amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:2363:            lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:2364:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2365:          });
  tools\src\cross_tenant_integrity.test.ts:2366:      });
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
  tools\src\cross_tenant_integrity.test.ts:2388:            projectId: 'p2-revert',
  tools\src\cross_tenant_integrity.test.ts:2389:            customerId: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:2390:            customerUid: 'cust-shop_1-uid',
  tools\src\cross_tenant_integrity.test.ts:2391:            state: 'committed',
  tools\src\cross_tenant_integrity.test.ts:2392:            totalAmount: 15000,
  tools\src\cross_tenant_integrity.test.ts:2393:            amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:2394:            committedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2395:            lineItems: [],
  tools\src\cross_tenant_integrity.test.ts:2396:            createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2397:          });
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
  tools\src\cross_tenant_integrity.test.ts:2413:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:2414:            revertReason: 'Customer changed mind',
  tools\src\cross_tenant_integrity.test.ts:2415:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2416:          }),
  tools\src\cross_tenant_integrity.test.ts:2417:      );
  tools\src\cross_tenant_integrity.test.ts:2418:    });
  tools\src\cross_tenant_integrity.test.ts:2419:  });
  tools\src\cross_tenant_integrity.test.ts:2420:
  tools\src\cross_tenant_integrity.test.ts:2421:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2422:  // Phase 3 — payment correctness: customer cannot write 
state=paid/delivering/
  tools\src\cross_tenant_integrity.test.ts:2423:  // closed, cannot mutate amountReceivedByShop or paidAt; operator 
paid/closed
  tools\src\cross_tenant_integrity.test.ts:2424:  // require Triple Zero in same write; D.2 four-branch transition 
isolation;
  tools\src\cross_tenant_integrity.test.ts:2425:  // explicit source-state check on price-acceptance; COD same-state 
branch.
  tools\src\cross_tenant_integrity.test.ts:2426:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:2427:
  tools\src\cross_tenant_integrity.test.ts:2428:  describe('Phase 3 — payment-state hardening', () => {
  tools\src\cross_tenant_integrity.test.ts:2429:    async function seedCustomerProject(
> tools\src\cross_tenant_integrity.test.ts:2988:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:2989:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:2990:        db
  tools\src\cross_tenant_integrity.test.ts:2991:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:2992:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:2993:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:2994:          .doc('p3-op-paid-bad')
  tools\src\cross_tenant_integrity.test.ts:2995:          .update({
  tools\src\cross_tenant_integrity.test.ts:2996:            state: 'paid',
  tools\src\cross_tenant_integrity.test.ts:2997:            amountReceivedByShop: 14000, // != totalAmount 15000
  tools\src\cross_tenant_integrity.test.ts:2998:            paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2999:            paymentMethod: 'cash',
  tools\src\cross_tenant_integrity.test.ts:3000:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3001:          }),
  tools\src\cross_tenant_integrity.test.ts:3002:      );
  tools\src\cross_tenant_integrity.test.ts:3003:    });
  tools\src\cross_tenant_integrity.test.ts:3004:
  tools\src\cross_tenant_integrity.test.ts:3005:    test('operator mark-paid SUCCEEDS with matched Triple Zero', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:3006:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:3007:      await seedCustomerProject(shopId, 'p3-op-paid-ok', 'committed');
> tools\src\cross_tenant_integrity.test.ts:3008:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:3009:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3010:        db
  tools\src\cross_tenant_integrity.test.ts:3011:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:3012:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:3013:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:3014:          .doc('p3-op-paid-ok')
  tools\src\cross_tenant_integrity.test.ts:3015:          .update({
  tools\src\cross_tenant_integrity.test.ts:3016:            state: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3017:            amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:3018:            paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3019:            paymentMethod: 'cash',
  tools\src\cross_tenant_integrity.test.ts:3020:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3021:          }),
  tools\src\cross_tenant_integrity.test.ts:3022:      );
  tools\src\cross_tenant_integrity.test.ts:3023:    });
  tools\src\cross_tenant_integrity.test.ts:3024:
  tools\src\cross_tenant_integrity.test.ts:3025:    test('operator mark-paid from awaiting_verification succeeds', 
async () => {
  tools\src\cross_tenant_integrity.test.ts:3026:      const shopId = 'shop_1';
  tools\src\cross_tenant_integrity.test.ts:3027:      await seedCustomerProject(shopId, 'p3-av-confirm', 
'awaiting_verification');
> tools\src\cross_tenant_integrity.test.ts:3028:      const db = ctxAsShopOperator(shopId).firestore();
  tools\src\cross_tenant_integrity.test.ts:3029:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3030:        db
  tools\src\cross_tenant_integrity.test.ts:3031:          .collection('shops')
  tools\src\cross_tenant_integrity.test.ts:3032:          .doc(shopId)
  tools\src\cross_tenant_integrity.test.ts:3033:          .collection('projects')
  tools\src\cross_tenant_integrity.test.ts:3034:          .doc('p3-av-confirm')
  tools\src\cross_tenant_integrity.test.ts:3035:          .update({
  tools\src\cross_tenant_integrity.test.ts:3036:            state: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3037:            amountReceivedByShop: 15000,
  tools\src\cross_tenant_integrity.test.ts:3038:            paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3039:            paymentMethod: 'upi',
  tools\src\cross_tenant_integrity.test.ts:3040:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3041:          }),
  tools\src\cross_tenant_integrity.test.ts:3042:      );
  tools\src\cross_tenant_integrity.test.ts:3043:    });
  tools\src\cross_tenant_integrity.test.ts:3044:  });
  tools\src\cross_tenant_integrity.test.ts:3045:
  tools\src\cross_tenant_integrity.test.ts:3046:  // 
===========================================================================
  tools\src\cross_tenant_integrity.test.ts:3047:  // Phase 6 — operator revert path (rule + best-effort audit 
subcollection)
  tools\src\cross_tenant_integrity.test.ts:3048:  //
  tools\src\cross_tenant_integrity.test.ts:3049:  // Tightens the /projects update operator branch's revert sub-branch 
to
  tools\src\cross_tenant_integrity.test.ts:3050:  // require revertedByUid==caller, revertReason present, and all 
downstream
  tools\src\cross_tenant_integrity.test.ts:3051:  // timestamps + amountReceivedByShop nulled/zeroed. Adds a new 
append-only
  tools\src\cross_tenant_integrity.test.ts:3052:  // /shops/{shopId}/system/project_reverts/history/{auditId} 
subcollection.
  tools\src\cross_tenant_integrity.test.ts:3053:  // 
===========================================================================
  tools\src\cross_tenant_integrity.test.ts:3054:
  tools\src\cross_tenant_integrity.test.ts:3055:  describe('Phase 6 — operator revert path', () => {
  tools\src\cross_tenant_integrity.test.ts:3056:    async function seedProject(
  tools\src\cross_tenant_integrity.test.ts:3057:      shopId: string,
  tools\src\cross_tenant_integrity.test.ts:3058:      projectId: string,
> tools\src\cross_tenant_integrity.test.ts:3081:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3082:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3083:        db.doc('shops/shop_1/projects/r1').update({
  tools\src\cross_tenant_integrity.test.ts:3084:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3085:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3086:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3087:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3088:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3089:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3090:          // revertedByUid intentionally absent
  tools\src\cross_tenant_integrity.test.ts:3091:          revertReason: 'wrong customer',
  tools\src\cross_tenant_integrity.test.ts:3092:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3093:        }),
  tools\src\cross_tenant_integrity.test.ts:3094:      );
  tools\src\cross_tenant_integrity.test.ts:3095:    });
  tools\src\cross_tenant_integrity.test.ts:3096:
  tools\src\cross_tenant_integrity.test.ts:3097:    test('Phase 6 — operator revert that does not null paidAt is 
denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3098:      await seedProject('shop_1', 'r2', 'paid');
> tools\src\cross_tenant_integrity.test.ts:3099:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3100:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3101:        db.doc('shops/shop_1/projects/r2').update({
  tools\src\cross_tenant_integrity.test.ts:3102:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3103:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3104:          // paidAt left non-null — must be denied
  tools\src\cross_tenant_integrity.test.ts:3105:          paidAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3106:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3107:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3108:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3109:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3110:          revertReason: 'wrong customer',
  tools\src\cross_tenant_integrity.test.ts:3111:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3112:        }),
  tools\src\cross_tenant_integrity.test.ts:3113:      );
  tools\src\cross_tenant_integrity.test.ts:3114:    });
  tools\src\cross_tenant_integrity.test.ts:3115:
  tools\src\cross_tenant_integrity.test.ts:3116:    test('Phase 6 — operator can revert from paid (any reachable 
post-draft state, no false positive)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3117:      // Pre-Phase-6, paid → draft was blocked by 
isValidProjectStateTransition
  tools\src\cross_tenant_integrity.test.ts:3118:      // (only paid → delivering/closed allowed). Phase 6 lifts that 
for the
  tools\src\cross_tenant_integrity.test.ts:3119:      // revert path.
  tools\src\cross_tenant_integrity.test.ts:3120:      await seedProject('shop_1', 'r2-paid', 'paid');
> tools\src\cross_tenant_integrity.test.ts:3121:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3122:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3123:        db.doc('shops/shop_1/projects/r2-paid').update({
  tools\src\cross_tenant_integrity.test.ts:3124:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3125:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3126:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3127:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3128:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3129:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3130:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3131:          revertReason: 'Customer disputed payment',
  tools\src\cross_tenant_integrity.test.ts:3132:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3133:        }),
  tools\src\cross_tenant_integrity.test.ts:3134:      );
  tools\src\cross_tenant_integrity.test.ts:3135:    });
  tools\src\cross_tenant_integrity.test.ts:3136:
  tools\src\cross_tenant_integrity.test.ts:3137:    test('Phase 6 — operator revert audit row create succeeds when 
caller is operator', async () => {
> tools\src\cross_tenant_integrity.test.ts:3138:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3139:      await assertSucceeds(
  tools\src\cross_tenant_integrity.test.ts:3140:        db
  tools\src\cross_tenant_integrity.test.ts:3141:          .doc('shops/shop_1/system/project_reverts/history/audit-1')
  tools\src\cross_tenant_integrity.test.ts:3142:          .set({
  tools\src\cross_tenant_integrity.test.ts:3143:            auditId: 'audit-1',
  tools\src\cross_tenant_integrity.test.ts:3144:            projectId: 'r4',
  tools\src\cross_tenant_integrity.test.ts:3145:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:3146:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3147:            reason: 'Customer disputed payment',
  tools\src\cross_tenant_integrity.test.ts:3148:            previousState: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3149:            previousAmountReceivedByShop: 100,
  tools\src\cross_tenant_integrity.test.ts:3150:            revertedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3151:          }),
  tools\src\cross_tenant_integrity.test.ts:3152:      );
  tools\src\cross_tenant_integrity.test.ts:3153:    });
  tools\src\cross_tenant_integrity.test.ts:3154:
  tools\src\cross_tenant_integrity.test.ts:3155:    test('Phase 6 — operator revert audit row update is denied 
(append-only)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3156:      // Seed an audit row (with rules disabled), then attempt to 
mutate it.
  tools\src\cross_tenant_integrity.test.ts:3157:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3158:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3159:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3160:          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  tools\src\cross_tenant_integrity.test.ts:3161:          .set({
  tools\src\cross_tenant_integrity.test.ts:3162:            auditId: 'audit-2',
  tools\src\cross_tenant_integrity.test.ts:3163:            projectId: 'r5',
  tools\src\cross_tenant_integrity.test.ts:3164:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:3165:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3166:            reason: 'original reason',
  tools\src\cross_tenant_integrity.test.ts:3167:            previousState: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3168:            previousAmountReceivedByShop: 100,
> tools\src\cross_tenant_integrity.test.ts:3172:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3173:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3174:        db
  tools\src\cross_tenant_integrity.test.ts:3175:          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  tools\src\cross_tenant_integrity.test.ts:3176:          .update({ reason: 'tampered reason' }),
  tools\src\cross_tenant_integrity.test.ts:3177:      );
  tools\src\cross_tenant_integrity.test.ts:3178:    });
  tools\src\cross_tenant_integrity.test.ts:3179:
  tools\src\cross_tenant_integrity.test.ts:3180:    test('Phase 6 r1 (Codex r1 #1) — operator cannot revert a 
cancelled project (terminal state)', async () => {
  tools\src\cross_tenant_integrity.test.ts:3181:      // cancelled is excluded from the explicit revertable 
source-state set
  tools\src\cross_tenant_integrity.test.ts:3182:      // because it is a terminal state with no outgoing transition. 
Without
  tools\src\cross_tenant_integrity.test.ts:3183:      // the explicit enumeration, the previous predicate (state != 
"draft")
  tools\src\cross_tenant_integrity.test.ts:3184:      // would have allowed cancelled → draft, silently resurrecting 
the
  tools\src\cross_tenant_integrity.test.ts:3185:      // project.
  tools\src\cross_tenant_integrity.test.ts:3186:      await seedProject('shop_1', 'r-cancelled', 'cancelled');
> tools\src\cross_tenant_integrity.test.ts:3187:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3188:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3189:        db.doc('shops/shop_1/projects/r-cancelled').update({
  tools\src\cross_tenant_integrity.test.ts:3190:          state: 'draft',
  tools\src\cross_tenant_integrity.test.ts:3191:          amountReceivedByShop: 0,
  tools\src\cross_tenant_integrity.test.ts:3192:          paidAt: null,
  tools\src\cross_tenant_integrity.test.ts:3193:          committedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3194:          deliveredAt: null,
  tools\src\cross_tenant_integrity.test.ts:3195:          closedAt: null,
  tools\src\cross_tenant_integrity.test.ts:3196:          revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3197:          revertReason: 'should not work',
  tools\src\cross_tenant_integrity.test.ts:3198:          updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3199:        }),
  tools\src\cross_tenant_integrity.test.ts:3200:      );
  tools\src\cross_tenant_integrity.test.ts:3201:    });
  tools\src\cross_tenant_integrity.test.ts:3202:
  tools\src\cross_tenant_integrity.test.ts:3203:    test('Phase 6 r1 (Codex r1 #2) — audit row create with missing 
required field denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3204:      // hasOnly restricts the SET of keys but does not require their
  tools\src\cross_tenant_integrity.test.ts:3205:      // presence. After r1 the create rule combines hasAll + hasOnly, 
so
  tools\src\cross_tenant_integrity.test.ts:3206:      // omitting any required field rejects the write.
> tools\src\cross_tenant_integrity.test.ts:3207:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3208:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3209:        db
  tools\src\cross_tenant_integrity.test.ts:3210:          
.doc('shops/shop_1/system/project_reverts/history/audit-incomplete')
  tools\src\cross_tenant_integrity.test.ts:3211:          .set({
  tools\src\cross_tenant_integrity.test.ts:3212:            auditId: 'audit-incomplete',
  tools\src\cross_tenant_integrity.test.ts:3213:            projectId: 'rX',
  tools\src\cross_tenant_integrity.test.ts:3214:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:3215:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3216:            // reason intentionally absent
  tools\src\cross_tenant_integrity.test.ts:3217:            previousState: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3218:            previousAmountReceivedByShop: 100,
  tools\src\cross_tenant_integrity.test.ts:3219:            revertedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3220:          }),
  tools\src\cross_tenant_integrity.test.ts:3221:      );
  tools\src\cross_tenant_integrity.test.ts:3222:    });
  tools\src\cross_tenant_integrity.test.ts:3223:
  tools\src\cross_tenant_integrity.test.ts:3224:    test('Phase 6 r1 (Codex r1 #2) — audit row create with auditId 
mismatch to path denied', async () => {
  tools\src\cross_tenant_integrity.test.ts:3225:      // After r1 the create rule requires 
request.resource.data.auditId ==
  tools\src\cross_tenant_integrity.test.ts:3226:      // {auditId} from the path. Otherwise an operator could write a
  tools\src\cross_tenant_integrity.test.ts:3227:      // body-claims-A document at path-B and confuse later audit 
readers.
> tools\src\cross_tenant_integrity.test.ts:3228:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3229:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3230:        db
  tools\src\cross_tenant_integrity.test.ts:3231:          
.doc('shops/shop_1/system/project_reverts/history/audit-path-X')
  tools\src\cross_tenant_integrity.test.ts:3232:          .set({
  tools\src\cross_tenant_integrity.test.ts:3233:            auditId: 'audit-body-Y', // body lies about its audit 
identity
  tools\src\cross_tenant_integrity.test.ts:3234:            projectId: 'rY',
  tools\src\cross_tenant_integrity.test.ts:3235:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:3236:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3237:            reason: 'mismatched',
  tools\src\cross_tenant_integrity.test.ts:3238:            previousState: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3239:            previousAmountReceivedByShop: 100,
  tools\src\cross_tenant_integrity.test.ts:3240:            revertedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3241:          }),
  tools\src\cross_tenant_integrity.test.ts:3242:      );
  tools\src\cross_tenant_integrity.test.ts:3243:    });
  tools\src\cross_tenant_integrity.test.ts:3244:
  tools\src\cross_tenant_integrity.test.ts:3245:    test('Phase 6 — audit row read by anonymous user is denied', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:3246:      // Seed an audit row, then try to read as anonymous (no shopId 
claim,
  tools\src\cross_tenant_integrity.test.ts:3247:      // not yugmaAdmin).
  tools\src\cross_tenant_integrity.test.ts:3248:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3249:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3250:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3251:          .doc('shops/shop_1/system/project_reverts/history/audit-3')
  tools\src\cross_tenant_integrity.test.ts:3252:          .set({
  tools\src\cross_tenant_integrity.test.ts:3253:            auditId: 'audit-3',
  tools\src\cross_tenant_integrity.test.ts:3254:            projectId: 'r6',
  tools\src\cross_tenant_integrity.test.ts:3255:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:3256:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3257:            reason: 'r',
  tools\src\cross_tenant_integrity.test.ts:3258:            previousState: 'paid',
> tools\src\cross_tenant_integrity.test.ts:3263:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:3264:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:3265:      });
  tools\src\cross_tenant_integrity.test.ts:3266:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:3267:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3268:        
db.doc('shops/shop_1/system/project_reverts/history/audit-3').get(),
  tools\src\cross_tenant_integrity.test.ts:3269:      );
  tools\src\cross_tenant_integrity.test.ts:3270:    });
  tools\src\cross_tenant_integrity.test.ts:3271:  });
  tools\src\cross_tenant_integrity.test.ts:3272:});



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/shop_id_provider.dart' in C:\Alok\Business Projects\Almira-Project
 succeeded in 398ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern \"ProjectOperatorPatch\\(|ProjectOperatorRevertPatch|applyOperatorRevertPatch|applyOperatorPatch\\(\" -Context 0,3" in C:\Alok\Business Projects\Almira-Project
 succeeded in 2745ms:

> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await 
projectRepo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:733:                  project.projectId,
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:734:                  const 
ProjectOperatorPatch(state: ProjectState.delivering),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:735:                );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:736:                if (context.mounted) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:737:                  
ScaffoldMessenger.of(context).showSnackBar(
> apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:463:    await repo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:464:      ledgerId,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:465:      
UdhaarLedgerOperatorPatch(reminderCadenceDays: newCadence),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:466:    );
> apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:292:                      await 
repo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:293:                        ledger.ledgerId,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:294:                        
UdhaarLedgerOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:295:                          reminderOptInByBhaiya: 
value,
> packages\lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + 
`ProjectOperatorRevertPatch`
  packages\lib_core\lib\src\models\project_patch.dart:16://   - Cloud Functions import ONLY `ProjectSystemPatch`
  packages\lib_core\lib\src\models\project_patch.dart:17://
  packages\lib_core\lib\src\models\project_patch.dart:18:// Cross-imports are caught by 
`tools/audit_project_patch_imports.sh` in CI
> packages\lib_core\lib\src\models\project_patch.dart:217:  const factory ProjectOperatorPatch({
  packages\lib_core\lib\src\models\project_patch.dart:218:    ProjectState? state,
  packages\lib_core\lib\src\models\project_patch.dart:219:    int? totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:220:
> packages\lib_core\lib\src\models\project_patch.dart:307:/// applyOperatorPatch(state: closed) callsite.
  packages\lib_core\lib\src\models\project_patch.dart:308:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:309:class ProjectOperatorClosePatch with 
_$ProjectOperatorClosePatch {
  packages\lib_core\lib\src\models\project_patch.dart:310:  const factory ProjectOperatorClosePatch() = 
_ProjectOperatorClosePatch;
> packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
_$ProjectOperatorRevertPatch {
> packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
  packages\lib_core\lib\src\models\project_patch.dart:333:    required String revertedByUid,
  packages\lib_core\lib\src\models\project_patch.dart:334:    required String reason,
> packages\lib_core\lib\src\models\project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
  packages\lib_core\lib\src\models\project_patch.dart:336:
> packages\lib_core\lib\src\models\project_patch.dart:337:  const ProjectOperatorRevertPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:338:
  packages\lib_core\lib\src\models\project_patch.dart:339:  Map<String, Object?> toFirestoreMap() => <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:340:        'state': 'draft',
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1122:    return 'ProjectOperatorPatch(state: $state, 
totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: 
$committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: 
$customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, 
paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1123:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1124:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1125:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1192:  const factory _ProjectOperatorPatch(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1193:      {final ProjectState? state,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1194:      final int? totalAmount,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1195:      final int? amountReceivedByShop,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1472:mixin _$ProjectOperatorRevertPatch {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1473:  String get revertedByUid => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1474:  String get reason => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1475:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1476:  /// Create a copy of ProjectOperatorRevertPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1477:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1478:  @JsonKey(includeFromJson: false, includeToJson: 
false)
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1479:  
$ProjectOperatorRevertPatchCopyWith<ProjectOperatorRevertPatch>
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1480:      get copyWith => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1481:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1482:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1484:abstract class 
$ProjectOperatorRevertPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1485:  factory 
$ProjectOperatorRevertPatchCopyWith(ProjectOperatorRevertPatch value,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1486:          $Res Function(ProjectOperatorRevertPatch) 
then) =
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1487:      _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1488:          ProjectOperatorRevertPatch>;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1489:  @useResult
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1490:  $Res call({String revertedByUid, String reason});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1491:}
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:        $Val extends ProjectOperatorRevertPatch>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1496:    implements 
$ProjectOperatorRevertPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1497:  
_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1498:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1499:  // ignore: unused_field
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1500:  final $Val _value;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:  /// Create a copy of ProjectOperatorRevertPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1505:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1506:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1507:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1526:abstract class 
_$$ProjectOperatorRevertPatchImplCopyWith<$Res>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1527:    implements 
$ProjectOperatorRevertPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1528:  factory _$$ProjectOperatorRevertPatchImplCopyWith(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1529:          _$ProjectOperatorRevertPatchImpl value,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1530:          $Res 
Function(_$ProjectOperatorRevertPatchImpl) then) =
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1531:      
__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1532:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1533:  @useResult
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1534:  $Res call({String revertedByUid, String reason});
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1538:class 
__$$ProjectOperatorRevertPatchImplCopyWithImpl<$Res>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1539:    extends 
_$ProjectOperatorRevertPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1540:        _$ProjectOperatorRevertPatchImpl>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1541:    implements 
_$$ProjectOperatorRevertPatchImplCopyWith<$Res> {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1542:  __$$ProjectOperatorRevertPatchImplCopyWithImpl(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1543:      _$ProjectOperatorRevertPatchImpl _value,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1544:      $Res 
Function(_$ProjectOperatorRevertPatchImpl) _then)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1545:      : super(_value, _then);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1546:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1547:  /// Create a copy of ProjectOperatorRevertPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1548:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1549:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1550:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1555:    return _then(_$ProjectOperatorRevertPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1556:      revertedByUid: null == revertedByUid
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1557:          ? _value.revertedByUid
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1558:          : revertedByUid // ignore: 
cast_nullable_to_non_nullable
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1570:class _$ProjectOperatorRevertPatchImpl extends 
_ProjectOperatorRevertPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1571:  const _$ProjectOperatorRevertPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1572:      {required this.revertedByUid, required 
this.reason})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1573:      : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1574:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1582:    return 
'ProjectOperatorRevertPatch(revertedByUid: $revertedByUid, reason: $reason)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1583:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1584:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1585:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1589:            other is 
_$ProjectOperatorRevertPatchImpl &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1590:            (identical(other.revertedByUid, 
revertedByUid) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1591:                other.revertedByUid == 
revertedByUid) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1592:            (identical(other.reason, reason) || 
other.reason == reason));
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1598:  /// Create a copy of ProjectOperatorRevertPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1599:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1600:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1601:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1603:  
_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1604:      get copyWith => 
__$$ProjectOperatorRevertPatchImplCopyWithImpl<
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1605:          _$ProjectOperatorRevertPatchImpl>(this, 
_$identity);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1606:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1607:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1608:abstract class _ProjectOperatorRevertPatch extends 
ProjectOperatorRevertPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1609:  const factory _ProjectOperatorRevertPatch(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1610:      {required final String revertedByUid,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1611:      required final String reason}) = 
_$ProjectOperatorRevertPatchImpl;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1612:  const _ProjectOperatorRevertPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1613:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1614:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1615:  String get revertedByUid;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1619:  /// Create a copy of ProjectOperatorRevertPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1620:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1621:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1622:  @JsonKey(includeFromJson: false, includeToJson: 
false)
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1623:  
_$$ProjectOperatorRevertPatchImplCopyWith<_$ProjectOperatorRevertPatchImpl>
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1624:      get copyWith => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1625:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1626:
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:60:    String threadId,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:61:    ChatThreadOperatorPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:62:  ) async {
> packages\lib_core\lib\src\repositories\project_repo.dart:12://   2. applyOperatorPatch(projectId, 
ProjectOperatorPatch)   — shopkeeper_app
  packages\lib_core\lib\src\repositories\project_repo.dart:13://   3. applySystemPatch(projectId, ProjectSystemPatch)  
     — Cloud Functions
  packages\lib_core\lib\src\repositories\project_repo.dart:14://
  packages\lib_core\lib\src\repositories\project_repo.dart:15:// Typed cross-partition exception methods (PRD I6.12 
edge cases #1 + #2):
> packages\lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + 
ProjectOperatorRevertPatch
  packages\lib_core\lib\src\repositories\project_repo.dart:34://   Cloud Functions import only ProjectSystemPatch
  packages\lib_core\lib\src\repositories\project_repo.dart:35://
  packages\lib_core\lib\src\repositories\project_repo.dart:36:// Cross-imports are caught by 
`tools/audit_project_patch_imports.sh` in CI.
> packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:129:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:130:    ProjectOperatorPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:131:  ) async {
> packages\lib_core\lib\src\repositories\project_repo.dart:165:          'applyOperatorPatch(projectId=$projectId) 
with empty patch — skipping');
  packages\lib_core\lib\src\repositories\project_repo.dart:166:      return;
  packages\lib_core\lib\src\repositories\project_repo.dart:167:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:168:    map['updatedAt'] = FieldValue.serverTimestamp();
> packages\lib_core\lib\src\repositories\project_repo.dart:247:  /// the generic applyOperatorPatch(state: closed) 
callsite.
  packages\lib_core\lib\src\repositories\project_repo.dart:248:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:249:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:250:  ///   - 'not-found': project does not exist
> packages\lib_core\lib\src\repositories\project_repo.dart:317:  Future<void> applyOperatorRevertPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:318:    String projectId,
> packages\lib_core\lib\src\repositories\project_repo.dart:319:    ProjectOperatorRevertPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:320:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:321:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:322:    final auditRef = _firestore
> packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:170:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:171:    String ledgerId,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:172:    UdhaarLedgerOperatorPatch patch,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:173:  ) async {
> packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:51:  // const 
illegalOperatorPatch = ProjectOperatorPatch(
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:52:  //   totalAmount: 25000,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:53:  //   amountReceivedByShop: 
25000,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:54:  // );
> packages\lib_core\test\repositories\project_repo_test.dart:648:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:649:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:650:          const ProjectOperatorPatch(state: 
ProjectState.paid),
  packages\lib_core\test\repositories\project_repo_test.dart:651:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:652:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:653:          (e) => e.code, 'code', 'use-typed-method',
> packages\lib_core\test\repositories\project_repo_test.dart:661:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:662:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:663:          const ProjectOperatorPatch(state: 
ProjectState.closed),
  packages\lib_core\test\repositories\project_repo_test.dart:664:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:665:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:666:          (e) => e.code, 'code', 'use-typed-method',
> packages\lib_core\test\repositories\project_repo_test.dart:675:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:676:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:677:          const 
ProjectOperatorPatch(amountReceivedByShop: 1000),
  packages\lib_core\test\repositories\project_repo_test.dart:678:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:679:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:680:          (e) => e.code, 'code', 'use-typed-method',
> packages\lib_core\test\repositories\project_repo_test.dart:688:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:689:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:690:          ProjectOperatorPatch(paidAt: DateTime(2026, 
4, 30)),
  packages\lib_core\test\repositories\project_repo_test.dart:691:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:692:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:693:          (e) => e.code, 'code', 'use-typed-method',
> packages\lib_core\test\repositories\project_repo_test.dart:701:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:702:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:703:          ProjectOperatorPatch(closedAt: 
DateTime(2026, 4, 30)),
  packages\lib_core\test\repositories\project_repo_test.dart:704:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:705:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:706:          (e) => e.code, 'code', 'use-typed-method',
> packages\lib_core\test\repositories\project_repo_test.dart:714:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:715:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:716:          const ProjectOperatorPatch(paymentMethod: 
'cash'),
  packages\lib_core\test\repositories\project_repo_test.dart:717:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:718:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:719:          (e) => e.code, 'code', 'use-typed-method',
> packages\lib_core\test\repositories\project_repo_test.dart:727:      await repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:728:        id,
> packages\lib_core\test\repositories\project_repo_test.dart:729:        const ProjectOperatorPatch(state: 
ProjectState.delivering),
  packages\lib_core\test\repositories\project_repo_test.dart:730:      );
  packages\lib_core\test\repositories\project_repo_test.dart:731:      final data = (await 
projectsCol.doc(id).get()).data()!;
  packages\lib_core\test\repositories\project_repo_test.dart:732:      expect(data['state'], 'delivering');
> packages\lib_core\test\repositories\project_repo_test.dart:738:      await repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:739:        id,
> packages\lib_core\test\repositories\project_repo_test.dart:740:        const 
ProjectOperatorPatch(customerDisplayName: 'Sunita ji'),
  packages\lib_core\test\repositories\project_repo_test.dart:741:      );
  packages\lib_core\test\repositories\project_repo_test.dart:742:      final data = (await 
projectsCol.doc(id).get()).data()!;
  packages\lib_core\test\repositories\project_repo_test.dart:743:      expect(data['customerDisplayName'], 'Sunita 
ji');
> packages\lib_core\test\repositories\project_repo_test.dart:963:  // applyOperatorRevertPatch — Phase 6 (operator's 
typed revert + audit row)
  packages\lib_core\test\repositories\project_repo_test.dart:964:  //
  packages\lib_core\test\repositories\project_repo_test.dart:965:  // Reverts any reachable post-draft state back to 
draft, nulling every
  packages\lib_core\test\repositories\project_repo_test.dart:966:  // downstream timestamp and the Triple Zero field, 
and writes a best-effort
> packages\lib_core\test\repositories\project_repo_test.dart:973:  group('applyOperatorRevertPatch', () {
  packages\lib_core\test\repositories\project_repo_test.dart:974:    test('reverts a paid project to draft, nulling 
all downstream timestamps',
  packages\lib_core\test\repositories\project_repo_test.dart:975:        () async {
  packages\lib_core\test\repositories\project_repo_test.dart:976:      await projectsCol.doc('p-revert-paid').set({
> packages\lib_core\test\repositories\project_repo_test.dart:989:      await repo.applyOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:990:        'p-revert-paid',
> packages\lib_core\test\repositories\project_repo_test.dart:991:        const ProjectOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:992:          revertedByUid: 'op-alice',
  packages\lib_core\test\repositories\project_repo_test.dart:993:          reason: 'Customer disputed payment',
  packages\lib_core\test\repositories\project_repo_test.dart:994:        ),
> packages\lib_core\test\repositories\project_repo_test.dart:1023:      await repo.applyOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1024:        'p-revert-audit',
> packages\lib_core\test\repositories\project_repo_test.dart:1025:        const ProjectOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1026:          revertedByUid: 'op-bob',
  packages\lib_core\test\repositories\project_repo_test.dart:1027:          reason: 'wrong customer',
  packages\lib_core\test\repositories\project_repo_test.dart:1028:        ),
> packages\lib_core\test\repositories\project_repo_test.dart:1051:        () => repo.applyOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1052:          'missing',
> packages\lib_core\test\repositories\project_repo_test.dart:1053:          const ProjectOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1054:            revertedByUid: 'op-x',
  packages\lib_core\test\repositories\project_repo_test.dart:1055:            reason: 'r',
  packages\lib_core\test\repositories\project_repo_test.dart:1056:          ),
> packages\lib_core\test\repositories\project_repo_test.dart:1078:        () => repo.applyOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1079:          'p-already-draft',
> packages\lib_core\test\repositories\project_repo_test.dart:1080:          const ProjectOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1081:            revertedByUid: 'op-y',
  packages\lib_core\test\repositories\project_repo_test.dart:1082:            reason: 'r',
  packages\lib_core\test\repositories\project_repo_test.dart:1083:          ),
> packages\lib_core\test\repositories\project_repo_test.dart:1108:        () => repo.applyOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1109:          'p-cancelled',
> packages\lib_core\test\repositories\project_repo_test.dart:1110:          const ProjectOperatorRevertPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:1111:            revertedByUid: 'op-z',
  packages\lib_core\test\repositories\project_repo_test.dart:1112:            reason: 'r',
  packages\lib_core\test\repositories\project_repo_test.dart:1113:          ),
> packages\lib_core\test\cross_tenant_integrity_test.dart:179:        const operator = 
ProjectOperatorPatch(totalAmount: 25000);
  packages\lib_core\test\cross_tenant_integrity_test.dart:180:
  packages\lib_core\test\cross_tenant_integrity_test.dart:181:        // At the type level these cannot be assigned to 
each other.
  packages\lib_core\test\cross_tenant_integrity_test.dart:182:        // This test just asserts the runtimeType is 
distinct so a future
> packages\lib_core\test\cross_tenant_integrity_test.dart:213:        const patch = ProjectOperatorPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:214:          state: ProjectState.paid,
  packages\lib_core\test\cross_tenant_integrity_test.dart:215:          totalAmount: 25000,
  packages\lib_core\test\cross_tenant_integrity_test.dart:216:          amountReceivedByShop: 25000,
> packages\lib_core\test\cross_tenant_integrity_test.dart:295:      test('applyOperatorRevertPatch writes audit row 
scoped to caller shopId (Phase 6)', () async {
  packages\lib_core\test\cross_tenant_integrity_test.dart:296:        // Cross-tenant shape invariant: the audit row 
written by
> packages\lib_core\test\cross_tenant_integrity_test.dart:297:        // applyOperatorRevertPatch must live under the 
SAME shopId path
  packages\lib_core\test\cross_tenant_integrity_test.dart:298:        // that the project does. Proves the new method 
respects the
  packages\lib_core\test\cross_tenant_integrity_test.dart:299:        // tenant scoping that the rest of ProjectRepo 
enforces.
  packages\lib_core\test\cross_tenant_integrity_test.dart:300:        const shopId = 'sunil-trading-company';
> packages\lib_core\test\cross_tenant_integrity_test.dart:317:        await repo.applyOperatorRevertPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:318:          'p-revert-shape',
> packages\lib_core\test\cross_tenant_integrity_test.dart:319:          const ProjectOperatorRevertPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:320:            revertedByUid: 'op-shape',
  packages\lib_core\test\cross_tenant_integrity_test.dart:321:            reason: 'shape test',
  packages\lib_core\test\cross_tenant_integrity_test.dart:322:          ),



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/repositories/project_repo.dart -TotalCount 40' in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "match /shops" -Context 0,5' in C:\Alok\Business Projects\Almira-Project
 succeeded in 426ms:

> firestore.rules:185:    match /shops/{shopId} {
  firestore.rules:186:      allow read: if isSignedIn();
  firestore.rules:187:      allow create: if false; // shops are created server-side via admin SDK
  firestore.rules:188:      allow update: if isShopOperator(shopId) && shopIsWritable(shopId);
  firestore.rules:189:      allow delete: if false;
  firestore.rules:190:



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules | Select-String -Pattern "isYugmaAdmin|isOperatorOf|isCustomerOf" -Context 3,3' in C:\Alok\Business Projects\Almira-Project
 succeeded in 430ms:

  +        allow read, write: if false;
  +
  +        match /history/{auditId} {
> +          allow read: if isYugmaAdmin() || isShopOperator(shopId);
  +          // Codex Phase 6 r1 #2: hasOnly restricts the SET of keys but does
  +          // not require presence; combine with hasAll to require the full
  +          // 8-field shape, and verify auditId matches the path. Append-only


warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --check 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 397ms:
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "paymentMethod" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2808ms:

  apps\customer_app\lib\features\project\payment_screen.dart:418:    }
  apps\customer_app\lib\features\project\payment_screen.dart:419:    if (state == ProjectState.committed &&
> apps\customer_app\lib\features\project\payment_screen.dart:420:        flowState.project?.paymentMethod == 'cod') {
  apps\customer_app\lib\features\project\payment_screen.dart:421:      return strings.codConfirmNote;
  apps\customer_app\lib\features\project\payment_screen.dart:422:    }
  apps\customer_app\lib\features\project\payment_screen.dart:423:    return strings.paymentSuccessPakka;
  apps\customer_app\lib\features\project\payment_screen.dart:424:  }
  apps\customer_app\lib\features\project\payment_screen.dart:431:    if (state == ProjectState.awaitingVerification ||
  apps\customer_app\lib\features\project\payment_screen.dart:432:        (state == ProjectState.committed &&
> apps\customer_app\lib\features\project\payment_screen.dart:433:            flowState.project?.paymentMethod == 
'cod')) {
  apps\customer_app\lib\features\project\payment_screen.dart:434:      return null;
  apps\customer_app\lib\features\project\payment_screen.dart:435:    }
  apps\customer_app\lib\features\project\payment_screen.dart:436:    return null;
  apps\customer_app\lib\features\project\payment_screen.dart:437:  }
  apps\customer_app\test\features\project\payment_controller_test.dart:8://
  apps\customer_app\test\features\project\payment_controller_test.dart:9://   1. confirmPayment / UPI claim → 
committed → awaiting_verification
> apps\customer_app\test\features\project\payment_controller_test.dart:10://   2. selectCod → stays committed, 
paymentMethod=cod, no money write
  apps\customer_app\test\features\project\payment_controller_test.dart:11://   3. selectBankTransfer → committed → 
awaiting_verification, method=bank_transfer
  apps\customer_app\test\features\project\payment_controller_test.dart:12://   4. None of these write 
amountReceivedByShop or paidAt
  apps\customer_app\test\features\project\payment_controller_test.dart:13:// 
=============================================================================
  apps\customer_app\test\features\project\payment_controller_test.dart:14:
  apps\customer_app\test\features\project\payment_controller_test.dart:61:    final data = (await 
projectsCol.doc(projectId).get()).data()!;
  apps\customer_app\test\features\project\payment_controller_test.dart:62:    expect(data['state'], 
'awaiting_verification');
> apps\customer_app\test\features\project\payment_controller_test.dart:63:    expect(data['paymentMethod'], 'upi');
  apps\customer_app\test\features\project\payment_controller_test.dart:64:    expect((data['amountReceivedByShop'] as 
num?)?.toInt() ?? 0, 0);
  apps\customer_app\test\features\project\payment_controller_test.dart:65:    expect(data['paidAt'], isNull);
  apps\customer_app\test\features\project\payment_controller_test.dart:66:  });
  apps\customer_app\test\features\project\payment_controller_test.dart:67:
  apps\customer_app\test\features\project\payment_controller_test.dart:74:    );
  apps\customer_app\test\features\project\payment_controller_test.dart:75:    final data = (await 
projectsCol.doc(projectId).get()).data()!;
> apps\customer_app\test\features\project\payment_controller_test.dart:76:    expect(data['paymentMethod'], 'cod');
  apps\customer_app\test\features\project\payment_controller_test.dart:77:    final stateAfter = data['state'];
  apps\customer_app\test\features\project\payment_controller_test.dart:78:    expect(
  apps\customer_app\test\features\project\payment_controller_test.dart:79:      stateAfter == null || stateAfter == 
'committed',
  apps\customer_app\test\features\project\payment_controller_test.dart:80:      isTrue,
  apps\customer_app\test\features\project\payment_controller_test.dart:92:    final data = (await 
projectsCol.doc(projectId).get()).data()!;
  apps\customer_app\test\features\project\payment_controller_test.dart:93:    expect(data['state'], 
'awaiting_verification');
> apps\customer_app\test\features\project\payment_controller_test.dart:94:    expect(data['paymentMethod'], 
'bank_transfer');
  apps\customer_app\test\features\project\payment_controller_test.dart:95:    expect(data['paidAt'], isNull);
  apps\customer_app\test\features\project\payment_controller_test.dart:96:    expect((data['amountReceivedByShop'] as 
num?)?.toInt() ?? 0, 0);
  apps\customer_app\test\features\project\payment_controller_test.dart:97:  });
  apps\customer_app\test\features\project\payment_controller_test.dart:98:
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:315:            // delivery and run Mark Paid.
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:316:            if (project.state == 
ProjectState.committed &&
> apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:317:                project.paymentMethod == 
'cod') ...[
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:318:              Container(
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:319:                padding: const 
EdgeInsets.symmetric(
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:320:                  horizontal: 
YugmaSpacing.s2,
  apps\shopkeeper_app\lib\features\orders\active_projects_screen.dart:321:                  vertical: YugmaSpacing.s1,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:560:        // Phase 3: Mark Paid is the 
operator's only path to ProjectState.paid.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:561:        // The predicate is extracted as 
`isMarkPaidVisibleFor` for direct
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:562:        // unit testing. The mark-paid call 
forwards project.paymentMethod
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:563:        // (set to 'upi' or 'bank_transfer' 
by the customer's claim, 'cod' by
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:564:        // the customer's COD self-tag, or 
null/cash for in-person commits)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:565:        // so the audit trail records the 
actual method.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:566:        if 
(isMarkPaidVisibleFor(project.state)) ...[
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:614:        // C3.11 + Phase 3: Delivery 
confirmation visible only for paid /
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:615:        // delivering. For COD, the operator 
first runs Mark Paid (which
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:616:        // sets paymentMethod=cod + 
amountReceivedByShop=totalAmount), then
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:617:        // Mark Delivered. Predicate 
extracted for unit testing.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:618:        if 
(isMarkDeliveredVisibleFor(project.state))
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:619:          SizedBox(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:620:            height: YugmaSpacing.s12,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:795:                // Phase 4 G3: repo from 
provider. Phase 3: typed mark-paid
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:796:                // patch atomically sets 
state, paidAt, amountReceivedByShop,
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:797:                // and paymentMethod inside a 
transaction that re-asserts
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:798:                // the Triple Zero invariant.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:799:                final projectRepo = 
ref.read(projectRepoProvider);
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:800:                await 
projectRepo.applyOperatorMarkPaidPatch(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:801:                  project.projectId,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:802:                  
ProjectOperatorMarkPaidPatch(
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:803:                    paymentMethod: 
project.paymentMethod ?? 'cash',
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:804:                  ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:805:                );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:806:                if (context.mounted) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:807:                  
ScaffoldMessenger.of(context).showSnackBar(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1032:                value: selectedMethod,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1033:                decoration: InputDecoration(
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1034:                  labelText: 
strings.udhaarPaymentMethodLabel,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1035:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1036:                ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1037:                items: const [
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1038:                  DropdownMenuItem(value: 
'cash', child: Text('नकद')),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:321:                value: selectedMethod,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:322:                decoration: InputDecoration(
> apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:323:                  labelText: 
strings.udhaarPaymentMethodLabel,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:324:                  labelStyle: 
TextStyle(fontFamily: YugmaFonts.devaBody),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:325:                ),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:326:                items: const [
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:327:                  DropdownMenuItem(value: 
'cash', child: Text('नकद')),
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:103:  });
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:104:
> apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:105:  group('paymentMethod handoff to 
applyOperatorMarkPaidPatch', () {
> apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:106:    // The screen's _confirmMarkPaid 
forwards `project.paymentMethod ?? 'cash'`
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:107:    // into 
ProjectOperatorMarkPaidPatch. The repo asserts the method is in
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:108:    // {cash, upi, cod, 
bank_transfer}; this test pins the screen's mapping
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:109:    // for each customer-set method so 
future edits cannot silently drop
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:110:    // the audit trail.
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:111:
> apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:112:    String resolveMethod(String? 
projectPaymentMethod) =>
> apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:113:        projectPaymentMethod ?? 'cash';
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:114:
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:115:    test('upi (awaiting_verification 
customer claim) flows through', () {
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:116:      expect(resolveMethod('upi'), 
'upi');
  apps\shopkeeper_app\test\features\orders\project_detail_actions_test.dart:117:    });
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:11://
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:12:// What this test proves end-to-end:
> apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:13://   1. An awaiting_verification project 
with paymentMethod=upi renders the
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:14://      "भुगतान मिला" Mark Paid button 
(Phase 3 r5 visibility fix).
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:15://   2. Tapping the button triggers the 
dialog confirm flow.
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:16://   3. The confirm flow calls 
applyOperatorMarkPaidPatch under the hood
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:17://      (the typed transactional path).
> apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:18://   4. The Firestore doc reflects 
state=paid, paymentMethod=upi,
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:19://      
amountReceivedByShop=totalAmount, paidAt non-null.
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:20:// 
=============================================================================
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:21:
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:22:import 
'package:cloud_firestore/cloud_firestore.dart';
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:58:    'totalAmount': 18000,
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:59:    'amountReceivedByShop': 0,
> apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:60:    'paymentMethod': 'upi',
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:61:    'customerVpa': 'sunita@okicici',
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:62:    'lineItems': <Map<String, 
dynamic>>[],
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:63:    'createdAt': 
Timestamp.fromDate(DateTime(2026, 5, 1)),
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:64:  });
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:122:      expect(data['state'], 'paid',
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:123:          reason: 'mark-paid must 
transition state to paid');
> apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:124:      expect(data['paymentMethod'], 
'upi',
> apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:125:          reason: 'mark-paid must 
preserve customer-claimed paymentMethod');
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:126:      
expect(data['amountReceivedByShop'], 18000,
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:127:          reason: 'Triple Zero: 
amountReceivedByShop = totalAmount');
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:128:      expect(data['paidAt'], isNotNull,
  apps\shopkeeper_app\test\features\orders\project_detail_screen_test.dart:129:          reason: 'mark-paid must stamp 
paidAt');
  packages\lib_core\lib\src\invoice\invoice_template.dart:112:
  packages\lib_core\lib\src\invoice\invoice_template.dart:113:    // Payment method in Devanagari (AC #4).
> packages\lib_core\lib\src\invoice\invoice_template.dart:114:    final paymentMethodLabel = switch 
(project.paymentMethod) {
  packages\lib_core\lib\src\invoice\invoice_template.dart:115:      'upi' => 'UPI',
  packages\lib_core\lib\src\invoice\invoice_template.dart:116:      'cod' => 'नकद (डिलीवरी पर)',
  packages\lib_core\lib\src\invoice\invoice_template.dart:117:      'bank_transfer' => 'बैंक ट्रांसफ़र',
  packages\lib_core\lib\src\invoice\invoice_template.dart:118:      'udhaar' => 'उधार खाता',
  packages\lib_core\lib\src\invoice\invoice_template.dart:192:            ],
  packages\lib_core\lib\src\invoice\invoice_template.dart:193:          ),
> packages\lib_core\lib\src\invoice\invoice_template.dart:194:          if (paymentMethodLabel.isNotEmpty) ...[
  packages\lib_core\lib\src\invoice\invoice_template.dart:195:            pw.SizedBox(height: 4),
  packages\lib_core\lib\src\invoice\invoice_template.dart:196:            pw.Row(
  packages\lib_core\lib\src\invoice\invoice_template.dart:197:              mainAxisAlignment: 
pw.MainAxisAlignment.end,
  packages\lib_core\lib\src\invoice\invoice_template.dart:198:              children: [
  packages\lib_core\lib\src\invoice\invoice_template.dart:199:                pw.Text('भुगतान: ', style: captionStyle),
> packages\lib_core\lib\src\invoice\invoice_template.dart:200:                pw.Text(paymentMethodLabel, style: 
captionStyle),
  packages\lib_core\lib\src\invoice\invoice_template.dart:201:              ],
  packages\lib_core\lib\src\invoice\invoice_template.dart:202:            ),
  packages\lib_core\lib\src\invoice\invoice_template.dart:203:          ],
  packages\lib_core\lib\src\invoice\invoice_template.dart:204:
  packages\lib_core\lib\src\locale\strings_base.dart:688:
  packages\lib_core\lib\src\locale\strings_base.dart:689:  /// "Payment method" input label.
> packages\lib_core\lib\src\locale\strings_base.dart:690:  String get udhaarPaymentMethodLabel;
  packages\lib_core\lib\src\locale\strings_base.dart:691:
  packages\lib_core\lib\src\locale\strings_base.dart:692:  /// Payment recorded success toast.
  packages\lib_core\lib\src\locale\strings_base.dart:693:  String get udhaarPaymentRecordedSuccess;
  packages\lib_core\lib\src\locale\strings_base.dart:694:
  packages\lib_core\lib\src\locale\strings_en.dart:617:  String get udhaarAmountPaidLabel => 'Amount received';
  packages\lib_core\lib\src\locale\strings_en.dart:618:  @override
> packages\lib_core\lib\src\locale\strings_en.dart:619:  String get udhaarPaymentMethodLabel => 'Payment method';
  packages\lib_core\lib\src\locale\strings_en.dart:620:  @override
  packages\lib_core\lib\src\locale\strings_en.dart:621:  String get udhaarPaymentRecordedSuccess => 'Payment recorded';
  packages\lib_core\lib\src\locale\strings_en.dart:622:  @override
  packages\lib_core\lib\src\locale\strings_en.dart:623:  String get udhaarLedgerClosed => 'Udhaar khaata closed — 
balance zero';
  packages\lib_core\lib\src\locale\strings_hi.dart:621:  String get udhaarAmountPaidLabel => 'कितना मिला?';
  packages\lib_core\lib\src\locale\strings_hi.dart:622:  @override
> packages\lib_core\lib\src\locale\strings_hi.dart:623:  String get udhaarPaymentMethodLabel => 'किस तरह?';
  packages\lib_core\lib\src\locale\strings_hi.dart:624:  @override
  packages\lib_core\lib\src\locale\strings_hi.dart:625:  String get udhaarPaymentRecordedSuccess => 'भुगतान दर्ज हुआ';
  packages\lib_core\lib\src\locale\strings_hi.dart:626:  @override
  packages\lib_core\lib\src\locale\strings_hi.dart:627:  String get udhaarLedgerClosed => 'उधार खाता बंद — बाकी शून्य';
  packages\lib_core\lib\src\models\project.dart:111:    /// Operator-owned. Payment method chosen by customer at 
checkout.
  packages\lib_core\lib\src\models\project.dart:112:    /// One of: "upi", "cod", "bank_transfer", "udhaar". Null for 
draft.
> packages\lib_core\lib\src\models\project.dart:113:    String? paymentMethod,
  packages\lib_core\lib\src\models\project.dart:114:
  packages\lib_core\lib\src\models\project.dart:115:    /// Operator-owned. Links to the ADR-010 accounting mirror.
  packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.dart:117:
  packages\lib_core\lib\src\models\project.freezed.dart:67:  /// Operator-owned. Payment method chosen by customer at 
checkout.
  packages\lib_core\lib\src\models\project.freezed.dart:68:  /// One of: "upi", "cod", "bank_transfer", "udhaar". Null 
for draft.
> packages\lib_core\lib\src\models\project.freezed.dart:69:  String? get paymentMethod => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project.freezed.dart:70:
  packages\lib_core\lib\src\models\project.freezed.dart:71:  /// Operator-owned. Links to the ADR-010 accounting 
mirror.
  packages\lib_core\lib\src\models\project.freezed.dart:72:  String? get udhaarLedgerId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project.freezed.dart:73:
  packages\lib_core\lib\src\models\project.freezed.dart:121:      String? customerVpa,
  packages\lib_core\lib\src\models\project.freezed.dart:122:      String? decisionCircleId,
> packages\lib_core\lib\src\models\project.freezed.dart:123:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:124:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:125:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:126:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:127:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:163:    Object? customerVpa = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:164:    Object? decisionCircleId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:165:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:166:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:167:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:168:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:169:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:244:          : decisionCircleId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:245:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:246:      paymentMethod: freezed == paymentMethod
> packages\lib_core\lib\src\models\project.freezed.dart:247:          ? _value.paymentMethod
> packages\lib_core\lib\src\models\project.freezed.dart:248:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:249:              as String?,
  packages\lib_core\lib\src\models\project.freezed.dart:250:      udhaarLedgerId: freezed == udhaarLedgerId
  packages\lib_core\lib\src\models\project.freezed.dart:251:          ? _value.udhaarLedgerId
  packages\lib_core\lib\src\models\project.freezed.dart:252:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:302:      String? customerVpa,
  packages\lib_core\lib\src\models\project.freezed.dart:303:      String? decisionCircleId,
> packages\lib_core\lib\src\models\project.freezed.dart:304:      String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:305:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:306:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:307:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:308:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:342:    Object? customerVpa = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:343:    Object? decisionCircleId = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:344:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:345:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:346:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:347:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:348:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:423:          : decisionCircleId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:424:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:425:      paymentMethod: freezed == paymentMethod
> packages\lib_core\lib\src\models\project.freezed.dart:426:          ? _value.paymentMethod
> packages\lib_core\lib\src\models\project.freezed.dart:427:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:428:              as String?,
  packages\lib_core\lib\src\models\project.freezed.dart:429:      udhaarLedgerId: freezed == udhaarLedgerId
  packages\lib_core\lib\src\models\project.freezed.dart:430:          ? _value.udhaarLedgerId
  packages\lib_core\lib\src\models\project.freezed.dart:431:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:477:      this.customerVpa,
  packages\lib_core\lib\src\models\project.freezed.dart:478:      this.decisionCircleId,
> packages\lib_core\lib\src\models\project.freezed.dart:479:      this.paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:480:      this.udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:481:      this.unreadCountForShopkeeper = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:482:      this.lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:483:      this.lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:567:  /// One of: "upi", "cod", "bank_transfer", "udhaar". 
Null for draft.
  packages\lib_core\lib\src\models\project.freezed.dart:568:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:569:  final String? paymentMethod;
  packages\lib_core\lib\src\models\project.freezed.dart:570:
  packages\lib_core\lib\src\models\project.freezed.dart:571:  /// Operator-owned. Links to the ADR-010 accounting 
mirror.
  packages\lib_core\lib\src\models\project.freezed.dart:572:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:573:  final String? udhaarLedgerId;
  packages\lib_core\lib\src\models\project.freezed.dart:597:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:598:  String toString() {
> packages\lib_core\lib\src\models\project.freezed.dart:599:    return 'Project(projectId: $projectId, shopId: 
$shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: 
$unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, 
lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, 
customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: 
$decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
$unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: 
$updatedAt, createdAt: $createdAt)';
  packages\lib_core\lib\src\models\project.freezed.dart:600:  }
  packages\lib_core\lib\src\models\project.freezed.dart:601:
  packages\lib_core\lib\src\models\project.freezed.dart:602:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:603:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project.freezed.dart:638:            (identical(other.decisionCircleId, 
decisionCircleId) ||
  packages\lib_core\lib\src\models\project.freezed.dart:639:                other.decisionCircleId == 
decisionCircleId) &&
> packages\lib_core\lib\src\models\project.freezed.dart:640:            (identical(other.paymentMethod, paymentMethod) 
||
> packages\lib_core\lib\src\models\project.freezed.dart:641:                other.paymentMethod == paymentMethod) &&
  packages\lib_core\lib\src\models\project.freezed.dart:642:            (identical(other.udhaarLedgerId, 
udhaarLedgerId) ||
  packages\lib_core\lib\src\models\project.freezed.dart:643:                other.udhaarLedgerId == udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project.freezed.dart:644:            (identical(
  packages\lib_core\lib\src\models\project.freezed.dart:645:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
  packages\lib_core\lib\src\models\project.freezed.dart:677:        customerVpa,
  packages\lib_core\lib\src\models\project.freezed.dart:678:        decisionCircleId,
> packages\lib_core\lib\src\models\project.freezed.dart:679:        paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:680:        udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:681:        unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:682:        lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:683:        lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:722:      final String? customerVpa,
  packages\lib_core\lib\src\models\project.freezed.dart:723:      final String? decisionCircleId,
> packages\lib_core\lib\src\models\project.freezed.dart:724:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project.freezed.dart:725:      final String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:726:      final int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:727:      final String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:728:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:796:  /// One of: "upi", "cod", "bank_transfer", "udhaar". 
Null for draft.
  packages\lib_core\lib\src\models\project.freezed.dart:797:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:798:  String? get paymentMethod;
  packages\lib_core\lib\src\models\project.freezed.dart:799:
  packages\lib_core\lib\src\models\project.freezed.dart:800:  /// Operator-owned. Links to the ADR-010 accounting 
mirror.
  packages\lib_core\lib\src\models\project.freezed.dart:801:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:802:  String? get udhaarLedgerId;
  packages\lib_core\lib\src\models\project.g.dart:41:      customerVpa: json['customerVpa'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:42:      decisionCircleId: json['decisionCircleId'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:43:      paymentMethod: json['paymentMethod'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:44:      udhaarLedgerId: json['udhaarLedgerId'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:45:      unreadCountForShopkeeper:
  packages\lib_core\lib\src\models\project.g.dart:46:          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 
0,
  packages\lib_core\lib\src\models\project.g.dart:47:      lastMessagePreview: json['lastMessagePreview'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:75:      'customerVpa': instance.customerVpa,
  packages\lib_core\lib\src\models\project.g.dart:76:      'decisionCircleId': instance.decisionCircleId,
> packages\lib_core\lib\src\models\project.g.dart:77:      'paymentMethod': instance.paymentMethod,
  packages\lib_core\lib\src\models\project.g.dart:78:      'udhaarLedgerId': instance.udhaarLedgerId,
  packages\lib_core\lib\src\models\project.g.dart:79:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.g.dart:80:      'lastMessagePreview': instance.lastMessagePreview,
  packages\lib_core\lib\src\models\project.g.dart:81:      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project_patch.dart:137:///
  packages\lib_core\lib\src\models\project_patch.dart:138:/// Security rule gate (D.2 branch (3)): source state == 
'committed', target
> packages\lib_core\lib\src\models\project_patch.dart:139:/// state == 'awaiting_verification', paymentMethod ∈ {upi, 
bank_transfer},
> packages\lib_core\lib\src\models\project_patch.dart:140:/// affectedKeys ⊆ {state, paymentMethod, customerVpa, 
updatedAt}.
  packages\lib_core\lib\src\models\project_patch.dart:141:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:142:class ProjectCustomerPaymentPatch with 
_$ProjectCustomerPaymentPatch {
  packages\lib_core\lib\src\models\project_patch.dart:143:  const factory ProjectCustomerPaymentPatch({
  packages\lib_core\lib\src\models\project_patch.dart:144:    /// UPI VPA the customer used (captured from the UPI 
intent return).
  packages\lib_core\lib\src\models\project_patch.dart:153:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:154:      'state': 'awaiting_verification',
> packages\lib_core\lib\src\models\project_patch.dart:155:      'paymentMethod': 'upi',
  packages\lib_core\lib\src\models\project_patch.dart:156:      if (customerVpa != null) 'customerVpa': customerVpa,
  packages\lib_core\lib\src\models\project_patch.dart:157:    };
  packages\lib_core\lib\src\models\project_patch.dart:158:  }
  packages\lib_core\lib\src\models\project_patch.dart:159:}
  packages\lib_core\lib\src\models\project_patch.dart:168:///
  packages\lib_core\lib\src\models\project_patch.dart:169:/// Security rule gate (D.1 same-state COD branch): source 
state == 'committed',
> packages\lib_core\lib\src\models\project_patch.dart:170:/// target state == 'committed', paymentMethod == 'cod', 
affectedKeys ⊆
> packages\lib_core\lib\src\models\project_patch.dart:171:/// {paymentMethod, updatedAt}.
  packages\lib_core\lib\src\models\project_patch.dart:172:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:173:class ProjectCustomerCodPatch with _$ProjectCustomerCodPatch 
{
  packages\lib_core\lib\src\models\project_patch.dart:174:  const factory ProjectCustomerCodPatch() = 
_ProjectCustomerCodPatch;
  packages\lib_core\lib\src\models\project_patch.dart:175:
  packages\lib_core\lib\src\models\project_patch.dart:177:
  packages\lib_core\lib\src\models\project_patch.dart:178:  Map<String, Object?> toFirestoreMap() {
> packages\lib_core\lib\src\models\project_patch.dart:179:    // Phase 3: paymentMethod-only; no state change.
  packages\lib_core\lib\src\models\project_patch.dart:180:    return <String, Object?>{
> packages\lib_core\lib\src\models\project_patch.dart:181:      'paymentMethod': 'cod',
  packages\lib_core\lib\src\models\project_patch.dart:182:    };
  packages\lib_core\lib\src\models\project_patch.dart:183:  }
  packages\lib_core\lib\src\models\project_patch.dart:184:}
  packages\lib_core\lib\src\models\project_patch.dart:185:
  packages\lib_core\lib\src\models\project_patch.dart:200:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:201:      'state': 'awaiting_verification',
> packages\lib_core\lib\src\models\project_patch.dart:202:      'paymentMethod': 'bank_transfer',
  packages\lib_core\lib\src\models\project_patch.dart:203:    };
  packages\lib_core\lib\src\models\project_patch.dart:204:  }
  packages\lib_core\lib\src\models\project_patch.dart:205:}
  packages\lib_core\lib\src\models\project_patch.dart:206:
  packages\lib_core\lib\src\models\project_patch.dart:231:    String? customerVpa,
  packages\lib_core\lib\src\models\project_patch.dart:232:    String? decisionCircleId,
> packages\lib_core\lib\src\models\project_patch.dart:233:    String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project_patch.dart:236:  }) = _ProjectOperatorPatch;
  packages\lib_core\lib\src\models\project_patch.dart:237:
  packages\lib_core\lib\src\models\project_patch.dart:258:    if (customerVpa != null) out['customerVpa'] = 
customerVpa;
  packages\lib_core\lib\src\models\project_patch.dart:259:    if (decisionCircleId != null) out['decisionCircleId'] = 
decisionCircleId;
> packages\lib_core\lib\src\models\project_patch.dart:260:    if (paymentMethod != null) out['paymentMethod'] = 
paymentMethod;
  packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
  packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.dart:264:    }
  packages\lib_core\lib\src\models\project_patch.dart:270:/// the ONLY repo path that can move a project to `paid`. 
The repo transaction:
  packages\lib_core\lib\src\models\project_patch.dart:271:///   1. Asserts state ∈ {committed, awaiting_verification}
> packages\lib_core\lib\src\models\project_patch.dart:272:///   2. Asserts paymentMethod ∈ {cash, upi, cod, 
bank_transfer}
  packages\lib_core\lib\src\models\project_patch.dart:273:///   3. Reads totalAmount from server snapshot
  packages\lib_core\lib\src\models\project_patch.dart:274:///   4. Writes state=paid, 
amountReceivedByShop=totalAmount, paidAt=server,
> packages\lib_core\lib\src\models\project_patch.dart:275:///      paymentMethod=arg in one atomic write.
  packages\lib_core\lib\src\models\project_patch.dart:276:///
  packages\lib_core\lib\src\models\project_patch.dart:277:/// Triple Zero invariant becomes non-trivial: the field 
flips from 0 to
  packages\lib_core\lib\src\models\project_patch.dart:278:/// totalAmount only at this moment, and only by an 
authenticated operator.
  packages\lib_core\lib\src\models\project_patch.dart:279:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:281:  const factory ProjectOperatorMarkPaidPatch({
  packages\lib_core\lib\src\models\project_patch.dart:282:    /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
> packages\lib_core\lib\src\models\project_patch.dart:283:    required String paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:284:  }) = _ProjectOperatorMarkPaidPatch;
  packages\lib_core\lib\src\models\project_patch.dart:285:
  packages\lib_core\lib\src\models\project_patch.dart:286:  const ProjectOperatorMarkPaidPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:287:
  packages\lib_core\lib\src\models\project_patch.dart:288:  static const _allowedMethods = {'cash', 'upi', 'cod', 
'bank_transfer'};
  packages\lib_core\lib\src\models\project_patch.dart:289:
> packages\lib_core\lib\src\models\project_patch.dart:290:  bool get hasValidMethod => 
_allowedMethods.contains(paymentMethod);
  packages\lib_core\lib\src\models\project_patch.dart:291:
  packages\lib_core\lib\src\models\project_patch.dart:292:  /// The repo supplies `totalAmount` from the server 
snapshot — never the
  packages\lib_core\lib\src\models\project_patch.dart:293:  /// client. Mirrors the commit patch's 
totalAmount-from-snapshot pattern.
  packages\lib_core\lib\src\models\project_patch.dart:294:  Map<String, Object?> toFirestoreMap({
  packages\lib_core\lib\src\models\project_patch.dart:298:      'state': 'paid',
  packages\lib_core\lib\src\models\project_patch.dart:299:      'amountReceivedByShop': totalAmount,
> packages\lib_core\lib\src\models\project_patch.dart:300:      'paymentMethod': paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:301:    };
  packages\lib_core\lib\src\models\project_patch.dart:302:  }
  packages\lib_core\lib\src\models\project_patch.dart:303:}
  packages\lib_core\lib\src\models\project_patch.dart:304:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:802:  String? get customerVpa => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:803:  String? get decisionCircleId => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:804:  String? get paymentMethod => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:805:  String? get udhaarLedgerId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:806:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:807:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:808:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:832:      String? customerVpa,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:833:      String? decisionCircleId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:834:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:835:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:836:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:837:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:838:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:865:    Object? customerVpa = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:866:    Object? decisionCircleId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:867:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:868:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:869:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:870:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:871:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:918:          : decisionCircleId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:919:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:920:      paymentMethod: freezed == paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:921:          ? _value.paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:922:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:923:              as String?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:924:      udhaarLedgerId: freezed == udhaarLedgerId
  packages\lib_core\lib\src\models\project_patch.freezed.dart:925:          ? _value.udhaarLedgerId
  packages\lib_core\lib\src\models\project_patch.freezed.dart:926:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:955:      String? customerVpa,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:956:      String? decisionCircleId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:957:      String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:958:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:959:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:960:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:961:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:985:    Object? customerVpa = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:986:    Object? decisionCircleId = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:987:    Object? paymentMethod = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:988:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:989:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:990:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:991:    return _then(_$ProjectOperatorPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1038:          : decisionCircleId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1039:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1040:      paymentMethod: freezed == paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1041:          ? _value.paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1042:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1043:              as String?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1044:      udhaarLedgerId: freezed == udhaarLedgerId
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1045:          ? _value.udhaarLedgerId
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1046:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1070:      this.customerVpa,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1071:      this.decisionCircleId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1072:      this.paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1073:      this.udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1074:      this.unreadCountForShopkeeper})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1075:      : _lineItems = lineItems,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1076:        super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1112:  final String? decisionCircleId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1113:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1114:  final String? paymentMethod;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1115:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1116:  final String? udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1117:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1118:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1120:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1121:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1122:    return 'ProjectOperatorPatch(state: $state, 
totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: 
$committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: 
$customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, 
paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1123:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1124:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1125:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1126:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1150:            (identical(other.decisionCircleId, 
decisionCircleId) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1151:                other.decisionCircleId == 
decisionCircleId) &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1152:            (identical(other.paymentMethod, 
paymentMethod) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1153:                other.paymentMethod == 
paymentMethod) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1154:            (identical(other.udhaarLedgerId, 
udhaarLedgerId) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1155:                other.udhaarLedgerId == 
udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1156:            (identical(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1157:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1174:      customerVpa,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1175:      decisionCircleId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1176:      paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1177:      udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1178:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1179:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1180:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1203:      final String? customerVpa,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1204:      final String? decisionCircleId,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1205:      final String? paymentMethod,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1206:      final String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1207:      final int? unreadCountForShopkeeper}) = 
_$ProjectOperatorPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1208:  const _ProjectOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1209:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1236:  String? get decisionCircleId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1237:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1238:  String? get paymentMethod;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1239:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1240:  String? get udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1241:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1242:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1253:mixin _$ProjectOperatorMarkPaidPatch {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1254:  /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1255:  String get paymentMethod => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1256:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1257:  /// Create a copy of ProjectOperatorMarkPaidPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1258:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1259:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1270:          ProjectOperatorMarkPaidPatch>;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1271:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1272:  $Res call({String paymentMethod});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1273:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1274:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1275:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1276:class 
_$ProjectOperatorMarkPaidPatchCopyWithImpl<$Res,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1289:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1290:  $Res call({
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1291:    Object? paymentMethod = null,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1292:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1293:    return _then(_value.copyWith(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1294:      paymentMethod: null == paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1295:          ? _value.paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1296:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1297:              as String,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1298:    ) as $Val);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1299:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1300:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1309:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1310:  @useResult
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1311:  $Res call({String paymentMethod});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1312:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1313:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1314:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1315:class 
__$$ProjectOperatorMarkPaidPatchImplCopyWithImpl<$Res>
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1327:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1328:  $Res call({
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1329:    Object? paymentMethod = null,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1330:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1331:    return _then(_$ProjectOperatorMarkPaidPatchImpl(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1332:      paymentMethod: null == paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1333:          ? _value.paymentMethod
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1334:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1335:              as String,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1336:    ));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1337:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1338:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1341:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1342:class _$ProjectOperatorMarkPaidPatchImpl extends 
_ProjectOperatorMarkPaidPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1343:  const 
_$ProjectOperatorMarkPaidPatchImpl({required this.paymentMethod})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1344:      : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1345:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1346:  /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1347:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1348:  final String paymentMethod;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1349:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1350:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1351:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1352:    return 
'ProjectOperatorMarkPaidPatch(paymentMethod: $paymentMethod)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1353:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1354:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1355:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1356:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1358:        (other.runtimeType == runtimeType &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1359:            other is 
_$ProjectOperatorMarkPaidPatchImpl &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1360:            (identical(other.paymentMethod, 
paymentMethod) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1361:                other.paymentMethod == 
paymentMethod));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1362:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1363:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1364:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1365:  int get hashCode => Object.hash(runtimeType, 
paymentMethod);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1366:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1367:  /// Create a copy of ProjectOperatorMarkPaidPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1368:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1369:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1379:    extends ProjectOperatorMarkPaidPatch {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1380:  const factory _ProjectOperatorMarkPaidPatch(
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1381:          {required final String paymentMethod}) =
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1382:      _$ProjectOperatorMarkPaidPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1383:  const _ProjectOperatorMarkPaidPatch._() : 
super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1384:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1385:  /// One of: `cash`, `upi`, `cod`, `bank_transfer`.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1386:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1387:  String get paymentMethod;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1388:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1389:  /// Create a copy of ProjectOperatorMarkPaidPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1390:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1391:  @override
  packages\lib_core\lib\src\repositories\project_repo.dart:152:        patch.paidAt != null ||
  packages\lib_core\lib\src\repositories\project_repo.dart:153:        patch.closedAt != null ||
> packages\lib_core\lib\src\repositories\project_repo.dart:154:        patch.paymentMethod != null) {
  packages\lib_core\lib\src\repositories\project_repo.dart:155:      throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:156:        'use-typed-method',
  packages\lib_core\lib\src\repositories\project_repo.dart:157:        'settlement fields (amountReceivedByShop, 
paidAt, closedAt, '
> packages\lib_core\lib\src\repositories\project_repo.dart:158:            'paymentMethod) require 
applyOperatorMarkPaidPatch / '
  packages\lib_core\lib\src\repositories\project_repo.dart:159:            'applyOperatorClosePatch',
  packages\lib_core\lib\src\repositories\project_repo.dart:160:      );
  packages\lib_core\lib\src\repositories\project_repo.dart:161:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:162:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:190:  /// repo path that can move a project to `paid`. 
Atomically writes
  packages\lib_core\lib\src\repositories\project_repo.dart:191:  /// state=paid, amountReceivedByShop=totalAmount, 
paidAt=server,
> packages\lib_core\lib\src\repositories\project_repo.dart:192:  /// paymentMethod=arg.
  packages\lib_core\lib\src\repositories\project_repo.dart:193:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:194:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:195:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:196:  ///   - 'invalid-state-transition': source state ≠ 
committed/awaiting_verification
  packages\lib_core\lib\src\repositories\project_repo.dart:204:      throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:205:        'invalid-payment-method',
> packages\lib_core\lib\src\repositories\project_repo.dart:206:        'paymentMethod=${patch.paymentMethod} is not in 
'
  packages\lib_core\lib\src\repositories\project_repo.dart:207:            '{cash, upi, cod, bank_transfer}',
  packages\lib_core\lib\src\repositories\project_repo.dart:208:      );
  packages\lib_core\lib\src\repositories\project_repo.dart:209:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:210:    final ref = _projectsCollection().doc(projectId);
  packages\lib_core\lib\src\repositories\project_repo.dart:240:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:241:    _log.info('operator mark-paid: projectId=$projectId 
'
> packages\lib_core\lib\src\repositories\project_repo.dart:242:        'method=${patch.paymentMethod}');
  packages\lib_core\lib\src\repositories\project_repo.dart:243:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:244:
  packages\lib_core\lib\src\repositories\project_repo.dart:245:  /// Operator's typed close patch. Phase 3 
(2026-04-30): re-asserts the
  packages\lib_core\lib\src\repositories\project_repo.dart:246:  /// Triple Zero invariant transactionally before 
writing closedAt. Replaces
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:39:  // ---- Uncomment 
to verify the test works:
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:40:  //
> packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:41:  // final 
illegalMarkPaid = ProjectOperatorMarkPaidPatch(paymentMethod: 'cash');
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:42:  // const 
illegalClose = ProjectOperatorClosePatch();
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:43:  //
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:44:  // ---- End 
uncomment block.
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_mark_paid_patch.dart:45:  //
  packages\lib_core\test\invoice\invoice_template_test.dart:41:  Project _minimalProject({
  packages\lib_core\test\invoice\invoice_template_test.dart:42:    ProjectState state = ProjectState.closed,
> packages\lib_core\test\invoice\invoice_template_test.dart:43:    String? paymentMethod,
  packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:45:  }) {
  packages\lib_core\test\invoice\invoice_template_test.dart:46:    return Project(
  packages\lib_core\test\invoice\invoice_template_test.dart:47:      projectId: 'ULID01ABCDEFGH',
  packages\lib_core\test\invoice\invoice_template_test.dart:68:        ),
  packages\lib_core\test\invoice\invoice_template_test.dart:69:      ],
> packages\lib_core\test\invoice\invoice_template_test.dart:70:      paymentMethod: paymentMethod ?? 'upi',
  packages\lib_core\test\invoice\invoice_template_test.dart:71:      committedAt: DateTime(2026, 4, 11),
  packages\lib_core\test\invoice\invoice_template_test.dart:72:      createdAt: DateTime(2026, 4, 10),
  packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:74:    );
  packages\lib_core\test\invoice\invoice_template_test.dart:77:  InvoicePayload _payload({
  packages\lib_core\test\invoice\invoice_template_test.dart:78:    ProjectState state = ProjectState.closed,
> packages\lib_core\test\invoice\invoice_template_test.dart:79:    String? paymentMethod,
  packages\lib_core\test\invoice\invoice_template_test.dart:80:    int? udhaarBalance,
  packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:82:  }) {
  packages\lib_core\test\invoice\invoice_template_test.dart:83:    return InvoicePayload(
  packages\lib_core\test\invoice\invoice_template_test.dart:84:      project: _minimalProject(
  packages\lib_core\test\invoice\invoice_template_test.dart:85:        state: state,
> packages\lib_core\test\invoice\invoice_template_test.dart:86:        paymentMethod: paymentMethod,
  packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:88:      ),
  packages\lib_core\test\invoice\invoice_template_test.dart:89:      shopTokens: 
ShopThemeTokens.sunilTradingCompanyDefault(),
  packages\lib_core\test\invoice\invoice_template_test.dart:90:      customerDisplayName: 'सुनीता जी',
  packages\lib_core\test\invoice\invoice_template_test.dart:116:      final bytes = await template.generate(
  packages\lib_core\test\invoice\invoice_template_test.dart:117:        _payload(
> packages\lib_core\test\invoice\invoice_template_test.dart:118:          paymentMethod: 'udhaar',
  packages\lib_core\test\invoice\invoice_template_test.dart:119:          udhaarBalance: 13000,
  packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
  packages\lib_core\test\invoice\invoice_template_test.dart:121:        ),
  packages\lib_core\test\invoice\invoice_template_test.dart:122:      );
  packages\lib_core\test\invoice\invoice_template_test.dart:127:    test('generates PDF for COD payment method', () 
async {
  packages\lib_core\test\invoice\invoice_template_test.dart:128:      final bytes = await template.generate(
> packages\lib_core\test\invoice\invoice_template_test.dart:129:        _payload(paymentMethod: 'cod'),
  packages\lib_core\test\invoice\invoice_template_test.dart:130:      );
  packages\lib_core\test\invoice\invoice_template_test.dart:131:      expect(bytes, isA<Uint8List>());
  packages\lib_core\test\invoice\invoice_template_test.dart:132:      expect(bytes.length, greaterThan(100));
  packages\lib_core\test\invoice\invoice_template_test.dart:133:    });
  packages\lib_core\test\invoice\invoice_template_test.dart:135:    test('generates PDF for bank transfer', () async {
  packages\lib_core\test\invoice\invoice_template_test.dart:136:      final bytes = await template.generate(
> packages\lib_core\test\invoice\invoice_template_test.dart:137:        _payload(paymentMethod: 'bank_transfer'),
  packages\lib_core\test\invoice\invoice_template_test.dart:138:      );
  packages\lib_core\test\invoice\invoice_template_test.dart:139:      expect(bytes, isA<Uint8List>());
  packages\lib_core\test\invoice\invoice_template_test.dart:140:      expect(bytes.length, greaterThan(100));
  packages\lib_core\test\invoice\invoice_template_test.dart:141:    });
  packages\lib_core\test\locale\strings_test.dart:228:    'udhaarRecordPaymentButton': s.udhaarRecordPaymentButton,
  packages\lib_core\test\locale\strings_test.dart:229:    'udhaarAmountPaidLabel': s.udhaarAmountPaidLabel,
> packages\lib_core\test\locale\strings_test.dart:230:    'udhaarPaymentMethodLabel': s.udhaarPaymentMethodLabel,
  packages\lib_core\test\locale\strings_test.dart:231:    'udhaarPaymentRecordedSuccess': 
s.udhaarPaymentRecordedSuccess,
  packages\lib_core\test\locale\strings_test.dart:232:    'udhaarLedgerClosed': s.udhaarLedgerClosed,
  packages\lib_core\test\locale\strings_test.dart:233:    'udhaarOverpaymentError': s.udhaarOverpaymentError,
  packages\lib_core\test\locale\strings_test.dart:234:  };
  packages\lib_core\test\repositories\project_repo_test.dart:274:      final snap = await 
projectsCol.doc(projectId).get();
  packages\lib_core\test\repositories\project_repo_test.dart:275:      expect(snap.data()!['state'], 
'awaiting_verification');
> packages\lib_core\test\repositories\project_repo_test.dart:276:      expect(snap.data()!['paymentMethod'], 'upi');
  packages\lib_core\test\repositories\project_repo_test.dart:277:      expect(snap.data()!['customerVpa'], 
'sunita@okicici');
  packages\lib_core\test\repositories\project_repo_test.dart:278:      // Critically, the customer cannot self-write 
amountReceivedByShop; it
  packages\lib_core\test\repositories\project_repo_test.dart:279:      // stays at the committed-time value (0).
  packages\lib_core\test\repositories\project_repo_test.dart:280:      expect((snap.data()!['amountReceivedByShop'] as 
num?)?.toInt() ?? 0, 0);
  packages\lib_core\test\repositories\project_repo_test.dart:347:    }
  packages\lib_core\test\repositories\project_repo_test.dart:348:
> packages\lib_core\test\repositories\project_repo_test.dart:349:    test('COD selection sets paymentMethod and does 
not advance state',
  packages\lib_core\test\repositories\project_repo_test.dart:350:        () async {
  packages\lib_core\test\repositories\project_repo_test.dart:351:      final projectId = await seedCommittedProject();
  packages\lib_core\test\repositories\project_repo_test.dart:352:
  packages\lib_core\test\repositories\project_repo_test.dart:353:      await repo.applyCustomerCodPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:362:      // the patch may surface as null on read (real 
Firestore preserves
  packages\lib_core\test\repositories\project_repo_test.dart:363:      // them). The contract we verify here is the 
patch's own write effect:
> packages\lib_core\test\repositories\project_repo_test.dart:364:      // paymentMethod is 'cod', and the patch did 
NOT advance state to
  packages\lib_core\test\repositories\project_repo_test.dart:365:      // anything past committed.
> packages\lib_core\test\repositories\project_repo_test.dart:366:      expect(snap.data()!['paymentMethod'], 'cod');
  packages\lib_core\test\repositories\project_repo_test.dart:367:      final stateAfter = snap.data()!['state'];
  packages\lib_core\test\repositories\project_repo_test.dart:368:      expect(
  packages\lib_core\test\repositories\project_repo_test.dart:369:        stateAfter == null || stateAfter == 
'committed',
  packages\lib_core\test\repositories\project_repo_test.dart:370:        isTrue,
  packages\lib_core\test\repositories\project_repo_test.dart:428:    }
  packages\lib_core\test\repositories\project_repo_test.dart:429:
> packages\lib_core\test\repositories\project_repo_test.dart:430:    test('committed → paid sets state, paidAt, 
amountReceivedByShop, paymentMethod',
  packages\lib_core\test\repositories\project_repo_test.dart:431:        () async {
  packages\lib_core\test\repositories\project_repo_test.dart:432:      final projectId = await seedProject(state: 
'committed');
  packages\lib_core\test\repositories\project_repo_test.dart:433:
  packages\lib_core\test\repositories\project_repo_test.dart:434:      await repo.applyOperatorMarkPaidPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:435:        projectId,
> packages\lib_core\test\repositories\project_repo_test.dart:436:        const 
ProjectOperatorMarkPaidPatch(paymentMethod: 'cod'),
  packages\lib_core\test\repositories\project_repo_test.dart:437:      );
  packages\lib_core\test\repositories\project_repo_test.dart:438:
  packages\lib_core\test\repositories\project_repo_test.dart:439:      final data = (await 
projectsCol.doc(projectId).get()).data()!;
  packages\lib_core\test\repositories\project_repo_test.dart:440:      expect(data['state'], 'paid');
> packages\lib_core\test\repositories\project_repo_test.dart:441:      expect(data['paymentMethod'], 'cod');
  packages\lib_core\test\repositories\project_repo_test.dart:442:      expect(data['amountReceivedByShop'], 18000); // 
== totalAmount
  packages\lib_core\test\repositories\project_repo_test.dart:443:      expect(data['paidAt'], isNotNull);
  packages\lib_core\test\repositories\project_repo_test.dart:444:    });
  packages\lib_core\test\repositories\project_repo_test.dart:445:
  packages\lib_core\test\repositories\project_repo_test.dart:450:      await repo.applyOperatorMarkPaidPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:451:        projectId,
> packages\lib_core\test\repositories\project_repo_test.dart:452:        const 
ProjectOperatorMarkPaidPatch(paymentMethod: 'upi'),
  packages\lib_core\test\repositories\project_repo_test.dart:453:      );
  packages\lib_core\test\repositories\project_repo_test.dart:454:
  packages\lib_core\test\repositories\project_repo_test.dart:455:      final data = (await 
projectsCol.doc(projectId).get()).data()!;
  packages\lib_core\test\repositories\project_repo_test.dart:456:      expect(data['state'], 'paid');
  packages\lib_core\test\repositories\project_repo_test.dart:463:        () => repo.applyOperatorMarkPaidPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:464:          projectId,
> packages\lib_core\test\repositories\project_repo_test.dart:465:          const 
ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
  packages\lib_core\test\repositories\project_repo_test.dart:466:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:467:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:468:          (e) => e.code,
  packages\lib_core\test\repositories\project_repo_test.dart:469:          'code',
  packages\lib_core\test\repositories\project_repo_test.dart:481:        () => repo.applyOperatorMarkPaidPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:482:          projectId,
> packages\lib_core\test\repositories\project_repo_test.dart:483:          const 
ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
  packages\lib_core\test\repositories\project_repo_test.dart:484:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:485:        throwsA(isA<ProjectRepoException>()),
  packages\lib_core\test\repositories\project_repo_test.dart:486:      );
  packages\lib_core\test\repositories\project_repo_test.dart:487:    });
  packages\lib_core\test\repositories\project_repo_test.dart:492:        () => repo.applyOperatorMarkPaidPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:493:          projectId,
> packages\lib_core\test\repositories\project_repo_test.dart:494:          const 
ProjectOperatorMarkPaidPatch(paymentMethod: 'crypto'),
  packages\lib_core\test\repositories\project_repo_test.dart:495:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:496:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:497:          (e) => e.code,
  packages\lib_core\test\repositories\project_repo_test.dart:498:          'code',
  packages\lib_core\test\repositories\project_repo_test.dart:506:        () => repo.applyOperatorMarkPaidPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:507:          'does-not-exist',
> packages\lib_core\test\repositories\project_repo_test.dart:508:          const 
ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
  packages\lib_core\test\repositories\project_repo_test.dart:509:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:510:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:511:          (e) => e.code,
  packages\lib_core\test\repositories\project_repo_test.dart:512:          'code',
  packages\lib_core\test\repositories\project_repo_test.dart:709:    });
  packages\lib_core\test\repositories\project_repo_test.dart:710:
> packages\lib_core\test\repositories\project_repo_test.dart:711:    test('rejects paymentMethod write via generic 
operator patch', () async {
  packages\lib_core\test\repositories\project_repo_test.dart:712:      final id = await seedAt('committed');
  packages\lib_core\test\repositories\project_repo_test.dart:713:      expect(
  packages\lib_core\test\repositories\project_repo_test.dart:714:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:715:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:716:          const ProjectOperatorPatch(paymentMethod: 
'cash'),
  packages\lib_core\test\repositories\project_repo_test.dart:717:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:718:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:719:          (e) => e.code, 'code', 'use-typed-method',
  packages\lib_core\test\repositories\project_repo_test.dart:720:        )),
  packages\lib_core\test\repositories\project_repo_test.dart:983:        'amountReceivedByShop': 1000,
  packages\lib_core\test\repositories\project_repo_test.dart:984:        'paidAt': Timestamp.now(),
> packages\lib_core\test\repositories\project_repo_test.dart:985:        'paymentMethod': 'upi',
  packages\lib_core\test\repositories\project_repo_test.dart:986:        'committedAt': Timestamp.now(),
  packages\lib_core\test\repositories\project_repo_test.dart:987:      });
  packages\lib_core\test\repositories\project_repo_test.dart:988:
  packages\lib_core\test\repositories\project_repo_test.dart:989:      await repo.applyOperatorRevertPatch(



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart; for($i=540;$i -le 580;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 398ms:
 540:           height: YugmaSpacing.s12,
 541:           child: ElevatedButton.icon(
 542:             onPressed: () => context.push('/orders/$projectId/chat'),
 543:             icon: const Icon(Icons.chat_bubble_outline, size: 20),
 544:             label: Text(strings.sendMessageButton),
 545:             style: ElevatedButton.styleFrom(
 546:               backgroundColor: YugmaColors.primary,
 547:               foregroundColor: YugmaColors.textOnPrimary,
 548:               textStyle: TextStyle(
 549:                 fontFamily: YugmaFonts.devaBody,
 550:                 fontSize: YugmaTypeScale.body,
 551:                 fontWeight: FontWeight.w600,
 552:               ),
 553:               shape: RoundedRectangleBorder(
 554:                 borderRadius: BorderRadius.circular(YugmaRadius.md),
 555:               ),
 556:             ),
 557:           ),
 558:         ),
 559:         const SizedBox(height: YugmaSpacing.s2),
 560:         // Phase 3: Mark Paid is the operator's only path to ProjectState.paid.
 561:         // The predicate is extracted as `isMarkPaidVisibleFor` for direct
 562:         // unit testing. The mark-paid call forwards project.paymentMethod
 563:         // (set to 'upi' or 'bank_transfer' by the customer's claim, 'cod' by
 564:         // the customer's COD self-tag, or null/cash for in-person commits)
 565:         // so the audit trail records the actual method.
 566:         if (isMarkPaidVisibleFor(project.state)) ...[
 567:           SizedBox(
 568:             height: YugmaSpacing.s12,
 569:             child: OutlinedButton.icon(
 570:               onPressed: () => _confirmMarkPaid(context, ref, project, strings),
 571:               icon: const Icon(Icons.payments_outlined, size: 20),
 572:               label: const Text('à¤­à¥à¤—à¤¤à¤¾à¤¨ à¤®à¤¿à¤²à¤¾'),
 573:               style: OutlinedButton.styleFrom(
 574:                 foregroundColor: YugmaColors.primary,
 575:                 side: BorderSide(color: YugmaColors.primary),
 576:                 textStyle: TextStyle(
 577:                   fontFamily: YugmaFonts.devaBody,
 578:                   fontSize: YugmaTypeScale.body,
 579:                   fontWeight: FontWeight.w600,
 580:                 ),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart -Pattern "bool isMarkPaidVisibleFor|isMarkPaidVisibleFor" -Context 0,20' in C:\Alok\Business Projects\Almira-Project
 succeeded in 445ms:

> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:141:bool isMarkPaidVisibleFor(ProjectState state) 
=>
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:142:    state == ProjectState.committed ||
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:143:    state == 
ProjectState.awaitingVerification;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:144:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:145:/// Mark Delivered (close) is only available 
after Mark Paid has run, i.e.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:146:/// once the project is in `paid` or 
`delivering`. Phase 3 F8 fix:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:147:/// `committed` and `awaitingVerification` 
MUST be excluded — the operator
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:148:/// must pay first so amountReceivedByShop is 
set, otherwise the typed close
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:149:/// patch's Triple Zero re-check would reject.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:150:bool isMarkDeliveredVisibleFor(ProjectState 
state) =>
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:151:    state == ProjectState.paid || state == 
ProjectState.delivering;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:152:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:153:/// S4.7 — Project detail screen.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:154:class ProjectDetailScreen extends 
ConsumerWidget {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:155:  const ProjectDetailScreen({
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:156:    super.key,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:157:    required this.projectId,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:158:  });
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:159:
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:160:  final String projectId;
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:161:
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:561:        // The predicate is extracted as 
`isMarkPaidVisibleFor` for direct
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:562:        // unit testing. The mark-paid call 
forwards project.paymentMethod
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:563:        // (set to 'upi' or 'bank_transfer' 
by the customer's claim, 'cod' by
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:564:        // the customer's COD self-tag, or 
null/cash for in-person commits)
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:565:        // so the audit trail records the 
actual method.
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:566:        if 
(isMarkPaidVisibleFor(project.state)) ...[
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:567:          SizedBox(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:568:            height: YugmaSpacing.s12,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:569:            child: OutlinedButton.icon(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:570:              onPressed: () => 
_confirmMarkPaid(context, ref, project, strings),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:571:              icon: const 
Icon(Icons.payments_outlined, size: 20),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:572:              label: const Text('भुगतान 
मिला'),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:573:              style: OutlinedButton.styleFrom(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:574:                foregroundColor: 
YugmaColors.primary,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:575:                side: BorderSide(color: 
YugmaColors.primary),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:576:                textStyle: TextStyle(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:577:                  fontFamily: 
YugmaFonts.devaBody,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:578:                  fontSize: 
YugmaTypeScale.body,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:579:                  fontWeight: FontWeight.w600,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:580:                ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:581:                shape: RoundedRectangleBorder(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:582:                  borderRadius: 
BorderRadius.circular(YugmaRadius.md),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:583:                ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:584:              ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:585:            ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:586:          ),



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content packages/lib_core/lib/src/models/project.dart -TotalCount 220' in C:\Alok\Business Projects\Almira-Project
 succeeded in 384ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -Include *.dart -Path apps,packages | Select-String -Pattern "udhaarLedgerId" -Context 2,4' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2726ms:

  apps\customer_app\lib\features\orders\order_detail_screen.dart:274:    // Paid or Udhaar started
  apps\customer_app\lib\features\orders\order_detail_screen.dart:275:    if (project.paidAt != null) {
> apps\customer_app\lib\features\orders\order_detail_screen.dart:276:      final label = project.udhaarLedgerId != null
  apps\customer_app\lib\features\orders\order_detail_screen.dart:277:          ? strings.timelineUdhaarStarted
  apps\customer_app\lib\features\orders\order_detail_screen.dart:278:          : strings.timelinePaid;
  apps\customer_app\lib\features\orders\order_detail_screen.dart:279:      entries.add(_TimelineEntry(
  apps\customer_app\lib\features\orders\order_detail_screen.dart:280:        label: label,
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:240:    final openUdhaarTotal = projects
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:241:        .where(
> apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:242:            (p) => p.udhaarLedgerId 
!= null && p.state != ProjectState.closed)
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:243:        .fold<int>(
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:244:            0, (sum, p) => sum + 
(p.totalAmount - p.amountReceivedByShop));
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:245:
  apps\shopkeeper_app\lib\features\dashboard\analytics_dashboard_screen.dart:246:    // New customers — those whose 
first-ever order falls within this month.
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:638:          ),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:639:        // C3.9: Record payment — visible 
when udhaar ledger exists.
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:640:        if (project.udhaarLedgerId != null) 
...[
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:641:          const SizedBox(height: 
YugmaSpacing.s2),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:642:          SizedBox(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:643:            height: YugmaSpacing.s12,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:644:            child: OutlinedButton.icon(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:666:        if ((project.state == 
ProjectState.committed ||
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:667:                project.state == 
ProjectState.paid) &&
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:668:            project.udhaarLedgerId == null) 
...[
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:669:          const SizedBox(height: 
YugmaSpacing.s2),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:670:          SizedBox(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:671:            height: YugmaSpacing.s12,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:672:            child: OutlinedButton.icon(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1070:                try {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1071:                  await repo.recordPayment(
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1072:                    ledgerId: 
project.udhaarLedgerId!,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1073:                    amount: amount,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1074:                    method: selectedMethod,
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1075:                  );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:1076:                  if (context.mounted) {
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:31:      .doc(shopId)
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:32:      .collection('projects')
> apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:33:      .where('udhaarLedgerId', isEqualTo: 
ledger.ledgerId)
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:34:      .limit(1)
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:35:      .get();
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:36:
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:37:  if (snap.docs.isNotEmpty) {
  packages\lib_core\lib\src\models\project.dart:50:///                   `lineItems`, `committedAt`, `paidAt`, 
`deliveredAt`,
  packages\lib_core\lib\src\models\project.dart:51:///                   `closedAt`, `customerDisplayName`, 
`customerPhone`,
> packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
  packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
  packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  packages\lib_core\lib\src\models\project.dart:55:///                   (Cloud Function writes only)
  packages\lib_core\lib\src\models\project.dart:56:///
  packages\lib_core\lib\src\models\project.dart:114:
  packages\lib_core\lib\src\models\project.dart:115:    /// Operator-owned. Links to the ADR-010 accounting mirror.
> packages\lib_core\lib\src\models\project.dart:116:    String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.dart:117:
  packages\lib_core\lib\src\models\project.dart:118:    /// Operator-owned. Reset to 0 on open by any operator.
  packages\lib_core\lib\src\models\project.dart:119:    @Default(0) int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.dart:120:
  packages\lib_core\lib\src\models\project.freezed.dart:70:
  packages\lib_core\lib\src\models\project.freezed.dart:71:  /// Operator-owned. Links to the ADR-010 accounting 
mirror.
> packages\lib_core\lib\src\models\project.freezed.dart:72:  String? get udhaarLedgerId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project.freezed.dart:73:
  packages\lib_core\lib\src\models\project.freezed.dart:74:  /// Operator-owned. Reset to 0 on open by any operator.
  packages\lib_core\lib\src\models\project.freezed.dart:75:  int get unreadCountForShopkeeper =>
  packages\lib_core\lib\src\models\project.freezed.dart:76:      throw _privateConstructorUsedError; // ---- 
System-owned fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.freezed.dart:122:      String? decisionCircleId,
  packages\lib_core\lib\src\models\project.freezed.dart:123:      String? paymentMethod,
> packages\lib_core\lib\src\models\project.freezed.dart:124:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:125:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:126:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:127:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:128:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:164:    Object? decisionCircleId = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:165:    Object? paymentMethod = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:166:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:167:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:168:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:169:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:170:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:248:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:249:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:250:      udhaarLedgerId: freezed == udhaarLedgerId
> packages\lib_core\lib\src\models\project.freezed.dart:251:          ? _value.udhaarLedgerId
> packages\lib_core\lib\src\models\project.freezed.dart:252:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:253:              as String?,
  packages\lib_core\lib\src\models\project.freezed.dart:254:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project.freezed.dart:255:          ? _value.unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project.freezed.dart:256:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:303:      String? decisionCircleId,
  packages\lib_core\lib\src\models\project.freezed.dart:304:      String? paymentMethod,
> packages\lib_core\lib\src\models\project.freezed.dart:305:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:306:      int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:307:      String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:308:      DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:309:      DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:343:    Object? decisionCircleId = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:344:    Object? paymentMethod = freezed,
> packages\lib_core\lib\src\models\project.freezed.dart:345:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:346:    Object? unreadCountForShopkeeper = null,
  packages\lib_core\lib\src\models\project.freezed.dart:347:    Object? lastMessagePreview = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:348:    Object? lastMessageAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:349:    Object? updatedAt = freezed,
  packages\lib_core\lib\src\models\project.freezed.dart:427:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:428:              as String?,
> packages\lib_core\lib\src\models\project.freezed.dart:429:      udhaarLedgerId: freezed == udhaarLedgerId
> packages\lib_core\lib\src\models\project.freezed.dart:430:          ? _value.udhaarLedgerId
> packages\lib_core\lib\src\models\project.freezed.dart:431:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:432:              as String?,
  packages\lib_core\lib\src\models\project.freezed.dart:433:      unreadCountForShopkeeper: null == 
unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project.freezed.dart:434:          ? _value.unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project.freezed.dart:435:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project.freezed.dart:478:      this.decisionCircleId,
  packages\lib_core\lib\src\models\project.freezed.dart:479:      this.paymentMethod,
> packages\lib_core\lib\src\models\project.freezed.dart:480:      this.udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:481:      this.unreadCountForShopkeeper = 0,
  packages\lib_core\lib\src\models\project.freezed.dart:482:      this.lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:483:      this.lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:484:      this.updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:571:  /// Operator-owned. Links to the ADR-010 accounting 
mirror.
  packages\lib_core\lib\src\models\project.freezed.dart:572:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:573:  final String? udhaarLedgerId;
  packages\lib_core\lib\src\models\project.freezed.dart:574:
  packages\lib_core\lib\src\models\project.freezed.dart:575:  /// Operator-owned. Reset to 0 on open by any operator.
  packages\lib_core\lib\src\models\project.freezed.dart:576:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:577:  @JsonKey()
  packages\lib_core\lib\src\models\project.freezed.dart:597:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:598:  String toString() {
> packages\lib_core\lib\src\models\project.freezed.dart:599:    return 'Project(projectId: $projectId, shopId: 
$shopId, customerId: $customerId, customerUid: $customerUid, occasion: $occasion, unreadCountForCustomer: 
$unreadCountForCustomer, state: $state, totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, 
lineItems: $lineItems, committedAt: $committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, 
customerDisplayName: $customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: 
$decisionCircleId, paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
$unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: $lastMessageAt, updatedAt: 
$updatedAt, createdAt: $createdAt)';
  packages\lib_core\lib\src\models\project.freezed.dart:600:  }
  packages\lib_core\lib\src\models\project.freezed.dart:601:
  packages\lib_core\lib\src\models\project.freezed.dart:602:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:603:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project.freezed.dart:640:            (identical(other.paymentMethod, paymentMethod) 
||
  packages\lib_core\lib\src\models\project.freezed.dart:641:                other.paymentMethod == paymentMethod) &&
> packages\lib_core\lib\src\models\project.freezed.dart:642:            (identical(other.udhaarLedgerId, 
udhaarLedgerId) ||
> packages\lib_core\lib\src\models\project.freezed.dart:643:                other.udhaarLedgerId == udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project.freezed.dart:644:            (identical(
  packages\lib_core\lib\src\models\project.freezed.dart:645:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
  packages\lib_core\lib\src\models\project.freezed.dart:646:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper) &&
  packages\lib_core\lib\src\models\project.freezed.dart:647:            (identical(other.lastMessagePreview, 
lastMessagePreview) ||
  packages\lib_core\lib\src\models\project.freezed.dart:678:        decisionCircleId,
  packages\lib_core\lib\src\models\project.freezed.dart:679:        paymentMethod,
> packages\lib_core\lib\src\models\project.freezed.dart:680:        udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:681:        unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:682:        lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:683:        lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:684:        updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:723:      final String? decisionCircleId,
  packages\lib_core\lib\src\models\project.freezed.dart:724:      final String? paymentMethod,
> packages\lib_core\lib\src\models\project.freezed.dart:725:      final String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project.freezed.dart:726:      final int unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.freezed.dart:727:      final String? lastMessagePreview,
  packages\lib_core\lib\src\models\project.freezed.dart:728:      final DateTime? lastMessageAt,
  packages\lib_core\lib\src\models\project.freezed.dart:729:      final DateTime? updatedAt,
  packages\lib_core\lib\src\models\project.freezed.dart:800:  /// Operator-owned. Links to the ADR-010 accounting 
mirror.
  packages\lib_core\lib\src\models\project.freezed.dart:801:  @override
> packages\lib_core\lib\src\models\project.freezed.dart:802:  String? get udhaarLedgerId;
  packages\lib_core\lib\src\models\project.freezed.dart:803:
  packages\lib_core\lib\src\models\project.freezed.dart:804:  /// Operator-owned. Reset to 0 on open by any operator.
  packages\lib_core\lib\src\models\project.freezed.dart:805:  @override
  packages\lib_core\lib\src\models\project.freezed.dart:806:  int get unreadCountForShopkeeper; // ---- System-owned 
fields (Cloud Function writes only) ----
  packages\lib_core\lib\src\models\project.g.dart:42:      decisionCircleId: json['decisionCircleId'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:43:      paymentMethod: json['paymentMethod'] as String?,
> packages\lib_core\lib\src\models\project.g.dart:44:      udhaarLedgerId: json['udhaarLedgerId'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:45:      unreadCountForShopkeeper:
  packages\lib_core\lib\src\models\project.g.dart:46:          (json['unreadCountForShopkeeper'] as num?)?.toInt() ?? 
0,
  packages\lib_core\lib\src\models\project.g.dart:47:      lastMessagePreview: json['lastMessagePreview'] as String?,
  packages\lib_core\lib\src\models\project.g.dart:48:      lastMessageAt: json['lastMessageAt'] == null
  packages\lib_core\lib\src\models\project.g.dart:76:      'decisionCircleId': instance.decisionCircleId,
  packages\lib_core\lib\src\models\project.g.dart:77:      'paymentMethod': instance.paymentMethod,
> packages\lib_core\lib\src\models\project.g.dart:78:      'udhaarLedgerId': instance.udhaarLedgerId,
  packages\lib_core\lib\src\models\project.g.dart:79:      'unreadCountForShopkeeper': 
instance.unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project.g.dart:80:      'lastMessagePreview': instance.lastMessagePreview,
  packages\lib_core\lib\src\models\project.g.dart:81:      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project.g.dart:82:      'updatedAt': instance.updatedAt?.toIso8601String(),
  packages\lib_core\lib\src\models\project_patch.dart:232:    String? decisionCircleId,
  packages\lib_core\lib\src\models\project_patch.dart:233:    String? paymentMethod,
> packages\lib_core\lib\src\models\project_patch.dart:234:    String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.dart:235:    int? unreadCountForShopkeeper,
  packages\lib_core\lib\src\models\project_patch.dart:236:  }) = _ProjectOperatorPatch;
  packages\lib_core\lib\src\models\project_patch.dart:237:
  packages\lib_core\lib\src\models\project_patch.dart:238:  const ProjectOperatorPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:259:    if (decisionCircleId != null) out['decisionCircleId'] = 
decisionCircleId;
  packages\lib_core\lib\src\models\project_patch.dart:260:    if (paymentMethod != null) out['paymentMethod'] = 
paymentMethod;
> packages\lib_core\lib\src\models\project_patch.dart:261:    if (udhaarLedgerId != null) out['udhaarLedgerId'] = 
udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
  packages\lib_core\lib\src\models\project_patch.dart:263:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.dart:264:    }
  packages\lib_core\lib\src\models\project_patch.dart:265:    return out;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:803:  String? get decisionCircleId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:804:  String? get paymentMethod => throw 
_privateConstructorUsedError;
> packages\lib_core\lib\src\models\project_patch.freezed.dart:805:  String? get udhaarLedgerId => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:806:  int? get unreadCountForShopkeeper => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:807:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:808:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:809:  /// with the given fields replaced by the non-null 
parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:833:      String? decisionCircleId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:834:      String? paymentMethod,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:835:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:836:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:837:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:838:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:839:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:866:    Object? decisionCircleId = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:867:    Object? paymentMethod = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:868:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:869:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:870:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:871:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:872:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:922:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:923:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:924:      udhaarLedgerId: freezed == udhaarLedgerId
> packages\lib_core\lib\src\models\project_patch.freezed.dart:925:          ? _value.udhaarLedgerId
> packages\lib_core\lib\src\models\project_patch.freezed.dart:926:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:927:              as String?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:928:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project_patch.freezed.dart:929:          ? _value.unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project_patch.freezed.dart:930:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:956:      String? decisionCircleId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:957:      String? paymentMethod,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:958:      String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:959:      int? unreadCountForShopkeeper});
  packages\lib_core\lib\src\models\project_patch.freezed.dart:960:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:961:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:962:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:986:    Object? decisionCircleId = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:987:    Object? paymentMethod = freezed,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:988:    Object? udhaarLedgerId = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:989:    Object? unreadCountForShopkeeper = freezed,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:990:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:991:    return _then(_$ProjectOperatorPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:992:      state: freezed == state
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1042:          : paymentMethod // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1043:              as String?,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1044:      udhaarLedgerId: freezed == udhaarLedgerId
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1045:          ? _value.udhaarLedgerId
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1046:          : udhaarLedgerId // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1047:              as String?,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1048:      unreadCountForShopkeeper: freezed == 
unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1049:          ? _value.unreadCountForShopkeeper
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1050:          : unreadCountForShopkeeper // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1071:      this.decisionCircleId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1072:      this.paymentMethod,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1073:      this.udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1074:      this.unreadCountForShopkeeper})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1075:      : _lineItems = lineItems,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1076:        super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1077:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1114:  final String? paymentMethod;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1115:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1116:  final String? udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1117:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1118:  final int? unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1119:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1120:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1121:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1122:    return 'ProjectOperatorPatch(state: $state, 
totalAmount: $totalAmount, amountReceivedByShop: $amountReceivedByShop, lineItems: $lineItems, committedAt: 
$committedAt, paidAt: $paidAt, deliveredAt: $deliveredAt, closedAt: $closedAt, customerDisplayName: 
$customerDisplayName, customerPhone: $customerPhone, customerVpa: $customerVpa, decisionCircleId: $decisionCircleId, 
paymentMethod: $paymentMethod, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1123:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1124:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1125:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1126:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1152:            (identical(other.paymentMethod, 
paymentMethod) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1153:                other.paymentMethod == 
paymentMethod) &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1154:            (identical(other.udhaarLedgerId, 
udhaarLedgerId) ||
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1155:                other.udhaarLedgerId == 
udhaarLedgerId) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1156:            (identical(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1157:                    other.unreadCountForShopkeeper, 
unreadCountForShopkeeper) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1158:                other.unreadCountForShopkeeper == 
unreadCountForShopkeeper));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1159:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1175:      decisionCircleId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1176:      paymentMethod,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1177:      udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1178:      unreadCountForShopkeeper);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1179:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1180:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1181:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1204:      final String? decisionCircleId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1205:      final String? paymentMethod,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1206:      final String? udhaarLedgerId,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1207:      final int? unreadCountForShopkeeper}) = 
_$ProjectOperatorPatchImpl;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1208:  const _ProjectOperatorPatch._() : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1209:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1210:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1238:  String? get paymentMethod;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1239:  @override
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1240:  String? get udhaarLedgerId;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1241:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1242:  int? get unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1243:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1244:  /// Create a copy of ProjectOperatorPatch
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:58:
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:59:  /// Create a new udhaar ledger entry. 
Operator-only. Links the ledger
> packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:60:  /// to the project by setting 
`Project.udhaarLedgerId` in the same
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:61:  /// Firestore transaction (C3.8 AC #5 + #6).
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:62:  Future<String> createLedger({
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:63:    required String projectId,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:64:    required String customerId,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:98:      // Link to the project.
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:99:      txn.update(projectRef, {
> packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:100:        'udhaarLedgerId': ledgerRef.id,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:101:        'updatedAt': FieldValue.serverTimestamp(),
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:102:      });
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:103:    });
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:104:
  packages\lib_core\test\invoice\invoice_template_test.dart:42:    ProjectState state = ProjectState.closed,
  packages\lib_core\test\invoice\invoice_template_test.dart:43:    String? paymentMethod,
> packages\lib_core\test\invoice\invoice_template_test.dart:44:    String? udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:45:  }) {
  packages\lib_core\test\invoice\invoice_template_test.dart:46:    return Project(
  packages\lib_core\test\invoice\invoice_template_test.dart:47:      projectId: 'ULID01ABCDEFGH',
  packages\lib_core\test\invoice\invoice_template_test.dart:48:      shopId: 'sunil-trading-company',
  packages\lib_core\test\invoice\invoice_template_test.dart:71:      committedAt: DateTime(2026, 4, 11),
  packages\lib_core\test\invoice\invoice_template_test.dart:72:      createdAt: DateTime(2026, 4, 10),
> packages\lib_core\test\invoice\invoice_template_test.dart:73:      udhaarLedgerId: udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:74:    );
  packages\lib_core\test\invoice\invoice_template_test.dart:75:  }
  packages\lib_core\test\invoice\invoice_template_test.dart:76:
  packages\lib_core\test\invoice\invoice_template_test.dart:77:  InvoicePayload _payload({
  packages\lib_core\test\invoice\invoice_template_test.dart:79:    String? paymentMethod,
  packages\lib_core\test\invoice\invoice_template_test.dart:80:    int? udhaarBalance,
> packages\lib_core\test\invoice\invoice_template_test.dart:81:    String? udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:82:  }) {
  packages\lib_core\test\invoice\invoice_template_test.dart:83:    return InvoicePayload(
  packages\lib_core\test\invoice\invoice_template_test.dart:84:      project: _minimalProject(
  packages\lib_core\test\invoice\invoice_template_test.dart:85:        state: state,
  packages\lib_core\test\invoice\invoice_template_test.dart:86:        paymentMethod: paymentMethod,
> packages\lib_core\test\invoice\invoice_template_test.dart:87:        udhaarLedgerId: udhaarLedgerId,
  packages\lib_core\test\invoice\invoice_template_test.dart:88:      ),
  packages\lib_core\test\invoice\invoice_template_test.dart:89:      shopTokens: 
ShopThemeTokens.sunilTradingCompanyDefault(),
  packages\lib_core\test\invoice\invoice_template_test.dart:90:      customerDisplayName: 'सुनीता जी',
  packages\lib_core\test\invoice\invoice_template_test.dart:91:      udhaarRunningBalance: udhaarBalance,
  packages\lib_core\test\invoice\invoice_template_test.dart:118:          paymentMethod: 'udhaar',
  packages\lib_core\test\invoice\invoice_template_test.dart:119:          udhaarBalance: 13000,
> packages\lib_core\test\invoice\invoice_template_test.dart:120:          udhaarLedgerId: 'ledger-1',
  packages\lib_core\test\invoice\invoice_template_test.dart:121:        ),
  packages\lib_core\test\invoice\invoice_template_test.dart:122:      );
  packages\lib_core\test\invoice\invoice_template_test.dart:123:      expect(bytes, isA<Uint8List>());
  packages\lib_core\test\invoice\invoice_template_test.dart:124:      expect(bytes.length, greaterThan(100));



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$lines = Get-Content packages/lib_core/lib/src/repositories/project_repo.dart; for($i=350;$i -le 370;$i++){ '"'{0,4}: {1}' -f "'$i,$lines[$i-1] }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
 350:       };
 351:       if (!revertableSourceStates.contains(currentState)) {
 352:         throw ProjectRepoException(
 353:           'invalid-state-transition',
 354:           'Cannot revert from $currentState â€” '
 355:               'allowed source states: ${revertableSourceStates.join(", ")}',
 356:         );
 357:       }
 358:       previousState = currentState;
 359: 
 360:       final revertMap = patch.toFirestoreMap();
 361:       revertMap['updatedAt'] = FieldValue.serverTimestamp();
 362:       txn.set(ref, revertMap, SetOptions(merge: true));
 363: 
 364:       txn.set(auditRef, <String, dynamic>{
 365:         'auditId': auditRef.id,
 366:         'projectId': projectId,
 367:         'shopId': _shopIdProvider.shopId,
 368:         'revertedByUid': patch.revertedByUid,
 369:         'reason': patch.reason,
 370:         'previousState': currentState,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem packages/lib_core/lib -Recurse -File | Select-String -Pattern "export.*project_repo|ProjectRepo" -Context 0,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 508ms:

> packages\lib_core\lib\lib_core.dart:82:export 'src/repositories/project_repo.dart';
  packages\lib_core\lib\lib_core.dart:83:export 'src/repositories/chat_thread_repo.dart';
  packages\lib_core\lib\lib_core.dart:84:export 'src/repositories/udhaar_ledger_repo.dart';
> packages\lib_core\lib\src\firestore_provider.dart:2:// firestoreProvider + projectRepoProvider — Phase 4 G3 
dependency-injection.
  packages\lib_core\lib\src\firestore_provider.dart:3://
  packages\lib_core\lib\src\firestore_provider.dart:4:// `firestoreProvider` returns FirebaseFirestore.instance by 
default. Tests
> packages\lib_core\lib\src\firestore_provider.dart:9:// `projectRepoProvider` constructs a ProjectRepo from 
`firestoreProvider`
  packages\lib_core\lib\src\firestore_provider.dart:10:// and `shopIdProviderProvider`. Replaces inline
> packages\lib_core\lib\src\firestore_provider.dart:11:// `ProjectRepo(firestore: FirebaseFirestore.instance, 
shopIdProvider: ...)`
  packages\lib_core\lib\src\firestore_provider.dart:12:// constructions on the screen.
  packages\lib_core\lib\src\firestore_provider.dart:13://
> packages\lib_core\lib\src\firestore_provider.dart:34:/// Riverpod provider for a ProjectRepo wired to the active 
firestore +
  packages\lib_core\lib\src\firestore_provider.dart:35:/// shop-id providers.
  packages\lib_core\lib\src\firestore_provider.dart:36:///
> packages\lib_core\lib\src\firestore_provider.dart:40:final projectRepoProvider = Provider<ProjectRepo>((ref) {
> packages\lib_core\lib\src\firestore_provider.dart:41:  return ProjectRepo(
  packages\lib_core\lib\src\firestore_provider.dart:42:    firestore: ref.watch(firestoreProvider),
  packages\lib_core\lib\src\firestore_provider.dart:43:    shopIdProvider: ref.watch(shopIdProviderProvider),
> packages\lib_core\lib\src\models\project_patch.dart:111:  /// Build the Firestore map. The caller 
(ProjectRepo.applyCustomerCommitPatch)
  packages\lib_core\lib\src\models\project_patch.dart:112:  /// supplies `totalAmount` computed from line items — this 
patch does not
  packages\lib_core\lib\src\models\project_patch.dart:113:  /// carry it because the repo transaction reads the 
authoritative line items
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:2:// ChatThreadRepo — same partition discipline as 
ProjectRepo.
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:3://
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:4:// Per PRD Standing Rule 11: participant (customer) / 
operator / system.
> packages\lib_core\lib\src\repositories\project_repo.dart:2:// ProjectRepo — the ONLY way to write to the 
/shops/{shopId}/projects/* path.
  packages\lib_core\lib\src\repositories\project_repo.dart:3://
  packages\lib_core\lib\src\repositories\project_repo.dart:4:// Per PRD I6.12 AC #2 and Standing Rule 11: this 
repository exposes
> packages\lib_core\lib\src\repositories\project_repo.dart:51:class ProjectRepoException implements Exception {
> packages\lib_core\lib\src\repositories\project_repo.dart:52:  const ProjectRepoException(this.code, this.message);
  packages\lib_core\lib\src\repositories\project_repo.dart:53:  final String code;
  packages\lib_core\lib\src\repositories\project_repo.dart:54:  final String message;
> packages\lib_core\lib\src\repositories\project_repo.dart:56:  String toString() => 'ProjectRepoException($code): 
$message';
  packages\lib_core\lib\src\repositories\project_repo.dart:57:}
  packages\lib_core\lib\src\repositories\project_repo.dart:58:
> packages\lib_core\lib\src\repositories\project_repo.dart:64:class ProjectRepo {
> packages\lib_core\lib\src\repositories\project_repo.dart:65:  ProjectRepo({
  packages\lib_core\lib\src\repositories\project_repo.dart:66:    required FirebaseFirestore firestore,
  packages\lib_core\lib\src\repositories\project_repo.dart:67:    required ShopIdProvider shopIdProvider,
> packages\lib_core\lib\src\repositories\project_repo.dart:76:  static final Logger _log = Logger('ProjectRepo');
  packages\lib_core\lib\src\repositories\project_repo.dart:77:
  packages\lib_core\lib\src\repositories\project_repo.dart:78:  CollectionReference<Map<String, dynamic>> 
_projectsCollection() => _firestore
> packages\lib_core\lib\src\repositories\project_repo.dart:139:      throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:140:        'use-typed-method',
  packages\lib_core\lib\src\repositories\project_repo.dart:141:        'state=${patch.state!.name} requires '
> packages\lib_core\lib\src\repositories\project_repo.dart:155:      throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:156:        'use-typed-method',
  packages\lib_core\lib\src\repositories\project_repo.dart:157:        'settlement fields (amountReceivedByShop, 
paidAt, closedAt, '
> packages\lib_core\lib\src\repositories\project_repo.dart:194:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:195:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:196:  ///   - 'invalid-state-transition': source state ≠ 
committed/awaiting_verification
> packages\lib_core\lib\src\repositories\project_repo.dart:204:      throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:205:        'invalid-payment-method',
  packages\lib_core\lib\src\repositories\project_repo.dart:206:        'paymentMethod=${patch.paymentMethod} is not in 
'
> packages\lib_core\lib\src\repositories\project_repo.dart:214:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:215:          'not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:216:          'Project does not exist',
> packages\lib_core\lib\src\repositories\project_repo.dart:223:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:224:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:225:          'Cannot mark paid in state $currentState — '
> packages\lib_core\lib\src\repositories\project_repo.dart:231:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:232:          'zero-amount',
  packages\lib_core\lib\src\repositories\project_repo.dart:233:          'Cannot mark paid with 
totalAmount=$totalAmount',
> packages\lib_core\lib\src\repositories\project_repo.dart:249:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:250:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:251:  ///   - 'invalid-state-transition': source state ≠ 
paid/delivering
> packages\lib_core\lib\src\repositories\project_repo.dart:261:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:262:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:263:      final data = snap.data()!;
> packages\lib_core\lib\src\repositories\project_repo.dart:266:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:267:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:268:          'Cannot close in state $currentState — '
> packages\lib_core\lib\src\repositories\project_repo.dart:275:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:276:          'triple-zero-violation',
  packages\lib_core\lib\src\repositories\project_repo.dart:277:          'Cannot close: amountReceivedByShop 
($received) '
> packages\lib_core\lib\src\repositories\project_repo.dart:314:  /// Throws [ProjectRepoException] with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:315:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:316:  ///   - 'invalid-state-transition': source state is 
already draft
> packages\lib_core\lib\src\repositories\project_repo.dart:334:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:335:            'not-found', 'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:336:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:352:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:353:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:354:          'Cannot revert from $currentState — '
> packages\lib_core\lib\src\repositories\project_repo.dart:391:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:392:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:393:      final currentState = snap.data()!['state'] as 
String?;
> packages\lib_core\lib\src\repositories\project_repo.dart:395:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:396:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:397:          'Cannot select COD in state $currentState — 
only committed allowed',
> packages\lib_core\lib\src\repositories\project_repo.dart:417:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:418:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:419:      final currentState = snap.data()!['state'] as 
String?;
> packages\lib_core\lib\src\repositories\project_repo.dart:421:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:422:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:423:          'Cannot select bank transfer in state 
$currentState — only committed',
> packages\lib_core\lib\src\repositories\project_repo.dart:449:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:450:          'not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:451:          'Project does not exist',
> packages\lib_core\lib\src\repositories\project_repo.dart:456:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:457:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:458:          'Cannot claim UPI payment in state 
$currentState — '
> packages\lib_core\lib\src\repositories\project_repo.dart:490:  /// Throws [ProjectRepoException] if the precondition 
fails.
  packages\lib_core\lib\src\repositories\project_repo.dart:491:  Future<void> applyCustomerCommitPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:492:    String projectId,
> packages\lib_core\lib\src\repositories\project_repo.dart:499:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:500:          'not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:501:          'Project does not exist',
> packages\lib_core\lib\src\repositories\project_repo.dart:507:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:508:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:509:          'Cannot commit Project in state $currentState 
— '
> packages\lib_core\lib\src\repositories\project_repo.dart:517:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:518:          'empty-cart',
  packages\lib_core\lib\src\repositories\project_repo.dart:519:          'Cannot commit a Project with no line items',
> packages\lib_core\lib\src\repositories\project_repo.dart:530:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:531:          'zero-amount',
  packages\lib_core\lib\src\repositories\project_repo.dart:532:          'Cannot commit a Project with 
totalAmount=$totalAmount',
> packages\lib_core\lib\src\repositories\project_repo.dart:581:  /// before writing. Throws [ProjectRepoException] if 
missing or non-draft.
  packages\lib_core\lib\src\repositories\project_repo.dart:582:  /// Does NOT write lineItemsCount (not in the 
customer update allowlist).
  packages\lib_core\lib\src\repositories\project_repo.dart:583:  Future<void> applyCustomerDraftLineItemPatch(
> packages\lib_core\lib\src\repositories\project_repo.dart:591:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:592:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:593:      final currentState = snap.data()!['state'] as 
String?;
> packages\lib_core\lib\src\repositories\project_repo.dart:595:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:596:          'invalid-state',
  packages\lib_core\lib\src\repositories\project_repo.dart:597:          'applyCustomerDraftLineItemPatch requires 
draft, got $currentState',
> packages\lib_core\lib\src\repositories\project_repo.dart:616:  /// before deleting. Throws [ProjectRepoException] if 
missing or non-draft.
  packages\lib_core\lib\src\repositories\project_repo.dart:617:  Future<void> deleteDraft(String projectId) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:618:    final ref = _projectsCollection().doc(projectId);
> packages\lib_core\lib\src\repositories\project_repo.dart:622:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:623:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:624:      final currentState = snap.data()!['state'] as 
String?;
> packages\lib_core\lib\src\repositories\project_repo.dart:626:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:627:          'invalid-state',
  packages\lib_core\lib\src\repositories\project_repo.dart:628:          'deleteDraft requires draft, got 
$currentState',
> packages\lib_core\lib\src\repositories\project_repo.dart:642:  /// Throws [ProjectRepoException] if the project is 
missing, state is
  packages\lib_core\lib\src\repositories\project_repo.dart:643:  /// invalid, or the target line item is not found.
  packages\lib_core\lib\src\repositories\project_repo.dart:644:  Future<void> applyCustomerPriceAcceptancePatch(
> packages\lib_core\lib\src\repositories\project_repo.dart:653:        throw const ProjectRepoException('not-found', 
'Project does not exist');
  packages\lib_core\lib\src\repositories\project_repo.dart:654:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:655:      final currentState = snap.data()!['state'] as 
String?;
> packages\lib_core\lib\src\repositories\project_repo.dart:657:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:658:          'invalid-state',
  packages\lib_core\lib\src\repositories\project_repo.dart:659:          'Price acceptance requires draft or 
negotiating, got $currentState',
> packages\lib_core\lib\src\repositories\project_repo.dart:680:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:681:          'line-item-not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:682:          'lineItemId=$lineItemId not found in 
project=$projectId',
> packages\lib_core\lib\src\repositories\project_repo.dart:718:        throw const ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:719:          'not-found',
  packages\lib_core\lib\src\repositories\project_repo.dart:720:          'Project does not exist',
> packages\lib_core\lib\src\repositories\project_repo.dart:725:        throw ProjectRepoException(
  packages\lib_core\lib\src\repositories\project_repo.dart:726:          'invalid-state-transition',
  packages\lib_core\lib\src\repositories\project_repo.dart:727:          'Cannot cancel Project in state $currentState 
— '
> packages\lib_core\lib\src\repositories\shop_repo.dart:5:// (ProjectRepo, CustomerRepo, etc.) this repo reads from 
the top-level
  packages\lib_core\lib\src\repositories\shop_repo.dart:6:// `shops` collection directly â€” there is no 
ShopIdProvider scoping because
  packages\lib_core\lib\src\repositories\shop_repo.dart:7:// the Shop document IS the tenant document.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '(Resolve-Path packages/lib_core/lib/src/repositories/project_repo.dart).Path; (Resolve-Path firestore.rules).Path' in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:
C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart
C:\Alok\Business Projects\Almira-Project\firestore.rules

codex
The revert path can leave stale payment metadata on a draft project, which can affect subsequent recommit/payment flows.

Review comment:

- [P2] Clear payment metadata during revert — C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:360-362
  When reverting a paid or awaiting-verification project, existing `paymentMethod` and `customerVpa` are not cleared by `ProjectOperatorRevertPatch.toFirestoreMap()`, and this merge only writes that map, so those fields survive on the resulting draft. `Project.paymentMethod` is documented as null for drafts, and after the customer recommits the mark-paid flow passes `project.paymentMethod ?? 'cash'`, so a stale UPI/COD/bank-transfer value can be applied to a new payment; clear this payment metadata in the revert map and require it in the rules.
2026-05-02T01:02:26.881035Z ERROR codex_core::session: failed to record rollout items: thread 019de62d-9ea0-7223-8e49-d2712d5d6fca not found
2026-05-02T01:02:26.937338Z ERROR codex_core::session: failed to record rollout items: thread 019de62d-9e04-7d30-bc18-7557345ca2cb not found
The revert path can leave stale payment metadata on a draft project, which can affect subsequent recommit/payment flows.

Review comment:

- [P2] Clear payment metadata during revert — C:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\repositories\project_repo.dart:360-362
  When reverting a paid or awaiting-verification project, existing `paymentMethod` and `customerVpa` are not cleared by `ProjectOperatorRevertPatch.toFirestoreMap()`, and this merge only writes that map, so those fields survive on the resulting draft. `Project.paymentMethod` is documented as null for drafts, and after the customer recommits the mark-paid flow passes `project.paymentMethod ?? 'cash'`, so a stale UPI/COD/bank-transfer value can be applied to a new payment; clear this payment metadata in the revert map and require it in the rules.
