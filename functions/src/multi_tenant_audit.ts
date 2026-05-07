// =============================================================================
// multiTenantAudit — Sprint 5, R9 sentinel.
//
// Scheduled weekly on Sunday at 03:00 IST. For each shop, scans known
// subcollections and verifies:
//
//   1. shopId field in subcollection documents matches the parent path segment
//   2. shop_0 synthetic docs exist and are unmutated
//
// Violations are logged to /system/audit_results/{YYYY-MM-DD}.
// =============================================================================

import * as admin from 'firebase-admin';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { logger } from 'firebase-functions/v2';

import { sendBreachAlert, AuditViolation } from './lib/breach_notifier';

/// Constants.
const SYSTEM_UID = 'system_multi_tenant_audit';

/// Threshold above which a breach auto-flips the kill-switch on every active
/// shop. Mirrors kill_switch.ts:flipKillSwitchFlags() exactly — same flags,
/// same per-shop subcollection path, but `updatedByUid` is system_multi_tenant_audit
/// so operators can distinguish a breach-triggered freeze from a budget
/// breach in the runtime flag's `updatedByUid` field.
///
/// 10 is one full screen of violations — anything beyond is a systemic
/// failure (mass shopId mismatch, broken seed, malicious script). Single
/// shop bugs sit at 1-2 and trip the FCM page only.
const KILL_SWITCH_VIOLATION_THRESHOLD = 10;
const RUNTIME_FLAGS_SUBCOLLECTION = 'featureFlags';
const RUNTIME_FLAGS_DOC_ID = 'runtime';
const KILL_SWITCH_BATCH_SIZE = 500;

/// Known subcollections to audit for shopId consistency.
const AUDITABLE_SUBCOLLECTIONS = [
  'projects',
  'udhaarLedger',
  'inventory',
  'customers',
  'chatThreads',
  'operators',
  'voiceNotes',
  'curatedShortlists',
  'feedback',
];

/// Expected shape of the shop_0 synthetic sentinel document.
const SHOP_0_EXPECTED_FIELDS: Record<string, unknown> = {
  shopId: 'shop_0',
  synthetic: true,
};

interface Violation extends AuditViolation {
  // Narrows AuditViolation.type to the specific failure modes this CF emits.
  type: 'shopId_mismatch' | 'shop_0_missing' | 'shop_0_mutated';
}

