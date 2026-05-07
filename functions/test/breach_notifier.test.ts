// =============================================================================
// breach_notifier.test.ts — A11 paging helper unit tests.
//
// Coverage:
//   1. No tokens discovered → audit-only warning, history doc still written.
//   2. Tokens discovered → admin.messaging().send() called per token,
//      tokensSent count reflected in history doc.
//   3. Per-token send failure → counted in tokensFailed, doesn't abort batch.
//   4. Per-shop operators read failure → logged warn, doesn't abort
//      collection.
//   5. Audit-write failure → logged error, function still returns the
//      tokensSent/tokensFailed pair.
//   6. shopIds de-duplicated before iteration.
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// ── Mock logger ──────────────────────────────────────────────────────────────
const mockLoggerWarn = jest.fn();
const mockLoggerError = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    info: jest.fn(),
    warn: mockLoggerWarn,
    error: mockLoggerError,
  },
}));

// ── Mock firebase-admin ─────────────────────────────────────────────────────
//
// Per-shop operators map: { shopId → [{ fcmToken? }] }. Tests assign before
// invoking sendBreachAlert. opsReadShouldThrow allows simulating a per-shop
// read failure.
const operatorsByShop = new Map<string, Array<{ fcmToken?: string }>>();
const opsReadShouldThrow = new Set<string>();

const mockMessagingSend = jest.fn();
const historyAdd = jest.fn(async () => ({ id: 'audit_doc_xyz' }));

const mockFirestore = jest.fn(() => ({
  collection: (name: string) => {
    if (name === 'shops') {
      return {
        doc: (shopId: string) => ({
          collection: (sub: string) => {
            if (sub === 'operators') {
              return {
                get: async () => {
                  if (opsReadShouldThrow.has(shopId)) {
                    throw new Error(`simulated read failure on ${shopId}`);
                  }
                  const ops = operatorsByShop.get(shopId) ?? [];
                  return {
                    docs: ops.map((o, i) => ({
                      id: `op_${shopId}_${i}`,
                      data: () => o,
                    })),
                  };
                },
              };
            }
            return {};
          },
        }),
      };
    }
    if (name === 'system') {
      return {
        doc: (_id: string) => ({
          collection: (_sub: string) => ({
            add: historyAdd,
          }),
        }),
      };
    }
    return {};
  },
}));
(mockFirestore as any).Timestamp = {
  fromDate: (d: Date) => ({ _ts: d.getTime() }),
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
  messaging: () => ({ send: (...args: any[]) => mockMessagingSend(...args) }),
}));

// ── Import the helper AFTER mocks are registered ────────────────────────────
import { sendBreachAlert, AuditViolation } from '../src/lib/breach_notifier';

beforeEach(() => {
  jest.clearAllMocks();
  operatorsByShop.clear();
  opsReadShouldThrow.clear();
  mockMessagingSend.mockResolvedValue('msg_id_default');
});

const SAMPLE_VIOLATION: AuditViolation = {
  shopId: 'shop_1',
  type: 'shopId_mismatch',
  subcollection: 'udhaarLedger',
  documentId: 'udh-bad',
  details: 'Expected shop_1, got shop_other',
};

