# Disaster recovery runbook

> Restore Firestore from the most recent daily export when prod data is corrupted, deleted, or held by an attacker. **RTO = 4 hours. RPO = 24 hours.**

---

## What this is

`functions/src/firestore_backup.ts` is a scheduled Cloud Function (asia-south1, daily 04:00 IST, `retryCount=0`) that calls `v1.FirestoreAdminClient.exportDocuments()` to back up the entire `(default)` database to:

```
gs://{projectId}-firestore-backups/{YYYY-MM-DD}/
```

Each run writes an audit row to `/system/firestore_backups/history/{auto}` with the `outputUri` and the long-running operation name. A 30-day GCS lifecycle rule auto-deletes older exports (see `staging-setup.md` Step 5.7).

This runbook is the playbook for **restoring** from those exports. It mirrors the section structure of `kill_switch_response.md` so on-call paths are identical across runbooks.

**RTO/RPO budget (ADR drift §15.2.X):**

| Metric | Target | Rationale |
|---|---|---|
| **RTO** (recovery time objective) | **4 hours** | Sunil-bhaiya pilot can tolerate a half-day outage; Indian shop hours are 10:00–20:00 IST so a 4h window covers most realistic incidents without business impact. |
| **RPO** (recovery point objective) | **24 hours** | Daily export at 04:00 IST. Worst-case data loss = one day of writes (commits + chats + payments + udhaar). Acceptable at pilot scale (~1 shop, <50 customers). Tighten to 6h when shop count ≥10 by switching to PITR or 4-hour exports. |

---

## Trigger

| Channel | Signal |
|---|---|
| **Email** | Cloud Billing alert OR Crashlytics paged Alok with widespread Firestore read failures. |
| **App** | Operators / customers report missing data: orders gone, chats blank, udhaar ledger zeroed. |
| **Audit log** | `/system/firestore_backups/history/{auto}` shows last successful export — confirms how recent the recovery point is. |
| **Manual** | Bad rules deploy (`firebase deploy --only firestore:rules`) wiped client access; or a destructive Cloud Function bug overwrote a collection. |
| **Tenant breach kill-switch** | `multi_tenant_breach_response.md` triggered an auto kill-switch; if data was tampered with, restore is the next step. |

---

## Severity

| Tier | Condition | First action within |
|---|---|---|
| **P0 — page** | Real customer data corrupted or missing in prod, ongoing customer impact, and verified via spot-checks across multiple shops. | 15 min |
| **P1 — wake-up** | Single-shop scoped data loss, contained, no ongoing corruption (e.g., one operator deleted a doc by mistake). | 1 hour |
| **P2 — next day** | Staging or dev data loss, no customer impact. | next morning |
| **P3 — informational** | Restore drill (planned exercise — see Post-mortem §3 below). | n/a |

Default to P0 in production unless the blast radius is provably one shop.

---

## Containment (≤ 5 minutes)

The goal of containment is to **stop the bleed before restoring**, otherwise the restore will be overwritten by the same corrupting source.

1. **Identify the corrupting source.** Likely candidates:
   - A bad rules deploy → revert via `firebase deploy --only firestore:rules` from the previous git tag.
   - A runaway Cloud Function → `firebase functions:delete <name> --project prod` to halt it; investigate after restore.
   - A malicious operator → revoke their `bhaiya`/`beta`/`munshi` custom claim via the auth console; later revoke via `provisionNewShop` companion if implemented.
   - A compromised service account key → rotate immediately (`gcloud iam service-accounts keys list/delete`).

2. **Flip the kill-switch on the affected shop(s)** to freeze writes:
   ```
   /shops/{shopId}/featureFlags/runtime
     killSwitchActive: true
     firestoreWritesBlocked: true
     updatedAt: <serverTimestamp>
     updatedByUid: '<your-uid>'
   ```
   Apps detect within ~5 seconds and stop new writes (`KillSwitchListener`, `kill_switch_response.md`).

3. **Capture forensic state before restore** — copy the corrupted state into `gs://{projectId}-firestore-backups/forensic-{YYYY-MM-DD-HHmm}/`:
   ```bash
   gcloud firestore export "gs://${PROJECT}-firestore-backups/forensic-$(date +%Y-%m-%d-%H%M)" \
     --project="${PROJECT}"
   ```
   This is the audit trail for the post-mortem and any DPDP §8 breach notification obligation.

