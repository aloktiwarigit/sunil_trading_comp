// =============================================================================
// multi_tenant_audit.test.ts — A11 alert paging + auto kill-switch.
//
// Coverage (drift §15.3.I, prod-readiness Phase A gate A11):
//   1. Clean audit (zero violations): no breach alert, no kill-switch flip.
//   2. Violations > 0 but ≤10: sendBreachAlert called once with violations
//      + affected shopIds; NO kill-switch flip.
//   3. Violations > 10: sendBreachAlert called AND kill-switch flipped on
//      every active shop with the multi-tenant-audit attribution UID.
//   4. sendBreachAlert throws: error logged, sweep still completes audit row
//      write (paging is best-effort).
//   5. Schedule + region + retryCount config invariants preserved.
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// ── Capture the onSchedule handler + config ─────────────────────────────────
let capturedHandler: (() => Promise<void>) | null = null;
let capturedConfig: any = null;

jest.mock('firebase-functions/v2/scheduler', () => ({
  onSchedule: jest.fn((config: any, handler: any) => {
    capturedConfig = config;
    capturedHandler = handler;
    return handler;
  }),
}));

// ── Mock logger ──────────────────────────────────────────────────────────────
const mockLoggerInfo = jest.fn();
const mockLoggerWarn = jest.fn();
const mockLoggerError = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    info: mockLoggerInfo,
    warn: mockLoggerWarn,
    error: mockLoggerError,
  },
}));

// ── Mock breach_notifier ─────────────────────────────────────────────────────
const mockSendBreachAlert = jest.fn();
jest.mock('../src/lib/breach_notifier', () => ({
  sendBreachAlert: (...args: any[]) => mockSendBreachAlert(...args),
}));

// ── Mock firebase-admin ─────────────────────────────────────────────────────
//
// The audit walks: db.collection('shops').get() → for each shop, multiple
// db.collection('shops').doc(shopId).collection(subcol).limit(100).get()
// reads + db.collection('shops').doc('shop_0').get() (sentinel check).
// Then writes summary at /system/audit_results/{date}/summary.
// Plus the new A11 paths: shopDocRef.collection('featureFlags').doc('runtime')
// for kill-switch writes.
//
// Test setup configures `subcollectionViolations` as a map: per (shopId,
// subcol) it returns docs with `data.shopId` set to a wrong value to
// generate violations. Default: clean.
//
// `mockShopsList` defines which shop docs the audit iterates over.
type SubcolKey = string; // `${shopId}::${subcol}`
const subcollectionViolations = new Map<SubcolKey, Array<{ id: string; shopId: any }>>();
let mockShopsList: string[] = [];
const killSwitchBatchSet = jest.fn();
const killSwitchBatchCommit = jest.fn(async () => undefined);
const summaryDocSet = jest.fn(async () => undefined);

const mockFirestore = jest.fn(() => {
  const buildShopDoc = (shopId: string) => {
    const shopRef: any = {
      _shopId: shopId,
      collection: (sub: string) => {
        if (sub === 'featureFlags') {
          return {
            doc: (_id: string) => ({ _flagsRef: true, _shopId: shopId }),
          };
        }
        // Subcollection read for shopId mismatch audit.
        return {
          limit: (_n: number) => ({
            get: async () => {
              const key: SubcolKey = `${shopId}::${sub}`;
              const docs = (subcollectionViolations.get(key) ?? []).map((d) => ({
                id: d.id,
                data: () => ({ shopId: d.shopId }),
              }));
              return { docs, size: docs.length, empty: docs.length === 0 };
            },
          }),
        };
      },
      get: async () => {
        // Used for shop_0 sentinel check.
        if (shopId === 'shop_0') {
          return {
            exists: true,
            data: () => ({ shopId: 'shop_0', synthetic: true }),
          };
        }
        return { exists: false, data: () => ({}) };
      },
      // For batch.set on the flags ref the batch does its own thing; this
      // ref doesn't need methods beyond what's used above.
    };
    return shopRef;
  };

  return {
    collection: (name: string) => {
      if (name === 'shops') {
        return {
          get: async () => ({
            empty: mockShopsList.length === 0,
            size: mockShopsList.length,
            docs: mockShopsList.map((shopId) => ({
              id: shopId,
              ref: buildShopDoc(shopId),
              data: () => ({}),
            })),
          }),
          doc: (shopId: string) => buildShopDoc(shopId),
        };
      }
      if (name === 'system') {
        return {
          doc: (_id: string) => ({
            collection: (_sub: string) => ({
              doc: (_did: string) => ({
                set: summaryDocSet,
              }),
            }),
          }),
        };
      }
      return {};
    },
    batch: () => ({
      set: killSwitchBatchSet,
      commit: killSwitchBatchCommit,
    }),
  };
});
(mockFirestore as any).FieldValue = {
  serverTimestamp: () => '__server_timestamp__',
};
(mockFirestore as any).Timestamp = {
  fromDate: (d: Date) => ({ _ts: d.getTime() }),
  fromMillis: (m: number) => ({ _ts: m }),
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
}));

// ── Import the function under test AFTER mocks are registered ───────────────
import '../src/multi_tenant_audit';

// ── Helpers ─────────────────────────────────────────────────────────────────

function seedClean(shopIds: string[]): void {
  mockShopsList = shopIds;
  subcollectionViolations.clear();
}

