// =============================================================================
// join_decision_circle.test.ts — joinToken backwards-compat (Codex P1-1).
//
// Validates that joinDecisionCircle accepts calls without a joinToken via the
// legacy SEC001 caller-uid-or-role fallback path, while still enforcing the
// token-verified path when a token IS provided.
//
// Coverage:
//   1. Fallback path: sourceUid caller, no joinToken → succeeds + warn logged
//   2. Fallback path: operator caller, no joinToken → succeeds + warn logged
//   3. Fallback path: unauthorized caller (not sourceUid/operator), no joinToken
//      → permission-denied
//   4. Token path: valid token + destUid caller → succeeds, verify called, no warn
//   5. Token path: invalid token → permission-denied
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// ── Capture the onCall handler ──────────────────────────────────────────────
// Must be declared before jest.mock() so the factory closure can reference it.
let capturedHandler: ((request: any) => Promise<any>) | null = null;

jest.mock('firebase-functions/v2/https', () => ({
  onCall: jest.fn((_config: unknown, handler: any) => {
    capturedHandler = handler;
    return handler;
  }),
  // Minimal HttpsError that carries .code so tests can match on it.
  HttpsError: class extends Error {
    code: string;
    constructor(code: string, message: string) {
      super(message);
      this.code = code;
    }
  },
}));

// ── Mock verifyJoinToken ────────────────────────────────────────────────────
// Variables starting with 'mock' are hoisted alongside jest.mock() so the
// factory can reference them safely (Jest treats them specially).
const mockVerifyJoinToken = jest.fn();
jest.mock('../src/lib/hmac_join_token', () => ({
  verifyJoinToken: (...args: any[]) => mockVerifyJoinToken(...args),
}));

// ── Mock logger ─────────────────────────────────────────────────────────────
const mockLoggerWarn = jest.fn();
const mockLoggerInfo = jest.fn();
const mockLoggerError = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    warn: mockLoggerWarn,
    info: mockLoggerInfo,
    error: mockLoggerError,
  },
}));

// ── Mock firebase-admin ─────────────────────────────────────────────────────
// mockTxnGet uses sentinel properties to distinguish refs:
//   _isShopRef            → the shop doc (must exist)
//   _isSourceMemberRef    → existing source DC member doc (must exist for the
//                           legacy phone-collision path to actually write)
//   anything else         → returns { exists: false }
const mockTxnGet = jest.fn(async (ref: any) => {
  if (ref && ref._isShopRef) return { exists: true, ref };
  if (ref && ref._isSourceMemberRef) {
    return {
      exists: true,
      ref,
      data: () => ({ uid: ref._memberUid, personas: [] }),
    };
  }
  return { exists: false, ref };
});
const mockTxnSet = jest.fn();
const mockTxnUpdate = jest.fn();
const mockTxnDelete = jest.fn();
const mockTxn = { get: mockTxnGet, set: mockTxnSet, update: mockTxnUpdate, delete: mockTxnDelete };

const mockAuditAdd = jest.fn(async () => ({}));

// Tracks every sub-collection name accessed on shopRef, in order. Used by the
// canonical-path contract test to assert the legacy phone-collision merge
// writes to `decision_circles` (snake_case plural — matches firestore.rules
// and customer app), NOT the legacy `decisionCircle` ghost collection.
const mockShopCollectionNames: string[] = [];