4. **Notify Alok** if you're not Alok. Restore decisions cross the Triple Zero invariant — do not run them solo.

---

## Diagnosis (5–30 minutes)

Before triggering restore, confirm what to restore from and to.

### 1. Find the most recent good export

```bash
PROJECT="yugma-dukaan-prod"
gsutil ls "gs://${PROJECT}-firestore-backups/" | sort | tail -10
```

The newest folder whose date predates the corruption event is your restore source.

Cross-check against `/system/firestore_backups/history`:
```bash
firebase firestore:get system/firestore_backups/history \
  --project "${PROJECT}" --limit 5
```
Pick the latest entry with `submittedAt` set (not `failedAt`). Note:
`exportDocuments()` submits an async LRO — `submittedAt` marks when the
operation was queued, not when the GCS file is ready. Verify the export exists
before restoring: `gsutil ls gs://yugma-dukaan-prod-firestore-backups/YYYY-MM-DD/`

### 2. Decide: restore-in-place vs restore-to-test-project

**Recommended:** restore to a separate test project first, validate, then either swap projects or selectively re-import.

| Option | When | Risk |
|---|---|---|
| **A — Restore-in-place over prod** | Total prod data loss; no concurrent writes (kill-switch held). | Overwrites everything. Cannot recover writes between the export and the corruption event — those are RPO loss. |
| **B — Restore to `yugma-dukaan-restore-test`** | Selective restore: only one collection or one shop is corrupted. | Higher RTO (extra import step). Lower blast radius. Recommended default. |

### 3. Confirm IAM is in place

```bash
PROJECT_NUMBER=$(gcloud projects describe "${PROJECT}" --format='value(projectNumber)')

# Importer must be the project's Firestore service agent.
gcloud projects get-iam-policy "${PROJECT}" \
  --flatten="bindings[].members" \
  --format="table(bindings.role, bindings.members)" \
  --filter="bindings.members:service-${PROJECT_NUMBER}@gcp-sa-firestore"
```

If `roles/datastore.importExportAdmin` is missing, see `staging-setup.md` Step 5.7.3 to add it before proceeding.

---

## Resolution

### Path A — restore-in-place (P0 only, full data loss)

**Pre-conditions:** kill-switch held on every active shop, Alok's explicit go-ahead, post-`forensic-{ts}` export captured.

```bash
PROJECT="yugma-dukaan-prod"
RESTORE_DATE="YYYY-MM-DD"   # the chosen good export

gcloud firestore import \
  "gs://${PROJECT}-firestore-backups/${RESTORE_DATE}" \
  --project="${PROJECT}"
```

Watch the operation:
```bash
gcloud firestore operations list --project="${PROJECT}"
gcloud firestore operations describe <operation-name> --project="${PROJECT}"
```

Once `done: true`:
1. Spot-check a sample of shops via Firebase console (look at `/shops/sunil-trading-company/projects` count, latest doc).
2. Run the cross-tenant integrity smoke test against prod:
   ```bash
   cd tools && npm run test:rules -- --project="${PROJECT}"
   ```
3. Reset the kill-switch flags (manual write per `kill_switch_response.md` Path A step 2).
4. Verify customer + shopkeeper apps reconnect and read correctly (force-quit + relaunch).

### Path B — restore to test project, selective re-import (default)

**Pre-conditions:** test project (`yugma-dukaan-restore-test`) provisioned with same region + Firestore database mode (Native).

```bash
TEST_PROJECT="yugma-dukaan-restore-test"
RESTORE_DATE="YYYY-MM-DD"

# 1. Grant the test project's Firestore SA read on the prod backup bucket.
TEST_PROJECT_NUMBER=$(gcloud projects describe "${TEST_PROJECT}" --format='value(projectNumber)')
gsutil iam ch \
  "serviceAccount:service-${TEST_PROJECT_NUMBER}@gcp-sa-firestore.iam.gserviceaccount.com:roles/storage.objectViewer" \
  "gs://yugma-dukaan-prod-firestore-backups"

# 2. Import.
gcloud firestore import \
  "gs://yugma-dukaan-prod-firestore-backups/${RESTORE_DATE}" \
  --project="${TEST_PROJECT}"

# 3. Validate the test project — Triple Zero invariant on a sample project.
firebase firestore:get "shops/sunil-trading-company/projects" \
  --project="${TEST_PROJECT}" --limit 3
```

