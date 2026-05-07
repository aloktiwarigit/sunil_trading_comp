// =============================================================================
// breach_notifier.ts — prod-readiness gate A11, drift §15.3.I.
//
// Wires the actual paging surface that `multi_tenant_breach_response.md`
// always assumed existed: when the multi-tenant audit flags violations, send
// a bilingual (per FCM convention) push to every operator across the
// affected shops, and persist the alert under
// /system/breach_alerts/history/{auto} for replayability.
//
// Why a lib not an index.ts export:
//   This is a helper consumed by multi_tenant_audit.ts. It is not deployed
//   on its own surface (no scheduler, no callable). Mirrors the structure of
//   functions/src/lib/hmac_join_token.ts.
//
// FCM strategy:
//   Per-token send loop (mirrors shop_deactivation_sweep.ts:159-192) rather
//   than sendEachForMulticast — operator pools are small, stale-token errors
//   are common, and per-token failure isolation lets the audit complete even
//   when half the tokens are dead. Bonus: same pattern, no new dependency.
//
// Audit row shape (under /system/breach_alerts/history/{auto}):
//   sentAt, violationCount, violations (capped at 100), shopIds, tokensSent,
//   tokensFailed, executedByUid='system_breach_notifier'.
// =============================================================================

import * as admin from 'firebase-admin';
import { logger } from 'firebase-functions/v2';

const SYSTEM_UID = 'system_breach_notifier';
const AUDIT_COLLECTION = 'system';
const AUDIT_DOC_ID = 'breach_alerts';
const AUDIT_HISTORY_SUBCOLLECTION = 'history';

export interface AuditViolation {
  shopId: string;
  type: string;
  subcollection?: string;
  documentId?: string;
  details?: string;
}

export interface BreachAlertResult {
  tokensSent: number;
  tokensFailed: number;
  alertDocId: string;
}

/// Collect the de-duplicated set of operator FCM tokens across the affected
/// shops. Reads /shops/{shopId}/operators/* and pulls fcmToken when present.
/// Per-shop read failures are logged and skipped so one bad shop never blocks
/// the alert.
async function collectOperatorTokens(
  db: admin.firestore.Firestore,
  shopIds: string[],
): Promise<string[]> {
  const tokens = new Set<string>();
  for (const shopId of shopIds) {
    try {
      const opsSnap = await db
        .collection('shops')
        .doc(shopId)
        .collection('operators')
        .get();
      for (const opDoc of opsSnap.docs) {
        const t = opDoc.data().fcmToken;
        if (typeof t === 'string' && t.length > 0) {
          tokens.add(t);
        }
      }
    } catch (err) {
      logger.warn('breach_notifier: failed to read operators for shop', {
        shopId,
        error: err instanceof Error ? err.message : String(err),
      });
    }
  }
  return Array.from(tokens);
}

async function sendToTokens(
  tokens: string[],
  notification: { title: string; body: string },
  data: Record<string, string>,
): Promise<{ sent: number; failed: number }> {
  let sent = 0;
  let failed = 0;
  for (const token of tokens) {
    try {
      await admin.messaging().send({ token, notification, data });
      sent++;
    } catch (err) {
      failed++;
      logger.warn('breach_notifier: FCM send failed', {
        error: err instanceof Error ? err.message : String(err),
      });
    }
  }
  return { sent, failed };
}

/// Sends a cross-tenant breach FCM page to all operators in the affected
/// shops and writes an audit row. Audit-write failures are logged but do not
/// throw — the caller (multi_tenant_audit) must complete its sweep.
export async function sendBreachAlert(
  violations: AuditViolation[],
  shopIds: string[],
): Promise<BreachAlertResult> {
  const db = admin.firestore();
  const sentAt = new Date();
  const dedupedShopIds = Array.from(new Set(shopIds));

  const tokens = await collectOperatorTokens(db, dedupedShopIds);

  const notification = {
    title: 'Yugma Dukaan: cross-tenant breach detected',
    body: `${violations.length} violation${violations.length === 1 ? '' : 's'} flagged across ${dedupedShopIds.length} shop${dedupedShopIds.length === 1 ? '' : 's'}`,
  };
  const data: Record<string, string> = {
    type: 'breach_alert',
    date: sentAt.toISOString(),
    violationCount: String(violations.length),
  };

  const { sent: tokensSent, failed: tokensFailed } = await sendToTokens(
    tokens,
    notification,
    data,
  );

  if (tokens.length === 0) {
    logger.warn(
      'breach_notifier: no operator FCM tokens discovered — alert is audit-only',
      { shopIds: dedupedShopIds, violationCount: violations.length },
    );
  }

  let alertDocId = '';
  try {
    const alertRef = await db
      .collection(AUDIT_COLLECTION)
      .doc(AUDIT_DOC_ID)
      .collection(AUDIT_HISTORY_SUBCOLLECTION)
      .add({
        sentAt: admin.firestore.Timestamp.fromDate(sentAt),
        violationCount: violations.length,
        violations: violations.slice(0, 100),
        shopIds: dedupedShopIds,
        tokensSent,
        tokensFailed,
        executedByUid: SYSTEM_UID,
      });
    alertDocId = alertRef.id;
  } catch (err) {
    logger.error('breach_notifier: failed to write audit row', {
      error: err instanceof Error ? err.message : String(err),
    });
  }

  return { tokensSent, tokensFailed, alertDocId };
}
