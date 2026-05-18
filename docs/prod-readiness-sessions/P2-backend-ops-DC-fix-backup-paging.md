You are implementing Phase A (P0) production readiness for Yugma Dukaan — backend stream.
Branch off from main into a worktree: feat/prod-readiness-A2-backend

CONTEXT (read these files first):
- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A3, A9, A11

MODEL: Opus 4.7

AUTONOMY INSTRUCTION: Implement autonomously. If any design decision is non-obvious,
run: codex exec "<question>" before proceeding. Never guess on Firebase/security architecture.

CRITICAL PROJECT INVARIANTS (never break these):
- All Firestore writes must include shopId field (multi-tenant isolation)
- All new Cloud Functions: region 'asia-south1', Node 22, retryCount=0 on schedulers
- No new top-level Firestore collections (subcollections under /shops/{shopId}/... or /system/)
- All new functions exported from functions/src/index.ts (handle this centrally — don't conflict)

=== GATE A3: Decision Circle path split-brain (HIGH severity bug fix) ===

Bug: functions/src/join_decision_circle.ts:209,212 writes to .collection('decisionCircle')
(camelCase singular). All other code uses 'decision_circles' (snake_case plural, matches
firestore.rules:920). This is a ghost collection write on the legacy phone-collision merge path.

Fix:
1. Read functions/src/join_decision_circle.ts lines 200-235 to understand the full context.
2. Change line 209: .collection('decisionCircle') → .collection('decision_circles')
3. Change line 212: .collection('decisionCircle') → .collection('decision_circles')
4. Read functions/test/join_decision_circle.test.ts (existing tests)
5. Add test: "legacy phone collision merge writes to canonical decision_circles path"
   - Set up emulator harness following hmac_join_token.test.ts pattern
   - Call joinDecisionCircle with no tokenPayload (legacy path)
   - Assert write lands at /shops/{shopId}/decision_circles/{uid}, NOT /decisionCircle/{uid}
6. Read tools/src/cross_tenant_integrity.test.ts lines 1-100 to understand harness pattern
7. Add a contract test in cross_tenant_integrity.test.ts:
   - Synthetic shop_1 legacy DC merge path writes ONLY to shops/shop_1/decision_circles
   - Cross-tenant denial: shop_2 operator cannot read shop_1's decision_circles

TDD: test first (red: assert collection path), fix line 209/212 (green), run npm test.
Commit A3: "fix(A3): resolve decision_circles path split-brain in join_decision_circle.ts"

=== GATE A9: Firestore daily backup CF + DR runbook ===

Work:
1. Read functions/src/multi_tenant_audit.ts and aggregate_cost_attribution.ts to understand
   the onSchedule + Admin SDK pattern used in this codebase. Mirror it exactly.

2. Create functions/src/firestore_backup.ts:
   - onSchedule('0 4 * * *', { timeZone: 'Asia/Kolkata', region: 'asia-south1', retryCount: 0, memory: '256MiB' })
   - Handler: export from Admin SDK firestore().settings({...}) then admin.firestore().exportDocuments(...)
     BUT: note that Cloud Firestore Admin SDK exportDocuments is NOT a direct method on admin.firestore().
     The correct API is via the Firestore Admin REST API or via gcloud SDK.
     BEFORE implementing, run: codex exec "What is the correct way to trigger Firestore export from a Cloud Function Gen 2 Node 22? Is it admin.firestore().exportDocuments(), google-cloud/firestore v7 DatastoreAdminClient, or gcloud REST? Show me the correct TypeScript code."
   - Output prefix: gs://yugma-dukaan-{env}-firestore-backups/{YYYY-MM-DD}
   - On success: write audit row to /system/firestore_backups/history/{auto} with { completedAt, outputUri, durationMs, exportedByUid: 'system_firestore_backup' }
   - On failure: logger.error with full error, write /system/firestore_backups/history/{auto} with { failedAt, error }

3. Add to functions/src/index.ts: export { firestoreBackup } from './firestore_backup.js';
   (This is the ONLY file in this stream that modifies index.ts — other streams don't touch it.)

4. Create functions/test/firestore_backup.test.ts:
   - Mock the Admin SDK export call
   - Assert: on success, /system/firestore_backups/history/{auto} doc has correct shape
   - Assert: on failure, error is logged and failure doc written

5. Create docs/runbook/disaster_recovery.md following the EXACT section structure of
   docs/runbook/kill_switch_response.md (Trigger → Severity → Containment → Diagnosis → Resolution → Communication → Post-mortem)
   Content: RTO=4h, RPO=24h, restore drill steps using gcloud firestore import, test project recommendation

6. Append to docs/runbook/staging-setup.md:
   "Step 5.6: Provision Firestore backup GCS bucket per environment"
   Include: gsutil mb command, lifecycle.json (delete after 30 days), IAM binding for Cloud Functions SA

7. Run: cd functions && npm test

TDD: test first (mock exports, assert /system/ write), implement (green), run npm test.
Commit A9: "feat(A9): daily Firestore backup CF + DR runbook + RTO/RPO — drift §15.2.X"

=== GATE A11: multiTenantAudit alert paging ===

Current state: multi_tenant_audit.ts violations only logger.error(). Nobody is paged.

Work:
1. Read functions/src/multi_tenant_audit.ts fully — understand where it writes summary doc.
2. Read functions/src/shop_deactivation_sweep.ts — understand FCM token discovery pattern.
3. Read functions/src/kill_switch.ts — understand how it writes to featureFlags/runtime.

4. Create functions/src/lib/breach_notifier.ts:
   - exportable function sendBreachAlert(violations: AuditViolation[], shopIds: string[]): Promise<void>
   - Step 1: collect operator FCM tokens from /shops/{shopId}/operators (fcmToken field)
   - Step 2: send FCM multicast via admin.messaging().sendMulticast({
       tokens: [...],
       notification: { title: 'Yugma Dukaan: Cross-tenant breach detected', body: `${violations.length} violations found` },
       data: { type: 'breach_alert', date: new Date().toISOString() }
     })
   - Step 3: write /system/breach_alerts/{auto} with { violationCount, violations: [...], sentAt, tokensSent }
   - Token discovery failures: log warn, continue (same pattern as deactivation sweep)

5. Modify functions/src/multi_tenant_audit.ts:
   - After writing summary doc, if flaggedCount > 0: call sendBreachAlert(violations, shopIds)
   - After sending, check: if flaggedCount > 10: write kill-switch flag to ALL active shops:
     firestore batch: for each shopId, set /shops/{shopId}/featureFlags/runtime { firestoreWritesBlocked: true, updatedByUid: 'system_multi_tenant_audit', updatedAt: serverTimestamp() }
     (mirror kill_switch.ts:1-80 exact pattern)

6. Create/extend functions/test/multi_tenant_audit.test.ts:
   - Emulator test: seed a cross-tenant violation (doc with wrong shopId)
   - Mock sendBreachAlert
   - Assert: breach_alerts doc written when flaggedCount > 0
   - Assert: kill-switch write when flaggedCount > 10 (use mock returning 11 violations)

7. Verify docs/runbook/multi_tenant_breach_response.md now matches the FCM/email path.
   Update if stale (it was written before the paging code existed).

8. Run: cd functions && npm test

TDD for each function.
Commit A11: "feat(A11): wire multiTenantAudit breach alerting — FCM page + auto kill-switch"

=== DONE CONDITION ===
- Branch feat/prod-readiness-A2-backend has 3 commits
- cd functions && npm test passes (all tests green including new ones)
- No new top-level Firestore collections introduced
- All new functions exported from index.ts once cleanly
- Codex consulted on any non-obvious API choice (especially A9 export API)

DO NOT touch: pubspec.yaml files, apps/ dart files, BaseLayout.astro, firestore.rules (A5 handles that), any CI workflow files (P3 handles those except A3's test file addition)
DO NOT merge or push. Leave for orchestrator.