const mockShopRef: any = {
  _isShopRef: true,
  collection: (sub: string) => {
    mockShopCollectionNames.push(sub);
    // Accept both names so the same mock works against the buggy code (red)
    // and the fixed code (green). The contract test below asserts which
    // name was actually used.
    if (sub === 'decisionCircle' || sub === 'decision_circles') {
      // Mock doc ref used as the pre-fetched DC ref (keyed by projectId).
      const mockDcDocRef = { _isSourceMemberRef: true, _memberUid: SOURCE_UID, _collection: sub };
      return {
        doc: (uid: string) => {
          if (uid === SOURCE_UID) {
            return mockDcDocRef;
          }
          return { _memberRef: true, _collection: sub };
        },
        // Support the pre-transaction query: where('primaryCustomerUid', '==', sourceUid).get()
        // Returns a snapshot containing one mock DC doc owned by SOURCE_UID.
        where: (_field: string, _op: string, _val: string) => ({
          get: async () => ({
            docs: [{ ref: mockDcDocRef }],
          }),
        }),
      };
    }
    if (sub === 'projects' || sub === 'chatThreads') {
      // Support both the legacy where().get() path and the token path
      // doc(id).get() (Codex P1-2 — direct fetch avoids composite index).
      const emptySnap = { empty: true, docs: [], size: 0 };
      const q: any = { where: () => q, get: async () => emptySnap };
      return {
        where: () => q,
        // Return an existing thread that contains SOURCE_UID as a participant
        // so the token path can verify ownership + add DEST_UID.
        doc: (_id: string) => ({
          get: async () => ({
            exists: true,
            ref: { update: jest.fn() },
            data: () => ({ participantUids: ['uid_alice'] }),
          }),
          ref: {},
        }),
      };
    }
    return {};
  },
};

const mockBatchUpdate = jest.fn();
const mockBatchCommit = jest.fn(async () => ({}));
const mockBatch = { update: mockBatchUpdate, commit: mockBatchCommit };

const mockFirestore = jest.fn(() => ({
  collection: (name: string) => {
    if (name === 'shops') return { doc: () => mockShopRef };
    if (name === 'system') {
      return {
        doc: () => ({ collection: () => ({ add: mockAuditAdd }) }),
      };
    }
    return {};
  },
  runTransaction: async (fn: any) => fn(mockTxn),
  batch: () => mockBatch,
}));
(mockFirestore as any).FieldValue = {
  serverTimestamp: () => '__server_timestamp__',
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
}));

// ── Import the function under test AFTER mocks are registered ───────────────
import '../src/join_decision_circle';

// ── Helpers ─────────────────────────────────────────────────────────────────

interface AuthOpts {
  uid: string;
  shopId: string;
  role?: string;
}

function makeRequest(auth: AuthOpts, data: Record<string, unknown>): any {
  return {
    auth: {
      uid: auth.uid,
      token: {
        shopId: auth.shopId,
        ...(auth.role ? { role: auth.role } : {}),
      },
    },
    data,
  };
}

const SHOP_ID = 'sunil-trading-company';
const SOURCE_UID = 'uid_alice';
const DEST_UID = 'uid_bob';

// ── Tests ────────────────────────────────────────────────────────────────────

beforeEach(() => {
  jest.clearAllMocks();
  mockShopCollectionNames.length = 0;
});

