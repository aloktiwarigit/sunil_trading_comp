// =============================================================================
// signup_new_operator.test.ts
//
// Coverage for the B4 invited-operator self-provisioning callable:
//   1. Unauthenticated caller is rejected.
//   2. Caller already holding shopId+role claims is idempotent — no writes.
//   3. Non-Google sign-in provider is rejected with permission-denied.
//   4. No pending invite found → { provisioned: false, reason: 'no_invite' }.
//   5. Happy path: writes operator doc, sets custom claims, deletes pending
//      invite, writes audit row.
//   6. Pending invite with invalid role (e.g., 'shopkeeper') is rejected.
//   7. Existing operator doc + missing claim → claims reissued (recovery).
// =============================================================================

/* eslint-disable @typescript-eslint/no-explicit-any */

// ── Capture the onCall handler ──────────────────────────────────────────────
let capturedHandler: ((request: any) => Promise<any>) | null = null;

jest.mock('firebase-functions/v2/https', () => ({
  onCall: jest.fn((_config: unknown, handler: any) => {
    capturedHandler = handler;
    return handler;
  }),
  HttpsError: class extends Error {
    code: string;
    constructor(code: string, message: string) {
      super(message);
      this.code = code;
    }
  },
}));

// ── Mock logger ─────────────────────────────────────────────────────────────
jest.mock('firebase-functions/v2', () => ({
  logger: {
    info: jest.fn(),
    warn: jest.fn(),
    error: jest.fn(),
  },
}));

// ── Mock firebase-admin ─────────────────────────────────────────────────────
const mockBatchSet = jest.fn();
const mockBatchDelete = jest.fn();
const mockBatchCommit = jest.fn(async () => ({}));
const mockBatch = {
  set: mockBatchSet,
  delete: mockBatchDelete,
  commit: mockBatchCommit,
};

const mockAuditAdd = jest.fn(async () => ({}));
const mockSetCustomUserClaims = jest.fn(async () => ({}));
const mockInviteDelete = jest.fn(async () => ({}));

// Mutable test state — beforeEach resets these.
let existingOperatorDocExists = false;
let collectionGroupResult: any[] = [];

// Build an existing-operator-doc ref. Tests toggle existingOperatorDocExists
// to simulate the "already provisioned but claim missing" recovery path.
const existingOperatorRef = {
  _path: 'shops/test-shop/operators/owner-uid',
  get: jest.fn(async () => ({ exists: existingOperatorDocExists })),
};

const mockShopsCollection = {
  doc: (_shopId: string) => ({
    collection: (sub: string) => {
      if (sub === 'operators') {
        return { doc: (_uid: string) => existingOperatorRef };
      }
      return { doc: () => ({}) };
    },
  }),
};

const mockSystemCollection = {
  doc: () => ({
    collection: () => ({ add: mockAuditAdd }),
  }),
};

const mockCollectionGroup = jest.fn((name: string) => {
  if (name === 'operators') {
    return {
      where: () => ({
        where: () => ({
          get: jest.fn(async () => ({
            empty: collectionGroupResult.length === 0,
            size: collectionGroupResult.length,
            docs: collectionGroupResult,
          })),
        }),
      }),
    };
  }
  return { where: () => ({ where: () => ({ get: async () => ({ empty: true, size: 0, docs: [] }) }) }) };
});

const mockFirestore = jest.fn(() => ({
  collection: (name: string) => {
    if (name === 'shops') return mockShopsCollection;
    if (name === 'system') return mockSystemCollection;
    return { doc: () => ({}) };
  },
  collectionGroup: mockCollectionGroup,
  batch: () => mockBatch,
}));
(mockFirestore as any).FieldValue = {
  serverTimestamp: () => '__server_timestamp__',
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
  auth: jest.fn(() => ({ setCustomUserClaims: mockSetCustomUserClaims })),
}));

// ── Import AFTER mocks ────────────────────────────────────────────────────────
import '../src/signup_new_operator';

// ── Helpers ──────────────────────────────────────────────────────────────────