function seedShopIdMismatchOnLedger(
  shopId: string,
  count: number,
): void {
  const docs = Array.from({ length: count }, (_, i) => ({
    id: `udh-bad-${i}`,
    shopId: 'wrong-shop-id', // mismatched on purpose
  }));
  subcollectionViolations.set(`${shopId}::udhaarLedger`, docs);
}

beforeEach(() => {
  jest.clearAllMocks();
  mockShopsList = [];
  subcollectionViolations.clear();
  mockSendBreachAlert.mockResolvedValue({
    tokensSent: 0,
    tokensFailed: 0,
    alertDocId: 'alert_test_id',
  });
});

// ── Tests ────────────────────────────────────────────────────────────────────

describe('multiTenantAudit — onSchedule config invariants', () => {
  test('schedule + region + retryCount + timezone match project invariants', () => {
    expect(capturedConfig).toEqual(
      expect.objectContaining({
        schedule: '0 3 * * 0',
        timeZone: 'Asia/Kolkata',
        region: 'asia-south1',
        retryCount: 0,
      }),
    );
  });
});

describe('multiTenantAudit — A11 paging behaviour', () => {
  test('clean audit (zero violations) → no breach alert, no kill-switch flip', async () => {
    seedClean(['shop_0', 'shop_1']);

    await capturedHandler!();

    expect(mockSendBreachAlert).not.toHaveBeenCalled();
    expect(killSwitchBatchSet).not.toHaveBeenCalled();
    expect(killSwitchBatchCommit).not.toHaveBeenCalled();
  });

  test('violations > 0 but ≤ threshold → breach alert, no kill-switch flip', async () => {
    seedClean(['shop_0', 'shop_1']);
    // 3 mismatched docs in shop_1's udhaar ledger — all flagged but well
    // under the 10-violation kill-switch threshold.
    seedShopIdMismatchOnLedger('shop_1', 3);

    await capturedHandler!();

    expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);
    const [violationsArg, shopIdsArg] = mockSendBreachAlert.mock.calls[0] as any[];
    expect(violationsArg).toHaveLength(3);
    expect(violationsArg[0]).toEqual(
      expect.objectContaining({
        shopId: 'shop_1',
        type: 'shopId_mismatch',
        subcollection: 'udhaarLedger',
      }),
    );
    expect(shopIdsArg).toEqual(['shop_1']); // only the affected shop

    // Below threshold — no kill-switch flip.
    expect(killSwitchBatchSet).not.toHaveBeenCalled();
    expect(killSwitchBatchCommit).not.toHaveBeenCalled();
  });

  test('violations > threshold → breach alert AND kill-switch flipped on every active shop', async () => {
    seedClean(['shop_0', 'shop_1', 'shop_2']);
    // 11 mismatched docs — one over the threshold of 10 → systemic breach.
    seedShopIdMismatchOnLedger('shop_1', 11);

    await capturedHandler!();

    // Breach alert dispatched.
    expect(mockSendBreachAlert).toHaveBeenCalledTimes(1);

    // Kill-switch flipped on EVERY active shop (3 shops in this test).
    expect(killSwitchBatchSet).toHaveBeenCalledTimes(3);
    expect(killSwitchBatchCommit).toHaveBeenCalledTimes(1);

    // Each batch.set call writes the kill-switch flag shape with the
    // multi-tenant-audit attribution UID.
    for (const call of killSwitchBatchSet.mock.calls) {
      const [ref, payload, opts] = call as any[];
      expect(ref._flagsRef).toBe(true);
      expect(payload).toEqual(
        expect.objectContaining({
          killSwitchActive: true,
          firestoreWritesBlocked: true,
          updatedByUid: 'system_multi_tenant_audit',
        }),
      );
      expect(opts).toEqual({ merge: true });
    }

    // Error log captures the auto-flip event.
    expect(mockLoggerError).toHaveBeenCalledWith(
      'multiTenantAudit: KILL-SWITCH AUTO-FLIPPED on systemic breach',
      expect.objectContaining({
        violationCount: 11,
        threshold: 10,
        shopsFrozen: 3,
      }),
    );
  });

  test('breach alert dispatch failure is logged and does not crash sweep', async () => {
    seedClean(['shop_0', 'shop_1']);
    seedShopIdMismatchOnLedger('shop_1', 2);

    mockSendBreachAlert.mockRejectedValueOnce(
      new Error('FCM service unavailable'),
    );

    // Handler MUST NOT throw — paging is best-effort.
    await expect(capturedHandler!()).resolves.toBeUndefined();

    expect(mockLoggerError).toHaveBeenCalledWith(
      'multiTenantAudit: breach alert dispatch failed',
      expect.objectContaining({
        error: expect.stringContaining('FCM service unavailable'),
      }),
    );
  });

  test('summary doc still written when violations are present (existing invariant preserved)', async () => {
    seedClean(['shop_0', 'shop_1']);
    seedShopIdMismatchOnLedger('shop_1', 2);

    await capturedHandler!();

    expect(summaryDocSet).toHaveBeenCalledTimes(1);
    const [summaryPayload] = summaryDocSet.mock.calls[0] as any[];
    expect(summaryPayload).toEqual(
      expect.objectContaining({
        shopsAudited: 2,
        violationCount: 2,
        executedByUid: 'system_multi_tenant_audit',
      }),
    );
  });
});
