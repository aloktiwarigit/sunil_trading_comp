OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de622-dc39-7aa1-9fb2-0ca7e566e903
--------
user
changes against 'enterprise-hardening/phase-5b'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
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
index e2aa9d6..51cb02a 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -628,11 +628,38 @@ service cloud.firestore {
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
+                           // Phase 6 revert path. Target state is 'draft', source
+                           // is anything else (any reachable post-draft state).
+                           // Lifts the isValidProjectStateTransition restriction —
+                           // operator may revert from paid / delivering / closed /
+                           // awaiting_verification, not only negotiating /
+                           // committed. Strict required fields:
+                           //   - revertedByUid == caller (audit identity)
+                           //   - revertReason present
+                           //   - amountReceivedByShop == 0   (Triple Zero reset)
+                           //   - paidAt / committedAt / deliveredAt / closedAt
+                           //     all == null
+                           // The audit row at /shops/{shopId}/system/
+                           // project_reverts/history/{auditId} is best-effort
+                           // (see that rule); rules cannot force its creation.
+                           (request.resource.data.state == 'draft'
+                            && resource.data.state != 'draft'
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
@@ -917,6 +944,42 @@ service cloud.firestore {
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
+          allow create: if isShopOperator(shopId)
+                        && shopIsWritable(shopId)
+                        && request.resource.data.shopId == shopId
+                        && request.resource.data.revertedByUid == request.auth.uid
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
index 4e79998..54078df 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -292,6 +292,78 @@ class ProjectRepo {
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
+      if (currentState == 'draft') {
+        throw ProjectRepoException(
+          'invalid-state-transition',
+          'Cannot revert from $currentState — project is already in draft',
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
index 5277ab3..bbe95e6 100644
--- a/packages/lib_core/test/repositories/project_repo_test.dart
+++ b/packages/lib_core/test/repositories/project_repo_test.dart
@@ -958,4 +958,135 @@ void main() {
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
+  });
 }
diff --git a/snap_now2.png b/snap_now2.png
index 66e9bad..986fdf7 100644
Binary files a/snap_now2.png and b/snap_now2.png differ
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index 27dc2c9..e5c1a61 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -3042,4 +3042,166 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (560..700)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 438ms:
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
                           // Phase 6 revert path. Target state is 'draft', source
                           // is anything else (any reachable post-draft state).
                           // Lifts the isValidProjectStateTransition restriction â€”
                           // operator may revert from paid / delivering / closed /
                           // awaiting_verification, not only negotiating /
                           // committed. Strict required fields:
                           //   - revertedByUid == caller (audit identity)
                           //   - revertReason present
                           //   - amountReceivedByShop == 0   (Triple Zero reset)
                           //   - paidAt / committedAt / deliveredAt / closedAt
                           //     all == null
                           // The audit row at /shops/{shopId}/system/
                           // project_reverts/history/{auditId} is best-effort
                           // (see that rule); rules cannot force its creation.
                           (request.resource.data.state == 'draft'
                            && resource.data.state != 'draft'
                            && request.resource.data.revertedByUid == request.auth.uid
                            && 'revertReason' in request.resource.data
                            && request.resource.data.amountReceivedByShop == 0
                            && request.resource.data.paidAt == null
                            && request.resource.data.committedAt == null
                            && request.resource.data.deliveredAt == null
                            && request.resource.data.closedAt == null)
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (880..980)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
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
          allow create: if isShopOperator(shopId)
                        && shopIsWritable(shopId)
                        && request.resource.data.shopId == shopId
                        && request.resource.data.revertedByUid == request.auth.uid
                        && request.resource.data.keys().hasOnly([
                             'auditId', 'projectId', 'shopId', 'revertedByUid',
                             'reason', 'previousState',
                             'previousAmountReceivedByShop', 'revertedAt'
                           ]);
          allow update, delete: if false;
        }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (980..1015)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 452ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path packages\\lib_core\\lib\\src\\**\\*.dart -Pattern \"ProjectOperatorRevertPatch|class ProjectOperatorPatch|toFirestoreMap\" -Context 2,8" in C:\Alok\Business Projects\Almira-Project
 succeeded in 539ms:

  packages\lib_core\lib\src\models\chat_thread_patch.dart:23:  const ChatThreadParticipantPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:24:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:25:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:26:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = 
unreadCountForCustomer;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:29:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:30:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:31:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:32:}
  packages\lib_core\lib\src\models\chat_thread_patch.dart:33:
  packages\lib_core\lib\src\models\chat_thread_patch.dart:41:  const ChatThreadOperatorPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:42:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:43:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:44:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = 
unreadCountForShopkeeper;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:47:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:48:    if (participantUids != null) out['participantUids'] = 
participantUids;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:49:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:50:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:51:}
  packages\lib_core\lib\src\models\chat_thread_patch.dart:60:  const ChatThreadSystemPatch._();
  packages\lib_core\lib\src\models\chat_thread_patch.dart:61:
> packages\lib_core\lib\src\models\chat_thread_patch.dart:62:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:63:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\chat_thread_patch.dart:64:    if (lastMessageAt != null) out['lastMessageAt'] = 
lastMessageAt;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:65:    if (lastMessagePreview != null) {
  packages\lib_core\lib\src\models\chat_thread_patch.dart:66:      out['lastMessagePreview'] = lastMessagePreview;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:67:    }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:68:    return out;
  packages\lib_core\lib\src\models\chat_thread_patch.dart:69:  }
  packages\lib_core\lib\src\models\chat_thread_patch.dart:70:}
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
  packages\lib_core\lib\src\models\project_patch.dart:113:  /// carry it because the repo transaction reads the 
authoritative line items
  packages\lib_core\lib\src\models\project_patch.dart:114:  /// from the server snapshot, not from client state.
