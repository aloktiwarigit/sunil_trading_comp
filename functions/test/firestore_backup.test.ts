// =============================================================================
// firestoreBackup tests — prod-readiness A9, drift §15.2.X.
//
// Coverage:
//   1. Happy path: export submitted, /system/firestore_backups/history/{auto}
//      written with submittedAt + outputUri + operationName.
//   2. Failure path: exportDocuments throws → error logged + history doc
//      written with failedAt + error.
//   3. Project-id resolution failure: no GCLOUD_PROJECT → audit row written
//      with `error` field, never calls exportDocuments.
//   4. Schedule + region + retryCount config matches the project invariant
//      (asia-south1, retryCount=0, schedule '0 4 * * *', timezone Asia/Kolkata).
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
const mockLoggerError = jest.fn();
const mockLoggerWarn = jest.fn();

jest.mock('firebase-functions/v2', () => ({
  logger: {
    info: mockLoggerInfo,
    error: mockLoggerError,
    warn: mockLoggerWarn,
  },
}));

// ── Mock v1.FirestoreAdminClient (the LRO export client) ─────────────────────
const mockExportDocuments = jest.fn();
const mockDatabasePath = jest.fn(
  (projectId: string, db: string) => `projects/${projectId}/databases/${db}`,
);

jest.mock('firebase-admin/firestore', () => ({
  v1: {
    FirestoreAdminClient: jest.fn().mockImplementation(() => ({
      exportDocuments: mockExportDocuments,
      databasePath: mockDatabasePath,
    })),
  },
}));

// ── Mock firebase-admin (data-plane firestore for audit writes) ──────────────
const mockHistoryAdd = jest.fn(async () => ({ id: 'audit_doc_id' }));
const mockFirestore = jest.fn(() => ({
  collection: (name: string) => {
    if (name === 'system') {
      return {
        doc: (_docId: string) => ({
          collection: (_sub: string) => ({
            add: mockHistoryAdd,
          }),
        }),
      };
    }
    return {};
  },
}));
(mockFirestore as any).FieldValue = {
  serverTimestamp: () => '__server_timestamp__',
};
(mockFirestore as any).Timestamp = {
  fromDate: (d: Date) => ({ _seconds: Math.floor(d.getTime() / 1000) }),
};

jest.mock('firebase-admin', () => ({
  apps: [{ name: '[DEFAULT]' }],
  initializeApp: jest.fn(),
  firestore: mockFirestore,
}));

// ── Helpers ─────────────────────────────────────────────────────────────────
const ORIGINAL_ENV = { ...process.env };

function resetEnv(): void {
  process.env = { ...ORIGINAL_ENV };
  // Default project id for happy-path tests; tests can override / delete.
  process.env.GCLOUD_PROJECT = 'yugma-dukaan-test';
}

async function loadModule(): Promise<void> {
  jest.resetModules();
  await jest.isolateModulesAsync(async () => {
    await import('../src/firestore_backup');
  });
}

beforeEach(async () => {
  jest.clearAllMocks();
  resetEnv();
  await loadModule();
});

afterAll(() => {
  process.env = ORIGINAL_ENV;
});

// ── Tests ────────────────────────────────────────────────────────────────────

describe('firestoreBackup — onSchedule config (drift §15.2.X invariants)', () => {
  test('schedule, region, retryCount, timezone match project invariants', () => {
    expect(capturedConfig).toEqual(
      expect.objectContaining({
        schedule: '0 4 * * *',
        timeZone: 'Asia/Kolkata',
        region: 'asia-south1',
        retryCount: 0,
        memory: '256MiB',
      }),
    );
  });
});