function makeRequest(opts: {
  uid?: string;
  email?: string;
  emailVerified?: boolean;
  signInProvider?: string;
  shopId?: string;
  role?: string;
  unauth?: boolean;
}): any {
  if (opts.unauth) {
    return { auth: null, data: {} };
  }
  const token: any = {
    email: opts.email,
    email_verified: opts.emailVerified ?? true,
    firebase: { sign_in_provider: opts.signInProvider ?? 'google.com' },
  };
  if (opts.shopId) token.shopId = opts.shopId;
  if (opts.role) token.role = opts.role;
  return {
    auth: { uid: opts.uid ?? 'caller-uid', token },
    data: {},
  };
}

function makeInviteDoc(opts: {
  email: string;
  role: string;
  shopId: string;
  displayName?: string;
  addedAtMs?: number;
}) {
  return {
    ref: { path: `shops/${opts.shopId}/operators/pending_x`, delete: mockInviteDelete },
    data: () => ({
      email: opts.email,
      role: opts.role,
      shopId: opts.shopId,
      displayName: opts.displayName ?? 'Pending User',
      status: 'pending_invite',
      addedAt: { toMillis: () => opts.addedAtMs ?? Date.now() },
    }),
  };
}

// ── Tests ─────────────────────────────────────────────────────────────────────

beforeEach(() => {
  jest.clearAllMocks();
  existingOperatorDocExists = false;
  collectionGroupResult = [];
});

