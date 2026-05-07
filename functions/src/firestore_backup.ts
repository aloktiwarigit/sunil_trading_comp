// =============================================================================
// firestoreBackup — Sprint A (prod-readiness gate A9, drift §15.2.X).
//
// Scheduled daily at 04:00 IST. Triggers a managed Firestore export of every
// collection in the (default) database to a per-environment GCS bucket:
//
//   gs://{projectId}-firestore-backups/{YYYY-MM-DD}/
//
// The export is async — `exportDocuments()` returns a long-running operation
// (LRO); we log the operation name and return. The actual export completion
// is observable via the GCS bucket and `gcloud firestore operations list`.
//
// On every run we write an audit row to:
//   /system/firestore_backups/history/{auto}
//
// shape:
//   success →
//     { startedAt, completedAt, durationMs, outputUri, operationName,
//       projectId, executedByUid: 'system_firestore_backup' }
//   failure →
//     { startedAt, failedAt, durationMs, error, projectId,
//       executedByUid: 'system_firestore_backup' }
//
// Why v1.FirestoreAdminClient (not admin.firestore().exportDocuments)?
//   The data-plane Firestore client (firebase-admin/firestore default export)
//   has no exportDocuments method. Codex 2026-05-06 verified the idiomatic
//   path is the Admin client at firebase-admin/firestore.v1.FirestoreAdminClient
//   — same package, but the LRO surface. See docs/runbook/disaster_recovery.md
//   for the restore drill (RTO=4h, RPO=24h).
//
// Required IAM (one-time per environment, see staging-setup.md Step 5.7):
//   - Cloud Functions runtime SA: roles/datastore.importExportAdmin on project
//   - Firestore service agent: roles/storage.admin on the backups bucket
// =============================================================================

import * as admin from 'firebase-admin';
import { v1 } from 'firebase-admin/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { logger } from 'firebase-functions/v2';

const SYSTEM_UID = 'system_firestore_backup';
const AUDIT_COLLECTION = 'system';
const AUDIT_DOC_ID = 'firestore_backups';
const AUDIT_HISTORY_SUBCOLLECTION = 'history';

/**
 * Resolve the GCP project ID at runtime. Cloud Functions Gen 2 sets
 * GCLOUD_PROJECT automatically; GCP_PROJECT is the legacy fallback.
 * Throws if neither is set — refusing to silently back up to a wrong bucket.
 */
function resolveProjectId(): string {
  const projectId =
    process.env.GCLOUD_PROJECT ||
    process.env.GCP_PROJECT ||
    process.env.FIREBASE_PROJECT_ID;
  if (!projectId) {
    throw new Error(
      'firestoreBackup: cannot resolve GCP project ID — none of ' +
        'GCLOUD_PROJECT / GCP_PROJECT / FIREBASE_PROJECT_ID are set.',
    );
  }
  return projectId;
}

/**
 * Format a Date as YYYY-MM-DD in UTC. The schedule runs at 04:00 IST so the
 * UTC date is stable for the day's run (~22:30 UTC of the previous day).
 * Using IST date keeps the bucket prefix aligned with operator-facing dates.
 */
function dateKeyIst(now: Date): string {
  // 04:00 IST = 22:30 UTC previous day. Add IST offset (+5:30) to derive
  // the local date deterministically.
  const istMs = now.getTime() + (5 * 60 + 30) * 60 * 1000;
  const ist = new Date(istMs);
  return `${ist.getUTCFullYear()}-${String(ist.getUTCMonth() + 1).padStart(2, '0')}-${String(ist.getUTCDate()).padStart(2, '0')}`;
}

export const firestoreBackup = onSchedule(
  {
    schedule: '0 4 * * *',
    timeZone: 'Asia/Kolkata',
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 540, // export RPC is fast; LRO completes async.
    retryCount: 0,
  },
  async () => {
    const startedAt = new Date();
    const startedMs = startedAt.getTime();
    const db = admin.firestore();

    let projectId: string;
    try {
      projectId = resolveProjectId();
    } catch (err) {
      logger.error('firestoreBackup: project ID resolution failed', {
        error: err instanceof Error ? err.message : String(err),
      });
      // Best-effort audit row even when projectId is unknown.
      try {
        await db
          .collection(AUDIT_COLLECTION)
          .doc(AUDIT_DOC_ID)
          .collection(AUDIT_HISTORY_SUBCOLLECTION)
          .add({
            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
            failedAt: admin.firestore.FieldValue.serverTimestamp(),
            durationMs: Date.now() - startedMs,
            error: err instanceof Error ? err.message : String(err),
            executedByUid: SYSTEM_UID,
          });
      } catch (writeErr) {
        logger.error('firestoreBackup: audit write also failed', {
          error: writeErr instanceof Error ? writeErr.message : String(writeErr),
        });
      }
      // Re-throw so Cloud Scheduler marks invocation failed — same as export
      // errors. A missing project-ID means no backup was attempted; treating
      // this as green would silently skip daily backups.
      throw err;
    }

    const dateKey = dateKeyIst(startedAt);
    const outputUri = `gs://${projectId}-firestore-backups/${dateKey}`;

    logger.info('firestoreBackup: starting export', {
      projectId,
      outputUri,
      startedAt: startedAt.toISOString(),
    });

    // Separate export from audit so a Firestore audit-write failure never
    // masks an export failure (and vice versa).
    let exportError: unknown = null;
    let operationName = '';

    try {
      const client = new v1.FirestoreAdminClient();
      const databaseName = client.databasePath(projectId, '(default)');
      const [operation] = await client.exportDocuments({
        name: databaseName,
        outputUriPrefix: outputUri,
        collectionIds: [], // empty = all collection groups
      });
      operationName = operation.name ?? '';
      logger.info('firestoreBackup: export LRO submitted — verify GCS before restore', {
        projectId,
        outputUri,
        operationName,
      });
    } catch (err) {
      exportError = err;
      logger.error('firestoreBackup: export RPC failed', {
        projectId,
        outputUri,
        error: err instanceof Error ? err.message : String(err),
      });
    }

    // Best-effort audit write — never throws back to the caller.
    const eventAt = new Date();
    const durationMs = eventAt.getTime() - startedMs;
    try {
      if (exportError) {
        await db
          .collection(AUDIT_COLLECTION)
          .doc(AUDIT_DOC_ID)
          .collection(AUDIT_HISTORY_SUBCOLLECTION)
          .add({
            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
            failedAt: admin.firestore.Timestamp.fromDate(eventAt),
            durationMs,
            outputUri,
            error: exportError instanceof Error ? exportError.message : String(exportError),
            projectId,
            executedByUid: SYSTEM_UID,
          });
      } else {
        await db
          .collection(AUDIT_COLLECTION)
          .doc(AUDIT_DOC_ID)
          .collection(AUDIT_HISTORY_SUBCOLLECTION)
          .add({
            startedAt: admin.firestore.Timestamp.fromDate(startedAt),
            submittedAt: admin.firestore.Timestamp.fromDate(eventAt),
            durationMs,
            outputUri,
            operationName,
            projectId,
            executedByUid: SYSTEM_UID,
          });
      }
    } catch (writeErr) {
      logger.error('firestoreBackup: audit write failed (best-effort)', {
        error: writeErr instanceof Error ? writeErr.message : String(writeErr),
      });
    }

    // Re-throw export failure AFTER the best-effort audit write so Cloud
    // Scheduler marks the invocation failed and fires standard alerts.
    if (exportError) throw exportError;
  },
);