describe('firestoreBackup — happy path', () => {
  test('submits export to gs://{projectId}-firestore-backups/{date} and writes audit row', async () => {
    expect(capturedHandler).not.toBeNull();

    mockExportDocuments.mockResolvedValueOnce([
      { name: 'projects/yugma-dukaan-test/databases/(default)/operations/op_123' },
    ]);

    await capturedHandler!();

    // exportDocuments called with correct database path + bucket prefix.
    expect(mockExportDocuments).toHaveBeenCalledTimes(1);
    const [exportArgs] = mockExportDocuments.mock.calls[0] as any[];
    expect(exportArgs.name).toBe(
      'projects/yugma-dukaan-test/databases/(default)',
    );
    expect(exportArgs.outputUriPrefix).toMatch(
      /^gs:\/\/yugma-dukaan-test-firestore-backups\/\d{4}-\d{2}-\d{2}$/,
    );
    expect(exportArgs.collectionIds).toEqual([]); // all collection groups

    // Audit row written with success shape.
    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
    expect(auditDoc).toEqual(
      expect.objectContaining({
        outputUri: expect.stringMatching(
          /^gs:\/\/yugma-dukaan-test-firestore-backups\/\d{4}-\d{2}-\d{2}$/,
        ),
        operationName:
          'projects/yugma-dukaan-test/databases/(default)/operations/op_123',
        projectId: 'yugma-dukaan-test',
        executedByUid: 'system_firestore_backup',
        durationMs: expect.any(Number),
      }),
    );
    expect(auditDoc.submittedAt).toBeDefined();
    expect(auditDoc.startedAt).toBeDefined();
    expect(auditDoc.failedAt).toBeUndefined();
    expect(auditDoc.error).toBeUndefined();

    // No error logger calls on success.
    expect(mockLoggerError).not.toHaveBeenCalled();
  });

  test('uses GCP_PROJECT when GCLOUD_PROJECT is unset', async () => {
    delete process.env.GCLOUD_PROJECT;
    process.env.GCP_PROJECT = 'yugma-dukaan-fallback';
    loadModule();

    mockExportDocuments.mockResolvedValueOnce([{ name: 'op/abc' }]);

    await capturedHandler!();

    const [exportArgs] = mockExportDocuments.mock.calls[0] as any[];
    expect(exportArgs.name).toBe(
      'projects/yugma-dukaan-fallback/databases/(default)',
    );
    expect(exportArgs.outputUriPrefix).toMatch(
      /^gs:\/\/yugma-dukaan-fallback-firestore-backups\//,
    );
  });
});

describe('firestoreBackup — failure paths', () => {
  test('export RPC failure logs error, writes failure audit row, and re-throws', async () => {
    mockExportDocuments.mockRejectedValueOnce(
      new Error('PERMISSION_DENIED: missing roles/datastore.importExportAdmin'),
    );

    // Handler must re-throw so Cloud Scheduler marks the invocation failed.
    await expect(capturedHandler!()).rejects.toThrow('PERMISSION_DENIED');

    // Error logger fired with structured fields.
    expect(mockLoggerError).toHaveBeenCalledWith(
      'firestoreBackup: export RPC failed',
      expect.objectContaining({
        projectId: 'yugma-dukaan-test',
        error: expect.stringContaining('PERMISSION_DENIED'),
      }),
    );

    // Audit row written with failure shape.
    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
    expect(auditDoc).toEqual(
      expect.objectContaining({
        error: expect.stringContaining('PERMISSION_DENIED'),
        projectId: 'yugma-dukaan-test',
        executedByUid: 'system_firestore_backup',
      }),
    );
    expect(auditDoc.failedAt).toBeDefined();
    expect(auditDoc.submittedAt).toBeUndefined();
  });

  test('missing project ID short-circuits before exportDocuments and writes failure row', async () => {
    delete process.env.GCLOUD_PROJECT;
    delete process.env.GCP_PROJECT;
    delete process.env.FIREBASE_PROJECT_ID;
    loadModule();

    // Missing project ID must cause the handler to throw so Cloud Scheduler
    // marks the run failed — not silently green with no backup attempted.
    await expect(capturedHandler!()).rejects.toThrow(/GCLOUD_PROJECT/);

    // Never reached the LRO client.
    expect(mockExportDocuments).not.toHaveBeenCalled();

    // Error logged + audit row written.
    expect(mockLoggerError).toHaveBeenCalledWith(
      'firestoreBackup: project ID resolution failed',
      expect.objectContaining({
        error: expect.stringContaining('GCLOUD_PROJECT'),
      }),
    );
    expect(mockHistoryAdd).toHaveBeenCalledTimes(1);
    const auditDoc = (mockHistoryAdd.mock.calls[0] as any[])[0];
    expect(auditDoc.error).toMatch(/GCLOUD_PROJECT/);
    expect(auditDoc.executedByUid).toBe('system_firestore_backup');
  });

  test('audit-write failure after success is logged but not thrown', async () => {
    mockExportDocuments.mockResolvedValueOnce([{ name: 'op/xyz' }]);
    mockHistoryAdd.mockRejectedValueOnce(new Error('Firestore unavailable'));

    // Handler must not throw — audit write failure is best-effort.
    await expect(capturedHandler!()).resolves.toBeUndefined();
  });
});