Then choose:
- If only one collection / shop needs restoration → run a small Admin SDK script (template in `tools/src/restore_collection.ts` to be added in Phase B P1) that copies specific docs from `${TEST_PROJECT}` back to `${PROJECT}`. Always preserve existing prod docs unless Alok explicitly approves overwrite.
- If full prod restore is needed → switch to Path A.

### Path C — point-in-time recovery (deferred, post-pilot)

GCP Firestore PITR is not enabled on free / Spark plans. Phase C upgrade target — when shop count ≥10 and RPO needs to drop below 24h. Not in scope for prod-readiness Phase A.

---

## Communication

| Audience | When | Channel | Message template |
|---|---|---|---|
| **Alok (founder)** | Immediately on P0 detection | WhatsApp | "DR runbook fired on `{env}` — `{shopId or all}` data loss detected at `{time}`. Last good backup: `{date}`. RPO loss window: `{N hours}`. Containment held; awaiting restore decision." |
| **Sunil-bhaiya (operator)** | Within 30 min if customer-visible | WhatsApp | "Bhaiya, app mein ek system update chal raha hai — pichle 24 ghante ka data wapis aana shuru ho raha hai. Aaj ke commits + udhaar ki entries phir se daalni padengi. Customer ko bata dijiye." (Hindi: a system update is in progress — last 24h of data is being restored. Today's commits + udhaar entries will need to be re-entered. Inform customers.) |
| **Affected customers** | Within DPDP §8 timelines (max 72h) IF personal data was lost | n/a v1 | DPDP requires Data Protection Board notification within 72 hours of becoming aware of a personal-data breach. Use the `data-privacy@yugmalabs.ai` channel. |
| **Yugma Labs status page** | Eventually (post-shop #2) | n/a v1 | Not yet exists. |

---

## Post-mortem

After resolution, within 24h:

1. Add a row to `/system/firestore_backups/history` with `kind: 'incident'`, `incidentRootCause: '...'`, `restoreSource: 'gs://.../YYYY-MM-DD'`, `dataLossWindow: 'YYYY-MM-DD..YYYY-MM-DD'`, `restoreOperationName: '...'`.
2. Open a tracking task. Title: `Post-incident: DR restore {date} — {root cause}`.
3. **Schedule the next restore drill within 30 days.** Drills are how you find broken IAM, missing buckets, stale runbooks. Cadence:
   - Quarterly in pilot (≤3 shops): test-project restore (Path B), no prod impact.
   - Monthly post-pilot (≥4 shops): same.
   - Drill checklist:
     - [ ] Pick yesterday's export.
     - [ ] Restore to `yugma-dukaan-restore-test`.
     - [ ] Run cross-tenant integrity test against the restored project.
     - [ ] Verify Triple Zero invariant on `shops/shop_0/projects` sample.
     - [ ] Time-box: target full drill < 90 minutes (well under RTO=4h).
     - [ ] Capture results in `/system/firestore_backups/history/{auto}` with `kind: 'drill'`.
4. If RPO=24h was insufficient (i.e., the lost-write window contained material business state), file a Phase B/C drift item to tighten RPO via PITR or 4-hour exports.
5. If a runbook gap was found (missing IAM, wrong bucket name, broken command), file a runbook improvement against this file.

---

## See also

- `docs/architecture-source-of-truth.md` §15.2.X (this drift item).
- `functions/src/firestore_backup.ts` (the export function).
- `docs/runbook/staging-setup.md` Step 5.7 (bucket + IAM provisioning).
- `docs/runbook/kill_switch_response.md` (write-freeze before restore).
- `docs/runbook/multi_tenant_breach_response.md` (when the trigger was a tenant breach, not a bug).
- `docs/runbook/shop_deactivation_full_lifecycle.md` (DPDP §8 retention boundaries that interact with backup retention).
- GCP docs: [Firestore export/import](https://cloud.google.com/firestore/docs/manage-data/export-import), [Firestore IAM](https://cloud.google.com/firestore/docs/security/iam).