describe('joinDecisionCircle — joinToken backwards-compat (Codex P1-1)', () => {
  describe('fallback path (no joinToken)', () => {
    test('sourceUid caller without joinToken succeeds and logs a warning', async () => {
      expect(capturedHandler).not.toBeNull();

      const result = await capturedHandler!(
        makeRequest(
          { uid: SOURCE_UID, shopId: SHOP_ID },
          { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
        ),
      );

      expect(result).toEqual({ success: true });
      expect(mockLoggerWarn).toHaveBeenCalledWith(
        expect.stringContaining('joinToken absent'),
        expect.objectContaining({ callerUid: SOURCE_UID, shopId: SHOP_ID }),
      );
      expect(mockVerifyJoinToken).not.toHaveBeenCalled();
    });

    test('operator caller without joinToken succeeds', async () => {
      const result = await capturedHandler!(
        makeRequest(
          { uid: 'uid_bhaiya', shopId: SHOP_ID, role: 'bhaiya' },
          { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
        ),
      );

      expect(result).toEqual({ success: true });
      expect(mockLoggerWarn).toHaveBeenCalledWith(
        expect.stringContaining('joinToken absent'),
        expect.any(Object),
      );
    });

    test('unauthorized caller without joinToken is rejected with permission-denied', async () => {
      await expect(
        capturedHandler!(
          makeRequest(
            { uid: 'uid_attacker', shopId: SHOP_ID },
            { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
          ),
        ),
      ).rejects.toMatchObject({ code: 'permission-denied' });
    });
  });

  describe('token path (joinToken provided)', () => {
    test('valid token with destUid caller succeeds without a fallback warning', async () => {
      mockVerifyJoinToken.mockReturnValue({
        ok: true,
        payload: {
          shopId: SHOP_ID,
          projectId: 'p_001',
          originalCustomerUid: SOURCE_UID,
          expiresAt: Date.now() + 999_999,
        },
      });

      const result = await capturedHandler!(
        makeRequest(
          { uid: DEST_UID, shopId: SHOP_ID },
          {
            sourceUid: SOURCE_UID,
            destUid: DEST_UID,
            shopId: SHOP_ID,
            joinToken: 'valid.token',
          },
        ),
      );

      expect(result).toEqual({ success: true });
      expect(mockVerifyJoinToken).toHaveBeenCalledWith('valid.token');
      expect(mockLoggerWarn).not.toHaveBeenCalled();
    });

    test('invalid token is rejected with permission-denied', async () => {
      mockVerifyJoinToken.mockReturnValue({ ok: false, error: 'bad_signature' });

      await expect(
        capturedHandler!(
          makeRequest(
            { uid: DEST_UID, shopId: SHOP_ID },
            {
              sourceUid: SOURCE_UID,
              destUid: DEST_UID,
              shopId: SHOP_ID,
              joinToken: 'forged.token',
            },
          ),
        ),
      ).rejects.toMatchObject({ code: 'permission-denied' });
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // A3 (drift §15.1.X / split-brain fix) — canonical-path contract
  //
  // Background: firestore.rules:920 matches `/decision_circles/{dcId}`
  // (snake_case plural). draft_controller.dart, persona_toggle.dart, and the
  // cross_tenant_integrity rules harness all use `decision_circles`. The
  // legacy phone-collision merge path in this CF previously wrote to
  // `decisionCircle` (camelCase singular) — a ghost collection that no rule
  // protects and no client reads.
  //
  // This test pins the canonical path. If anyone reverts to `decisionCircle`,
  // it fails immediately.
  // ──────────────────────────────────────────────────────────────────────────
  describe('A3 — decision_circles canonical-path contract', () => {
    test('legacy phone collision merge writes to /shops/{shopId}/decision_circles, not /decisionCircle', async () => {
      await capturedHandler!(
        makeRequest(
          { uid: SOURCE_UID, shopId: SHOP_ID },
          { sourceUid: SOURCE_UID, destUid: DEST_UID, shopId: SHOP_ID },
        ),
      );

      // Legacy path executes the DC migration block — must touch the
      // canonical collection name.
      expect(mockShopCollectionNames).toContain('decision_circles');
      // Defense-in-depth: legacy ghost collection must never be referenced.
      expect(mockShopCollectionNames).not.toContain('decisionCircle');

      // The migration now uses txn.update (not txn.set/delete) — it patches
      // primaryCustomerUid on the existing projectId-keyed DC doc rather than
      // moving to a uid-keyed dest doc and deleting the source.
      expect(mockTxnUpdate).toHaveBeenCalled();
      const updateCall = mockTxnUpdate.mock.calls[0];
      const updatedRef = updateCall[0];
      expect(updatedRef._collection).toBe('decision_circles');
      const updatePayload = updateCall[1];
      expect(updatePayload.primaryCustomerUid).toBe(DEST_UID);
    });

    test('token path (wa.me join) does not touch the DC collection at all', async () => {
      mockVerifyJoinToken.mockReturnValue({
        ok: true,
        payload: {
          shopId: SHOP_ID,
          projectId: 'p_001',
          originalCustomerUid: SOURCE_UID,
          expiresAt: Date.now() + 999_999,
        },
      });

      await capturedHandler!(
        makeRequest(
          { uid: DEST_UID, shopId: SHOP_ID },
          {
            sourceUid: SOURCE_UID,
            destUid: DEST_UID,
            shopId: SHOP_ID,
            joinToken: 'valid.token',
          },
        ),
      );

      // Token path is a participant add, not a merge — no DC doc rewrite.
      expect(mockShopCollectionNames).not.toContain('decision_circles');
      expect(mockShopCollectionNames).not.toContain('decisionCircle');
      expect(mockTxnUpdate).not.toHaveBeenCalled();
      expect(mockTxnSet).not.toHaveBeenCalled();
      expect(mockTxnDelete).not.toHaveBeenCalled();
    });
  });
});