describe('sendBreachAlert — happy paths', () => {
  test('discovers tokens across multiple shops, sends one FCM per token, writes history doc', async () => {
    operatorsByShop.set('shop_1', [
      { fcmToken: 'tok_alpha' },
      { fcmToken: 'tok_beta' },
    ]);
    operatorsByShop.set('shop_2', [{ fcmToken: 'tok_gamma' }]);

    const result = await sendBreachAlert(
      [SAMPLE_VIOLATION, { ...SAMPLE_VIOLATION, shopId: 'shop_2' }],
      ['shop_1', 'shop_2'],
    );

    expect(mockMessagingSend).toHaveBeenCalledTimes(3);
    const sentTokens = mockMessagingSend.mock.calls
      .map((c) => (c[0] as any).token as string)
      .sort();
    expect(sentTokens).toEqual(['tok_alpha', 'tok_beta', 'tok_gamma']);

    // Each FCM has the breach notification + data shape.
    for (const call of mockMessagingSend.mock.calls) {
      const payload = call[0] as any;
      expect(payload.notification.title).toMatch(/cross-tenant breach/i);
      expect(payload.notification.body).toMatch(/2 violations/);
      expect(payload.data).toEqual(
        expect.objectContaining({
          type: 'breach_alert',
          violationCount: '2',
        }),
      );
      expect(typeof payload.data.date).toBe('string');
    }

    expect(result.tokensSent).toBe(3);
    expect(result.tokensFailed).toBe(0);
    expect(result.alertDocId).toBe('audit_doc_xyz');

    // History doc carries the affected shopIds and capped violations.
    expect(historyAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
    expect(auditDoc).toEqual(
      expect.objectContaining({
        violationCount: 2,
        shopIds: ['shop_1', 'shop_2'],
        tokensSent: 3,
        tokensFailed: 0,
        executedByUid: 'system_breach_notifier',
      }),
    );
    expect(auditDoc.violations).toHaveLength(2);
  });

  test('de-duplicates shopIds before reading operators', async () => {
    operatorsByShop.set('shop_1', [{ fcmToken: 'tok_alpha' }]);

    await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1', 'shop_1', 'shop_1']);

    // Only one FCM dispatched — no duplicate reads of shop_1's operators.
    expect(mockMessagingSend).toHaveBeenCalledTimes(1);
    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
    expect(auditDoc.shopIds).toEqual(['shop_1']);
  });

  test('de-duplicates tokens that appear on multiple operators', async () => {
    operatorsByShop.set('shop_1', [
      { fcmToken: 'tok_shared' },
      { fcmToken: 'tok_shared' },
    ]);

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockMessagingSend).toHaveBeenCalledTimes(1);
    expect(result.tokensSent).toBe(1);
  });
});

describe('sendBreachAlert — degraded paths', () => {
  test('no tokens discovered → warn + audit-only history row', async () => {
    operatorsByShop.set('shop_1', [{}]); // operator with no fcmToken field

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockMessagingSend).not.toHaveBeenCalled();
    expect(mockLoggerWarn).toHaveBeenCalledWith(
      expect.stringContaining('no operator FCM tokens'),
      expect.objectContaining({ shopIds: ['shop_1'] }),
    );

    expect(historyAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (historyAdd.mock.calls[0] as any[])[0];
    expect(auditDoc.tokensSent).toBe(0);
    expect(auditDoc.tokensFailed).toBe(0);
    expect(result.alertDocId).toBe('audit_doc_xyz');
  });

  test('per-token send failure counted in tokensFailed without aborting batch', async () => {
    operatorsByShop.set('shop_1', [
      { fcmToken: 'tok_good' },
      { fcmToken: 'tok_dead' },
    ]);

    mockMessagingSend
      .mockResolvedValueOnce('ok')
      .mockRejectedValueOnce(new Error('registration-token-not-registered'));

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockMessagingSend).toHaveBeenCalledTimes(2);
    expect(result.tokensSent).toBe(1);
    expect(result.tokensFailed).toBe(1);
    expect(mockLoggerWarn).toHaveBeenCalledWith(
      'breach_notifier: FCM send failed',
      expect.objectContaining({
        error: expect.stringContaining('registration-token-not-registered'),
      }),
    );
  });

  test('per-shop operators read failure logged and skipped — other shops still processed', async () => {
    opsReadShouldThrow.add('shop_broken');
    operatorsByShop.set('shop_ok', [{ fcmToken: 'tok_ok' }]);

    const result = await sendBreachAlert(
      [SAMPLE_VIOLATION],
      ['shop_broken', 'shop_ok'],
    );

    expect(mockLoggerWarn).toHaveBeenCalledWith(
      'breach_notifier: failed to read operators for shop',
      expect.objectContaining({ shopId: 'shop_broken' }),
    );
    expect(result.tokensSent).toBe(1); // shop_ok's token still delivered
  });

  test('audit-write failure logged but does not throw', async () => {
    operatorsByShop.set('shop_1', [{ fcmToken: 'tok' }]);
    historyAdd.mockRejectedValueOnce(new Error('Firestore down'));

    const result = await sendBreachAlert([SAMPLE_VIOLATION], ['shop_1']);

    expect(mockLoggerError).toHaveBeenCalledWith(
      'breach_notifier: failed to write audit row',
      expect.objectContaining({ error: expect.stringContaining('Firestore down') }),
    );
    expect(result.tokensSent).toBe(1); // delivery still happened
    expect(result.alertDocId).toBe(''); // audit row write failed → empty id
  });
});