export const multiTenantAudit = onSchedule(
  {
    schedule: '0 3 * * 0',       // Sunday 03:00.
    timeZone: 'Asia/Kolkata',
    region: 'asia-south1',
    memory: '256MiB',
    timeoutSeconds: 60,
    retryCount: 0,
  },
  async () => {
    const db = admin.firestore();

    logger.info('multiTenantAudit: audit started');

    const violations: Violation[] = [];

    // Fetch all shops.
    const shopsSnap = await db.collection('shops').get();

    if (shopsSnap.empty) {
      logger.info('multiTenantAudit: no shops to audit');
      return;
    }

    for (const shopDoc of shopsSnap.docs) {
      const shopId = shopDoc.id;

      // ── Check 1: Verify shopId field in subcollection documents ──
      for (const subcol of AUDITABLE_SUBCOLLECTIONS) {
        try {
          // Sample up to 100 docs per subcollection to stay within timeout.
          const subSnap = await db
            .collection('shops')
            .doc(shopId)
            .collection(subcol)
            .limit(100)
            .get();

          for (const subDoc of subSnap.docs) {
            const data = subDoc.data();
            if (data.shopId !== shopId) {
              violations.push({
                shopId,
                type: 'shopId_mismatch',
                subcollection: subcol,
                documentId: subDoc.id,
                details: `Expected shopId '${shopId}', found '${data.shopId}'`,
              });
            }
          }
        } catch (err) {
          logger.warn('Error auditing subcollection', {
            shopId,
            subcollection: subcol,
            error: err instanceof Error ? err.message : String(err),
          });
        }
      }

      // ── Check 2: Verify shop_0 synthetic sentinel ──
      try {
        const shop0Ref = db.collection('shops').doc('shop_0');
        const shop0Snap = await shop0Ref.get();

        if (!shop0Snap.exists) {
          // Only log this once (when processing the first shop).
          if (shopDoc === shopsSnap.docs[0]) {
            violations.push({
              shopId: 'shop_0',
              type: 'shop_0_missing',
              details: 'shop_0 synthetic document does not exist',
            });
          }
        } else if (shopDoc === shopsSnap.docs[0]) {
          // Verify expected fields on first pass only.
          const data = shop0Snap.data() ?? {};
          for (const [key, expectedVal] of Object.entries(
            SHOP_0_EXPECTED_FIELDS,
          )) {
            if (data[key] !== expectedVal) {
              violations.push({
                shopId: 'shop_0',
                type: 'shop_0_mutated',
                details: `Field '${key}': expected '${expectedVal}', found '${data[key]}'`,
              });
            }
          }
        }
      } catch (err) {
        logger.warn('Error checking shop_0 sentinel', {
          error: err instanceof Error ? err.message : String(err),
        });
      }
    }

    // ── Write audit results ──
    const today = new Date();
    const dateKey = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;

    try {
      await db
        .collection('system')
        .doc('audit_results')
        .collection(dateKey)
        .doc('summary')
        .set({
          auditedAt: admin.firestore.FieldValue.serverTimestamp(),
          shopsAudited: shopsSnap.size,
          violationCount: violations.length,
          violations: violations.slice(0, 100), // Cap stored violations.
          executedByUid: SYSTEM_UID,
        });
    } catch (err) {
      logger.error('Failed to write multi-tenant audit results', {
        error: err instanceof Error ? err.message : String(err),
      });
    }

    if (violations.length > 0) {
      logger.error('multiTenantAudit: violations found', {
        violationCount: violations.length,
        violations: violations.slice(0, 10),
      });

      // ── A11 (drift §15.3.I): page operators on every breach ──
      // For sentinel violations (shop_0_missing / shop_0_mutated), the shopId
      // is 'shop_0' which is the synthetic sentinel — it has no operator docs.
      // Route these to ALL real shops' operators so the page actually fires.
      const violationShopIds = Array.from(new Set(violations.map((v) => v.shopId)));
      const hasSentinelViolation = violationShopIds.includes('shop_0');
      const realShopIds = shopsSnap.docs
        .map((d) => d.id)
        .filter((id) => id !== 'shop_0');
      const affectedShopIds = hasSentinelViolation
        ? realShopIds.length > 0
          ? realShopIds
          : violationShopIds // fallback if somehow no real shops yet
        : violationShopIds;
      try {
        const result = await sendBreachAlert(violations, affectedShopIds);
        logger.warn('multiTenantAudit: breach alert dispatched', {
          violationCount: violations.length,
          affectedShopCount: affectedShopIds.length,
          tokensSent: result.tokensSent,
          tokensFailed: result.tokensFailed,
          alertDocId: result.alertDocId,
        });
      } catch (err) {
        logger.error('multiTenantAudit: breach alert dispatch failed', {
          error: err instanceof Error ? err.message : String(err),
        });
      }

      // ── A11 part 2 (drift §15.3.I): auto kill-switch on systemic breach ──
      // Above threshold = mass mismatch / runaway script / malicious actor.
      // Flip firestoreWritesBlocked on every active shop so writes stop while
      // multi_tenant_breach_response.md runbook is followed. Pattern mirrors
      // kill_switch.ts:flipKillSwitchFlags() exactly — same flag doc, same
      // batch chunking — but updatedByUid lets operators distinguish source.
      if (violations.length > KILL_SWITCH_VIOLATION_THRESHOLD) {
        try {
          await flipKillSwitchOnBreach(db, shopsSnap.docs);
          logger.error(
            'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
            {
              violationCount: violations.length,
              threshold: KILL_SWITCH_VIOLATION_THRESHOLD,
              shopsFrozen: shopsSnap.size,
            },
          );
        } catch (err) {
          logger.error('multiTenantAudit: auto kill-switch flip failed', {
            error: err instanceof Error ? err.message : String(err),
          });
        }
      }
    } else {
      logger.info('multiTenantAudit: clean — no violations');
    }

    logger.info('multiTenantAudit: audit complete', {
      shopsAudited: shopsSnap.size,
      violationCount: violations.length,
    });
  },
);

/// Flip the firestoreWritesBlocked + killSwitchActive flags on every active
/// shop's /shops/{shopId}/featureFlags/runtime doc. Mirrors kill_switch.ts
/// exactly except for `updatedByUid` (system_multi_tenant_audit instead of
/// system_kill_switch) so operators can attribute the flip to the breach
/// detector rather than a budget alert.
async function flipKillSwitchOnBreach(
  db: admin.firestore.Firestore,
  shopDocs: admin.firestore.QueryDocumentSnapshot[],
): Promise<void> {
  if (shopDocs.length === 0) return;
  const chunks: admin.firestore.QueryDocumentSnapshot[][] = [];
  for (let i = 0; i < shopDocs.length; i += KILL_SWITCH_BATCH_SIZE) {
    chunks.push(shopDocs.slice(i, i + KILL_SWITCH_BATCH_SIZE));
  }
  for (const chunk of chunks) {
    const batch = db.batch();
    for (const shopDoc of chunk) {
      const flagsRef = shopDoc.ref
        .collection(RUNTIME_FLAGS_SUBCOLLECTION)
        .doc(RUNTIME_FLAGS_DOC_ID);
      // Mirror the complete flag set from kill_switch.ts lines 250-254 so
      // KillSwitchListener.isXBlocked / otpAtCommitEnabled / authProviderStrategy
      // all reflect the freeze state. Without the full set, clients rebuild
      // auth as Firebase (not upi_only) and OTP stays enabled.
      batch.set(
        flagsRef,
        {
          killSwitchActive: true,
          cloudinaryUploadsBlocked: true,
          firestoreWritesBlocked: true,
          otpAtCommitEnabled: false,
          authProviderStrategy: 'upi_only',
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedByUid: SYSTEM_UID,
        },
        { merge: true },
      );
    }
    await batch.commit();
  }
}