> packages\lib_core\lib\src\models\project_patch.dart:115:  Map<String, Object?> toFirestoreMap({
  packages\lib_core\lib\src\models\project_patch.dart:116:    required int totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:117:  }) {
  packages\lib_core\lib\src\models\project_patch.dart:118:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:119:      'state': 'committed',
  packages\lib_core\lib\src\models\project_patch.dart:120:      // Phase 3: totalAmount is set at commit; 
amountReceivedByShop stays at
  packages\lib_core\lib\src\models\project_patch.dart:121:      // 0 until the operator confirms cash/UPI/transfer 
received. Setting it
  packages\lib_core\lib\src\models\project_patch.dart:122:      // here would disarm the Triple Zero invariant 
downstream.
  packages\lib_core\lib\src\models\project_patch.dart:123:      'totalAmount': totalAmount,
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
  packages\lib_core\lib\src\models\project_patch.dart:214:/// `amountReceivedByShop` which customer code paths MUST 
NOT write.
  packages\lib_core\lib\src\models\project_patch.dart:215:@freezed
> packages\lib_core\lib\src\models\project_patch.dart:216:class ProjectOperatorPatch with _$ProjectOperatorPatch {
  packages\lib_core\lib\src\models\project_patch.dart:217:  const factory ProjectOperatorPatch({
  packages\lib_core\lib\src\models\project_patch.dart:218:    ProjectState? state,
  packages\lib_core\lib\src\models\project_patch.dart:219:    int? totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:220:
  packages\lib_core\lib\src\models\project_patch.dart:221:    /// Triple Zero invariant — at `paid` state, must equal 
`totalAmount`.
  packages\lib_core\lib\src\models\project_patch.dart:222:    /// CI cross-tenant integrity test verifies this 
invariant every PR.
  packages\lib_core\lib\src\models\project_patch.dart:223:    int? amountReceivedByShop,
  packages\lib_core\lib\src\models\project_patch.dart:224:    List<LineItem>? lineItems,
  packages\lib_core\lib\src\models\project_patch.dart:238:  const ProjectOperatorPatch._();
  packages\lib_core\lib\src\models\project_patch.dart:239:
> packages\lib_core\lib\src\models\project_patch.dart:240:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\project_patch.dart:241:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\project_patch.dart:242:    if (state != null) out['state'] = state!.name;
  packages\lib_core\lib\src\models\project_patch.dart:243:    if (totalAmount != null) out['totalAmount'] = 
totalAmount;
  packages\lib_core\lib\src\models\project_patch.dart:244:    if (amountReceivedByShop != null) {
  packages\lib_core\lib\src\models\project_patch.dart:245:      out['amountReceivedByShop'] = amountReceivedByShop;
  packages\lib_core\lib\src\models\project_patch.dart:246:    }
  packages\lib_core\lib\src\models\project_patch.dart:247:    if (lineItems != null) {
  packages\lib_core\lib\src\models\project_patch.dart:248:      out['lineItems'] = lineItems!.map((e) => 
e.toJson()).toList();
  packages\lib_core\lib\src\models\project_patch.dart:292:  /// The repo supplies `totalAmount` from the server 
snapshot — never the
  packages\lib_core\lib\src\models\project_patch.dart:293:  /// client. Mirrors the commit patch's 
totalAmount-from-snapshot pattern.
> packages\lib_core\lib\src\models\project_patch.dart:294:  Map<String, Object?> toFirestoreMap({
  packages\lib_core\lib\src\models\project_patch.dart:295:    required int totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:296:  }) {
  packages\lib_core\lib\src\models\project_patch.dart:297:    return <String, Object?>{
  packages\lib_core\lib\src\models\project_patch.dart:298:      'state': 'paid',
  packages\lib_core\lib\src\models\project_patch.dart:299:      'amountReceivedByShop': totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:300:      'paymentMethod': paymentMethod,
  packages\lib_core\lib\src\models\project_patch.dart:301:    };
  packages\lib_core\lib\src\models\project_patch.dart:302:  }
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
  packages\lib_core\lib\src\models\project_patch.dart:329:/// closedAt == null AND amountReceivedByShop == 0`.
  packages\lib_core\lib\src\models\project_patch.dart:330:@freezed
> packages\lib_core\lib\src\models\project_patch.dart:331:class ProjectOperatorRevertPatch with 
_$ProjectOperatorRevertPatch {
> packages\lib_core\lib\src\models\project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
  packages\lib_core\lib\src\models\project_patch.dart:333:    required String revertedByUid,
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1470:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1471:/// @nodoc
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1483:/// @nodoc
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1492:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1493:/// @nodoc
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1494:class _$ProjectOperatorRevertPatchCopyWithImpl<$Res,
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1495:        $Val extends ProjectOperatorRevertPatch>
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1496:    implements 
$ProjectOperatorRevertPatchCopyWith<$Res> {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1497:  
_$ProjectOperatorRevertPatchCopyWithImpl(this._value, this._then);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1498:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1499:  // ignore: unused_field
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1500:  final $Val _value;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1501:  // ignore: unused_field
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1502:  final $Res Function($Val) _then;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1503:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1504:  /// Create a copy of ProjectOperatorRevertPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1505:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1506:  @pragma('vm:prefer-inline')
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1507:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1508:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1509:    Object? revertedByUid = null,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1510:    Object? reason = null,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1511:  }) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1512:    return _then(_value.copyWith(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1524:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1525:/// @nodoc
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1535:}
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1536:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1537:/// @nodoc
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1551:  $Res call({
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1552:    Object? revertedByUid = null,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1553:    Object? reason = null,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1554:  }) {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1555:    return _then(_$ProjectOperatorRevertPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1556:      revertedByUid: null == revertedByUid
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1557:          ? _value.revertedByUid
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1558:          : revertedByUid // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1559:              as String,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1560:      reason: null == reason
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1561:          ? _value.reason
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1562:          : reason // ignore: 
cast_nullable_to_non_nullable
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1563:              as String,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1568:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1569:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1570:class _$ProjectOperatorRevertPatchImpl extends 
_ProjectOperatorRevertPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1571:  const _$ProjectOperatorRevertPatchImpl(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1572:      {required this.revertedByUid, required 
this.reason})
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1573:      : super._();
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1574:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1575:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1576:  final String revertedByUid;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1577:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1578:  final String reason;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1579:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1580:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1581:  String toString() {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1582:    return 
'ProjectOperatorRevertPatch(revertedByUid: $revertedByUid, reason: $reason)';
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1583:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1584:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1585:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1586:  bool operator ==(Object other) {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1587:    return identical(this, other) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1588:        (other.runtimeType == runtimeType &&
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1589:            other is 
_$ProjectOperatorRevertPatchImpl &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1590:            (identical(other.revertedByUid, 
revertedByUid) ||
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1591:                other.revertedByUid == 
revertedByUid) &&
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1592:            (identical(other.reason, reason) || 
other.reason == reason));
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1593:  }
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1594:
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1595:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1596:  int get hashCode => Object.hash(runtimeType, 
revertedByUid, reason);
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1597:
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1598:  /// Create a copy of ProjectOperatorRevertPatch
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1599:  /// with the given fields replaced by the 
non-null parameter values.
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1600:  @JsonKey(includeFromJson: false, includeToJson: 
false)
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1601:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1602:  @pragma('vm:prefer-inline')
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1616:  @override
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1617:  String get reason;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1618:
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1627:/// @nodoc
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1628:mixin _$ProjectSystemPatch {
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1629:  String? get lastMessagePreview => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1630:  DateTime? get lastMessageAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1631:  DateTime? get updatedAt => throw 
_privateConstructorUsedError;
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:39:  /// Throws [ArgumentError] if `reminderCadenceDays` 
is outside [7, 30]
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:40:  /// per PRD S4.10 AC #9.
> packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:41:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:42:    if (reminderCadenceDays != null) {
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:43:      if (reminderCadenceDays! < 7 || 
reminderCadenceDays! > 30) {
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:44:        throw ArgumentError(
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:45:          'reminderCadenceDays must be in [7, 30], got 
$reminderCadenceDays',
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:46:        );
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:47:      }
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:48:    }
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:49:
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:74:  const UdhaarLedgerSystemPatch._();
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:75:
> packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:76:  Map<String, Object?> toFirestoreMap() {
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:77:    final out = <String, Object?>{};
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:78:    if (reminderCountLifetime != null) {
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:79:      if (reminderCountLifetime! > 3) {
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:80:        throw ArgumentError(
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:81:          'reminderCountLifetime is capped at 3 per 
S4.10 AC #8, '
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:82:          'got $reminderCountLifetime',
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:83:        );
  packages\lib_core\lib\src\models\udhaar_ledger_patch.dart:84:      }
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:51:    ChatThreadParticipantPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:52:  ) async {
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:53:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:54:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:55:    await _collection().doc(threadId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:56:    _log.info('participant patch applied: 
threadId=$threadId');
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:57:  }
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:58:
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:60:    String threadId,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:61:    ChatThreadOperatorPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:62:  ) async {
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:63:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:64:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:65:    await _collection().doc(threadId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:66:    _log.info('operator patch applied: 
threadId=$threadId');
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:67:  }
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:68:
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:69:  Future<void> applySystemPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:70:    String threadId,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:71:    ChatThreadSystemPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:72:  ) async {
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:73:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:74:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:75:    await _collection().doc(threadId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:76:  }
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:77:}
  packages\lib_core\lib\src\repositories\project_repo.dart:31:// Partition enforcement:
  packages\lib_core\lib\src\repositories\project_repo.dart:32://   customer_app imports only ProjectCustomerPatch + 
ProjectCustomerCancelPatch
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
  packages\lib_core\lib\src\repositories\project_repo.dart:345:      previousState = currentState;
  packages\lib_core\lib\src\repositories\project_repo.dart:346:
> packages\lib_core\lib\src\repositories\project_repo.dart:347:      final revertMap = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:348:      revertMap['updatedAt'] = 
FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:349:      txn.set(ref, revertMap, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:350:
  packages\lib_core\lib\src\repositories\project_repo.dart:351:      txn.set(auditRef, <String, dynamic>{
  packages\lib_core\lib\src\repositories\project_repo.dart:352:        'auditId': auditRef.id,
  packages\lib_core\lib\src\repositories\project_repo.dart:353:        'projectId': projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:354:        'shopId': _shopIdProvider.shopId,
  packages\lib_core\lib\src\repositories\project_repo.dart:355:        'revertedByUid': patch.revertedByUid,
  packages\lib_core\lib\src\repositories\project_repo.dart:385:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:386:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:387:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:388:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:389:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:390:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:391:    _log.info('customer COD tag applied (state stays 
committed): $projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:392:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:393:
  packages\lib_core\lib\src\repositories\project_repo.dart:394:  /// Typed customer cross-partition bank transfer — 
committed → awaiting_verification
  packages\lib_core\lib\src\repositories\project_repo.dart:395:  /// per C3.7. The shopkeeper must manually verify and 
move to `paid`.
  packages\lib_core\lib\src\repositories\project_repo.dart:411:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:412:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:413:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:414:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:415:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:416:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:417:    _log.info('customer bank transfer patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:418:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:419:
  packages\lib_core\lib\src\repositories\project_repo.dart:420:  /// Customer's UPI self-attestation. Per PRD C3.5 + 
Phase 3 hardening, this
  packages\lib_core\lib\src\repositories\project_repo.dart:421:  /// transitions `committed → awaiting_verification` 
(NOT paid). The operator
  packages\lib_core\lib\src\repositories\project_repo.dart:447:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:448:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:449:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:450:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:451:      // Note: NO paidAt write here — payment is not 
confirmed yet.
  packages\lib_core\lib\src\repositories\project_repo.dart:452:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:453:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:454:    _log.info('customer UPI claim recorded 
(awaiting_verification): $projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:455:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:456:
  packages\lib_core\lib\src\repositories\project_repo.dart:457:  /// Typed customer cross-partition commit — the 
draft/negotiating → committed
  packages\lib_core\lib\src\repositories\project_repo.dart:521:      }
  packages\lib_core\lib\src\repositories\project_repo.dart:522:
> packages\lib_core\lib\src\repositories\project_repo.dart:523:      final map = patch.toFirestoreMap(totalAmount: 
totalAmount);
  packages\lib_core\lib\src\repositories\project_repo.dart:524:      map['committedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:525:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:526:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:527:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:528:    _log.info('customer commit patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:529:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:530:
  packages\lib_core\lib\src\repositories\project_repo.dart:531:  // 
---------------------------------------------------------------------------
  packages\lib_core\lib\src\repositories\project_repo.dart:716:        );
  packages\lib_core\lib\src\repositories\project_repo.dart:717:      }
> packages\lib_core\lib\src\repositories\project_repo.dart:718:      final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:719:      map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:720:      txn.set(ref, map, SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\project_repo.dart:721:    });
  packages\lib_core\lib\src\repositories\project_repo.dart:722:    _log.info('customer cancel patch applied: 
projectId=$projectId');
  packages\lib_core\lib\src\repositories\project_repo.dart:723:  }
  packages\lib_core\lib\src\repositories\project_repo.dart:724:}
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:172:    UdhaarLedgerOperatorPatch patch,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:173:  ) async {
> packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:174:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:175:    if (map.isEmpty) return;
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:176:    await _collection().doc(ledgerId).set(map, 
SetOptions(merge: true));
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:177:    _log.info('operator patch applied: 
ledgerId=$ledgerId');
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:178:  }
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:179:}



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\models\\project_patch.dart | Select-Object -Index (300..360)" in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:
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
        // Audit trail â€” who reverted and why (written alongside the
        // transaction that modifies the Project doc).
        'revertedByUid': revertedByUid,
        'revertReason': reason,
      };
}

// -----------------------------------------------------------------------------
// System-owned patches (Cloud Functions only)

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 4a928454801d4cabb0df9c1ca4513d50451768f9:firestore.rules | Select-Object -Index (610..660)' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:42:45.294375Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:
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

 exited 1 in 446ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "function isValidProjectStateTransition" -Context 0,80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 447ms:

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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (470..560)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 433ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -First 140" in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\lib\\src\\repositories\\project_repo.dart | Select-Object -Index (140..320)" in C:\Alok\Business Projects\Almira-Project
 succeeded in 436ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --stat 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
 .remember/remember.md                              |  14 ++
 firestore.rules                                    |  71 ++++++++-
 .../lib/src/repositories/project_repo.dart         |  72 +++++++++
 .../lib_core/test/cross_tenant_integrity_test.dart |  53 +++++++
 .../test/repositories/project_repo_test.dart       | 131 +++++++++++++++++
 snap_now2.png                                      | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts           | 162 +++++++++++++++++++++
 7 files changed, 499 insertions(+), 4 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -First 220" in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path tools\\src\\cross_tenant_integrity.test.ts -Pattern \"function ctxAsShopOperator|ctxAsShopOperator|yugma\" -Context 0,20" in C:\Alok\Business Projects\Almira-Project
 succeeded in 569ms:

> tools\src\cross_tenant_integrity.test.ts:36:const PROJECT_ID = 'yugma-dukaan-rules-test';
  tools\src\cross_tenant_integrity.test.ts:37:const RULES_PATH = resolve(__dirname, '../../firestore.rules');
  tools\src\cross_tenant_integrity.test.ts:38:
  tools\src\cross_tenant_integrity.test.ts:39:let testEnv: RulesTestEnvironment;
  tools\src\cross_tenant_integrity.test.ts:40:
  tools\src\cross_tenant_integrity.test.ts:41:beforeAll(async () => {
  tools\src\cross_tenant_integrity.test.ts:42:  testEnv = await initializeTestEnvironment({
  tools\src\cross_tenant_integrity.test.ts:43:    projectId: PROJECT_ID,
  tools\src\cross_tenant_integrity.test.ts:44:    firestore: {
  tools\src\cross_tenant_integrity.test.ts:45:      rules: readFileSync(RULES_PATH, 'utf8'),
  tools\src\cross_tenant_integrity.test.ts:46:      host: '127.0.0.1',
  tools\src\cross_tenant_integrity.test.ts:47:      port: 8080,
  tools\src\cross_tenant_integrity.test.ts:48:    },
  tools\src\cross_tenant_integrity.test.ts:49:  });
  tools\src\cross_tenant_integrity.test.ts:50:});
  tools\src\cross_tenant_integrity.test.ts:51:
  tools\src\cross_tenant_integrity.test.ts:52:afterAll(async () => {
  tools\src\cross_tenant_integrity.test.ts:53:  await testEnv.cleanup();
  tools\src\cross_tenant_integrity.test.ts:54:});
  tools\src\cross_tenant_integrity.test.ts:55:
  tools\src\cross_tenant_integrity.test.ts:56:beforeEach(async () => {
> tools\src\cross_tenant_integrity.test.ts:293:    // isYugmaAdmin() — shop operators and customers must never reach 
this.
  tools\src\cross_tenant_integrity.test.ts:294:    await db.collection('system').doc('audit_results').set({
  tools\src\cross_tenant_integrity.test.ts:295:      createdAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:296:      summary: { flagged: 0, checked: 0 },
  tools\src\cross_tenant_integrity.test.ts:297:    });
  tools\src\cross_tenant_integrity.test.ts:298:  });
  tools\src\cross_tenant_integrity.test.ts:299:});
  tools\src\cross_tenant_integrity.test.ts:300:
  tools\src\cross_tenant_integrity.test.ts:301:// 
-----------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:302:// Helpers
  tools\src\cross_tenant_integrity.test.ts:303:// 
-----------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:304:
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
> tools\src\cross_tenant_integrity.test.ts:997:  // WS5.3 — /system/* reads restricted to isYugmaAdmin (PR gate for 
shop #2)
  tools\src\cross_tenant_integrity.test.ts:998:  // Any bhaiya from any shop could previously read all of /system/* 
because
  tools\src\cross_tenant_integrity.test.ts:999:  // the rule checked `callerRole() == 'bhaiya'` without requiring the
> tools\src\cross_tenant_integrity.test.ts:1000:  // yugmaAdmin custom claim. Now only Yugma Labs admins (claim 
yugmaAdmin==true)
  tools\src\cross_tenant_integrity.test.ts:1001:  // may client-read these docs. Cloud Functions use Admin SDK and are 
unaffected.
  tools\src\cross_tenant_integrity.test.ts:1002:  // 
-------------------------------------------------------------------------
  tools\src\cross_tenant_integrity.test.ts:1003:
> tools\src\cross_tenant_integrity.test.ts:1004:  describe('WS5.3 — /system/* reads restricted to isYugmaAdmin', () => 
{
> tools\src\cross_tenant_integrity.test.ts:1005:    test('shop_1 operator cannot read /system/audit_results (bhaiya 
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
> tools\src\cross_tenant_integrity.test.ts:1016:          // No shopId, no yugmaAdmin — anonymous customers have 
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
  tools\src\cross_tenant_integrity.test.ts:1565:        .authenticatedContext('stranger-uid', {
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
  tools\src\cross_tenant_integrity.test.ts:2072:        .authenticatedContext('stranger-uid', {
  tools\src\cross_tenant_integrity.test.ts:2073:          shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:2074:          firebase: { sign_in_provider: 'phone' },
  tools\src\cross_tenant_integrity.test.ts:2075:        })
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
  tools\src\cross_tenant_integrity.test.ts:2413:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:2414:            revertReason: 'Customer changed mind',
  tools\src\cross_tenant_integrity.test.ts:2415:            updatedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:2416:          }),
  tools\src\cross_tenant_integrity.test.ts:2417:      );
  tools\src\cross_tenant_integrity.test.ts:2418:    });
  tools\src\cross_tenant_integrity.test.ts:2419:  });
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
> tools\src\cross_tenant_integrity.test.ts:3172:      const db = ctxAsShopOperator('shop_1').firestore();
  tools\src\cross_tenant_integrity.test.ts:3173:      await assertFails(
  tools\src\cross_tenant_integrity.test.ts:3174:        db
  tools\src\cross_tenant_integrity.test.ts:3175:          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  tools\src\cross_tenant_integrity.test.ts:3176:          .update({ reason: 'tampered reason' }),
  tools\src\cross_tenant_integrity.test.ts:3177:      );
  tools\src\cross_tenant_integrity.test.ts:3178:    });
  tools\src\cross_tenant_integrity.test.ts:3179:
  tools\src\cross_tenant_integrity.test.ts:3180:    test('Phase 6 — audit row read by anonymous user is denied', async 
() => {
  tools\src\cross_tenant_integrity.test.ts:3181:      // Seed an audit row, then try to read as anonymous (no shopId 
claim,
> tools\src\cross_tenant_integrity.test.ts:3182:      // not yugmaAdmin).
  tools\src\cross_tenant_integrity.test.ts:3183:      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  tools\src\cross_tenant_integrity.test.ts:3184:        await ctx
  tools\src\cross_tenant_integrity.test.ts:3185:          .firestore()
  tools\src\cross_tenant_integrity.test.ts:3186:          .doc('shops/shop_1/system/project_reverts/history/audit-3')
  tools\src\cross_tenant_integrity.test.ts:3187:          .set({
  tools\src\cross_tenant_integrity.test.ts:3188:            auditId: 'audit-3',
  tools\src\cross_tenant_integrity.test.ts:3189:            projectId: 'r6',
  tools\src\cross_tenant_integrity.test.ts:3190:            shopId: 'shop_1',
  tools\src\cross_tenant_integrity.test.ts:3191:            revertedByUid: 'op-shop_1-owner',
  tools\src\cross_tenant_integrity.test.ts:3192:            reason: 'r',
  tools\src\cross_tenant_integrity.test.ts:3193:            previousState: 'paid',
  tools\src\cross_tenant_integrity.test.ts:3194:            previousAmountReceivedByShop: 100,
  tools\src\cross_tenant_integrity.test.ts:3195:            revertedAt: new Date(),
  tools\src\cross_tenant_integrity.test.ts:3196:          });
  tools\src\cross_tenant_integrity.test.ts:3197:      });
  tools\src\cross_tenant_integrity.test.ts:3198:      const ctx = testEnv.authenticatedContext('alice', {
  tools\src\cross_tenant_integrity.test.ts:3199:        firebase: { sign_in_provider: 'anonymous' },
  tools\src\cross_tenant_integrity.test.ts:3200:      });
  tools\src\cross_tenant_integrity.test.ts:3201:      const db = ctx.firestore();
  tools\src\cross_tenant_integrity.test.ts:3202:      await assertFails(



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path tools\\src\\cross_tenant_integrity.test.ts | Select-Object -Index (2320..2425)" in C:\Alok\Business Projects\Almira-Project
 succeeded in 415ms:
      // shopkeeper_chat_screen.dart writes this client-side after voice-note send.
      // Included in allowlist until Phase 3 CF migration. This assertSucceeds
      // documents the current intentional policy.
      const db = ctxAsShopOperator('shop_0').firestore();
      await assertSucceeds(
        db
          .collection('shops')
          .doc('shop_0')
          .collection('projects')
          .doc('proj-seed')
          .update({ lastMessagePreview: 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ', updatedAt: new Date() }),
      );
    });

    test('operator CAN write lastMessageAt (transitional â€” Phase 3 CF target)', async () => {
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path packages\\lib_core\\lib\\src\\models\\project.dart -Pattern \"enum ProjectState|cancelled|canceled\" -Context 0,30" in C:\Alok\Business Projects\Almira-Project
 succeeded in 440ms:

> packages\lib_core\lib\src\models\project.dart:18:/// except for the special `draft → cancelled` transition, gated by 
rule).
> packages\lib_core\lib\src\models\project.dart:19:enum ProjectState {
  packages\lib_core\lib\src\models\project.dart:20:  @JsonValue('draft')
  packages\lib_core\lib\src\models\project.dart:21:  draft,
  packages\lib_core\lib\src\models\project.dart:22:
  packages\lib_core\lib\src\models\project.dart:23:  @JsonValue('negotiating')
  packages\lib_core\lib\src\models\project.dart:24:  negotiating,
  packages\lib_core\lib\src\models\project.dart:25:
  packages\lib_core\lib\src\models\project.dart:26:  @JsonValue('committed')
  packages\lib_core\lib\src\models\project.dart:27:  committed,
  packages\lib_core\lib\src\models\project.dart:28:
  packages\lib_core\lib\src\models\project.dart:29:  @JsonValue('paid')
  packages\lib_core\lib\src\models\project.dart:30:  paid,
  packages\lib_core\lib\src\models\project.dart:31:
  packages\lib_core\lib\src\models\project.dart:32:  @JsonValue('delivering')
  packages\lib_core\lib\src\models\project.dart:33:  delivering,
  packages\lib_core\lib\src\models\project.dart:34:
  packages\lib_core\lib\src\models\project.dart:35:  @JsonValue('closed')
  packages\lib_core\lib\src\models\project.dart:36:  closed,
  packages\lib_core\lib\src\models\project.dart:37:
  packages\lib_core\lib\src\models\project.dart:38:  @JsonValue('awaiting_verification')
  packages\lib_core\lib\src\models\project.dart:39:  awaitingVerification,
  packages\lib_core\lib\src\models\project.dart:40:
> packages\lib_core\lib\src\models\project.dart:41:  @JsonValue('cancelled')
> packages\lib_core\lib\src\models\project.dart:42:  cancelled,
  packages\lib_core\lib\src\models\project.dart:43:}
  packages\lib_core\lib\src\models\project.dart:44:
  packages\lib_core\lib\src\models\project.dart:45:/// The Project document.
  packages\lib_core\lib\src\models\project.dart:46:///
  packages\lib_core\lib\src\models\project.dart:47:/// Field partition (SAD §9 v1.0.4):
  packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
  packages\lib_core\lib\src\models\project.dart:49:///   Operator-owned: `state`, `totalAmount`, 
`amountReceivedByShop`,
  packages\lib_core\lib\src\models\project.dart:50:///                   `lineItems`, `committedAt`, `paidAt`, 
`deliveredAt`,
  packages\lib_core\lib\src\models\project.dart:51:///                   `closedAt`, `customerDisplayName`, 
`customerPhone`,
  packages\lib_core\lib\src\models\project.dart:52:///                   `customerVpa`, `decisionCircleId`, 
`udhaarLedgerId`,
  packages\lib_core\lib\src\models\project.dart:53:///                   `unreadCountForShopkeeper`
  packages\lib_core\lib\src\models\project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, 
`updatedAt`
  packages\lib_core\lib\src\models\project.dart:55:///                   (Cloud Function writes only)
  packages\lib_core\lib\src\models\project.dart:56:///
  packages\lib_core\lib\src\models\project.dart:57:/// Enforcement is at compile-time via the three sealed-union patch 
classes
  packages\lib_core\lib\src\models\project.dart:58:/// in `project_patch.dart`. Repository methods accept ONLY typed 
patches,
  packages\lib_core\lib\src\models\project.dart:59:/// never `Map<String, dynamic>`. See PRD Standing Rule 11.
  packages\lib_core\lib\src\models\project.dart:60:@freezed
  packages\lib_core\lib\src\models\project.dart:61:class Project with _$Project {
  packages\lib_core\lib\src\models\project.dart:62:  const factory Project({
  packages\lib_core\lib\src\models\project.dart:63:    // ---- Identity ----
  packages\lib_core\lib\src\models\project.dart:64:    required String projectId,
  packages\lib_core\lib\src\models\project.dart:65:    required String shopId,
  packages\lib_core\lib\src\models\project.dart:66:    required String customerId,
  packages\lib_core\lib\src\models\project.dart:67:    required String customerUid,
  packages\lib_core\lib\src\models\project.dart:68:
  packages\lib_core\lib\src\models\project.dart:69:    // ---- Customer-owned fields (SAD §9 partition) ----
  packages\lib_core\lib\src\models\project.dart:70:
  packages\lib_core\lib\src\models\project.dart:71:    /// Customer-owned. Set at Project creation, immutable 
thereafter.
  packages\lib_core\lib\src\models\project.dart:72:    /// One of: `shaadi`, `griha_pravesh`, `tyohaar`, `hadiya`, 
`dowry`, `other`.
> packages\lib_core\lib\src\models\project.dart:81:    /// (special-cased `draft → cancelled` by customer is allowed 
via
  packages\lib_core\lib\src\models\project.dart:82:    /// `ProjectCustomerCancelPatch` per I6.12 edge case #1).
  packages\lib_core\lib\src\models\project.dart:83:    @Default(ProjectState.draft) ProjectState state,
  packages\lib_core\lib\src\models\project.dart:84:
  packages\lib_core\lib\src\models\project.dart:85:    /// Operator-owned. Negotiated total in INR (paise omitted for 
v1 —
  packages\lib_core\lib\src\models\project.dart:86:    /// almirah prices are round rupees at this scale).
  packages\lib_core\lib\src\models\project.dart:87:    @Default(0) int totalAmount,
  packages\lib_core\lib\src\models\project.dart:88:
  packages\lib_core\lib\src\models\project.dart:89:    /// Operator-owned. **Triple Zero invariant (C3.4 AC #4 + C3.5 
AC #8):**
  packages\lib_core\lib\src\models\project.dart:90:    /// must equal `totalAmount` at the `paid` state. Customer 
cannot write.
  packages\lib_core\lib\src\models\project.dart:91:    /// Enforced at CI by cross-tenant integrity test.
  packages\lib_core\lib\src\models\project.dart:92:    @Default(0) int amountReceivedByShop,
  packages\lib_core\lib\src\models\project.dart:93:
  packages\lib_core\lib\src\models\project.dart:94:    /// Operator-owned. Denormalized line items for offline reads.
  packages\lib_core\lib\src\models\project.dart:95:    @Default(<LineItem>[]) List<LineItem> lineItems,
  packages\lib_core\lib\src\models\project.dart:96:
  packages\lib_core\lib\src\models\project.dart:97:    /// Operator-owned. Set when customer enters phone OTP at 
commit.
  packages\lib_core\lib\src\models\project.dart:98:    DateTime? committedAt,
  packages\lib_core\lib\src\models\project.dart:99:    DateTime? paidAt,
  packages\lib_core\lib\src\models\project.dart:100:    DateTime? deliveredAt,
  packages\lib_core\lib\src\models\project.dart:101:    DateTime? closedAt,
  packages\lib_core\lib\src\models\project.dart:102:
  packages\lib_core\lib\src\models\project.dart:103:    /// Operator-owned. Read from customer_memory or UPI intent 
return.
  packages\lib_core\lib\src\models\project.dart:104:    String? customerDisplayName,
  packages\lib_core\lib\src\models\project.dart:105:    String? customerPhone,
  packages\lib_core\lib\src\models\project.dart:106:    String? customerVpa,
  packages\lib_core\lib\src\models\project.dart:107:
  packages\lib_core\lib\src\models\project.dart:108:    /// Operator-owned. Links to the Pariwar pillar 
(feature-flagged).
  packages\lib_core\lib\src\models\project.dart:109:    String? decisionCircleId,
  packages\lib_core\lib\src\models\project.dart:110:
  packages\lib_core\lib\src\models\project.dart:111:    /// Operator-owned. Payment method chosen by customer at 
checkout.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path . -Pattern "revert|cancelled|canceled" -Recurse -CaseSensitive:$false | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:43:45.027039Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
Select-String : A parameter cannot be found that matches parameter name 'Recurse'.
At line:2 char:60
+ ... -String -Path . -Pattern "revert|cancelled|canceled" -Recurse -CaseSe ...
+                                                          ~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : NamedParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 454ms:
Select-String : A parameter cannot be found that matches parameter name 'Recurse'.
At line:2 char:60
+ ... -String -Path . -Pattern "revert|cancelled|canceled" -Recurse -CaseSe ...
+                                                          ~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : NamedParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Recurse -File | Select-String -Pattern "revert|cancelled|canceled" -CaseSensitive:$false | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 2059ms:

CONTRIBUTING.md:40:- `ProjectCustomerCancelPatch` — the one customer cross-partition mutation (draft → cancelled, 
gated by rule on `state == 'draft'`)
CONTRIBUTING.md:41:- `ProjectOperatorRevertPatch` — the operator cross-partition mutation (committed → draft with 
audit log)
CONTRIBUTING.md:57:- `shopkeeper_app` imports **only** `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
firestore-debug.log:2693:false for 'update' @ L175, evaluation error at L492:26 for 'update' @ L492, false for 
'update' @ L175, Property revertedByUid is undefined on object. for 'update' @ L492
firestore-debug.log:2695:false for 'update' @ L175, evaluation error at L492:26 for 'update' @ L492, false for 
'update' @ L175, Property revertedByUid is undefined on object. for 'update' @ L492
firestore-debug.log:2721:Caused by: com.google.firebase.rules.runtime.common.EvaluationException: Error:  line [656], 
column [32]. Property revertedByUid is undefined on object.
firestore.rules:400:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
firestore.rules:401:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
firestore.rules:402:            || (fromState == 'committed' && toState in ['paid', 'delivering', 
'awaiting_verification', 'cancelled', 'draft'])
firestore.rules:405:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
firestore.rules:438:        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
firestore.rules:600:                           // (4) Cancel — anything reachable → cancelled.
firestore.rules:602:                           //     Dart writes only {state: 'cancelled'} + repo
firestore.rules:604:                           (request.resource.data.state == 'cancelled'
firestore.rules:615:                        // Allowed fields: ProjectOperatorPatch + revert fields +
firestore.rules:640:                           // Phase 6 revert path. Target state is 'draft', source
firestore.rules:643:                           // operator may revert from paid / delivering / closed /
firestore.rules:646:                           //   - revertedByUid == caller (audit identity)
firestore.rules:647:                           //   - revertReason present
firestore.rules:652:                           // project_reverts/history/{auditId} is best-effort
firestore.rules:656:                            && request.resource.data.revertedByUid == request.auth.uid
firestore.rules:657:                            && 'revertReason' in request.resource.data
firestore.rules:671:                              // ProjectOperatorRevertPatch audit fields
firestore.rules:672:                              'revertedByUid', 'revertReason',
firestore.rules:949:      // /shops/{shopId}/system/project_reverts/history/{auditId} — Phase 6
firestore.rules:951:      // Append-only audit trail for operator revert events. Written
firestore.rules:952:      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
firestore.rules:956:      // operator using applyOperatorRevertPatch produces both the project
firestore.rules:966:      match /system/project_reverts {
firestore.rules:974:                        && request.resource.data.revertedByUid == request.auth.uid
firestore.rules:976:                             'auditId', 'projectId', 'shopId', 'revertedByUid',
firestore.rules:978:                             'previousAmountReceivedByShop', 'revertedAt'
.claude\skills\bmad-checkpoint-preview\step-05-wrapup.md:14:- **Rework** — back to the drawing board (revert, revise 
the spec, try a different approach)
.claude\skills\bmad-checkpoint-preview\step-05-wrapup.md:23:- **Rework**: Ask what went wrong — was it the approach, 
the spec, or the implementation? Help the human decide on next steps (revert commit, open an issue, revise the spec, 
etc.). Help draft specific, actionable feedback tied to `path:line` locations if the change is a PR from someone else.
.claude\skills\bmad-correct-course\checklist.md:149:<action>Would reverting recently completed stories simplify 
addressing this issue?</action>
.claude\skills\bmad-correct-course\workflow.md:181:  - Potential Rollback: Revert completed work to simplify resolution
.claude\skills\bmad-quick-dev\step-04-review.md:41:   - **intent_gap** — Root cause is inside 
`<frozen-after-approval>`. Revert code changes. Loop back to the human to resolve. Once resolved, read fully and 
follow `./step-02-plan.md` to re-run steps 2–4.
.claude\skills\bmad-quick-dev\step-04-review.md:42:   - **bad_spec** — Root cause is outside 
`<frozen-after-approval>`. Before reverting code: extract KEEP instructions for positive preservation (what worked 
well and must survive re-derivation). Revert code changes. Read the `## Spec Change Log` in `{spec_file}` and strictly 
respect all logged constraints when amending the non-frozen sections that contain the root cause. Append a new 
change-log entry recording: the triggering finding, what was amended, the known-bad state avoided, and the KEEP 
instructions. Read fully and follow `./step-03-implement.md` to re-derive the code, then this step will run again.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3141:/// An asynchronous operation that can be cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3144:/// cancelled, [value] won't complete either successfully or 
with an error. If
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3149:  /// That completer is canceled when [cancel] is called.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3157:  /// When this operation is canceled, [onCancel] will be 
called and any value
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3162:  /// when the new operation is canceled, and will be called 
at most once.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3186:  /// When this operation is canceled or when it emits an 
error, the
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3187:  /// subscription will be canceled (unlike
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3206:  /// new [CancelableOperation] and the rest are cancelled. If 
the
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3207:  /// new operation is cancelled, all the [operations] are 
cancelled as
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3219:    // they're not actually cancelled by this.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3224:          if (!operation.isCanceled) operation.cancel(),
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3248:  /// The result of this operation, if not cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3250:  /// This future will not complete if the operation is 
cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3252:  /// both if the operation is cancelled and if it isn't.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3258:  /// canceled, this operation is as well.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3279:  /// it's cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3282:  /// If this operation is cancelled, the returned future 
waits for the future
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3296:  /// completes normally or as an error, or is cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3307:  /// If this operation is canceled, and no [onCancel] 
callback is provided,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3308:  /// the returned operation is canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3309:  /// If this operation is canceled, and an [onCancel] 
callback is provided,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3317:  /// If the returned operation is canceled before this 
operation completes or
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3318:  /// is canceled, the [onValue], [onError], and [onCancel] 
callbacks will not
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3320:  /// operation is canceled as well. Pass `false` if there are 
multiple
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3347:  /// completes normally or as an error, or is cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3359:  /// If this operation is canceled, and no [onCancel] 
callback is provided,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3360:  /// the returned operation is canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3361:  /// If this operation is canceled, and an [onCancel] 
callback is provided,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3370:  /// If the returned operation is canceled before this 
operation completes or
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3371:  /// is canceled, the [onValue], [onError], and [onCancel] 
callbacks will not
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3373:  /// operation is canceled as well. Pass `false` if there are 
multiple
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3384:      onCancel: propagateCancel ? _cancelIfNotCanceled : null,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3387:    // if `_completer._inner` completes before `completer` is 
cancelled
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3389:    // with the result of that call (unless cancelled in the 
meantime).
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3392:    // before `completer` is cancelled, then call `onCancel` 
(if supplied)
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3394:    // call (unless cancelled in the meantime).
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3400:    // completes before `completer` is cancelled,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3405:        if (completer.isCanceled) return;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3413:          ? completer.completeError // Is ignored if already 
cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3415:              if (completer.isCanceled) return;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3427:    if (_completer.isCanceled) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3437:  /// If this operation [isCompleted] or [isCanceled] this 
call is ignored.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3441:  Future<void>? _cancelIfNotCanceled() => isCanceled ? null : 
cancel();
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3443:  /// Whether this operation has been canceled before it 
completed.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3444:  bool get isCanceled => _completer._isCanceled;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3449:  /// or error, and this operation can no longer be cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3474:  // * Cancelled may-complete: `_cancel` called while Initial.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3480:  // * Cancelled can't-complete: `_cancel` called while 
Async-completed.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3489:  /// Set to `null` when when the operation is canceled, 
because then
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3501:  /// The callback to call if the operation is canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3519:  /// after the operation has been canceled, as long as you 
only call it once.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3520:  /// It just won't do anything after the operation is 
cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3532:  /// The [onCancel] function is called if the [operation] is 
canceled,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3546:  /// Whether the completer was canceled before the result was 
ready.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3549:  bool get _isCanceled => _inner == null;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3558:  /// [operation] may still be canceled before the result is 
available.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3561:  /// Whether the completer was canceled before the result was 
ready.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3562:  bool get isCanceled => _isCanceled;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3605:  /// completer is canceled before [result] completes, then 
[result] is also
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3606:  /// canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3613:    if (isCanceled) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3622:        ); // _inner is set to null if this.operation is 
cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3660:  /// If the operation has already completed, prior to being 
cancelled,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3662:  /// If the operation has already been cancelled, this method 
returns
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3668:  /// The completer can be cancelled until the result becomes 
available,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3707:    if (completer.isCanceled) return null;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3769:///   // stream is cancelled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3822:  /// If the underlying stream throws, the stream is 
cancelled, the exception is
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3842:  /// If the underlying stream throws, the stream is 
cancelled, the exception is
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:3845:  /// If the sub-stream returned from [readStream] is 
cancelled the remaining
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:4544:  /// This timer is canceled and overwritten every time this 
[RestartableTimer]
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:4561:  /// This restarts the timer even if it has already fired or 
has been canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5281:/// transformer that haven't already completed or been 
cancelled will emit a
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5300:  /// subscription won't be canceled until the transformed 
stream has a
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5305:  /// canceled. If that cancellation throws an error, it will 
be silently
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5362:        // underlying stream has been cancelled by [close] and 
its cancellation
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5444:  /// normal subscription, and can be paused or canceled, but 
it won't
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5447:  /// If the `stream` subscription is canceled before a source 
stream is set,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5448:  /// the source stream will be listened to and immediately 
canceled again.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5682:/// be single-subscription. In this case, if [stream] is 
paused or canceled, all
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5683:/// streams in the group will likewise be paused or canceled, 
respectively.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5688:/// be canceled. **Note that single-subscription streams in a 
broadcast group
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5690:/// streams in the group will be canceled once [stream] has no 
listeners, and
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5729:  /// * [stream]'s subscription has been cancelled (if this is 
a
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5748:  /// subscriptions will be canceled and set to null again. 
Single-subscriber
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5802:  /// canceled, [stream] will be canceled as soon as its 
added. If this returns
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5815:    } else if (_state == _StreamGroupState.canceled) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5830:  /// [stream] has been listened to, its subscription will be 
canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5836:  /// If [stream]'s subscription is canceled, this returns
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5894:  /// A callback called when [stream] is canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5898:    _state = _StreamGroupState.canceled;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:5924:  /// A callback called when [stream]'s last listener is 
canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6017:  /// The group is canceled and no more events will be fired 
ever.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6019:  /// New streams added to the group will be listened to, 
canceled, and
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6023:  static const canceled = _StreamGroupState('canceled');
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6380:  /// If the returned [CancelableOperation] is canceled, this 
queue instead
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6392:  /// /// If the operation is canceled, stops waiting for user 
input.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6409:        if (!completer.isCanceled) transaction.commit(queue);
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6422:  /// If [immediate] is `true`, the source is instead canceled
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:6568:    if (_isClosed) throw StateError('Already cancelled');
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7437:  /// If [_closed] is true, [_canceled] must be true and 
[_inAddStream] must be
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7455:      if (!_canceled) _doneCompleter.complete(value);
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7458:      if (!_canceled) _doneCompleter.completeError(error, 
stackTrace);
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7470:  /// If [_canceled] is true, [_inAddStream] must be false.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7471:  bool get _canceled => _doneCompleter.isCompleted;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7479:    if (_canceled) return;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7490:    if (_canceled) return;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7514:    if (_canceled) return Future.value();
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7537:    if (!_canceled) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7664:/// canceled*, and resumed once there's at least one branch 
that's listening and
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7665:/// unpaused. It's not canceled unless no branches are 
listening and [close] has
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7683:  /// Once a branch is canceled, it's removed from this list. 
When [_stream] is
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7744:  /// branches have been canceled, this cancels the 
subscription to the input
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7749:  /// been canceled.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7763:  /// canceled and the splitter has been closed. In that case, 
we won't use the
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7789:      // controllers were paused or because the last one was 
canceled. If it
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7818:  /// canceled, this is the only way that a controller is ever 
removed from
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:7881:/// transformed [StreamSubscription] has been canceled and 
`handleCancel()` has
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:8341:�O�X���ݠ�7�m�������!�*�0�8�>�C�M�d�n�t�����������áǡʡӡ����	��
�&�*�7�?�O�X�g�����������Ϣ٢�������!�6�F�P�a�e�n�z���������������ͣѣ������<�A�J�e�q�����������Ĥ٤��AsyncCacheT_durat
ion_cachedStreamSplitter_cachedValueFuture_staledurationephemeralfetchcallbackPreviously used to cache via 
`fetchStream`whenComplete_startStaleTimerfetchStreamPreviously used to cache via `fetch`splittertransformhandleDonesink
closesplitinvalidatecancelAsyncMemoizer_completerfuturehasRunisCompletedrunOncecomputationcompletecollectBytessource_re
sultcollectBytesCancelablesubscriptiononCancel_collectBytesbytescopycompleterlistenaddonErrorcompleteErroronDonetakeByt
escancelOnErrorCancelableOperationfromFutureoperationfromValuevaluefromSubscriptionerrorstackTraceraceoperationstoListg
rowableisEmptyMay not be emptydonecancelAll:sync-for-iteratoriteratormoveNextcurrentisCanceledthenpropagateCancel_inner
asStreamcontrollersync_canceladdErrorstreamvalueOrCancellationcancellationValue_cancelCompleterRonValuethenOperation_ca
ncelIfNotCanceledstackerror2stack2cancelForwarder_forward_cancelForwarders_isCanceled_isCompletedCancelableCompleter_on
Cancel_mayCompleteOperation already completed_completeNowcompleteOperationAlready completedinnercancelCompleter_invokeC
ancelCallbackstoReturnisFuturecancelFuturesmapaddAllresultslengthisNotEmptyfirst_CancelForwardercatchErrortest_extensio
n#0completeErrorIfPendingforwarder_extension#0|completeErrorIfPending#this_extension#0|get#completeErrorIfPendingChunke
dStreamReader_input_emptyList_buffer_offset_readingreadChunksize:streamreadStream:for-iteratorchunk_subscriptionConcurr
ent read operations are not allowed!substream><=remainingBuffer->=output+sublistconListenaddStreamChunkedStreamReaderBy
teStreamExtreadBytesChunkedStreamReaderByteStreamExt|readBytesChunkedStreamReaderByteStreamExt|get#readBytesDelegatingE
ventSink_sinktypeddataDelegatingFuture_futurevSactiontimeouttimeLimitonTimeoutDelegatingSinkDelegatingStreamcastDelegat
ingStreamConsumer_consumerconsumerDelegatingStreamSinkDelegatingStreamSubscription_sourcesourceSubscriptiononDatahandle
DatahandleErrorpauseresumeFutureresumeasFutureEfutureValueisPausedFutureGroup_pending_closed_onIdleController_valuesisC
losedisIdleonIdletaskThe FutureGroup is closed.index[]=onIdleControllerwhereTypeLazyStream_callbackStream has already 
been listened to.NullStreamSink_addingStream_checkEventAllowedCannot add to a closed sink.Cannot add to a sink while 
adding a stream.RestartableTimer_timerisActiveresettickCaptureSinkCaptureStreamTransformerbindErrorResultisValueisError
asValueasErroraddTohandleerrorHandleris neither Function(Object, StackTrace) nor Function(Object)hashCode^==otherResult
Future_resultisCompleteReleaseSinkReleaseStreamTransformer_createSinkResultcaptureStreamTransformerreleaseStreamTransfo
rmercaptureSinkTransformerreleaseSinkTransformerescapturecaptureAllelementspendingelementireleasecaptureStreamreleaseSt
reamreleaseSinkcaptureSinkflattenflattenAllvaluesValueResultSingleSubscriptionTransformerEventSinkBase_closeMemo_checkC
anAddEventonAddonCloseCannot add event after closingStreamSinkBaseStreamSink is bound to a 
streamIOSinkBaseencodingflushonFlushwriteobjectstringtoStringencodewriteAllobjectsseparatorwriteln
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:8342:writeCharCodecharCodeStreamCloser_subscriptions_controllers_clo
seFuturefuturesclearcontrollerseagerErrorisBroadcastremoveonPauseonResumeStreamCompleter_streamstreamFuturesetSourceStr
eamsetErrorsourceStream_isSourceStreamSetSource stream already set_setSourceStreamsetEmpty_setEmpty_CompleterStream_con
troller_sourceStream_ensureController_linkStreamToControllerStreamExtensionsslicesfirstOrNulllistenAndBufferStreamExten
sions|slices<sliceStreamExtensions|get#slicesStreamExtensions|get#firstOrNulleventStreamExtensions|listenAndBufferStrea
mExtensions|get#listenAndBufferStreamGroup_state_onListen_onPause_onResumebroadcast_onCancelBroadcastmergestreamsgroupf
orEachmergeBroadcastCan't add a Stream to a closed StreamGroup.putIfAbsent_listenToStreamentriesentrykeystreamsToRemove
updateAll_StreamGroupStatedormantlisteningpausedcancelednameQueueListStreamQueue_isDone_isClosed_eventsReceived_eventQu
eue_requestQueue_ensureListening_pauseeventsDispatchedhasNext_checkNotClosedhasNextRequest_addRequestlookAheadcountrequ
estnextnextRequestpeekrestskiptakestartTransactiontransactionwithTransactionqueuenewQueuecommitrejectcancelableimmediat
e_updateRequestsupdateremoveFirst_extractStreamwasPaused_addResult_closeAlready 
cancelledStreamQueueTransaction_parent_splitter_queues_committed_rejected_assertActivecontainsQueue doesn't belong to 
this transaction.A queue with pending requests can't be committed.j_donecurrentRequestThis transaction has already 
been accepted.This transaction has already been rejected._EventRequesteventsisDone_NextRequestNo elements_PeekRequest_S
kipRequest_eventsToSkip_ListRequest_list_eventsToTake_TakeRequesteventsToTake_LookAheadRequestelementAt_CancelRequest_s
treamQueue_RestRequest_HasNextRequest_TransactionRequest_eventsSentparent[]StreamSinkCompletersinkFuturesetDestinationS
inkdestinationSink_destinationSinkDestination sink already set_setDestinationSink_CompleterSink_doneCompleter_canSendDi
rectlyStreamSinkExtensionsrejectErrorsStreamSinkExtensions|transformtransformerStreamSinkExtensions|get#transformStream
SinkExtensions|rejectErrorsStreamSinkExtensions|get#rejectErrorsStreamSinkTransformerfromStreamTransformerfromHandlersH
andleDataHandleErrorHandleDoneHandlerTransformer_handleData_handleError_handleDone_HandlerSink_transformer_safeCloseInn
er_SafeCloseSink_closeSinkRejectErrorsSink_addStreamSubscription_addStreamCompleter_cancelAddStream_canceled_inAddStrea
mCannot add event after closing.Cannot add event while adding stream._addErrorCannot add stream after closing.Cannot 
add stream while adding stream.addStreamCompleterCannot close sink while adding stream.StreamTransformerWrapper_StreamT
ransformerWrapperSinkTypeSafeStreamSinkTransformerpipeStreamSplitter_closeGroupsplitFromCan't call split() on a closed 
StreamSplitter._cancelSubscription_onData_onError_onDoneevery_AsyncHandler_VoidHandler_TransformedSubscription_handleCa
ncel_handlePause_handleResume_cancelMemoizer__subscriptionTransformerhandleCancelhandlePausehandleResumeStreamZip_strea
mssubscriptionsdataCounthandleErrorCancelSubscriptionStream_CancelOnErrorSubscriptionWrapperTypeSafeStreamSubscription_
TypeSafeStreamTransformertypedStreamTransformerFeature will be removedUse StreamController<T>(sync: 
true)..stream.cast<S>().pipe(sink)Use future.then((v) => v as T) instead.Use stream.cast insteadUse Stream.cast 
insteadWill be removed in the next major releaseWill be removed in future versionUse Stream.cast after binding a 
transformer insteadpackage:async/async.dartpackage:async/src/async_cache.dart@fields@getters@setters@methods@constructo
rspackage:async/src/async_memoizer.dartpackage:async/src/byte_collector.dartpackage:async/src/cancelable_operation.dart
@factoriespackage:async/src/chunked_stream_reader.dartpackage:async/src/delegate/event_sink.dartpackage:async/src/deleg
ate/future.dartpackage:async/src/delegate/sink.dartpackage:async/src/delegate/stream.dartpackage:async/src/delegate/str
eam_consumer.dartpackage:async/src/delegate/stream_sink.dartpackage:async/src/delegate/stream_subscription.dartpackage:
async/src/future_group.dartpackage:async/src/lazy_stream.dartpackage:async/src/null_stream_sink.dartpackage:async/src/r
estartable_timer.dartpackage:async/src/result/capture_sink.dartpackage:async/src/result/capture_transformer.dartpackage
:async/src/result/error.dartpackage:async/src/result/future.dartpackage:async/src/result/release_sink.dartpackage:async
/src/result/release_transformer.dartpackage:async/src/result/result.dartpackage:async/src/result/value.dartpackage:asyn
c/src/single_subscription_transformer.dartpackage:async/src/sink_base.dartpackage:async/src/stream_closer.dartpackage:a
sync/src/stream_completer.dartpackage:async/src/stream_extensions.dartpackage:async/src/stream_group.dartpackage:async/
src/stream_queue.dartpackage:async/src/stream_sink_completer.dartpackage:async/src/stream_sink_extensions.dartpackage:a
sync/src/stream_sink_transformer.dartpackage:async/src/stream_sink_transformer/handler_transformer.dart@typedefspackage
:async/src/stream_sink_transformer/reject_errors.dartpackage:async/src/stream_sink_transformer/stream_transformer_wrapp
er.dartpackage:async/src/stream_sink_transformer/typed.dartpackage:async/src/stream_splitter.dartpackage:async/src/stre
am_subscription_transformer.dartpackage:async/src/stream_zip.dartpackage:async/src/subscription_stream.dartpackage:asyn
c/src/typed/stream_subscription.dartpackage:async/src/typed_stream_transformer.dartdart:asyncdart:coreObjectDurationFut
ureTimerStateErrorFutureExtensions|ignoreDeprecatedStream_StreamHandlerTransformerEventSinkStreamTransformerCompleterbo
oldart:typed_dataListintUint8ListStreamSubscriptiondart:_internalBytesBuilderStackTraceFunctionIterableArgumentErrorwai
t_GrowableListIteratorStreamControlleridenticaldart:collectionNullableIterableExtensions|get#nonNullsnum_literal1Stream
Iterator_StreamIterator_asyncStarMoveNextHelperRangeErrorcheckNotNegativesublistViewSinkStreamViewStreamConsumerStreamS
inknotNullStreamTransformerBaseeventTransformedAsyncErrordefaultStackTracefromTypeErrordart:convertpackage:meta/meta.da
rtEncodingUtf8CodecStringCodecfromCharCodeSetdart:_compact_hash_SetscheduleMicrotaskrangeMapMapEntryofpackage:collectio
n/collection.dartpackage:collection/src/queue_list.dartQueueListQueue_QueueList&Object&ListMixin_EmptyStreamFutureExten
sions|onErrorgenerate_StreamSubscriptionTransformer_Listmessage_Override_VisibleForOverriding_allowMalformed_Sealedvm.c
all-site-attributes.metadata    y? sV tM u �� �� � �)         �  j  	V  �  7�  F
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:10203:      _updateDisplay(cancelled: true);
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:10217:      bool cancelled = false,
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:10221:    if (isFinal || cancelled) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:10225:    if (isFinal || cancelled) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:10404:���"�4�8�A�H�O�R�V�]�c�n�{����ioAnsiuseAnsiterminalSupportsA
nsisupportsAnsiEscapescyan_code[36mgreen[32mmagenta[35mred[31myellow[33mblue[34mgray[1;30mnoColor[39mnone[0mbo
ld[1mreversed[7mbackspacebullet•-emphasizedmessagesubtleerroransiCodeLoggerstandardansiverboselogTimeisVerbosestderr
stdouttracewritewriteCharCodecharCodeprogressflushProgress_stopwatchstartelapsedfinishshowTimingcancelStandardLogger_cu
rrentProgress_cancelProgresswritelnSimpleProgresslogger...AnsiProgresskAnimationItems_timert_updateDisplaycancelledisFi
nal...  padRightisActivechar[]tick%lengthisEmpty 
timeinMilliseconds/toStringAsFixedsVerboseLogger_createPrefixsecondselapsedMillisecondsminutes~/*buf>m 
padLeft0[toString] pathEnvironmentNotFoundExceptionentryNameEnvironment variable '' is not 
defined!sdkPathgetSdkPathapplicationConfigHomeproductName_configHomeAPPDATAHOMELibraryApplication 
SupportxdgConfigHomeXDG_CONFIG_HOME.config_requireEnvname_envterminalThis method will be removed in the future\|Use 
'sdkPath' insteadenvironmentOverridespackage:cli_util/cli_logging.dart@fields@getters@methods@constructors@factories@se
tterspackage:cli_util/cli_util.dartdart:asyncdart:iodart:coreObjectboolStdoutstdioTypeStdioType==StringintDeprecatedSto
pwatchDuration_StdSinkprintListTimerperiodicnumdoubleStringBufferpackage:path/path.dartExceptiondirnamePlatformresolved
ExecutablejoinisWindowsisMacOSisLinuxMapZonecurrentSymbolenvironment_microseconds_Override_duration  !!  O�  P  PQ  S�
  S�  S�  Z`         �  !!     Z�����   |05589740ef      ��  �F   �b ��  �� ��  �� �  �� �,  �
# �T  �B ��  �^ �2  �~ �7  �� �<  �� �F  �� ��  � ��  �% �>  �G ��  �e �&  �� �F  �� �W  �� ��  G�Ƃ+���
�-������ۄ�E�.������3�8�S���������������������=�΃<����g�~��[�X�?����'�G�������t�o��
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:30778:export 'src/common/exception.dart' show CancelledException, 
MelosException;
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:34427:      final canceled = <String>[];
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:34445:        canceled.add(package.name);
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:34448:      if (canceled.isNotEmpty) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:34449:        final canceledLogger = resultLogger
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:34450:            .child('$canceledLabel (in ${canceled.length} 
packages)');
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:34451:        for (final packageName in canceled) {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:34452:          canceledLogger.child(
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:35077:      if (!shouldContinue) throw CancelledException();
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:35941:      logger.error('Operation was canceled.', label: false);
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:36986:class CancelledException implements MelosException {
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:36989:    return 'CancelledException: Operation was canceled.';
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:40172:          'revert',
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:40763:final canceledLabel = errorLabelColor(labelStyle('CANCELED'));
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:43716:� �� �#� �=� �Y� �_� �f� �k� �r� �x� �}� ҄� ҕ� Қ� Ҡ� Ҫ� ұ� ҹ�
 ��� ��� ��� �� �� �&� �1� �<� �q� Ӓ� Ӻ� ��� ��� ��� �� �� � � �$� �C� �e� �}� ԉ� Ԝ� Ԧ� Բ� ��� ��� ��� ��� �� �� 
�!� �*� �9� �>� �H� �N� �W� �^� �j� �|� Յ� Ք� ՚� ՠ� ը� ��BootstrapCommandConfigsCleanCommandConfigsVersionCommandConfig
sBootstrapExceptionListOutputKindMelosNoPackageFoundScriptExceptionNoScriptExceptionPackageNotFoundExceptionScriptExcep
tionScriptNotFoundExceptionChangelogChangelogStringBufferExtensionMarkdownStringBufferExtensionCancelledExceptionMelosE
xceptionIOExceptionMelosConfigExceptionManualVersionChangeSemverReleaseTypeGlobalOptionsMelosLoggerToMelosLoggerExtensi
onInvalidPackageFiltersExceptionPackagePackageFiltersPackageMapPackageTypeExecOptionsScriptScriptsIdeWorkspaceMelosWork
spaceIDEConfigsIntelliJConfigMelosWorkspaceConfigemptyrunPubGetInParallelrunPubGetOfflineenforceLockfileenvironmentdepe
ndenciesdevDependenciesdependencyOverridePathshooksfromYamlyamlworkspacePathkeymappathcommand/bootstrapbootstrapConstra
ints[]=namebootstrapaddAlllenientisRequiredassertItemIsAindexvaluehooksMapisEmptyoverridecurrentDirectoryPathtoListgrow
abletoJsondev_dependenciesisNotEmptytoString==otherruntimeTypeequalshashCode^hashBootstrapCommandConfigs(
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:43752:errorversionChange_parseManualVersionChangemanualVersionsgitTa
ggitCommitupdateChangelogupdateDependentsVersionsasPrereleaseasStableReleasedependentPreidshowPrivatePackagesversionPri
vatePackagesmanualVersionArgs_parseManualVersionsargumenttrimbuildsemverReleaseTypereleaseType_#wc0#formalversion "" 
is not a valid package version.:sync-for-iteratoriteratormoveNextcurrentpartssplit:packageVersionsTemplateVardefaultCom
mitMessageversioninganalyze.dartbootstrap.dartclean.dartexec.dartformat.dartinit.dartlist.dartpublish.dartrun.dartversi
on.dartCommandWithLifecyclevalues#index#name_enumToStringCommandWithLifecycle._name_MeloscreateWorkspacefilterWithEnvco
ntainsKeyfilteredPackagesScopeFromEnv,copyWithvalidate_runLifecycleworkspacepreScriptprepostScriptpost_runLifecycleScri
ptnewLinemelos  [withDollarSignchildjoinprefixstderrexitCode_runScriptcommand//hooks/_AnalyzeMixinfilteredPackages_anal
yzeForAllPackagesfailurespoolanalyzeArgsString_getAnalyzeArgspackageuseGroupBufferdartPackageCountwhereisFlutterPackage
flutterPackageCountmelos analyze> (in  
packages)replaceFirstdartforEachhorizontalLinebgBlackitalicpackageExitCode_analyzeForPackage: 
onErrordrainflushGroupBufferIfNeedresultLoggerfailuresLogger(dependency failed)with exit code 
)options_getOptionsArgssdkTool--fatal-infos--fatal-warnings--no-fatal-warnings--concurrency analyzeArgschildProcessPath
workingDirectory_BootstrapMixinbootstrapCommandConfigrunOffline#hasLockFile#initializerpubspec.lockexistsSynchasLockFil
eenforceLockfileConfigValueshouldEnforceLockfilepubCommandForLogginguseFlutterisFlutterWorkspaceget--no-example--offlin
e--enforce-lockfilemelos bootstrapNote: this may take a while in large workspaces such as this one.Updating common 
dependencies in workspace packages..._setSharedDependenciesForPackage> Running "" in workspace 
packages..._linkPackagesWithPubspecOverridesexception_logBootstrapExceptionideintelliJenabledGenerating IntelliJ IDE 
files...cleanIntelliJgenerate ->  packages bootstrappedisExampleenclosingPackagebootstrappedPackages_generatePubspecOve
rridesexampleexamplePackage_runPubGetForPackage_logBootstrapSuccessparallelismallTransitiveDependenciesallTransitiveDep
endenciesInWorkspacemelosDependencyOverridesallPackagesotherPackagedependencyOverridePackagesdependencyOverridepubspecd
ependencyOverridespubspecOverridesFilepubspecOverridesContentsupdatedPubspecOverridesContentsprocesspackagePrefix[blue]
: logLineTolinestdouttimeoutFailed to install.packagePubspecFilepackagePubspecContentspubspecEditorupdatedEnvironment_u
pdateEnvironmentworkspaceEnvironmentpackageEnvironmentupdatedDependenciesCount_updateDependenciesworkspaceDependenciesp
ackageDependenciespubspecKeyupdatedDevDependenciesCounteditsUpdated environmentUpdated  dependencies dev_dependenciesdi
dUpdatesdkcollectionStyleentriesdependenciesToUpdatepathRelativeToWorkspaceprocessStdOutStringWaiting for another 
flutter command to release the startup 
lockprocessStdErrStringlineWithWorkspacePackagesHighlightedworkspacePackageyellowBright- BootstrapException:  at 
_CleanMixinCleaning workspace..._cleanPackagepathsToClean.dart_toolgeneratedPubFilePathpubspec_overrides.yamlcontentsup
datedContentsrunConfigurationsDirmelosXmlGlob:streamlistFileSystemfollowLinksroot:for-iteratormelosXmlFile_subscription
cancel_ExecMixin_execForAllPackagesadditionalEnvironment_execForPackageprefixLogsexampleParentPackagePath/..examplePare
ntPubspecPath/pubspec.yamlexampleParentPackageremoveincludeParentEnvironmentsortedPackageshasImpactfulCyclescalculatedC
oncurrencyexecArgsStringmelos execpackageResultsoperationdependenciesResultsallDependenciesInWorkspacefuturedependencyF
ailedanycompletevalueOrCancellationcanceledpackageResultisCompletedcanceledLogger (due to failFast)_FormatMixin_formatF
orAllPackagesformatConfigeffectiveSetExitIfChangedeffectiveLineLengthformatArgs--set-exit-if-changed--output 
--line-length formatArgsStringmelos format_formatForPackage_InitMixinqualifiedWorkspaceNameisCurrentDirdirDirectory  
already existscreateSyncrecursiveappsdartVersionmelosYamlapps/*packages/*pubspecYaml>= 
<major.0.0melosFilemelos.yamlpubspecFilepubspec.yamlwriteAsStringSyncencodingflushmodeInitialized Melos workspace in .
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:43758:magentaBright_logNewVersionTableelementtraceyellowcommitLogger
childWithoutMessagechildIndentationOperation was 
canceled._performPackageUpdatespreCommit_gitStageChanges_gitCommitChanges_gitTagChangesVersioning successful. Ensure 
you push your git changes and tags (if applicable) via git push --follow-tagsrepositoryRepository does not support 
releases urlspendingPackageReleasesreleaseUrlForUpdate, Make sure you create a release for each new package 
version:_setPubspecVersionForPackagereplaceAllMappedmatchFailed to update a pubspec.yaml version to  for package . You 
should probably report this issue with a copy of your pubspec.yaml file._setDependencyVersionForDependentPackagedepende
ncyNamecurrentVersionConstrainthasExactVersionConstraint_setDependencyVersionForPackage.nullsafety.nextMajorFromCurrent
VersionminincludeMinmaxdependencyVersiondependencyReferencedevDependencyReferenceSkipping updating dependency  - the 
version is a Map definition and is most likely a dependency that is importing from a path or git remote.Skipping 
updating dev dependency isGitReferenceFailed to update dependency  version to you should probably report this issue 
with a copy of your Current VersionUpdated VersionUpdate ReasonpendingUpdatereasonnextVersionmanual 
versioningsemverTypesubstringupdated with changesdependency constraints changeddependency was updatedgraduate to stable
pendingPackageUpdatedevDependentsInWorkspace_writeAggregateChangelogtodaydateSlugyearmonthpadLeftdayapplyFiltersversion
ableCommitsparsedMessagewhereTypemarkdownpublishedPackagesMessage@resolvedCommitMessagerenderStringCHANGELOG.mdPackageN
otFoundException: The package _Melos&_Melos&_CleanMixin_Melos&_Melos&_CleanMixin&_BootstrapMixin_Melos&_Melos&_CleanMix
in&_BootstrapMixin&_ListMixin_Melos&_Melos&_CleanMixin&_BootstrapMixin&_ListMixin&_RunMixin_Melos&_Melos&_CleanMixin&_B
ootstrapMixin&_ListMixin&_RunMixin&_ExecMixin_Melos&_Melos&_CleanMixin&_BootstrapMixin&_ListMixin&_RunMixin&_ExecMixin&
_VersionMixin_Melos&_Melos&_CleanMixin&_BootstrapMixin&_ListMixin&_RunMixin&_ExecMixin&_VersionMixin&_PublishMixin_Melo
s&_Melos&_CleanMixin&_BootstrapMixin&_ListMixin&_RunMixin&_ExecMixin&_VersionMixin&_PublishMixin&_AnalyzeMixin_Melos&_M
elos&_CleanMixin&_BootstrapMixin&_ListMixin&_RunMixin&_ExecMixin&_VersionMixin&_PublishMixin&_AnalyzeMixin&_FormatMixin
_Melos&_Melos&_CleanMixin&_BootstrapMixin&_ListMixin&_RunMixin&_ExecMixin&_VersionMixin&_PublishMixin&_AnalyzeMixin&_Fo
rmatMixin&_InitMixin_ResolveLifecycleHookslifecycleHooksFor_managedDependencyOverridesMarker_managedDependencyOverrides
RegexmultiLinemergeMelosPubspecOverridespubspecOverridesContentpubspecOverridesEditorpubspecOverridesparseAtorElsecurre
ntManagedDependencyOverridesfirstMatchnewManagedDependencyOverridescurrentRefnewRefdependency_overridesresultsetOfManag
edDependenciesChangedhasMatch# replaceFirstMapped{}endsWith_ResolveLifecycleHooks|lifecycleHooksFor#this_ResolveLifecyc
leHooks|get#lifecycleHooksForAggregateChangelognewEntryTitle_changelogFileHeader# Change Log
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:43760:_packageVersionTitle`` - `v_packageVersionMarkdownAnchor[^a-zA
-Z_0-9-]bodydependencyOnlyPackagesgraduatedPackagespackagesWithBreakingChangeshasBreakingChangespackagesWithOtherChange
s## ### Changes---Packages with breaking changes: - There are no breaking changes in this release.uriPackages with 
other changes: - There are no other changes in this release.Packages with dependency updates only:allChanges#### 
absolutePathreadIdentical changelog content for  already exists, skipping. v already exists, skipping.MelosChangelogwri
teBoldwritePunctuatedwriteLinkwritePackageChangelogwritePackageUpdateChangesDateTimeExtensiontoFormattedString_extensio
n#3withIssueLinks_issueLinkRegexp#(\d+)MarkdownStringBufferExtension|writeBoldstring**MarkdownStringBufferExtension|get
#writeBoldMarkdownStringBufferExtension|writePunctuatedshouldPunctuate[\.\?\!]$MarkdownStringBufferExtension|get#writeP
unctuatedMarkdownStringBufferExtension|writeLinkMarkdownStringBufferExtension|get#writeLinkChangelogStringBufferExtensi
on|writePackageChangelognow - Update a dependency to the latest release.> Note: This release has breaking changes.Chang
elogStringBufferExtension|get#writePackageChangelogChangelogStringBufferExtension|writePackageUpdateChangesprocessCommi
tHeaderheaderisBreakingChangeBREAKINGtoUpperCasescopesshortCommitIdidcommitUrl (shouldWriteBodyChangelogStringBufferExt
ension|get#writePackageUpdateChanges_filteredAndSortedCommitssortcompareTo_extension#3|withIssueLinksissueUrl](_extensi
on#3|get#withIssueLinksDateTimeExtension|toFormattedStringtoIso8601StringDateTimeExtension|get#toFormattedStringEnviron
mentVariableKeymelosRootPathmelosPackageNamemelosPackageVersionmelosPackagePathmelosParentPackageNamemelosParentPackage
VersionmelosParentPackagePathmelosPublishDryRunmelosScriptmelosTestmelosPackagesmelosSdkPathmelosTerminalWidthallMelosK
eysCancelledException: Operation was 
canceled.RestrictedBranchExceptionallowedBranchcurrentBranchRestrictedBranchException: This command is configured in 
melos.yaml to only be allowed to run on the "" but the current branch is "DependencyExtensionPathDependencyExtensionHos
tedDependencyExtension_inlineVersionGitDependencyExtension_inlineUrlSdkDependencyExtensionDependencyMapExtensionDepende
ncyExtension|get#versionConstraintDependencyExtension|toJsonselfDependencyExtension|get#toJsonPathDependencyExtension|t
oJsonPathDependencyExtension|get#toJsonHostedDependencyExtension|toJsonhostedurlHostedDependencyExtension|get#toJsonHos
tedDependencyExtension|get#_inlineVersionGitDependencyExtension|toJsongitGitDependencyExtension|get#toJsonGitDependency
Extension|get#_inlineUrlSdkDependencyExtension|toJsonSdkDependencyExtension|get#toJsonDependencyMapExtension|toJsonDepe
ndencyMapExtension|get#toJsonEnvironmentEnvironmentExtensionSdkConstraintExtensionsdkConstraintEnvironmentExtension|toJ
sonEnvironmentExtension|get#toJsonSdkConstraintExtension|get#sdkConstraintTagReleaseTypestableTagReleaseType._gitVersio
nRangeShortHandRegExp^.+\.{2,3}.+$gitTagFilterPatterntagReleaseType*-.*gitTagForPackageVersionpackageVersiongitReleaseT
itleForPackageVersiongitExecuteCommandthrowOnExitCodeError[GIT] Executing command `` in directory 
`processResultstdoutEncodingstderrEncodingMelos: Failed executing a git command: gitTagsForPackagefilterPattern-l--sort
=-creatordategitTagExistsgitTagCreatecommitId-a-mgitLatestTagForPackage0.0.0currentVersionTag[GIT] Found a git tag for 
the latest  version tagsgitFetchTagspull--tagsgitAddfilePatterngitCommitsForPackagerevisionRange[GIT] Getting commits 
for package  for revision range --no-pager--pretty=format:%H|||%aN <%aE>|||%ai|||%B||||--rawCommits||||
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:43783:_promptWithTerminalrunPromptpromptInputpromptBoolpromptChoicep
romptisCICICONTINUOUS_INTEGRATIONBUILD_NUMBERRUN_IDprintablePathprettyUrinormalize[/\\]+pathEnvVarSeparatoraddToPathEnv
VarcurrentPathprependgetMelosRootmelosPackageFileUritoFilePathwindows/../..melosYamlPathForDirectorymelosStatePathForDi
rectory.melosmelosOverridesYamlPathForDirectorymelos_overrides.yamlpubspecPathForDirectorypubspecOverridesPathForDirect
ory\\listAsPaddedTablemaxColumnSizesrowstriprowBuffercolWidthcellWidthpaddingYamlUtils|toPlainObjectnodenodesUnsupporte
d YAML node type encountered: YamlUtils|get#toPlainObjectmergeMapoverlayoverlayValuebaseValuetext]8;;]8;;isWorkspac
eDirectorystartCommandRaw/C-crunningPidsstartCommandonlyOutputOnErrorprocessedCommandpidstdoutStreamstderrStreampluginP
refixTransformerhandleDatasinktransformdecoderencoderprocessStdoutprocessStderrprocessStdoutCompleterprocessStderrCompl
eterlogWithoutNewLine_scriptArgumentFormatterstartsWithMELOS_$isPubSubcommandpubsortPackagesForPublishingpackageNamesor
deredexpandcomponentfindCyclicDependenciesInWorkspaceExpected a cycle to be found.pubCommandExecArgsStreamUtils|paralle
lpendingdoneclearStreamUtils|get#parallelUtf8StreamUtils|toStringAndLogAfterTimeoutbufferedLinesstopwatchstartelapsedUt
f8StreamUtils|get#toStringAndLogAfterTimeoutprettyEncodeJsonOptionalArgResults|optionalwasParsedOptionalArgResults|get#
optionalremoveTrailingSlashvalidationmissingKeyis required but missinginvalidTypeexpectedTypeis expected to be a  but 
got _descriptorThe property The index melos.yaml: 
assertIsAassertKeyIsAassertListOrStringitemassertListIsAcollectionThe  list is empty but at least one value was expecte
d.elementAtassertMapIsAassertKeyassertValueSemverReleaseType._implincrementBySemverReleaseTypeincrementBuildNumberConve
ntionalCommitVersioningExtensionisVersionableCommitConventionalCommitVersioningExtension|get#isVersionableCommitdocsfea
tfixbugperfrefactorrevertConventionalCommitVersioningExtension|get#semverReleaseTypeisFeatureisValidVersionnextStableVe
rsionnextBreakingnextMinornextPatchcurrentBuildnextPrereleaseVersioncurrentPreunary-nextPreidIntnextPreidName.0requeste
dPreidOrDefaultdevshouldGraduateshouldMakePreReleasepreReleaseComponentspreReleaseComponentUnexpected prerelease 
component in version Expected a , at index nullsafetyUnsupported prerelease format in version Expected a "nullsafety" 
preid, but got Expected 2 or 4 prerelease components, but got 
nextMajorStable1.0.nullsafety.0baseVersionnextPreMajornextPreMinornextPrePatchIncrementing the version  with the 
following options (graduate: , preid: , prerelease: releaseType: ) is not supported by Melos, please raise an issue on 
GitHub if this is unexpected behaviour.nextBuildNumberbuildNumberCannot increment build number for version 
GlobalOptions(
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:43790:  preCommit: _logger_indentation_childIndentation_groupBufferi
ndentation_stdoutGroup_writeGroupsuccessMarkerfailureMarkercompletermodifiedMessage_processMessageBasedOnMarkers_logMes
sagelabelColormessageColor_stderrGroupisFirstLineprefixedLineprevious#0#2#0#2#isSet_GroupBufferMessage_GroupBufferStdou
tMessage_GroupBufferStderrMessage_GroupBufferWriteMessage_DelegateLoggeransiisVerbosewriteCharCodecharCode_MelosLogger&
Object&_DelegateLoggertoMelosLoggercommandColorcommandLabelColorsuccessMessageColorsuccessLableColorgreenBrightwarningM
essageColorwarningLabelColorerrorMessageColorerrorLabelColorredBrighthintMessageColorhintLabelColordryRunWarningMessage
ColormagentadryRunWarningLabelColorcommandStylesuccessStylelabelStylesuccessLabelSUCCESSwarningLabelWARNINGerrorLabelER
RORfailedLabelFAILEDcanceledLabelCANCELEDhintLabelHINTrunningLabelRUNNINGcheckLabel✓targetStylepackagePathStylepackageN
ameStyleerrorPackageNameStyleToMelosLoggerExtension|toMelosLoggerToMelosLoggerExtension|get#toMelosLoggerdartPackageflu
tterPackageflutterPluginflutterAppPackageType.categorynoPrivateOptionKeyexcludePrivatePackagesTmpprivateOptionKeyinclud
ePrivatePackagesTmpCannot specify both "" and " at the same time in "createPackageGlobPackageFilters(
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:48110:    // be cancelled by adding a '..'.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:50347:  /// This timer is canceled as long as the pool is below the 
resource limit.
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:50388:      // Start the timer canceled since we only want to start 
counting down once
.dart_tool\pub\bin\melos\melos.dart-3.8.1.snapshot:50449:  /// returned [Stream] is listened to until it is completed 
or canceled.
.serena\cache\dart\document_symbols.pkl:25:        ],��      ),��    );��  }�h?�<  Widget _buildHeader(Project 
project, AppStrings strings) {��V    // CR #6: correct state labels — paid ≠ pending payment, cancelled ≠ action.��/   
 final stateLabel = switch (project.state) {��$      ProjectState.draft => 'Draft',��<      ProjectState.negotiating 
=> strings.filterNegotiating,��8      ProjectState.committed => strings.filterCommitted,��"      ProjectState.paid => 
'Paid',��:      ProjectState.delivering => strings.filterDelivering,��H      ProjectState.awaitingVerification => 
strings.filterPendingPayment,��2      ProjectState.closed => strings.filterClosed,��,      ProjectState.cancelled => 
'Cancelled',��    };�h?�    return Container(��5      padding: const EdgeInsets.all(YugmaSpacing.s4),��       
decoration: BoxDecoration(��#        color: YugmaColors.surface,��<        borderRadius: 
BorderRadius.circular(YugmaRadius.lg),��%        boxShadow: YugmaShadows.card,��      ),��      child: Row(��       
 children: [��          Expanded(��            child: Column(��;              crossAxisAlignment: 
CrossAxisAlignment.start,��              children: [��                Text(��9                  
'₹${formatInr(project.totalAmount)}',��#                  style: TextStyle(��0                    fontFamily: 
YugmaFonts.mono,��5                    fontSize: YugmaTypeScale.display,��0                    fontWeight: 
FontWeight.w700,��3                    color: YugmaColors.textPrimary,��                  ),��                ),��8  
              const SizedBox(height: YugmaSpacing.s1),��                Text(��6                  
'${project.lineItems.length} items',��#                  style: TextStyle(��2                    fontFamily: 
YugmaFonts.enBody,��5                    fontSize: YugmaTypeScale.caption,��5                    color: 
YugmaColors.textSecondary,��                  ),��                ),��              ],��            ),��          
),��          Container(��0            padding: const EdgeInsets.symmetric(��*              horizontal: 
YugmaSpacing.s3,��(              vertical: YugmaSpacing.s1,��            ),��&            decoration: 
BoxDecoration(��@              color: YugmaColors.accent.withValues(alpha: 0.15),��B              borderRadius: 
BorderRadius.circular(YugmaRadius.sm),��            ),��            child: Text(��              stateLabel,��      
        style: TextStyle(��0                fontFamily: YugmaFonts.devaBody,��1                fontSize: 
YugmaTypeScale.caption,��,                fontWeight: FontWeight.w600,��*                color: YugmaColors.accent,�� 
             ),��            ),��          ),��
.serena\cache\dart\document_symbols.pkl:59:  delivering,��	  closed,�hNh?�./// Provider for the current filter 
selection.��;final projectFilterProvider = StateProvider<ProjectFilter>(��  (ref) => ProjectFilter.all,��);�h?�K/// 
Provider for the active projects stream, filtered by current selection.��Dfinal activeProjectsProvider = 
StreamProvider<List<Project>>((ref) {��2  final filter = ref.watch(projectFilterProvider);��/  final firestore = 
FirebaseFirestore.instance;��9  final shopId = ref.read(shopIdProviderProvider).shopId;�h?�  var query = firestore�� 
     .collection('shops')��      .doc(shopId)��      .collection('projects')��-      .orderBy('updatedAt', 
descending: true)��      .limit(20);�h?�  // Apply state filter.��  switch (filter) {��    case 
ProjectFilter.all:��M      // Exclude drafts and cancelled — shopkeeper only sees active orders.��-      query = 
query.where('state', whereIn: [��        'committed',��        'paid',��        'delivering',��         
'awaiting_verification',��        'closed',��	      ]);��!    case ProjectFilter.committed:��;      query = 
query.where('state', isEqualTo: 'committed');��&    case ProjectFilter.pendingPayment:��-      query = 
query.where('state', whereIn: [��        'committed',��         'awaiting_verification',��	      ]);��"    case 
ProjectFilter.delivering:��<      query = query.where('state', isEqualTo: 'delivering');��    case 
ProjectFilter.closed:��8      query = query.where('state', isEqualTo: 'closed');��  }�h?�+  return 
query.snapshots().map((snapshot) {��$    return snapshot.docs.map((doc) {��      final raw = doc.data();��0      
return Project.fromJson(<String, dynamic>{��        ...raw,��        'projectId': doc.id,��K        // SD005 fix: 
normalize Timestamps to avoid Freezed fromJson crash.��;        'createdAt': _normalizeTimestamp(raw['createdAt']),��; 
       'updatedAt': _normalizeTimestamp(raw['updatedAt']),��?        'committedAt': 
_normalizeTimestamp(raw['committedAt']),��5        'paidAt': _normalizeTimestamp(raw['paidAt']),��?        
'cancelledAt': _normalizeTimestamp(raw['cancelledAt']),��?        'deliveredAt': 
_normalizeTimestamp(raw['deliveredAt']),��	      });��    }).toList();��  });��});�h?�'/// Provider for the search 
query text.��2final searchQueryProvider = StateProvider<String>(��  (ref) => '',��);�h?�J/// Filtered projects — 
applies client-side search over active projects.��///��G/// Matches against customerDisplayName, customerPhone, or 
totalAmount.��0/// Empty query returns all projects unfiltered.��Lfinal filteredProjectsProvider = 
Provider<AsyncValue<List<Project>>>((ref) {��D  final query = ref.watch(searchQueryProvider).trim().toLowerCase();��:  
final projectsAsync = ref.watch(activeProjectsProvider);�h?�*  if (query.isEmpty) return projectsAsync;�h?�,  return 
projectsAsync.whenData((projects) {��    return projects.where((p) {��?      final name = (p.customerDisplayName ?? 
'').toLowerCase();��:      final phone = (p.customerPhone ?? '').toLowerCase();��.      final amount = 
p.totalAmount.toString();��$      return name.contains(query) ||��"          phone.contains(query) ||��!          
amount.contains(query);��    }).toList();��  
});��});�h?ehtKhuK hvKhwKubhxjU  hy]�u}�(�children�]�(}�(j`  �jc  K
.serena\cache\dart\document_symbols.pkl:692:        ],��      ),��    );��  }�h?�   _MonthMetrics 
_computeMetrics(��    List<Project> projects,��    DateTime monthStart,��    DateTime monthEnd,��  ) {��.    final 
monthProjects = projects.where((p) {��0      final date = p.committedAt ?? p.createdAt;��(      return 
date.isAfter(monthStart) &&��?          date.isBefore(monthEnd.add(const Duration(days: 1)));��    }).toList();�h?�(  
  final committedCount = monthProjects��        .where((p) =>��,            p.state != ProjectState.draft &&��.       
     p.state != ProjectState.cancelled)��        .length;�h?�!    final revenue = monthProjects��        .where((p) 
=>��K            p.state == ProjectState.paid || p.state == ProjectState.closed)��7        .fold<int>(0, (sum, p) => 
sum + p.totalAmount);�h?�    final openOrders = projects��        .where((p) =>��,            p.state != 
ProjectState.draft &&��-            p.state != ProjectState.closed &&��.            p.state != 
ProjectState.cancelled)��        .length;�h?�O    // Udhaar total — use unpaid balance (totalAmount - 
amountReceivedByShop)��N    // as a conservative estimate. TODO: read runningBalance from udhaarLedger��E    // 
collection for exact figures once ledger stream is wired here.��$    final openUdhaarTotal = projects��Q        
.where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)��R        .fold<int>(0, (sum, p) => sum + 
(p.totalAmount - p.amountReceivedByShop));�h?�N    // New customers — those whose first-ever order falls within this 
month.��7    final allCustomerFirstDates = <String, DateTime>{};��    for (final p in projects) {��0      final date 
= p.committedAt ?? p.createdAt;��       final uid = p.customerUid;��4      if (!allCustomerFirstDates.containsKey(uid) 
||��7          date.isBefore(allCustomerFirstDates[uid]!)) {��*        allCustomerFirstDates[uid] = date;��      }�� 
   }��9    final uniqueCustomers = allCustomerFirstDates.entries��        .where((e) =>��*            
e.value.isAfter(monthStart) &&��D            e.value.isBefore(monthEnd.add(const Duration(days: 1))))��        
.length;�h?�    return _MonthMetrics(��%      committedCount: committedCount,��      revenue: revenue,��      
openOrders: openOrders,��'      openUdhaarTotal: openUdhaarTotal,��$      newCustomers: uniqueCustomers,��    );��  
}�h?�D  List<int> _last7DaysOrders(List<Project> projects, DateTime now) {��    final result = <int>[];��"    for 
(var i = 6; i >= 0; i--) {��=      final day = DateTime(now.year, now.month, now.day - i);��7      final nextDay = 
day.add(const Duration(days: 1));��(      final count = projects.where((p) {��2        final date = p.committedAt ?? 
p.createdAt;��;        return date.isAfter(day) && date.isBefore(nextDay);��      }).length;��      
result.add(count);��    }��    return result;��  }�hNh?�(/// Single metric tile with delta arrow.��+class 
_MetricTile extends StatelessWidget {��  const _MetricTile({��    required this.label,��    required this.value,�� 
   required this.delta,��    this.isRupee = false,��    this.onTap,��  });�h?�  final String label;��  final int 
value;��  final int delta;��  final bool isRupee;��  final VoidCallback? onTap;�h?�  @override��&  Widget 
build(BuildContext context) {��%    final theme = context.yugmaTheme;��G    final displayValue = isRupee ? 
'₹${formatInr(value)}' : '$value';��     final deltaColor = delta > 0��        ? theme.shopPrimary��        : delta 
< 0��            ? theme.shopCommit��"            : theme.shopTextMuted;��    final deltaIcon = delta > 0��        
? Icons.arrow_upward��        : delta < 0��"            ? Icons.arrow_downward��            : null;�h?�    return 
InkWell(��      onTap: onTap,��:      borderRadius: BorderRadius.circular(YugmaRadius.lg),��      child: 
Container(��7        padding: const EdgeInsets.all(YugmaSpacing.s4),��"        decoration: BoxDecoration(��#          
color: theme.shopSurface,��>          borderRadius: BorderRadius.circular(YugmaRadius.lg),��'          boxShadow: 
YugmaShadows.card,��
.serena\cache\dart\document_symbols.pkl:893:        ],��      ),��    );��  }�h?�?  /// Capture a photo using the 
device camera via image_picker.��&  Future<void> _capturePhoto() async {��!    final picker = ImagePicker();��0    
final XFile? photo = await picker.pickImage(��!      source: ImageSource.camera,��      maxWidth: 1920,��      
maxHeight: 1920,��      imageQuality: 85,��    );�h?�8    if (photo == null) return; // User cancelled camera.�h?�,  
  final bytes = await photo.readAsBytes();��    setState(() {��      _capturedBytes = bytes;��    });��  }�h?�  
Widget _buildPreview() {��!    return SingleChildScrollView(��5      padding: const 
EdgeInsets.all(YugmaSpacing.s4),��      child: Column(��        children: [��          // Photo preview��          
Container(��#            width: double.infinity,��            height: 300,��&            decoration: 
BoxDecoration(��)              color: YugmaColors.divider,��B              borderRadius: 
BorderRadius.circular(YugmaRadius.lg),��            ),��            child: ClipRRect(��B              borderRadius: 
BorderRadius.circular(YugmaRadius.lg),��"              child: Image.memory(��                 _capturedBytes!,��"      
          fit: BoxFit.cover,��'                width: double.infinity,��                height: 300,��              
),��            ),��          ),��2          const SizedBox(height: YugmaSpacing.s4),�h?�"          // AC #3: tier 
selection��          Row(��            children: [��              Expanded(��"                child: ChoiceChip(��4 
                 selected: _selectedTier == 'hero',��                  label: Text(��1                    
_strings.goldenHourHeroLabel,��F                    style: TextStyle(fontFamily: YugmaFonts.devaBody),��              
    ),��M                  selectedColor: YugmaColors.primary.withValues(alpha: 0.15),��$                  onSelected: 
(_) =>��=                      setState(() => _selectedTier = 'hero'),��                ),��              ),��5      
        const SizedBox(width: YugmaSpacing.s2),��              Expanded(��"                child: ChoiceChip(��7      
            selected: _selectedTier == 'working',��                  label: Text(��4                    
_strings.goldenHourWorkingLabel,��F                    style: TextStyle(fontFamily: YugmaFonts.devaBody),��           
       ),��M                  selectedColor: YugmaColors.primary.withValues(alpha: 0.15),��$                  
onSelected: (_) =>��@                      setState(() => _selectedTier = 'working'),��                ),��          
    ),��            ],��          ),��2          const SizedBox(height: YugmaSpacing.s4),�h?�"          // Save + 
retake buttons��          Row(��            children: [��              Expanded(��      �&                child: 
OutlinedButton(��I                  onPressed: () => setState(() => _capturedBytes = null),��2                  style: 
OutlinedButton.styleFrom(��?                    foregroundColor: YugmaColors.textSecondary,��                  ),��  
                child: Text(��.                    _strings.goldenHourRetake,��F                    style: 
TextStyle(fontFamily: YugmaFonts.devaBody),��                  ),��                ),��              ),��5          
    const SizedBox(width: YugmaSpacing.s2),��              Expanded(��&                child: ElevatedButton(��9      
            onPressed: _uploading ? null : _upload,��2                  style: ElevatedButton.styleFrom(��9            
        backgroundColor: YugmaColors.primary,��?                    foregroundColor: YugmaColors.textOnPrimary,��)     
               textStyle: TextStyle(��6                      fontFamily: YugmaFonts.devaBody,��2                      
fontWeight: FontWeight.w600,��                    ),��                  ),��#                  child: _uploading��!  
                    ? SizedBox(��$                          width: 20,��%                          height: 20,��;      
                    child: CircularProgressIndicator(��+                            strokeWidth: 2,��=                 
           color: YugmaColors.textOnPrimary,��                          ),��                        )��6             
         : Text(_strings.goldenHourSave),��                ),��              ),��            ],��          ),��
.serena\cache\dart\document_symbols.pkl:1175:deprecated���detail��(Object? 
value)��kind�K�name��_normalizeTimestamp��range�}�(�end�}�(�	character�K�line�Ku�start�}�(jOd  K jPd  Kuu�s
electionRange�}�(jMd  }�(jOd  KjPd  KujQd  }�(jOd  KjPd  Kuuh"}�(h$�qfile:///C:/Alok/Business%20Projects/Almira-Pro
ject/apps/customer_app/lib/features/orders/order_detail_screen.dart�h&jLd  h'�gC:\Alok\Business Projects\Almira-Project
\apps\customer_app\lib\features\orders\order_detail_screen.dart�h)�>apps\customer_app\lib\features\orders\order_detail_
screen.dart�uh*h,)��}�(h/]�(�P// =============================================================================��T// 
OrderDetailScreen — C3.10 AC #3–5: customer order detail with state timeline.��//��?// Vertical timeline showing 
state transitions with timestamps.��;// Only visited states show (AC edge case #1: state skips).��C// Cancelled 
projects show रद्द with reason (edge case #2).��P// 
=============================================================================�h?�import 'dart:io';�h?�6import 
'package:cloud_firestore/cloud_firestore.dart';��'import 'package:flutter/material.dart';��8import 
'package:flutter_riverpod/flutter_riverpod.dart';��(import 'package:lib_core/lib_core.dart';��2import 
'package:path_provider/path_provider.dart';��(import 'package:pdf/widgets.dart' as pw;��,import 
'package:share_plus/share_plus.dart';�h?�;import '../../main.dart' show authProviderInstanceProvider;��2import 
'../onboarding/onboarding_controller.dart';�h?�G/// Normalize Firestore Timestamp → ISO8601 for Freezed JSON 
parsing.��,Object? _normalizeTimestamp(Object? value) {��!  if (value == null) return null;��B  if (value is 
Timestamp) return value.toDate().toIso8601String();��8  if (value is DateTime) return value.toIso8601String();��  
return value;�hNh?�8/// Provider for a single project by ID (customer-side).��8/// Provider for a single project by ID 
(customer-side).��R/// CR F5: guard by customerUid — defence-in-depth against cross-customer reads.��%final 
customerProjectDetailProvider =��J    StreamProvider.autoDispose.family<Project?, String>((ref, projectId) {��/  final 
firestore = FirebaseFirestore.instance;��9  final shopId = ref.read(shopIdProviderProvider).shopId;��M  final 
currentUid = ref.read(authProviderInstanceProvider).currentUser?.uid;�h?�  return firestore��      
.collection('shops')��      .doc(shopId)��      .collection('projects')��      .doc(projectId)��      
.snapshots()��      .map((snap) {��"    if (!snap.exists) return null;��    final raw = snap.data()!;��B    // CR 
F5: verify this project belongs to the current customer.��=    final projectCustomerUid = raw['customerUid'] as 
String?;��L    if (currentUid != null && projectCustomerUid != currentUid) return null;��.    return 
Project.fromJson(<String, dynamic>{��
.serena\cache\dart\document_symbols.pkl:1182:    // Closed��#    if (project.closedAt != null) {��!      
entries.add(_TimelineEntry(��&        label: strings.timelineClosed,��$        timestamp: project.closedAt,��        
isActive: true,��7        isCurrent: currentState == ProjectState.closed,��	      ));��    }�h?�    // Cancelled 
(edge case #2)��1    if (currentState == ProjectState.cancelled) {��!      entries.add(_TimelineEntry(��)        
label: strings.timelineCancelled,��9        timestamp: project.closedAt ?? project.updatedAt,��        isActive: 
true,��        isCurrent: true,��	      ));��    }�h?�7    // If no entries (draft only), show the draft state��    
if (entries.isEmpty) {��!      entries.add(_TimelineEntry(��%        label: strings.timelineDraft,��%        
timestamp: project.createdAt,��        isActive: true,��        isCurrent: true,��	      ));��    }�h?�    return 
entries;��  }�h?�A  Widget _buildLineItems(BuildContext context, Project project) {��%    final theme = 
context.yugmaTheme;��    return Container(��       decoration: BoxDecoration(��!        color: theme.shopSurface,��<  
      borderRadius: BorderRadius.circular(YugmaRadius.lg),��%        boxShadow: YugmaShadows.card,��      ),��      
child: Column(��        children: [��A          for (var i = 0; i < project.lineItems.length; i++) ...[��D            
if (i > 0) Divider(color: theme.shopDivider, height: 1),��            Padding(��=              padding: const 
EdgeInsets.all(YugmaSpacing.s3),��              child: Row(��                children: [��                  
Expanded(��                     child: Text(��3                      project.lineItems[i].skuName,��5                  
    style: theme.bodyDeva.copyWith(��5                        color: theme.shopTextPrimary,��                      
),��                    ),��                  ),��                  Text(��9                    
'×${project.lineItems[i].quantity}',��6                    style: theme.monoNumeral.copyWith(��7                      
fontSize: YugmaTypeScale.caption,��5                      color: theme.shopTextSecondary,��                    ),��  
                ),��9                  const SizedBox(width: YugmaSpacing.s2),��                  Text(��K            
        '₹${formatInr(project.lineItems[i].effectivePrice)}',��6                    style: 
theme.monoNumeral.copyWith(��4                      fontSize: YugmaTypeScale.body,��2                      fontWeight: 
FontWeight.w600,��3                      color: theme.shopTextPrimary,��                    ),��                  
),��                ],��              ),��            ),��          ],��
.serena\cache\dart\document_symbols.pkl:1204:        ),��      ),��    );��  }�h?�?  /// C3.10 AC #2: state badge — 
locale-aware via AppStrings.��F  static String _stateLabel(ProjectState state, AppStrings strings) =>��      switch 
(state) {��6        ProjectState.draft => strings.stateBadgeDraft,��B        ProjectState.negotiating => 
strings.stateBadgeNegotiating,��>        ProjectState.committed => strings.stateBadgeCommitted,��4        
ProjectState.paid => strings.stateBadgePaid,��@        ProjectState.delivering => strings.stateBadgeDelivering,��,     
   ProjectState.awaitingVerification =>��1          strings.stateBadgeAwaitingVerification,��8        
ProjectState.closed => strings.stateBadgeClosed,��>        ProjectState.cancelled => strings.stateBadgeCancelled,��   
   };�h?hNh?ehtKhuK hvKhwKubhxj�g  hy]�u}�(j�g  �j�g  K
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
.serena\cache\dart\document_symbols.pkl:1446:@immutable��class PhoneVerificationResult {��!  const 
PhoneVerificationResult({��!    required this.verificationId,��    required this.codeExpiry,��    
this.resendToken,��  });�h?�A  /// Opaque verification ID returned by the underlying provider.��  final String 
verificationId;�h?�9  /// How long the user has before this code is rejected.��  final Duration codeExpiry;�h?�@  /// 
Optional resend token (Firebase Phone Auth supports this).��  final int? resendToken;�hNh?�K/// All errors thrown by 
AuthProvider implementations are normalized to one��L/// of these codes so screens can route on a stable enum instead 
of catching��!/// provider-specific exceptions.��enum AuthErrorCode {��O  /// User cancelled the flow (closed the OTP 
dialog, dismissed Google picker).��  cancelled,�h?�+  /// Code typed by the user did not match.��  invalidCode,�h?�( 
 /// Code expired before user typed it.��  codeExpired,�h?�6  /// Phone number was malformed (failed E.164 check).�� 
 invalidPhoneNumber,�h?�M  /// Phone-auth daily quota exhausted (Firebase 10k/mo or MSG91 budget cap).��  
quotaExhausted,�h?�  /// Network unavailable.��
.serena\cache\dart\document_symbols.pkl:1469:j��  �	cancelled�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj�
�  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuh"}�(h$�hfile:///C:/Alok/Business%20Projects/Almira-Project/packag
es/lib_core/lib/src/adapters/auth_provider.dart�h&jِ  h'�^C:\Alok\Business Projects\Almira-Project\packages\lib_core\li
b\src\adapters\auth_provider.dart�h)j��  uh*h,)��}�(h/j��  htK�huKhvK�hwKubhxjՐ  hy]�u}�(j��  �j��  K
.serena\cache\dart\document_symbols.pkl:1505:        e,��      );��    }�h?�    if (googleUser == null) {��#      
// User dismissed the picker.��       throw const AuthException(��         AuthErrorCode.cancelled,��+        'Google 
sign-in cancelled by user',��      );��    }�h?�>    // Step 2 — Fetch the Google auth tokens. Can also throw��C    
// google_sign_in platform errors if the Google account is in a��9    // weird state (revoked refresh token, network 
flap).��0    final GoogleSignInAuthentication googleAuth;��	    try {��3      googleAuth = await 
googleUser.authentication;��    } on Object catch (e, st) {��H      _log.severe('GoogleSignInAccount.authentication 
failed: $e\n$st');��      throw AuthException(��        AuthErrorCode.unknown,��-        'Google auth token fetch 
failed: $e',��
.serena\cache\dart\document_symbols.pkl:1663:        };��,        return Message.fromJson(normalized);��      
}).toList();��    });��  }�h?�I  /// Normalize Firestore Timestamp to an ISO8601 string the Freezed JSON��D  /// 
round-trip understands. Pending writes (before serverTimestamp��J  /// resolves) arrive as null and fall back to the 
current time so the UI��   /// can render optimistically.��5  static Object? _normalizeTimestamp(Object? value) {��   
 if (value == null) {��.      return DateTime.now().toIso8601String();��    }��    if (value is Timestamp) {��.      
return value.toDate().toIso8601String();��    }��    if (value is DateTime) {��%      return 
value.toIso8601String();��    }��    return value;��  }�h?�P  // 
---------------------------------------------------------------------------��  // Validation + error mapping��P  // 
---------------------------------------------------------------------------�h?�J  void _validateIds({required String 
shopId, required String projectId}) {��    if (shopId.isEmpty) {��(      throw const CommsChannelException(��+        
CommsChannelErrorCode.unauthorized,��#        'shopId must not be empty',��      );��    }��8    if 
(shopId.contains('/') || shopId.contains('..')) {��"      throw CommsChannelException(��+        
CommsChannelErrorCode.unauthorized,��6        'shopId contains illegal characters: $shopId',��      );��    }��    
if (projectId.isEmpty) {��(      throw const CommsChannelException(��)        CommsChannelErrorCode.sendFailed,��&     
   'projectId must not be empty',��      );��    }��>    if (projectId.contains('/') || projectId.contains('..')) 
{��"      throw CommsChannelException(��)        CommsChannelErrorCode.sendFailed,��<        'projectId contains 
illegal characters: $projectId',��      );��    }��  }�h?�5  void _validateAuthor({required String authorUid}) {�� 
   if (authorUid.isEmpty) {��(      throw const CommsChannelException(��+        
CommsChannelErrorCode.unauthorized,��&        'authorUid must not be empty',��      );��    }��  }�h?�7  /// Map 
Firestore error codes to our normalized enum.��X  /// Reference: 
https://firebase.google.com/docs/reference/js/firestore_.firestoreerror��@  static CommsChannelErrorCode 
_mapFirestoreError(String code) {��    switch (code) {��      case 'not-found':��.        return 
CommsChannelErrorCode.notFound;��      case 'permission-denied':��      case 'unauthenticated':��2        return 
CommsChannelErrorCode.unauthorized;��      case 'unavailable':��      case 'deadline-exceeded':��      case 
'cancelled':��-        return CommsChannelErrorCode.network;��!      case 'failed-precondition':��      case 
'invalid-argument':��      case 'already-exists':��0        return CommsChannelErrorCode.sendFailed;��      
default:��-        return CommsChannelErrorCode.unknown;��    }��  }�hNh?ehtK 
huKhvK%hwK?ubhxjl�  hy]�u}�(jp�  �js�  Kjt�  �
.serena\cache\dart\document_symbols.pkl:1727:        e,��      );��    }��  }�h?�P  // 
---------------------------------------------------------------------------��  // Internal helpers��P  // 
---------------------------------------------------------------------------�h?�R  /// Build the voice note Storage 
reference using the canonical shop-scoped path.��  ///��'  /// Path contract per PRD I6.6 AC #6:��6  ///   
`shops/{shopId}/voice_notes/{voiceNoteId}.m4a`��  ///��L  /// The bucket prefix 
(`gs://yugma-dukaan-{env}.appspot.com/`) is supplied��P  /// by the `FirebaseStorage` instance the caller passed to 
the constructor —��M  /// which is the current Firebase project's default bucket. Dev tests write��>  /// to 
`yugma-dukaan-dev`, staging to staging, prod to prod.��>  Reference _voiceNoteRef(String shopId, String voiceNoteId) 
{��N    return _firebaseStorage.ref('shops/$shopId/voice_notes/$voiceNoteId.m4a');��  }�h?�7  /// Reject empty 
strings and path traversal attempts.��*  void _validateShopScope(String shopId) {��    if (shopId.isEmpty) {��&      
throw const MediaStoreException(��)        MediaStoreErrorCode.unauthorized,��#        'shopId must not be empty',��  
    );��    }��8    if (shopId.contains('/') || shopId.contains('..')) {��       throw MediaStoreException(��)        
MediaStoreErrorCode.unauthorized,��6        'shopId contains illegal characters: $shopId',��      );��    }��  
}�h?�1  void _validateVoiceNoteId(String voiceNoteId) {��    if (voiceNoteId.isEmpty) {��&      throw const 
MediaStoreException(��)        MediaStoreErrorCode.uploadFailed,��(        'voiceNoteId must not be empty',��      
);��    }��B    if (voiceNoteId.contains('/') || voiceNoteId.contains('..')) {��       throw MediaStoreException(��)  
      MediaStoreErrorCode.uploadFailed,��@        'voiceNoteId contains illegal characters: $voiceNoteId',��      
);��    }��  }�h?�>  /// Map Firebase Storage error codes to our normalized enum.��K  /// Reference: 
https://firebase.google.com/docs/storage/web/handle-errors��D  static MediaStoreErrorCode 
_mapFirebaseStorageError(String code) {��    switch (code) {��&      case 'storage/object-not-found':��      case 
'object-not-found':��,        return MediaStoreErrorCode.notFound;��"      case 'storage/unauthorized':��      case 
'unauthorized':��%      case 'storage/unauthenticated':��      case 'unauthenticated':��0        return 
MediaStoreErrorCode.unauthorized;��$      case 'storage/quota-exceeded':��      case 'quota-exceeded':��2        
return MediaStoreErrorCode.quotaExhausted;��*      case 'storage/retry-limit-exceeded':��"      case 
'retry-limit-exceeded':��      case 'storage/canceled':��      case 'canceled':��+        return 
MediaStoreErrorCode.network;��&      case 'storage/invalid-checksum':��      case 'invalid-checksum':��&      case 
'storage/invalid-argument':��      case 'invalid-argument':��0        return MediaStoreErrorCode.uploadFailed;��     
 default:��+        return MediaStoreErrorCode.unknown;��    }��  }�hNh?ehtK*huKhvK1hwK@ubhxjԢ  hy]�u}�(jآ  �jۢ  Kj
ܢ  �_firebaseStorage�jޢ  }�(j�  }�(j�  K(j�  K3uj�  }�(j�  Kj�  K3uuj�  }�(j�  }�(j�  K(j�  K3uj�  }�(j�  Kj�  K3uuh
"}�(h$�zfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/adapters/media_store_cloudinary_fi
rebase.dart�h&j�  h'�pC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudina
ry_firebase.dart�h)j�  uh*h,)��}�(h/j�  htK3huKhvK3hwK(ubhxjԢ  hy]�u}�(jآ  �jۢ  Kjܢ  �_cloudinaryCloudName�jޢ  }�(j�
  }�(j�  K#j�  K4uj�  }�(j�  Kj�  K4uuj�  }�(j�  }�(j�  K#j�  K4uj�  }�(j�  Kj�  K4uuh"}�(h$�zfile:///C:/Alok/Busines
s%20Projects/Almira-Project/packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart�h&j�  h'�pC:\Alok\
Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart�h)j�  uh*h,)��
}�(h/j�  htK4huKhvK4hwK#ubhxjԢ  hy]�u}�(jآ  �jۢ  Kjܢ  �_isUploadKillSwitchActive�jޢ  }�(j�  }�(j�  K;j�  K5uj�  }�(j
�  K"j�  K5uuj�  }�(j�  }�(j�  K;j�  K5uj�  }�(j�  K"j�  K5uuh"}�(h$�zfile:///C:/Alok/Business%20Projects/Almira-Projec
t/packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart�h&j �  h'�pC:\Alok\Business Projects\Almira-P
roject\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart�h)j�  uh*h,)��}�(h/j�  htK5huK"hvK5hwK;u
bhxjԢ  hy]�u}�(jآ  �jۢ  Kjܢ  �_log�jޢ  }�(j�  }�(j�  KCj�  K7uj�  }�(j�  Kj�  K7uuj�  }�(j�  }�(j�  Kj�  K7uj�  }�(
j�  Kj�  K7uuh"}�(h$�zfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/adapters/media_stor
e_cloudinary_firebase.dart�h&j.�  h'�pC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media
_store_cloudinary_firebase.dart�h)j�  uh*h,)��}�(h/j�  htK7huKhvK7hwKCubhxjԢ  hy]�u}�(jآ  �j٢  �()�jۢ  Kjܢ  �_defau
ltKillSwitchProbe�jޢ  }�(j�  }�(j�  K1j�  K=uj�  }�(j�  Kj�  K=uuj�  }�(j�  }�(j�  K%j�  K=uj�  }�(j�  Kj�  K=uuh"}�(
h$�zfile:///C:/Alok/Business%20Projects/Almira-Project/packages/lib_core/lib/src/adapters/media_store_cloudinary_fireba
se.dart�h&j=�  h'�pC:\Alok\Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_f
irebase.dart�h)j�  uh*h,)��}�(h/j�  htK=huKhvK=hwK1ubhxjԢ  hy]�u}�(jآ  �j٢  �s({required List<int> bytes, required 
String shopId, required CatalogMediaType type, Map<String, String>? metadata})�jۢ  Kjܢ  �uploadCatalogImage�jޢ  }�(j�
  }�(j�  Kj�  Kuj�  }�(j�  Kj�  KDuuj�  }�(j�  }�(j�  K0j�  KDuj�  }�(j�  Kj�  KDuuh"}�(h$�zfile:///C:/Alok/Busines
s%20Projects/Almira-Project/packages/lib_core/lib/src/adapters/media_store_cloudinary_firebase.dart�h&jL�  h'�pC:\Alok\
Business Projects\Almira-Project\packages\lib_core\lib\src\adapters\media_store_cloudinary_firebase.dart�h)j�  uh*h,)��
}�(h/j�  htKDhuKhvKhwKubhxjԢ  hy]�u}�(jآ  �j٢  �&(String publicId, {String? transform})�jۢ  Kjܢ  �



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content tools\\package.json" in C:\Alok\Business Projects\Almira-Project
 succeeded in 388ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\src\\shop_id_provider.dart" in C:\Alok\Business Projects\Almira-Project
 succeeded in 396ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\test\\cross_tenant_integrity_test.dart | Select-Object -First 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 464ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path packages\\lib_core\\test\\cross_tenant_integrity_test.dart -Pattern \"ProjectRepo|repo =|ShopIdProvider\" -Context 2,5" in C:\Alok\Business Projects\Almira-Project
 succeeded in 408ms:

  packages\lib_core\test\cross_tenant_integrity_test.dart:278:
  packages\lib_core\test\cross_tenant_integrity_test.dart:279:    // 
-------------------------------------------------------------------------
> packages\lib_core\test\cross_tenant_integrity_test.dart:280:    // ProjectRepo partition enforcement — 
fake_cloud_firestore shape test
  packages\lib_core\test\cross_tenant_integrity_test.dart:281:    // 
-------------------------------------------------------------------------
  packages\lib_core\test\cross_tenant_integrity_test.dart:282:
> packages\lib_core\test\cross_tenant_integrity_test.dart:283:    group('ProjectRepo enforces partition at write 
time', () {
  packages\lib_core\test\cross_tenant_integrity_test.dart:284:      late FakeFirebaseFirestore fakeFirestore;
> packages\lib_core\test\cross_tenant_integrity_test.dart:285:      late ProjectRepo repo;
  packages\lib_core\test\cross_tenant_integrity_test.dart:286:
  packages\lib_core\test\cross_tenant_integrity_test.dart:287:      setUp(() {
  packages\lib_core\test\cross_tenant_integrity_test.dart:288:        fakeFirestore = FakeFirebaseFirestore();
> packages\lib_core\test\cross_tenant_integrity_test.dart:289:        repo = ProjectRepo(
  packages\lib_core\test\cross_tenant_integrity_test.dart:290:          firestore: fakeFirestore,
> packages\lib_core\test\cross_tenant_integrity_test.dart:291:          shopIdProvider: const 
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
> packages\lib_core\test\cross_tenant_integrity_test.dart:299:        // tenant scoping that the rest of ProjectRepo 
enforces.
  packages\lib_core\test\cross_tenant_integrity_test.dart:300:        const shopId = 'sunil-trading-company';
  packages\lib_core\test\cross_tenant_integrity_test.dart:301:        await fakeFirestore
  packages\lib_core\test\cross_tenant_integrity_test.dart:302:            .collection('shops')
  packages\lib_core\test\cross_tenant_integrity_test.dart:303:            .doc(shopId)
  packages\lib_core\test\cross_tenant_integrity_test.dart:304:            .collection('projects')



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content -Path packages\\lib_core\\test\\repositories\\project_repo_test.dart | Select-Object -First 140" in C:\Alok\Business Projects\Almira-Project
 succeeded in 470ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff --unified=0 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules packages/lib_core/lib/src/repositories/project_repo.dart tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 371ms:
diff --git a/firestore.rules b/firestore.rules
index e2aa9d6..51cb02a 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -630,0 +631,2 @@ service cloud.firestore {
+                           // Same-state OR forward state transition through the
+                           // canonical state machine (excluding any → draft).
@@ -632,4 +634,29 @@ service cloud.firestore {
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
+                           // Phase 6 revert path. Target state is 'draft', source
+                           // is anything else (any reachable post-draft state).
+                           // Lifts the isValidProjectStateTransition restriction —
+                           // operator may revert from paid / delivering / closed /
+                           // awaiting_verification, not only negotiating /
+                           // committed. Strict required fields:
+                           //   - revertedByUid == caller (audit identity)
+                           //   - revertReason present
+                           //   - amountReceivedByShop == 0   (Triple Zero reset)
+                           //   - paidAt / committedAt / deliveredAt / closedAt
+                           //     all == null
+                           // The audit row at /shops/{shopId}/system/
+                           // project_reverts/history/{auditId} is best-effort
+                           // (see that rule); rules cannot force its creation.
+                           (request.resource.data.state == 'draft'
+                            && resource.data.state != 'draft'
+                            && request.resource.data.revertedByUid == request.auth.uid
+                            && 'revertReason' in request.resource.data
+                            && request.resource.data.amountReceivedByShop == 0
+                            && request.resource.data.paidAt == null
+                            && request.resource.data.committedAt == null
+                            && request.resource.data.deliveredAt == null
+                            && request.resource.data.closedAt == null)
@@ -919,0 +947,36 @@ service cloud.firestore {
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
+          allow create: if isShopOperator(shopId)
+                        && shopIsWritable(shopId)
+                        && request.resource.data.shopId == shopId
+                        && request.resource.data.revertedByUid == request.auth.uid
+                        && request.resource.data.keys().hasOnly([
+                             'auditId', 'projectId', 'shopId', 'revertedByUid',
+                             'reason', 'previousState',
+                             'previousAmountReceivedByShop', 'revertedAt'
+                           ]);
+          allow update, delete: if false;
+        }
+      }
diff --git a/packages/lib_core/lib/src/repositories/project_repo.dart b/packages/lib_core/lib/src/repositories/project_repo.dart
index 4e79998..54078df 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -294,0 +295,72 @@ class ProjectRepo {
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
+      if (currentState == 'draft') {
+        throw ProjectRepoException(
+          'invalid-state-transition',
+          'Cannot revert from $currentState — project is already in draft',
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
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index 27dc2c9..e5c1a61 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -3044,0 +3045,162 @@ describe('Cross-tenant integrity (rules.test)', () => {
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
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 387ms:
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
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-ChildItem -Recurse -File -Include *.dart | Select-String -Pattern \"applyOperatorPatch\\(|ProjectOperatorPatch\\(\" -Context 1,4" in C:\Alok\Business Projects\Almira-Project
 succeeded in 9430ms:

  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:731:                final projectRepo = 
ref.read(projectRepoProvider);
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:732:                await 
projectRepo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:733:                  project.projectId,
> apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:734:                  const 
ProjectOperatorPatch(state: ProjectState.delivering),
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:735:                );
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:736:                if (context.mounted) {
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:737:                  
ScaffoldMessenger.of(context).showSnackBar(
  apps\shopkeeper_app\lib\features\orders\project_detail_screen.dart:738:                    const SnackBar(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:462:    );
> apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:463:    await repo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:464:      ledgerId,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:465:      
UdhaarLedgerOperatorPatch(reminderCadenceDays: newCadence),
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:466:    );
  apps\shopkeeper_app\lib\features\udhaar\udhaar_detail_screen.dart:467:  }
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:291:                      );
> apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:292:                      await 
repo.applyOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:293:                        ledger.ledgerId,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:294:                        
UdhaarLedgerOperatorPatch(
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:295:                          reminderOptInByBhaiya: 
value,
  apps\shopkeeper_app\lib\features\udhaar\udhaar_list_screen.dart:296:                        ),
  packages\lib_core\lib\src\models\project_patch.dart:216:class ProjectOperatorPatch with _$ProjectOperatorPatch {
> packages\lib_core\lib\src\models\project_patch.dart:217:  const factory ProjectOperatorPatch({
  packages\lib_core\lib\src\models\project_patch.dart:218:    ProjectState? state,
  packages\lib_core\lib\src\models\project_patch.dart:219:    int? totalAmount,
  packages\lib_core\lib\src\models\project_patch.dart:220:
  packages\lib_core\lib\src\models\project_patch.dart:221:    /// Triple Zero invariant — at `paid` state, must equal 
`totalAmount`.
  packages\lib_core\lib\src\models\project_patch.dart:306:/// invariant transactionally before writing closedAt. 
Replaces the generic
> packages\lib_core\lib\src\models\project_patch.dart:307:/// applyOperatorPatch(state: closed) callsite.
  packages\lib_core\lib\src\models\project_patch.dart:308:@freezed
  packages\lib_core\lib\src\models\project_patch.dart:309:class ProjectOperatorClosePatch with 
_$ProjectOperatorClosePatch {
  packages\lib_core\lib\src\models\project_patch.dart:310:  const factory ProjectOperatorClosePatch() = 
_ProjectOperatorClosePatch;
  packages\lib_core\lib\src\models\project_patch.dart:311:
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
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1191:abstract class _ProjectOperatorPatch extends 
ProjectOperatorPatch {
> packages\lib_core\lib\src\models\project_patch.freezed.dart:1192:  const factory _ProjectOperatorPatch(
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1193:      {final ProjectState? state,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1194:      final int? totalAmount,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1195:      final int? amountReceivedByShop,
  packages\lib_core\lib\src\models\project_patch.freezed.dart:1196:      final List<LineItem>? lineItems,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:58:
> packages\lib_core\lib\src\repositories\chat_thread_repo.dart:59:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:60:    String threadId,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:61:    ChatThreadOperatorPatch patch,
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:62:  ) async {
  packages\lib_core\lib\src\repositories\chat_thread_repo.dart:63:    final map = patch.toFirestoreMap();
  packages\lib_core\lib\src\repositories\project_repo.dart:11://   1. applyCustomerPatch(projectId, 
ProjectCustomerPatch)   — customer_app
> packages\lib_core\lib\src\repositories\project_repo.dart:12://   2. applyOperatorPatch(projectId, 
ProjectOperatorPatch)   — shopkeeper_app
  packages\lib_core\lib\src\repositories\project_repo.dart:13://   3. applySystemPatch(projectId, ProjectSystemPatch)  
     — Cloud Functions
  packages\lib_core\lib\src\repositories\project_repo.dart:14://
  packages\lib_core\lib\src\repositories\project_repo.dart:15:// Typed cross-partition exception methods (PRD I6.12 
edge cases #1 + #2):
  packages\lib_core\lib\src\repositories\project_repo.dart:16://   4. applyCustomerCancelPatch(projectId, 
ProjectCustomerCancelPatch)
  packages\lib_core\lib\src\repositories\project_repo.dart:127:  /// Operator-owned field writes. Called only from 
`shopkeeper_app`.
> packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\project_repo.dart:129:    String projectId,
  packages\lib_core\lib\src\repositories\project_repo.dart:130:    ProjectOperatorPatch patch,
  packages\lib_core\lib\src\repositories\project_repo.dart:131:  ) async {
  packages\lib_core\lib\src\repositories\project_repo.dart:132:    // Phase 3 (2026-04-30): state-transitions to 
`paid` and `closed` must go
  packages\lib_core\lib\src\repositories\project_repo.dart:164:      _log.fine(
> packages\lib_core\lib\src\repositories\project_repo.dart:165:          'applyOperatorPatch(projectId=$projectId) 
with empty patch — skipping');
  packages\lib_core\lib\src\repositories\project_repo.dart:166:      return;
  packages\lib_core\lib\src\repositories\project_repo.dart:167:    }
  packages\lib_core\lib\src\repositories\project_repo.dart:168:    map['updatedAt'] = FieldValue.serverTimestamp();
  packages\lib_core\lib\src\repositories\project_repo.dart:169:    await _projectsCollection()
  packages\lib_core\lib\src\repositories\project_repo.dart:246:  /// Triple Zero invariant transactionally before 
writing closedAt. Replaces
> packages\lib_core\lib\src\repositories\project_repo.dart:247:  /// the generic applyOperatorPatch(state: closed) 
callsite.
  packages\lib_core\lib\src\repositories\project_repo.dart:248:  ///
  packages\lib_core\lib\src\repositories\project_repo.dart:249:  /// Throws ProjectRepoException with codes:
  packages\lib_core\lib\src\repositories\project_repo.dart:250:  ///   - 'not-found': project does not exist
  packages\lib_core\lib\src\repositories\project_repo.dart:251:  ///   - 'invalid-state-transition': source state ≠ 
paid/delivering
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:169:  /// write attempt from a non-operator auth 
context regardless.
> packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:170:  Future<void> applyOperatorPatch(
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:171:    String ledgerId,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:172:    UdhaarLedgerOperatorPatch patch,
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:173:  ) async {
  packages\lib_core\lib\src\repositories\udhaar_ledger_repo.dart:174:    final map = patch.toFirestoreMap();
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:50:  //
> packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:51:  // const 
illegalOperatorPatch = ProjectOperatorPatch(
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:52:  //   totalAmount: 25000,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:53:  //   amountReceivedByShop: 
25000,
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:54:  // );
  packages\lib_core\test\fails_to_compile\customer_app_constructs_operator_patch.dart:55:  //
  packages\lib_core\test\repositories\project_repo_test.dart:647:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:648:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:649:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:650:          const ProjectOperatorPatch(state: 
ProjectState.paid),
  packages\lib_core\test\repositories\project_repo_test.dart:651:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:652:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:653:          (e) => e.code, 'code', 'use-typed-method',
  packages\lib_core\test\repositories\project_repo_test.dart:654:        )),
  packages\lib_core\test\repositories\project_repo_test.dart:660:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:661:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:662:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:663:          const ProjectOperatorPatch(state: 
ProjectState.closed),
  packages\lib_core\test\repositories\project_repo_test.dart:664:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:665:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:666:          (e) => e.code, 'code', 'use-typed-method',
  packages\lib_core\test\repositories\project_repo_test.dart:667:        )),
  packages\lib_core\test\repositories\project_repo_test.dart:674:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:675:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:676:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:677:          const 
ProjectOperatorPatch(amountReceivedByShop: 1000),
  packages\lib_core\test\repositories\project_repo_test.dart:678:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:679:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:680:          (e) => e.code, 'code', 'use-typed-method',
  packages\lib_core\test\repositories\project_repo_test.dart:681:        )),
  packages\lib_core\test\repositories\project_repo_test.dart:687:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:688:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:689:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:690:          ProjectOperatorPatch(paidAt: DateTime(2026, 
4, 30)),
  packages\lib_core\test\repositories\project_repo_test.dart:691:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:692:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:693:          (e) => e.code, 'code', 'use-typed-method',
  packages\lib_core\test\repositories\project_repo_test.dart:694:        )),
  packages\lib_core\test\repositories\project_repo_test.dart:700:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:701:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:702:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:703:          ProjectOperatorPatch(closedAt: 
DateTime(2026, 4, 30)),
  packages\lib_core\test\repositories\project_repo_test.dart:704:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:705:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:706:          (e) => e.code, 'code', 'use-typed-method',
  packages\lib_core\test\repositories\project_repo_test.dart:707:        )),
  packages\lib_core\test\repositories\project_repo_test.dart:713:      expect(
> packages\lib_core\test\repositories\project_repo_test.dart:714:        () => repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:715:          id,
> packages\lib_core\test\repositories\project_repo_test.dart:716:          const ProjectOperatorPatch(paymentMethod: 
'cash'),
  packages\lib_core\test\repositories\project_repo_test.dart:717:        ),
  packages\lib_core\test\repositories\project_repo_test.dart:718:        throwsA(isA<ProjectRepoException>().having(
  packages\lib_core\test\repositories\project_repo_test.dart:719:          (e) => e.code, 'code', 'use-typed-method',
  packages\lib_core\test\repositories\project_repo_test.dart:720:        )),
  packages\lib_core\test\repositories\project_repo_test.dart:726:      final id = await seedAt('paid', rec: 1000);
> packages\lib_core\test\repositories\project_repo_test.dart:727:      await repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:728:        id,
> packages\lib_core\test\repositories\project_repo_test.dart:729:        const ProjectOperatorPatch(state: 
ProjectState.delivering),
  packages\lib_core\test\repositories\project_repo_test.dart:730:      );
  packages\lib_core\test\repositories\project_repo_test.dart:731:      final data = (await 
projectsCol.doc(id).get()).data()!;
  packages\lib_core\test\repositories\project_repo_test.dart:732:      expect(data['state'], 'delivering');
  packages\lib_core\test\repositories\project_repo_test.dart:733:    });
  packages\lib_core\test\repositories\project_repo_test.dart:737:      final id = await seedAt('committed');
> packages\lib_core\test\repositories\project_repo_test.dart:738:      await repo.applyOperatorPatch(
  packages\lib_core\test\repositories\project_repo_test.dart:739:        id,
> packages\lib_core\test\repositories\project_repo_test.dart:740:        const 
ProjectOperatorPatch(customerDisplayName: 'Sunita ji'),
  packages\lib_core\test\repositories\project_repo_test.dart:741:      );
  packages\lib_core\test\repositories\project_repo_test.dart:742:      final data = (await 
projectsCol.doc(id).get()).data()!;
  packages\lib_core\test\repositories\project_repo_test.dart:743:      expect(data['customerDisplayName'], 'Sunita 
ji');
  packages\lib_core\test\repositories\project_repo_test.dart:744:    });
  packages\lib_core\test\cross_tenant_integrity_test.dart:178:        const customer = ProjectCustomerPatch(occasion: 
'shaadi');
> packages\lib_core\test\cross_tenant_integrity_test.dart:179:        const operator = 
ProjectOperatorPatch(totalAmount: 25000);
  packages\lib_core\test\cross_tenant_integrity_test.dart:180:
  packages\lib_core\test\cross_tenant_integrity_test.dart:181:        // At the type level these cannot be assigned to 
each other.
  packages\lib_core\test\cross_tenant_integrity_test.dart:182:        // This test just asserts the runtimeType is 
distinct so a future
  packages\lib_core\test\cross_tenant_integrity_test.dart:183:        // refactor can't accidentally unify them.
  packages\lib_core\test\cross_tenant_integrity_test.dart:212:          () {
> packages\lib_core\test\cross_tenant_integrity_test.dart:213:        const patch = ProjectOperatorPatch(
  packages\lib_core\test\cross_tenant_integrity_test.dart:214:          state: ProjectState.paid,
  packages\lib_core\test\cross_tenant_integrity_test.dart:215:          totalAmount: 25000,
  packages\lib_core\test\cross_tenant_integrity_test.dart:216:          amountReceivedByShop: 25000,
  packages\lib_core\test\cross_tenant_integrity_test.dart:217:        );



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (320..398)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -First 120' in C:\Alok\Business Projects\Almira-Project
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "isYugmaAdmin" -Context 0,8' in C:\Alok\Business Projects\Almira-Project
 succeeded in 421ms:

> firestore.rules:144:    function isYugmaAdmin() {
  firestore.rules:145:      return isSignedIn() && request.auth.token.yugmaAdmin == true;
  firestore.rules:146:    }
  firestore.rules:147:
  firestore.rules:148:    // isBhaiyaOf(shopId) helper is intentionally NOT defined until a rule
  firestore.rules:149:    // actually needs to distinguish bhaiya from other operator roles
  firestore.rules:150:    // (currently isShopOperator covers all 3 roles uniformly). Add in
  firestore.rules:151:    // Sprint 3+ when S4.19 shop deactivation introduces bhaiya-only access.
  firestore.rules:152:
> firestore.rules:970:          allow read: if isYugmaAdmin() || isShopOperator(shopId);
  firestore.rules:971:          allow create: if isShopOperator(shopId)
  firestore.rules:972:                        && shopIsWritable(shopId)
  firestore.rules:973:                        && request.resource.data.shopId == shopId
  firestore.rules:974:                        && request.resource.data.revertedByUid == request.auth.uid
  firestore.rules:975:                        && request.resource.data.keys().hasOnly([
  firestore.rules:976:                             'auditId', 'projectId', 'shopId', 'revertedByUid',
  firestore.rules:977:                             'reason', 'previousState',
  firestore.rules:978:                             'previousAmountReceivedByShop', 'revertedAt'
> firestore.rules:992:      allow read: if isYugmaAdmin();
  firestore.rules:993:      allow write: if false; // Cloud Functions use Admin SDK (bypasses rules).
  firestore.rules:994:
  firestore.rules:995:      match /{subcollection=**} {
> firestore.rules:996:        allow read: if isYugmaAdmin();
  firestore.rules:997:        allow write: if false;
  firestore.rules:998:      }
  firestore.rules:999:    }
  firestore.rules:1000:
  firestore.rules:1001:    // -------------------------------------------------------------------------
  firestore.rules:1002:    // /operators/{uid} — Shopkeeper / son / munshi mapping
  firestore.rules:1003:    // Created by signupNewOperator Cloud Function only.
  firestore.rules:1004:    // -------------------------------------------------------------------------



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\reviews\\codex-phase-6-r1.md -ErrorAction SilentlyContinue | Select-Object -First 160" in C:\Alok\Business Projects\Almira-Project
 succeeded in 440ms:
OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de622-dc39-7aa1-9fb2-0ca7e566e903
--------
user
changes against 'enterprise-hardening/phase-5b'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 4a928454801d4cabb0df9c1ca4513d50451768f9' in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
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
index e2aa9d6..51cb02a 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -628,11 +628,38 @@ service cloud.firestore {
                          && request.resource.data.get('projectId', null) == resource.data.get('projectId', null)
                          && request.resource.data.get('customerId', null) == resource.data.get('customerId', null)
                          && (
+                           // Same-state OR forward state transition through the
+                           // canonical state machine (excluding any â†’ draft).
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
+                           // Phase 6 revert path. Target state is 'draft', source
+                           // is anything else (any reachable post-draft state).
+                           // Lifts the isValidProjectStateTransition restriction â€”
+                           // operator may revert from paid / delivering / closed /
+                           // awaiting_verification, not only negotiating /
+                           // committed. Strict required fields:
+                           //   - revertedByUid == caller (audit identity)
+                           //   - revertReason present
+                           //   - amountReceivedByShop == 0   (Triple Zero reset)
+                           //   - paidAt / committedAt / deliveredAt / closedAt
+                           //     all == null
+                           // The audit row at /shops/{shopId}/system/
+                           // project_reverts/history/{auditId} is best-effort
+                           // (see that rule); rules cannot force its creation.
+                           (request.resource.data.state == 'draft'
+                            && resource.data.state != 'draft'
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
@@ -917,6 +944,42 @@ service cloud.firestore {
                               && shopIsWritable(shopId);
         allow delete: if false;
       }
+
+      // ---------------------------------------------------------------------
+      // /shops/{shopId}/system/project_reverts/history/{auditId} â€” Phase 6
+      //
+      // Append-only audit trail for operator revert events. Written
+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
+      // transaction as the project state change.
+      //
+      // BEST-EFFORT defense-in-depth â€” NOT authoritative. A cooperating
+      // operator using applyOperatorRevertPatch produces both the project
+      // state change AND the audit row atomically. A hostile operator
+      // reaching the REST API directly can write the project state change
+      // without writing the audit row â€” rules cannot force creation of a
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
+          allow create: if isShopOperator(shopId)
+                        && shopIsWritable(shopId)
+                        && request.resource.data.shopId == shopId
+                        && request.resource.data.revertedByUid == request.auth.uid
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
index 4e79998..54078df 100644
--- a/packages/lib_core/lib/src/repositories/project_repo.dart
+++ b/packages/lib_core/lib/src/repositories/project_repo.dart
@@ -292,6 +292,78 @@ class ProjectRepo {
     _log.info('operator close: projectId=$projectId');
   }
 
+  /// Operator's typed revert: any reachable post-draft state â†’ draft.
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
+  /// row â€” security rules cannot force creation of a sibling document.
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

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs\\reviews\\codex-phase-6-r1.md -Pattern 'findings|overall|P[0-3]|audit|draft|cancel' -Context 1,3 | Select-Object -Last 120" in C:\Alok\Business Projects\Almira-Project
 succeeded in 531ms:

> docs\reviews\codex-phase-6-r1.md:4510:     p.state != ProjectState.cancelled)��        .length;�h?�!    final 
revenue = monthProjects��        .where((p) 
  docs\reviews\codex-phase-6-r1.md:4511:=>��K            p.state == ProjectState.paid || p.state == 
ProjectState.closed)��7        .fold<int>(0, (sum, p) => 
  docs\reviews\codex-phase-6-r1.md:4512:sum + p.totalAmount);�h?�    final openOrders = projects��        .where((p) 
=>��,            p.state != 
> docs\reviews\codex-phase-6-r1.md:4513:ProjectState.draft &&��-            p.state != ProjectState.closed &&��.       
     p.state != 
> docs\reviews\codex-phase-6-r1.md:4514:ProjectState.cancelled)��        .length;�h?�O    // Udhaar total — use 
unpaid balance (totalAmount - 
  docs\reviews\codex-phase-6-r1.md:4515:amountReceivedByShop)��N    // as a conservative estimate. TODO: read 
runningBalance from udhaarLedger��E    // 
  docs\reviews\codex-phase-6-r1.md:4516:collection for exact figures once ledger stream is wired here.��$    final 
openUdhaarTotal = projects��Q        
  docs\reviews\codex-phase-6-r1.md:4517:.where((p) => p.udhaarLedgerId != null && p.state != ProjectState.closed)��R   
     .fold<int>(0, (sum, p) => sum + 
  docs\reviews\codex-phase-6-r1.md:4544:final XFile? photo = await picker.pickImage(��!      source: 
ImageSource.camera,��      maxWidth: 1920,��      
> docs\reviews\codex-phase-6-r1.md:4545:maxHeight: 1920,��      imageQuality: 85,��    );�h?�8    if (photo == null) 
return; // User cancelled camera.�h?�,  
  docs\reviews\codex-phase-6-r1.md:4546:  final bytes = await photo.readAsBytes();��    setState(() {��      
_capturedBytes = bytes;��    });��  }�h?�  
  docs\reviews\codex-phase-6-r1.md:4547:Widget _buildPreview() {��!    return SingleChildScrollView(��5      padding: 
const 
  docs\reviews\codex-phase-6-r1.md:4548:EdgeInsets.all(YugmaSpacing.s4),��      child: Column(��        children: 
[��          // Photo preview��          
  docs\reviews\codex-phase-6-r1.md:4586:OrderDetailScreen — C3.10 AC #3–5: customer order detail with state 
timeline.��//��?// Vertical timeline showing 
> docs\reviews\codex-phase-6-r1.md:4587:state transitions with timestamps.��;// Only visited states show (AC edge case 
#1: state skips).��C// Cancelled 
  docs\reviews\codex-phase-6-r1.md:4588:projects show रद्द with reason (edge case #2).��P// 
  docs\reviews\codex-phase-6-r1.md:4589:=============================================================================�h
?�import 'dart:io';�h?�6import 
  docs\reviews\codex-phase-6-r1.md:4590:'package:cloud_firestore/cloud_firestore.dart';��'import 
'package:flutter/material.dart';��8import 
  docs\reviews\codex-phase-6-r1.md:4608:entries.add(_TimelineEntry(��&        label: strings.timelineClosed,��$        
timestamp: project.closedAt,��        
> docs\reviews\codex-phase-6-r1.md:4609:isActive: true,��7        isCurrent: currentState == ProjectState.closed,��	   
   ));��    }�h?�    // Cancelled 
> docs\reviews\codex-phase-6-r1.md:4610:(edge case #2)��1    if (currentState == ProjectState.cancelled) {��!      
entries.add(_TimelineEntry(��)        
> docs\reviews\codex-phase-6-r1.md:4611:label: strings.timelineCancelled,��9        timestamp: project.closedAt ?? 
project.updatedAt,��        isActive: 
> docs\reviews\codex-phase-6-r1.md:4612:true,��        isCurrent: true,��	      ));��    }�h?�7    // If no entries 
(draft only), show the draft state��    
> docs\reviews\codex-phase-6-r1.md:4613:if (entries.isEmpty) {��!      entries.add(_TimelineEntry(��%        label: 
strings.timelineDraft,��%        
  docs\reviews\codex-phase-6-r1.md:4614:timestamp: project.createdAt,��        isActive: true,��        isCurrent: 
true,��	      ));��    }�h?�    return 
  docs\reviews\codex-phase-6-r1.md:4615:entries;��  }�h?�A  Widget _buildLineItems(BuildContext context, Project 
project) {��%    final theme = 
  docs\reviews\codex-phase-6-r1.md:4616:context.yugmaTheme;��    return Container(��       decoration: 
BoxDecoration(��!        color: theme.shopSurface,��<  
  docs\reviews\codex-phase-6-r1.md:4632:locale-aware via AppStrings.��F  static String _stateLabel(ProjectState state, 
AppStrings strings) =>��      switch 
> docs\reviews\codex-phase-6-r1.md:4633:(state) {��6        ProjectState.draft => strings.stateBadgeDraft,��B        
ProjectState.negotiating => 
  docs\reviews\codex-phase-6-r1.md:4634:strings.stateBadgeNegotiating,��>        ProjectState.committed => 
strings.stateBadgeCommitted,��4        
  docs\reviews\codex-phase-6-r1.md:4635:ProjectState.paid => strings.stateBadgePaid,��@        ProjectState.delivering 
=> strings.stateBadgeDelivering,��,     
  docs\reviews\codex-phase-6-r1.md:4636:   ProjectState.awaitingVerification =>��1          
strings.stateBadgeAwaitingVerification,��8        
> docs\reviews\codex-phase-6-r1.md:4637:ProjectState.closed => strings.stateBadgeClosed,��>        
ProjectState.cancelled => strings.stateBadgeCancelled,��   
  docs\reviews\codex-phase-6-r1.md:4638:   };�h?hNh?ehtKhuK hvKhwKubhxj�g  hy]�u}�(j�g  �j�g  K
  docs\reviews\codex-phase-6-r1.md:4639:.serena\cache\dart\document_symbols.pkl:1274:        );��      }��      
return item;��    }).toList();�h?�    // 
  docs\reviews\codex-phase-6-r1.md:4640:Optimistic update.��A    state = AsyncData(current.copyWith(lineItems: 
updatedItems));�h?�J    await 
> docs\reviews\codex-phase-6-r1.md:4641:_updateDraftLineItems(current.project!.projectId, updatedItems);��  }�h?�P  
/// Re-insert a previously removed line 
  docs\reviews\codex-phase-6-r1.md:4642:item (undo action from swipe dismiss).��  ///��H  /// C3.2 AC #2: supports 
the undo snackbar. If the project was 
> docs\reviews\codex-phase-6-r1.md:4643:deleted��=  /// (last-item removal), this re-creates the draft project.��8  
Future<void> undoRemoveLineItem(LineItem 
  docs\reviews\codex-phase-6-r1.md:4644:item) async {��&    final current = state.valueOrNull;��     if (current == 
null) return;�h?�6    final updatedItems = 
  docs\reviews\codex-phase-6-r1.md:4645:[...current.lineItems, item];�h?�    // Optimistic update.��A    state = 
AsyncData(current.copyWith(lineItems: 
  docs\reviews\codex-phase-6-r1.md:4646:updatedItems));�h?�"    if (current.project == null) {��D      // The project 
was deleted (AC #5 triggered) — 
> docs\reviews\codex-phase-6-r1.md:4647:re-create it.��.      await _createDraftProject(updatedItems);��    } else 
{��L      await 
> docs\reviews\codex-phase-6-r1.md:4648:_updateDraftLineItems(current.project!.projectId, updatedItems);��    }��  
}�h?�=  /// Cancel the draft project 
> docs\reviews\codex-phase-6-r1.md:4649:entirely (draft -> cancelled).��$  Future<void> cancelDraft() async {��&    
final current = state.valueOrNull;��;    
  docs\reviews\codex-phase-6-r1.md:4650:if (current == null || current.project == null) return;�h?�;    final shopId = 
  docs\reviews\codex-phase-6-r1.md:4651:ref.read(shopIdProviderProvider).shopId;��$    final projectRepo = 
ProjectRepo(��,      firestore: 
  docs\reviews\codex-phase-6-r1.md:4652:FirebaseFirestore.instance,��-      shopIdProvider: ShopIdProvider(shopId),�� 
   );�h?�/    await 
> docs\reviews\codex-phase-6-r1.md:4653:projectRepo.applyCustomerCancelPatch(��!      current.project!.projectId,��)   
   const 
> docs\reviews\codex-phase-6-r1.md:4654:ProjectCustomerCancelPatch(),��    );�h?�    // Reset draft state.��F    
state = const AsyncData(DraftState(project: 
  docs\reviews\codex-phase-6-r1.md:4655:null, lineItems: []));��  }�h?�P  // 
---------------------------------------------------------------------------��  
  docs\reviews\codex-phase-6-r1.md:4656:// Private helpers��P  // 
---------------------------------------------------------------------------�h?�@  
> docs\reviews\codex-phase-6-r1.md:4657:Future<void> _createDraftProject(List<LineItem> items) async {��@    final 
authProvider = 
  docs\reviews\codex-phase-6-r1.md:4658:ref.read(authProviderInstanceProvider);��*    final user = 
authProvider.currentUser;��    if (user == null) 
  docs\reviews\codex-phase-6-r1.md:4659:return;�h?�;    final shopId = ref.read(shopIdProviderProvider).shopId;��1    
final firestore = 
  docs\reviews\codex-phase-6-r1.md:4660:FirebaseFirestore.instance;�h?�$    final projectId = _generateId();��    
final now = DateTime.now();�h?�H    // C3.2 
  docs\reviews\codex-phase-6-r1.md:4663:projectId,��      'shopId': shopId,��      'customerId': user.uid,��      
'customerUid': user.uid,��      'state': 
> docs\reviews\codex-phase-6-r1.md:4664:'draft',��!      'totalAmount': totalAmount,��       'amountReceivedByShop': 
0,��%      'lineItemsCount': 
  docs\reviews\codex-phase-6-r1.md:4665:items.length,��9      'lineItems': items.map((e) => e.toJson()).toList(),��"   
   'unreadCountForCustomer': 0,��$      
  docs\reviews\codex-phase-6-r1.md:4666:'unreadCountForShopkeeper': 0,��0      'createdAt': 
FieldValue.serverTimestamp(),��0      'updatedAt': 
  docs\reviews\codex-phase-6-r1.md:4667:FieldValue.serverTimestamp(),��    };�h?�    await firestore��        
.collection('shops')��        
> docs\reviews\codex-phase-6-r1.md:4668:.doc(shopId)��        .collection('projects')��        .doc(projectId)��    
    .set(projectData);�h?�K    // P2.1 
  docs\reviews\codex-phase-6-r1.md:4669:AC #1: auto-create DecisionCircle when feature flag is enabled.��E    // 
decisionCircleEnabled is a Remote Config flag 
  docs\reviews\codex-phase-6-r1.md:4670:(default: true).��/    // Check via FirebaseRemoteConfig.instance.��3    final 
dcEnabled = 
  docs\reviews\codex-phase-6-r1.md:4671:FirebaseRemoteConfig.instance��5        
.getBool(FeatureFlags.decisionCircleEnabled);��    if (dcEnabled) {��      
  docs\reviews\codex-phase-6-r1.md:4682:AuthProvider implementations are normalized to one��L/// of these codes so 
screens can route on a stable enum instead 
> docs\reviews\codex-phase-6-r1.md:4683:of catching��!/// provider-specific exceptions.��enum AuthErrorCode {��O  /// 
User cancelled the flow (closed the OTP 
> docs\reviews\codex-phase-6-r1.md:4684:dialog, dismissed Google picker).��  cancelled,�h?�+  /// Code typed by the 
user did not match.��  invalidCode,�h?�( 
  docs\reviews\codex-phase-6-r1.md:4685: /// Code expired before user typed it.��  codeExpired,�h?�6  /// Phone 
number was malformed (failed E.164 check).�� 
  docs\reviews\codex-phase-6-r1.md:4686: invalidPhoneNumber,�h?�M  /// Phone-auth daily quota exhausted (Firebase 
10k/mo or MSG91 budget cap).��  
  docs\reviews\codex-phase-6-r1.md:4687:quotaExhausted,�h?�  /// Network unavailable.��
> docs\reviews\codex-phase-6-r1.md:4688:.serena\cache\dart\document_symbols.pkl:1469:j��  �	
cancelled�j��  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuj�
  docs\reviews\codex-phase-6-r1.md:4689:�  }�(j��  }�(j��  Kj��  K�uj��  }�(j��  Kj��  K�uuh"}�(h$�hfile:///C:/Alok/B
usiness%20Projects/Almira-Project/packag
  docs\reviews\codex-phase-6-r1.md:4690:es/lib_core/lib/src/adapters/auth_provider.dart�h&jِ  h'�^C:\Alok\Business 
Projects\Almira-Project\packages\lib_core\li
  docs\reviews\codex-phase-6-r1.md:4691:b\src\adapters\auth_provider.dart�h)j��  uh*h,)��}�(h/j��  htK�huKhvK�hwKubhx
jՐ  hy]�u}�(j��  �j��  K
  docs\reviews\codex-phase-6-r1.md:4692:.serena\cache\dart\document_symbols.pkl:1505:        e,��      );��    
}�h?�    if (googleUser == null) {��#      
> docs\reviews\codex-phase-6-r1.md:4693:// User dismissed the picker.��       throw const AuthException(��         
AuthErrorCode.cancelled,��+        'Google 
> docs\reviews\codex-phase-6-r1.md:4694:sign-in cancelled by user',��      );��    }�h?�>    // Step 2 — Fetch the 
Google auth tokens. Can also throw��C    
  docs\reviews\codex-phase-6-r1.md:4695:// google_sign_in platform errors if the Google account is in a��9    // weird 
state (revoked refresh token, network 
  docs\reviews\codex-phase-6-r1.md:4696:flap).��0    final GoogleSignInAuthentication googleAuth;��	    try {��3      
googleAuth = await 
  docs\reviews\codex-phase-6-r1.md:4697:googleUser.authentication;��    } on Object catch (e, st) {��H      
_log.severe('GoogleSignInAccount.authentication 
  docs\reviews\codex-phase-6-r1.md:4723:CommsChannelErrorCode.unauthorized;��      case 'unavailable':��      case 
'deadline-exceeded':��      case 
> docs\reviews\codex-phase-6-r1.md:4724:'cancelled':��-        return CommsChannelErrorCode.network;��!      case 
'failed-precondition':��      case 
  docs\reviews\codex-phase-6-r1.md:4725:'invalid-argument':��      case 'already-exists':��0        return 
CommsChannelErrorCode.sendFailed;��      
  docs\reviews\codex-phase-6-r1.md:4726:default:��-        return CommsChannelErrorCode.unknown;��    }��  
}�hNh?ehtK 
  docs\reviews\codex-phase-6-r1.md:4727:huKhvK%hwK?ubhxjl�  hy]�u}�(jp�  �js�  Kjt�  �
  docs\reviews\codex-phase-6-r1.md:4751:return MediaStoreErrorCode.quotaExhausted;��*      case 
'storage/retry-limit-exceeded':��"      case 
> docs\reviews\codex-phase-6-r1.md:4752:'retry-limit-exceeded':��      case 'storage/canceled':��      case 
'canceled':��+        return 
  docs\reviews\codex-phase-6-r1.md:4753:MediaStoreErrorCode.network;��&      case 'storage/invalid-checksum':��      
case 'invalid-checksum':��&      case 
  docs\reviews\codex-phase-6-r1.md:4754:'storage/invalid-argument':��      case 'invalid-argument':��0        return 
MediaStoreErrorCode.uploadFailed;��     
  docs\reviews\codex-phase-6-r1.md:4755: default:��+        return MediaStoreErrorCode.unknown;��    }��  
}�hNh?ehtK*huKhvK1hwK@ubhxjԢ  hy]�u}�(jآ  �jۢ  Kj
  docs\reviews\codex-phase-6-r1.md:4935:        final proj = Project(
> docs\reviews\codex-phase-6-r1.md:4936:          projectId: 'p1',
  docs\reviews\codex-phase-6-r1.md:4937:          shopId: 'sunil-trading-company',
  docs\reviews\codex-phase-6-r1.md:4938:          customerId: 'c1',
  docs\reviews\codex-phase-6-r1.md:4939:          customerUid: 'uid-1',
  docs\reviews\codex-phase-6-r1.md:4948:          shopId: 'sunil-trading-company',
> docs\reviews\codex-phase-6-r1.md:4949:          projectId: 'p1',
  docs\reviews\codex-phase-6-r1.md:4950:          customerUid: 'uid-1',
  docs\reviews\codex-phase-6-r1.md:4951:          customerDisplayName: 'Test',
  docs\reviews\codex-phase-6-r1.md:4952:          participantUids: const ['uid-1'],
  docs\reviews\codex-phase-6-r1.md:5013:  packages\lib_core\test\cross_tenant_integrity_test.dart:294:
> docs\reviews\codex-phase-6-r1.md:5014:  packages\lib_core\test\cross_tenant_integrity_test.dart:295:      
test('applyOperatorRevertPatch writes audit row 
  docs\reviews\codex-phase-6-r1.md:5015:scoped to caller shopId (Phase 6)', () async {
> docs\reviews\codex-phase-6-r1.md:5016:  packages\lib_core\test\cross_tenant_integrity_test.dart:296:        // 
Cross-tenant shape invariant: the audit row 
  docs\reviews\codex-phase-6-r1.md:5017:written by
  docs\reviews\codex-phase-6-r1.md:5018:  packages\lib_core\test\cross_tenant_integrity_test.dart:297:        // 
applyOperatorRevertPatch must live under the 
  docs\reviews\codex-phase-6-r1.md:5019:SAME shopId path
  docs\reviews\codex-phase-6-r1.md:5038:// Tests applyCustomerCommitPatch against fake_cloud_firestore to verify:
> docs\reviews\codex-phase-6-r1.md:5039://   1. Happy path: draft â†’ committed transition
  docs\reviews\codex-phase-6-r1.md:5040://   2. Triple Zero invariant: amountReceivedByShop == totalAmount
> docs\reviews\codex-phase-6-r1.md:5041://   3. State precondition: rejects non-draft/negotiating states
  docs\reviews\codex-phase-6-r1.md:5042://   4. Total amount computed from server-side line items
  docs\reviews\codex-phase-6-r1.md:5043:// 
=============================================================================
  docs\reviews\codex-phase-6-r1.md:5044:
  docs\reviews\codex-phase-6-r1.md:5070:
> docs\reviews\codex-phase-6-r1.md:5071:  /// Helper: seed a draft project with line items.
> docs\reviews\codex-phase-6-r1.md:5072:  Future<String> seedDraftProject({
  docs\reviews\codex-phase-6-r1.md:5073:    required List<Map<String, dynamic>> lineItems,
> docs\reviews\codex-phase-6-r1.md:5074:    String state = 'draft',
  docs\reviews\codex-phase-6-r1.md:5075:  }) async {
  docs\reviews\codex-phase-6-r1.md:5076:    final ref = projectsCol.doc();
  docs\reviews\codex-phase-6-r1.md:5077:    await ref.set({
  docs\reviews\codex-phase-6-r1.md:5097:  group('applyCustomerCommitPatch', () {
> docs\reviews\codex-phase-6-r1.md:5098:    test('transitions draft â†’ committed with correct totalAmount', () async {
> docs\reviews\codex-phase-6-r1.md:5099:      final projectId = await seedDraftProject(
  docs\reviews\codex-phase-6-r1.md:5100:        lineItems: [
  docs\reviews\codex-phase-6-r1.md:5101:          {
  docs\reviews\codex-phase-6-r1.md:5102:            'lineItemId': 'li-1',
  docs\reviews\codex-phase-6-r1.md:5140:        () async {
> docs\reviews\codex-phase-6-r1.md:5141:      final projectId = await seedDraftProject(
  docs\reviews\codex-phase-6-r1.md:5142:        lineItems: [
  docs\reviews\codex-phase-6-r1.md:5143:          {
  docs\reviews\codex-phase-6-r1.md:5144:            'lineItemId': 'li-1',
  docs\reviews\codex-phase-6-r1.md:5161:      // Phase 3: amountReceivedByShop is NOT set by the commit patch. The
> docs\reviews\codex-phase-6-r1.md:5162:      // field stays at whatever createDraft seeded (0). The Triple Zero
  docs\reviews\codex-phase-6-r1.md:5163:      // invariant is now non-trivial — it is only satisfied when the
  docs\reviews\codex-phase-6-r1.md:5164:      // operator confirms the money has actually been received via
  docs\reviews\codex-phase-6-r1.md:5165:      // applyOperatorMarkPaidPatch. Use ?? 0 to tolerate fake_cloud_firestore
  docs\reviews\codex-phase-6-r1.md:5173:    test('rejects commit on Project in committed state', () async {
> docs\reviews\codex-phase-6-r1.md:5174:      final projectId = await seedDraftProject(
  docs\reviews\codex-phase-6-r1.md:5175:
  docs\reviews\codex-phase-6-r1.md:5176:exec
  docs\reviews\codex-phase-6-r1.md:5177:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git 
diff --unified=0 4a928454801d4cabb0df9c1ca4513d50451768f9 -- firestore.rules 
packages/lib_core/lib/src/repositories/project_repo.dart tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business 
Projects\Almira-Project
  docs\reviews\codex-phase-6-r1.md:5184:+                           // Same-state OR forward state transition through 
the
> docs\reviews\codex-phase-6-r1.md:5185:+                           // canonical state machine (excluding any → draft).
  docs\reviews\codex-phase-6-r1.md:5186:@@ -632,4 +634,29 @@ service cloud.firestore {
  docs\reviews\codex-phase-6-r1.md:5187:-                           || isValidProjectStateTransition(
  docs\reviews\codex-phase-6-r1.md:5188:-                                resource.data.state,
  docs\reviews\codex-phase-6-r1.md:5194:+                               )
> docs\reviews\codex-phase-6-r1.md:5195:+                               && request.resource.data.state != 'draft')
  docs\reviews\codex-phase-6-r1.md:5196:+                           ||
> docs\reviews\codex-phase-6-r1.md:5197:+                           // Phase 6 revert path. Target state is 'draft', 
source
> docs\reviews\codex-phase-6-r1.md:5198:+                           // is anything else (any reachable post-draft 
state).
  docs\reviews\codex-phase-6-r1.md:5199:+                           // Lifts the isValidProjectStateTransition 
restriction —
  docs\reviews\codex-phase-6-r1.md:5200:+                           // operator may revert from paid / delivering / 
closed /
  docs\reviews\codex-phase-6-r1.md:5201:+                           // awaiting_verification, not only negotiating /
  docs\reviews\codex-phase-6-r1.md:5202:+                           // committed. Strict required fields:
> docs\reviews\codex-phase-6-r1.md:5203:+                           //   - revertedByUid == caller (audit identity)
  docs\reviews\codex-phase-6-r1.md:5204:+                           //   - revertReason present
  docs\reviews\codex-phase-6-r1.md:5205:+                           //   - amountReceivedByShop == 0   (Triple Zero 
reset)
  docs\reviews\codex-phase-6-r1.md:5206:+                           //   - paidAt / committedAt / deliveredAt / 
closedAt
  docs\reviews\codex-phase-6-r1.md:5207:+                           //     all == null
> docs\reviews\codex-phase-6-r1.md:5208:+                           // The audit row at /shops/{shopId}/system/
> docs\reviews\codex-phase-6-r1.md:5209:+                           // project_reverts/history/{auditId} is best-effort
  docs\reviews\codex-phase-6-r1.md:5210:+                           // (see that rule); rules cannot force its 
creation.
> docs\reviews\codex-phase-6-r1.md:5211:+                           (request.resource.data.state == 'draft'
> docs\reviews\codex-phase-6-r1.md:5212:+                            && resource.data.state != 'draft'
  docs\reviews\codex-phase-6-r1.md:5213:+                            && request.resource.data.revertedByUid == 
request.auth.uid
  docs\reviews\codex-phase-6-r1.md:5214:+                            && 'revertReason' in request.resource.data
  docs\reviews\codex-phase-6-r1.md:5215:+                            && request.resource.data.amountReceivedByShop == 0
  docs\reviews\codex-phase-6-r1.md:5222:+      // ---------------------------------------------------------------------
> docs\reviews\codex-phase-6-r1.md:5223:+      // /shops/{shopId}/system/project_reverts/history/{auditId} — Phase 6
  docs\reviews\codex-phase-6-r1.md:5224:+      //
> docs\reviews\codex-phase-6-r1.md:5225:+      // Append-only audit trail for operator revert events. Written
  docs\reviews\codex-phase-6-r1.md:5226:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
  docs\reviews\codex-phase-6-r1.md:5227:+      // transaction as the project state change.
  docs\reviews\codex-phase-6-r1.md:5228:+      //
  docs\reviews\codex-phase-6-r1.md:5230:+      // operator using applyOperatorRevertPatch produces both the project
> docs\reviews\codex-phase-6-r1.md:5231:+      // state change AND the audit row atomically. A hostile operator
  docs\reviews\codex-phase-6-r1.md:5232:+      // reaching the REST API directly can write the project state change
> docs\reviews\codex-phase-6-r1.md:5233:+      // without writing the audit row — rules cannot force creation of a
  docs\reviews\codex-phase-6-r1.md:5234:+      // sibling document. Append-only protections (`update, delete: if
  docs\reviews\codex-phase-6-r1.md:5235:+      // false`) make tampering with existing rows impossible. Authoritative
> docs\reviews\codex-phase-6-r1.md:5236:+      // audit requires a Firestore-trigger Cloud Function on /projects
  docs\reviews\codex-phase-6-r1.md:5237:+      // onDocumentUpdated; queued for Phase 9+.
  docs\reviews\codex-phase-6-r1.md:5238:+      // ---------------------------------------------------------------------
  docs\reviews\codex-phase-6-r1.md:5239:+
  docs\reviews\codex-phase-6-r1.md:5242:+
> docs\reviews\codex-phase-6-r1.md:5243:+        match /history/{auditId} {
  docs\reviews\codex-phase-6-r1.md:5244:+          allow read: if isYugmaAdmin() || isShopOperator(shopId);
  docs\reviews\codex-phase-6-r1.md:5245:+          allow create: if isShopOperator(shopId)
  docs\reviews\codex-phase-6-r1.md:5246:+                        && shopIsWritable(shopId)
  docs\reviews\codex-phase-6-r1.md:5249:+                        && request.resource.data.keys().hasOnly([
> docs\reviews\codex-phase-6-r1.md:5250:+                             'auditId', 'projectId', 'shopId', 
'revertedByUid',
  docs\reviews\codex-phase-6-r1.md:5251:+                             'reason', 'previousState',
  docs\reviews\codex-phase-6-r1.md:5252:+                             'previousAmountReceivedByShop', 'revertedAt'
  docs\reviews\codex-phase-6-r1.md:5253:+                           ]);
  docs\reviews\codex-phase-6-r1.md:5261:@@ -294,0 +295,72 @@ class ProjectRepo {
> docs\reviews\codex-phase-6-r1.md:5262:+  /// Operator's typed revert: any reachable post-draft state → draft.
  docs\reviews\codex-phase-6-r1.md:5263:+  ///
  docs\reviews\codex-phase-6-r1.md:5264:+  /// Phase 6: replaces the implicit "operator can write {state, 
revertedByUid,
  docs\reviews\codex-phase-6-r1.md:5265:+  /// revertReason} via applyOperatorPatch" path with a transactional method
  docs\reviews\codex-phase-6-r1.md:5266:+  /// that nulls every downstream timestamp + the Triple Zero field, and
> docs\reviews\codex-phase-6-r1.md:5267:+  /// writes a best-effort audit row to
> docs\reviews\codex-phase-6-r1.md:5268:+  /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
  docs\reviews\codex-phase-6-r1.md:5269:+  /// transaction as the project state change.
  docs\reviews\codex-phase-6-r1.md:5270:+  ///
> docs\reviews\codex-phase-6-r1.md:5271:+  /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
  docs\reviews\codex-phase-6-r1.md:5272:+  /// authoritative. A cooperating operator using this method produces both
  docs\reviews\codex-phase-6-r1.md:5273:+  /// writes atomically. A hostile operator reaching the Firestore REST API
> docs\reviews\codex-phase-6-r1.md:5274:+  /// directly can write the project state change without writing the audit
  docs\reviews\codex-phase-6-r1.md:5275:+  /// row — security rules cannot force creation of a sibling document.
  docs\reviews\codex-phase-6-r1.md:5276:+  /// Append-only protections (`update, delete: if false` on the history
  docs\reviews\codex-phase-6-r1.md:5277:+  /// collection) make tampering with existing rows impossible. If
> docs\reviews\codex-phase-6-r1.md:5278:+  /// authoritative audit is required, plan a Firestore-trigger Cloud
  docs\reviews\codex-phase-6-r1.md:5279:+  /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
  docs\reviews\codex-phase-6-r1.md:5280:+  ///
  docs\reviews\codex-phase-6-r1.md:5281:+  /// Throws [ProjectRepoException] with codes:
  docs\reviews\codex-phase-6-r1.md:5282:+  ///   - 'not-found': project does not exist
> docs\reviews\codex-phase-6-r1.md:5283:+  ///   - 'invalid-state-transition': source state is already draft
  docs\reviews\codex-phase-6-r1.md:5284:+  Future<void> applyOperatorRevertPatch(
  docs\reviews\codex-phase-6-r1.md:5285:+    String projectId,
  docs\reviews\codex-phase-6-r1.md:5286:+    ProjectOperatorRevertPatch patch,
  docs\reviews\codex-phase-6-r1.md:5288:+    final ref = _projectsCollection().doc(projectId);
> docs\reviews\codex-phase-6-r1.md:5289:+    final auditRef = _firestore
  docs\reviews\codex-phase-6-r1.md:5290:+        .collection('shops')
  docs\reviews\codex-phase-6-r1.md:5291:+        .doc(_shopIdProvider.shopId)
  docs\reviews\codex-phase-6-r1.md:5292:+        .collection('system')
  docs\reviews\codex-phase-6-r1.md:5305:+      final currentState = data['state'] as String?;
> docs\reviews\codex-phase-6-r1.md:5306:+      if (currentState == 'draft') {
  docs\reviews\codex-phase-6-r1.md:5307:+        throw ProjectRepoException(
  docs\reviews\codex-phase-6-r1.md:5308:+          'invalid-state-transition',
> docs\reviews\codex-phase-6-r1.md:5309:+          'Cannot revert from $currentState — project is already in draft',
  docs\reviews\codex-phase-6-r1.md:5310:+        );
  docs\reviews\codex-phase-6-r1.md:5311:+      }
  docs\reviews\codex-phase-6-r1.md:5312:+      previousState = currentState;
  docs\reviews\codex-phase-6-r1.md:5317:+
> docs\reviews\codex-phase-6-r1.md:5318:+      txn.set(auditRef, <String, dynamic>{
> docs\reviews\codex-phase-6-r1.md:5319:+        'auditId': auditRef.id,
  docs\reviews\codex-phase-6-r1.md:5320:+        'projectId': projectId,
  docs\reviews\codex-phase-6-r1.md:5321:+        'shopId': _shopIdProvider.shopId,
  docs\reviews\codex-phase-6-r1.md:5322:+        'revertedByUid': patch.revertedByUid,
  docs\reviews\codex-phase-6-r1.md:5340:+  // 
===========================================================================
> docs\reviews\codex-phase-6-r1.md:5341:+  // Phase 6 — operator revert path (rule + best-effort audit subcollection)
  docs\reviews\codex-phase-6-r1.md:5342:+  //
  docs\reviews\codex-phase-6-r1.md:5343:+  // Tightens the /projects update operator branch's revert sub-branch to
  docs\reviews\codex-phase-6-r1.md:5344:+  // require revertedByUid==caller, revertReason present, and all downstream
  docs\reviews\codex-phase-6-r1.md:5345:+  // timestamps + amountReceivedByShop nulled/zeroed. Adds a new append-only
> docs\reviews\codex-phase-6-r1.md:5346:+  // /shops/{shopId}/system/project_reverts/history/{auditId} subcollection.
  docs\reviews\codex-phase-6-r1.md:5347:+  // 
===========================================================================
  docs\reviews\codex-phase-6-r1.md:5348:+
  docs\reviews\codex-phase-6-r1.md:5349:+  describe('Phase 6 — operator revert path', () => {
  docs\reviews\codex-phase-6-r1.md:5377:+        db.doc('shops/shop_1/projects/r1').update({
> docs\reviews\codex-phase-6-r1.md:5378:+          state: 'draft',
  docs\reviews\codex-phase-6-r1.md:5379:+          amountReceivedByShop: 0,
  docs\reviews\codex-phase-6-r1.md:5380:+          paidAt: null,
  docs\reviews\codex-phase-6-r1.md:5381:+          committedAt: null,
  docs\reviews\codex-phase-6-r1.md:5395:+        db.doc('shops/shop_1/projects/r2').update({
> docs\reviews\codex-phase-6-r1.md:5396:+          state: 'draft',
  docs\reviews\codex-phase-6-r1.md:5397:+          amountReceivedByShop: 0,
  docs\reviews\codex-phase-6-r1.md:5398:+          // paidAt left non-null — must be denied
  docs\reviews\codex-phase-6-r1.md:5399:+          paidAt: new Date(),
  docs\reviews\codex-phase-6-r1.md:5409:+
> docs\reviews\codex-phase-6-r1.md:5410:+    test('Phase 6 — operator can revert from paid (any reachable post-draft 
state, no false positive)', async () => {
> docs\reviews\codex-phase-6-r1.md:5411:+      // Pre-Phase-6, paid → draft was blocked by 
isValidProjectStateTransition
  docs\reviews\codex-phase-6-r1.md:5412:+      // (only paid → delivering/closed allowed). Phase 6 lifts that for the
  docs\reviews\codex-phase-6-r1.md:5413:+      // revert path.
  docs\reviews\codex-phase-6-r1.md:5414:+      await seedProject('shop_1', 'r2-paid', 'paid');
  docs\reviews\codex-phase-6-r1.md:5417:+        db.doc('shops/shop_1/projects/r2-paid').update({
> docs\reviews\codex-phase-6-r1.md:5418:+          state: 'draft',
  docs\reviews\codex-phase-6-r1.md:5419:+          amountReceivedByShop: 0,
  docs\reviews\codex-phase-6-r1.md:5420:+          paidAt: null,
  docs\reviews\codex-phase-6-r1.md:5421:+          committedAt: null,
  docs\reviews\codex-phase-6-r1.md:5430:+
> docs\reviews\codex-phase-6-r1.md:5431:+    test('Phase 6 — operator revert audit row create succeeds when caller is 
operator', async () => {
  docs\reviews\codex-phase-6-r1.md:5432:+      const db = ctxAsShopOperator('shop_1').firestore();
  docs\reviews\codex-phase-6-r1.md:5433:+      await assertSucceeds(
  docs\reviews\codex-phase-6-r1.md:5434:+        db
> docs\reviews\codex-phase-6-r1.md:5435:+          .doc('shops/shop_1/system/project_reverts/history/audit-1')
  docs\reviews\codex-phase-6-r1.md:5436:+          .set({
> docs\reviews\codex-phase-6-r1.md:5437:+            auditId: 'audit-1',
  docs\reviews\codex-phase-6-r1.md:5438:+            projectId: 'r4',
  docs\reviews\codex-phase-6-r1.md:5439:+            shopId: 'shop_1',
  docs\reviews\codex-phase-6-r1.md:5440:+            revertedByUid: 'op-shop_1-owner',
  docs\reviews\codex-phase-6-r1.md:5448:+
> docs\reviews\codex-phase-6-r1.md:5449:+    test('Phase 6 — operator revert audit row update is denied 
(append-only)', async () => {
> docs\reviews\codex-phase-6-r1.md:5450:+      // Seed an audit row (with rules disabled), then attempt to mutate it.
  docs\reviews\codex-phase-6-r1.md:5451:+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  docs\reviews\codex-phase-6-r1.md:5452:+        await ctx
  docs\reviews\codex-phase-6-r1.md:5453:+          .firestore()
> docs\reviews\codex-phase-6-r1.md:5454:+          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  docs\reviews\codex-phase-6-r1.md:5455:+          .set({
> docs\reviews\codex-phase-6-r1.md:5456:+            auditId: 'audit-2',
  docs\reviews\codex-phase-6-r1.md:5457:+            projectId: 'r5',
  docs\reviews\codex-phase-6-r1.md:5458:+            shopId: 'shop_1',
  docs\reviews\codex-phase-6-r1.md:5459:+            revertedByUid: 'op-shop_1-owner',
  docs\reviews\codex-phase-6-r1.md:5468:+        db
> docs\reviews\codex-phase-6-r1.md:5469:+          .doc('shops/shop_1/system/project_reverts/history/audit-2')
  docs\reviews\codex-phase-6-r1.md:5470:+          .update({ reason: 'tampered reason' }),
  docs\reviews\codex-phase-6-r1.md:5471:+      );
  docs\reviews\codex-phase-6-r1.md:5472:+    });
  docs\reviews\codex-phase-6-r1.md:5473:+
> docs\reviews\codex-phase-6-r1.md:5474:+    test('Phase 6 — audit row read by anonymous user is denied', async () => {
> docs\reviews\codex-phase-6-r1.md:5475:+      // Seed an audit row, then try to read as anonymous (no shopId claim,
  docs\reviews\codex-phase-6-r1.md:5476:+      // not yugmaAdmin).
  docs\reviews\codex-phase-6-r1.md:5477:+      await testEnv.withSecurityRulesDisabled(async (ctx) => {
  docs\reviews\codex-phase-6-r1.md:5478:+        await ctx
  docs\reviews\codex-phase-6-r1.md:5479:+          .firestore()
> docs\reviews\codex-phase-6-r1.md:5480:+          .doc('shops/shop_1/system/project_reverts/history/audit-3')
  docs\reviews\codex-phase-6-r1.md:5481:+          .set({
> docs\reviews\codex-phase-6-r1.md:5482:+            auditId: 'audit-3',
  docs\reviews\codex-phase-6-r1.md:5483:+            projectId: 'r6',
  docs\reviews\codex-phase-6-r1.md:5484:+            shopId: 'shop_1',
  docs\reviews\codex-phase-6-r1.md:5485:+            revertedByUid: 'op-shop_1-owner',
  docs\reviews\codex-phase-6-r1.md:5496:+      await assertFails(
> docs\reviews\codex-phase-6-r1.md:5497:+        db.doc('shops/shop_1/system/project_reverts/history/audit-3').get(),
  docs\reviews\codex-phase-6-r1.md:5498:+      );
  docs\reviews\codex-phase-6-r1.md:5499:+    });
  docs\reviews\codex-phase-6-r1.md:5500:+  });
  docs\reviews\codex-phase-6-r1.md:5657:edge cases #1 + #2):
> docs\reviews\codex-phase-6-r1.md:5658:  packages\lib_core\lib\src\repositories\project_repo.dart:16://   4. 
applyCustomerCancelPatch(projectId, 
> docs\reviews\codex-phase-6-r1.md:5659:ProjectCustomerCancelPatch)
  docs\reviews\codex-phase-6-r1.md:5660:  packages\lib_core\lib\src\repositories\project_repo.dart:127:  /// 
Operator-owned field writes. Called only from 
  docs\reviews\codex-phase-6-r1.md:5661:`shopkeeper_app`.
  docs\reviews\codex-phase-6-r1.md:5662:> packages\lib_core\lib\src\repositories\project_repo.dart:128:  Future<void> 
applyOperatorPatch(
  docs\reviews\codex-phase-6-r1.md:5935:    // provisionNewShop / signupNewOperator. Customers â€” both anonymous
> docs\reviews\codex-phase-6-r1.md:5936:    // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
  docs\reviews\codex-phase-6-r1.md:5937:    // they identify themselves via `customerUid == auth.uid` on the document
  docs\reviews\codex-phase-6-r1.md:5938:    // itself, enforced by the per-collection rules above this layer.
  docs\reviews\codex-phase-6-r1.md:5939:    //
  docs\reviews\codex-phase-6-r1.md:5947:    // code path issues one for customer UIDs); without this branch they
> docs\reviews\codex-phase-6-r1.md:5948:    // were blocked from creating new drafts, chat threads, and decision
  docs\reviews\codex-phase-6-r1.md:5949:    // circles. Google-signed callers without a shopId claim remain
  docs\reviews\codex-phase-6-r1.md:5950:    // rejected â€” operators must have their claim provisioned before they
  docs\reviews\codex-phase-6-r1.md:5951:    // reach a write rule.
  docs\reviews\codex-phase-6-r1.md:6018:  firestore.rules:975:                        && 
request.resource.data.keys().hasOnly([
> docs\reviews\codex-phase-6-r1.md:6019:  firestore.rules:976:                             'auditId', 'projectId', 
'shopId', 'revertedByUid',
  docs\reviews\codex-phase-6-r1.md:6020:  firestore.rules:977:                             'reason', 'previousState',
  docs\reviews\codex-phase-6-r1.md:6021:  firestore.rules:978:                             
'previousAmountReceivedByShop', 'revertedAt'
  docs\reviews\codex-phase-6-r1.md:6022:> firestore.rules:992:      allow read: if isYugmaAdmin();
  docs\reviews\codex-phase-6-r1.md:6087:+                           // Same-state OR forward state transition through 
the
> docs\reviews\codex-phase-6-r1.md:6088:+                           // canonical state machine (excluding any â†’ 
draft).
  docs\reviews\codex-phase-6-r1.md:6089:                            request.resource.data.state == resource.data.state
  docs\reviews\codex-phase-6-r1.md:6090:-                           || isValidProjectStateTransition(
  docs\reviews\codex-phase-6-r1.md:6091:-                                resource.data.state,
  docs\reviews\codex-phase-6-r1.md:6097:+                               )
> docs\reviews\codex-phase-6-r1.md:6098:+                               && request.resource.data.state != 'draft')
  docs\reviews\codex-phase-6-r1.md:6099:+                           ||
> docs\reviews\codex-phase-6-r1.md:6100:+                           // Phase 6 revert path. Target state is 'draft', 
source
> docs\reviews\codex-phase-6-r1.md:6101:+                           // is anything else (any reachable post-draft 
state).
  docs\reviews\codex-phase-6-r1.md:6102:+                           // Lifts the isValidProjectStateTransition 
restriction â€”
  docs\reviews\codex-phase-6-r1.md:6103:+                           // operator may revert from paid / delivering / 
closed /
  docs\reviews\codex-phase-6-r1.md:6104:+                           // awaiting_verification, not only negotiating /
  docs\reviews\codex-phase-6-r1.md:6105:+                           // committed. Strict required fields:
> docs\reviews\codex-phase-6-r1.md:6106:+                           //   - revertedByUid == caller (audit identity)
  docs\reviews\codex-phase-6-r1.md:6107:+                           //   - revertReason present
  docs\reviews\codex-phase-6-r1.md:6108:+                           //   - amountReceivedByShop == 0   (Triple Zero 
reset)
  docs\reviews\codex-phase-6-r1.md:6109:+                           //   - paidAt / committedAt / deliveredAt / 
closedAt
  docs\reviews\codex-phase-6-r1.md:6110:+                           //     all == null
> docs\reviews\codex-phase-6-r1.md:6111:+                           // The audit row at /shops/{shopId}/system/
> docs\reviews\codex-phase-6-r1.md:6112:+                           // project_reverts/history/{auditId} is best-effort
  docs\reviews\codex-phase-6-r1.md:6113:+                           // (see that rule); rules cannot force its 
creation.
> docs\reviews\codex-phase-6-r1.md:6114:+                           (request.resource.data.state == 'draft'
> docs\reviews\codex-phase-6-r1.md:6115:+                            && resource.data.state != 'draft'
  docs\reviews\codex-phase-6-r1.md:6116:+                            && request.resource.data.revertedByUid == 
request.auth.uid
  docs\reviews\codex-phase-6-r1.md:6117:+                            && 'revertReason' in request.resource.data
  docs\reviews\codex-phase-6-r1.md:6118:+                            && request.resource.data.amountReceivedByShop == 0
  docs\reviews\codex-phase-6-r1.md:6131:+      // ---------------------------------------------------------------------
> docs\reviews\codex-phase-6-r1.md:6132:+      // /shops/{shopId}/system/project_reverts/history/{auditId} â€” Phase 6
  docs\reviews\codex-phase-6-r1.md:6133:+      //
> docs\reviews\codex-phase-6-r1.md:6134:+      // Append-only audit trail for operator revert events. Written
  docs\reviews\codex-phase-6-r1.md:6135:+      // client-side by ProjectRepo.applyOperatorRevertPatch in the same
  docs\reviews\codex-phase-6-r1.md:6136:+      // transaction as the project state change.
  docs\reviews\codex-phase-6-r1.md:6137:+      //
  docs\reviews\codex-phase-6-r1.md:6139:+      // operator using applyOperatorRevertPatch produces both the project
> docs\reviews\codex-phase-6-r1.md:6140:+      // state change AND the audit row atomically. A hostile operator
  docs\reviews\codex-phase-6-r1.md:6141:+      // reaching the REST API directly can write the project state change
> docs\reviews\codex-phase-6-r1.md:6142:+      // without writing the audit row â€” rules cannot force creation of a
  docs\reviews\codex-phase-6-r1.md:6143:+      // sibling document. Append-only protections (`update, delete: if
  docs\reviews\codex-phase-6-r1.md:6144:+      // false`) make tampering with existing rows impossible. Authoritative
> docs\reviews\codex-phase-6-r1.md:6145:+      // audit requires a Firestore-trigger Cloud Function on /projects
  docs\reviews\codex-phase-6-r1.md:6146:+      // onDocumentUpdated; queued for Phase 9+.
  docs\reviews\codex-phase-6-r1.md:6147:+      // ---------------------------------------------------------------------
  docs\reviews\codex-phase-6-r1.md:6148:+
  docs\reviews\codex-phase-6-r1.md:6151:+
> docs\reviews\codex-phase-6-r1.md:6152:+        match /history/{auditId} {
  docs\reviews\codex-phase-6-r1.md:6153:+          allow read: if isYugmaAdmin() || isShopOperator(shopId);
  docs\reviews\codex-phase-6-r1.md:6154:+          allow create: if isShopOperator(shopId)
  docs\reviews\codex-phase-6-r1.md:6155:+                        && shopIsWritable(shopId)
  docs\reviews\codex-phase-6-r1.md:6158:+                        && request.resource.data.keys().hasOnly([
> docs\reviews\codex-phase-6-r1.md:6159:+                             'auditId', 'projectId', 'shopId', 
'revertedByUid',
  docs\reviews\codex-phase-6-r1.md:6160:+                             'reason', 'previousState',
  docs\reviews\codex-phase-6-r1.md:6161:+                             'previousAmountReceivedByShop', 'revertedAt'
  docs\reviews\codex-phase-6-r1.md:6162:+                           ]);
  docs\reviews\codex-phase-6-r1.md:6176: 
> docs\reviews\codex-phase-6-r1.md:6177:+  /// Operator's typed revert: any reachable post-draft state â†’ draft.
  docs\reviews\codex-phase-6-r1.md:6178:+  ///
  docs\reviews\codex-phase-6-r1.md:6179:+  /// Phase 6: replaces the implicit "operator can write {state, 
revertedByUid,
  docs\reviews\codex-phase-6-r1.md:6180:+  /// revertReason} via applyOperatorPatch" path with a transactional method
  docs\reviews\codex-phase-6-r1.md:6181:+  /// that nulls every downstream timestamp + the Triple Zero field, and
> docs\reviews\codex-phase-6-r1.md:6182:+  /// writes a best-effort audit row to
> docs\reviews\codex-phase-6-r1.md:6183:+  /// `/shops/{shopId}/system/project_reverts/history/{auditId}` in the SAME
  docs\reviews\codex-phase-6-r1.md:6184:+  /// transaction as the project state change.
  docs\reviews\codex-phase-6-r1.md:6185:+  ///
> docs\reviews\codex-phase-6-r1.md:6186:+  /// Audit subcollection scope: BEST-EFFORT defense-in-depth, NOT
  docs\reviews\codex-phase-6-r1.md:6187:+  /// authoritative. A cooperating operator using this method produces both
  docs\reviews\codex-phase-6-r1.md:6188:+  /// writes atomically. A hostile operator reaching the Firestore REST API
> docs\reviews\codex-phase-6-r1.md:6189:+  /// directly can write the project state change without writing the audit
  docs\reviews\codex-phase-6-r1.md:6190:+  /// row â€” security rules cannot force creation of a sibling document.
  docs\reviews\codex-phase-6-r1.md:6191:+  /// Append-only protections (`update, delete: if false` on the history
  docs\reviews\codex-phase-6-r1.md:6192:+  /// collection) make tampering with existing rows impossible. If
> docs\reviews\codex-phase-6-r1.md:6193:+  /// authoritative audit is required, plan a Firestore-trigger Cloud
  docs\reviews\codex-phase-6-r1.md:6194:+  /// Function on `/projects` `onDocumentUpdated` (Phase 9+).
  docs\reviews\codex-phase-6-r1.md:6195:+  ///
  docs\reviews\codex-phase-6-r1.md:6196:+  /// Throws [ProjectRepoException] with codes:
  docs\reviews\codex-phase-6-r1.md:6197:+  ///   - 'not-found': project does not exist
> docs\reviews\codex-phase-6-r1.md:6198:+  ///   - 'invalid-state-transition': source state is already draft
  docs\reviews\codex-phase-6-r1.md:6199:+  Future<void> applyOperatorRevertPatch(
  docs\reviews\codex-phase-6-r1.md:6200:+    String projectId,
  docs\reviews\codex-phase-6-r1.md:6201:
  docs\reviews\codex-phase-6-r1.md:6202:exec
> docs\reviews\codex-phase-6-r1.md:6203:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"Select-String -Path docs\\reviews\\codex-phase-6-r1.md -Pattern 'findings|overall|P[0-3]|audit|draft|cancel' -Context 
1,3 | Select-Object -Last 120" in C:\Alok\Business Projects\Almira-Project



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\tools
 succeeded in 1548ms:

> yugma-dukaan-tools@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'dart test test/repositories/project_repo_test.dart' in C:\Alok\Business Projects\Almira-Project\packages\lib_core
2026-05-02T00:47:55.537973Z ERROR codex_core::tools::router: error=Exit code: 124
Wall time: 120.2 seconds
Output:
command timed out after 120202 milliseconds

 exited 124 in 120202ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Process dart -ErrorAction SilentlyContinue | Select-Object Id,ProcessName,CPU,StartTime' in C:\Alok\Business Projects\Almira-Project
2026-05-02T00:48:00.788560Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 445ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path packages\\lib_core\\lib\\src\\models\\project.dart -Pattern \"revert|reverted\" -Context 2,4" in C:\Alok\Business Projects\Almira-Project
 succeeded in 402ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path packages\\lib_core\\lib\\src\\models\\project.freezed.dart,packages\\lib_core\\lib\\src\\models\\project.g.dart -Pattern \"revert\"" in C:\Alok\Business Projects\Almira-Project
 succeeded in 412ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"ProjectOperatorRevertPatch\\|revert.*draft\\|committed.*draft\\|cancelled\" -- ':"'!*.freezed.dart'"' ':"'!*.g.dart'"'" in C:\Alok\Business Projects\Almira-Project
 succeeded in 435ms:
CONTRIBUTING.md:40:- `ProjectCustomerCancelPatch` — the one customer cross-partition mutation (draft → cancelled, gated by rule on `state == 'draft'`)
CONTRIBUTING.md:41:- `ProjectOperatorRevertPatch` — the operator cross-partition mutation (committed → draft with audit log)
CONTRIBUTING.md:57:- `shopkeeper_app` imports **only** `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
_bmad-output/planning-artifacts/epics-and-stories.md:690:1. **B1.13** — Devanagari invoice visual design (Tiro Devanagari Hindi header, Mukta-italic signature approximation per Constraint 4 font stack, DM Mono numerics, page break for >10 line items, cancelled/paused watermark states, share sheet interaction).
_bmad-output/planning-artifacts/frontend-design-bundle/README.md:90:| `walking-skeleton.html` | **23 mockups** (v1.1 — 17 original Walking Skeleton screens + **6 new v1.1 surfaces**) + elder tier preview + design rationale + color token swatches | A single comprehensive HTML file rendering every Walking Skeleton screen in default tier, plus the elder tier preview, plus the 6 new surfaces added in v1.1 (B1.13 receipt paid + cancelled/udhaar/fallback, C3.12 deactivation banner+FAQ, S4.17 NPS card, S4.19 3-tap deactivation flow + reversal card, S4.16 media spend tile with 4 states + asterisk, S4.10 udhaar reminder affordances with undo micro-toast). Self-contained — no build step, no dependencies, no JS framework. Paste-ready HTML/CSS. ~3300 lines (v1.1). |
_bmad-output/planning-artifacts/frontend-design-bundle/README.md:97:| 18b | `s18b` | B1.13 receipt — cancelled + udhaar-open + no-name fallback | B1.13 | States #36 `रद्द` watermark, #37 `बाकी:` line, #38 `ग्राहक` fallback |
_bmad-output/planning-artifacts/frontend-design-bundle/README.md:458:1. **B1.13 Devanagari invoice template** — new `invoice_template.dart` file with `InvoiceTemplate` + `InvoiceTextOnlyFallback` widgets. Full typographic hierarchy from §4.11 table: Tiro Devanagari Hindi 32pt header, Mukta body/line-items, DM Mono numerics, Mukta-italic 24pt signature. 7 state variants: paid / cancelled watermark / udhaar-open `बाकी:` / no-name `ग्राहक` fallback / no-logo Devanagari-initial circle / >10-line page break / PDF render failure fallback. Explicit DO-NOT list enshrined in file header (no QR, no cross-sell, no Yugma logo, no rating, no "powered by", no coupon, no share-earn, no web-link, no sponsor pixel). Elder-tier preview differentiation (PDF is fixed, preview scales). Footer copy: `धन्यवाद, आपका विश्वास हमारा भविष्य है` (§5.5 #31). HTML mockups: `#s18` paid, `#s18b` cancelled+udhaar+fallback stacked.
_bmad-output/planning-artifacts/frontend-design-bundle/README.md:491:| A13 | `InvoiceTemplate` cancelled watermark — `Transform.rotate` with `angle: -0.52` + `Opacity: 0.15` — on cheap Android with limited GPU, Opacity is a render layer. Performance? | 🟡 | ✅ | — | ✅ *"Opacity layers on a 15% single-text widget on a static page: negligible; the real risk is the PDF render, which doesn't use Flutter's Opacity layer"* | 2-0 | **No patch — performance is fine for the preview; PDF uses a different rendering path entirely** |
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/invoice_template.dart:70:  cancelled,
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/invoice_template.dart:183:        // reading — the customer may still share the cancelled receipt as
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/invoice_template.dart:185:        if (status == InvoiceStatus.cancelled)
_bmad-output/planning-artifacts/frontend-design-bundle/mockups/walking-skeleton.html:2223:.invoice-cancelled-watermark {
_bmad-output/planning-artifacts/frontend-design-bundle/mockups/walking-skeleton.html:2732:    <a href="#s18b">18b. B1.13 · cancelled / udhaar / fallback</a>
_bmad-output/planning-artifacts/frontend-design-bundle/mockups/walking-skeleton.html:3445:  <!-- 18b. B1.13 RECEIPT — cancelled watermark + udhaar-open + fallbacks -->
_bmad-output/planning-artifacts/frontend-design-bundle/mockups/walking-skeleton.html:3452:          <div class="invoice-cancelled-watermark">रद्द</div>
_bmad-output/planning-artifacts/prd.md:472:5. The cross-tenant integrity test gains three new test cases: (a) customer_app code path cannot construct an `OperatorPatch` (compile-time check via a negative compilation test in `test/fails_to_compile/*.dart`), (b) a Firestore transaction attempting to write `state: "committed"` from a customer-app runtime fails the security rule unless it is the special-cased `draft → committed` transition with `request.auth.uid == resource.data.customerUid`, (c) an operator offline-replayed write of `unreadCountForCustomer` is rejected at the rule layer.
_bmad-output/planning-artifacts/prd.md:477:1. Customer cancels a draft Project (`state: draft → cancelled`) — this is the one cross-partition mutation by customer. Allowed via a special `ProjectCustomerCancelPatch` variant, gated on `resource.data.state == "draft"` in the security rules.
_bmad-output/planning-artifacts/prd.md:478:2. Operator rejects a commit (`state: committed → draft`) — allowed via `ProjectOperatorRevertPatch` with an audit-log entry written to `shops/{shopId}/audit/{eventId}`.
_bmad-output/planning-artifacts/prd.md:899:5. Invoice generated for a `cancelled` Project: the template renders but prints a watermark `रद्द` ("cancelled") diagonally across the page.
_bmad-output/planning-artifacts/prd.md:1275:3. The Firestore transaction sets `state: "committed"`, `committedAt: serverTimestamp()`, and prevents double-commit by asserting `state in ['draft', 'negotiating']` before the write
_bmad-output/planning-artifacts/prd.md:1482:2. Project is cancelled mid-flow: state shows `रद्द` ("cancelled") with the cancellation reason
_bmad-output/planning-artifacts/prd.md:2064:1. **State-transition write (the foundational mechanism).** When a `Project` document is created with `state: "committed"` (C3.4) — NOT at draft creation — the `ProjectSystemPatch` path (Cloud-Function-owned, per Standing Rule 11) also updates the customer's document: `Customer.previousProjectIds = arrayUnion(<newProjectId>)` capped at the most recent 10 (older entries dropped). The `previousProjectIds` field is already in the SAD v1.0.4 §5 Customer schema as a capped last-10 array.
_bmad-output/planning-artifacts/prd.md:2074:2. Customer cancels a Project (draft → cancelled): no write to `previousProjectIds` (the append happens on commit, not creation).
_bmad-output/planning-artifacts/session-handoff-sprint-2-complete.md:153:9. **Triple Zero invariant** — at `Project.state == 'paid'`, `amountReceivedByShop` must equal `totalAmount` exactly. No commission, no MDR, no interposition. Verified by CI integrity test (when it exists) and by the ProjectOperatorRevertPatch resetting it to 0 on revert.
_bmad-output/planning-artifacts/session-handoff-sprint-6-complete.md:146:- ActiveProjectsScreen excludes `draft` and `cancelled` from "All" filter (shopkeeper only sees active orders)
_bmad-output/planning-artifacts/solution-architecture.md:863:  state: "draft" | "negotiating" | "committed" | "paid" | "delivering" | "closed" | "cancelled",
_bmad-output/planning-artifacts/solution-architecture.md:2652:**Offline write discipline.** When customer-app writes queue during offline, they touch ONLY customer-owned fields. When ops-app writes queue during offline, they touch ONLY operator-owned fields. Repository methods enforce this at compile time via Freezed sealed unions (`ProjectCustomerPatch` / `ProjectOperatorPatch` / `ProjectSystemPatch` — the third variant is Cloud-Function-owned, covering `lastMessagePreview` / `lastMessageAt` / `updatedAt`) — a repository method cannot construct a patch that touches the wrong partition. *(Phase 6 IR Check v1.2 patch 2026-04-11: naming corrected from stale "`CustomerProjectPatch` vs `OperatorProjectPatch`" to the canonical downstream naming used in PRD Standing Rule 11, Epics List §11 item 11, I6.12, and the bundle's `components_library.dart` comments. The `ProjectSystemPatch` third variant was implicit in the original design and is now explicit. The same sealed-union discipline extends to `ChatThread` and `UdhaarLedger` per PRD Standing Rule 11.)* This guarantees that field-merge semantics ARE always conflict-free, not just "usually conflict-free." The one remaining cross-partition write — `state: draft → cancelled` by either side — uses a Firestore Transaction with an `if-not-committed` precondition.
_bmad-output/planning-artifacts/ux-spec.md:324:- If there is no active Project (previous Project is `closed` or `cancelled`), the landing reverts to the first-visit curated landing, but with a subtle "वापसी पर स्वागत है" (welcome back) acknowledgment in the greeting voice note area.
_bmad-output/planning-artifacts/ux-spec.md:1007:- **Cancelled:** diagonal `रद्द` watermark at 15% opacity in a red-ink token, overlaid across the body. Does NOT block reading — the customer may need to share the cancelled receipt as part of a refund trail.
_bmad-output/planning-artifacts/ux-spec.md:1338:| 11 | Google sign-in cancelled (ops app) | Shopkeeper dismissed the Google picker | Return to sign-in screen; no error | `सही खाता चुनकर आगे बढ़िए` | Pick the right account to continue |
_bmad-output/planning-artifacts/ux-spec.md:1359:| 22 | UPI payment cancelled | User backed out of UPI app without completing | Retry screen, options visible | `भुगतान अधूरा रह गया — दुबारा कोशिश कीजिए` | Payment didn't complete — try again |
_bmad-output/planning-artifacts/ux-spec.md:1390:| 36 | Cancelled receipt — watermark | Project `state == cancelled` | Same template, additionally a 45-deg diagonal `रद्द` watermark at 15% opacity in red-ink color token across the body region. DOES NOT block reading; receipt is still shareable for dispute trail | (watermark) `रद्द` | (watermark) Cancelled |
_bmad-output/planning-artifacts/ux-spec.md:1626:**User moment:** The committed family, after days of discussion, is ready to place the order. **Visual hierarchy:** (1) a prominent *"ऑर्डर पक्का कीजिए"* button when the Project is in draft or negotiating state, (2) on tap, the commit + OTP bottom sheet with the shopkeeper-need framing, (3) on successful commit, the confirmation screen with total + line items + payment CTA. **Emotional outcome:** the customer feels the commit is a handshake with Sunil-bhaiya, not a corporate form-filling ceremony. **Must not happen:** words "verify" or "secure" or "authentication" in the copy. **Cross-references:** §3.1 (first-time journey), §4.9 (commit + payment flow), §5.5 strings 11–12.
_bmad-output/planning-artifacts/ux-spec.md:1654:**Not user-visible** — pure repository-layer infrastructure. Freezed sealed unions (`ProjectCustomerPatch` / `ProjectOperatorPatch` / `ProjectSystemPatch`), extended to `ChatThread` and `UdhaarLedger`, enforce the SAD v1.0.4 §9 field-partition at compile time. **UX implication — and this is why Sally is writing a strategic note about an infrastructure story:** this is the structural guarantee that a 3-day-offline customer cannot accidentally revert operator-owned state on reconnect. **The user moment this protects:** Sunita-ji's phone is offline from Tuesday lunch to Thursday evening. Meanwhile Sunil-bhaiya has advanced her Project from `committed` to `delivered`. When her phone reconnects, the sync layer must NOT let any queued customer-side write overwrite `project.state`. Without I6.12, a customer-side draft message replay could silently revert the delivery. With I6.12, the draft-replay message write is constrained by the sealed union to a `ProjectCustomerPatch` that literally cannot touch `state`. **The one thing that must not happen:** a customer-authored field ever lands in a system-owned or operator-owned slot after offline replay. **Must also not happen:** the UX ever feels like the sync layer made a decision — reconnection should be silent, correct, and boring. **Cross-reference:** §1.2 P6 (offline-is-default), §3.5 udhaar journey (where the shopkeeper-side running-balance write is exactly the kind of operator-owned state that must be protected from a customer-side offline replay), §4.7 (chat offline drafts — which I6.12 keeps safely in the customer partition), PRD Standing Rule 11, SAD v1.0.4 §9.
_bmad-output/planning-artifacts/ux-spec.md:1927:1. **B1.13 Devanagari invoice template** — Tiro Devanagari Hindi header 32pt / Mukta body 11–13pt / DM Mono numerics / Mukta italic 24pt signature. 7 states (paid / cancelled watermark / udhaar balance-due / missing-name fallback / missing-logo fallback / page break / render-failure fallback). Cross-ref §4.11, §6.6. **DO-NOT list from §10 handoff item #12 is binding on the plugin's template generation.**
apps/customer_app/lib/features/orders/order_detail_screen.dart:333:    if (currentState == ProjectState.cancelled) {
apps/customer_app/lib/features/orders/order_list_screen.dart:231:        ProjectState.cancelled => strings.stateBadgeCancelled,
apps/customer_app/lib/features/project/draft_controller.dart:237:  /// Cancel the draft project entirely (draft -> cancelled).
apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart:222:            p.state != ProjectState.draft && p.state != ProjectState.cancelled)
apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart:234:            p.state != ProjectState.cancelled)
apps/shopkeeper_app/lib/features/inventory/golden_hour_capture_screen.dart:160:    if (photo == null) return; // User cancelled camera.
apps/shopkeeper_app/lib/features/orders/active_projects_controller.dart:52:      // Exclude drafts and cancelled — shopkeeper only sees active orders.
apps/shopkeeper_app/lib/features/orders/active_projects_controller.dart:84:        'cancelledAt': _normalizeTimestamp(raw['cancelledAt']),
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:260:    // CR #6: correct state labels — paid ≠ pending payment, cancelled ≠ action.
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:269:      ProjectState.cancelled => 'Cancelled',
apps/shopkeeper_app/test/features/orders/project_detail_actions_test.dart:59:    test('cancelled → hidden', () {
apps/shopkeeper_app/test/features/orders/project_detail_actions_test.dart:60:      expect(isMarkPaidVisibleFor(ProjectState.cancelled), isFalse);
apps/shopkeeper_app/test/features/orders/project_detail_actions_test.dart:100:    test('cancelled → hidden', () {
apps/shopkeeper_app/test/features/orders/project_detail_actions_test.dart:101:      expect(isMarkDeliveredVisibleFor(ProjectState.cancelled), isFalse);
docs/architecture-source-of-truth.md:989:    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/architecture-source-of-truth.md:990:    negotiating --> cancelled: bhaiya
docs/architecture-source-of-truth.md:991:    committed --> cancelled: bhaiya only
docs/architecture-source-of-truth.md:1152:- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/architecture-source-of-truth.md:1157:- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1806.md:1255:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1806.md:1256:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1806.md:1257:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1806.md:1418:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1806.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1806.md:2969: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1806.md:3011: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1806.md:4821: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1806.md:4863: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1806.md:5765:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
docs/reviews/codex-20260428-1806.md:5766:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
docs/reviews/codex-20260428-1806.md:5767:            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled'])
docs/reviews/codex-20260428-1806.md:5770:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
docs/reviews/codex-20260428-1806.md:5852:                                 'cancelledAt', 'cancelledByRole',
docs/reviews/codex-20260428-1806.md:7575:packages/lib_core\lib\src\repositories\project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
docs/reviews/codex-20260428-1806.md:7581:packages/lib_core\lib\src\models\project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
docs/reviews/codex-20260428-1857-rerun.md:1255:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1857-rerun.md:1256:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1857-rerun.md:1257:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1857-rerun.md:1418:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1857-rerun.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1857-rerun.md:3037: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1857-rerun.md:3079: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1857-rerun.md:4958: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1857-rerun.md:5000: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1857-rerun.md:6905://      - Cancels active projects (draft/negotiating/committed â†’ cancelled)
docs/reviews/codex-20260428-1857-rerun.md:6951:/// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1857-rerun.md:7152:                state: 'cancelled',
docs/reviews/codex-20260428-1857-rerun.md:7154:                cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
docs/reviews/codex-20260428-1857-rerun.md:8033://      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1857-rerun.md:8062:/// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1857-rerun.md:8134:                state: 'cancelled',
docs/reviews/codex-20260428-1857-rerun.md:8136:                cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
docs/reviews/codex-20260428-1857-rerun.md:8935:/// except for the special `draft â†’ cancelled` transition, gated by rule).
docs/reviews/codex-20260428-1857-rerun.md:8958:  @JsonValue('cancelled')
docs/reviews/codex-20260428-1857-rerun.md:8959:  cancelled,
docs/reviews/codex-20260428-1857-rerun.md:8998:    /// (special-cased `draft â†’ cancelled` by customer is allowed via
docs/reviews/codex-20260428-1857-rerun.md:9295:_bmad-output/planning-artifacts/solution-architecture.md-2652-**Offline write discipline.** When customer-app writes queue during offline, they touch ONLY customer-owned fields. When ops-app writes queue during offline, they touch ONLY operator-owned fields. Repository methods enforce this at compile time via Freezed sealed unions (`ProjectCustomerPatch` / `ProjectOperatorPatch` / `ProjectSystemPatch` — the third variant is Cloud-Function-owned, covering `lastMessagePreview` / `lastMessageAt` / `updatedAt`) — a repository method cannot construct a patch that touches the wrong partition. *(Phase 6 IR Check v1.2 patch 2026-04-11: naming corrected from stale "`CustomerProjectPatch` vs `OperatorProjectPatch`" to the canonical downstream naming used in PRD Standing Rule 11, Epics List §11 item 11, I6.12, and the bundle's `components_library.dart` comments. The `ProjectSystemPatch` third variant was implicit in the original design and is now explicit. The same sealed-union discipline extends to `ChatThread` and `UdhaarLedger` per PRD Standing Rule 11.)* This guarantees that field-merge semantics ARE always conflict-free, not just "usually conflict-free." The one remaining cross-partition write — `state: draft → cancelled` by either side — uses a Firestore Transaction with an `if-not-committed` precondition.
docs/reviews/codex-20260428-1919-final.md:1255:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1919-final.md:1256:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1919-final.md:1257:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1919-final.md:1418:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1919-final.md:1421:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1919-final.md:3037: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1919-final.md:3079: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1919-final.md:5253:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
docs/reviews/codex-20260428-1919-final.md:5254:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
docs/reviews/codex-20260428-1919-final.md:5255:            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled'])
docs/reviews/codex-20260428-1919-final.md:5258:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
docs/reviews/codex-20260428-1919-final.md:5340:                                 'cancelledAt', 'cancelledByRole',
docs/reviews/codex-20260428-1919-final.md:5556://      - Cancels active projects (draft/negotiating/committed â†’ cancelled)
docs/reviews/codex-20260428-1919-final.md:5602:/// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1919-final.md:5807:                state: 'cancelled',
docs/reviews/codex-20260428-1919-final.md:5809:                cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
docs/reviews/codex-20260428-1919-final.md:7606: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1919-final.md:7648: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1919-final.md:8057://      â€” the one customer cross-partition mutation: draft â†’ cancelled.
docs/reviews/codex-20260428-1919-final.md:8073://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
docs/reviews/codex-20260428-1919-final.md:9190:  /// Cancel the draft project entirely (draft -> cancelled).
docs/reviews/codex-20260428-1933-clean.md:1259:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1933-clean.md:1260:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1933-clean.md:1261:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1933-clean.md:1422:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1933-clean.md:1425:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1933-clean.md:3041: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1933-clean.md:3083: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1933-clean.md:4865: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1933-clean.md:4907: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1937-pass.md:1264:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1937-pass.md:1265:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1937-pass.md:1266:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1937-pass.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1937-pass.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1937-pass.md:3046: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1937-pass.md:3088: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1937-pass.md:4527: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1937-pass.md:4569: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1937-pass.md:6092://      - Cancels active projects (draft/negotiating/committed â†’ cancelled)
docs/reviews/codex-20260428-1937-pass.md:6138:/// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1937-pass.md:6343:                state: 'cancelled',
docs/reviews/codex-20260428-1937-pass.md:6345:                cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
docs/reviews/codex-20260428-1937-pass.md:7258:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
docs/reviews/codex-20260428-1937-pass.md:7259:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
docs/reviews/codex-20260428-1937-pass.md:7260:            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled'])
docs/reviews/codex-20260428-1937-pass.md:7263:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
docs/reviews/codex-20260428-1937-pass.md:7345:                                 'cancelledAt', 'cancelledByRole',
docs/reviews/codex-20260428-1942-p3.md:1264:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1942-p3.md:1265:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1942-p3.md:1266:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1942-p3.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1942-p3.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1942-p3.md:3046: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1942-p3.md:3088: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1942-p3.md:5580: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1942-p3.md:5622: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1942-p3.md:7087:apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart-241-      ProjectState.cancelled => 'Cancelled',
docs/reviews/codex-20260428-1949-final2.md:1310:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1949-final2.md:1311:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1949-final2.md:1312:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1949-final2.md:1473:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1949-final2.md:1476:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1949-final2.md:3174: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1949-final2.md:3216: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1949-final2.md:6334:PatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCo
docs/reviews/codex-20260428-1949-final2.md:6341:rojectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorR
docs/reviews/codex-20260428-1949-final2.md:6342:evertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorReve
docs/reviews/codex-20260428-1949-final2.md:6343:rtPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSys
docs/reviews/codex-20260428-1949-final2.md:6347:ertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dart
docs/reviews/codex-20260428-1949-final2.md:6439:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1949-final2.md:8034:String get timelineClosed;�h?�  /// Timeline: cancelled.��  String get timelineCancelled;�h?�  /// Timeline: draft 
docs/reviews/codex-20260428-1949-final2.md:8045:stateBadgeClosed;�h?�  /// State badge: cancelled.��!  String get stateBadgeCancelled;�h?�N  // 
docs/reviews/codex-20260428-1949-final2.md:9047:eratorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerP
docs/reviews/codex-20260428-1949-final2.md:9064:rtPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopy
docs/reviews/codex-20260428-1949-final2.md:9065:With__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedBy
docs/reviews/codex-20260428-1949-final2.md:9066:Uid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithIm
docs/reviews/codex-20260428-1949-final2.md:9072:rRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.
docs/reviews/codex-20260428-1949-final2.md:9185:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1949-final2.md:10654:eratorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerP
docs/reviews/codex-20260428-1949-final2.md:10671:rtPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopy
docs/reviews/codex-20260428-1949-final2.md:10672:With__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedBy
docs/reviews/codex-20260428-1949-final2.md:10673:Uid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithIm
docs/reviews/codex-20260428-1949-final2.md:10679:rRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.
docs/reviews/codex-20260428-1949-final2.md:10792:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1949-final2.md:11338:eratorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerP
docs/reviews/codex-20260428-1949-final2.md:11355:rtPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopy
docs/reviews/codex-20260428-1949-final2.md:11356:With__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedBy
docs/reviews/codex-20260428-1949-final2.md:11357:Uid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithIm
docs/reviews/codex-20260428-1949-final2.md:11363:rRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.
docs/reviews/codex-20260428-1949-final2.md:11476:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1956-p0only.md:1264:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1956-p0only.md:1265:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1956-p0only.md:1266:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1956-p0only.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1956-p0only.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1956-p0only.md:3128: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1956-p0only.md:3170: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1956-p0only.md:5108: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1956-p0only.md:5150: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1956-p0only.md:6515:/// except for the special `draft â†’ cancelled` transition, gated by rule).
docs/reviews/codex-20260428-1956-p0only.md:6538:  @JsonValue('cancelled')
docs/reviews/codex-20260428-1956-p0only.md:6539:  cancelled,
docs/reviews/codex-20260428-1956-p0only.md:6578:    /// (special-cased `draft â†’ cancelled` by customer is allowed via
docs/reviews/codex-20260428-1959-p0final.md:1264:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-1959-p0final.md:1265:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-1959-p0final.md:1266:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-1959-p0final.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-1959-p0final.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-1959-p0final.md:3198: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1959-p0final.md:3240: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1959-p0final.md:4867:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1959-p0final.md:5336:PatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCo
docs/reviews/codex-20260428-1959-p0final.md:5343:rojectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorR
docs/reviews/codex-20260428-1959-p0final.md:5344:evertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorReve
docs/reviews/codex-20260428-1959-p0final.md:5345:rtPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSys
docs/reviews/codex-20260428-1959-p0final.md:5349:ertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dart
docs/reviews/codex-20260428-1959-p0final.md:5441:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1959-p0final.md:7793: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1959-p0final.md:7835: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1959-p0final.md:9550:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
docs/reviews/codex-20260428-1959-p0final.md:9551:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
docs/reviews/codex-20260428-1959-p0final.md:9552:            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled'])
docs/reviews/codex-20260428-1959-p0final.md:9555:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
docs/reviews/codex-20260428-1959-p0final.md:9637:                                 'cancelledAt', 'cancelledByRole',
docs/reviews/codex-20260428-1959-p0final.md:9730: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1959-p0final.md:9772: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-1959-p0final.md:11083:hProjectCustomerCancelPatchProjectOperatorPatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$P
docs/reviews/codex-20260428-1959-p0final.md:11090:ratorPatch(state: _ProjectOperatorPatch_$ProjectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperator
docs/reviews/codex-20260428-1959-p0final.md:11091:RevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$Project
docs/reviews/codex-20260428-1959-p0final.md:11092:OperatorRevertPatchImplProjectOperatorRevertPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPa
docs/reviews/codex-20260428-1959-p0final.md:11096:&_$ProjectOperatorPatch_ProjectOperatorRevertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$Proj
docs/reviews/codex-20260428-1959-p0final.md:11185:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1959-p0final.md:12128:PatchProjectOperatorRevertPatchrevertedByUidrevertReasonProjectSystemPatch_$ProjectCustomerPatch$ProjectCustomerPatchCo
docs/reviews/codex-20260428-1959-p0final.md:12135:rojectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorR
docs/reviews/codex-20260428-1959-p0final.md:12136:evertPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorReve
docs/reviews/codex-20260428-1959-p0final.md:12137:rtPatch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSys
docs/reviews/codex-20260428-1959-p0final.md:12141:ertPatch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dart
docs/reviews/codex-20260428-1959-p0final.md:12233:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1959-p0final.md:12457:egotiatingcommittedpaiddeliveringclosedcancelledvalues#index#name_enumToStringProjectState._nameProjectoccasionstatetot
docs/reviews/codex-20260428-1959-p0final.md:12471:ectOperatorRevertPatch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorReve
docs/reviews/codex-20260428-1959-p0final.md:12472:rtPatchImplCopyWith__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertP
docs/reviews/codex-20260428-1959-p0final.md:12473:atch(revertedByUid: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystem
docs/reviews/codex-20260428-1959-p0final.md:12477:Patch&Object&_$ProjectOperatorRevertPatch_ProjectSystemPatch&Object&_$ProjectSystemPatchshop.freezed.dartshop.g.dartSho
docs/reviews/codex-20260428-1959-p0final.md:13174:tch$ProjectOperatorRevertPatchCopyWith_$ProjectOperatorRevertPatchCopyWithImpl_$$ProjectOperatorRevertPatchImplCopyWith
docs/reviews/codex-20260428-1959-p0final.md:13175:__$$ProjectOperatorRevertPatchImplCopyWithImpl_$ProjectOperatorRevertPatchImplProjectOperatorRevertPatch(revertedByUid:
docs/reviews/codex-20260428-1959-p0final.md:13176: , reason: _ProjectOperatorRevertPatch_$ProjectSystemPatch$ProjectSystemPatchCopyWith_$ProjectSystemPatchCopyWithImpl_$
docs/reviews/codex-20260428-1959-p0final.md:13179:$ProjectCustomerCancelPatch_ProjectOperatorPatch&Object&_$ProjectOperatorPatch_ProjectOperatorRevertPatch&Object&_$Proj
docs/reviews/codex-20260428-1959-p0final.md:13268:signInWithCredential returned null usersignInWithCredential returned null userGoogle sign-in cancelled by userGoogle 
docs/reviews/codex-20260428-1959-p0final.md:14104: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-1959-p0final.md:14150: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2006-p0final2.md:1264:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-2006-p0final2.md:1265:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-2006-p0final2.md:1266:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-2006-p0final2.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-2006-p0final2.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-2006-p0final2.md:3208: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2006-p0final2.md:3250: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2006-p0final2.md:6032: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2006-p0final2.md:6074: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2010-p0final3.md:1264:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-2010-p0final3.md:1265:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-2010-p0final3.md:1266:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-2010-p0final3.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-2010-p0final3.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-2010-p0final3.md:3228: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2010-p0final3.md:3270: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2010-p0final3.md:5339: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2010-p0final3.md:5381: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2010-p0final3.md:7896:360-            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
docs/reviews/codex-20260428-2010-p0final3.md:7949:442-                                 'cancelledAt', 'cancelledByRole',
docs/reviews/codex-20260428-2010-p0final3.md:8079: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2010-p0final3.md:8121: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2010-p0final3.md:9311:functions/src/shop_deactivation_sweep.ts-7-//      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2016-p0final4.md:1264:+    draft --> cancelled: ProjectCustomerCancelPatch (only this transition allowed for customer)
docs/reviews/codex-20260428-2016-p0final4.md:1265:+    negotiating --> cancelled: bhaiya
docs/reviews/codex-20260428-2016-p0final4.md:1266:+    committed --> cancelled: bhaiya only
docs/reviews/codex-20260428-2016-p0final4.md:1427:+- `ProjectCustomerCancelPatch` — customer_app only — `draft → cancelled` only
docs/reviews/codex-20260428-2016-p0final4.md:1430:+- `ProjectOperatorRevertPatch` — shopkeeper_app only — limited revert
docs/reviews/codex-20260428-2016-p0final4.md:3235: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2016-p0final4.md:3277: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2016-p0final4.md:5368: //      - Cancels active projects (draft/negotiating/committed → cancelled)
docs/reviews/codex-20260428-2016-p0final4.md:5410: /// Project statuses that should be cancelled on deactivation.
docs/reviews/codex-20260428-2016-p0final4.md:11827:/// except for the special `draft â†’ cancelled` transition, gated by rule).
docs/reviews/codex-20260428-2016-p0final4.md:11850:  @JsonValue('cancelled')
docs/reviews/codex-20260428-2016-p0final4.md:11851:  cancelled,
docs/reviews/codex-20260428-2016-p0final4.md:11890:    /// (special-cased `draft â†’ cancelled` by customer is allowed via
docs/runbook/shop_deactivation_full_lifecycle.md:18:  Active projects cancelled, open udhaar frozen
firestore.rules:400:        return (fromState == 'draft' && toState in ['negotiating', 'committed', 'cancelled'])
firestore.rules:401:            || (fromState == 'negotiating' && toState in ['committed', 'cancelled', 'draft'])
firestore.rules:402:            || (fromState == 'committed' && toState in ['paid', 'delivering', 'awaiting_verification', 'cancelled', 'draft'])
firestore.rules:405:            || (fromState == 'awaiting_verification' && toState in ['paid', 'cancelled']);
firestore.rules:600:                           // (4) Cancel — anything reachable → cancelled.
firestore.rules:602:                           //     Dart writes only {state: 'cancelled'} + repo
firestore.rules:604:                           (request.resource.data.state == 'cancelled'
firestore.rules:640:                           // Phase 6 revert path. Target state is 'draft', source
firestore.rules:671:                              // ProjectOperatorRevertPatch audit fields
functions/src/shop_deactivation_sweep.ts:7://      - Cancels active projects (draft/negotiating/committed → cancelled)
functions/src/shop_deactivation_sweep.ts:53:/// Project statuses that should be cancelled on deactivation.
functions/src/shop_deactivation_sweep.ts:264:                state: 'cancelled',
functions/src/shop_deactivation_sweep.ts:266:                cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
packages/lib_core/lib/src/adapters/auth_provider.dart:130:  /// User cancelled the flow (closed the OTP dialog, dismissed Google picker).
packages/lib_core/lib/src/adapters/auth_provider.dart:131:  cancelled,
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:284:        AuthErrorCode.cancelled,
packages/lib_core/lib/src/adapters/auth_provider_firebase.dart:285:        'Google sign-in cancelled by user',
packages/lib_core/lib/src/adapters/comms_channel_firestore.dart:308:      case 'cancelled':
packages/lib_core/lib/src/invoice/invoice_template.dart:222:          if (project.state == ProjectState.cancelled)
packages/lib_core/lib/src/locale/strings_base.dart:769:  /// Timeline: cancelled.
packages/lib_core/lib/src/locale/strings_base.dart:812:  /// State badge: cancelled.
packages/lib_core/lib/src/models/operator.dart:69:    /// Mark Projects as cancelled / deleted. `bhaiya` only.
packages/lib_core/lib/src/models/project.dart:18:/// except for the special `draft → cancelled` transition, gated by rule).
packages/lib_core/lib/src/models/project.dart:41:  @JsonValue('cancelled')
packages/lib_core/lib/src/models/project.dart:42:  cancelled,
packages/lib_core/lib/src/models/project.dart:81:    /// (special-cased `draft → cancelled` by customer is allowed via
packages/lib_core/lib/src/models/project_patch.dart:15://   - `shopkeeper_app` imports ONLY `ProjectOperatorPatch` + `ProjectOperatorRevertPatch`
packages/lib_core/lib/src/models/project_patch.dart:75:    @Default(ProjectState.cancelled) ProjectState state,
packages/lib_core/lib/src/models/project_patch.dart:81:        'state': 'cancelled',
packages/lib_core/lib/src/models/project_patch.dart:326:/// closed and then reverted to draft would carry stale timestamps from
packages/lib_core/lib/src/models/project_patch.dart:331:class ProjectOperatorRevertPatch with _$ProjectOperatorRevertPatch {
packages/lib_core/lib/src/models/project_patch.dart:332:  const factory ProjectOperatorRevertPatch({
packages/lib_core/lib/src/models/project_patch.dart:335:  }) = _ProjectOperatorRevertPatch;
packages/lib_core/lib/src/models/project_patch.dart:337:  const ProjectOperatorRevertPatch._();
packages/lib_core/lib/src/repositories/project_repo.dart:17://      — the one customer cross-partition mutation: draft → cancelled.
packages/lib_core/lib/src/repositories/project_repo.dart:33://   shopkeeper_app imports only ProjectOperatorPatch + ProjectOperatorRevertPatch
packages/lib_core/lib/src/repositories/project_repo.dart:295:  /// Operator's typed revert: any reachable post-draft state → draft.
packages/lib_core/lib/src/repositories/project_repo.dart:319:    ProjectOperatorRevertPatch patch,
packages/lib_core/lib/src/repositories/project_repo.dart:342:          'Cannot revert from $currentState — project is already in draft',
packages/lib_core/lib/src/utils/retry_with_backoff.dart:26:  'cancelled',
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:139:        'throws AuthException(cancelled) when user dismisses picker',
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:141:          // The default GoogleSignIn instance returns null (cancelled) in tests.
packages/lib_core/test/adapters/auth_provider_firebase_test.dart:146:                  .having((e) => e.code, 'code', AuthErrorCode.cancelled),
packages/lib_core/test/cross_tenant_integrity_test.dart:319:          const ProjectOperatorRevertPatch(
packages/lib_core/test/invoice/invoice_template_test.dart:107:    test('generates PDF for cancelled project (edge case #5)', () async {
packages/lib_core/test/invoice/invoice_template_test.dart:109:        _payload(state: ProjectState.cancelled),
packages/lib_core/test/repositories/project_repo_test.dart:166:    test('rejects commit on cancelled Project', () async {
packages/lib_core/test/repositories/project_repo_test.dart:169:        state: 'cancelled',
packages/lib_core/test/repositories/project_repo_test.dart:377:    test('COD selection rejects on non-committed state (e.g. draft)', () async {
packages/lib_core/test/repositories/project_repo_test.dart:974:    test('reverts a paid project to draft, nulling all downstream timestamps',
packages/lib_core/test/repositories/project_repo_test.dart:991:        const ProjectOperatorRevertPatch(
packages/lib_core/test/repositories/project_repo_test.dart:1025:        const ProjectOperatorRevertPatch(
packages/lib_core/test/repositories/project_repo_test.dart:1053:          const ProjectOperatorRevertPatch(
packages/lib_core/test/repositories/project_repo_test.dart:1080:          const ProjectOperatorRevertPatch(
tools/audit_project_patch_imports.sh:51:# or ProjectOperatorRevertPatch.
tools/audit_project_patch_imports.sh:63:  'ProjectOperatorRevertPatch' \
tools/src/cross_tenant_integrity.test.ts:2292:  // + committed→draft revert transition
tools/src/cross_tenant_integrity.test.ts:2378:    test('operator can revert committed project to draft (ProjectOperatorRevertPatch)', async () => {
tools/src/cross_tenant_integrity.test.ts:2904:    test('committed → cancelled cannot mutate lineItems', async () => {
tools/src/cross_tenant_integrity.test.ts:2919:            state: 'cancelled',
tools/src/cross_tenant_integrity.test.ts:2926:    test('committed → cancelled cannot mutate totalAmount', async () => {
tools/src/cross_tenant_integrity.test.ts:2938:            state: 'cancelled',
tools/src/cross_tenant_integrity.test.ts:2945:    test('committed → cancelled cannot mutate paymentMethod', async () => {
tools/src/cross_tenant_integrity.test.ts:2957:            state: 'cancelled',
tools/src/cross_tenant_integrity.test.ts:2964:    test('draft → cancelled SUCCEEDS with state-only write', async () => {
tools/src/cross_tenant_integrity.test.ts:2976:            state: 'cancelled',
tools/src/cross_tenant_integrity.test.ts:3116:    test('Phase 6 — operator can revert from paid (any reachable post-draft state, no false positive)', async () => {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content docs\\architecture-source-of-truth.md | Select-Object -Index (970..1000); Get-Content docs\\architecture-source-of-truth.md | Select-Object -Index (1140..1165)" in C:\Alok\Business Projects\Almira-Project
 succeeded in 414ms:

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
**There is no Dart-source CI grep for forbidden English field names.** A new model field could be added in Dart with a forbidden name; it would compile and the rule would reject it only at runtime. Drift Â§15.3.E â€” add a CI grep step.

**Mythic vocabulary** (UX Spec Â§5.6 "show, don't sutra"): banned in copy â€” `à¤¶à¥à¤­`, `à¤®à¤‚à¤¦à¤¿à¤°`, `à¤§à¤°à¥à¤®`, `à¤¤à¥€à¤°à¥à¤¥`, `à¤†à¤¶à¥€à¤°à¥à¤µà¤¾à¤¦`, `à¤ªà¥‚à¤œà¥à¤¯`, `à¤®à¤‚à¤—à¤²`, `à¤¸à¥à¤µà¤¾à¤—à¤¤à¤®à¥`, `à¤‰à¤¤à¥à¤ªà¤¾à¤¦`, `à¤—à¥à¤£à¤µà¤¤à¥à¤¤à¤¾`, `à¤¶à¥à¤°à¥‡à¤·à¥à¤ `. Use `à¤¸à¥à¤µà¤¾à¤—à¤¤` (not `à¤¸à¥à¤µà¤¾à¤—à¤¤à¤®à¥`).

**`dahej` removal**: âœ… resolved per Â§15.1.G. `PreferredOccasion.dahej` is now `betiKaGhar`, all 4 broken test files are green, and codegen has been refreshed. Only intentional historical reference remains in `strings_base.dart` (a comment marking the rename).

### 9.10 Field-partition discipline (Standing Rule 11 / I6.12 â€” the unusually rigorous part)

The codebase uses **three deliberately-distinct (NOT sealed-union) Freezed classes** per partitioned entity:

- `ProjectCustomerPatch` â€” customer_app only â€” `occasion`, `unreadCountForCustomer`
- `ProjectCustomerCancelPatch` â€” customer_app only â€” `draft â†’ cancelled` only
- `ProjectCustomerCommitPatch` â€” customer_app only â€” sets `state='committed'` and `totalAmount` (Phase 3: does NOT set amountReceivedByShop)
- `ProjectOperatorPatch` â€” shopkeeper_app only â€” `state`, `totalAmount`, `lineItems`, etc. (settlement fields gated by runtime guard â€” see ProjectOperatorMarkPaidPatch / ProjectOperatorClosePatch)
- `ProjectOperatorMarkPaidPatch` â€” shopkeeper_app only â€” atomically sets `state='paid'`, `amountReceivedByShop=totalAmount`, `paidAt`, `paymentMethod` (Phase 3 operator's-only path to paid)
- `ProjectOperatorClosePatch` â€” shopkeeper_app only â€” re-asserts Triple Zero, sets `state='closed'`, `closedAt` (Phase 3)
- `ProjectOperatorRevertPatch` â€” shopkeeper_app only â€” limited revert
- `ProjectSystemPatch` â€” Cloud Functions only â€” `lastMessagePreview`, `lastMessageAt`, `updatedAt`

`ChatThread` and `UdhaarLedger` follow the same pattern. Enforcement is **four-layer**:
1. Dart import graph â€” apps import patches with `show ProjectCustomerPatch;` to keep operator types out of scope
2. `tools/audit_project_patch_imports.sh` CI script
3. **Negative-compilation tests** at `packages/lib_core/test/fails_to_compile/` â€” three files that *must fail* `dart analyze --fatal-infos --fatal-warnings`. CI runs analyzer; if these compile, build breaks.
4. Repository pattern â€” `ProjectRepo` has NO generic `update`, only typed patch methods (`applyCustomerPatch`, `applyOperatorPatch`, `applySystemPatch`).

This is unusually rigorous and is the strongest single discipline in the codebase. Maintain it religiously.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 648 -and $i -le 658){ '"'{0,4}: {1}' -f "'$i,$_}; $i++ }; $i=1; Get-Content packages'"\\lib_core\\lib\\src\\repositories\\project_repo.dart | ForEach-Object { if("'$i -ge 334 -and $i -le 344){ '"'{0,4}: {1}' -f "'$i,$_}; $i++ }; $i=1; Get-Content firestore.rules | ForEach-Object { if($i -ge 970 -and $i -le 979){ '"'{0,4}: {1}' -f "'$i,$_}; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 462ms:
 648:                            //   - amountReceivedByShop == 0   (Triple Zero reset)
 649:                            //   - paidAt / committedAt / deliveredAt / closedAt
 650:                            //     all == null
 651:                            // The audit row at /shops/{shopId}/system/
 652:                            // project_reverts/history/{auditId} is best-effort
 653:                            // (see that rule); rules cannot force its creation.
 654:                            (request.resource.data.state == 'draft'
 655:                             && resource.data.state != 'draft'
 656:                             && request.resource.data.revertedByUid == request.auth.uid
 657:                             && 'revertReason' in request.resource.data
 658:                             && request.resource.data.amountReceivedByShop == 0
 334:         throw const ProjectRepoException(
 335:             'not-found', 'Project does not exist');
 336:       }
 337:       final data = snap.data()!;
 338:       final currentState = data['state'] as String?;
 339:       if (currentState == 'draft') {
 340:         throw ProjectRepoException(
 341:           'invalid-state-transition',
 342:           'Cannot revert from $currentState â€” project is already in draft',
 343:         );
 344:       }
 970:           allow read: if isYugmaAdmin() || isShopOperator(shopId);
 971:           allow create: if isShopOperator(shopId)
 972:                         && shopIsWritable(shopId)
 973:                         && request.resource.data.shopId == shopId
 974:                         && request.resource.data.revertedByUid == request.auth.uid
 975:                         && request.resource.data.keys().hasOnly([
 976:                              'auditId', 'projectId', 'shopId', 'revertedByUid',
 977:                              'reason', 'previousState',
 978:                              'previousAmountReceivedByShop', 'revertedAt'
 979:                            ]);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path firestore.rules -Pattern "cancelledAt|cancelledByRole" -Context 1,2' in C:\Alok\Business Projects\Almira-Project
 succeeded in 399ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\shopkeeper_app\\lib\\features\\orders\\active_projects_controller.dart | Select-Object -First 110" in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:
// =============================================================================
// ActiveProjectsController â€” Riverpod controller for S4.6 active projects list.
//
// Per S4.6:
//   AC #1: Projects sorted by updatedAt desc, paginated by 20
//   AC #3: Filter chips (All / Committed / Pending / Delivering / Closed)
//   AC #6: Real-time updates via Firestore listener
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

/// SD005 fix: normalize Firestore Timestamp â†’ ISO8601 for Freezed JSON.
Object? _normalizeTimestamp(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate().toIso8601String();
  if (value is DateTime) return value.toIso8601String();
  return value;
}

/// The active filter for the projects list.
enum ProjectFilter {
  all,
  committed,
  pendingPayment,
  delivering,
  closed,
}

/// Provider for the current filter selection.
final projectFilterProvider = StateProvider<ProjectFilter>(
  (ref) => ProjectFilter.all,
);

/// Provider for the active projects stream, filtered by current selection.
final activeProjectsProvider = StreamProvider<List<Project>>((ref) {
  final filter = ref.watch(projectFilterProvider);
  final firestore = FirebaseFirestore.instance;
  final shopId = ref.read(shopIdProviderProvider).shopId;

  var query = firestore
      .collection('shops')
      .doc(shopId)
      .collection('projects')
      .orderBy('updatedAt', descending: true)
      .limit(20);

  // Apply state filter.
  switch (filter) {
    case ProjectFilter.all:
      // Exclude drafts and cancelled â€” shopkeeper only sees active orders.
      query = query.where('state', whereIn: [
        'committed',
        'paid',
        'delivering',
        'awaiting_verification',
        'closed',
      ]);
    case ProjectFilter.committed:
      query = query.where('state', isEqualTo: 'committed');
    case ProjectFilter.pendingPayment:
      query = query.where('state', whereIn: [
        'committed',
        'awaiting_verification',
      ]);
    case ProjectFilter.delivering:
      query = query.where('state', isEqualTo: 'delivering');
    case ProjectFilter.closed:
      query = query.where('state', isEqualTo: 'closed');
  }

  return query.snapshots().map((snapshot) {
    return snapshot.docs.map((doc) {
      final raw = doc.data();
      return Project.fromJson(<String, dynamic>{
        ...raw,
        'projectId': doc.id,
        // SD005 fix: normalize Timestamps to avoid Freezed fromJson crash.
        'createdAt': _normalizeTimestamp(raw['createdAt']),
        'updatedAt': _normalizeTimestamp(raw['updatedAt']),
        'committedAt': _normalizeTimestamp(raw['committedAt']),
        'paidAt': _normalizeTimestamp(raw['paidAt']),
        'cancelledAt': _normalizeTimestamp(raw['cancelledAt']),
        'deliveredAt': _normalizeTimestamp(raw['deliveredAt']),
      });
    }).toList();
  });
});

/// Provider for the search query text.
final searchQueryProvider = StateProvider<String>(
  (ref) => '',
);

/// Filtered projects â€” applies client-side search over active projects.
///
/// Matches against customerDisplayName, customerPhone, or totalAmount.
/// Empty query returns all projects unfiltered.
final filteredProjectsProvider = Provider<AsyncValue<List<Project>>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final projectsAsync = ref.watch(activeProjectsProvider);

  if (query.isEmpty) return projectsAsync;

  return projectsAsync.whenData((projects) {
    return projects.where((p) {
      final name = (p.customerDisplayName ?? '').toLowerCase();
      final phone = (p.customerPhone ?? '').toLowerCase();
      final amount = p.totalAmount.toString();

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"paymentMethod\" -- ':"'!*.freezed.dart'"' ':"'!*.g.dart'"'" in C:\Alok\Business Projects\Almira-Project
 succeeded in 381ms:
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/invoice_template.dart:84:  final String paymentMethodLabel; // e.g., 'UPI', 'नकद', 'खाता'
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/invoice_template.dart:93:    required this.paymentMethodLabel,
_bmad-output/planning-artifacts/frontend-design-bundle/lib_core/components/invoice_template.dart:539:          'भुगतान: ${data.paymentMethodLabel}',
_bmad-output/planning-artifacts/prd.md:1345:3. On confirmation: Project state transitions to `delivering` (skipping `paid` state) with a `paymentMethod: "cod"` field
_bmad-output/planning-artifacts/session-handoff-sprint-6-complete.md:70:- `ProjectCustomerCodPatch` — committed → delivering, paymentMethod: "cod"
_bmad-output/planning-artifacts/session-handoff-sprint-6-complete.md:74:- `paymentMethod` field added to Project model (operator-owned)
_bmad-output/planning-artifacts/session-handoff-sprint-6-complete.md:147:- `paymentMethod` field is on the operator partition but written by customer cross-partition patches (same pattern as state transitions)
apps/customer_app/lib/features/project/payment_screen.dart:420:        flowState.project?.paymentMethod == 'cod') {
apps/customer_app/lib/features/project/payment_screen.dart:433:            flowState.project?.paymentMethod == 'cod')) {
apps/customer_app/test/features/project/payment_controller_test.dart:10://   2. selectCod → stays committed, paymentMethod=cod, no money write
apps/customer_app/test/features/project/payment_controller_test.dart:63:    expect(data['paymentMethod'], 'upi');
apps/customer_app/test/features/project/payment_controller_test.dart:76:    expect(data['paymentMethod'], 'cod');
apps/customer_app/test/features/project/payment_controller_test.dart:94:    expect(data['paymentMethod'], 'bank_transfer');
apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart:317:                project.paymentMethod == 'cod') ...[
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:562:        // unit testing. The mark-paid call forwards project.paymentMethod
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:616:        // sets paymentMethod=cod + amountReceivedByShop=totalAmount), then
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:797:                // and paymentMethod inside a transaction that re-asserts
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:803:                    paymentMethod: project.paymentMethod ?? 'cash',
apps/shopkeeper_app/test/features/orders/project_detail_actions_test.dart:105:  group('paymentMethod handoff to applyOperatorMarkPaidPatch', () {
apps/shopkeeper_app/test/features/orders/project_detail_actions_test.dart:106:    // The screen's _confirmMarkPaid forwards `project.paymentMethod ?? 'cash'`
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart:13://   1. An awaiting_verification project with paymentMethod=upi renders the
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart:18://   4. The Firestore doc reflects state=paid, paymentMethod=upi,
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart:60:    'paymentMethod': 'upi',
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart:124:      expect(data['paymentMethod'], 'upi',
apps/shopkeeper_app/test/features/orders/project_detail_screen_test.dart:125:          reason: 'mark-paid must preserve customer-claimed paymentMethod');
docs/architecture-source-of-truth.md:524:        string paymentMethod
docs/architecture-source-of-truth.md:673:**The Triple Zero invariant is now enforced at the rule layer (Phase 3, 2026-04-30).** `firestore.rules` (post-Phase-3) gates every transition into `paid` or `closed` on `request.resource.data.amountReceivedByShop == request.resource.data.totalAmount`. Customer rules cannot write `state ∈ {paid, delivering, closed}` and cannot write `amountReceivedByShop` or `paidAt` at all. The field is set client-side by `ProjectRepo.applyOperatorMarkPaidPatch` (operator-only typed transactional patch) which atomically writes `state=paid`, `amountReceivedByShop=totalAmount`, `paidAt=server`, and `paymentMethod=arg`. The earlier rule-layer gap noted in §15.1.B was closed by Phase 3 task D.3. The Dart shape test at `cross_tenant_integrity_test.dart` remains for defense-in-depth.
docs/architecture-source-of-truth.md:1155:- `ProjectOperatorMarkPaidPatch` — shopkeeper_app only — atomically sets `state='paid'`, `amountReceivedByShop=totalAmount`, `paidAt`, `paymentMethod` (Phase 3 operator's-only path to paid)
docs/reviews/codex-20260428-1806.md:790:+        string paymentMethod
docs/reviews/codex-20260428-1806.md:5848:                                 'customerVpa', 'paymentMethod',
docs/reviews/codex-20260428-1857-rerun.md:790:+        string paymentMethod
docs/reviews/codex-20260428-1857-rerun.md:9030:    String? paymentMethod,
docs/reviews/codex-20260428-1919-final.md:790:+        string paymentMethod
docs/reviews/codex-20260428-1919-final.md:5336:                                 'customerVpa', 'paymentMethod',
docs/reviews/codex-20260428-1933-clean.md:794:+        string paymentMethod
docs/reviews/codex-20260428-1937-pass.md:799:+        string paymentMethod
docs/reviews/codex-20260428-1937-pass.md:7341:                                 'customerVpa', 'paymentMethod',
docs/reviews/codex-20260428-1942-p3.md:799:+        string paymentMethod
docs/reviews/codex-20260428-1942-p3.md:7727:packages/lib_core/lib/src/models\project_patch.dart-222-    String? paymentMethod,
docs/reviews/codex-20260428-1942-p3.md:7735:packages/lib_core/lib/src/models\project_patch.dart-249-    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;
docs/reviews/codex-20260428-1949-final2.md:845:+        string paymentMethod
docs/reviews/codex-20260428-1949-final2.md:8837:vaBodyFontdevaBodyFontItalicmonoFontgeneratepdfdatecommittedAtcreatedAtdateStrdaymonthshortIdpaymentMethodLabelpaymentM
docs/reviews/codex-20260428-1949-final2.md:9043:committedAt: , paidAt: , deliveredAt: , closedAt: , customerPhone: , customerVpa: , decisionCircleId: , paymentMethod: 
docs/reviews/codex-20260428-1949-final2.md:9525:ntItalicmonoFontpdfdateStrpaymentMethodLabelpaymentMethodनकद (डिलीवरी पर)बैंक ट्रांसफ़रउधार खाताheaderStylefontbodyStyl
docs/reviews/codex-20260428-1949-final2.md:9586:committedAt: , paidAt: , deliveredAt: , closedAt: , customerPhone: , customerVpa: , decisionCircleId: , paymentMethod: 
docs/reviews/codex-20260428-1949-final2.md:10444:playFontdevaBodyFontdevaBodyFontItalicmonoFontgeneratepdfdatecommittedAtcreatedAtdateStrdaymonthshortIdpaymentMethodLab
docs/reviews/codex-20260428-1949-final2.md:10445:elpaymentMethodUPIनकद (डिलीवरी पर)बैंक ट्रांसफ़रउधार खाताheaderStylefontbodyStylebodyBoldmonoStylemonoBoldsignatureStyl
docs/reviews/codex-20260428-1949-final2.md:10650:committedAt: , paidAt: , deliveredAt: , closedAt: , customerPhone: , customerVpa: , decisionCircleId: , paymentMethod: 
docs/reviews/codex-20260428-1949-final2.md:11128:vaBodyFontdevaBodyFontItalicmonoFontgeneratepdfdatecommittedAtcreatedAtdateStrdaymonthshortIdpaymentMethodLabelpaymentM
docs/reviews/codex-20260428-1949-final2.md:11334:committedAt: , paidAt: , deliveredAt: , closedAt: , customerPhone: , customerVpa: , decisionCircleId: , paymentMethod: 
docs/reviews/codex-20260428-1956-p0only.md:799:+        string paymentMethod
docs/reviews/codex-20260428-1956-p0only.md:6610:    String? paymentMethod,
docs/reviews/codex-20260428-1959-p0final.md:799:+        string paymentMethod
docs/reviews/codex-20260428-1959-p0final.md:9633:                                 'customerVpa', 'paymentMethod',
docs/reviews/codex-20260428-2006-p0final2.md:799:+        string paymentMethod
docs/reviews/codex-20260428-2010-p0final3.md:799:+        string paymentMethod
docs/reviews/codex-20260428-2010-p0final3.md:7945:438-                                 'customerVpa', 'paymentMethod',
docs/reviews/codex-20260428-2016-p0final4.md:799:+        string paymentMethod
docs/reviews/codex-20260428-2016-p0final4.md:11922:    String? paymentMethod,
firestore.rules:437:        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
firestore.rules:526:                              //     Stays in committed; only paymentMethod
firestore.rules:530:                               && request.resource.data.paymentMethod == 'cod'
firestore.rules:532:                                    'paymentMethod', 'updatedAt'
firestore.rules:559:                           //     paymentMethod, customerVpa,
firestore.rules:588:                           //     paymentMethod must be in {upi,bank_transfer};
firestore.rules:595:                            && request.resource.data.paymentMethod in ['upi', 'bank_transfer']
firestore.rules:597:                                 'state', 'paymentMethod', 'customerVpa', 'updatedAt'
firestore.rules:669:                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
packages/lib_core/lib/src/invoice/invoice_template.dart:114:    final paymentMethodLabel = switch (project.paymentMethod) {
packages/lib_core/lib/src/invoice/invoice_template.dart:194:          if (paymentMethodLabel.isNotEmpty) ...[
packages/lib_core/lib/src/invoice/invoice_template.dart:200:                pw.Text(paymentMethodLabel, style: captionStyle),
packages/lib_core/lib/src/models/project.dart:113:    String? paymentMethod,
packages/lib_core/lib/src/models/project_patch.dart:139:/// state == 'awaiting_verification', paymentMethod ∈ {upi, bank_transfer},
packages/lib_core/lib/src/models/project_patch.dart:140:/// affectedKeys ⊆ {state, paymentMethod, customerVpa, updatedAt}.
packages/lib_core/lib/src/models/project_patch.dart:155:      'paymentMethod': 'upi',
packages/lib_core/lib/src/models/project_patch.dart:170:/// target state == 'committed', paymentMethod == 'cod', affectedKeys ⊆
packages/lib_core/lib/src/models/project_patch.dart:171:/// {paymentMethod, updatedAt}.
packages/lib_core/lib/src/models/project_patch.dart:179:    // Phase 3: paymentMethod-only; no state change.
packages/lib_core/lib/src/models/project_patch.dart:181:      'paymentMethod': 'cod',
packages/lib_core/lib/src/models/project_patch.dart:202:      'paymentMethod': 'bank_transfer',
packages/lib_core/lib/src/models/project_patch.dart:233:    String? paymentMethod,
packages/lib_core/lib/src/models/project_patch.dart:260:    if (paymentMethod != null) out['paymentMethod'] = paymentMethod;
packages/lib_core/lib/src/models/project_patch.dart:272:///   2. Asserts paymentMethod ∈ {cash, upi, cod, bank_transfer}
packages/lib_core/lib/src/models/project_patch.dart:275:///      paymentMethod=arg in one atomic write.
packages/lib_core/lib/src/models/project_patch.dart:283:    required String paymentMethod,
packages/lib_core/lib/src/models/project_patch.dart:290:  bool get hasValidMethod => _allowedMethods.contains(paymentMethod);
packages/lib_core/lib/src/models/project_patch.dart:300:      'paymentMethod': paymentMethod,
packages/lib_core/lib/src/repositories/project_repo.dart:154:        patch.paymentMethod != null) {
packages/lib_core/lib/src/repositories/project_repo.dart:158:            'paymentMethod) require applyOperatorMarkPaidPatch / '
packages/lib_core/lib/src/repositories/project_repo.dart:192:  /// paymentMethod=arg.
packages/lib_core/lib/src/repositories/project_repo.dart:206:        'paymentMethod=${patch.paymentMethod} is not in '
packages/lib_core/lib/src/repositories/project_repo.dart:242:        'method=${patch.paymentMethod}');
packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_mark_paid_patch.dart:41:  // final illegalMarkPaid = ProjectOperatorMarkPaidPatch(paymentMethod: 'cash');
packages/lib_core/test/invoice/invoice_template_test.dart:43:    String? paymentMethod,
packages/lib_core/test/invoice/invoice_template_test.dart:70:      paymentMethod: paymentMethod ?? 'upi',
packages/lib_core/test/invoice/invoice_template_test.dart:79:    String? paymentMethod,
packages/lib_core/test/invoice/invoice_template_test.dart:86:        paymentMethod: paymentMethod,
packages/lib_core/test/invoice/invoice_template_test.dart:118:          paymentMethod: 'udhaar',
packages/lib_core/test/invoice/invoice_template_test.dart:129:        _payload(paymentMethod: 'cod'),
packages/lib_core/test/invoice/invoice_template_test.dart:137:        _payload(paymentMethod: 'bank_transfer'),
packages/lib_core/test/repositories/project_repo_test.dart:276:      expect(snap.data()!['paymentMethod'], 'upi');
packages/lib_core/test/repositories/project_repo_test.dart:349:    test('COD selection sets paymentMethod and does not advance state',
packages/lib_core/test/repositories/project_repo_test.dart:364:      // paymentMethod is 'cod', and the patch did NOT advance state to
packages/lib_core/test/repositories/project_repo_test.dart:366:      expect(snap.data()!['paymentMethod'], 'cod');
packages/lib_core/test/repositories/project_repo_test.dart:430:    test('committed → paid sets state, paidAt, amountReceivedByShop, paymentMethod',
packages/lib_core/test/repositories/project_repo_test.dart:436:        const ProjectOperatorMarkPaidPatch(paymentMethod: 'cod'),
packages/lib_core/test/repositories/project_repo_test.dart:441:      expect(data['paymentMethod'], 'cod');
packages/lib_core/test/repositories/project_repo_test.dart:452:        const ProjectOperatorMarkPaidPatch(paymentMethod: 'upi'),
packages/lib_core/test/repositories/project_repo_test.dart:465:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
packages/lib_core/test/repositories/project_repo_test.dart:483:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
packages/lib_core/test/repositories/project_repo_test.dart:494:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'crypto'),
packages/lib_core/test/repositories/project_repo_test.dart:508:          const ProjectOperatorMarkPaidPatch(paymentMethod: 'cash'),
packages/lib_core/test/repositories/project_repo_test.dart:711:    test('rejects paymentMethod write via generic operator patch', () async {
packages/lib_core/test/repositories/project_repo_test.dart:716:          const ProjectOperatorPatch(paymentMethod: 'cash'),
packages/lib_core/test/repositories/project_repo_test.dart:985:        'paymentMethod': 'upi',
tools/src/cross_tenant_integrity.test.ts:2567:            paymentMethod: 'upi',
tools/src/cross_tenant_integrity.test.ts:2574:    test('customer COD: paymentMethod-only update succeeds while in committed',
tools/src/cross_tenant_integrity.test.ts:2586:          .update({ paymentMethod: 'cod', updatedAt: new Date() }),
tools/src/cross_tenant_integrity.test.ts:2590:    test('customer COD: paymentMethod="upi" same-state write is REJECTED',
tools/src/cross_tenant_integrity.test.ts:2592:      // The same-state COD branch only allows paymentMethod == 'cod'. A
tools/src/cross_tenant_integrity.test.ts:2605:          .update({ paymentMethod: 'upi', updatedAt: new Date() }),
tools/src/cross_tenant_integrity.test.ts:2614:        paymentMethod: 'cash',
tools/src/cross_tenant_integrity.test.ts:2623:          .update({ paymentMethod: 'cod', updatedAt: new Date() }),
tools/src/cross_tenant_integrity.test.ts:2704:        paymentMethod: 'cash',
tools/src/cross_tenant_integrity.test.ts:2748:            paymentMethod: 'upi',
tools/src/cross_tenant_integrity.test.ts:2770:            paymentMethod: 'upi',
tools/src/cross_tenant_integrity.test.ts:2777:    test('committed → awaiting_verification SUCCEEDS with paymentMethod + customerVpa only',
tools/src/cross_tenant_integrity.test.ts:2791:            paymentMethod: 'upi',
tools/src/cross_tenant_integrity.test.ts:2798:    test('committed → awaiting_verification REJECTED if paymentMethod is cod',
tools/src/cross_tenant_integrity.test.ts:2812:            paymentMethod: 'cod',
tools/src/cross_tenant_integrity.test.ts:2818:    test('draft → committed cannot mutate paymentMethod', async () => {
tools/src/cross_tenant_integrity.test.ts:2833:            paymentMethod: 'upi', // smuggled — not in commit branch allowlist
tools/src/cross_tenant_integrity.test.ts:2945:    test('committed → cancelled cannot mutate paymentMethod', async () => {
tools/src/cross_tenant_integrity.test.ts:2958:            paymentMethod: 'upi', // smuggled
tools/src/cross_tenant_integrity.test.ts:2999:            paymentMethod: 'cash',
tools/src/cross_tenant_integrity.test.ts:3019:            paymentMethod: 'cash',
tools/src/cross_tenant_integrity.test.ts:3039:            paymentMethod: 'upi',
tools/src/cross_tenant_integrity.test.ts:3072:          paymentMethod: state === 'paid' ? 'upi' : null,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content apps\\customer_app\\lib\\features\\project\\payment_screen.dart | Select-Object -Index (380..450)" in C:\Alok\Business Projects\Almira-Project
 succeeded in 538ms:
              height: theme.tapTargetMin,
              child: OutlinedButton(
                onPressed: () {
                  context.go('/landing');
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.shopPrimary,
                  side: BorderSide(color: theme.shopPrimary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(YugmaRadius.md),
                  ),
                  textStyle: TextStyle(
                    fontFamily: theme.fontFamilyDevanagariBody,
                    fontSize: theme.isElderTier ? 18.0 : 15.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(strings.paymentSuccessBackHome),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Phase 3 success-stage copy helpers â€” branch on the actual project state
  // because the customer's tap may park the project in awaiting_verification
  // (UPI / bank transfer) or leave it in committed (COD). The local
  // PaymentFlowStage.submitted only means "the customer's flow finished".
  // ---------------------------------------------------------------------------

  String _successHeadline(PaymentFlowState flowState, AppStrings strings) {
    final state = flowState.project?.state;
    if (state == ProjectState.awaitingVerification) {
      return strings.awaitingVerificationMessage;
    }
    if (state == ProjectState.committed &&
        flowState.project?.paymentMethod == 'cod') {
      return strings.codConfirmNote;
    }
    return strings.paymentSuccessPakka;
  }

  String? _successSubtitle(PaymentFlowState flowState, AppStrings strings) {
    final state = flowState.project?.state;
    // For awaiting_verification + COD we already conveyed the wait in the
    // headline; no subtitle needed. The "paid" path keeps no subtitle to
    // match prior behavior.
    if (state == ProjectState.awaitingVerification ||
        (state == ProjectState.committed &&
            flowState.project?.paymentMethod == 'cod')) {
      return null;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Stage: error â€” retry
  // ---------------------------------------------------------------------------

  Widget _buildError(
    BuildContext context,
    WidgetRef ref,
    YugmaThemeExtension theme,
    PaymentFlowState flowState,
  ) {
    final errorText = switch (flowState.errorMessage) {
      'noUpiApp' => strings.noUpiAppFound,
      _ => strings.paymentFailed,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Get-Content packages\\lib_core\\lib\\lib_core.dart | Select-String -Pattern \"project_patch|project_repo\" -Context 0,0" in C:\Alok\Business Projects\Almira-Project
 succeeded in 450ms:

/// classes directly from `src/models/project_patch.dart` with `show` clauses
/// `tools/audit_project_patch_imports.sh` CI script enforces this.
export 'src/models/project_patch.dart';
export 'src/repositories/project_repo.dart';



codex
The new Phase 6 paths introduce data-integrity gaps: cancelled projects can be reopened via revert, and the append-only audit collection accepts malformed records. These issues should be fixed before considering the patch correct.

Full review comments:

- [P2] Block cancelled projects from the revert path — C:\Alok\Business Projects\Almira-Project\firestore.rules:655-655
  With this predicate, the new revert branch also matches `resource.data.state == 'cancelled'`, and `applyOperatorRevertPatch` mirrors that by rejecting only `draft`. When an operator reverts a cancelled project, the write can move it back to `draft` with nulled timestamps/amount even though `cancelled` has no outgoing transition in the state machine and the Phase 6 comment lists other source states; restrict the allowed source states to the intended revertable set.

- [P2] Require complete audit rows before create — C:\Alok\Business Projects\Almira-Project\firestore.rules:975-979
  Because `hasOnly` is the only shape check here, a same-shop operator using the REST API can create append-only audit docs that omit `projectId`, `reason`, `previousState`, `previousAmountReceivedByShop`, or `revertedAt`, and can set an `auditId` that does not match the `{auditId}` path. That leaves the new audit history polluted with malformed rows that cannot be repaired because updates/deletes are denied; require the full ProjectRepo field set and `request.resource.data.auditId == auditId` before allowing create.
2026-05-02T00:50:50.768743Z ERROR codex_core::session: failed to record rollout items: thread 019de622-dd0d-7713-b2cf-0680520545ee not found
2026-05-02T00:50:50.833408Z ERROR codex_core::session: failed to record rollout items: thread 019de622-dc39-7aa1-9fb2-0ca7e566e903 not found
The new Phase 6 paths introduce data-integrity gaps: cancelled projects can be reopened via revert, and the append-only audit collection accepts malformed records. These issues should be fixed before considering the patch correct.

Full review comments:

- [P2] Block cancelled projects from the revert path — C:\Alok\Business Projects\Almira-Project\firestore.rules:655-655
  With this predicate, the new revert branch also matches `resource.data.state == 'cancelled'`, and `applyOperatorRevertPatch` mirrors that by rejecting only `draft`. When an operator reverts a cancelled project, the write can move it back to `draft` with nulled timestamps/amount even though `cancelled` has no outgoing transition in the state machine and the Phase 6 comment lists other source states; restrict the allowed source states to the intended revertable set.

- [P2] Require complete audit rows before create — C:\Alok\Business Projects\Almira-Project\firestore.rules:975-979
  Because `hasOnly` is the only shape check here, a same-shop operator using the REST API can create append-only audit docs that omit `projectId`, `reason`, `previousState`, `previousAmountReceivedByShop`, or `revertedAt`, and can set an `auditId` that does not match the `{auditId}` path. That leaves the new audit history polluted with malformed rows that cannot be repaired because updates/deletes are denied; require the full ProjectRepo field set and `request.resource.data.auditId == auditId` before allowing create.