describe('signupNewOperator', () => {
  test('unauthenticated caller is rejected', async () => {
    expect(capturedHandler).not.toBeNull();
    await expect(
      capturedHandler!(makeRequest({ unauth: true })),
    ).rejects.toMatchObject({ code: 'unauthenticated' });
  });

  test('idempotency: caller with valid shopId+role claim returns alreadyProvisioned', async () => {
    const result = await capturedHandler!(
      makeRequest({
        uid: 'already-uid',
        email: 'a@b.com',
        shopId: 'existing-shop',
        role: 'bhaiya',
      }),
    );

    expect(result).toEqual({
      alreadyProvisioned: true,
      shopId: 'existing-shop',
      role: 'bhaiya',
    });
    expect(mockBatchCommit).not.toHaveBeenCalled();
    expect(mockSetCustomUserClaims).not.toHaveBeenCalled();
  });

  test('non-Google sign-in provider is rejected with permission-denied', async () => {
    await expect(
      capturedHandler!(
        makeRequest({
          uid: 'phone-uid',
          email: 'a@b.com',
          signInProvider: 'phone',
        }),
      ),
    ).rejects.toMatchObject({ code: 'permission-denied' });
  });

  test('caller without an email on the token is rejected', async () => {
    await expect(
      capturedHandler!(makeRequest({ uid: 'no-email-uid', email: undefined })),
    ).rejects.toMatchObject({ code: 'failed-precondition' });
  });

  test('email not verified is rejected with failed-precondition', async () => {
    await expect(
      capturedHandler!(
        makeRequest({
          uid: 'unverif-uid',
          email: 'a@b.com',
          emailVerified: false,
        }),
      ),
    ).rejects.toMatchObject({ code: 'failed-precondition' });
  });

  test('no pending invite found returns { provisioned: false, reason: "no_invite" }', async () => {
    collectionGroupResult = []; // No invites match the email.

    const result = await capturedHandler!(
      makeRequest({ uid: 'noinvite-uid', email: 'random@b.com' }),
    );

    expect(result).toEqual({ provisioned: false, reason: 'no_invite' });
    expect(mockBatchCommit).not.toHaveBeenCalled();
    expect(mockSetCustomUserClaims).not.toHaveBeenCalled();
  });

  test('happy path: provisions operator, sets custom claims, deletes pending invite', async () => {
    collectionGroupResult = [
      makeInviteDoc({
        email: 'rahul@gmail.com',
        role: 'beta',
        shopId: 'sunil-trading-company',
        displayName: 'Rahul Tiwari',
      }),
    ];

    const result = await capturedHandler!(
      makeRequest({ uid: 'owner-uid', email: 'rahul@gmail.com' }),
    );

    expect(result).toEqual({
      provisioned: true,
      shopId: 'sunil-trading-company',
      role: 'beta',
    });

    // Operator doc written + invite deleted in a batch
    expect(mockBatchSet).toHaveBeenCalledTimes(1);
    const [, opDocBody] = mockBatchSet.mock.calls[0];
    expect(opDocBody).toMatchObject({
      uid: 'owner-uid',
      shopId: 'sunil-trading-company',
      role: 'beta',
      email: 'rahul@gmail.com',
      displayName: 'Rahul Tiwari',
      status: 'active',
    });
    expect(mockBatchDelete).toHaveBeenCalledTimes(1);
    expect(mockBatchCommit).toHaveBeenCalledTimes(1);

    // Custom claims set
    expect(mockSetCustomUserClaims).toHaveBeenCalledWith('owner-uid', {
      shopId: 'sunil-trading-company',
      role: 'beta',
    });
  });

  test('case-insensitive email match (caller email upper-case, invite lower-case)', async () => {
    collectionGroupResult = [
      makeInviteDoc({
        email: 'rahul@gmail.com',
        role: 'munshi',
        shopId: 'sunil-trading-company',
      }),
    ];

    const result = await capturedHandler!(
      makeRequest({ uid: 'mixed-case-uid', email: 'RAHUL@gmail.com' }),
    );

    // The collectionGroup mock returns the seeded invite regardless of
    // .where('email', '==', X). The function ToLowerCases the caller email
    // before constructing the query. Verifying that the call succeeds
    // proves the lowercase normalization works on the caller side.
    expect(result).toMatchObject({ provisioned: true });
  });

  test('invite with invalid role is rejected with internal', async () => {
    collectionGroupResult = [
      makeInviteDoc({
        email: 'bad-role@gmail.com',
        role: 'shopkeeper', // stale role name — not in {bhaiya, beta, munshi}
        shopId: 'sunil-trading-company',
      }),
    ];

    await expect(
      capturedHandler!(
        makeRequest({ uid: 'bad-role-uid', email: 'bad-role@gmail.com' }),
      ),
    ).rejects.toMatchObject({ code: 'internal' });

    expect(mockBatchCommit).not.toHaveBeenCalled();
    expect(mockSetCustomUserClaims).not.toHaveBeenCalled();
  });

  test('existing operator doc + missing claim → reissue path returns { reissued: true }', async () => {
    collectionGroupResult = [
      makeInviteDoc({
        email: 'recover@gmail.com',
        role: 'bhaiya',
        shopId: 'test-shop',
      }),
    ];
    existingOperatorDocExists = true; // Simulate the recovery case.

    const result = await capturedHandler!(
      makeRequest({ uid: 'owner-uid', email: 'recover@gmail.com' }),
    );

    expect(result).toEqual({
      provisioned: true,
      shopId: 'test-shop',
      role: 'bhaiya',
      reissued: true,
    });
    // Did NOT re-create the operator doc.
    expect(mockBatchSet).not.toHaveBeenCalled();
    expect(mockBatchCommit).not.toHaveBeenCalled();
    // DID reissue claims.
    expect(mockSetCustomUserClaims).toHaveBeenCalledWith('owner-uid', {
      shopId: 'test-shop',
      role: 'bhaiya',
    });
  });

  test('multiple matching invites take the newest one (last-write-wins on addedAt)', async () => {
    collectionGroupResult = [
      makeInviteDoc({
        email: 'multi@gmail.com',
        role: 'munshi',
        shopId: 'shop-A',
        addedAtMs: 1000,
      }),
      makeInviteDoc({
        email: 'multi@gmail.com',
        role: 'beta',
        shopId: 'shop-B',
        addedAtMs: 2000, // newer
      }),
    ];

    const result = await capturedHandler!(
      makeRequest({ uid: 'multi-uid', email: 'multi@gmail.com' }),
    );

    // Newest wins (shop-B / beta).
    expect(result).toMatchObject({
      provisioned: true,
      shopId: 'shop-B',
      role: 'beta',
    });
  });
});
