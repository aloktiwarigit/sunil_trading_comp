OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de696-64fd-7d32-b28d-2d8fb7504117
--------
user
changes against 'enterprise-hardening/phase-6'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 420ms:
 .remember/remember.md                         |  14 +
 firestore.rules                               |  44 ++-
 functions/src/index.ts                        |   1 +
 functions/src/update_message_preview.ts       | 328 +++++++++++++++++
 functions/test/update_message_preview.test.ts | 508 ++++++++++++++++++++++++++
 snap_now2.png                                 | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts      |  72 +++-
 7 files changed, 956 insertions(+), 11 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 -- firestore.rules functions/src/index.ts functions/src/update_message_preview.ts functions/test/update_message_preview.test.ts tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 380ms:
diff --git a/firestore.rules b/firestore.rules
index 0c98707..55a34af 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -748,16 +748,44 @@ service cloud.firestore {
                       && request.resource.data.customerUid == request.auth.uid
                       && callerShopMatchesOrUnset(shopId);
 
-        // Update: participants may update metadata fields only.
-        // shopId/customerUid/threadId are ownership fields — not in allowlist.
+        // Update: participants may update metadata fields only — split
+        // by actor so each side can only mutate its OWN unread counter.
+        // shopId / customerUid / threadId are ownership fields — never
+        // in any branch's allowlist.
+        //
+        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
+        // (phantom — no model attribute, no callers) to the canonical
+        // `unreadCountForShopkeeper` per chat_thread.dart:25.
+        //
+        // Phase 7a r4 (Codex r4 #2): partitioned by actor. Previously a
+        // shared allowlist let the thread customer write
+        // `unreadCountForShopkeeper` (the operator-owned counter), which
+        // would have allowed customers to spoof / clear the shopkeeper
+        // unread badge. Now:
+        //   - customer (resource.data.customerUid == auth.uid)
+        //     may write only `unreadCountForCustomer` + the preview
+        //     metadata fields.
+        //   - shop operator may write only `unreadCountForShopkeeper`
+        //     + the preview metadata fields.
+        // The CF (Admin SDK) bypasses rules and writes both sides as
+        // designed.
         allow update: if isSignedIn()
                       && shopIsWritable(shopId)
-                      && (resource.data.customerUid == request.auth.uid
-                          || isShopOperator(shopId))
-                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
-                           'unreadCountForCustomer', 'unreadCountForOperator',
-                           'lastMessagePreview', 'lastMessageAt', 'updatedAt'
-                         ]);
+                      && (
+                        // Customer branch — owns unreadCountForCustomer.
+                        (resource.data.customerUid == request.auth.uid
+                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
+                              'unreadCountForCustomer',
+                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
+                            ]))
+                        ||
+                        // Operator branch — owns unreadCountForShopkeeper.
+                        (isShopOperator(shopId)
+                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
+                              'unreadCountForShopkeeper',
+                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
+                            ]))
+                      );
 
         allow delete: if false;
 
diff --git a/functions/src/index.ts b/functions/src/index.ts
index d8c51a6..144778b 100644
--- a/functions/src/index.ts
+++ b/functions/src/index.ts
@@ -42,3 +42,4 @@ export { mediaCostMonitor } from './media_cost_monitor';
 export { generateWaMeLink } from './generate_wa_me_link';
 export { provisionNewShop } from './provision_new_shop';
 export { aggregateCostAttribution } from './aggregate_cost_attribution';
+export { updateMessagePreview } from './update_message_preview';
diff --git a/functions/src/update_message_preview.ts b/functions/src/update_message_preview.ts
new file mode 100644
index 0000000..b72b9c8
--- /dev/null
+++ b/functions/src/update_message_preview.ts
@@ -0,0 +1,328 @@
+// =============================================================================
+// updateMessagePreview — Phase 7 chat preview Cloud Function migration.
+//
+// Firestore-trigger CF on
+//   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
+// that:
+//   1. Derives a message preview by message type (text / voice_note /
+//      system / price_proposal).
+//   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
+//      and the chatThread doc in one batch.
+//   3. Increments the recipient-side unread counter on the chatThread doc:
+//        - authorRole == 'customer' → unreadCountForShopkeeper += 1
+//        - authorRole in {bhaiya, beta, munshi} → unreadCountForCustomer += 1
+//        - unknown / missing authorRole → log warning, do not increment.
+//
+// **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
+// at-least-once. The preview field writes are last-write-wins — safe to
+// retry. The unread-count increment is NOT idempotent — a retry will
+// double-increment. Phase 7 explicitly accepts this best-effort behavior
+// because either side opening the chat thread resets the count via the
+// existing ChatThreadParticipantPatch flow. Real idempotency (a
+// processed-events marker doc + transactional create) is queued for
+// Phase 9+.
+//
+// **Preview ordering caveat (Codex r1 #2 — accepted, queued for Phase 9+):**
+// Under concurrent or retried events, an older message's CF can run AFTER
+// a newer message's CF and overwrite the newer preview / lastMessageAt
+// values. The plan accepts this best-effort behavior because it self-heals
+// on the next message (the next CF call writes the actual newest preview).
+// Real ordering guarantees require a transactional read of stored
+// lastMessageAt + compare with message.sentAt before write — same Phase
+// 9+ slice as the idempotency marker.
+//
+// **Parent existence (Codex r1 #1 — fixed):** uses batch.update (NOT
+// batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
+// fails with NOT_FOUND if the parent doc does not exist, which is caught
+// and logged as a warn. Without this, set+merge would CREATE a malformed
+// chatThread doc (preview/unread fields only, no customerUid / shopId /
+// projectId), causing customer reads to be denied permanently.
+//
+// **Trusted unread routing (Codex r2 #1 — fixed):** the recipient-side
+// unread field is derived by comparing the trust-bound authorUid (the
+// message-create rule binds `request.resource.data.authorUid ==
+// request.auth.uid` per firestore.rules:784) with the parent thread's
+// `customerUid`. The previous form used the message's `authorRole` field,
+// which is NOT securely bound by the message-create rule and which the
+// price-acceptance flow legitimately writes as `'system'` with the
+// customer's authorUid — both cases would have routed the unread to the
+// wrong side. The new derivation is symmetric: authorUid == customerUid
+// → customer message → shopkeeper unread; otherwise → operator message
+// → customer unread.
+//
+// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
+// packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier drafts
+// of the rules included a phantom `unreadCountForOperator` field with no
+// model attribute; cleanup of that residue is queued separately.
+//
+// Phase 7 deploy ordering (CRITICAL):
+//   PR 7a: this CF + tests + index export (deploy + verify on staging)
+//   PR 7b: remove the existing client-side write in
+//          apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
+//   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
+//          allowlist in firestore.rules
+// 7a → 7b → 7c. Each as its own PR with its own Codex review.
+// =============================================================================
+
+import * as admin from 'firebase-admin';
+import {
+  FirestoreEvent,
+  onDocumentCreated,
+  QueryDocumentSnapshot,
+} from 'firebase-functions/v2/firestore';
+import { logger } from 'firebase-functions/v2';
+
+const PREVIEW_MAX_CHARS = 80;
+
+type MessageEvent = FirestoreEvent<
+  QueryDocumentSnapshot | undefined,
+  { shopId: string; threadId: string; messageId: string }
+>;
+
+/// Pure helper — exposed for unit testing.
+///
+/// Phase 7a r5 (Codex r5 #1): guards every read against the message
+/// document with typeof checks. Message docs are client-created and the
+/// create rule only enforces authorUid + thread membership — fields like
+/// `textBody`, `type`, `proposedPrice` are NOT shape-validated by the
+/// rule layer. A malformed write (e.g. textBody set to a Map) would
+/// previously have either crashed `substring` or written a non-string
+/// preview into the project doc via the Admin SDK.
+export function derivePreview(message: Record<string, unknown>): string {
+  const type = typeof message.type === 'string' ? message.type : undefined;
+  switch (type) {
+    case 'voice_note':
+      return '🎤 आवाज़ नोट';
+    case 'price_proposal': {
+      const rawPrice = message.proposedPrice;
+      if (typeof rawPrice === 'number' && Number.isFinite(rawPrice)) {
+        return `मूल्य प्रस्ताव: ₹${rawPrice.toLocaleString('en-IN')}`;
+      }
+      return 'मूल्य प्रस्ताव';
+    }
+    case 'text':
+    case 'system':
+    default: {
+      const text =
+        typeof message.textBody === 'string' ? message.textBody : '';
+      if (text.length > PREVIEW_MAX_CHARS) {
+        return `${text.substring(0, PREVIEW_MAX_CHARS)}…`;
+      }
+      return text || 'नया संदेश';
+    }
+  }
+}
+
+/// Exported for unit testing — allows the test suite to invoke the handler
+/// directly with a mocked admin.firestore() and a constructed event.
+export async function handleMessageCreate(event: MessageEvent): Promise<void> {
+  const snap = event.data;
+  if (!snap) {
+    logger.warn('updateMessagePreview: no snapshot in event');
+    return;
+  }
+  const message = snap.data();
+  const { shopId, threadId, messageId } = event.params;
+
+  const preview = derivePreview(message);
+  // Trust anchor: rule layer binds `request.resource.data.authorUid ==
+  // request.auth.uid` on message create (firestore.rules:784).
+  const authorUid = message.authorUid as string | undefined;
+
+  const db = admin.firestore();
+  const shopRef = db.collection('shops').doc(shopId);
+  // threadId == projectId (1:1 chat per project per PRD P2.4).
+  const projectRef = shopRef.collection('projects').doc(threadId);
+  const threadRef = shopRef.collection('chatThreads').doc(threadId);
+
+  // Pre-batch read of the chatThread doc, for two reasons:
+  //   (a) Verify it exists — Codex Phase 7a r1 #1. If the thread parent
+  //       is absent, return early so we don't even try to write a preview
+  //       (the batch.update on a missing parent would NOT_FOUND below
+  //       anyway, but reading first lets us also guard the project doc
+  //       which lives under the same conceptual session).
+  //   (b) Read the trusted `customerUid` for unread routing — Codex
+  //       Phase 7a r2 #1. Compared against the message's authorUid to
+  //       decide which side's unread counter to increment.
+  // Read project + chatThread parents in parallel.
+  //   - Project doc verified (a) to exist, (b) Codex r4 #1: to actually be
+  //     owned by the same customer the thread claims. The chatThread
+  //     create rule only enforces `customerUid == auth.uid`, NOT that the
+  //     threadId resolves to a project owned by that customer. So a
+  //     malicious customer could create chatThreads/{victimProjectId},
+  //     post a message, and trigger this Admin-SDK CF to overwrite the
+  //     victim's project preview. Verifying project.customerUid ==
+  //     thread.customerUid here closes that path defensively from the CF
+  //     side (the rule layer fix is queued for Phase 9+).
+  //   - chatThread doc read for the trusted customerUid (Codex r2 #1)
+  //     and for parent-existence (Codex r1 #1). If absent, project
+  //     update still flows (Codex r3 #1) so the first operator message
+  //     appears in the project list.
+  const [projectSnap, threadSnap] = await Promise.all([
+    projectRef.get(),
+    threadRef.get(),
+  ]);
+
+  if (!projectSnap.exists) {
+    // Without a project, we can neither verify ownership nor write a
+    // project preview. Skip entirely.
+    logger.warn(
+      'updateMessagePreview: project parent missing, skipping',
+      { shopId, threadId, messageId },
+    );
+    return;
+  }
+
+  const threadExists = threadSnap.exists;
+  const threadCustomerUid = threadExists
+    ? (threadSnap.data()?.customerUid as string | undefined)
+    : undefined;
+  const projectCustomerUid = projectSnap.data()?.customerUid as
+    | string
+    | undefined;
+
+  // Codex r4 #1: refuse to update the project preview when the thread's
+  // customerUid does not match the project's customerUid. This is the
+  // cross-customer thread-spoofing defense.
+  if (threadExists && threadCustomerUid !== projectCustomerUid) {
+    logger.warn(
+      'updateMessagePreview: thread.customerUid does not match project.customerUid — refusing to update preview (cross-customer spoof attempt)',
+      {
+        shopId,
+        threadId,
+        messageId,
+        threadCustomerUid,
+        projectCustomerUid,
+      },
+    );
+    return;
+  }
+
+  if (!threadExists) {
+    logger.warn(
+      'updateMessagePreview: chatThread parent missing, will update project preview only',
+      { shopId, threadId, messageId },
+    );
+  }
+
+  // Recipient-side unread routing — derived from the rule-bound authorUid
+  // and the parent thread's customerUid (trusted comparison). authorRole
+  // is intentionally ignored; see the doc-comment above.
+  let unreadField:
+    | 'unreadCountForShopkeeper'
+    | 'unreadCountForCustomer'
+    | null = null;
+  if (authorUid && threadCustomerUid) {
+    if (authorUid === threadCustomerUid) {
+      // Customer wrote the message — shopkeeper-side unread increments.
+      unreadField = 'unreadCountForShopkeeper';
+    } else {
+      // Anyone other than the thread's customer (operator) — customer-side.
+      unreadField = 'unreadCountForCustomer';
+    }
+  } else {
+    logger.warn(
+      'updateMessagePreview: cannot derive unread field — authorUid or thread.customerUid missing',
+      {
+        shopId,
+        threadId,
+        messageId,
+        authorUidPresent: authorUid != null,
+        threadCustomerUidPresent: threadCustomerUid != null,
+      },
+    );
+  }
+
+  const batch = db.batch();
+  const now = admin.firestore.FieldValue.serverTimestamp();
+
+  // Codex r1 #1: use batch.update (NOT batch.set+merge). update fails with
+  // NOT_FOUND if the parent doc does not exist, which we catch below. set
+  // with merge:true would silently CREATE a malformed parent doc.
+  batch.update(projectRef, {
+    lastMessagePreview: preview,
+    lastMessageAt: now,
+    updatedAt: now,
+  });
+
+  // Codex r3 #1: only enqueue the thread update if the thread doc exists.
+  // Skipping the thread write when missing avoids the batch-NOT_FOUND
+  // (which would also drop the project write because batch is atomic);
+  // the project write proceeds independently so the project/order list
+  // shows the first operator message even before the customer opens the
+  // chat (and creates the thread doc).
+  if (threadExists) {
+    const threadUpdate: Record<string, unknown> = {
+      lastMessagePreview: preview,
+      lastMessageAt: now,
+      updatedAt: now,
+    };
+    if (unreadField !== null) {
+      // NOT idempotent under at-least-once retry. See doc-comment.
+      threadUpdate[unreadField] = admin.firestore.FieldValue.increment(1);
+    }
+    batch.update(threadRef, threadUpdate);
+  }
+
+  try {
+    await batch.commit();
+  } catch (err: unknown) {
+    // Firestore Admin SDK rejects batch.update on a missing doc with a
+    // NOT_FOUND-class error. Treat as a defensive skip: the message is
+    // already written to the messages subcollection, but a parent /projects
+    // or /chatThreads doc is absent (typically because an operator wrote
+    // the first message before the customer-app created the chatThread).
+    // Logging warn (not error) keeps the function's success rate dashboards
+    // clean; the per-shop missing-parent rate should be the actual signal.
+    if (isNotFoundError(err)) {
+      logger.warn(
+        'updateMessagePreview: parent doc missing, skipping preview update',
+        {
+          shopId,
+          threadId,
+          messageId,
+          authorUid,
+          error: errorMessage(err),
+        },
+      );
+      return;
+    }
+    throw err;
+  }
+  logger.info('updateMessagePreview: applied', {
+    shopId,
+    threadId,
+    messageId,
+    unreadField,
+  });
+}
+
+function isNotFoundError(err: unknown): boolean {
+  if (typeof err !== 'object' || err === null) return false;
+  const code = (err as { code?: unknown }).code;
+  if (code === 5 || code === 'NOT_FOUND') return true;
+  const message = (err as { message?: unknown }).message;
+  if (typeof message === 'string' && /NOT_FOUND|No document to update/i.test(message)) {
+    return true;
+  }
+  return false;
+}
+
+function errorMessage(err: unknown): string {
+  if (err instanceof Error) return err.message;
+  if (typeof err === 'object' && err !== null) {
+    const m = (err as { message?: unknown }).message;
+    if (typeof m === 'string') return m;
+  }
+  return String(err);
+}
+
+export const updateMessagePreview = onDocumentCreated(
+  {
+    region: 'asia-south1',
+    document: 'shops/{shopId}/chatThreads/{threadId}/messages/{messageId}',
+    memory: '256MiB',
+    timeoutSeconds: 30,
+  },
+  handleMessageCreate,
+);
diff --git a/functions/test/update_message_preview.test.ts b/functions/test/update_message_preview.test.ts
new file mode 100644
index 0000000..af683d2
--- /dev/null
+++ b/functions/test/update_message_preview.test.ts
@@ -0,0 +1,508 @@
+// =============================================================================
+// updateMessagePreview tests — Phase 7 chat preview CF migration.
+//
+// Coverage (9 tests, no idempotency claim — see CF doc comment):
+//   1. text + customer    → preview written; unreadCountForShopkeeper += 1
+//   2. text + bhaiya      → preview written; unreadCountForCustomer += 1
+//   3. text + munshi      → same as bhaiya
+//   4. text + beta        → same as bhaiya
+//   5. voice_note         → preview is '🎤 आवाज़ नोट'
+//   6. system             → preview is first 80 chars of textBody
+//   7. price_proposal     → preview is 'मूल्य प्रस्ताव: ₹{price}'
+//   8. cross-tenant       → writes target shops/{eventShopId}, not other shops
+//   9. unknown authorRole → preview written; unread NOT incremented (warn)
+//
+// NOTE: at-least-once delivery is NOT tested as idempotent. The CF
+// explicitly accepts best-effort behavior for unread counters; real
+// idempotency is queued for Phase 9+. See update_message_preview.ts
+// doc comment.
+// =============================================================================
+
+/* eslint-disable @typescript-eslint/no-explicit-any */
+
+// ---- Mocks (must come before importing the CF) ----
+
+const mockBatchSet = jest.fn();
+const mockBatchUpdate = jest.fn();
+const mockBatchCommit = jest.fn().mockResolvedValue(undefined);
+const mockBatch = jest.fn(() => ({
+  set: mockBatchSet,
+  update: mockBatchUpdate,
+  commit: mockBatchCommit,
+}));
+
+interface DocRef {
+  _path: string;
+  get: () => Promise<{
+    exists: boolean;
+    data: () => Record<string, unknown> | undefined;
+  }>;
+}
+
+// Test-controlled doc shapes. Each test sets these before invoking
+// handleMessageCreate to control:
+//   - thread existence + customerUid (trusted unread routing — Codex r2 #1)
+//   - project existence + customerUid (cross-customer ownership check —
+//     Codex r4 #1)
+let mockThreadDoc: {
+  exists: boolean;
+  data?: Record<string, unknown>;
+} = {
+  exists: true,
+  data: { customerUid: 'cust-default' },
+};
+let mockProjectDoc: {
+  exists: boolean;
+  data?: Record<string, unknown>;
+} = {
+  exists: true,
+  data: { customerUid: 'cust-default' },
+};
+
+function makeDocRef(path: string): DocRef {
+  return {
+    _path: path,
+    get: async () => {
+      if (path.includes('/chatThreads/')) {
+        return {
+          exists: mockThreadDoc.exists,
+          data: () => mockThreadDoc.data,
+        };
+      }
+      if (path.includes('/projects/')) {
+        return {
+          exists: mockProjectDoc.exists,
+          data: () => mockProjectDoc.data,
+        };
+      }
+      // Other doc reads are not exercised by the current CF, but return a
+      // benign default so any future read-path additions don't silently throw.
+      return { exists: true, data: () => ({}) };
+    },
+  };
+}
+
+function makeShopRef(shopId: string): {
+  collection: (sub: string) => { doc: (id: string) => DocRef };
+} {
+  return {
+    collection: (sub: string) => ({
+      doc: (id: string) => makeDocRef(`shops/${shopId}/${sub}/${id}`),
+    }),
+  };
+}
+
+const mockFirestore = jest.fn(() => ({
+  collection: (name: string) => {
+    if (name !== 'shops') {
+      throw new Error(`Unexpected top-level collection: ${name}`);
+    }
+    return {
+      doc: (shopId: string) => makeShopRef(shopId),
+    };
+  },
+  batch: mockBatch,
+}));
+
+const SERVER_TS_SENTINEL = Symbol('server-ts');
+const incrementSpy = jest.fn((n: number) => ({ _increment: n }));
+
+jest.mock('firebase-admin', () => ({
+  firestore: Object.assign(
+    () => mockFirestore(),
+    {
+      FieldValue: {
+        serverTimestamp: () => SERVER_TS_SENTINEL,
+        increment: (n: number) => incrementSpy(n),
+      },
+    },
+  ),
+  initializeApp: jest.fn(),
+}));
+
+jest.mock('firebase-functions/v2', () => ({
+  logger: {
+    info: jest.fn(),
+    warn: jest.fn(),
+    error: jest.fn(),
+  },
+}));
+
+// onDocumentCreated is invoked at module load to wrap the handler. Stub it
+// so we can extract the handler that update_message_preview.ts passes in,
+// without actually subscribing to Firestore events.
+jest.mock('firebase-functions/v2/firestore', () => ({
+  onDocumentCreated: (_options: unknown, handler: unknown) => handler,
+}));
+
+// ---- Imports (after mocks are wired) ----
+
+import {
+  derivePreview,
+  handleMessageCreate,
+} from '../src/update_message_preview';
+
+// Helper: build a fake event with the shape the handler reads.
+function makeEvent(opts: {
+  shopId?: string;
+  threadId?: string;
+  messageId?: string;
+  data: Record<string, unknown>;
+}): any {
+  return {
+    data: { data: () => opts.data },
+    params: {
+      shopId: opts.shopId ?? 'shop_1',
+      threadId: opts.threadId ?? 't-1',
+      messageId: opts.messageId ?? 'm-1',
+    },
+  };
+}
+
+// Helper: scan mockBatchUpdate (and mockBatchSet for legacy) calls for a
+// write to a specific path. Returns the update map argument, or undefined
+// if no such write happened. Phase 7a r1 (Codex r1 #1) switched the CF
+// from batch.set+merge to batch.update; this helper looks at both so the
+// helper survives any future tweaks.
+function findWrite(path: string): Record<string, unknown> | undefined {
+  for (const call of mockBatchUpdate.mock.calls) {
+    const ref = call[0] as DocRef;
+    if (ref._path === path) {
+      return call[1] as Record<string, unknown>;
+    }
+  }
+  for (const call of mockBatchSet.mock.calls) {
+    const ref = call[0] as DocRef;
+    if (ref._path === path) {
+      return call[1] as Record<string, unknown>;
+    }
+  }
+  return undefined;
+}
+
+beforeEach(() => {
+  mockBatchSet.mockClear();
+  mockBatchUpdate.mockClear();
+  mockBatchCommit.mockClear();
+  mockBatchCommit.mockResolvedValue(undefined);
+  mockBatch.mockClear();
+  mockFirestore.mockClear();
+  incrementSpy.mockClear();
+  // Default: thread + project both exist, customerUid 'alice' on both
+  // (matching, so ownership check passes). Tests override per scenario.
+  mockThreadDoc = {
+    exists: true,
+    data: { customerUid: 'alice' },
+  };
+  mockProjectDoc = {
+    exists: true,
+    data: { customerUid: 'alice' },
+  };
+});
+
+describe('updateMessagePreview — derivePreview pure helper', () => {
+  test('text type returns first 80 chars; longer text gets ellipsis', () => {
+    expect(derivePreview({ type: 'text', textBody: 'hello' })).toBe('hello');
+    const long = 'a'.repeat(120);
+    const out = derivePreview({ type: 'text', textBody: long });
+    expect(out.length).toBe(81); // 80 + ellipsis
+    expect(out.endsWith('…')).toBe(true);
+  });
+
+  test('voice_note returns the canonical Hindi label', () => {
+    expect(derivePreview({ type: 'voice_note' })).toBe('🎤 आवाज़ नोट');
+  });
+
+  test('price_proposal formats price with INR locale', () => {
+    expect(
+      derivePreview({ type: 'price_proposal', proposedPrice: 25000 }),
+    ).toBe('मूल्य प्रस्ताव: ₹25,000');
+  });
+
+  test('price_proposal without proposedPrice returns the bare label', () => {
+    expect(derivePreview({ type: 'price_proposal' })).toBe('मूल्य प्रस्ताव');
+  });
+
+  test('system type uses textBody like text type', () => {
+    expect(derivePreview({ type: 'system', textBody: 'Order confirmed' }))
+      .toBe('Order confirmed');
+  });
+
+  test('empty text falls back to default Hindi placeholder', () => {
+    expect(derivePreview({ type: 'text', textBody: '' })).toBe('नया संदेश');
+    expect(derivePreview({ type: 'text' })).toBe('नया संदेश');
+  });
+
+  test('r5 (Codex r5 #1) — non-string textBody falls back to placeholder, never crashes', () => {
+    // Message docs are client-created; the create rule does not validate
+    // textBody's type. A malformed write that sets textBody to a map or
+    // number must NOT crash substring nor write a non-string into the
+    // project preview. After r5 the helper guards typeof.
+    expect(
+      derivePreview({ type: 'text', textBody: { length: 200 } as unknown }),
+    ).toBe('नया संदेश');
+    expect(
+      derivePreview({ type: 'text', textBody: 12345 as unknown as string }),
+    ).toBe('नया संदेश');
+  });
+
+  test('r5 (Codex r5 #1) — non-number proposedPrice falls back to bare label', () => {
+    expect(
+      derivePreview({
+        type: 'price_proposal',
+        proposedPrice: 'NaN' as unknown as number,
+      }),
+    ).toBe('मूल्य प्रस्ताव');
+    // NaN itself is technically a number but not finite; should also fall back.
+    expect(
+      derivePreview({ type: 'price_proposal', proposedPrice: Number.NaN }),
+    ).toBe('मूल्य प्रस्ताव');
+  });
+
+  test('r5 (Codex r5 #1) — non-string type defaults to text branch', () => {
+    // type might be missing or a non-string. Falls through to the
+    // text/system default branch and uses textBody if present.
+    expect(
+      derivePreview({ type: 42 as unknown as string, textBody: 'hello' }),
+    ).toBe('hello');
+  });
+});
+
+describe('updateMessagePreview — handleMessageCreate', () => {
+  test('customer message (authorUid == thread.customerUid) → unreadCountForShopkeeper += 1', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'text',
+          textBody: 'kab tak ready ho jayega?',
+          authorUid: 'alice', // matches thread.customerUid
+          authorRole: 'customer',
+        },
+      }),
+    );
+
+    expect(mockBatchCommit).toHaveBeenCalledTimes(1);
+
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite).toBeDefined();
+    expect(projectWrite!.lastMessagePreview).toBe('kab tak ready ho jayega?');
+
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite).toBeDefined();
+    expect(threadWrite!.lastMessagePreview).toBe('kab tak ready ho jayega?');
+    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
+    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
+    expect(incrementSpy).toHaveBeenCalledTimes(1);
+  });
+
+  test('operator message (authorUid != thread.customerUid) → unreadCountForCustomer += 1', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'text',
+          textBody: 'aap kal aa jaaiye',
+          authorUid: 'op-shop_1-owner', // operator, not the thread's customer
+          authorRole: 'bhaiya',
+        },
+      }),
+    );
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite!.unreadCountForCustomer).toEqual({ _increment: 1 });
+    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
+  });
+
+  test('r2 (Codex r2 #1) — price-acceptance flow with authorRole="system" but customer authorUid → routed to shopkeeper unread', async () => {
+    // The price-acceptance flow legitimately writes authorRole='system'
+    // with the customer's authorUid. The pre-r2 form (authorRole-based
+    // routing) would have skipped the unread increment because 'system'
+    // is not in {customer,bhaiya,beta,munshi}. After r2 the trust-bound
+    // authorUid+customerUid comparison correctly routes to shopkeeper.
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'price_proposal',
+          proposedPrice: 22000,
+          authorUid: 'alice', // customer
+          authorRole: 'system', // legitimately written by price-acceptance flow
+        },
+      }),
+    );
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
+    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
+  });
+
+  test('voice_note preview is the canonical Hindi label', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'voice_note',
+          authorUid: 'op-shop_1-owner',
+          voiceUrl: 'gs://...',
+        },
+      }),
+    );
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('🎤 आवाज़ नोट');
+  });
+
+  test('system message preview falls back to textBody', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'system',
+          textBody: 'Order locked',
+          authorUid: 'op-shop_1-owner',
+        },
+      }),
+    );
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('Order locked');
+  });
+
+  test('price_proposal preview formats with INR locale', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'price_proposal',
+          proposedPrice: 18500,
+          authorUid: 'op-shop_1-owner',
+        },
+      }),
+    );
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('मूल्य प्रस्ताव: ₹18,500');
+  });
+
+  test('cross-tenant safety: writes target the event shopId, not other shops', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        shopId: 'shop_0',
+        threadId: 't-99',
+        data: { type: 'text', textBody: 'hi', authorUid: 'alice' },
+      }),
+    );
+    expect(findWrite('shops/shop_0/projects/t-99')).toBeDefined();
+    expect(findWrite('shops/shop_0/chatThreads/t-99')).toBeDefined();
+    expect(findWrite('shops/shop_1/projects/t-99')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-99')).toBeUndefined();
+  });
+
+  test('r3 (Codex r3 #1) — chatThread parent missing → project preview still updated, thread write skipped, warn logged', async () => {
+    // Pre-r3 the CF returned early when the thread was missing, dropping
+    // the project preview update too. The result was that the first
+    // operator message would not appear in the project list until the
+    // customer opened the chat (which creates the thread). r3 keeps the
+    // project update flowing and only skips the thread write.
+    mockThreadDoc = { exists: false };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'first message', authorUid: 'op-1' },
+      }),
+    );
+    // Project preview is written.
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite).toBeDefined();
+    expect(projectWrite!.lastMessagePreview).toBe('first message');
+    // Thread write is skipped entirely.
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    // Batch.commit still runs (with just the project write).
+    expect(mockBatchCommit).toHaveBeenCalledTimes(1);
+  });
+
+  test('r1 — project doc missing (thread exists) → batch.commit rejects, function swallows NOT_FOUND', async () => {
+    // Even with the chatThread present, the project doc could be absent
+    // (rare but possible if a race deletes it). The batch.update on
+    // projectRef rejects with NOT_FOUND; the CF catches and logs warn.
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    const notFoundErr = Object.assign(
+      new Error('5 NOT_FOUND: No document to update'),
+      { code: 5 },
+    );
+    mockBatchCommit.mockRejectedValueOnce(notFoundErr);
+
+    await expect(
+      handleMessageCreate(
+        makeEvent({
+          data: { type: 'text', textBody: 'orphan', authorUid: 'alice' },
+        }),
+      ),
+    ).resolves.toBeUndefined();
+    expect(mockBatchCommit).toHaveBeenCalledTimes(1);
+  });
+
+  test('missing authorUid → preview written, no unread increment, warn logged', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'mystery' /* no authorUid */ },
+      }),
+    );
+    // Preview still written on both docs.
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('mystery');
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite!.lastMessagePreview).toBe('mystery');
+    // Neither unread counter incremented.
+    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
+    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
+    expect(incrementSpy).not.toHaveBeenCalled();
+  });
+
+  test('r4 (Codex r4 #1) — project parent missing → skip entirely (cannot verify ownership)', async () => {
+    // Without a project doc, neither preview write nor ownership check
+    // is meaningful. The CF returns early.
+    mockProjectDoc = { exists: false };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'orphan', authorUid: 'alice' },
+      }),
+    );
+    // No project or thread write because we returned before queuing batch.
+    expect(findWrite('shops/shop_1/projects/t-1')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    expect(mockBatchCommit).not.toHaveBeenCalled();
+  });
+
+  test('r4 (Codex r4 #1) — thread.customerUid != project.customerUid → refuse to update (cross-customer spoof attempt)', async () => {
+    // The chatThread create rule only checks `customerUid == auth.uid`,
+    // not that threadId resolves to a project owned by that customer. A
+    // malicious customer 'mallory' could create chatThreads/{victimsProj},
+    // post a message, and trigger this CF to overwrite the victim's
+    // project preview. The CF defends by reading the project + thread
+    // and refusing to update when their customerUids disagree.
+    mockProjectDoc = { exists: true, data: { customerUid: 'alice' } };
+    mockThreadDoc = { exists: true, data: { customerUid: 'mallory' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'spoof', authorUid: 'mallory' },
+      }),
+    );
+    expect(findWrite('shops/shop_1/projects/t-1')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    expect(mockBatchCommit).not.toHaveBeenCalled();
+  });
+
+  test('thread missing customerUid → ownership check refuses (project has customerUid, thread does not)', async () => {
+    // After r4 the CF rejects when thread.customerUid != project.customerUid.
+    // A thread without customerUid cannot be proven to belong to the
+    // project's owner, so the preview update is refused.
+    mockProjectDoc = { exists: true, data: { customerUid: 'alice' } };
+    mockThreadDoc = { exists: true, data: {} };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'data', authorUid: 'alice' },
+      }),
+    );
+    expect(findWrite('shops/shop_1/projects/t-1')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    expect(mockBatchCommit).not.toHaveBeenCalled();
+  });
+});
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index cc1a404..791de60 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -132,7 +132,9 @@ beforeEach(async () => {
           customerUid: `cust-${shopId}-uid`,
           participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
           unreadCountForCustomer: 0,
-          unreadCountForOperator: 1,
+          // Phase 7a r3 (Codex r3 #2): canonical field is
+          // unreadCountForShopkeeper per chat_thread.dart:25.
+          unreadCountForShopkeeper: 1,
           lastMessagePreview: 'नमस्ते',
           createdAt: new Date(),
         });
@@ -1515,6 +1517,8 @@ describe('Cross-tenant integrity (rules.test)', () => {
     });
 
     test('chatThread update is frozen when shop is deactivating', async () => {
+      // Phase 7a r3 (Codex r3 #2): allowlist field is now
+      // unreadCountForShopkeeper (matches chat_thread.dart:25).
       await setShopLifecycle('shop_1', 'deactivating');
       const db = ctxAsShopOperator('shop_1').firestore();
       await assertFails(
@@ -1523,11 +1527,16 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .doc('shop_1')
           .collection('chatThreads')
           .doc('thread-p1')
-          .update({ unreadCountForOperator: 0 }),
+          .update({ unreadCountForShopkeeper: 0 }),
       );
     });
 
     test('chatThread update of allowed field succeeds (no false positive)', async () => {
+      // Phase 7a r3 (Codex r3 #2): operator can now reset
+      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
+      // field with no model attribute). Without this allowlist entry,
+      // the unread counter that the Phase 7a CF increments could only
+      // grow and never reset.
       const db = ctxAsShopOperator('shop_1').firestore();
       await assertSucceeds(
         db
@@ -1535,7 +1544,64 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .doc('shop_1')
           .collection('chatThreads')
           .doc('thread-p1')
-          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
+          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
+      );
+    });
+
+    test('Phase 7a r4 (Codex r4 #2) — customer cannot write unreadCountForShopkeeper (operator-owned counter)', async () => {
+      // Pre-r4 the chatThread allowlist was shared by the
+      // `customerUid == auth.uid || isShopOperator` predicate, so the
+      // thread's customer could write the operator-owned shopkeeper
+      // counter — and after the CF starts incrementing it on customer
+      // messages, a malicious customer could clear or spoof their own
+      // shopkeeper unread badge.
+      const uid = 'cust-shop_1-uid';
+      const db = ctxAsCustomer('shop_1', uid).firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('chatThreads')
+          .doc('thread-p1')
+          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
+      );
+    });
+
+    test('Phase 7a r4 (Codex r4 #2) — operator cannot write unreadCountForCustomer (customer-owned counter)', async () => {
+      // Symmetric guard: operators cannot write the customer-side
+      // counter. Customer self-resets via ChatThreadParticipantPatch
+      // (unreadCountForCustomer: 0) when they open the thread; operators
+      // bumping or clearing it would defeat that contract.
+      //
+      // Note: setting unreadCountForCustomer to a value DIFFERENT from
+      // the seed (which is 0) so the field actually appears in
+      // affectedKeys(). Setting it to the same value would not be an
+      // affected key and the rule would pass via the no-op path.
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('chatThreads')
+          .doc('thread-p1')
+          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
+      );
+    });
+
+    test('Phase 7a r4 (Codex r4 #2) — customer can write own unreadCountForCustomer (no false positive)', async () => {
+      // Lock in the customer-owned-counter branch of the split allowlist.
+      // Seed has unreadCountForCustomer: 0; setting to 5 ensures the field
+      // is actually in affectedKeys (otherwise the rule would pass via a
+      // no-op path that bypasses the allowlist comparison).
+      const uid = 'cust-shop_1-uid';
+      const db = ctxAsCustomer('shop_1', uid).firestore();
+      await assertSucceeds(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('chatThreads')
+          .doc('thread-p1')
+          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
       );
     });
   });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (700..830)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 473ms:
                            && request.resource.data.paymentMethod == null
                            && request.resource.data.customerVpa == null)
                         )
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              // ProjectOperatorPatch fields
                              'state', 'totalAmount', 'amountReceivedByShop', 'lineItems',
                              'committedAt', 'paidAt', 'deliveredAt', 'closedAt',
                              'customerDisplayName', 'customerPhone', 'customerVpa',
                              'decisionCircleId', 'paymentMethod', 'udhaarLedgerId',
                              'unreadCountForShopkeeper',
                              // ProjectOperatorRevertPatch audit fields
                              'revertedByUid', 'revertReason',
                              // updatedAt: injected by ProjectRepo.applyOperatorPatch()
                              'updatedAt',
                              // Phase 3 migration targets: voice-note preview written client-side
                              'lastMessagePreview', 'lastMessageAt'
                            ]))
                      );

        // Customers can delete their own DRAFT projects (removing last item).
        // Non-draft projects are never deleted (audit trail requirement).
        allow delete: if isSignedIn()
                      && resource.data.customerUid == request.auth.uid
                      && resource.data.state == 'draft';
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/chatThreads/{threadId} â€” per PRD P2.4, SAD Â§5
      // 1:1 chat per project (threadId == projectId).
      // Metadata doc: participantUids, unread counts, last message preview.
      // ---------------------------------------------------------------------

      match /chatThreads/{threadId} {
        // Read: customer reads their own thread via customerUid match (works for
        // anonymous users who have no shopId claim); operators read all threads
        // in their shop via isShopOperator (which checks the shopId token claim).
        // WS5.1: replaced bare isSignedIn() â€” any signed-in user of shop B was
        // able to read shop A's threads before this fix.
        allow read: if isSignedIn()
                    && (resource.data.customerUid == request.auth.uid
                        || isShopOperator(shopId));

        // Create: thread owner must be the caller; cross-shop callers blocked.
        // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && shopIsWritable(shopId)
                      && request.resource.data.customerUid == request.auth.uid
                      && callerShopMatchesOrUnset(shopId);

        // Update: participants may update metadata fields only â€” split
        // by actor so each side can only mutate its OWN unread counter.
        // shopId / customerUid / threadId are ownership fields â€” never
        // in any branch's allowlist.
        //
        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
        // (phantom â€” no model attribute, no callers) to the canonical
        // `unreadCountForShopkeeper` per chat_thread.dart:25.
        //
        // Phase 7a r4 (Codex r4 #2): partitioned by actor. Previously a
        // shared allowlist let the thread customer write
        // `unreadCountForShopkeeper` (the operator-owned counter), which
        // would have allowed customers to spoof / clear the shopkeeper
        // unread badge. Now:
        //   - customer (resource.data.customerUid == auth.uid)
        //     may write only `unreadCountForCustomer` + the preview
        //     metadata fields.
        //   - shop operator may write only `unreadCountForShopkeeper`
        //     + the preview metadata fields.
        // The CF (Admin SDK) bypasses rules and writes both sides as
        // designed.
        allow update: if isSignedIn()
                      && shopIsWritable(shopId)
                      && (
                        // Customer branch â€” owns unreadCountForCustomer.
                        (resource.data.customerUid == request.auth.uid
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              'unreadCountForCustomer',
                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                            ]))
                        ||
                        // Operator branch â€” owns unreadCountForShopkeeper.
                        (isShopOperator(shopId)
                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                              'unreadCountForShopkeeper',
                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                            ]))
                      );

        allow delete: if false;

        // -----------------------------------------------------------------
        // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
        // Per PRD P2.5, P2.6, P2.7 + SAD Â§6 immutability rule.
        // Messages are immutable after create â€” only readByUids can update.
        // -----------------------------------------------------------------

        match /messages/{messageId} {
          // Read: look up the parent thread's customerUid to allow the thread
          // owner (including anonymous users who have no shopId claim) and
          // shop operators. WS5.1: was bare isSignedIn() â€” now tenant-scoped.
          allow read: if isSignedIn()
                      && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                          || isShopOperator(shopId));

          // Create: only the thread's customerUid or a shop operator may post.
          // authorUid must match the caller. shopIsWritable prevents writes
          // into deactivated shops. The get() on the parent thread verifies
          // membership without a separate collection lookup.
          allow create: if isSignedIn()
                        && shopIsWritable(shopId)
                        && request.resource.data.authorUid == request.auth.uid
                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId));

          // Update: ONLY readByUids (read-tracking). Caller must be the thread
          // owner or a shop operator â€” same membership check as create.
          allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && (get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId))
                        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);

          // Messages are immutable â€” never delete.
          allow delete: if false;
        }
      }

      // ---------------------------------------------------------------------
      // /shops/{shopId}/customers/{customerId} â€” per PRD I6.2, SAD Â§4
      // Customer profile doc created during anonymous auth, upgraded on

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path functions/src/update_message_preview.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 422ms:
// =============================================================================
// updateMessagePreview â€” Phase 7 chat preview Cloud Function migration.
//
// Firestore-trigger CF on
//   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
// that:
//   1. Derives a message preview by message type (text / voice_note /
//      system / price_proposal).
//   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
//      and the chatThread doc in one batch.
//   3. Increments the recipient-side unread counter on the chatThread doc:
//        - authorRole == 'customer' â†’ unreadCountForShopkeeper += 1
//        - authorRole in {bhaiya, beta, munshi} â†’ unreadCountForCustomer += 1
//        - unknown / missing authorRole â†’ log warning, do not increment.
//
// **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
// at-least-once. The preview field writes are last-write-wins â€” safe to
// retry. The unread-count increment is NOT idempotent â€” a retry will
// double-increment. Phase 7 explicitly accepts this best-effort behavior
// because either side opening the chat thread resets the count via the
// existing ChatThreadParticipantPatch flow. Real idempotency (a
// processed-events marker doc + transactional create) is queued for
// Phase 9+.
//
// **Preview ordering caveat (Codex r1 #2 â€” accepted, queued for Phase 9+):**
// Under concurrent or retried events, an older message's CF can run AFTER
// a newer message's CF and overwrite the newer preview / lastMessageAt
// values. The plan accepts this best-effort behavior because it self-heals
// on the next message (the next CF call writes the actual newest preview).
// Real ordering guarantees require a transactional read of stored
// lastMessageAt + compare with message.sentAt before write â€” same Phase
// 9+ slice as the idempotency marker.
//
// **Parent existence (Codex r1 #1 â€” fixed):** uses batch.update (NOT
// batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
// fails with NOT_FOUND if the parent doc does not exist, which is caught
// and logged as a warn. Without this, set+merge would CREATE a malformed
// chatThread doc (preview/unread fields only, no customerUid / shopId /
// projectId), causing customer reads to be denied permanently.
//
// **Trusted unread routing (Codex r2 #1 â€” fixed):** the recipient-side
// unread field is derived by comparing the trust-bound authorUid (the
// message-create rule binds `request.resource.data.authorUid ==
// request.auth.uid` per firestore.rules:784) with the parent thread's
// `customerUid`. The previous form used the message's `authorRole` field,
// which is NOT securely bound by the message-create rule and which the
// price-acceptance flow legitimately writes as `'system'` with the
// customer's authorUid â€” both cases would have routed the unread to the
// wrong side. The new derivation is symmetric: authorUid == customerUid
// â†’ customer message â†’ shopkeeper unread; otherwise â†’ operator message
// â†’ customer unread.
//
// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
// packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier drafts
// of the rules included a phantom `unreadCountForOperator` field with no
// model attribute; cleanup of that residue is queued separately.
//
// Phase 7 deploy ordering (CRITICAL):
//   PR 7a: this CF + tests + index export (deploy + verify on staging)
//   PR 7b: remove the existing client-side write in
//          apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
//   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
//          allowlist in firestore.rules
// 7a â†’ 7b â†’ 7c. Each as its own PR with its own Codex review.
// =============================================================================

import * as admin from 'firebase-admin';
import {
  FirestoreEvent,
  onDocumentCreated,
  QueryDocumentSnapshot,
} from 'firebase-functions/v2/firestore';
import { logger } from 'firebase-functions/v2';

const PREVIEW_MAX_CHARS = 80;

type MessageEvent = FirestoreEvent<
  QueryDocumentSnapshot | undefined,
  { shopId: string; threadId: string; messageId: string }
>;

/// Pure helper â€” exposed for unit testing.
///
/// Phase 7a r5 (Codex r5 #1): guards every read against the message
/// document with typeof checks. Message docs are client-created and the
/// create rule only enforces authorUid + thread membership â€” fields like
/// `textBody`, `type`, `proposedPrice` are NOT shape-validated by the
/// rule layer. A malformed write (e.g. textBody set to a Map) would
/// previously have either crashed `substring` or written a non-string
/// preview into the project doc via the Admin SDK.
export function derivePreview(message: Record<string, unknown>): string {
  const type = typeof message.type === 'string' ? message.type : undefined;
  switch (type) {
    case 'voice_note':
      return 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ';
    case 'price_proposal': {
      const rawPrice = message.proposedPrice;
      if (typeof rawPrice === 'number' && Number.isFinite(rawPrice)) {
        return `à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ: â‚¹${rawPrice.toLocaleString('en-IN')}`;
      }
      return 'à¤®à¥‚à¤²à¥à¤¯ à¤ªà¥à¤°à¤¸à¥à¤¤à¤¾à¤µ';
    }
    case 'text':
    case 'system':
    default: {
      const text =
        typeof message.textBody === 'string' ? message.textBody : '';
      if (text.length > PREVIEW_MAX_CHARS) {
        return `${text.substring(0, PREVIEW_MAX_CHARS)}â€¦`;
      }
      return text || 'à¤¨à¤¯à¤¾ à¤¸à¤‚à¤¦à¥‡à¤¶';
    }
  }
}

/// Exported for unit testing â€” allows the test suite to invoke the handler
/// directly with a mocked admin.firestore() and a constructed event.
export async function handleMessageCreate(event: MessageEvent): Promise<void> {
  const snap = event.data;
  if (!snap) {
    logger.warn('updateMessagePreview: no snapshot in event');
    return;
  }
  const message = snap.data();
  const { shopId, threadId, messageId } = event.params;

  const preview = derivePreview(message);
  // Trust anchor: rule layer binds `request.resource.data.authorUid ==
  // request.auth.uid` on message create (firestore.rules:784).
  const authorUid = message.authorUid as string | undefined;

  const db = admin.firestore();
  const shopRef = db.collection('shops').doc(shopId);
  // threadId == projectId (1:1 chat per project per PRD P2.4).
  const projectRef = shopRef.collection('projects').doc(threadId);
  const threadRef = shopRef.collection('chatThreads').doc(threadId);

  // Pre-batch read of the chatThread doc, for two reasons:
  //   (a) Verify it exists â€” Codex Phase 7a r1 #1. If the thread parent
  //       is absent, return early so we don't even try to write a preview
  //       (the batch.update on a missing parent would NOT_FOUND below
  //       anyway, but reading first lets us also guard the project doc
  //       which lives under the same conceptual session).
  //   (b) Read the trusted `customerUid` for unread routing â€” Codex
  //       Phase 7a r2 #1. Compared against the message's authorUid to
  //       decide which side's unread counter to increment.
  // Read project + chatThread parents in parallel.
  //   - Project doc verified (a) to exist, (b) Codex r4 #1: to actually be
  //     owned by the same customer the thread claims. The chatThread
  //     create rule only enforces `customerUid == auth.uid`, NOT that the
  //     threadId resolves to a project owned by that customer. So a
  //     malicious customer could create chatThreads/{victimProjectId},
  //     post a message, and trigger this Admin-SDK CF to overwrite the
  //     victim's project preview. Verifying project.customerUid ==
  //     thread.customerUid here closes that path defensively from the CF
  //     side (the rule layer fix is queued for Phase 9+).
  //   - chatThread doc read for the trusted customerUid (Codex r2 #1)
  //     and for parent-existence (Codex r1 #1). If absent, project
  //     update still flows (Codex r3 #1) so the first operator message
  //     appears in the project list.
  const [projectSnap, threadSnap] = await Promise.all([
    projectRef.get(),
    threadRef.get(),
  ]);

  if (!projectSnap.exists) {
    // Without a project, we can neither verify ownership nor write a
    // project preview. Skip entirely.
    logger.warn(
      'updateMessagePreview: project parent missing, skipping',
      { shopId, threadId, messageId },
    );
    return;
  }

  const threadExists = threadSnap.exists;
  const threadCustomerUid = threadExists
    ? (threadSnap.data()?.customerUid as string | undefined)
    : undefined;
  const projectCustomerUid = projectSnap.data()?.customerUid as
    | string
    | undefined;

  // Codex r4 #1: refuse to update the project preview when the thread's
  // customerUid does not match the project's customerUid. This is the
  // cross-customer thread-spoofing defense.
  if (threadExists && threadCustomerUid !== projectCustomerUid) {
    logger.warn(
      'updateMessagePreview: thread.customerUid does not match project.customerUid â€” refusing to update preview (cross-customer spoof attempt)',
      {
        shopId,
        threadId,
        messageId,
        threadCustomerUid,
        projectCustomerUid,
      },
    );
    return;
  }

  if (!threadExists) {
    logger.warn(
      'updateMessagePreview: chatThread parent missing, will update project preview only',
      { shopId, threadId, messageId },
    );
  }

  // Recipient-side unread routing â€” derived from the rule-bound authorUid
  // and the parent thread's customerUid (trusted comparison). authorRole
  // is intentionally ignored; see the doc-comment above.
  let unreadField:
    | 'unreadCountForShopkeeper'
    | 'unreadCountForCustomer'
    | null = null;
  if (authorUid && threadCustomerUid) {
    if (authorUid === threadCustomerUid) {
      // Customer wrote the message â€” shopkeeper-side unread increments.
      unreadField = 'unreadCountForShopkeeper';
    } else {
      // Anyone other than the thread's customer (operator) â€” customer-side.
      unreadField = 'unreadCountForCustomer';
    }
  } else {
    logger.warn(
      'updateMessagePreview: cannot derive unread field â€” authorUid or thread.customerUid missing',
      {
        shopId,
        threadId,
        messageId,
        authorUidPresent: authorUid != null,
        threadCustomerUidPresent: threadCustomerUid != null,
      },
    );
  }

  const batch = db.batch();
  const now = admin.firestore.FieldValue.serverTimestamp();

  // Codex r1 #1: use batch.update (NOT batch.set+merge). update fails with
  // NOT_FOUND if the parent doc does not exist, which we catch below. set
  // with merge:true would silently CREATE a malformed parent doc.
  batch.update(projectRef, {
    lastMessagePreview: preview,
    lastMessageAt: now,
    updatedAt: now,
  });

  // Codex r3 #1: only enqueue the thread update if the thread doc exists.
  // Skipping the thread write when missing avoids the batch-NOT_FOUND
  // (which would also drop the project write because batch is atomic);
  // the project write proceeds independently so the project/order list
  // shows the first operator message even before the customer opens the
  // chat (and creates the thread doc).
  if (threadExists) {
    const threadUpdate: Record<string, unknown> = {
      lastMessagePreview: preview,
      lastMessageAt: now,
      updatedAt: now,
    };
    if (unreadField !== null) {
      // NOT idempotent under at-least-once retry. See doc-comment.
      threadUpdate[unreadField] = admin.firestore.FieldValue.increment(1);
    }
    batch.update(threadRef, threadUpdate);
  }

  try {
    await batch.commit();
  } catch (err: unknown) {
    // Firestore Admin SDK rejects batch.update on a missing doc with a
    // NOT_FOUND-class error. Treat as a defensive skip: the message is
    // already written to the messages subcollection, but a parent /projects
    // or /chatThreads doc is absent (typically because an operator wrote
    // the first message before the customer-app created the chatThread).
    // Logging warn (not error) keeps the function's success rate dashboards
    // clean; the per-shop missing-parent rate should be the actual signal.
    if (isNotFoundError(err)) {
      logger.warn(
        'updateMessagePreview: parent doc missing, skipping preview update',
        {
          shopId,
          threadId,
          messageId,
          authorUid,
          error: errorMessage(err),
        },
      );
      return;
    }
    throw err;
  }
  logger.info('updateMessagePreview: applied', {
    shopId,
    threadId,
    messageId,
    unreadField,
  });
}

function isNotFoundError(err: unknown): boolean {
  if (typeof err !== 'object' || err === null) return false;
  const code = (err as { code?: unknown }).code;
  if (code === 5 || code === 'NOT_FOUND') return true;
  const message = (err as { message?: unknown }).message;
  if (typeof message === 'string' && /NOT_FOUND|No document to update/i.test(message)) {
    return true;
  }
  return false;
}

function errorMessage(err: unknown): string {
  if (err instanceof Error) return err.message;
  if (typeof err === 'object' && err !== null) {
    const m = (err as { message?: unknown }).message;
    if (typeof m === 'string') return m;
  }
  return String(err);
}

export const updateMessagePreview = onDocumentCreated(
  {
    region: 'asia-south1',
    document: 'shops/{shopId}/chatThreads/{threadId}/messages/{messageId}',
    memory: '256MiB',
    timeoutSeconds: 30,
  },
  handleMessageCreate,
);

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path functions/src/index.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 385ms:
// =============================================================================
// functions/src/index.ts â€” Cloud Functions deploy barrel.
//
// Every Cloud Function in the SAD v1.0.4 Â§7 inventory gets re-exported here
// so `firebase deploy --only functions` picks them up. The deployed function
// name matches the exported identifier â€” do NOT rename exports without
// updating the Pub/Sub topic subscribers + Cloud Scheduler jobs that
// reference them.
//
// Exports (SAD Â§7 inventory â€” all 9 functions implemented + 2 WS additions):
//   - killSwitchOnBudgetAlert (PRD I6.8 + SAD Â§7 Function 1)
//   - triggerMarketingRebuild (M5.5, marketing site rebuild on theme update)
//   - sendUdhaarReminder (Sprint 5, RBI guardrails â€” scheduled daily 09:00 IST)
//   - shopDeactivationSweep (Sprint 6, ADR-013 DPDP â€” scheduled daily 02:00 IST)
//   - phoneAuthQuotaMonitor (Sprint 5 R8 + WS6.2 per-shop â€” scheduled daily 10:00 IST)
//   - multiTenantAudit (Sprint 5, R9 sentinel â€” scheduled weekly Sun 03:00 IST)
//   - joinDecisionCircle (Sprint 4, multi-device â€” HTTPS Callable)
//   - mediaCostMonitor (Sprint 5, S4.16 â€” scheduled daily 11:00 IST)
//   - generateWaMeLink (I6.5 companion â€” HTTPS Callable)
//   - provisionNewShop (WS4 â€” admin-only HTTPS Callable, yugmaAdmin claim required)
//   - aggregateCostAttribution (WS6.3 â€” scheduled daily 12:00 IST)
// =============================================================================

import * as admin from 'firebase-admin';

// Initialize admin SDK exactly once per function instance. Cloud Functions
// reuse the same Node process across invocations, so repeated
// `admin.initializeApp()` calls would throw `already exists`. The
// `!admin.apps.length` guard is the idiomatic Firebase fix.
if (!admin.apps.length) {
  admin.initializeApp();
}

export { killSwitchOnBudgetAlert } from './kill_switch';
export { triggerMarketingRebuild } from './trigger_marketing_rebuild';
export { sendUdhaarReminder } from './send_udhaar_reminder';
export { shopDeactivationSweep } from './shop_deactivation_sweep';
export { phoneAuthQuotaMonitor } from './phone_auth_quota_monitor';
export { multiTenantAudit } from './multi_tenant_audit';
export { joinDecisionCircle } from './join_decision_circle';
export { mediaCostMonitor } from './media_cost_monitor';
export { generateWaMeLink } from './generate_wa_me_link';
export { provisionNewShop } from './provision_new_shop';
export { aggregateCostAttribution } from './aggregate_cost_attribution';
export { updateMessagePreview } from './update_message_preview';

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"unreadCountFor(Operator|Shopkeeper|Customer)|lastMessagePreview|lastMessageAt\" -n --glob '"'!**/node_modules/**'"'" in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:49:07.923772Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 373ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Command rg | Format-List Source,Name' in C:\Alok\Business Projects\Almira-Project
 succeeded in 426ms:


Source : C:\Users\alokt\AppData\Roaming\npm\node_modules\@openai\codex\node_modules\@openai\codex-win32-x64\vendor\x86_
         64-pc-windows-msvc\path\rg.exe
Name   : rg.exe




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg "unreadCount" -n' in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:49:19.068311Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 383ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command Get-ChildItem in C:\Alok\Business Projects\Almira-Project
 succeeded in 514ms:


    Directory: C:\Alok\Business Projects\Almira-Project


Mode                 LastWriteTime         Length Name                                                                 
----                 -------------         ------ ----                                                                 
d-----         4/12/2026  12:32 AM                .claude                                                              
d-----         4/29/2026  12:23 AM                .dart_tool                                                           
d-----         4/12/2026  10:40 AM                .firebase                                                            
d-----         4/11/2026  12:45 PM                .github                                                              
d-----         4/30/2026   3:19 PM                .idea                                                                
d-----         4/29/2026  10:33 PM                .remember                                                            
d-----         4/26/2026  11:51 PM                .serena                                                              
d-----          5/1/2026   8:03 PM                .tmp-config                                                          
d-----          5/1/2026   6:46 PM                .tmp-xdg                                                             
d-----         4/12/2026   7:32 AM                apps                                                                 
d-----         4/12/2026   1:35 PM                assets                                                               
d-----          5/1/2026   1:10 AM                docs                                                                 
d-----         4/28/2026   9:27 PM                functions                                                            
d-----         4/11/2026   9:21 AM                packages                                                             
d-----          5/1/2026   7:42 PM                tools                                                                
d-----         4/10/2026   9:31 PM                _bmad                                                                
d-----         4/10/2026   9:31 PM                _bmad-output                                                         
-a----         4/28/2026   8:21 PM            671 .codex-review-passed                                                 
-a----         4/29/2026   4:35 PM            675 .firebaserc                                                          
-a----         4/28/2026   8:42 PM           1879 .gitignore                                                           
-a----         4/11/2026   9:20 AM           1841 analysis_options.yaml                                                
-a----         4/26/2026  10:00 PM          11434 CLAUDE.md                                                            
-a----         4/11/2026   7:09 PM           9246 CONTRIBUTING.md                                                      
-a----         4/29/2026   4:35 PM           1580 firebase.json                                                        
-a----          5/1/2026  10:38 PM         308025 firestore-debug.log                                                  
-a----         4/12/2026   8:42 PM           1578 firestore.indexes.json                                               
-a----          5/1/2026  10:34 PM          60445 firestore.rules                                                      
-a----         4/28/2026  11:21 PM           2392 melos.yaml                                                           
-a----         4/30/2026   3:19 PM            517 melos_yugma_dukaan.iml                                               
-a----         4/12/2026   4:15 PM           8077 pubspec.lock                                                         
-a----         4/11/2026   9:20 AM            517 pubspec.yaml                                                         
-a----         4/11/2026   9:20 AM           4687 README.md                                                            
-a----         4/13/2026   9:17 AM         323996 review_1_landing.png                                                 
-a----         4/13/2026   9:18 AM          78425 review_2_shortlist.png                                               
-a----         4/13/2026   9:18 AM          78425 review_3_budget.png                                                  
-a----         4/13/2026   9:24 AM         368411 review_4_fixed.png                                                   
-a----         4/13/2026   9:26 AM         403391 review_5_material.png                                                
-a----         4/13/2026   9:27 AM         324365 review_landing_check.png                                             
-a----         4/12/2026   2:44 PM         145189 screenshot.png                                                       
-a----         4/12/2026   2:59 PM          52524 screenshot2.png                                                      
-a----         4/12/2026   5:27 PM         331275 screenshot_after_reinstall.png                                       
-a----         4/12/2026   8:41 PM          54184 screenshot_cart_error.png                                            
-a----         4/12/2026   5:29 PM         196873 screenshot_check.png                                                 
-a----         4/12/2026   8:17 PM          62121 screenshot_clean_build.png                                           
-a----         4/12/2026   8:29 PM          47260 screenshot_column_body.png                                           
-a----         4/12/2026   8:29 PM          65105 screenshot_column_loaded.png                                         
-a----         4/12/2026   8:37 PM          54271 screenshot_current.png                                               
-a----         4/12/2026   5:25 PM          45954 screenshot_final.png                                                 
-a----         4/12/2026   4:37 PM         134962 screenshot_fixed.png                                                 
-a----         4/12/2026   8:27 PM          64609 screenshot_fixed_layout.png                                          
-a----         4/12/2026   8:35 PM         166532 screenshot_fresh_install.png                                         
-a----         4/12/2026   5:25 PM         145665 screenshot_loaded.png                                                
-a----         4/12/2026   8:32 PM          64221 screenshot_loaded_final.png                                          
-a----         4/12/2026   7:58 PM          55957 screenshot_moto_deploy.png                                           
-a----         4/12/2026   8:05 PM          54946 screenshot_moto_fixed.png                                            
-a----         4/12/2026   4:31 PM          64421 screenshot_moto_g.png                                                
-a----         4/12/2026   8:12 PM          62528 screenshot_moto_now.png                                              
-a----         4/12/2026   8:31 PM          46275 screenshot_new_layout.png                                            
-a----         4/12/2026   4:39 PM         145160 screenshot_now.png                                                   
-a----         4/12/2026   5:26 PM         146047 screenshot_reseeded.png                                              
-a----         4/12/2026   5:21 PM          97408 screenshot_seeded.png                                                
-a----         4/12/2026   8:21 PM          62583 screenshot_theme_fixed.png                                           
-a----         4/12/2026   8:25 PM          64680 screenshot_with_data.png                                             
-a----         4/12/2026   9:54 PM         168482 snap_adjusted.png                                                    
-a----         4/12/2026   9:54 PM         222257 snap_adjusted2.png                                                   
-a----         4/12/2026   5:52 PM          63731 snap_after_open.png                                                  
-a----         4/12/2026   6:01 PM          63868 snap_app.png                                                         
-a----         4/13/2026  11:32 AM        1134686 snap_cards.png                                                       
-a----         4/13/2026  11:45 AM         524914 snap_cards2.png                                                      
-a----         4/13/2026   9:55 AM          51748 snap_clean_data.png                                                  
-a----         4/13/2026   9:54 AM         277550 snap_collections.png                                                 
-a----         4/12/2026   8:47 PM         108814 snap_current.png                                                     
-a----         4/12/2026   9:52 PM          73513 snap_current_1080x1920.png                                           
-a----         4/12/2026   9:59 PM         138512 snap_current_store.jpg                                               
-a----         4/12/2026   9:54 PM         145993 snap_current_store.png                                               
-a----         4/12/2026   9:59 PM          74234 snap_current_store_v2.png                                            
-a----         4/12/2026   5:57 PM        2168777 snap_debug.png                                                       
-a----         4/13/2026  11:46 AM          84099 snap_final.png                                                       
-a----         4/12/2026   5:51 PM         469061 snap_fixed_layout.png                                                
-a----         4/13/2026  11:25 AM         553451 snap_godrej.png                                                      
-a----         4/13/2026  11:25 AM        1055031 snap_godrej2.png                                                     
-a----         4/12/2026   6:38 PM          66216 snap_inline.png                                                      
-a----         4/12/2026   7:35 PM          53083 snap_inline2.png                                                     
-a----         4/13/2026  11:50 AM         918504 snap_issue.png                                                       
-a----         4/13/2026  11:05 AM         180737 snap_landing.png                                                     
-a----         4/13/2026  11:15 AM        1219973 snap_landing2.png                                                    
-a----         4/12/2026   5:53 PM         180623 snap_latest.png                                                      
-a----         4/13/2026  11:44 AM          98856 snap_new.png                                                         
-a----         4/12/2026   9:59 PM         322197 snap_new_package.png                                                 
-a----         4/12/2026   8:52 PM         166512 snap_now.png                                                         
-a----         4/13/2026  11:46 AM          84099 snap_now2.png                                                        
-a----         4/12/2026   6:53 PM          62814 snap_no_consumer.png                                                 
-a----         4/13/2026   9:53 AM          73408 snap_no_dahej.png                                                    
-a----         4/13/2026   9:53 AM         278002 snap_no_dahej2.png                                                   
-a----         4/12/2026   7:32 PM          63717 snap_no_theme.png                                                    
-a----         4/12/2026   6:04 PM          64316 snap_opened.png                                                      
-a----         4/12/2026   9:54 PM         198742 snap_our_app.png                                                     
-a----         4/12/2026   9:37 PM         354359 snap_premium.png                                                     
-a----         4/12/2026   9:52 PM         278000 snap_premium_1080x1920.png                                           
-a----         4/12/2026   9:59 PM         237754 snap_premium_store.jpg                                               
-a----         4/12/2026   9:54 PM         358040 snap_premium_store.png                                               
-a----         4/12/2026   9:59 PM         245129 snap_premium_store_v2.png                                            
-a----         4/13/2026   9:39 AM          93480 snap_redesign.png                                                    
-a----         4/13/2026   9:40 AM         445770 snap_redesign2.png                                                   
-a----         4/12/2026   5:49 PM          64371 snap_rules_fixed.png                                                 
-a----         4/12/2026   6:03 PM          56770 snap_simple.png                                                      
-a----         4/13/2026   9:48 AM         277950 snap_steel_catalog.png                                               
-a----         4/13/2026   9:48 AM         277950 snap_steel_loaded.png                                                
-a----         4/12/2026   6:12 PM          43506 snap_test.png                                                        
-a----         4/12/2026   6:47 PM          65314 snap_zone_fix.png                                                    
-a----          5/1/2026   6:09 PM           2463 storage.rules                                                        



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg --version; rg "unreadCount" firestore.rules functions/src/update_message_preview.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 390ms:
ripgrep 15.1.0 (rev af60c2de9d)

features:+pcre2
simd(compile):+SSE2,-SSSE3,-AVX2
simd(runtime):+SSE2,+SSSE3,+AVX2

PCRE2 10.45 is available (JIT is available)
functions/src/update_message_preview.ts://        - authorRole == 'customer' → unreadCountForShopkeeper += 1
functions/src/update_message_preview.ts://        - authorRole in {bhaiya, beta, munshi} → unreadCountForCustomer += 1
functions/src/update_message_preview.ts:// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
functions/src/update_message_preview.ts:// of the rules included a phantom `unreadCountForOperator` field with no
functions/src/update_message_preview.ts:    | 'unreadCountForShopkeeper'
functions/src/update_message_preview.ts:    | 'unreadCountForCustomer'
functions/src/update_message_preview.ts:      unreadField = 'unreadCountForShopkeeper';
functions/src/update_message_preview.ts:      unreadField = 'unreadCountForCustomer';
firestore.rules:                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
firestore.rules:                                'occasion', 'unreadCountForCustomer',
firestore.rules:                              'unreadCountForShopkeeper',
firestore.rules:        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
firestore.rules:        // `unreadCountForShopkeeper` per chat_thread.dart:25.
firestore.rules:        // `unreadCountForShopkeeper` (the operator-owned counter), which
firestore.rules:        //     may write only `unreadCountForCustomer` + the preview
firestore.rules:        //   - shop operator may write only `unreadCountForShopkeeper`
firestore.rules:                        // Customer branch — owns unreadCountForCustomer.
firestore.rules:                              'unreadCountForCustomer',
firestore.rules:                        // Operator branch — owns unreadCountForShopkeeper.
firestore.rules:                              'unreadCountForShopkeeper',

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg \"unreadCount\" -n --hidden --glob '"'!**/node_modules/**'"'" in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:49:28.268367Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 374ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "unreadCount" -g "!**/node_modules/**"' in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:49:32.174268Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 389ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "unreadCount"' in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:49:35.396961Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.4 seconds
Output:

 exited 1 in 369ms:
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git grep -n "unreadCount"' in C:\Alok\Business Projects\Almira-Project
 succeeded in 388ms:
CONTRIBUTING.md:37:- `ProjectCustomerPatch` — customer_app writes. Fields: `occasion`, `unreadCountForCustomer`
CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
CONTRIBUTING.md:44:- `ChatThreadParticipantPatch` — customer writes. Fields: `unreadCountForCustomer`
CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
_bmad-output/planning-artifacts/epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
_bmad-output/planning-artifacts/prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
_bmad-output/planning-artifacts/prd.md:466:   - `ProjectCustomerPatch` — fields: `occasion?`, `unreadCountForCustomer?`
_bmad-output/planning-artifacts/prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
_bmad-output/planning-artifacts/prd.md:472:5. The cross-tenant integrity test gains three new test cases: (a) customer_app code path cannot construct an `OperatorPatch` (compile-time check via a negative compilation test in `test/fails_to_compile/*.dart`), (b) a Firestore transaction attempting to write `state: "committed"` from a customer-app runtime fails the security rule unless it is the special-cased `draft → committed` transition with `request.auth.uid == resource.data.customerUid`, (c) an operator offline-replayed write of `unreadCountForCustomer` is rejected at the rule layer.
_bmad-output/planning-artifacts/prd.md:480:4. Simultaneous customer and operator writes on `unreadCountForCustomer` and `unreadCountForShopkeeper` respectively — both succeed because they touch disjoint fields and Firestore merge semantics handle it cleanly.
_bmad-output/planning-artifacts/prd.md:1063:6. The Project document's `lastMessagePreview` and `lastMessageAt` and `unreadCountForShopkeeper` are updated atomically
_bmad-output/planning-artifacts/solution-architecture.md:886:  unreadCountForShopkeeper: 1,
_bmad-output/planning-artifacts/solution-architecture.md:887:  unreadCountForCustomer: 0,
_bmad-output/planning-artifacts/solution-architecture.md:2646:| `unreadCountForCustomer` | Customer | Customer app (reset on open) |
_bmad-output/planning-artifacts/solution-architecture.md:2647:| `unreadCountForShopkeeper` | Operator | Ops app (reset on open) |
_bmad-output/planning-artifacts/solution-architecture.md:2656:2. An operator offline for 3 days cannot overwrite customer messages or unreadCountForCustomer — same reason.
apps/customer_app/lib/features/chat/chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps/customer_app/lib/features/chat/chat_controller.dart:131:        'unreadCountForCustomer': 0,
apps/customer_app/lib/features/chat/chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps/customer_app/lib/features/chat/chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
apps/customer_app/lib/features/project/draft_controller.dart:287:      'unreadCountForCustomer': 0,
apps/customer_app/lib/features/project/draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
docs/architecture-source-of-truth.md:1151:- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1806.md:1417:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1806.md:5829:                                 'occasion', 'unreadCountForCustomer',
docs/reviews/codex-20260428-1806.md:7497:2026-04-28T22:07:45.367896Z ERROR codex_core::tools::router: error=`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"state.?==.?['\\\"]closed['\\\"]|closed'|ProjectState\\.closed|unreadCountForCustomer|update\\(\\{["'^'"\\n]*updatedAt|closed\\)\" packages apps functions -S"` rejected: blocked by policy
docs/reviews/codex-20260428-1806.md:7499:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"state.?==.?['\\\"]closed['\\\"]|closed'|ProjectState\\.closed|unreadCountForCustomer|update\\(\\{["'^'"\\n]*updatedAt|closed\\)\" packages apps functions -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1806.md:7501:`"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"state.?==.?['\\\"]closed['\\\"]|closed'|ProjectState\\.closed|unreadCountForCustomer|update\\(\\{["'^'"\\n]*updatedAt|closed\\)\" packages apps functions -S"` rejected: blocked by policy
docs/reviews/codex-20260428-1806.md:7503:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"ProjectState\\.closed|state == 'closed'|state: 'closed'|unreadCountForCustomer\" packages apps functions -S" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1806.md:7505:apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1806.md:7509:apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1806.md:7510:apps\customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
docs/reviews/codex-20260428-1806.md:7517:packages\lib_core\test\repositories\project_repo_test.dart:51:      'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1806.md:7518:packages\lib_core\test\repositories\project_repo_test.dart:250:        'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1806.md:7519:packages\lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
docs/reviews/codex-20260428-1806.md:7520:packages\lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
docs/reviews/codex-20260428-1806.md:7521:packages\lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
docs/reviews/codex-20260428-1806.md:7522:packages\lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
docs/reviews/codex-20260428-1806.md:7523:packages\lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
docs/reviews/codex-20260428-1806.md:7524:packages\lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:27:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
docs/reviews/codex-20260428-1806.md:7525:packages\lib_core\test\cross_tenant_integrity_test.dart:200:          unreadCountForCustomer: 0,
docs/reviews/codex-20260428-1806.md:7526:packages\lib_core\test\cross_tenant_integrity_test.dart:203:        expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
docs/reviews/codex-20260428-1806.md:7527:packages\lib_core\test\cross_tenant_integrity_test.dart:314:            unreadCountForCustomer: 0,
docs/reviews/codex-20260428-1806.md:7528:packages\lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1806.md:7529:packages\lib_core\lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
docs/reviews/codex-20260428-1806.md:7530:packages\lib_core\lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
docs/reviews/codex-20260428-1806.md:7531:packages\lib_core\lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
docs/reviews/codex-20260428-1806.md:7532:packages\lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
docs/reviews/codex-20260428-1806.md:7533:packages\lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
docs/reviews/codex-20260428-1806.md:7534:packages\lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
docs/reviews/codex-20260428-1806.md:7542:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'rg -n "ProjectCustomerPatch|ProjectOperatorPatch|ProjectSystemPatch|unreadCountForCustomer: 0|mark.*closed|state: ProjectState.closed" packages/lib_core apps -S' in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1806.md:7549:packages/lib_core\test\cross_tenant_integrity_test.dart:200:          unreadCountForCustomer: 0,
docs/reviews/codex-20260428-1806.md:7555:packages/lib_core\test\cross_tenant_integrity_test.dart:314:            unreadCountForCustomer: 0,
docs/reviews/codex-20260428-1806.md:7556:packages/lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:27:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
docs/reviews/codex-20260428-1806.md:7598:apps\customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
docs/reviews/codex-20260428-1857-rerun.md:1417:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1857-rerun.md:8338:419-                                 'occasion', 'unreadCountForCustomer',
docs/reviews/codex-20260428-1857-rerun.md:8965:///   Customer-owned: `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1857-rerun.md:8970:///                   `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1857-rerun.md:8993:    @Default(0) int unreadCountForCustomer,
docs/reviews/codex-20260428-1857-rerun.md:9036:    @Default(0) int unreadCountForShopkeeper,
docs/reviews/codex-20260428-1857-rerun.md:9162:_bmad-output/planning-artifacts/solution-architecture.md-886-  unreadCountForShopkeeper: 1,
docs/reviews/codex-20260428-1857-rerun.md:9163:_bmad-output/planning-artifacts/solution-architecture.md-887-  unreadCountForCustomer: 0,
docs/reviews/codex-20260428-1857-rerun.md:9289:_bmad-output/planning-artifacts/solution-architecture.md-2646-| `unreadCountForCustomer` | Customer | Customer app (reset on open) |
docs/reviews/codex-20260428-1857-rerun.md:9290:_bmad-output/planning-artifacts/solution-architecture.md-2647-| `unreadCountForShopkeeper` | Operator | Ops app (reset on open) |
docs/reviews/codex-20260428-1857-rerun.md:9299:_bmad-output/planning-artifacts/solution-architecture.md-2656-2. An operator offline for 3 days cannot overwrite customer messages or unreadCountForCustomer — same reason.
docs/reviews/codex-20260428-1919-final.md:1417:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1919-final.md:5317:                                 'occasion', 'unreadCountForCustomer',
docs/reviews/codex-20260428-1919-final.md:7874:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"unreadCountForCustomer|amountReceivedByShop|state: 'closed'|closedAt|paymentConfirmedByCustomer|updatedAt\" apps packages/lib_core | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-1919-final.md:7883:packages/lib_core\test\cross_tenant_integrity_test.dart:200:          unreadCountForCustomer: 0,
docs/reviews/codex-20260428-1919-final.md:7884:packages/lib_core\test\cross_tenant_integrity_test.dart:203:        expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
docs/reviews/codex-20260428-1919-final.md:7890:packages/lib_core\test\cross_tenant_integrity_test.dart:314:            unreadCountForCustomer: 0,
docs/reviews/codex-20260428-1919-final.md:7897:packages/lib_core\test\fails_to_compile\customer_app_constructs_chat_thread_operator_patch.dart:27:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
docs/reviews/codex-20260428-1919-final.md:7902:packages/lib_core\test\repositories\project_repo_test.dart:51:      'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1919-final.md:7909:packages/lib_core\test\repositories\project_repo_test.dart:250:        'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1919-final.md:7974:apps\customer_app\lib\features\chat\chat_controller.dart:131:        'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1919-final.md:7975:apps\customer_app\lib\features\chat\chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
docs/reviews/codex-20260428-1919-final.md:7979:apps\customer_app\lib\features\project\draft_controller.dart:287:      'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1919-final.md:7982:packages/lib_core\lib\src\models\chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
docs/reviews/codex-20260428-1919-final.md:8000:packages/lib_core\lib\src\models\project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
docs/reviews/codex-20260428-1919-final.md:8001:packages/lib_core\lib\src\models\project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
docs/reviews/codex-20260428-1919-final.md:8002:packages/lib_core\lib\src\models\project_patch.dart:52:    int? unreadCountForCustomer,
docs/reviews/codex-20260428-1919-final.md:8003:packages/lib_core\lib\src\models\project_patch.dart:61:    if (unreadCountForCustomer != null) {
docs/reviews/codex-20260428-1919-final.md:8004:packages/lib_core\lib\src\models\project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
docs/reviews/codex-20260428-1919-final.md:8023:packages/lib_core\lib\src\models\chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
docs/reviews/codex-20260428-1919-final.md:8024:packages/lib_core\lib\src\models\chat_thread_patch.dart:20:    int? unreadCountForCustomer,
docs/reviews/codex-20260428-1919-final.md:8025:packages/lib_core\lib\src\models\chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
docs/reviews/codex-20260428-1919-final.md:8026:packages/lib_core\lib\src\models\chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
docs/reviews/codex-20260428-1919-final.md:8027:packages/lib_core\lib\src\models\project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1919-final.md:8031:packages/lib_core\lib\src\models\project.dart:76:    @Default(0) int unreadCountForCustomer,
docs/reviews/codex-20260428-1919-final.md:8406:apps\customer_app\lib\features\chat\chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
docs/reviews/codex-20260428-1919-final.md:9240:      'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-1919-final.md:9241:      'unreadCountForShopkeeper': 0,
docs/reviews/codex-20260428-1933-clean.md:1421:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1937-pass.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1937-pass.md:7322:                                 'occasion', 'unreadCountForCustomer',
docs/reviews/codex-20260428-1942-p3.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1942-p3.md:7105:packages/lib_core/lib/src/models/project.dart-48-///   Customer-owned: `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1942-p3.md:7110:packages/lib_core/lib/src/models/project.dart-53-///                   `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1942-p3.md:7729:packages/lib_core/lib/src/models\project_patch.dart-224-    int? unreadCountForShopkeeper,
docs/reviews/codex-20260428-1942-p3.md:7737:packages/lib_core/lib/src/models\project_patch.dart-251-    if (unreadCountForShopkeeper != null) {
docs/reviews/codex-20260428-1942-p3.md:7743:packages/lib_core/lib/src/models\project.dart-53-///                   `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1949-final2.md:1472:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1949-final2.md:6275:hatThreadcustomerUidcustomerDisplayNameparticipantUidscreatedAtlastMessageAtlastMessagePreviewunreadCountForCustomerunr
docs/reviews/codex-20260428-1949-final2.md:6278:customerDisplayName: , participantUids: , createdAt: , lastMessageAt: , lastMessagePreview: , unreadCountForCustomer: 
docs/reviews/codex-20260428-1949-final2.md:6279:, unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFromJson_$$ChatThreadImplFr
docs/reviews/codex-20260428-1949-final2.md:6283:ntPatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThreadOperatorPatch$Chat
docs/reviews/codex-20260428-1949-final2.md:6285:ratorPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeeper: _ChatThreadOpe
docs/reviews/codex-20260428-1949-final2.md:8973:hat_thread.g.dartChatThreadcustomerUidparticipantUidslastMessageAtlastMessagePreviewunreadCountForCustomerunreadCountFo
docs/reviews/codex-20260428-1949-final2.md:8976:participantUids: , createdAt: , lastMessageAt: , lastMessagePreview: , unreadCountForCustomer: , 
docs/reviews/codex-20260428-1949-final2.md:8977:unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFromJson_$$ChatThreadImplFrom
docs/reviews/codex-20260428-1949-final2.md:8981:PatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThreadOperatorPatch$ChatTh
docs/reviews/codex-20260428-1949-final2.md:8983:torPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeeper: _ChatThreadOpera
docs/reviews/codex-20260428-1949-final2.md:9564:lastMessagePreview: , unreadCountForCustomer: , unreadCountForShopkeeper: _ChatThread_ChatThread&Object&_$ChatThread_$C
docs/reviews/codex-20260428-1949-final2.md:9566:chtoFirestoreMap_$ChatThreadParticipantPatch_$ChatThreadParticipantPatchImplChatThreadParticipantPatch(unreadCountForCu
docs/reviews/codex-20260428-1949-final2.md:10580:hat_thread.g.dartChatThreadcustomerUidparticipantUidslastMessageAtlastMessagePreviewunreadCountForCustomerunreadCountFo
docs/reviews/codex-20260428-1949-final2.md:10583:participantUids: , createdAt: , lastMessageAt: , lastMessagePreview: , unreadCountForCustomer: , 
docs/reviews/codex-20260428-1949-final2.md:10584:unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFromJson_$$ChatThreadImplFrom
docs/reviews/codex-20260428-1949-final2.md:10588:PatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThreadOperatorPatch$ChatTh
docs/reviews/codex-20260428-1949-final2.md:10590:torPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeeper: _ChatThreadOpera
docs/reviews/codex-20260428-1949-final2.md:11264:hat_thread.g.dartChatThreadcustomerUidparticipantUidslastMessageAtlastMessagePreviewunreadCountForCustomerunreadCountFo
docs/reviews/codex-20260428-1949-final2.md:11267:participantUids: , createdAt: , lastMessageAt: , lastMessagePreview: , unreadCountForCustomer: , 
docs/reviews/codex-20260428-1949-final2.md:11268:unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFromJson_$$ChatThreadImplFrom
docs/reviews/codex-20260428-1949-final2.md:11272:PatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThreadOperatorPatch$ChatTh
docs/reviews/codex-20260428-1949-final2.md:11274:torPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeeper: _ChatThreadOpera
docs/reviews/codex-20260428-1956-p0only.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1956-p0only.md:6545:///   Customer-owned: `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1956-p0only.md:6550:///                   `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1956-p0only.md:6573:    @Default(0) int unreadCountForCustomer,
docs/reviews/codex-20260428-1956-p0only.md:6616:    @Default(0) int unreadCountForShopkeeper,
docs/reviews/codex-20260428-1959-p0final.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-1959-p0final.md:5277:hatThreadcustomerUidcustomerDisplayNameparticipantUidscreatedAtlastMessageAtlastMessagePreviewunreadCountForCustomerunr
docs/reviews/codex-20260428-1959-p0final.md:5280:customerDisplayName: , participantUids: , createdAt: , lastMessageAt: , lastMessagePreview: , unreadCountForCustomer: 
docs/reviews/codex-20260428-1959-p0final.md:5281:, unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFromJson_$$ChatThreadImplFr
docs/reviews/codex-20260428-1959-p0final.md:5285:ntPatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThreadOperatorPatch$Chat
docs/reviews/codex-20260428-1959-p0final.md:5287:ratorPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeeper: _ChatThreadOpe
docs/reviews/codex-20260428-1959-p0final.md:9614:                                 'occasion', 'unreadCountForCustomer',
docs/reviews/codex-20260428-1959-p0final.md:10365:`customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1959-p0final.md:10371:`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1959-p0final.md:10421:$customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: 
docs/reviews/codex-20260428-1959-p0final.md:10425:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:10475:$customerVpa, decisionCircleId: $decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
docs/reviews/codex-20260428-1959-p0final.md:10476:$unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:10682:$occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, 
docs/reviews/codex-20260428-1959-p0final.md:10686:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:10734:$decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:10742:`customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1959-p0final.md:10748:`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1959-p0final.md:10798:$customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: 
docs/reviews/codex-20260428-1959-p0final.md:10802:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:10852:$customerVpa, decisionCircleId: $decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
docs/reviews/codex-20260428-1959-p0final.md:10853:$unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:11026:read.g.dartChatThreadcustomerUidcustomerDisplayNameparticipantUidscreatedAtlastMessageAtlastMessagePreviewunreadCountFo
docs/reviews/codex-20260428-1959-p0final.md:11027:rCustomerunreadCountForShopkeeper_$ChatThread$ChatThreadCopyWith_$ChatThreadCopyWithImpl_$$ChatThreadImplCopyWith__$$Ch
docs/reviews/codex-20260428-1959-p0final.md:11029:customerDisplayName: , participantUids: , createdAt: , lastMessageAt: , lastMessagePreview: , unreadCountForCustomer: 
docs/reviews/codex-20260428-1959-p0final.md:11030:, unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFromJson_$$ChatThreadImplFr
docs/reviews/codex-20260428-1959-p0final.md:11034:ntPatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThreadOperatorPatch$Chat
docs/reviews/codex-20260428-1959-p0final.md:11036:ratorPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeeper: _ChatThreadOpe
docs/reviews/codex-20260428-1959-p0final.md:11382:$occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, 
docs/reviews/codex-20260428-1959-p0final.md:11386:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:11434:$decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:11484:`ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` 
docs/reviews/codex-20260428-1959-p0final.md:11487:`decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: 
docs/reviews/codex-20260428-1959-p0final.md:11507:`ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), 
docs/reviews/codex-20260428-1959-p0final.md:11510:`decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions 
docs/reviews/codex-20260428-1959-p0final.md:11528:`unreadCountForShopkeeper?`
docs/reviews/codex-20260428-1959-p0final.md:11627:`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1959-p0final.md:11694:`ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` 
docs/reviews/codex-20260428-1959-p0final.md:11697:`decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: 
docs/reviews/codex-20260428-1959-p0final.md:11717:`ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), 
docs/reviews/codex-20260428-1959-p0final.md:11720:`decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions 
docs/reviews/codex-20260428-1959-p0final.md:11738:`unreadCountForShopkeeper?`
docs/reviews/codex-20260428-1959-p0final.md:11837:`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1959-p0final.md:11887:$customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: 
docs/reviews/codex-20260428-1959-p0final.md:11891:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:11941:$customerVpa, decisionCircleId: $decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
docs/reviews/codex-20260428-1959-p0final.md:11942:$unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:12069:hatThreadcustomerUidcustomerDisplayNameparticipantUidscreatedAtlastMessageAtlastMessagePreviewunreadCountForCustomerunr
docs/reviews/codex-20260428-1959-p0final.md:12072:customerDisplayName: , participantUids: , createdAt: , lastMessageAt: , lastMessagePreview: , unreadCountForCustomer: 
docs/reviews/codex-20260428-1959-p0final.md:12073:, unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFromJson_$$ChatThreadImplFr
docs/reviews/codex-20260428-1959-p0final.md:12077:ntPatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThreadOperatorPatch$Chat
docs/reviews/codex-20260428-1959-p0final.md:12079:ratorPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeeper: _ChatThreadOpe
docs/reviews/codex-20260428-1959-p0final.md:12370:$customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: 
docs/reviews/codex-20260428-1959-p0final.md:12374:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:12424:$customerVpa, decisionCircleId: $decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
docs/reviews/codex-20260428-1959-p0final.md:12425:$unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:12442:hatThreadParticipantPatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$ChatThread
docs/reviews/codex-20260428-1959-p0final.md:12444:h__$$ChatThreadOperatorPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForShopkeep
docs/reviews/codex-20260428-1959-p0final.md:12588:$occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, 
docs/reviews/codex-20260428-1959-p0final.md:12592:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:12640:$decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:12690:`ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` 
docs/reviews/codex-20260428-1959-p0final.md:12693:`decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: 
docs/reviews/codex-20260428-1959-p0final.md:12713:`ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), 
docs/reviews/codex-20260428-1959-p0final.md:12716:`decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions 
docs/reviews/codex-20260428-1959-p0final.md:12734:`unreadCountForShopkeeper?`
docs/reviews/codex-20260428-1959-p0final.md:12833:`customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-1959-p0final.md:12883:$customerUid, occasion: $occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: 
docs/reviews/codex-20260428-1959-p0final.md:12887:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:12937:$customerVpa, decisionCircleId: $decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: 
docs/reviews/codex-20260428-1959-p0final.md:12938:$unreadCountForShopkeeper)';
docs/reviews/codex-20260428-1959-p0final.md:13110:untForCustomerunreadCountForShopkeeper_$ChatThread$ChatThreadCopyWith_$ChatThreadCopyWithImpl_$$ChatThreadImplCopyWith_
docs/reviews/codex-20260428-1959-p0final.md:13113:unreadCountForCustomer: , unreadCountForShopkeeper: equalshash_ChatThread_ChatThread&Object&_$ChatThread_$ChatThreadFro
docs/reviews/codex-20260428-1959-p0final.md:13117:mpl_$ChatThreadParticipantPatchImplChatThreadParticipantPatch(unreadCountForCustomer: _ChatThreadParticipantPatch_$Chat
docs/reviews/codex-20260428-1959-p0final.md:13119:opyWith__$$ChatThreadOperatorPatchImplCopyWithImpl_$ChatThreadOperatorPatchImplChatThreadOperatorPatch(unreadCountForSh
docs/reviews/codex-20260428-1959-p0final.md:13553:$occasion, unreadCountForCustomer: $unreadCountForCustomer, state: $state, totalAmount: $totalAmount, 
docs/reviews/codex-20260428-1959-p0final.md:13557:unreadCountForShopkeeper: $unreadCountForShopkeeper, lastMessagePreview: $lastMessagePreview, lastMessageAt: 
docs/reviews/codex-20260428-1959-p0final.md:13605:$decisionCircleId, udhaarLedgerId: $udhaarLedgerId, unreadCountForShopkeeper: $unreadCountForShopkeeper)';
docs/reviews/codex-20260428-2006-p0final2.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2006-p0final2.md:7292:CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
docs/reviews/codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs/reviews/codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs/reviews/codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs/reviews/codex-20260428-2010-p0final3.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-2010-p0final3.md:6901:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2010-p0final3.md:6902:.\CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
docs/reviews/codex-20260428-2010-p0final3.md:7098:.\docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2010-p0final3.md:7099:.\docs\reviews\codex-20260428-2006-p0final2.md:7292:CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
docs/reviews/codex-20260428-2010-p0final3.md:7500:.\docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs/reviews/codex-20260428-2010-p0final3.md:7503:.\docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs/reviews/codex-20260428-2010-p0final3.md:7523:.\docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs/reviews/codex-20260428-2010-p0final3.md:7854:.\_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs/reviews/codex-20260428-2010-p0final3.md:7857:.\_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs/reviews/codex-20260428-2010-p0final3.md:7884:.\_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs/reviews/codex-20260428-2016-p0final4.md:1426:+- `ProjectCustomerPatch` — customer_app only — `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-2016-p0final4.md:7446:CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
docs/reviews/codex-20260428-2016-p0final4.md:7523:docs\reviews\codex-20260428-2010-p0final3.md:6902:.\CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
docs/reviews/codex-20260428-2016-p0final4.md:7631:docs\reviews\codex-20260428-2010-p0final3.md:7099:.\docs\reviews\codex-20260428-2006-p0final2.md:7292:CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
docs/reviews/codex-20260428-2016-p0final4.md:8084:docs\reviews\codex-20260428-2006-p0final2.md:7292:CONTRIBUTING.md:45:- `ChatThreadOperatorPatch` — operator writes. Fields: `unreadCountForShopkeeper`, `participantUids`
docs/reviews/codex-20260428-2016-p0final4.md:8763:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2016-p0final4.md:9046:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2016-p0final4.md:9220:.\_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs/reviews/codex-20260428-2016-p0final4.md:9221:.\_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs/reviews/codex-20260428-2016-p0final4.md:9380:.\_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs/reviews/codex-20260428-2016-p0final4.md:9606:.\docs\reviews\codex-20260428-2010-p0final3.md:6901:.\CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2016-p0final4.md:9610:.\docs\reviews\codex-20260428-2010-p0final3.md:7098:.\docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2016-p0final4.md:9620:.\docs\reviews\codex-20260428-2010-p0final3.md:7500:.\docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs/reviews/codex-20260428-2016-p0final4.md:9621:.\docs\reviews\codex-20260428-2010-p0final3.md:7503:.\docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs/reviews/codex-20260428-2016-p0final4.md:9622:.\docs\reviews\codex-20260428-2010-p0final3.md:7523:.\docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs/reviews/codex-20260428-2016-p0final4.md:9630:.\docs\reviews\codex-20260428-2010-p0final3.md:7854:.\_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs/reviews/codex-20260428-2016-p0final4.md:9631:.\docs\reviews\codex-20260428-2010-p0final3.md:7857:.\_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs/reviews/codex-20260428-2016-p0final4.md:9632:.\docs\reviews\codex-20260428-2010-p0final3.md:7884:.\_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs/reviews/codex-20260428-2016-p0final4.md:9797:.\docs\reviews\codex-20260428-2006-p0final2.md:7291:CONTRIBUTING.md:38:- `ProjectOperatorPatch` — shopkeeper_app writes. Fields: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`, `paidAt`, `deliveredAt`, `closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2016-p0final4.md:9824:.\docs\reviews\codex-20260428-2006-p0final2.md:9691:_bmad-output\planning-artifacts\prd.md:69:11. **Project field-partition discipline (v1.0.5 patch per SAD §9 field-partition table).** Repository methods cannot construct a `Project` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` touches only customer-owned fields (`occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` touches only operator-owned fields (`state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` is written by Cloud Functions only (`lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. Cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. This rule gates any story whose AC writes to a `Project` document.
docs/reviews/codex-20260428-2016-p0final4.md:9825:.\docs\reviews\codex-20260428-2006-p0final2.md:9694:_bmad-output\planning-artifacts\prd.md:467:   - `ProjectOperatorPatch` — fields: `state?`, `totalAmount?`, `amountReceivedByShop?`, `lineItems[]?`, `committedAt?`, `paidAt?`, `deliveredAt?`, `closedAt?`, `customerDisplayName?`, `customerPhone?`, `customerVpa?`, `decisionCircleId?`, `udhaarLedgerId?`, `unreadCountForShopkeeper?`
docs/reviews/codex-20260428-2016-p0final4.md:9826:.\docs\reviews\codex-20260428-2006-p0final2.md:9714:_bmad-output\planning-artifacts\epics-and-stories.md:614:11. **Project field-partition discipline** *(v1.2 add — per PRD v1.0.5 Standing Rule 11, SAD v1.0.4 §9 field-partition table)*. Repository methods cannot construct a `Project` / `ChatThread` / `UdhaarLedger` patch that crosses the customer/operator/system field partition defined in SAD §9. Enforced at compile time via Freezed sealed unions: `ProjectCustomerPatch` (customer-owned fields only: `occasion`, `unreadCountForCustomer`), `ProjectOperatorPatch` (operator-owned fields only: `state`, `totalAmount`, `amountReceivedByShop`, `lineItems[]`, `committedAt`/`paidAt`/`deliveredAt`/`closedAt`, `customerDisplayName`, `customerPhone`, `customerVpa`, `decisionCircleId`, `udhaarLedgerId`, `unreadCountForShopkeeper`), `ProjectSystemPatch` (Cloud-Function-only writes: `lastMessagePreview`, `lastMessageAt`, `updatedAt` server timestamp). Cross-partition mutations must compose multiple typed patches at a higher layer. The cross-tenant integrity test asserts that no customer-app code path emits an `OperatorPatch` and vice versa. `ChatThread` and `UdhaarLedger` follow the same discipline via `ChatThreadOperatorPatch` / `ChatThreadParticipantPatch` / `ChatThreadSystemPatch` and `UdhaarLedgerOperatorPatch`. **This rule gates any story whose AC writes to a Project, ChatThread, or UdhaarLedger document — enforced by I6.12 in Sprint 1.**
docs/reviews/codex-20260428-2016-p0final4.md:10644:.\docs\reviews\codex-20260428-1919-final.md:7874:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "rg -n \"unreadCountForCustomer|amountReceivedByShop|state: 'closed'|closedAt|paymentConfirmedByCustomer|updatedAt\" apps packages/lib_core | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
docs/reviews/codex-20260428-2016-p0final4.md:11857:///   Customer-owned: `occasion`, `unreadCountForCustomer`
docs/reviews/codex-20260428-2016-p0final4.md:11862:///                   `unreadCountForShopkeeper`
docs/reviews/codex-20260428-2016-p0final4.md:11885:    @Default(0) int unreadCountForCustomer,
docs/reviews/codex-20260428-2016-p0final4.md:11928:    @Default(0) int unreadCountForShopkeeper,
docs/reviews/codex-20260428-2016-p0final4.md:11974://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
docs/reviews/codex-20260428-2016-p0final4.md:12090:        'unreadCountForCustomer': 0,
docs/reviews/codex-20260428-2016-p0final4.md:12091:        'unreadCountForShopkeeper': 0,
docs/reviews/codex-20260428-2016-p0final4.md:12112:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
docs/reviews/codex-20260428-2016-p0final4.md:14863:.\_bmad-output\planning-artifacts\prd.md:480:4. Simultaneous customer and operator writes on `unreadCountForCustomer` and `unreadCountForShopkeeper` respectively — both succeed because they touch disjoint fields and Firestore merge semantics handle it cleanly.
firestore.rules:477:                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
firestore.rules:522:                                'occasion', 'unreadCountForCustomer',
firestore.rules:710:                              'unreadCountForShopkeeper',
firestore.rules:756:        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
firestore.rules:758:        // `unreadCountForShopkeeper` per chat_thread.dart:25.
firestore.rules:762:        // `unreadCountForShopkeeper` (the operator-owned counter), which
firestore.rules:766:        //     may write only `unreadCountForCustomer` + the preview
firestore.rules:768:        //   - shop operator may write only `unreadCountForShopkeeper`
firestore.rules:775:                        // Customer branch — owns unreadCountForCustomer.
firestore.rules:778:                              'unreadCountForCustomer',
firestore.rules:782:                        // Operator branch — owns unreadCountForShopkeeper.
firestore.rules:785:                              'unreadCountForShopkeeper',
functions/src/update_message_preview.ts:12://        - authorRole == 'customer' → unreadCountForShopkeeper += 1
functions/src/update_message_preview.ts:13://        - authorRole in {bhaiya, beta, munshi} → unreadCountForCustomer += 1
functions/src/update_message_preview.ts:53:// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
functions/src/update_message_preview.ts:55:// of the rules included a phantom `unreadCountForOperator` field with no
functions/src/update_message_preview.ts:212:    | 'unreadCountForShopkeeper'
functions/src/update_message_preview.ts:213:    | 'unreadCountForCustomer'
functions/src/update_message_preview.ts:218:      unreadField = 'unreadCountForShopkeeper';
functions/src/update_message_preview.ts:221:      unreadField = 'unreadCountForCustomer';
functions/test/update_message_preview.test.ts:5://   1. text + customer    → preview written; unreadCountForShopkeeper += 1
functions/test/update_message_preview.test.ts:6://   2. text + bhaiya      → preview written; unreadCountForCustomer += 1
functions/test/update_message_preview.test.ts:272:  test('customer message (authorUid == thread.customerUid) → unreadCountForShopkeeper += 1', async () => {
functions/test/update_message_preview.test.ts:294:    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
functions/test/update_message_preview.test.ts:295:    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
functions/test/update_message_preview.test.ts:299:  test('operator message (authorUid != thread.customerUid) → unreadCountForCustomer += 1', async () => {
functions/test/update_message_preview.test.ts:312:    expect(threadWrite!.unreadCountForCustomer).toEqual({ _increment: 1 });
functions/test/update_message_preview.test.ts:313:    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
functions/test/update_message_preview.test.ts:334:    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
functions/test/update_message_preview.test.ts:335:    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
functions/test/update_message_preview.test.ts:454:    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
functions/test/update_message_preview.test.ts:455:    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
packages/lib_core/lib/src/models/chat_thread.dart:24:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib/src/models/chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src/models/chat_thread_patch.dart:5://   - Participant (customer) patches: unreadCountForCustomer only
packages/lib_core/lib/src/models/chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
packages/lib_core/lib/src/models/chat_thread_patch.dart:20:    int? unreadCountForCustomer,
packages/lib_core/lib/src/models/chat_thread_patch.dart:27:    if (unreadCountForCustomer != null) {
packages/lib_core/lib/src/models/chat_thread_patch.dart:28:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib/src/models/chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src/models/chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src/models/chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src/models/project.dart:48:///   Customer-owned: `occasion`, `unreadCountForCustomer`
packages/lib_core/lib/src/models/project.dart:53:///                   `unreadCountForShopkeeper`
packages/lib_core/lib/src/models/project.dart:76:    @Default(0) int unreadCountForCustomer,
packages/lib_core/lib/src/models/project.dart:119:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src/models/project_patch.dart:40:/// `unreadCountForCustomer` (reset on open). Both are immutable-against-replay
packages/lib_core/lib/src/models/project_patch.dart:41:/// because `occasion` is write-once and `unreadCountForCustomer` is monotonic.
packages/lib_core/lib/src/models/project_patch.dart:52:    int? unreadCountForCustomer,
packages/lib_core/lib/src/models/project_patch.dart:61:    if (unreadCountForCustomer != null) {
packages/lib_core/lib/src/models/project_patch.dart:62:      out['unreadCountForCustomer'] = unreadCountForCustomer;
packages/lib_core/lib/src/models/project_patch.dart:235:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src/models/project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src/models/project_patch.dart:263:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src/repositories/project_repo.dart:568:      'unreadCountForCustomer': 0,
packages/lib_core/lib/src/repositories/project_repo.dart:569:      'unreadCountForShopkeeper': 0,
packages/lib_core/test/cross_tenant_integrity_test.dart:199:          unreadCountForCustomer: 0,
packages/lib_core/test/cross_tenant_integrity_test.dart:202:        expect(map.keys, containsAll(['occasion', 'unreadCountForCustomer']));
packages/lib_core/test/cross_tenant_integrity_test.dart:370:            unreadCountForCustomer: 0,
packages/lib_core/test/fails_to_compile/customer_app_constructs_chat_thread_operator_patch.dart:26:      ChatThreadParticipantPatch(unreadCountForCustomer: 0);
packages/lib_core/test/fails_to_compile/customer_app_constructs_chat_thread_operator_patch.dart:33:  //   unreadCountForShopkeeper: 5,
packages/lib_core/test/repositories/project_repo_test.dart:52:      'unreadCountForCustomer': 0,
packages/lib_core/test/repositories/project_repo_test.dart:53:      'unreadCountForShopkeeper': 0,
packages/lib_core/test/repositories/project_repo_test.dart:259:        'unreadCountForCustomer': 0,
packages/lib_core/test/repositories/project_repo_test.dart:260:        'unreadCountForShopkeeper': 0,
tools/src/cross_tenant_integrity.test.ts:134:          unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:136:          // unreadCountForShopkeeper per chat_thread.dart:25.
tools/src/cross_tenant_integrity.test.ts:137:          unreadCountForShopkeeper: 1,
tools/src/cross_tenant_integrity.test.ts:1226:          unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:1227:          unreadCountForShopkeeper: 0,
tools/src/cross_tenant_integrity.test.ts:1253:          unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:1254:          unreadCountForShopkeeper: 0,
tools/src/cross_tenant_integrity.test.ts:1311:          unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:1312:          unreadCountForShopkeeper: 0,
tools/src/cross_tenant_integrity.test.ts:1342:          unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:1343:          unreadCountForShopkeeper: 0,
tools/src/cross_tenant_integrity.test.ts:1375:            unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:1376:            unreadCountForShopkeeper: 0,
tools/src/cross_tenant_integrity.test.ts:1421:          unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:1422:          unreadCountForShopkeeper: 0,
tools/src/cross_tenant_integrity.test.ts:1448:          unreadCountForCustomer: 0,
tools/src/cross_tenant_integrity.test.ts:1449:          unreadCountForShopkeeper: 0,
tools/src/cross_tenant_integrity.test.ts:1521:      // unreadCountForShopkeeper (matches chat_thread.dart:25).
tools/src/cross_tenant_integrity.test.ts:1530:          .update({ unreadCountForShopkeeper: 0 }),
tools/src/cross_tenant_integrity.test.ts:1536:      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
tools/src/cross_tenant_integrity.test.ts:1547:          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
tools/src/cross_tenant_integrity.test.ts:1551:    test('Phase 7a r4 (Codex r4 #2) — customer cannot write unreadCountForShopkeeper (operator-owned counter)', async () => {
tools/src/cross_tenant_integrity.test.ts:1566:          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
tools/src/cross_tenant_integrity.test.ts:1570:    test('Phase 7a r4 (Codex r4 #2) — operator cannot write unreadCountForCustomer (customer-owned counter)', async () => {
tools/src/cross_tenant_integrity.test.ts:1573:      // (unreadCountForCustomer: 0) when they open the thread; operators
tools/src/cross_tenant_integrity.test.ts:1576:      // Note: setting unreadCountForCustomer to a value DIFFERENT from
tools/src/cross_tenant_integrity.test.ts:1587:          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
tools/src/cross_tenant_integrity.test.ts:1591:    test('Phase 7a r4 (Codex r4 #2) — customer can write own unreadCountForCustomer (no false positive)', async () => {
tools/src/cross_tenant_integrity.test.ts:1593:      // Seed has unreadCountForCustomer: 0; setting to 5 ensures the field
tools/src/cross_tenant_integrity.test.ts:1604:          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
tools/src/seed_synthetic_shop_0.ts:195:    unreadCountForCustomer: 0,
tools/src/seed_synthetic_shop_0.ts:196:    unreadCountForShopkeeper: 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path apps/customer_app/lib/features/chat/chat_controller.dart | Select-Object -Index (0..230)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 443ms:
// =============================================================================
// ChatController â€” Riverpod controller for the customer-side chat.
//
// Responsibilities:
//   1. Ensure ChatThread document exists for the project (create if missing)
//   2. Listen to real-time Firestore message stream (P2.4 AC #8)
//   3. Send text messages with optimistic UI (P2.5 AC #2, #3)
//   4. Paginate older messages â€” limit(20), infinite scroll (P2.4 AC #4)
//
// Per Standing Rule 11:
//   - ChatThread writes via ChatThreadParticipantPatch ONLY
//   - Message documents are written directly (immutable after create per SAD Â§6)
//
// Per P2.5 AC #4:
//   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
//   - These are system-owned fields â€” in v1 the Cloud Function handles them.
//     The controller writes the Message only; the Cloud Function triggers
//     on new messages to update the Project and ChatThread system fields.
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/project/draft_controller.dart';
import 'package:customer_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

/// State for the chat screen.
class ChatState {
  const ChatState({
    required this.messages,
    required this.pendingMessageIds,
    required this.thread,
    this.isLoadingOlder = false,
    this.hasOlderMessages = true,
  });

  /// All messages currently visible, ordered oldest-to-newest.
  final List<Message> messages;

  /// Message IDs that are pending Firestore confirmation (optimistic UI).
  final Set<String> pendingMessageIds;

  /// The ChatThread document, or null if not yet created.
  final ChatThread? thread;

  /// True while fetching older messages for pagination.
  final bool isLoadingOlder;

  /// False once we've loaded all messages (no more pagination).
  final bool hasOlderMessages;

  ChatState copyWith({
    List<Message>? messages,
    Set<String>? pendingMessageIds,
    ChatThread? thread,
    bool? isLoadingOlder,
    bool? hasOlderMessages,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
      thread: thread ?? this.thread,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
    );
  }
}

/// Family provider â€” one controller per projectId.
final chatControllerProvider =
    AsyncNotifierProvider.autoDispose.family<ChatController, ChatState, String>(
  ChatController.new,
);

class ChatController extends AutoDisposeFamilyAsyncNotifier<ChatState, String> {
  static final Logger _log = Logger('ChatController');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;

  /// CR #2: lock to prevent double-tap on Accept button.
  bool _acceptingProposal = false;

  String get _projectId => arg;

  @override
  Future<ChatState> build(String arg) async {
    ref.onDispose(() {
      _messagesSub?.cancel();
    });

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;

    if (user == null) {
      return const ChatState(
        messages: [],
        pendingMessageIds: {},
        thread: null,
      );
    }

    // Ensure ChatThread exists (create if missing).
    final threadRef = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId);

    final threadSnap = await threadRef.get();
    ChatThread? thread;

    if (threadSnap.exists) {
      thread = ChatThread.fromJson(<String, dynamic>{
        ...threadSnap.data()!,
        'threadId': _projectId,
      });
    } else {
      // Create the chat thread document.
      final threadData = <String, dynamic>{
        'threadId': _projectId,
        'shopId': shopId,
        'projectId': _projectId,
        'customerUid': user.uid,
        'customerDisplayName': user.displayName ?? '',
        'participantUids': [user.uid],
        'createdAt': FieldValue.serverTimestamp(),
        'unreadCountForCustomer': 0,
        'unreadCountForShopkeeper': 0,
      };
      await threadRef.set(threadData);
      thread = ChatThread(
        threadId: _projectId,
        shopId: shopId,
        projectId: _projectId,
        customerUid: user.uid,
        customerDisplayName: user.displayName ?? '',
        participantUids: [user.uid],
        createdAt: DateTime.now(),
      );
    }

    // Reset customer unread count on open.
    final chatThreadRepo = ChatThreadRepo(
      firestore: firestore,
      shopIdProvider: ShopIdProvider(shopId),
    );
    await chatThreadRepo.applyParticipantPatch(
      _projectId,
      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
    );

    // Start listening to messages in real-time.
    _startMessageListener(firestore, shopId);

    // Fetch initial batch of messages.
    final initialMessages = await _fetchMessages(firestore, shopId);

    return ChatState(
      messages: initialMessages,
      pendingMessageIds: const {},
      thread: thread,
      hasOlderMessages: initialMessages.length >= 20,
    );
  }

  /// Send a text message with optimistic UI.
  Future<void> sendText(String text) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final authProvider = ref.read(authProviderInstanceProvider);
    final user = authProvider.currentUser;
    if (user == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    final messageId = firestore.collection('_').doc().id;
    final now = DateTime.now();

    // Optimistic message â€” appears immediately with pending status.
    final optimisticMessage = Message(
      messageId: messageId,
      shopId: shopId,
      threadId: _projectId,
      projectId: _projectId,
      authorUid: user.uid,
      authorRole: MessageAuthorRole.customer,
      type: MessageType.text,
      sentAt: now,
      textBody: text,
    );

    // Update state optimistically.
    state = AsyncData(current.copyWith(
      messages: [...current.messages, optimisticMessage],
      pendingMessageIds: {...current.pendingMessageIds, messageId},
    ));

    // Write to Firestore.
    try {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('chatThreads')
          .doc(_projectId)
          .collection('messages')
          .doc(messageId)
          .set({
        'messageId': messageId,
        'shopId': shopId,
        'threadId': _projectId,
        'projectId': _projectId,
        'authorUid': user.uid,
        'authorRole': 'customer',
        'type': 'text',
        'sentAt': FieldValue.serverTimestamp(),
        'textBody': text,
        'readByUids': <String>[],
      });

      // Mark as delivered â€” remove from pending.
      final updated = state.valueOrNull;
      if (updated != null) {
        final newPending = Set<String>.from(updated.pendingMessageIds)
          ..remove(messageId);
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path apps/customer_app/lib/features/chat/chat_controller.dart | Select-Object -Index (230..520)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 470ms:
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
      }
    } catch (_) {
      // On failure, the optimistic message stays with pending status.
      // The real-time listener will eventually reconcile if the write
      // succeeds on retry. For now, the clock icon remains visible.
    }
  }

  /// C3.3: Accept a price proposal.
  ///
  /// 1. Reads the proposal message to get proposedPrice + lineItemId
  /// 2. Updates the target LineItem's finalPrice in the Project document
  /// 3. Recomputes totalAmount atomically
  /// 4. Sends a system message confirming acceptance
  ///
  /// The write to lineItems + totalAmount is a direct Firestore update
  /// (same pattern as DraftController._updateDraftLineItems) â€” security rules
  /// allow customer writes to these fields when state in ['draft', 'negotiating'].
  ///
  /// CR #1: wrapped in try/catch for error handling.
  /// CR #2: double-tap guard via _acceptingProposal lock.
  /// CR #6: system message uses AppStrings (locale-resolved) + INR formatting.
  /// CR #8: invalidates draftControllerProvider after success.
  /// CR #9: aborts if target lineItemId not found in project.
  Future<void> acceptPriceProposal(String messageId) async {
    // CR #2: prevent double-tap.
    if (_acceptingProposal) return;
    _acceptingProposal = true;

    try {
      final current = state.valueOrNull;
      if (current == null) return;

      // Find the proposal message.
      final proposalMsg = current.messages
          .where((m) => m.messageId == messageId && m.isPriceProposal)
          .firstOrNull;
      if (proposalMsg == null) return;

      final proposedPrice = proposalMsg.proposedPrice!;
      final targetLineItemId = proposalMsg.lineItemId!;

      final shopId = ref.read(shopIdProviderProvider).shopId;
      final firestore = FirebaseFirestore.instance;
      final authProvider = ref.read(authProviderInstanceProvider);
      final user = authProvider.currentUser;
      if (user == null) return;

      final projectRef = firestore
          .collection('shops')
          .doc(shopId)
          .collection('projects')
          .doc(_projectId);

      // Atomic update: read line items, set finalPrice, recompute total.
      var lineItemNotFound = false;
      await firestore.runTransaction((txn) async {
        final snap = await txn.get(projectRef);
        if (!snap.exists) return;

        final data = snap.data()!;
        final currentState = data['state'] as String?;

        // Only allow acceptance in draft or negotiating state.
        if (currentState != 'draft' && currentState != 'negotiating') return;

        final rawItems = data['lineItems'] as List<dynamic>? ?? <dynamic>[];
        final updatedItems = <Map<String, dynamic>>[];
        String? skuName;
        var totalAmount = 0;
        var lineItemFound = false;

        for (final raw in rawItems) {
          final item = Map<String, dynamic>.from(raw as Map);
          if (item['lineItemId'] == targetLineItemId) {
            item['finalPrice'] = proposedPrice;
            skuName = item['skuName'] as String?;
            lineItemFound = true;
          }
          // Recompute using finalPrice if set, otherwise unitPriceInr.
          final effectivePrice = (item['finalPrice'] as num?)?.toInt() ??
              (item['unitPriceInr'] as num?)?.toInt() ??
              0;
          final qty = (item['quantity'] as num?)?.toInt() ?? 1;
          totalAmount += effectivePrice * qty;
          updatedItems.add(item);
        }

        // CR #9: abort if the target line item was not found (e.g., removed).
        if (!lineItemFound) {
          _log.warning(
            'acceptPriceProposal: lineItemId=$targetLineItemId not found '
            'in project=$_projectId â€” aborting',
          );
          lineItemNotFound = true;
          return;
        }

        txn.update(projectRef, {
          'lineItems': updatedItems,
          'totalAmount': totalAmount,
          'state': 'negotiating',
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Send a system message confirming the acceptance (AC #6).
        // CR #6: use locale-resolved string with INR formatting.
        final sysMsgRef = firestore
            .collection('shops')
            .doc(shopId)
            .collection('chatThreads')
            .doc(_projectId)
            .collection('messages')
            .doc();

        txn.set(sysMsgRef, {
          'messageId': sysMsgRef.id,
          'shopId': shopId,
          'threadId': _projectId,
          'projectId': _projectId,
          'authorUid': user.uid,
          'authorRole': 'system',
          'type': 'system',
          'sentAt': FieldValue.serverTimestamp(),
          // Hindi source-of-truth for system messages (persisted in Firestore,
          // not locale-switched at render time).
          'textBody':
              'â‚¹${formatInr(proposedPrice)} à¤ªà¤° ${skuName ?? ''} à¤ªà¤•à¥à¤•à¤¾ à¤¹à¥à¤†',
          'readByUids': <String>[],
        });
      });

      // Surface error to UI if the line item was removed while proposal
      // was pending (race condition between shopkeeper and customer).
      if (lineItemNotFound) {
        _log.warning('acceptPriceProposal: surfacing lineItemNotFound to UI');
        throw Exception('lineItemNotFound:$targetLineItemId');
      }

      // CR #8: invalidate draft controller so isAccepted updates.
      ref.invalidate(draftControllerProvider);

      _log.info('price proposal accepted: messageId=$messageId');
    } catch (e) {
      // CR #1: log the error. The Accept button remains enabled so the user
      // can retry. Emit a warning-level log for Crashlytics breadcrumbs.
      _log.warning('acceptPriceProposal failed: $e');
      Observability.crashlytics.log('acceptPriceProposal failed: $e');
    } finally {
      _acceptingProposal = false;
    }
  }

  /// Load older messages (pagination â€” infinite scroll upward).
  Future<void> loadOlderMessages() async {
    final current = state.valueOrNull;
    if (current == null ||
        current.isLoadingOlder ||
        !current.hasOlderMessages) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingOlder: true));

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    final oldestMessage =
        current.messages.isNotEmpty ? current.messages.first : null;

    Query<Map<String, dynamic>> query = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20);

    if (oldestMessage != null) {
      query = query.startAfter([oldestMessage.sentAt.toIso8601String()]);
    }

    final snap = await query.get();
    final olderMessages = snap.docs.map((doc) {
      return Message.fromJson(<String, dynamic>{
        ...doc.data(),
        'messageId': doc.id,
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    final merged = [...olderMessages, ...current.messages];

    state = AsyncData(current.copyWith(
      messages: merged,
      isLoadingOlder: false,
      hasOlderMessages: snap.docs.length >= 20,
    ));
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<List<Message>> _fetchMessages(
    FirebaseFirestore firestore,
    String shopId,
  ) async {
    final snap = await firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20)
        .get();

    final messages = snap.docs.map((doc) {
      return Message.fromJson(<String, dynamic>{
        ...doc.data(),
        'messageId': doc.id,
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    return messages;
  }

  void _startMessageListener(
    FirebaseFirestore firestore,
    String shopId,
  ) {
    _messagesSub?.cancel();
    _messagesSub = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt')
        .limitToLast(20)
        .snapshots()
        .listen((snap) {
      final messages = snap.docs.map((doc) {
        return Message.fromJson(<String, dynamic>{
          ...doc.data(),
          'messageId': doc.id,
        });
      }).toList();

      final current = state.valueOrNull;
      if (current == null) return;

      // Reconcile: keep older messages from pagination, update recent 20.
      final olderMessages = current.messages
          .where((m) =>
              !messages.any((rm) => rm.messageId == m.messageId) &&
              !current.pendingMessageIds.contains(m.messageId))
          .toList();

      // Remove confirmed messages from pending set.
      final confirmedIds = messages.map((m) => m.messageId).toSet();
      final newPending = current.pendingMessageIds
          .where((id) => !confirmedIds.contains(id))
          .toSet();

      // Keep pending optimistic messages that haven't been confirmed yet.
      final pendingMessages = current.messages
          .where((m) => newPending.contains(m.messageId))
          .toList();

      final merged = [...olderMessages, ...messages, ...pendingMessages];

      state = AsyncData(current.copyWith(
        messages: merged,
        pendingMessageIds: newPending,
      ));
    });
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"lastMessagePreview\\|lastMessageAt\\|unreadCountForShopkeeper\" apps packages/lib_core | Select-Object -First 300" in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
apps/customer_app/lib/features/chat/chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps/customer_app/lib/features/chat/chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps/customer_app/lib/features/orders/order_detail_screen.dart:59:      'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps/customer_app/lib/features/orders/order_list_screen.dart:54:              'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps/customer_app/lib/features/orders/order_list_screen.dart:203:            if (project.lastMessagePreview != null) ...[
apps/customer_app/lib/features/orders/order_list_screen.dart:206:                project.lastMessagePreview!,
apps/customer_app/lib/features/project/draft_controller.dart:288:      'unreadCountForShopkeeper': 0,
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:258:            // B1.7 AC #6: update Project lastMessagePreview.
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:261:            // lastMessagePreview/lastMessageAt are in the operator firestore.rules
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:269:              'lastMessagePreview': '🎤 आवाज़ नोट',
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:270:              'lastMessageAt': FieldValue.serverTimestamp(),
apps/shopkeeper_app/lib/features/dashboard/analytics_dashboard_screen.dart:49:              'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart:363:            if (project.lastMessagePreview != null) ...[
apps/shopkeeper_app/lib/features/orders/active_projects_screen.dart:366:                project.lastMessagePreview!,
apps/shopkeeper_app/lib/features/orders/project_detail_screen.dart:42:    'lastMessageAt': _normalizeTimestamp(raw['lastMessageAt']),
packages/lib_core/lib/src/models/chat_thread.dart:22:    DateTime? lastMessageAt,
packages/lib_core/lib/src/models/chat_thread.dart:23:    String? lastMessagePreview,
packages/lib_core/lib/src/models/chat_thread.dart:25:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src/models/chat_thread_patch.dart:6://   - Owner (operator) patches: unreadCountForShopkeeper + participant mgmt
packages/lib_core/lib/src/models/chat_thread_patch.dart:7://   - System patches: lastMessageAt, lastMessagePreview (Cloud Function only)
packages/lib_core/lib/src/models/chat_thread_patch.dart:37:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src/models/chat_thread_patch.dart:45:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src/models/chat_thread_patch.dart:46:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src/models/chat_thread_patch.dart:56:    DateTime? lastMessageAt,
packages/lib_core/lib/src/models/chat_thread_patch.dart:57:    String? lastMessagePreview,
packages/lib_core/lib/src/models/chat_thread_patch.dart:64:    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
packages/lib_core/lib/src/models/chat_thread_patch.dart:65:    if (lastMessagePreview != null) {
packages/lib_core/lib/src/models/chat_thread_patch.dart:66:      out['lastMessagePreview'] = lastMessagePreview;
packages/lib_core/lib/src/models/project.dart:53:///                   `unreadCountForShopkeeper`
packages/lib_core/lib/src/models/project.dart:54:///   System-owned:   `lastMessagePreview`, `lastMessageAt`, `updatedAt`
packages/lib_core/lib/src/models/project.dart:119:    @Default(0) int unreadCountForShopkeeper,
packages/lib_core/lib/src/models/project.dart:125:    String? lastMessagePreview,
packages/lib_core/lib/src/models/project.dart:129:    DateTime? lastMessageAt,
packages/lib_core/lib/src/models/project_patch.dart:235:    int? unreadCountForShopkeeper,
packages/lib_core/lib/src/models/project_patch.dart:262:    if (unreadCountForShopkeeper != null) {
packages/lib_core/lib/src/models/project_patch.dart:263:      out['unreadCountForShopkeeper'] = unreadCountForShopkeeper;
packages/lib_core/lib/src/models/project_patch.dart:373:/// All three fields maintain monotonic invariants — `lastMessageAt` uses
packages/lib_core/lib/src/models/project_patch.dart:378:    String? lastMessagePreview,
packages/lib_core/lib/src/models/project_patch.dart:379:    DateTime? lastMessageAt,
packages/lib_core/lib/src/models/project_patch.dart:387:    if (lastMessagePreview != null) {
packages/lib_core/lib/src/models/project_patch.dart:388:      out['lastMessagePreview'] = lastMessagePreview;
packages/lib_core/lib/src/models/project_patch.dart:390:    if (lastMessageAt != null) out['lastMessageAt'] = lastMessageAt;
packages/lib_core/lib/src/repositories/project_repo.dart:569:      'unreadCountForShopkeeper': 0,
packages/lib_core/test/cross_tenant_integrity_test.dart:207:        expect(map.keys, isNot(contains('lastMessageAt')));
packages/lib_core/test/cross_tenant_integrity_test.dart:224:        expect(map.keys, isNot(contains('lastMessageAt')));
packages/lib_core/test/cross_tenant_integrity_test.dart:230:          lastMessagePreview: 'hello',
packages/lib_core/test/cross_tenant_integrity_test.dart:231:          lastMessageAt: now,
packages/lib_core/test/cross_tenant_integrity_test.dart:234:        expect(map.keys, containsAll(['lastMessagePreview', 'lastMessageAt']));
packages/lib_core/test/fails_to_compile/customer_app_constructs_chat_thread_operator_patch.dart:33:  //   unreadCountForShopkeeper: 5,
packages/lib_core/test/fails_to_compile/customer_app_constructs_chat_thread_operator_patch.dart:38:  //   lastMessagePreview: 'oops',
packages/lib_core/test/fails_to_compile/customer_app_constructs_operator_patch.dart:56:  // const illegalSystemPatch = ProjectSystemPatch(lastMessagePreview: 'oops');
packages/lib_core/test/repositories/project_repo_test.dart:53:      'unreadCountForShopkeeper': 0,
packages/lib_core/test/repositories/project_repo_test.dart:260:        'unreadCountForShopkeeper': 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart | Select-Object -Index (200..310)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 450ms:
      builder: (ctx) => VoiceRecorderWidget(
        onCancel: () => Navigator.of(ctx).pop(),
        onSend: (result) async {
          Navigator.of(ctx).pop();

          final shopId = ref.read(shopIdProviderProvider).shopId;
          final authState = ref.read(opsAuthControllerProvider).value;
          final op = authState?.operator;
          if (op == null) return;

          final voiceNoteId = 'vn_${DateTime.now().millisecondsSinceEpoch}';

          try {
            // Step 1: Upload audio via shared MediaStore provider.
            final mediaStore = ref.read(mediaStoreProvider);
            await mediaStore.uploadVoiceNote(
              bytes: result.bytes,
              shopId: shopId,
              voiceNoteId: voiceNoteId,
            );

            // Step 2: Create VoiceNote metadata doc.
            final vnRepo = VoiceNoteRepo(
              firestore: FirebaseFirestore.instance,
              shopIdProvider: ShopIdProvider(shopId),
            );
            await vnRepo.create(VoiceNote(
              voiceNoteId: voiceNoteId,
              shopId: shopId,
              authorUid: op.uid,
              authorRole: op.isBhaiya
                  ? VoiceNoteAuthorRole.bhaiya
                  : VoiceNoteAuthorRole.beta,
              durationSeconds: result.durationSeconds,
              audioStorageRef: 'shops/$shopId/voice_notes/$voiceNoteId.m4a',
              audioSizeBytes: result.bytes.length,
              attachmentType: VoiceNoteAttachment.project,
              attachmentRefId: projectId,
              recordedAt: DateTime.now(),
            ));

            // Step 3: Create chat Message with type voiceNote.
            // B1.7 AC #4: message doc in chat thread.
            await FirebaseFirestore.instance
                .collection('shops')
                .doc(shopId)
                .collection('chatThreads')
                .doc(projectId)
                .collection('messages')
                .add(<String, dynamic>{
              'type': 'voice_note',
              'voiceNoteId': voiceNoteId,
              'authorUid': op.uid,
              'authorRole': 'bhaiya',
              'sentAt': FieldValue.serverTimestamp(),
            });

            // B1.7 AC #6: update Project lastMessagePreview.
            // Phase 3 migration target: these are system-owned fields written
            // client-side pending a Cloud Function that triggers on new messages.
            // lastMessagePreview/lastMessageAt are in the operator firestore.rules
            // allowlist transitionally until the CF migration lands.
            await FirebaseFirestore.instance
                .collection('shops')
                .doc(shopId)
                .collection('projects')
                .doc(projectId)
                .set(<String, dynamic>{
              'lastMessagePreview': 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ',
              'lastMessageAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ à¤­à¥‡à¤œà¤¾ à¤—à¤¯à¤¾')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.toString())),
              );
            }
          }
        },
      ),
    );
  }

  void _showProposePriceSheet(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.read(projectDetailProvider(projectId));
    final project = projectAsync.valueOrNull;
    if (project == null || project.lineItems.isEmpty) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _PriceProposalSheet(
          lineItems: project.lineItems,
          strings: strings,
          onSend: (lineItemId, price) {
            // CR #4: safe lookup â€” line item may have been removed concurrently.
            final lineItem = project.lineItems
                .where((li) => li.lineItemId == lineItemId)
                .firstOrNull;
            if (lineItem == null) return;
            ref
                .read(shopkeeperChatControllerProvider(projectId).notifier)
                .sendPriceProposal(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart | Select-Object -Index (310..460)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 580ms:
                .sendPriceProposal(
                  lineItemId: lineItemId,
                  proposedPrice: price,
                  skuName: lineItem.skuName,
                );
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(strings.proposalSentConfirmation)),
            );
          },
        );
      },
    );
  }
}

/// Bottom sheet for selecting a line item and entering a proposed price.
class _PriceProposalSheet extends StatefulWidget {
  const _PriceProposalSheet({
    required this.lineItems,
    required this.strings,
    required this.onSend,
  });

  final List<LineItem> lineItems;
  final AppStrings strings;
  final void Function(String lineItemId, int price) onSend;

  @override
  State<_PriceProposalSheet> createState() => _PriceProposalSheetState();
}

class _PriceProposalSheetState extends State<_PriceProposalSheet> {
  String? _selectedLineItemId;
  final _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // CR #3: rebuild on text changes so _canSend updates the button state.
    _priceController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: YugmaSpacing.s4,
        right: YugmaSpacing.s4,
        top: YugmaSpacing.s4,
        bottom: MediaQuery.of(context).viewInsets.bottom + YugmaSpacing.s4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // "Which item?" prompt
          Text(
            widget.strings.proposalSelectItemPrompt,
            style: TextStyle(
              fontFamily: YugmaFonts.devaBody,
              fontSize: YugmaTypeScale.bodyLarge,
              fontWeight: FontWeight.w600,
              color: YugmaColors.textPrimary,
            ),
          ),
          const SizedBox(height: YugmaSpacing.s3),
          // Line item selection
          ...widget.lineItems.map((item) {
            final isSelected = _selectedLineItemId == item.lineItemId;
            return Padding(
              padding: const EdgeInsets.only(bottom: YugmaSpacing.s2),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedLineItemId = item.lineItemId;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(YugmaSpacing.s3),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? YugmaColors.primary.withValues(alpha: 0.08)
                        : YugmaColors.surface,
                    borderRadius: BorderRadius.circular(YugmaRadius.md),
                    border: Border.all(
                      color: isSelected
                          ? YugmaColors.primary
                          : YugmaColors.divider,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.skuName,
                          style: TextStyle(
                            fontFamily: YugmaFonts.devaBody,
                            fontSize: YugmaTypeScale.body,
                            color: YugmaColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        'â‚¹${item.unitPriceInr}',
                        style: TextStyle(
                          fontFamily: YugmaFonts.mono,
                          fontSize: YugmaTypeScale.caption,
                          color: YugmaColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: YugmaSpacing.s3),
          // Price input
          Text(
            widget.strings.proposalPriceInputLabel,
            style: TextStyle(
              fontFamily: YugmaFonts.devaBody,
              fontSize: YugmaTypeScale.body,
              color: YugmaColors.textSecondary,
            ),
          ),
          const SizedBox(height: YugmaSpacing.s2),
          TextField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontFamily: YugmaFonts.mono,
              fontSize: YugmaTypeScale.bodyLarge,
            ),
            decoration: InputDecoration(
              prefixText: 'â‚¹ ',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(YugmaRadius.md),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(YugmaRadius.md),
                borderSide: BorderSide(color: YugmaColors.primary, width: 2),
              ),

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"class ShopkeeperChatController\\|sendText\\|sendPriceProposal\" apps/shopkeeper_app/lib/features/chat" in C:\Alok\Business Projects\Almira-Project
 succeeded in 411ms:
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:59:class ShopkeeperChatController
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:108:  Future<void> sendText(String text) async {
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:167:      _log.warning('sendText failed: $e');
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:172:  Future<void> sendPriceProposal({
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart:238:      _log.warning('sendPriceProposal failed: $e');
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:101:                        .sendText(text);
apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart:311:                .sendPriceProposal(

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart | Select-Object -Index (0..280)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 461ms:
// =============================================================================
// ShopkeeperChatController â€” Riverpod controller for shopkeeper-side chat.
//
// Per S4.8:
//   AC #1: Chat screen with text input + voice note button (voice deferred)
//   AC #2: Text messages sent as authorRole: "bhaiya" (or beta/munshi)
//   AC #4: Price proposal sending for a specific line item
//
// Per Standing Rule 11:
//   - ChatThread writes via ChatThreadOperatorPatch ONLY
//   - Message documents written directly (immutable after create per SAD Â§6)
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';
import 'package:logging/logging.dart';

import 'package:shopkeeper_app/features/auth/role_gate.dart';
import 'package:shopkeeper_app/main.dart';

/// State for the shopkeeper chat screen.
class ShopkeeperChatState {
  const ShopkeeperChatState({
    required this.messages,
    required this.pendingMessageIds,
    this.isLoadingOlder = false,
    this.hasOlderMessages = true,
  });

  final List<Message> messages;
  final Set<String> pendingMessageIds;
  final bool isLoadingOlder;
  final bool hasOlderMessages;

  ShopkeeperChatState copyWith({
    List<Message>? messages,
    Set<String>? pendingMessageIds,
    bool? isLoadingOlder,
    bool? hasOlderMessages,
  }) {
    return ShopkeeperChatState(
      messages: messages ?? this.messages,
      pendingMessageIds: pendingMessageIds ?? this.pendingMessageIds,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
      hasOlderMessages: hasOlderMessages ?? this.hasOlderMessages,
    );
  }
}

/// Family provider â€” one controller per projectId.
final shopkeeperChatControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ShopkeeperChatController, ShopkeeperChatState, String>(
  ShopkeeperChatController.new,
);

class ShopkeeperChatController
    extends AutoDisposeFamilyAsyncNotifier<ShopkeeperChatState, String> {
  static final Logger _log = Logger('ShopkeeperChatController');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _messagesSub;

  String get _projectId => arg;

  /// Map operator role to message author role.
  /// Falls back to bhaiya if operator data is unavailable (defensive).
  MessageAuthorRole get _authorRole {
    final op = ref.read(currentOperatorProvider);
    if (op == null) return MessageAuthorRole.bhaiya;
    return switch (op.role) {
      OperatorRole.bhaiya => MessageAuthorRole.bhaiya,
      OperatorRole.beta => MessageAuthorRole.beta,
      OperatorRole.munshi => MessageAuthorRole.munshi,
    };
  }

  /// String representation for Firestore document writes.
  String get _authorRoleString {
    final op = ref.read(currentOperatorProvider);
    if (op == null) return 'bhaiya';
    return op.role.name; // 'bhaiya', 'beta', 'munshi' â€” matches @JsonValue
  }

  @override
  Future<ShopkeeperChatState> build(String arg) async {
    ref.onDispose(() {
      _messagesSub?.cancel();
    });

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;

    // Start real-time listener.
    _startMessageListener(firestore, shopId);

    // Fetch initial messages.
    final messages = await _fetchMessages(firestore, shopId);

    return ShopkeeperChatState(
      messages: messages,
      pendingMessageIds: const {},
      hasOlderMessages: messages.length >= 20,
    );
  }

  /// Send a text message as shopkeeper (bhaiya role).
  Future<void> sendText(String text) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final user = authProvider.currentUser;
    if (user == null) return;

    final messageId = firestore.collection('_').doc().id;
    final now = DateTime.now();

    // Optimistic message.
    final optimistic = Message(
      messageId: messageId,
      shopId: shopId,
      threadId: _projectId,
      projectId: _projectId,
      authorUid: user.uid,
      authorRole: _authorRole,
      type: MessageType.text,
      sentAt: now,
      textBody: text,
    );

    state = AsyncData(current.copyWith(
      messages: [...current.messages, optimistic],
      pendingMessageIds: {...current.pendingMessageIds, messageId},
    ));

    try {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('chatThreads')
          .doc(_projectId)
          .collection('messages')
          .doc(messageId)
          .set({
        'messageId': messageId,
        'shopId': shopId,
        'threadId': _projectId,
        'projectId': _projectId,
        'authorUid': user.uid,
        'authorRole': _authorRoleString,
        'type': 'text',
        'sentAt': FieldValue.serverTimestamp(),
        'textBody': text,
        'readByUids': <String>[],
      });

      final updated = state.valueOrNull;
      if (updated != null) {
        final newPending = Set<String>.from(updated.pendingMessageIds)
          ..remove(messageId);
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
      }
    } catch (e) {
      _log.warning('sendText failed: $e');
    }
  }

  /// Send a price proposal for a specific line item (C3.3 AC #2 + S4.8 AC #4).
  Future<void> sendPriceProposal({
    required String lineItemId,
    required int proposedPrice,
    required String skuName,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final shopId = ref.read(shopIdProviderProvider).shopId;
    final firestore = FirebaseFirestore.instance;
    final authProvider = ref.read(shopkeeperAuthProviderInstance);
    final user = authProvider.currentUser;
    if (user == null) return;

    final messageId = firestore.collection('_').doc().id;
    final now = DateTime.now();

    final optimistic = Message(
      messageId: messageId,
      shopId: shopId,
      threadId: _projectId,
      projectId: _projectId,
      authorUid: user.uid,
      authorRole: _authorRole,
      type: MessageType.priceProposal,
      sentAt: now,
      proposedPrice: proposedPrice,
      lineItemId: lineItemId,
    );

    state = AsyncData(current.copyWith(
      messages: [...current.messages, optimistic],
      pendingMessageIds: {...current.pendingMessageIds, messageId},
    ));

    try {
      await firestore
          .collection('shops')
          .doc(shopId)
          .collection('chatThreads')
          .doc(_projectId)
          .collection('messages')
          .doc(messageId)
          .set({
        'messageId': messageId,
        'shopId': shopId,
        'threadId': _projectId,
        'projectId': _projectId,
        'authorUid': user.uid,
        'authorRole': _authorRoleString,
        'type': 'price_proposal',
        'sentAt': FieldValue.serverTimestamp(),
        'proposedPrice': proposedPrice,
        'lineItemId': lineItemId,
        'readByUids': <String>[],
      });

      final updated = state.valueOrNull;
      if (updated != null) {
        final newPending = Set<String>.from(updated.pendingMessageIds)
          ..remove(messageId);
        state = AsyncData(updated.copyWith(pendingMessageIds: newPending));
      }
      _log.info(
          'price proposal sent: lineItem=$lineItemId price=$proposedPrice');
    } catch (e) {
      _log.warning('sendPriceProposal failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<List<Message>> _fetchMessages(
    FirebaseFirestore firestore,
    String shopId,
  ) async {
    final snap = await firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt', descending: true)
        .limit(20)
        .get();

    return snap.docs.map((doc) {
      final raw = doc.data();
      return Message.fromJson(<String, dynamic>{
        ...raw,
        'messageId': doc.id,
        'sentAt': _normalizeTimestamp(raw['sentAt']),
      });
    }).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  /// CR #1: normalize Firestore Timestamp â†’ ISO8601 for Freezed.
  static Object? _normalizeTimestamp(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate().toIso8601String();
    if (value is DateTime) return value.toIso8601String();
    return value;
  }

  void _startMessageListener(
    FirebaseFirestore firestore,
    String shopId,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart | Select-Object -Index (280..420)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 444ms:
    String shopId,
  ) {
    _messagesSub?.cancel();
    _messagesSub = firestore
        .collection('shops')
        .doc(shopId)
        .collection('chatThreads')
        .doc(_projectId)
        .collection('messages')
        .orderBy('sentAt')
        .limitToLast(20)
        .snapshots()
        .listen((snap) {
      final messages = snap.docs.map((doc) {
        final raw = doc.data();
        return Message.fromJson(<String, dynamic>{
          ...raw,
          'messageId': doc.id,
          'sentAt': _normalizeTimestamp(raw['sentAt']),
        });
      }).toList();

      final current = state.valueOrNull;
      if (current == null) return;

      final confirmedIds = messages.map((m) => m.messageId).toSet();
      final newPending = current.pendingMessageIds
          .where((id) => !confirmedIds.contains(id))
          .toSet();
      final pendingMessages = current.messages
          .where((m) => newPending.contains(m.messageId))
          .toList();

      state = AsyncData(current.copyWith(
        messages: [...messages, ...pendingMessages],
        pendingMessageIds: newPending,
      ));
    });
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path functions/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 393ms:
{
  "name": "yugma-dukaan-functions",
  "version": "0.1.0",
  "description": "Yugma Dukaan Cloud Functions â€” TypeScript on Node 22 LTS. Per SAD v1.0.4 Â§7 inventory (8 functions total).",
  "private": true,
  "main": "lib/index.js",
  "engines": {
    "node": "22"
  },
  "scripts": {
    "lint": "eslint --ext .ts src test",
    "build": "tsc",
    "build:watch": "tsc --watch",
    "serve": "npm run build && firebase emulators:start --only functions",
    "shell": "npm run build && firebase functions:shell",
    "start": "npm run shell",
    "deploy": "firebase deploy --only functions",
    "logs": "firebase functions:log",
    "test": "jest"
  },
  "dependencies": {
    "firebase-admin": "^12.6.0",
    "firebase-functions": "^6.1.0"
  },
  "devDependencies": {
    "@eslint/js": "^9.39.4",
    "@types/jest": "^29.5.12",
    "@types/node": "^22.7.4",
    "@typescript-eslint/eslint-plugin": "^8.8.0",
    "@typescript-eslint/parser": "^8.8.0",
    "eslint": "^9.11.1",
    "eslint-plugin-import": "^2.30.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.2.5",
    "typescript": "^5.6.2"
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-ChildItem -Path functions | Format-Table Name; Get-ChildItem -Path functions -Filter "*jest*" -Force; Get-Content -Path functions/tsconfig.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 492ms:

Name              
----              
lib               
node_modules      
src               
test              
.gitignore        
eslint.config.js  
jest.config.js    
package-lock.json 
package.json      
tsconfig.json     
tsconfig.test.json




    Directory: C:\Alok\Business Projects\Almira-Project\functions


Mode          LastWriteTime Length Name          
----          ------------- ------ ----          
-a----  4/11/2026   9:10 PM    352 jest.config.js
{
  "compilerOptions": {
    "target": "es2022",
    "module": "commonjs",
    "moduleResolution": "node",
    "lib": ["es2022"],
    "outDir": "lib",
    "rootDir": "src",
    "strict": true,
    "noImplicitAny": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "esModuleInterop": true,
    "forceConsistentCasingInFileNames": true,
    "skipLibCheck": true,
    "resolveJsonModule": true,
    "sourceMap": true,
    "declaration": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "lib", "test"]
}



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path functions/jest.config.js; Get-Content -Path functions/tsconfig.test.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 405ms:
/** @type {import('jest').Config} */
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/test'],
  testMatch: ['**/*.test.ts'],
  transform: {
    '^.+\\.ts$': ['ts-jest', { tsconfig: 'tsconfig.test.json' }],
  },
  collectCoverageFrom: ['src/**/*.ts'],
  coveragePathIgnorePatterns: ['/node_modules/', '/lib/'],
};
{
  "extends": "./tsconfig.json",
  "compilerOptions": {
    "rootDir": ".",
    "noUnusedLocals": false,
    "noUnusedParameters": false
  },
  "include": ["src/**/*", "test/**/*"]
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm test -- --runInBand' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 2352ms:

> yugma-dukaan-functions@0.1.0 test
> jest --runInBand

PASS test/update_message_preview.test.ts
PASS test/hmac_join_token.test.ts
PASS test/provision_new_shop.test.ts
PASS test/join_decision_circle.test.ts
PASS test/phone_auth_quota_monitor.test.ts
PASS test/kill_switch.test.ts
PASS test/trigger_marketing_rebuild.test.ts
PASS test/aggregate_cost_attribution.test.ts

Test Suites: 8 passed, 8 total
Tests:       86 passed, 86 total
Snapshots:   0 total
Time:        1.276 s, estimated 2 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run build' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1690ms:

> yugma-dukaan-functions@0.1.0 build
> tsc


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 -- functions/test/update_message_preview.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 400ms:
diff --git a/functions/test/update_message_preview.test.ts b/functions/test/update_message_preview.test.ts
new file mode 100644
index 0000000..af683d2
--- /dev/null
+++ b/functions/test/update_message_preview.test.ts
@@ -0,0 +1,508 @@
+// =============================================================================
+// updateMessagePreview tests — Phase 7 chat preview CF migration.
+//
+// Coverage (9 tests, no idempotency claim — see CF doc comment):
+//   1. text + customer    → preview written; unreadCountForShopkeeper += 1
+//   2. text + bhaiya      → preview written; unreadCountForCustomer += 1
+//   3. text + munshi      → same as bhaiya
+//   4. text + beta        → same as bhaiya
+//   5. voice_note         → preview is '🎤 आवाज़ नोट'
+//   6. system             → preview is first 80 chars of textBody
+//   7. price_proposal     → preview is 'मूल्य प्रस्ताव: ₹{price}'
+//   8. cross-tenant       → writes target shops/{eventShopId}, not other shops
+//   9. unknown authorRole → preview written; unread NOT incremented (warn)
+//
+// NOTE: at-least-once delivery is NOT tested as idempotent. The CF
+// explicitly accepts best-effort behavior for unread counters; real
+// idempotency is queued for Phase 9+. See update_message_preview.ts
+// doc comment.
+// =============================================================================
+
+/* eslint-disable @typescript-eslint/no-explicit-any */
+
+// ---- Mocks (must come before importing the CF) ----
+
+const mockBatchSet = jest.fn();
+const mockBatchUpdate = jest.fn();
+const mockBatchCommit = jest.fn().mockResolvedValue(undefined);
+const mockBatch = jest.fn(() => ({
+  set: mockBatchSet,
+  update: mockBatchUpdate,
+  commit: mockBatchCommit,
+}));
+
+interface DocRef {
+  _path: string;
+  get: () => Promise<{
+    exists: boolean;
+    data: () => Record<string, unknown> | undefined;
+  }>;
+}
+
+// Test-controlled doc shapes. Each test sets these before invoking
+// handleMessageCreate to control:
+//   - thread existence + customerUid (trusted unread routing — Codex r2 #1)
+//   - project existence + customerUid (cross-customer ownership check —
+//     Codex r4 #1)
+let mockThreadDoc: {
+  exists: boolean;
+  data?: Record<string, unknown>;
+} = {
+  exists: true,
+  data: { customerUid: 'cust-default' },
+};
+let mockProjectDoc: {
+  exists: boolean;
+  data?: Record<string, unknown>;
+} = {
+  exists: true,
+  data: { customerUid: 'cust-default' },
+};
+
+function makeDocRef(path: string): DocRef {
+  return {
+    _path: path,
+    get: async () => {
+      if (path.includes('/chatThreads/')) {
+        return {
+          exists: mockThreadDoc.exists,
+          data: () => mockThreadDoc.data,
+        };
+      }
+      if (path.includes('/projects/')) {
+        return {
+          exists: mockProjectDoc.exists,
+          data: () => mockProjectDoc.data,
+        };
+      }
+      // Other doc reads are not exercised by the current CF, but return a
+      // benign default so any future read-path additions don't silently throw.
+      return { exists: true, data: () => ({}) };
+    },
+  };
+}
+
+function makeShopRef(shopId: string): {
+  collection: (sub: string) => { doc: (id: string) => DocRef };
+} {
+  return {
+    collection: (sub: string) => ({
+      doc: (id: string) => makeDocRef(`shops/${shopId}/${sub}/${id}`),
+    }),
+  };
+}
+
+const mockFirestore = jest.fn(() => ({
+  collection: (name: string) => {
+    if (name !== 'shops') {
+      throw new Error(`Unexpected top-level collection: ${name}`);
+    }
+    return {
+      doc: (shopId: string) => makeShopRef(shopId),
+    };
+  },
+  batch: mockBatch,
+}));
+
+const SERVER_TS_SENTINEL = Symbol('server-ts');
+const incrementSpy = jest.fn((n: number) => ({ _increment: n }));
+
+jest.mock('firebase-admin', () => ({
+  firestore: Object.assign(
+    () => mockFirestore(),
+    {
+      FieldValue: {
+        serverTimestamp: () => SERVER_TS_SENTINEL,
+        increment: (n: number) => incrementSpy(n),
+      },
+    },
+  ),
+  initializeApp: jest.fn(),
+}));
+
+jest.mock('firebase-functions/v2', () => ({
+  logger: {
+    info: jest.fn(),
+    warn: jest.fn(),
+    error: jest.fn(),
+  },
+}));
+
+// onDocumentCreated is invoked at module load to wrap the handler. Stub it
+// so we can extract the handler that update_message_preview.ts passes in,
+// without actually subscribing to Firestore events.
+jest.mock('firebase-functions/v2/firestore', () => ({
+  onDocumentCreated: (_options: unknown, handler: unknown) => handler,
+}));
+
+// ---- Imports (after mocks are wired) ----
+
+import {
+  derivePreview,
+  handleMessageCreate,
+} from '../src/update_message_preview';
+
+// Helper: build a fake event with the shape the handler reads.
+function makeEvent(opts: {
+  shopId?: string;
+  threadId?: string;
+  messageId?: string;
+  data: Record<string, unknown>;
+}): any {
+  return {
+    data: { data: () => opts.data },
+    params: {
+      shopId: opts.shopId ?? 'shop_1',
+      threadId: opts.threadId ?? 't-1',
+      messageId: opts.messageId ?? 'm-1',
+    },
+  };
+}
+
+// Helper: scan mockBatchUpdate (and mockBatchSet for legacy) calls for a
+// write to a specific path. Returns the update map argument, or undefined
+// if no such write happened. Phase 7a r1 (Codex r1 #1) switched the CF
+// from batch.set+merge to batch.update; this helper looks at both so the
+// helper survives any future tweaks.
+function findWrite(path: string): Record<string, unknown> | undefined {
+  for (const call of mockBatchUpdate.mock.calls) {
+    const ref = call[0] as DocRef;
+    if (ref._path === path) {
+      return call[1] as Record<string, unknown>;
+    }
+  }
+  for (const call of mockBatchSet.mock.calls) {
+    const ref = call[0] as DocRef;
+    if (ref._path === path) {
+      return call[1] as Record<string, unknown>;
+    }
+  }
+  return undefined;
+}
+
+beforeEach(() => {
+  mockBatchSet.mockClear();
+  mockBatchUpdate.mockClear();
+  mockBatchCommit.mockClear();
+  mockBatchCommit.mockResolvedValue(undefined);
+  mockBatch.mockClear();
+  mockFirestore.mockClear();
+  incrementSpy.mockClear();
+  // Default: thread + project both exist, customerUid 'alice' on both
+  // (matching, so ownership check passes). Tests override per scenario.
+  mockThreadDoc = {
+    exists: true,
+    data: { customerUid: 'alice' },
+  };
+  mockProjectDoc = {
+    exists: true,
+    data: { customerUid: 'alice' },
+  };
+});
+
+describe('updateMessagePreview — derivePreview pure helper', () => {
+  test('text type returns first 80 chars; longer text gets ellipsis', () => {
+    expect(derivePreview({ type: 'text', textBody: 'hello' })).toBe('hello');
+    const long = 'a'.repeat(120);
+    const out = derivePreview({ type: 'text', textBody: long });
+    expect(out.length).toBe(81); // 80 + ellipsis
+    expect(out.endsWith('…')).toBe(true);
+  });
+
+  test('voice_note returns the canonical Hindi label', () => {
+    expect(derivePreview({ type: 'voice_note' })).toBe('🎤 आवाज़ नोट');
+  });
+
+  test('price_proposal formats price with INR locale', () => {
+    expect(
+      derivePreview({ type: 'price_proposal', proposedPrice: 25000 }),
+    ).toBe('मूल्य प्रस्ताव: ₹25,000');
+  });
+
+  test('price_proposal without proposedPrice returns the bare label', () => {
+    expect(derivePreview({ type: 'price_proposal' })).toBe('मूल्य प्रस्ताव');
+  });
+
+  test('system type uses textBody like text type', () => {
+    expect(derivePreview({ type: 'system', textBody: 'Order confirmed' }))
+      .toBe('Order confirmed');
+  });
+
+  test('empty text falls back to default Hindi placeholder', () => {
+    expect(derivePreview({ type: 'text', textBody: '' })).toBe('नया संदेश');
+    expect(derivePreview({ type: 'text' })).toBe('नया संदेश');
+  });
+
+  test('r5 (Codex r5 #1) — non-string textBody falls back to placeholder, never crashes', () => {
+    // Message docs are client-created; the create rule does not validate
+    // textBody's type. A malformed write that sets textBody to a map or
+    // number must NOT crash substring nor write a non-string into the
+    // project preview. After r5 the helper guards typeof.
+    expect(
+      derivePreview({ type: 'text', textBody: { length: 200 } as unknown }),
+    ).toBe('नया संदेश');
+    expect(
+      derivePreview({ type: 'text', textBody: 12345 as unknown as string }),
+    ).toBe('नया संदेश');
+  });
+
+  test('r5 (Codex r5 #1) — non-number proposedPrice falls back to bare label', () => {
+    expect(
+      derivePreview({
+        type: 'price_proposal',
+        proposedPrice: 'NaN' as unknown as number,
+      }),
+    ).toBe('मूल्य प्रस्ताव');
+    // NaN itself is technically a number but not finite; should also fall back.
+    expect(
+      derivePreview({ type: 'price_proposal', proposedPrice: Number.NaN }),
+    ).toBe('मूल्य प्रस्ताव');
+  });
+
+  test('r5 (Codex r5 #1) — non-string type defaults to text branch', () => {
+    // type might be missing or a non-string. Falls through to the
+    // text/system default branch and uses textBody if present.
+    expect(
+      derivePreview({ type: 42 as unknown as string, textBody: 'hello' }),
+    ).toBe('hello');
+  });
+});
+
+describe('updateMessagePreview — handleMessageCreate', () => {
+  test('customer message (authorUid == thread.customerUid) → unreadCountForShopkeeper += 1', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'text',
+          textBody: 'kab tak ready ho jayega?',
+          authorUid: 'alice', // matches thread.customerUid
+          authorRole: 'customer',
+        },
+      }),
+    );
+
+    expect(mockBatchCommit).toHaveBeenCalledTimes(1);
+
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite).toBeDefined();
+    expect(projectWrite!.lastMessagePreview).toBe('kab tak ready ho jayega?');
+
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite).toBeDefined();
+    expect(threadWrite!.lastMessagePreview).toBe('kab tak ready ho jayega?');
+    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
+    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
+    expect(incrementSpy).toHaveBeenCalledTimes(1);
+  });
+
+  test('operator message (authorUid != thread.customerUid) → unreadCountForCustomer += 1', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'text',
+          textBody: 'aap kal aa jaaiye',
+          authorUid: 'op-shop_1-owner', // operator, not the thread's customer
+          authorRole: 'bhaiya',
+        },
+      }),
+    );
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite!.unreadCountForCustomer).toEqual({ _increment: 1 });
+    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
+  });
+
+  test('r2 (Codex r2 #1) — price-acceptance flow with authorRole="system" but customer authorUid → routed to shopkeeper unread', async () => {
+    // The price-acceptance flow legitimately writes authorRole='system'
+    // with the customer's authorUid. The pre-r2 form (authorRole-based
+    // routing) would have skipped the unread increment because 'system'
+    // is not in {customer,bhaiya,beta,munshi}. After r2 the trust-bound
+    // authorUid+customerUid comparison correctly routes to shopkeeper.
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'price_proposal',
+          proposedPrice: 22000,
+          authorUid: 'alice', // customer
+          authorRole: 'system', // legitimately written by price-acceptance flow
+        },
+      }),
+    );
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite!.unreadCountForShopkeeper).toEqual({ _increment: 1 });
+    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
+  });
+
+  test('voice_note preview is the canonical Hindi label', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'voice_note',
+          authorUid: 'op-shop_1-owner',
+          voiceUrl: 'gs://...',
+        },
+      }),
+    );
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('🎤 आवाज़ नोट');
+  });
+
+  test('system message preview falls back to textBody', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'system',
+          textBody: 'Order locked',
+          authorUid: 'op-shop_1-owner',
+        },
+      }),
+    );
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('Order locked');
+  });
+
+  test('price_proposal preview formats with INR locale', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: {
+          type: 'price_proposal',
+          proposedPrice: 18500,
+          authorUid: 'op-shop_1-owner',
+        },
+      }),
+    );
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('मूल्य प्रस्ताव: ₹18,500');
+  });
+
+  test('cross-tenant safety: writes target the event shopId, not other shops', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        shopId: 'shop_0',
+        threadId: 't-99',
+        data: { type: 'text', textBody: 'hi', authorUid: 'alice' },
+      }),
+    );
+    expect(findWrite('shops/shop_0/projects/t-99')).toBeDefined();
+    expect(findWrite('shops/shop_0/chatThreads/t-99')).toBeDefined();
+    expect(findWrite('shops/shop_1/projects/t-99')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-99')).toBeUndefined();
+  });
+
+  test('r3 (Codex r3 #1) — chatThread parent missing → project preview still updated, thread write skipped, warn logged', async () => {
+    // Pre-r3 the CF returned early when the thread was missing, dropping
+    // the project preview update too. The result was that the first
+    // operator message would not appear in the project list until the
+    // customer opened the chat (which creates the thread). r3 keeps the
+    // project update flowing and only skips the thread write.
+    mockThreadDoc = { exists: false };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'first message', authorUid: 'op-1' },
+      }),
+    );
+    // Project preview is written.
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite).toBeDefined();
+    expect(projectWrite!.lastMessagePreview).toBe('first message');
+    // Thread write is skipped entirely.
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    // Batch.commit still runs (with just the project write).
+    expect(mockBatchCommit).toHaveBeenCalledTimes(1);
+  });
+
+  test('r1 — project doc missing (thread exists) → batch.commit rejects, function swallows NOT_FOUND', async () => {
+    // Even with the chatThread present, the project doc could be absent
+    // (rare but possible if a race deletes it). The batch.update on
+    // projectRef rejects with NOT_FOUND; the CF catches and logs warn.
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    const notFoundErr = Object.assign(
+      new Error('5 NOT_FOUND: No document to update'),
+      { code: 5 },
+    );
+    mockBatchCommit.mockRejectedValueOnce(notFoundErr);
+
+    await expect(
+      handleMessageCreate(
+        makeEvent({
+          data: { type: 'text', textBody: 'orphan', authorUid: 'alice' },
+        }),
+      ),
+    ).resolves.toBeUndefined();
+    expect(mockBatchCommit).toHaveBeenCalledTimes(1);
+  });
+
+  test('missing authorUid → preview written, no unread increment, warn logged', async () => {
+    mockThreadDoc = { exists: true, data: { customerUid: 'alice' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'mystery' /* no authorUid */ },
+      }),
+    );
+    // Preview still written on both docs.
+    const projectWrite = findWrite('shops/shop_1/projects/t-1');
+    expect(projectWrite!.lastMessagePreview).toBe('mystery');
+    const threadWrite = findWrite('shops/shop_1/chatThreads/t-1');
+    expect(threadWrite!.lastMessagePreview).toBe('mystery');
+    // Neither unread counter incremented.
+    expect(threadWrite!.unreadCountForShopkeeper).toBeUndefined();
+    expect(threadWrite!.unreadCountForCustomer).toBeUndefined();
+    expect(incrementSpy).not.toHaveBeenCalled();
+  });
+
+  test('r4 (Codex r4 #1) — project parent missing → skip entirely (cannot verify ownership)', async () => {
+    // Without a project doc, neither preview write nor ownership check
+    // is meaningful. The CF returns early.
+    mockProjectDoc = { exists: false };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'orphan', authorUid: 'alice' },
+      }),
+    );
+    // No project or thread write because we returned before queuing batch.
+    expect(findWrite('shops/shop_1/projects/t-1')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    expect(mockBatchCommit).not.toHaveBeenCalled();
+  });
+
+  test('r4 (Codex r4 #1) — thread.customerUid != project.customerUid → refuse to update (cross-customer spoof attempt)', async () => {
+    // The chatThread create rule only checks `customerUid == auth.uid`,
+    // not that threadId resolves to a project owned by that customer. A
+    // malicious customer 'mallory' could create chatThreads/{victimsProj},
+    // post a message, and trigger this CF to overwrite the victim's
+    // project preview. The CF defends by reading the project + thread
+    // and refusing to update when their customerUids disagree.
+    mockProjectDoc = { exists: true, data: { customerUid: 'alice' } };
+    mockThreadDoc = { exists: true, data: { customerUid: 'mallory' } };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'spoof', authorUid: 'mallory' },
+      }),
+    );
+    expect(findWrite('shops/shop_1/projects/t-1')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    expect(mockBatchCommit).not.toHaveBeenCalled();
+  });
+
+  test('thread missing customerUid → ownership check refuses (project has customerUid, thread does not)', async () => {
+    // After r4 the CF rejects when thread.customerUid != project.customerUid.
+    // A thread without customerUid cannot be proven to belong to the
+    // project's owner, so the preview update is refused.
+    mockProjectDoc = { exists: true, data: { customerUid: 'alice' } };
+    mockThreadDoc = { exists: true, data: {} };
+    await handleMessageCreate(
+      makeEvent({
+        data: { type: 'text', textBody: 'data', authorUid: 'alice' },
+      }),
+    );
+    expect(findWrite('shops/shop_1/projects/t-1')).toBeUndefined();
+    expect(findWrite('shops/shop_1/chatThreads/t-1')).toBeUndefined();
+    expect(mockBatchCommit).not.toHaveBeenCalled();
+  });
+});
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 -- tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 385ms:
diff --git a/tools/src/cross_tenant_integrity.test.ts b/tools/src/cross_tenant_integrity.test.ts
index cc1a404..791de60 100644
--- a/tools/src/cross_tenant_integrity.test.ts
+++ b/tools/src/cross_tenant_integrity.test.ts
@@ -132,7 +132,9 @@ beforeEach(async () => {
           customerUid: `cust-${shopId}-uid`,
           participantUids: [`cust-${shopId}-uid`, `op-${shopId}-owner`],
           unreadCountForCustomer: 0,
-          unreadCountForOperator: 1,
+          // Phase 7a r3 (Codex r3 #2): canonical field is
+          // unreadCountForShopkeeper per chat_thread.dart:25.
+          unreadCountForShopkeeper: 1,
           lastMessagePreview: 'नमस्ते',
           createdAt: new Date(),
         });
@@ -1515,6 +1517,8 @@ describe('Cross-tenant integrity (rules.test)', () => {
     });
 
     test('chatThread update is frozen when shop is deactivating', async () => {
+      // Phase 7a r3 (Codex r3 #2): allowlist field is now
+      // unreadCountForShopkeeper (matches chat_thread.dart:25).
       await setShopLifecycle('shop_1', 'deactivating');
       const db = ctxAsShopOperator('shop_1').firestore();
       await assertFails(
@@ -1523,11 +1527,16 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .doc('shop_1')
           .collection('chatThreads')
           .doc('thread-p1')
-          .update({ unreadCountForOperator: 0 }),
+          .update({ unreadCountForShopkeeper: 0 }),
       );
     });
 
     test('chatThread update of allowed field succeeds (no false positive)', async () => {
+      // Phase 7a r3 (Codex r3 #2): operator can now reset
+      // unreadCountForShopkeeper (was unreadCountForOperator, a phantom
+      // field with no model attribute). Without this allowlist entry,
+      // the unread counter that the Phase 7a CF increments could only
+      // grow and never reset.
       const db = ctxAsShopOperator('shop_1').firestore();
       await assertSucceeds(
         db
@@ -1535,7 +1544,64 @@ describe('Cross-tenant integrity (rules.test)', () => {
           .doc('shop_1')
           .collection('chatThreads')
           .doc('thread-p1')
-          .update({ unreadCountForOperator: 0, updatedAt: new Date() }),
+          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
+      );
+    });
+
+    test('Phase 7a r4 (Codex r4 #2) — customer cannot write unreadCountForShopkeeper (operator-owned counter)', async () => {
+      // Pre-r4 the chatThread allowlist was shared by the
+      // `customerUid == auth.uid || isShopOperator` predicate, so the
+      // thread's customer could write the operator-owned shopkeeper
+      // counter — and after the CF starts incrementing it on customer
+      // messages, a malicious customer could clear or spoof their own
+      // shopkeeper unread badge.
+      const uid = 'cust-shop_1-uid';
+      const db = ctxAsCustomer('shop_1', uid).firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('chatThreads')
+          .doc('thread-p1')
+          .update({ unreadCountForShopkeeper: 0, updatedAt: new Date() }),
+      );
+    });
+
+    test('Phase 7a r4 (Codex r4 #2) — operator cannot write unreadCountForCustomer (customer-owned counter)', async () => {
+      // Symmetric guard: operators cannot write the customer-side
+      // counter. Customer self-resets via ChatThreadParticipantPatch
+      // (unreadCountForCustomer: 0) when they open the thread; operators
+      // bumping or clearing it would defeat that contract.
+      //
+      // Note: setting unreadCountForCustomer to a value DIFFERENT from
+      // the seed (which is 0) so the field actually appears in
+      // affectedKeys(). Setting it to the same value would not be an
+      // affected key and the rule would pass via the no-op path.
+      const db = ctxAsShopOperator('shop_1').firestore();
+      await assertFails(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('chatThreads')
+          .doc('thread-p1')
+          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
+      );
+    });
+
+    test('Phase 7a r4 (Codex r4 #2) — customer can write own unreadCountForCustomer (no false positive)', async () => {
+      // Lock in the customer-owned-counter branch of the split allowlist.
+      // Seed has unreadCountForCustomer: 0; setting to 5 ensures the field
+      // is actually in affectedKeys (otherwise the rule would pass via a
+      // no-op path that bypasses the allowlist comparison).
+      const uid = 'cust-shop_1-uid';
+      const db = ctxAsCustomer('shop_1', uid).firestore();
+      await assertSucceeds(
+        db
+          .collection('shops')
+          .doc('shop_1')
+          .collection('chatThreads')
+          .doc('thread-p1')
+          .update({ unreadCountForCustomer: 5, updatedAt: new Date() }),
       );
     });
   });
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git show 8f61b8424c37adede23add4cfe33df8c8bccddb4:firestore.rules | Select-String -Pattern \"allow update: if isSignedIn\\(\\)\" -Context 0,20 | Select-Object -First 1" in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:51:02.215238Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:

>         allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && (
                          !(request.resource.data.state in ['paid', 'closed'])
                          || request.resource.data.amountReceivedByShop
                               == request.resource.data.totalAmount
                        )
                        && (
                          // --- Customer updates ---
                          // Customer can update ONLY customer-partition fields.
                          // Field allowlist enforces the partition discipline at
                          // the security-rule layer, not just the Dart layer.
                          (resource.data.customerUid == request.auth.uid
                           && (
                             // Customer same-state writes — three sub-branches.
                             (request.resource.data.state == resource.data.state
                              && (
                                // (a) General metadata: allowed in any state.
                                //     customerVpa is NOT here — it travels with
                                //     the awaiting_verification UPI claim only.
                                request.resource.data.diff(resource.data).affectedKeys().hasOnly([



 exited 1 in 483ms:

>         allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && (
                          !(request.resource.data.state in ['paid', 'closed'])
                          || request.resource.data.amountReceivedByShop
                               == request.resource.data.totalAmount
                        )
                        && (
                          // --- Customer updates ---
                          // Customer can update ONLY customer-partition fields.
                          // Field allowlist enforces the partition discipline at
                          // the security-rule layer, not just the Dart layer.
                          (resource.data.customerUid == request.auth.uid
                           && (
                             // Customer same-state writes — three sub-branches.
                             (request.resource.data.state == resource.data.state
                              && (
                                // (a) General metadata: allowed in any state.
                                //     customerVpa is NOT here — it travels with
                                //     the awaiting_verification UPI claim only.
                                request.resource.data.diff(resource.data).affectedKeys().hasOnly([



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git show 8f61b8424c37adede23add4cfe33df8c8bccddb4:firestore.rules | Select-String -Pattern "match /chatThreads" -Context 0,80' in C:\Alok\Business Projects\Almira-Project
 succeeded in 468ms:

>       match /chatThreads/{threadId} {
          // Read: customer reads their own thread via customerUid match (works for
          // anonymous users who have no shopId claim); operators read all threads
          // in their shop via isShopOperator (which checks the shopId token claim).
          // WS5.1: replaced bare isSignedIn() — any signed-in user of shop B was
          // able to read shop A's threads before this fix.
          allow read: if isSignedIn()
                      && (resource.data.customerUid == request.auth.uid
                          || isShopOperator(shopId));
  
          // Create: thread owner must be the caller; cross-shop callers blocked.
          // callerShopMatchesOrUnset allows anonymous pre-OTP customers (no claim).
          allow create: if isSignedIn()
                        && shopIdMatches(shopId)
                        && shopIsWritable(shopId)
                        && request.resource.data.customerUid == request.auth.uid
                        && callerShopMatchesOrUnset(shopId);
  
          // Update: participants may update metadata fields only.
          // shopId/customerUid/threadId are ownership fields — not in allowlist.
          allow update: if isSignedIn()
                        && shopIsWritable(shopId)
                        && (resource.data.customerUid == request.auth.uid
                            || isShopOperator(shopId))
                        && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                             'unreadCountForCustomer', 'unreadCountForOperator',
                             'lastMessagePreview', 'lastMessageAt', 'updatedAt'
                           ]);
  
          allow delete: if false;
  
          // -----------------------------------------------------------------
          // /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
          // Per PRD P2.5, P2.6, P2.7 + SAD §6 immutability rule.
          // Messages are immutable after create — only readByUids can update.
          // -----------------------------------------------------------------
  
          match /messages/{messageId} {
            // Read: look up the parent thread's customerUid to allow the thread
            // owner (including anonymous users who have no shopId claim) and
            // shop operators. WS5.1: was bare isSignedIn() — now tenant-scoped.
            allow read: if isSignedIn()
                        && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                            || isShopOperator(shopId));
  
            // Create: only the thread's customerUid or a shop operator may post.
            // authorUid must match the caller. shopIsWritable prevents writes
            // into deactivated shops. The get() on the parent thread verifies
            // membership without a separate collection lookup.
            allow create: if isSignedIn()
                          && shopIsWritable(shopId)
                          && request.resource.data.authorUid == request.auth.uid
                          && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                              || isShopOperator(shopId));
  
            // Update: ONLY readByUids (read-tracking). Caller must be the thread
            // owner or a shop operator — same membership check as create.
            allow update: if isSignedIn()
                          && shopIsWritable(shopId)
                          && 
(get(/databases/$(database)/documents/shops/$(shopId)/chatThreads/$(threadId)).data.customerUid == request.auth.uid
                              || isShopOperator(shopId))
                          && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['readByUids']);
  
            // Messages are immutable — never delete.
            allow delete: if false;
          }
        }
  
        // ---------------------------------------------------------------------
        // /shops/{shopId}/customers/{customerId} — per PRD I6.2, SAD §4
        // Customer profile doc created during anonymous auth, upgraded on
        // phone verification. Stores isPhoneVerified, previousProjectIds, etc.
        // ---------------------------------------------------------------------
  
        match /customers/{customerId} {
          // Read: self (customer reads own doc) OR operator (for customer info
          // display in project detail, memory, etc.).
          allow read: if isSignedIn()
                      && (request.auth.uid == customerId
                          || isShopOperator(shopId));
  



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path functions/src/*.ts -Pattern "region:" | Select-Object -First 50' in C:\Alok\Business Projects\Almira-Project
 succeeded in 469ms:

functions\src\aggregate_cost_attribution.ts:49:    region: 'asia-south1',
functions\src\generate_wa_me_link.ts:48:    region: 'asia-south1',
functions\src\join_decision_circle.ts:49:    region: 'asia-south1',
functions\src\kill_switch.ts:103:    region: 'asia-south1',
functions\src\media_cost_monitor.ts:54:    region: 'asia-south1',
functions\src\multi_tenant_audit.ts:51:    region: 'asia-south1',
functions\src\phone_auth_quota_monitor.ts:45:    region: 'asia-south1',
functions\src\provision_new_shop.ts:41:    region: 'asia-south1',
functions\src\send_udhaar_reminder.ts:41:    region: 'asia-south1',
functions\src\shop_deactivation_sweep.ts:198:    region: 'asia-south1',
functions\src\trigger_marketing_rebuild.ts:61:    region: 'asia-south1',
functions\src\update_message_preview.ts:322:    region: 'asia-south1',



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (0..140)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
rules_version = '2';

// =============================================================================
// Yugma Dukaan â€” Firestore Security Rules
// Per-shop scoping enforced on every read and write.
// Cross-tenant integrity test (cross_tenant_integrity_test.dart) MUST pass
// against this file on every PR â€” see ADR-012, R9.
//
// Sprint 1 scope: shopId scoping foundation + udhaar forbidden-field guard.
// Per-collection rules expand as Sprints 2â€“6 ship the corresponding stories.
// =============================================================================

service cloud.firestore {
  match /databases/{database}/documents {

    // -------------------------------------------------------------------------
    // Helper functions
    // -------------------------------------------------------------------------

    function isSignedIn() {
      return request.auth != null;
    }

    function isAnonymous() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'anonymous';
    }

    function isPhoneVerified() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'phone';
    }

    function isGoogleSignedIn() {
      return isSignedIn() && request.auth.token.firebase.sign_in_provider == 'google.com';
    }

    // Phase 5B: defensive read of the shopId custom claim.
    //
    // Firestore rules `Map.foo` member-access THROWS when the key is absent
    // (per rules.Map docs); `Map.get('foo', default)` returns the default.
    // Anonymous customers (pre-OTP) genuinely have no shopId claim, and the
    // /projects create rule is documented as allowing them. Returning null
    // here keeps `callerShopMatchesOrUnset(shopId)` evaluating cleanly for
    // anonymous users instead of erroring and forcing the rule into deny.
    // No behavior change for authenticated callers (operator + phone-OTP).
    function callerShopId() {
      return request.auth.token.get('shopId', null);
    }

    function callerRole() {
      return request.auth.token.role;
    }

    // True when the caller's shopId claim matches the target shopId, OR the
    // caller is a customer (anonymous OR phone-verified) without a shopId
    // claim. Customers are the documented missing-claim path: only operators
    // (bhaiya/beta/munshi) receive a shopId custom claim â€” issued by
    // provisionNewShop / signupNewOperator. Customers â€” both anonymous
    // pre-OTP (PRD P2.1) and returning phone-verified â€” never get a claim;
    // they identify themselves via `customerUid == auth.uid` on the document
    // itself, enforced by the per-collection rules above this layer.
    //
    // Phase 5B r2 (Codex r1 #1): tightened from `callerShopId() == null` to
    // gate the null-claim branch on isAnonymous(), closing the cross-tenant
    // pollution path for non-anonymous-non-customer signed-in users.
    //
    // Phase 5B r4 (Codex r4 #1): widened to also allow isPhoneVerified()
    // without a claim. A returning customer who completed phone-OTP has
    // sign_in_provider='phone' but still no shopId claim (no auth-flow
    // code path issues one for customer UIDs); without this branch they
    // were blocked from creating new drafts, chat threads, and decision
    // circles. Google-signed callers without a shopId claim remain
    // rejected â€” operators must have their claim provisioned before they
    // reach a write rule.
    function callerShopMatchesOrUnset(shopId) {
      return callerShopId() == shopId
          || ((isAnonymous() || isPhoneVerified()) && callerShopId() == null);
    }

    function isShopMember(shopId) {
      return isSignedIn() && callerShopId() == shopId;
    }

    function isShopOperator(shopId) {
      return isShopMember(shopId) && isGoogleSignedIn() &&
        (callerRole() == 'bhaiya'
         || callerRole() == 'beta'
         || callerRole() == 'munshi');
    }

    // Phase 1.9 code review cleanup (Agent A finding #3, my pre-flag from
    // Phase 1.2 + 1.5): the operator role canonical vocabulary per SAD Â§5
    // + PRD + Brief is `bhaiya / beta / munshi`. Sprint 1.4 rules drifted
    // to `shopkeeper / son / munshi` â€” now aligned. The `signupNewOperator`
    // Cloud Function (ships Sprint 5+ per S4.2) must issue custom claims
    // with the same canonical names.

    function hasShopId(data) {
      return 'shopId' in data && data.shopId is string && data.shopId.size() > 0;
    }

    function shopIdMatches(shopId) {
      return hasShopId(request.resource.data)
          && request.resource.data.shopId == shopId;
    }

    // App Check enforcement: callable Cloud Functions enforce it via
    // `enforceAppCheck: true` in their onCall options (functions/src/
    // join_decision_circle.ts + generate_wa_me_link.ts). For Firestore +
    // Storage, App Check enforcement must be toggled on in the Firebase
    // Console (Project Settings â†’ App Check); the rule layer additionally
    // gates writes via the shopId token claim issued through auth flows.

    // -------------------------------------------------------------------------
    // Shop lifecycle write-freeze helper (SAD Â§6 v1.0.4 + ADR-013 + R16/DPDP)
    // -------------------------------------------------------------------------
    // Freezes ALL client writes as soon as shopLifecycle leaves "active".
    // Reads continue so customers/operators can access their data during the
    // DPDP retention window. Cloud Function 8 (shopDeactivationSweep) owns all
    // mutations while the shop is not active, including scoped deletion at
    // retention expiry. Every allow create/update/delete below AND-gates on
    // this helper per the non-optional I6.4 acceptance criterion.

    function shopIsWritable(shopId) {
      return exists(/databases/$(database)/documents/shops/$(shopId))
          && get(/databases/$(database)/documents/shops/$(shopId)).data.shopLifecycle == 'active';
    }

    // -------------------------------------------------------------------------
    // Role helpers (Phase 6 addition â€” aligned with SAD Â§6 naming)
    // -------------------------------------------------------------------------

    function isOperatorOf(shopId) {
      return isShopOperator(shopId);
    }

    function isCustomerOf(shopId) {
      return isShopMember(shopId)
          && (isAnonymous() || isPhoneVerified());
    }

    // Yugma Labs platform admin â€” issued only via Admin SDK to Yugma engineers.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path tools/package.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 401ms:
{
  "name": "yugma-dukaan-tools",
  "version": "0.1.0",
  "private": true,
  "description": "Yugma Dukaan dev tooling: synthetic shop_0 seeder, font subsetter, cost forecaster",
  "main": "dist/index.js",
  "scripts": {
    "build": "tsc",
    "seed:synthetic": "tsc && node dist/seed_synthetic_shop_0.js",
    "seed:flagship": "tsc && node dist/seed_flagship.js",
    "test:rules": "tsc && jest --config jest.config.js",
    "lint": "eslint src --ext .ts"
  },
  "dependencies": {
    "firebase-admin": "^12.5.0"
  },
  "devDependencies": {
    "@firebase/rules-unit-testing": "^4.0.1",
    "@types/jest": "^29.5.13",
    "@types/node": "^22.7.4",
    "firebase": "^11.0.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.2.5",
    "typescript": "^5.6.2"
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path functions/lib/update_message_preview.js | Select-Object -Index (0..80)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 438ms:
"use strict";
// =============================================================================
// updateMessagePreview â€” Phase 7 chat preview Cloud Function migration.
//
// Firestore-trigger CF on
//   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
// that:
//   1. Derives a message preview by message type (text / voice_note /
//      system / price_proposal).
//   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
//      and the chatThread doc in one batch.
//   3. Increments the recipient-side unread counter on the chatThread doc:
//        - authorRole == 'customer' â†’ unreadCountForShopkeeper += 1
//        - authorRole in {bhaiya, beta, munshi} â†’ unreadCountForCustomer += 1
//        - unknown / missing authorRole â†’ log warning, do not increment.
//
// **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
// at-least-once. The preview field writes are last-write-wins â€” safe to
// retry. The unread-count increment is NOT idempotent â€” a retry will
// double-increment. Phase 7 explicitly accepts this best-effort behavior
// because either side opening the chat thread resets the count via the
// existing ChatThreadParticipantPatch flow. Real idempotency (a
// processed-events marker doc + transactional create) is queued for
// Phase 9+.
//
// **Preview ordering caveat (Codex r1 #2 â€” accepted, queued for Phase 9+):**
// Under concurrent or retried events, an older message's CF can run AFTER
// a newer message's CF and overwrite the newer preview / lastMessageAt
// values. The plan accepts this best-effort behavior because it self-heals
// on the next message (the next CF call writes the actual newest preview).
// Real ordering guarantees require a transactional read of stored
// lastMessageAt + compare with message.sentAt before write â€” same Phase
// 9+ slice as the idempotency marker.
//
// **Parent existence (Codex r1 #1 â€” fixed):** uses batch.update (NOT
// batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
// fails with NOT_FOUND if the parent doc does not exist, which is caught
// and logged as a warn. Without this, set+merge would CREATE a malformed
// chatThread doc (preview/unread fields only, no customerUid / shopId /
// projectId), causing customer reads to be denied permanently.
//
// **Trusted unread routing (Codex r2 #1 â€” fixed):** the recipient-side
// unread field is derived by comparing the trust-bound authorUid (the
// message-create rule binds `request.resource.data.authorUid ==
// request.auth.uid` per firestore.rules:784) with the parent thread's
// `customerUid`. The previous form used the message's `authorRole` field,
// which is NOT securely bound by the message-create rule and which the
// price-acceptance flow legitimately writes as `'system'` with the
// customer's authorUid â€” both cases would have routed the unread to the
// wrong side. The new derivation is symmetric: authorUid == customerUid
// â†’ customer message â†’ shopkeeper unread; otherwise â†’ operator message
// â†’ customer unread.
//
// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
// packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier drafts
// of the rules included a phantom `unreadCountForOperator` field with no
// model attribute; cleanup of that residue is queued separately.
//
// Phase 7 deploy ordering (CRITICAL):
//   PR 7a: this CF + tests + index export (deploy + verify on staging)
//   PR 7b: remove the existing client-side write in
//          apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
//   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
//          allowlist in firestore.rules
// 7a â†’ 7b â†’ 7c. Each as its own PR with its own Codex review.
// =============================================================================
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path functions/lib/update_message_preview.js -Pattern \"require\\(\\\"firebase-functions/v2/firestore\\\"\" -Context 0,3" in C:\Alok\Business Projects\Almira-Project
2026-05-02T02:51:39.695278Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 0.5 seconds
Output:
Select-String : A positional parameter cannot be found that accepts argument 'firebase-functions/v2/firestore\'.
At line:2 char:1
+ Select-String -Path functions/lib/update_message_preview.js -Pattern  ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

 exited 1 in 510ms:
Select-String : A positional parameter cannot be found that accepts argument 'firebase-functions/v2/firestore\'.
At line:2 char:1
+ Select-String -Path functions/lib/update_message_preview.js -Pattern  ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (:) [Select-String], ParameterBindingException
    + FullyQualifiedErrorId : PositionalParameterNotFound,Microsoft.PowerShell.Commands.SelectStringCommand
 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path functions/lib/update_message_preview.js -Pattern 'firebase-functions/v2/firestore' -Context 0,3" in C:\Alok\Business Projects\Almira-Project
 succeeded in 424ms:

> functions\lib\update_message_preview.js:105:const firestore_1 = require("firebase-functions/v2/firestore");
  functions\lib\update_message_preview.js:106:const v2_1 = require("firebase-functions/v2");
  functions\lib\update_message_preview.js:107:const PREVIEW_MAX_CHARS = 80;
  functions\lib\update_message_preview.js:108:/// Pure helper — exposed for unit testing.



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "git grep -n \"unreadCountForShopkeeper\\|unreadCountForCustomer\" apps/shopkeeper_app apps/customer_app | Select-Object -First 200" in C:\Alok\Business Projects\Almira-Project
 succeeded in 465ms:
apps/customer_app/lib/features/chat/chat_controller.dart:15://   - Updates Project.lastMessagePreview + lastMessageAt + unreadCountForShopkeeper
apps/customer_app/lib/features/chat/chat_controller.dart:131:        'unreadCountForCustomer': 0,
apps/customer_app/lib/features/chat/chat_controller.dart:132:        'unreadCountForShopkeeper': 0,
apps/customer_app/lib/features/chat/chat_controller.dart:153:      const ChatThreadParticipantPatch(unreadCountForCustomer: 0),
apps/customer_app/lib/features/project/draft_controller.dart:287:      'unreadCountForCustomer': 0,
apps/customer_app/lib/features/project/draft_controller.dart:288:      'unreadCountForShopkeeper': 0,

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run test:rules -- --runInBand' in C:\Alok\Business Projects\Almira-Project\tools
2026-05-02T02:52:33.957636Z ERROR codex_core::tools::router: error=Exit code: 1
Wall time: 4.5 seconds
Total output lines: 4220
Output:

> yugma-dukaan-tools@0.1.0 test:rules
> tsc && jest --config jest.config.js --runInBand

FAIL src/cross_tenant_integrity.test.ts
  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/udhaarLedger (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/feedback (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/projects (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customers (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customer_memory (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/chatThreads (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/decision_circles (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/telemetry (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/today_tasks (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/operators (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/theme (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/featureFlags (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/inventory (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/voiceNotes (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0 doc (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot create a doc in shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot update shop_0/theme/current

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_mo…40911 tokens truncated…enant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r2 (Codex r2 #1) — operator revert leaving paymentMethod set is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #1) — operator cannot revert a cancelled project (terminal state)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with missing required field denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with auditId mismatch to path denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r4 (Codex r4 #1) — operator without yugmaAdmin claim CAN read audit row

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — audit row read by anonymous user is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 51 |[39m
     [90m 52 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 53 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 54 |[39m })[33m;[39m
     [90m 55 |[39m
     [90m 56 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_integrity.test.ts:53:17)

FAIL src/cross_tenant_storage.test.ts
  ● Storage rules — voice_notes › shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › customer (phone sign-in) cannot upload voice note (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload with wrong content type is rejected (must be audio/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › same-shop operator can upload valid voice note (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › shop_1 operator cannot upload branding to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › customer (phone sign-in) cannot upload branding (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload with wrong content type is rejected (must be image/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › same-shop operator can upload valid branding image (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › unauthenticated upload is rejected

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › path outside /shops/* is denied

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › branding read is public (marketing site path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 69 |[39m
     [90m 70 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 71 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 72 |[39m })[33m;[39m
     [90m 73 |[39m
     [90m 74 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_storage.test.ts:71:17)

Test Suites: 2 failed, 2 total
Tests:       199 failed, 199 total
Snapshots:   0 total
Time:        2.45 s, estimated 19 s
Ran all test suites.

 exited 1 in 4524ms:

> yugma-dukaan-tools@0.1.0 test:rules
> tsc && jest --config jest.config.js --runInBand

FAIL src/cross_tenant_integrity.test.ts
  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/udhaarLedger (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/feedback (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/projects (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customers (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/customer_memory (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/chatThreads (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/decision_circles (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/telemetry (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/today_tasks (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator cannot read /shops/shop_0/operators (private)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/theme (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/featureFlags (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/inventory (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/voiceNotes (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/curatedShortlists (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0/golden_hour_photos (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 reads › shop_1 operator CAN read /shops/shop_0 doc (public by design)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot create a doc in shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_0 writes › shop_1 operator cannot update shop_0/theme/current

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop_1 operator → shop_1 reads (must succeed) › shop_1 operator can read /shops/shop_1/theme/current

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: interest

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: interestRate

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: overdueFee

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: dueDate

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: lendingTerms

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: borrowerObligation

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: defaultStatus

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › rejects udhaar write containing forbidden field: collectionAttempt

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › udhaar ledger forbidden vocabulary (ADR-010) › allows udhaar write with only permitted fields

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › catch-all default deny › unknown top-level collection is denied for any user

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › catch-all default deny › unauthenticated user cannot read any shop

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=purge_scheduled rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=purged rejects operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=active allows operator writes to udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating rejects theme/current writes

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › shop lifecycle write-freeze (ADR-013) › shopLifecycle=deactivating still allows reads (DPDP retention window)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › udhaar forbidden-field write is rejected at rule layer even from authenticated operator (PRD I6.12 AC #6 + ADR-010)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › udhaar operator write with only allowed fields succeeds (no false positives)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › customer cannot write to udhaarLedger at all (ADR-010 shopkeeper-initiated only)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › partition discipline at rule layer (PRD I6.12 AC #5(b)/#6) › theme/current writes are operator-only (customer partition rejection)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close with matched Triple Zero succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close with mismatched amounts is REJECTED

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › operator close where mismatch is repaired in same write succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Triple Zero invariant at project close (§15.1.B) › non-close state transitions still allow transient mismatch

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › shop_1 operator cannot read shop_0 feedback (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › shop_1 operator can read own shop_1 feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer can create own customer_nps feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer cannot create shopkeeper_burnout_self_report (wrong role)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › customer cannot spoof authorUid as another user

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › feedback is immutable after create (no update)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › feedback collection (S4.17, SAD v1.0.4) › feedback is not deletable

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_1 operator cannot read /shops/shop_0/chatThreads (cross-tenant leak)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_1 operator can read /shops/shop_1/chatThreads (own shop — no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.1 — chatThreads cross-tenant isolation › shop_0 customer can read their own chatThread doc without shopId claim (anonymous path)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › shop_1 operator cannot read /shops/shop_0/decision_circles (cross-tenant leak)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.2 — decision_circles cross-tenant isolation › shop_1 operator can read /shops/shop_1/decision_circles (own shop — no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.3 — /system/* reads restricted to isYugmaAdmin › shop_1 operator cannot read /system/audit_results (bhaiya claim, not yugmaAdmin)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.3 — /system/* reads restricted to isYugmaAdmin › anonymous customer cannot read /system/audit_results

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.4 — multiTenantAudit missing-shopId detection › doc without shopId field is flagged by the fixed audit condition

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.4 — multiTenantAudit missing-shopId detection › old broken condition silently misses docs with no shopId field

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/projects

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/customers

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/customer_memory

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/chatThreads

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/decision_circles

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/telemetry

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/today_tasks

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_0/operators

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/udhaarLedger

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/feedback

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/projects

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/customers

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/customer_memory

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/chatThreads

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/decision_circles

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/telemetry

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/today_tasks

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator cannot read /shops/shop_1/operators

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › WS5.5 — 3-way isolation (shop_2 → shop_0 and shop_1) › shop_2 operator can read own /shops/shop_2 doc (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › shop_1 operator cannot create project under shop_0 (missing callerShopId check)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › operator cannot mutate shopId on own project (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › operator cannot mutate customerUid on own project (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects customerId mismatch

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects amountReceivedByShop != 0

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create accepts amountReceivedByShop == 0 (matches existing createDraft)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create rejects pre-set paidAt

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r2/r4 (Codex r1 #1, narrowed by r4) — Google-signed user without shopId claim cannot create project (operator pre-claim window)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r3 (Codex r2 #1) — anonymous user cannot create project when shop is deactivating

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r4 (Codex r3 #1) — anonymous user cannot commit own draft (Five Truths #2 OTP-at-commit gate)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B r5 (Codex r4 #1) — phone-verified customer WITHOUT shopId claim can create draft (returning customer flow)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — projects: cross-tenant create + ownership immutability › Phase 5B — project create succeeds with full ProjectRepo.createDraft body (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › shop_1 operator cannot create chatThread under shop_0 (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread create requires customerUid to match caller uid

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread create is frozen when shop is deactivating

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update cannot mutate shopId (field allowlist)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update cannot mutate customerUid (field allowlist)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update is frozen when shop is deactivating

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › chatThread update of allowed field succeeds (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › Phase 7a r4 (Codex r4 #2) — customer cannot write unreadCountForShopkeeper (operator-owned counter)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › Phase 7a r4 (Codex r4 #2) — operator cannot write unreadCountForCustomer (customer-owned counter)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — chatThreads: cross-tenant create + field allowlist + lifecycle › Phase 7a r4 (Codex r4 #2) — customer can write own unreadCountForCustomer (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › shop_1 operator cannot create message in shop_0 thread (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › non-member (wrong uid, same shop) cannot send message in a thread they do not own

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — messages: cross-tenant create + thread membership › thread owner can send message (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer cannot mutate own shopId field

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer cannot mutate own customerId field

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — customers: ownership field immutability › customer can update own allowed profile fields (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › shop_1 authenticated user cannot create DC in shop_0 (callerShopId mismatch)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › same-shop customer can create DC (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create denied when no project owns the dcId

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create denied when project is owned by a different uid

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C — anon DC create succeeds when caller owns the matching project (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC body projectId mismatch denied (path bound, body lies)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC body primaryCustomerUid != caller denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r3 — DC create with extra unexpected field denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update cannot mutate creatorUid (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update cannot mutate shopId (ownership immutability)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › DC update of personas succeeds (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can read own DC

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — phone-verified no-claim primary can update own DC personas

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 — decision_circles: cross-tenant create + field allowlist › Phase 5C r2 (Codex r6 #1) — no-claim customer cannot read DC owned by different primaryCustomerUid

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › shop_1 operator cannot update readByUids on shop_0 message (cross-tenant)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › same-shop stranger (not thread owner, not operator) cannot update readByUids

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › thread owner (customerUid) can update readByUids (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction A — messages: update requires thread membership › same-shop operator can update readByUids (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer cannot self-set isPhoneVerified (CF-only field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer cannot self-mutate previousProjectIds (CF-only field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › customer can update displayName and updatedAt (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 1 correction B — customers: field allowlist enforcement › operator can update customer displayName (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer can update lineItems and totalAmount on own draft project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own committed project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own paid project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — customer lineItems/totalAmount: draft-only gate › customer cannot update lineItems/totalAmount on own delivering project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator cannot mutate projectId (identity field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator cannot mutate customerId (identity field)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator CAN write lastMessagePreview (transitional — Phase 3 CF target)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator CAN write lastMessageAt (transitional — Phase 3 CF target)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can update state + paidAt + updatedAt (no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 2 — operator branch: identity + allowlist + revert › operator can revert committed project to draft (ProjectOperatorRevertPatch)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=paid via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=delivering via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot write state=closed via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot move awaiting_verification → paid via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate amountReceivedByShop via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate paidAt via REST

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer CAN move committed → awaiting_verification (UPI claim)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD: paymentMethod-only update succeeds while in committed

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD: paymentMethod="upi" same-state write is REJECTED

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer COD same-state write REJECTED on paid project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: draft → negotiating succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: negotiating → negotiating (re-propose) succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer price acceptance: committed → negotiating REJECTED

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate customerVpa same-state on paid project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › customer cannot mutate customerVpa same-state on committed project

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification cannot mutate lineItems

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification cannot mutate totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification SUCCEEDS with paymentMethod + customerVpa only

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → awaiting_verification REJECTED if paymentMethod is cod

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate paymentMethod

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate customerVpa

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed cannot mutate lineItems (server-authoritative on commit)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → committed SUCCEEDS with the commit-branch allowlist exactly

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate lineItems

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › committed → cancelled cannot mutate paymentMethod

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › draft → cancelled SUCCEEDS with state-only write

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid REJECTED if amountReceivedByShop != totalAmount

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid SUCCEEDS with matched Triple Zero

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 3 — payment-state hardening › operator mark-paid from awaiting_verification succeeds

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert without revertedByUid is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert that does not null paidAt is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator can revert from paid (any reachable post-draft state, no false positive)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert audit row create succeeds when caller is operator

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — operator revert audit row update is denied (append-only)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r3 (Codex r3 #2) — operator revert with null revertReason is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r3 (Codex r3 #2) — operator revert with empty-string revertReason is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r2 (Codex r2 #1) — operator revert leaving paymentMethod set is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #1) — operator cannot revert a cancelled project (terminal state)

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with missing required field denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r1 (Codex r1 #2) — audit row create with auditId mismatch to path denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 r4 (Codex r4 #1) — operator without yugmaAdmin claim CAN read audit row

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Cross-tenant integrity (rules.test) › Phase 6 — operator revert path › Phase 6 — audit row read by anonymous user is denied

    TypeError: fetch failed

    [0m [90m 40 |[39m
     [90m 41 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 42 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 43 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 44 |[39m     firestore[33m:[39m {
     [90m 45 |[39m       rules[33m:[39m readFileSync([33mRULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_integrity.test.ts:42:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 51 |[39m
     [90m 52 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 53 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 54 |[39m })[33m;[39m
     [90m 55 |[39m
     [90m 56 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_integrity.test.ts:53:17)

FAIL src/cross_tenant_storage.test.ts
  ● Storage rules — voice_notes › shop_1 operator cannot upload voice note to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › customer (phone sign-in) cannot upload voice note (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › upload with wrong content type is rejected (must be audio/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — voice_notes › same-shop operator can upload valid voice note (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › shop_1 operator cannot upload branding to shop_0 path (cross-tenant)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › customer (phone sign-in) cannot upload branding (operator-only path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload to deactivated shop is rejected (lifecycle freeze)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › upload with wrong content type is rejected (must be image/*)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — branding › same-shop operator can upload valid branding image (no false positive)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › unauthenticated upload is rejected

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › path outside /shops/* is denied

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080



  ● Storage rules — unauthenticated and catch-all › branding read is public (marketing site path)

    TypeError: fetch failed

    [0m [90m 53 |[39m
     [90m 54 |[39m beforeAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 55 |[39m   testEnv [33m=[39m [36mawait[39m initializeTestEnvironment({
     [90m    |[39m             [31m[1m^[22m[39m
     [90m 56 |[39m     projectId[33m:[39m [33mPROJECT_ID[39m[33m,[39m
     [90m 57 |[39m     firestore[33m:[39m {
     [90m 58 |[39m       rules[33m:[39m readFileSync([33mFIRESTORE_RULES_PATH[39m[33m,[39m [32m'utf8'[39m)[33m,[39m[0m

      at loadFirestoreRules (../node_modules/@firebase/rules-unit-testing/src/impl/rules.ts:50:16)
      at initializeTestEnvironment (../node_modules/@firebase/rules-unit-testing/src/initialize.ts:94:5)
      at Object.<anonymous> (cross_tenant_storage.test.ts:55:13)

    Cause:
    connect ECONNREFUSED 127.0.0.1:8080




  ● Test suite failed to run

    TypeError: Cannot read properties of undefined (reading 'cleanup')

    [0m [90m 69 |[39m
     [90m 70 |[39m afterAll([36masync[39m () [33m=>[39m {
    [31m[1m>[22m[39m[90m 71 |[39m   [36mawait[39m testEnv[33m.[39mcleanup()[33m;[39m
     [90m    |[39m                 [31m[1m^[22m[39m
     [90m 72 |[39m })[33m;[39m
     [90m 73 |[39m
     [90m 74 |[39m beforeEach([36masync[39m () [33m=>[39m {[0m

      at Object.<anonymous> (cross_tenant_storage.test.ts:71:17)

Test Suites: 2 failed, 2 total
Tests:       199 failed, 199 total
Snapshots:   0 total
Time:        2.45 s, estimated 19 s
Ran all test suites.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Command firebase | Format-List Source,Name' in C:\Alok\Business Projects\Almira-Project
 succeeded in 485ms:


Source : C:\Users\alokt\AppData\Roaming\npm\firebase.ps1
Name   : firebase.ps1




exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git status --short' in C:\Alok\Business Projects\Almira-Project
 succeeded in 405ms:
 M .remember/remember.md
 M snap_now2.png
?? .remember/ai-workflow.md
?? .remember/product-journeys.md
?? .remember/project-map.md
?? .remember/recovery-status.md
?? .remember/ui-quality-bar.md
?? .tmp-config/
?? .tmp-xdg/
?? CLAUDE.md
?? apps/customer_app/pubspec_overrides.yaml
?? apps/shopkeeper_app/pubspec_overrides.yaml
?? docs/reviews/.codex-phase-5a-prompt.txt
?? docs/reviews/.phase-5b-dart-cross-tenant.log
?? docs/reviews/.phase-5b-dart-test.log
?? docs/reviews/.phase-5b-full-rules.log
?? docs/reviews/.phase-5b-r2-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r2-full-rules.log
?? docs/reviews/.phase-5b-r2-verify.log
?? docs/reviews/.phase-5b-r3-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r3-full-rules.log
?? docs/reviews/.phase-5b-r3-verify.log
?? docs/reviews/.phase-5b-r4-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r4-dart-test.log
?? docs/reviews/.phase-5b-r4-full-rules.log
?? docs/reviews/.phase-5b-r4-verify.log
?? docs/reviews/.phase-5b-r5-dart-cross-tenant.log
?? docs/reviews/.phase-5b-r5-full-rules.log
?? docs/reviews/.phase-5b-r5-verify.log
?? docs/reviews/.phase-5b-tdd-green.log
?? docs/reviews/.phase-5b-tdd-red.log
?? docs/reviews/.phase-5c-dart-cross-tenant.log
?? docs/reviews/.phase-5c-full-rules.log
?? docs/reviews/.phase-5c-r2-dart-cross-tenant.log
?? docs/reviews/.phase-5c-r2-full-rules.log
?? docs/reviews/.phase-5c-r2-verify.log
?? docs/reviews/.phase-5c-verify.log
?? docs/reviews/.phase-6-dart-cross-tenant.log
?? docs/reviews/.phase-6-dart-test.log
?? docs/reviews/.phase-6-full-rules.log
?? docs/reviews/.phase-6-r1-dart-cross-tenant.log
?? docs/reviews/.phase-6-r1-full-rules.log
?? docs/reviews/.phase-6-r1-revert-unit.log
?? docs/reviews/.phase-6-r2-dart-cross-tenant.log
?? docs/reviews/.phase-6-r2-full-rules.log
?? docs/reviews/.phase-6-r2-revert-unit.log
?? docs/reviews/.phase-6-r3-full-rules.log
?? docs/reviews/.phase-6-r3-unit-full.log
?? docs/reviews/.phase-6-r4-full-rules.log
?? docs/reviews/.phase-6-tdd-green.log
?? docs/reviews/.phase-6-tdd-red.log
?? docs/reviews/.phase-7a-build.log
?? docs/reviews/.phase-7a-lint.log
?? docs/reviews/.phase-7a-r1-build.log
?? docs/reviews/.phase-7a-r1-lint.log
?? docs/reviews/.phase-7a-r1-test.log
?? docs/reviews/.phase-7a-r2-lint.log
?? docs/reviews/.phase-7a-r2-test.log
?? docs/reviews/.phase-7a-r3-rules.log
?? docs/reviews/.phase-7a-r3-test.log
?? docs/reviews/.phase-7a-r4-rules.log
?? docs/reviews/.phase-7a-r4-test.log
?? docs/reviews/.phase-7a-r4b-rules.log
?? docs/reviews/.phase-7a-r5-lint.log
?? docs/reviews/.phase-7a-r5-test.log
?? docs/reviews/.phase-7a-test.log
?? docs/reviews/codex-phase-5a-r1.md
?? docs/reviews/codex-phase-5a-r2.md
?? docs/reviews/codex-phase-5a-r3.md
?? docs/reviews/codex-phase-5b-r1.md
?? docs/reviews/codex-phase-5b-r2.md
?? docs/reviews/codex-phase-5b-r3.md
?? docs/reviews/codex-phase-5b-r4.md
?? docs/reviews/codex-phase-5b-r5.md
?? docs/reviews/codex-phase-5b-r6.md
?? docs/reviews/codex-phase-5b-r7.md
?? docs/reviews/codex-phase-6-r1.md
?? docs/reviews/codex-phase-6-r2.md
?? docs/reviews/codex-phase-6-r3.md
?? docs/reviews/codex-phase-6-r4.md
?? docs/reviews/codex-phase-6-r5.md
?? docs/reviews/codex-phase-7a-r1.md
?? docs/reviews/codex-phase-7a-r2.md
?? docs/reviews/codex-phase-7a-r3.md
?? docs/reviews/codex-phase-7a-r4.md
?? docs/reviews/codex-phase-7a-r5.md
?? docs/reviews/codex-phase-7a-r6.md
?? docs/reviews/enterprise-hardening-baseline.md
?? docs/reviews/enterprise-hardening-phase-0-1-functions-lint.md
?? docs/reviews/enterprise-hardening-phase-1-security.md
?? docs/superpowers/
?? packages/lib_core/pubspec_overrides.yaml
?? snap_cards.png
?? snap_cards2.png
?? snap_clean_data.png
?? snap_final.png
?? snap_godrej.png
?? snap_godrej2.png
?? snap_issue.png
?? snap_landing.png
?? snap_landing2.png
?? snap_new.png
?? tools/.tmp-config/
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path docs/reviews/codex-phase-7a-r6.md -ErrorAction SilentlyContinue | Select-Object -First 200' in C:\Alok\Business Projects\Almira-Project
 succeeded in 451ms:
OpenAI Codex v0.125.0 (research preview)
--------
workdir: C:\Alok\Business Projects\Almira-Project
model: gpt-5.5
provider: openai
approval: never
sandbox: workspace-write [workdir, /tmp, $TMPDIR, C:\Users\alokt\.codex\memories]
reasoning effort: xhigh
reasoning summaries: none
session id: 019de696-64fd-7d32-b28d-2d8fb7504117
--------
user
changes against 'enterprise-hardening/phase-6'
exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 --stat' in C:\Alok\Business Projects\Almira-Project
 succeeded in 420ms:
 .remember/remember.md                         |  14 +
 firestore.rules                               |  44 ++-
 functions/src/index.ts                        |   1 +
 functions/src/update_message_preview.ts       | 328 +++++++++++++++++
 functions/test/update_message_preview.test.ts | 508 ++++++++++++++++++++++++++
 snap_now2.png                                 | Bin 63154 -> 84099 bytes
 tools/src/cross_tenant_integrity.test.ts      |  72 +++-
 7 files changed, 956 insertions(+), 11 deletions(-)
warning: unable to access 'C:\Users\alokt/.config/git/ignore': Permission denied
warning: in the working copy of '.remember/remember.md', LF will be replaced by CRLF the next time Git touches it

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'git diff 8f61b8424c37adede23add4cfe33df8c8bccddb4 -- firestore.rules functions/src/index.ts functions/src/update_message_preview.ts functions/test/update_message_preview.test.ts tools/src/cross_tenant_integrity.test.ts' in C:\Alok\Business Projects\Almira-Project
 succeeded in 380ms:
diff --git a/firestore.rules b/firestore.rules
index 0c98707..55a34af 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -748,16 +748,44 @@ service cloud.firestore {
                       && request.resource.data.customerUid == request.auth.uid
                       && callerShopMatchesOrUnset(shopId);
 
-        // Update: participants may update metadata fields only.
-        // shopId/customerUid/threadId are ownership fields â€” not in allowlist.
+        // Update: participants may update metadata fields only â€” split
+        // by actor so each side can only mutate its OWN unread counter.
+        // shopId / customerUid / threadId are ownership fields â€” never
+        // in any branch's allowlist.
+        //
+        // Phase 7a r3 (Codex r3 #2): renamed `unreadCountForOperator`
+        // (phantom â€” no model attribute, no callers) to the canonical
+        // `unreadCountForShopkeeper` per chat_thread.dart:25.
+        //
+        // Phase 7a r4 (Codex r4 #2): partitioned by actor. Previously a
+        // shared allowlist let the thread customer write
+        // `unreadCountForShopkeeper` (the operator-owned counter), which
+        // would have allowed customers to spoof / clear the shopkeeper
+        // unread badge. Now:
+        //   - customer (resource.data.customerUid == auth.uid)
+        //     may write only `unreadCountForCustomer` + the preview
+        //     metadata fields.
+        //   - shop operator may write only `unreadCountForShopkeeper`
+        //     + the preview metadata fields.
+        // The CF (Admin SDK) bypasses rules and writes both sides as
+        // designed.
         allow update: if isSignedIn()
                       && shopIsWritable(shopId)
-                      && (resource.data.customerUid == request.auth.uid
-                          || isShopOperator(shopId))
-                      && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
-                           'unreadCountForCustomer', 'unreadCountForOperator',
-                           'lastMessagePreview', 'lastMessageAt', 'updatedAt'
-                         ]);
+                      && (
+                        // Customer branch â€” owns unreadCountForCustomer.
+                        (resource.data.customerUid == request.auth.uid
+                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
+                              'unreadCountForCustomer',
+                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
+                            ]))
+                        ||
+                        // Operator branch â€” owns unreadCountForShopkeeper.
+                        (isShopOperator(shopId)
+                         && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
+                              'unreadCountForShopkeeper',
+                              'lastMessagePreview', 'lastMessageAt', 'updatedAt'
+                            ]))
+                      );
 
         allow delete: if false;
 
diff --git a/functions/src/index.ts b/functions/src/index.ts
index d8c51a6..144778b 100644
--- a/functions/src/index.ts
+++ b/functions/src/index.ts
@@ -42,3 +42,4 @@ export { mediaCostMonitor } from './media_cost_monitor';
 export { generateWaMeLink } from './generate_wa_me_link';
 export { provisionNewShop } from './provision_new_shop';
 export { aggregateCostAttribution } from './aggregate_cost_attribution';
+export { updateMessagePreview } from './update_message_preview';
diff --git a/functions/src/update_message_preview.ts b/functions/src/update_message_preview.ts
new file mode 100644
index 0000000..b72b9c8
--- /dev/null
+++ b/functions/src/update_message_preview.ts
@@ -0,0 +1,328 @@
+// =============================================================================
+// updateMessagePreview â€” Phase 7 chat preview Cloud Function migration.
+//
+// Firestore-trigger CF on
+//   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
+// that:
+//   1. Derives a message preview by message type (text / voice_note /
+//      system / price_proposal).
+//   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
+//      and the chatThread doc in one batch.
+//   3. Increments the recipient-side unread counter on the chatThread doc:
+//        - authorRole == 'customer' â†’ unreadCountForShopkeeper += 1
+//        - authorRole in {bhaiya, beta, munshi} â†’ unreadCountForCustomer += 1
+//        - unknown / missing authorRole â†’ log warning, do not increment.
+//
+// **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
+// at-least-once. The preview field writes are last-write-wins â€” safe to
+// retry. The unread-count increment is NOT idempotent â€” a retry will
+// double-increment. Phase 7 explicitly accepts this best-effort behavior
+// because either side opening the chat thread resets the count via the
+// existing ChatThreadParticipantPatch flow. Real idempotency (a
+// processed-events marker doc + transactional create) is queued for
+// Phase 9+.
+//
+// **Preview ordering caveat (Codex r1 #2 â€” accepted, queued for Phase 9+):**
+// Under concurrent or retried events, an older message's CF can run AFTER
+// a newer message's CF and overwrite the newer preview / lastMessageAt
+// values. The plan accepts this best-effort behavior because it self-heals
+// on the next message (the next CF call writes the actual newest preview).
+// Real ordering guarantees require a transactional read of stored
+// lastMessageAt + compare with message.sentAt before write â€” same Phase
+// 9+ slice as the idempotency marker.
+//
+// **Parent existence (Codex r1 #1 â€” fixed):** uses batch.update (NOT
+// batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
+// fails with NOT_FOUND if the parent doc does not exist, which is caught
+// and logged as a warn. Without this, set+merge would CREATE a malformed
+// chatThread doc (preview/unread fields only, no customerUid / shopId /
+// projectId), causing customer reads to be denied permanently.
+//
+// **Trusted unread routing (Codex r2 #1 â€” fixed):** the recipient-side
+// unread field is derived by comparing the trust-bound authorUid (the
+// message-create rule binds `request.resource.data.authorUid ==
+// request.auth.uid` per firestore.rules:784) with the parent thread's
+// `customerUid`. The previous form used the message's `authorRole` field,
+// which is NOT securely bound by the message-create rule and which the
+// price-acceptance flow legitimately writes as `'system'` with the
+// customer's authorUid â€” both cases would have routed the unread to the
+// wrong side. The new derivation is symmetric: authorUid == customerUid
+// â†’ customer message â†’ shopkeeper unread; otherwise â†’ operator message
+// â†’ customer unread.
+//
+// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
+// packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier drafts
+// of the rules included a phantom `unreadCountForOperator` field with no
+// model attribute; cleanup of that residue is queued separately.
+//
+// Phase 7 deploy ordering (CRITICAL):
+//   PR 7a: this CF + tests + index export (deploy + verify on staging)
+//   PR 7b: remove the existing client-side write in
+//          apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
+//   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
+//          allowlist in firestore.rules
+// 7a â†’ 7b â†’ 7c. Each as its own PR with its own Codex review.
+// =============================================================================
+
+import * as admin from 'firebase-admin';
+import {
+  FirestoreEvent,
+  onDocumentCreated,
+  QueryDocumentSnapshot,
+} from 'firebase-functions/v2/firestore';
+import { logger } from 'firebase-functions/v2';
+
+const PREVIEW_MAX_CHARS = 80;
+
+type MessageEvent = FirestoreEvent<
+  QueryDocumentSnapshot | undefined,
+  { shopId: string; threadId: string; messageId: string }
+>;
+
+/// Pure helper â€” exposed for unit testing.
+///
+/// Phase 7a r5 (Codex r5 #1): guards every read against the message
+/// document with typeof checks. Message docs are client-created and the
+/// create rule only enforces authorUid + thread membership â€” fields like
+/// `textBody`, `type`, `proposedPrice` are NOT shape-validated by the
+/// rule layer. A malformed write (e.g. textBody set to a Map) would
+/// previously have either crashed `substring` or written a non-string
+/// preview into the project doc via the Admin SDK.
+export function derivePreview(message: Record<string, unknown>): string {
+  const type = typeof message.type === 'string' ? message.type : undefined;
+  switch (type) {
+    case 'voice_note':
+      return 'ðŸŽ¤ à¤†à¤µà¤¾à¤œà¤¼ à¤¨à¥‹à¤Ÿ';
+    case 'price_proposal': {
+      const rawPrice = message.proposedPrice;
+      if (typeof rawPrice === 'number' && Number.isFinite(rawPrice)) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path docs/reviews/codex-phase-7a-r6.md -Tail 120' in C:\Alok\Business Projects\Almira-Project
 succeeded in 392ms:
+                      );
 
         allow delete: if false;
 
diff --git a/functions/src/index.ts b/functions/src/index.ts
index d8c51a6..144778b 100644
--- a/functions/src/index.ts
+++ b/functions/src/index.ts
@@ -42,3 +42,4 @@ export { mediaCostMonitor } from './media_cost_monitor';
 export { generateWaMeLink } from './generate_wa_me_link';
 export { provisionNewShop } from './provision_new_shop';
 export { aggregateCostAttribution } from './aggregate_cost_attribution';
+export { updateMessagePreview } from './update_message_preview';
diff --git a/functions/src/update_message_preview.ts b/functions/src/update_message_preview.ts
new file mode 100644
index 0000000..b72b9c8
--- /dev/null
+++ b/functions/src/update_message_preview.ts
@@ -0,0 +1,328 @@
+// =============================================================================
+// updateMessagePreview Ã¢â‚¬â€ Phase 7 chat preview Cloud Function migration.
+//
+// Firestore-trigger CF on
+//   shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
+// that:
+//   1. Derives a message preview by message type (text / voice_note /
+//      system / price_proposal).
+//   2. Writes lastMessagePreview + lastMessageAt to BOTH the project doc
+//      and the chatThread doc in one batch.
+//   3. Increments the recipient-side unread counter on the chatThread doc:
+//        - authorRole == 'customer' Ã¢â€ â€™ unreadCountForShopkeeper += 1
+//        - authorRole in {bhaiya, beta, munshi} Ã¢â€ â€™ unreadCountForCustomer += 1
+//        - unknown / missing authorRole Ã¢â€ â€™ log warning, do not increment.
+//
+// **Delivery semantics:** Cloud Functions Gen 2 onDocumentCreated is
+// at-least-once. The preview field writes are last-write-wins Ã¢â‚¬â€ safe to
+// retry. The unread-count increment is NOT idempotent Ã¢â‚¬â€ a retry will
+// double-increment. Phase 7 explicitly accepts this best-effort behavior
+// because either side opening the chat thread resets the count via the
+// existing ChatThreadParticipantPatch flow. Real idempotency (a
+// processed-events marker doc + transactional create) is queued for
+// Phase 9+.
+//
+// **Preview ordering caveat (Codex r1 #2 Ã¢â‚¬â€ accepted, queued for Phase 9+):**
+// Under concurrent or retried events, an older message's CF can run AFTER
+// a newer message's CF and overwrite the newer preview / lastMessageAt
+// values. The plan accepts this best-effort behavior because it self-heals
+// on the next message (the next CF call writes the actual newest preview).
+// Real ordering guarantees require a transactional read of stored
+// lastMessageAt + compare with message.sentAt before write Ã¢â‚¬â€ same Phase
+// 9+ slice as the idempotency marker.
+//
+// **Parent existence (Codex r1 #1 Ã¢â‚¬â€ fixed):** uses batch.update (NOT
+// batch.set+merge) on both /projects/{id} and /chatThreads/{id}. update
+// fails with NOT_FOUND if the parent doc does not exist, which is caught
+// and logged as a warn. Without this, set+merge would CREATE a malformed
+// chatThread doc (preview/unread fields only, no customerUid / shopId /
+// projectId), causing customer reads to be denied permanently.
+//
+// **Trusted unread routing (Codex r2 #1 Ã¢â‚¬â€ fixed):** the recipient-side
+// unread field is derived by comparing the trust-bound authorUid (the
+// message-create rule binds `request.resource.data.authorUid ==
+// request.auth.uid` per firestore.rules:784) with the parent thread's
+// `customerUid`. The previous form used the message's `authorRole` field,
+// which is NOT securely bound by the message-create rule and which the
+// price-acceptance flow legitimately writes as `'system'` with the
+// customer's authorUid Ã¢â‚¬â€ both cases would have routed the unread to the
+// wrong side. The new derivation is symmetric: authorUid == customerUid
+// Ã¢â€ â€™ customer message Ã¢â€ â€™ shopkeeper unread; otherwise Ã¢â€ â€™ operator message
+// Ã¢â€ â€™ customer unread.
+//
+// **Schema:** writes the chatThread.unreadCountForShopkeeper field (per
+// packages/lib_core/lib/src/models/chat_thread.dart:25). Earlier drafts
+// of the rules included a phantom `unreadCountForOperator` field with no
+// model attribute; cleanup of that residue is queued separately.
+//
+// Phase 7 deploy ordering (CRITICAL):
+//   PR 7a: this CF + tests + index export (deploy + verify on staging)
+//   PR 7b: remove the existing client-side write in
+//          apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_screen.dart
+//   PR 7c: remove lastMessagePreview / lastMessageAt from the operator
+//          allowlist in firestore.rules
+// 7a Ã¢â€ â€™ 7b Ã¢â€ â€™ 7c. Each as its own PR with its own Codex review.
+// =============================================================================
+
+import * as admin from 'firebase-admin';
+import {
+  FirestoreEvent,
+  onDocumentCreated,
+  QueryDocumentSnapshot,
+} from 'firebase-functions/v2/firestore';
+import { logger } from 'firebase-functions/v2';
+
+const PREVIEW_MAX_CHARS = 80;
+
+type MessageEvent = FirestoreEvent<
+  QueryDocumentSnapshot | undefined,
+  { shopId: string; threadId: string; messageId: string }
+>;
+
+/// Pure helper Ã¢â‚¬â€ exposed for unit testing.
+///
+/// Phase 7a r5 (Codex r5 #1): guards every read against the message
+/// document with typeof checks. Message docs are client-created and the
+/// create rule only enforces authorUid + thread membership Ã¢â‚¬â€ fields like
+/// `textBody`, `type`, `proposedPrice` are NOT shape-validated by the
+/// rule layer. A malformed write (e.g. textBody set to a Map) would
+/// previously have either crashed `substring` or written a non-string
+/// preview into the project doc via the Admin SDK.
+export function derivePreview(message: Record<string, unknown>): string {
+  const type = typeof message.type === 'string' ? message.type : undefined;
+  switch (type) {
+    case 'voice_note':
+      return 'Ã°Å¸Å½Â¤ Ã Â¤â€ Ã Â¤ÂµÃ Â¤Â¾Ã Â¤Å“Ã Â¤Â¼ Ã Â¤Â¨Ã Â¥â€¹Ã Â¤Å¸';
+    case 'price_proposal': {
+      const rawPrice = message.proposedPrice;
+      if (typeof rawPrice === 'number' && Number.isFinite(rawPrice)) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path docs/reviews/codex-phase-7a-r6.md -Tail 120' in C:\Alok\Business Projects\Almira-Project

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command "Select-String -Path docs/reviews/codex-phase-7a-r*.md -Pattern '\"findings\"|\\[P' | Select-Object -Last 50" in C:\Alok\Business Projects\Almira-Project
 succeeded in 575ms:

docs\reviews\codex-phase-7a-r1.md:16390:| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, 
CI workflows, Cloud Functions |
docs\reviews\codex-phase-7a-r1.md:16391:| [product-journeys.md](product-journeys.md) | Journey matrix for customer 
app, shopkeeper app, marketing site; remaining 5 stories |
docs\reviews\codex-phase-7a-r1.md:17367:- [P1] Avoid creating partial chatThread parents — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:145-145
docs\reviews\codex-phase-7a-r1.md:17370:- [P2] Guard preview updates by message order — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:107-115
docs\reviews\codex-phase-7a-r1.md:17378:- [P1] Avoid creating partial chatThread parents — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:145-145
docs\reviews\codex-phase-7a-r1.md:17381:- [P2] Guard preview updates by message order — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:107-115
docs\reviews\codex-phase-7a-r2.md:40:+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, CI 
workflows, Cloud Functions |
docs\reviews\codex-phase-7a-r2.md:41:+| [product-journeys.md](product-journeys.md) | Journey matrix for customer app, 
shopkeeper app, marketing site; remaining 5 stories |
docs\reviews\codex-phase-7a-r2.md:14805:- [P2] Derive unread recipient from trusted sender identity — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:140-143
docs\reviews\codex-phase-7a-r2.md:14813:- [P2] Derive unread recipient from trusted sender identity — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:140-143
docs\reviews\codex-phase-7a-r3.md:40:+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, CI 
workflows, Cloud Functions |
docs\reviews\codex-phase-7a-r3.md:41:+| [product-journeys.md](product-journeys.md) | Journey matrix for customer app, 
shopkeeper app, marketing site; remaining 5 stories |
docs\reviews\codex-phase-7a-r3.md:10107:  docs\reviews\codex-20260428-1806.md:8308:- [P1] Bind the join token to the 
project it was minted for — 
docs\reviews\codex-phase-7a-r3.md:10119:  docs\reviews\codex-20260428-1806.md:8317:- [P1] Bind the join token to the 
project it was minted for — 
docs\reviews\codex-phase-7a-r3.md:10784:a Firestore handle. The caller uses [shopId] + [projectId] to
docs\reviews\codex-phase-7a-r3.md:11486:a Firestore handle. The caller uses [shopId] + [projectId] to
docs\reviews\codex-phase-7a-r3.md:11799:  docs\reviews\codex-20260428-1942-p3.md:8365:- [P2] Add the composite index 
needed for token-scoped chat merges — 
docs\reviews\codex-phase-7a-r3.md:12730:- [P2] Preserve first-message previews without a thread — C:/Alok/Business 
Projects/Almira-Project/functions/src/update_message_preview.ts:137-143
docs\reviews\codex-phase-7a-r3.md:12733:- [P2] Avoid incrementing an unread count that cannot reset — C:/Alok/Business 
Projects/Almira-Project/functions/src/update_message_preview.ts:194-196
docs\reviews\codex-phase-7a-r3.md:12741:- [P2] Preserve first-message previews without a thread — C:/Alok/Business 
Projects/Almira-Project/functions/src/update_message_preview.ts:137-143
docs\reviews\codex-phase-7a-r3.md:12744:- [P2] Avoid incrementing an unread count that cannot reset — C:/Alok/Business 
Projects/Almira-Project/functions/src/update_message_preview.ts:194-196
docs\reviews\codex-phase-7a-r4.md:28:+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, CI 
workflows, Cloud Functions |
docs\reviews\codex-phase-7a-r4.md:29:+| [product-journeys.md](product-journeys.md) | Journey matrix for customer app, 
shopkeeper app, marketing site; remaining 5 stories |
docs\reviews\codex-phase-7a-r4.md:2627:  /// Throws [ProjectRepoException] with codes:
docs\reviews\codex-phase-7a-r4.md:13614:- [P1] Validate project ownership before Admin preview writes — 
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:187-187
docs\reviews\codex-phase-7a-r4.md:13617:- [P2] Add the missing shopkeeper unread reset — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:163-163
docs\reviews\codex-phase-7a-r4.md:13620:- [P2] Restrict shopkeeper unread resets to operators — C:\Alok\Business 
Projects\Almira-Project\firestore.rules:767-767
docs\reviews\codex-phase-7a-r4.md:13628:- [P1] Validate project ownership before Admin preview writes — 
C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:187-187
docs\reviews\codex-phase-7a-r4.md:13631:- [P2] Add the missing shopkeeper unread reset — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:163-163
docs\reviews\codex-phase-7a-r4.md:13634:- [P2] Restrict shopkeeper unread resets to operators — C:\Alok\Business 
Projects\Almira-Project\firestore.rules:767-767
docs\reviews\codex-phase-7a-r5.md:28:+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, CI 
workflows, Cloud Functions |
docs\reviews\codex-phase-7a-r5.md:29:+| [product-journeys.md](product-journeys.md) | Journey matrix for customer app, 
shopkeeper app, marketing site; remaining 5 stories |
docs\reviews\codex-phase-7a-r5.md:261:+  const [projectSnap, threadSnap] = await Promise.all([
docs\reviews\codex-phase-7a-r5.md:1199: 151:   const [projectSnap, threadSnap] = await Promise.all([
docs\reviews\codex-phase-7a-r5.md:3568: 314:   /// Throws [ProjectRepoException] with codes:
docs\reviews\codex-phase-7a-r5.md:3744: 490:   /// Throws [ProjectRepoException] if the precondition fails.
docs\reviews\codex-phase-7a-r5.md:7272:+| [project-map.md](project-map.md) | Repo layout, tech stack, build commands, 
CI workflows, Cloud Functions |
docs\reviews\codex-phase-7a-r5.md:7273:+| [product-journeys.md](product-journeys.md) | Journey matrix for customer 
app, shopkeeper app, marketing site; remaining 5 stories |
docs\reviews\codex-phase-7a-r5.md:8661:- [P2] Validate message fields before building previews — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
docs\reviews\codex-phase-7a-r5.md:8664:- [P2] Reset shopkeeper unread counts when opening chat — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
docs\reviews\codex-phase-7a-r5.md:8672:- [P2] Validate message fields before building previews — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
docs\reviews\codex-phase-7a-r5.md:8675:- [P2] Reset shopkeeper unread counts when opening chat — C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
docs\reviews\codex-phase-7a-r6.md:263:+  const [projectSnap, threadSnap] = await Promise.all([
docs\reviews\codex-phase-7a-r6.md:1353:  const [projectSnap, threadSnap] = await Promise.all([
docs\reviews\codex-phase-7a-r6.md:10108:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
"Select-String -Path docs/reviews/codex-phase-7a-r*.md -Pattern '\"findings\"|\\[P' | Select-Object -Last 50" in 
C:\Alok\Business Projects\Almira-Project



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content functions/src/update_message_preview.ts | ForEach-Object { if($i -ge 232 -and $i -le 260){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 459ms:
 232:       },
 233:     );
 234:   }
 235: 
 236:   const batch = db.batch();
 237:   const now = admin.firestore.FieldValue.serverTimestamp();
 238: 
 239:   // Codex r1 #1: use batch.update (NOT batch.set+merge). update fails with
 240:   // NOT_FOUND if the parent doc does not exist, which we catch below. set
 241:   // with merge:true would silently CREATE a malformed parent doc.
 242:   batch.update(projectRef, {
 243:     lastMessagePreview: preview,
 244:     lastMessageAt: now,
 245:     updatedAt: now,
 246:   });
 247: 
 248:   // Codex r3 #1: only enqueue the thread update if the thread doc exists.
 249:   // Skipping the thread write when missing avoids the batch-NOT_FOUND
 250:   // (which would also drop the project write because batch is atomic);
 251:   // the project write proceeds independently so the project/order list
 252:   // shows the first operator message even before the customer opens the
 253:   // chat (and creates the thread doc).
 254:   if (threadExists) {
 255:     const threadUpdate: Record<string, unknown> = {
 256:       lastMessagePreview: preview,
 257:       lastMessageAt: now,
 258:       updatedAt: now,
 259:     };
 260:     if (unreadField !== null) {

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content functions/src/update_message_preview.ts | ForEach-Object { if($i -ge 260 -and $i -le 270){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 453ms:
 260:     if (unreadField !== null) {
 261:       // NOT idempotent under at-least-once retry. See doc-comment.
 262:       threadUpdate[unreadField] = admin.firestore.FieldValue.increment(1);
 263:     }
 264:     batch.update(threadRef, threadUpdate);
 265:   }
 266: 
 267:   try {
 268:     await batch.commit();
 269:   } catch (err: unknown) {
 270:     // Firestore Admin SDK rejects batch.update on a missing doc with a

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command '$i=1; Get-Content apps/shopkeeper_app/lib/features/chat/shopkeeper_chat_controller.dart | ForEach-Object { if($i -ge 78 -and $i -le 105){ '"'{0,4}: {1}' -f "'$i, $_ }; $i++ }' in C:\Alok\Business Projects\Almira-Project
 succeeded in 448ms:
  78:   /// String representation for Firestore document writes.
  79:   String get _authorRoleString {
  80:     final op = ref.read(currentOperatorProvider);
  81:     if (op == null) return 'bhaiya';
  82:     return op.role.name; // 'bhaiya', 'beta', 'munshi' â€” matches @JsonValue
  83:   }
  84: 
  85:   @override
  86:   Future<ShopkeeperChatState> build(String arg) async {
  87:     ref.onDispose(() {
  88:       _messagesSub?.cancel();
  89:     });
  90: 
  91:     final shopId = ref.read(shopIdProviderProvider).shopId;
  92:     final firestore = FirebaseFirestore.instance;
  93: 
  94:     // Start real-time listener.
  95:     _startMessageListener(firestore, shopId);
  96: 
  97:     // Fetch initial messages.
  98:     final messages = await _fetchMessages(firestore, shopId);
  99: 
 100:     return ShopkeeperChatState(
 101:       messages: messages,
 102:       pendingMessageIds: const {},
 103:       hasOlderMessages: messages.length >= 20,
 104:     );
 105:   }

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path docs/reviews/codex-phase-7a-r5.md | Select-Object -Index (8640..8685)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 483ms:
 312:     firebase: { sign_in_provider: 'google.com' },
 313:   });
 314: }
 315: 
 316: function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
 317:   return testEnv.authenticatedContext(uid, {
 318:     shopId,
 319:     firebase: { sign_in_provider: 'phone' },
 320:   });
 321: }
 322: 
 323: async function setShopLifecycle(
 324:   shopId: string,
 325:   lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',

codex
The new trigger can be driven by malformed client-created message data and introduces an operator unread counter that the existing app never clears. These issues can leave previews/counters incorrect even though the TypeScript build and unit tests pass.

Full review comments:

- [P2] Validate message fields before building previews â€” C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
  Because message documents are client-created and the create rule only checks authorUid/membership, a caller can create a `text` message with a non-string `textBody` such as a map with `length > 80`. This cast is not a runtime check, so `text.substring` can throw or a non-string can be written to `lastMessagePreview` by the Admin SDK; guard with `typeof textBody === 'string'` and similarly validate numeric proposal prices before deriving the preview.

- [P2] Reset shopkeeper unread counts when opening chat â€” C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
  When a customer-authored message is processed, this increment starts growing `chatThreads/{id}.unreadCountForShopkeeper`, but the current shopkeeper chat open path only fetches/listens to messages and never calls `ChatThreadRepo.applyOperatorPatch(...unreadCountForShopkeeper: 0)`. Since the new rules merely allow that write, the operator-side unread count will grow forever after the first customer message, including duplicate CF deliveries; add the reset in the shopkeeper open flow or avoid incrementing until one exists.
2026-05-02T02:46:13.149667Z ERROR codex_core::session: failed to record rollout items: thread 019de68e-4996-7ab2-b9b6-33231f0b5871 not found
2026-05-02T02:46:13.219853Z ERROR codex_core::session: failed to record rollout items: thread 019de68e-48ea-70a0-9469-fd1e52274246 not found
The new trigger can be driven by malformed client-created message data and introduces an operator unread counter that the existing app never clears. These issues can leave previews/counters incorrect even though the TypeScript build and unit tests pass.

Full review comments:

- [P2] Validate message fields before building previews â€” C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
  Because message documents are client-created and the create rule only checks authorUid/membership, a caller can create a `text` message with a non-string `textBody` such as a map with `length > 80`. This cast is not a runtime check, so `text.substring` can throw or a non-string can be written to `lastMessagePreview` by the Admin SDK; guard with `typeof textBody === 'string'` and similarly validate numeric proposal prices before deriving the preview.

- [P2] Reset shopkeeper unread counts when opening chat â€” C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
  When a customer-authored message is processed, this increment starts growing `chatThreads/{id}.unreadCountForShopkeeper`, but the current shopkeeper chat open path only fetches/listens to messages and never calls `ChatThreadRepo.applyOperatorPatch(...unreadCountForShopkeeper: 0)`. Since the new rules merely allow that write, the operator-side unread count will grow forever after the first customer message, including duplicate CF deliveries; add the reset in the shopkeeper open flow or avoid incrementing until one exists.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path docs/reviews/codex-phase-7a-r6.md -Pattern "Reset shopkeeper|Full review comments|patch is" | Select-Object -Last 30' in C:\Alok\Business Projects\Almira-Project
 succeeded in 461ms:

docs\reviews\codex-phase-7a-r6.md:10182:docs\reviews\codex-phase-7a-r5.md:8664:- [P2] Reset shopkeeper unread counts 
when opening chat — C:\Alok\Business 
docs\reviews\codex-phase-7a-r6.md:10186:docs\reviews\codex-phase-7a-r5.md:8675:- [P2] Reset shopkeeper unread counts 
when opening chat — C:\Alok\Business 
docs\reviews\codex-phase-7a-r6.md:10297:Full review comments:
docs\reviews\codex-phase-7a-r6.md:10302:- [P2] Reset shopkeeper unread counts when opening chat â€” C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
docs\reviews\codex-phase-7a-r6.md:10308:Full review comments:
docs\reviews\codex-phase-7a-r6.md:10313:- [P2] Reset shopkeeper unread counts when opening chat â€” C:\Alok\Business 
Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
docs\reviews\codex-phase-7a-r6.md:10317:"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 
'Select-String -Path docs/reviews/codex-phase-7a-r6.md -Pattern "Reset shopkeeper|Full review comments|patch is" | 
Select-Object -Last 30' in C:\Alok\Business Projects\Almira-Project



exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path docs/reviews/codex-phase-7a-r6.md | Select-Object -Index (10280..10320)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 485ms:
 314: }
 315: 
 316: function ctxAsCustomer(shopId: string, uid = `cust-${shopId}-uid`) {
 317:   return testEnv.authenticatedContext(uid, {
 318:     shopId,
 319:     firebase: { sign_in_provider: 'phone' },
 320:   });
 321: }
 322: 
 323: async function setShopLifecycle(
 324:   shopId: string,
 325:   lifecycle: 'active' | 'deactivating' | 'purge_scheduled' | 'purged',

codex
The new trigger can be driven by malformed client-created message data and introduces an operator unread counter that the existing app never clears. These issues can leave previews/counters incorrect even though the TypeScript build and unit tests pass.

Full review comments:

- [P2] Validate message fields before building previews Ã¢â‚¬â€ C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
  Because message documents are client-created and the create rule only checks authorUid/membership, a caller can create a `text` message with a non-string `textBody` such as a map with `length > 80`. This cast is not a runtime check, so `text.substring` can throw or a non-string can be written to `lastMessagePreview` by the Admin SDK; guard with `typeof textBody === 'string'` and similarly validate numeric proposal prices before deriving the preview.

- [P2] Reset shopkeeper unread counts when opening chat Ã¢â‚¬â€ C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
  When a customer-authored message is processed, this increment starts growing `chatThreads/{id}.unreadCountForShopkeeper`, but the current shopkeeper chat open path only fetches/listens to messages and never calls `ChatThreadRepo.applyOperatorPatch(...unreadCountForShopkeeper: 0)`. Since the new rules merely allow that write, the operator-side unread count will grow forever after the first customer message, including duplicate CF deliveries; add the reset in the shopkeeper open flow or avoid incrementing until one exists.
2026-05-02T02:46:13.149667Z ERROR codex_core::session: failed to record rollout items: thread 019de68e-4996-7ab2-b9b6-33231f0b5871 not found
2026-05-02T02:46:13.219853Z ERROR codex_core::session: failed to record rollout items: thread 019de68e-48ea-70a0-9469-fd1e52274246 not found
The new trigger can be driven by malformed client-created message data and introduces an operator unread counter that the existing app never clears. These issues can leave previews/counters incorrect even though the TypeScript build and unit tests pass.

Full review comments:

- [P2] Validate message fields before building previews Ã¢â‚¬â€ C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:97-99
  Because message documents are client-created and the create rule only checks authorUid/membership, a caller can create a `text` message with a non-string `textBody` such as a map with `length > 80`. This cast is not a runtime check, so `text.substring` can throw or a non-string can be written to `lastMessagePreview` by the Admin SDK; guard with `typeof textBody === 'string'` and similarly validate numeric proposal prices before deriving the preview.

- [P2] Reset shopkeeper unread counts when opening chat Ã¢â‚¬â€ C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:252-252
  When a customer-authored message is processed, this increment starts growing `chatThreads/{id}.unreadCountForShopkeeper`, but the current shopkeeper chat open path only fetches/listens to messages and never calls `ChatThreadRepo.applyOperatorPatch(...unreadCountForShopkeeper: 0)`. Since the new rules merely allow that write, the operator-side unread count will grow forever after the first customer message, including duplicate CF deliveries; add the reset in the shopkeeper open flow or avoid incrementing until one exists.

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Select-String -Path docs/reviews/codex-phase-7a-r6.md -Pattern "Reset shopkeeper|Full review comments|patch is" | Select-Object -Last 30' in C:\Alok\Business Projects\Almira-Project
 succeeded in 461ms:

docs\reviews\codex-phase-7a-r6.md:10182:docs\reviews\codex-phase-7a-r5.md:8664:- [P2] Reset shopkeeper unread counts 
when opening chat â€” C:\Alok\Business 

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/models/message.dart | Select-Object -Index (0..180)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 434ms:
// =============================================================================
// Message â€” Freezed model for chat messages in the Sunil-bhaiya Ka Kamra
// thread at:
//   /shops/{shopId}/chatThreads/{threadId}/messages/{messageId}
//
// Schema per SAD v1.0.4 Â§5 Message entity. Messages are immutable once sent
// (no update, no delete per SAD Â§6 security rule) â€” they are the historical
// record of the shopkeeperâ†”customer conversation attached to a Project.
// =============================================================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';
part 'message.g.dart';

/// What kind of content this message carries.
enum MessageType {
  /// Plain text written by a customer or operator. `textBody` is set.
  @JsonValue('text')
  text,

  /// Voice note reference. `voiceNoteId` is set; audio lives in Firebase
  /// Storage at the path `shops/{shopId}/voice_notes/{voiceNoteId}.m4a`.
  /// Played inline in the chat UI via the bundled VoiceNotePlayer widget.
  @JsonValue('voice_note')
  voiceNote,

  /// Image attached to the conversation (photos of delivered almirahs,
  /// customer reference photos, etc.). `imageUrl` is set.
  @JsonValue('image')
  image,

  /// System-generated message (e.g., "Project state changed to committed",
  /// "udhaar opened", "delivery scheduled"). `textBody` is the rendered
  /// Devanagari sentence.
  @JsonValue('system')
  system,

  /// C3.3: Price proposal from shopkeeper for a specific line item.
  /// `proposedPrice` and `lineItemId` are set. Customer-side renders
  /// an "Accept" button. Multiple proposals for the same lineItem are
  /// allowed; only the most recently accepted one applies.
  @JsonValue('price_proposal')
  priceProposal,
}

/// Who sent the message. Mapped to PRD S4.1 / SAD Â§5 operator roles â€” these
/// are not generic "user / admin" values; they are the specific roles in a
/// multi-generational almirah shop family per Brief Â§5.
enum MessageAuthorRole {
  /// The customer side of the conversation (anonymous or phone-verified).
  /// Maps to PRD `anonymous` + `phoneVerified` auth tiers.
  @JsonValue('customer')
  customer,

  /// Sunil-bhaiya himself â€” the primary shopkeeper, owner of all customer
  /// relationships. Google Sign-In with role=shopkeeper.
  @JsonValue('bhaiya')
  bhaiya,

  /// The shopkeeper's son or nephew (Aditya in the playbook) â€” digital
  /// native, handles inventory entry, photo capture, day-to-day chat
  /// replies. Google Sign-In with role=son.
  @JsonValue('beta')
  beta,

  /// The shop's munshi â€” optional role, handles payments and udhaar ledger
  /// reconciliation. Google Sign-In with role=munshi.
  @JsonValue('munshi')
  munshi,

  /// Cloud Function-authored system message (state changes, reminders).
  @JsonValue('system')
  system,
}

/// Chat message in a Sunil-bhaiya Ka Kamra thread.
///
/// Immutable after create per SAD Â§6 rules. The `readByUids` array is the
/// ONE field that can be updated after write, and only by the system (not
/// directly by client code) via a dedicated ChatThreadSystemPatch flow â€”
/// Sprint 4 P2.7 will ship the read-tracking mechanism.
///
/// Field notes:
/// - `textBody` is set for `text` and `system` messages, null otherwise
/// - `voiceNoteId` is set for `voiceNote` messages only
/// - `voiceNoteDurationSeconds` is set alongside `voiceNoteId` for UI rendering
///   (waveform player needs the duration up front to avoid a second fetch)
/// - `imageUrl` is set for `image` messages only (catalog images are
///   referenced by publicId, not URL â€” this is for one-off customer
///   reference photos that do not go through Cloudinary)
@freezed
class Message with _$Message {
  /// Create a message document.
  const factory Message({
    required String messageId,
    required String shopId,
    required String threadId,
    required String projectId,
    required String authorUid,
    required MessageAuthorRole authorRole,
    required MessageType type,
    required DateTime sentAt,

    /// Present for `text` and `system` message types.
    String? textBody,

    /// Present for `voiceNote` message type. References
    /// `shops/{shopId}/voice_notes/{voiceNoteId}.m4a` in Firebase Storage.
    String? voiceNoteId,

    /// Duration of the voice note in seconds (5â€“60 per PRD B1.6 AC #2).
    /// Stored so the chat UI can render the waveform without fetching the
    /// audio first.
    int? voiceNoteDurationSeconds,

    /// Present for `image` message type. One-off image URL (customer
    /// reference photos, delivery confirmation shots). Catalog images use
    /// `MediaStore.getCatalogUrl(publicId)` instead.
    String? imageUrl,

    // ---- C3.3 price proposal fields ----

    /// Proposed price in INR for a specific line item (price_proposal type).
    /// Set by shopkeeper when sending a counter-offer.
    int? proposedPrice,

    /// Target line item ID for a price proposal. References
    /// `Project.lineItems[].lineItemId`.
    String? lineItemId,

    /// UIDs that have marked this message as read. Updated via a system
    /// patch, not by client code directly. Sprint 4 P2.7 wires this up.
    @Default(<String>[]) List<String> readByUids,
  }) = _Message;

  /// JSON round-trip for Firestore serialization.
  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);

  const Message._();

  /// True iff this message has a renderable text body (text or system type).
  bool get hasText => type == MessageType.text || type == MessageType.system;

  /// True iff this message has an inline voice note for playback.
  bool get hasVoiceNote => type == MessageType.voiceNote && voiceNoteId != null;

  /// True iff this is a price proposal with valid fields (C3.3).
  bool get isPriceProposal =>
      type == MessageType.priceProposal &&
      proposedPrice != null &&
      lineItemId != null;
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path packages/lib_core/lib/src/repositories/chat_thread_repo.dart | Select-Object -Index (0..220)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 426ms:
// =============================================================================
// ChatThreadRepo â€” same partition discipline as ProjectRepo.
//
// Per PRD Standing Rule 11: participant (customer) / operator / system.
// See `project_repo.dart` for the design rationale.
// =============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';

import '../models/chat_thread.dart';
import '../models/chat_thread_patch.dart';
import '../shop_id_provider.dart';

class ChatThreadRepo {
  ChatThreadRepo({
    required FirebaseFirestore firestore,
    required ShopIdProvider shopIdProvider,
  })  : _firestore = firestore,
        _shopIdProvider = shopIdProvider;

  final FirebaseFirestore _firestore;
  final ShopIdProvider _shopIdProvider;
  static final Logger _log = Logger('ChatThreadRepo');

  CollectionReference<Map<String, dynamic>> _collection() => _firestore
      .collection('shops')
      .doc(_shopIdProvider.shopId)
      .collection('chatThreads');

  Future<ChatThread?> getById(String threadId) async {
    final snap = await _collection().doc(threadId).get();
    if (!snap.exists) return null;
    return ChatThread.fromJson(<String, dynamic>{
      ...snap.data()!,
      'threadId': threadId,
    });
  }

  Stream<ChatThread?> watchById(String threadId) =>
      _collection().doc(threadId).snapshots().map((snap) {
        if (!snap.exists) return null;
        return ChatThread.fromJson(<String, dynamic>{
          ...snap.data()!,
          'threadId': threadId,
        });
      });

  Future<void> applyParticipantPatch(
    String threadId,
    ChatThreadParticipantPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    await _collection().doc(threadId).set(map, SetOptions(merge: true));
    _log.info('participant patch applied: threadId=$threadId');
  }

  Future<void> applyOperatorPatch(
    String threadId,
    ChatThreadOperatorPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    await _collection().doc(threadId).set(map, SetOptions(merge: true));
    _log.info('operator patch applied: threadId=$threadId');
  }

  Future<void> applySystemPatch(
    String threadId,
    ChatThreadSystemPatch patch,
  ) async {
    final map = patch.toFirestoreMap();
    if (map.isEmpty) return;
    await _collection().doc(threadId).set(map, SetOptions(merge: true));
  }
}

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'npm run lint' in C:\Alok\Business Projects\Almira-Project\functions
 succeeded in 1592ms:

> yugma-dukaan-functions@0.1.0 lint
> eslint --ext .ts src test


exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firestore.rules | Select-Object -Index (430..560)' in C:\Alok\Business Projects\Almira-Project
 succeeded in 451ms:
        // prevent PII leakage (phone, VPA, name) of other customers.
        allow read: if isSignedIn()
                    && (resource.data.customerUid == request.auth.uid
                        || isShopOperator(shopId));

        // Create: customer creates draft. Anonymous or phone-verified.
        // callerShopMatchesOrUnset: anonymous users (no claim) may create;
        // authenticated users from another shop are blocked.
        //
        // Phase 5B hardening (PR #4):
        //   1. customerId == auth.uid   â€” closes the customerUid/customerId
        //      mismatch attack via REST API where one identity field bypassed
        //      the partition check while the other tagged the doc to a victim.
        //   2. keys().hasOnly([...])    â€” exact-keys allowlist. Settlement
        //      timestamps (paidAt / closedAt / committedAt / deliveredAt),
        //      paymentMethod, customerVpa, decisionCircleId, udhaarLedgerId,
        //      revertedByUid, revertReason, lastMessagePreview, lastMessageAt,
        //      upiTransactionId cannot be pre-set at create â€” they belong to
        //      operator-update or system-patch flows.
        //   3. amountReceivedByShop IS allowed at create but constrained to
        //      == 0 (matches ProjectRepo.createDraft which writes 0). Any
        //      non-zero value at create is money-state pre-pollution and is
        //      rejected; the Triple Zero invariant remains enforced at the
        //      paid/closed state transitions in `allow update` below.
        //   4. shopIsWritable(shopId) â€” Phase 5B r3 (Codex r2 #1).
        //      Honours the ADR-013 lifecycle freeze for anonymous callers
        //      too. Previously omitted on the (incorrect) premise that
        //      shopIsWritable's internal get() required the caller's
        //      shopId claim â€” it does not. Without this gate, an anonymous
        //      caller could create projects in a missing or deactivated
        //      shop, bypassing the documented write-freeze.
        allow create: if isSignedIn()
                      && shopIdMatches(shopId)
                      && callerShopMatchesOrUnset(shopId)
                      && shopIsWritable(shopId)
                      && request.resource.data.customerUid == request.auth.uid
                      && request.resource.data.customerId == request.auth.uid
                      && request.resource.data.state == 'draft'
                      && (
                        !('amountReceivedByShop' in request.resource.data)
                        || request.resource.data.amountReceivedByShop == 0
                      )
                      && request.resource.data.keys().hasOnly([
                           'projectId', 'shopId', 'customerUid', 'customerId',
                           'state', 'totalAmount', 'amountReceivedByShop',
                           'lineItems', 'lineItemsCount',
                           'unreadCountForCustomer', 'unreadCountForShopkeeper',
                           'occasion', 'customerDisplayName', 'customerPhone',
                           'createdAt', 'updatedAt'
                         ]);

        // Update: partitioned by identity + state machine + field restriction.
        // SEC004 fix: customer updates are now field-restricted via
        // affectedKeys().hasOnly() to prevent REST API bypass of Dart
        // typed-patch classes. Without this, a malicious client could set
        // totalAmount: 0 via the Firebase REST API.
        //
        // Â§15.1.B Triple Zero invariant â€” the close-state predicate.
        // Whenever a project transitions into (or remains in) `closed`,
        // amountReceivedByShop MUST equal totalAmount. The Dart typed
        // patches enforce this client-side; this rule blocks REST clients
        // that bypass them. Earlier states (draft, negotiating) are
        // allowed to have the values diverge transiently.
        // Â§15.1.B + Phase 3 (2026-04-30) Triple Zero invariant.
        // Whenever a project transitions into (or remains in) `paid` or
        // `closed`, amountReceivedByShop MUST equal totalAmount. The Dart
        // typed patches enforce this client-side; this rule blocks REST
        // clients that bypass them. Earlier states (draft, negotiating,
        // committed, awaiting_verification) are allowed to have the values
        // diverge transiently.
        allow update: if isSignedIn()
                      && shopIsWritable(shopId)
                      && (
                        !(request.resource.data.state in ['paid', 'closed'])
                        || request.resource.data.amountReceivedByShop
                             == request.resource.data.totalAmount
                      )
                      && (
                        // --- Customer updates ---
                        // Customer can update ONLY customer-partition fields.
                        // Field allowlist enforces the partition discipline at
                        // the security-rule layer, not just the Dart layer.
                        (resource.data.customerUid == request.auth.uid
                         && (
                           // Customer same-state writes â€” three sub-branches.
                           (request.resource.data.state == resource.data.state
                            && (
                              // (a) General metadata: allowed in any state.
                              //     customerVpa is NOT here â€” it travels with
                              //     the awaiting_verification UPI claim only.
                              request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                'occasion', 'unreadCountForCustomer',
                                'updatedAt', 'customerDisplayName',
                                'customerPhone'
                              ])
                              ||
                              // (b) Draft-only commerce fields: lineItems + totalAmount.
                              (resource.data.state == 'draft'
                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                    'lineItems', 'totalAmount', 'updatedAt'
                                  ]))
                              ||
                              // (c) Phase 3 COD same-state branch: customer
                              //     self-tags COD on a committed project.
                              //     Stays in committed; only paymentMethod
                              //     flips, and only to 'cod'. Mirrors the
                              //     Dart applyCustomerCodPatch surface.
                              (resource.data.state == 'committed'
                               && request.resource.data.paymentMethod == 'cod'
                               && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                    'paymentMethod', 'updatedAt'
                                  ]))
                            ))
                           ||
                           // State transitions: each target gets its own branch
                           // with a narrow hasOnly allowlist mirroring the
                           // corresponding Dart typed patch. Phase 3: customer
                           // can NEVER write paid, delivering, or closed.

                           // (1) Price acceptance â€” draft|negotiating â†’
                           //     negotiating. Mirrors applyCustomerPriceAcceptancePatch
                           //     which writes state='negotiating' from EITHER
                           //     draft OR negotiating (subsequent re-propose).
                           //     Uses an explicit source-state check rather
                           //     than the global state-machine helper, because
                           //     the helper intentionally does not include
                           //     negotiating â†’ negotiating.
                           (request.resource.data.state == 'negotiating'
                            && resource.data.state in ['draft', 'negotiating']
                            && request.resource.data.diff(resource.data).affectedKeys().hasOnly([
                                 'state', 'lineItems', 'totalAmount', 'updatedAt'

exec
"C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe" -Command 'Get-Content -Path firebase.json' in C:\Alok\Business Projects\Almira-Project
 succeeded in 405ms:
{
  "firestore": {
    "rules": "firestore.rules",
    "indexes": "firestore.indexes.json"
  },
  "storage": {
    "rules": "storage.rules"
  },
  "functions": [
    {
      "source": "functions",
      "codebase": "default",
      "runtime": "nodejs22",
      "ignore": [
        "node_modules",
        ".git",
        "firebase-debug.log",
        "firebase-debug.*.log",
        "*.local"
      ],
      "predeploy": [
        "npm --prefix \"$RESOURCE_DIR\" run lint",
        "npm --prefix \"$RESOURCE_DIR\" run build"
      ]
    }
  ],
  "hosting": [
    {
      "target": "marketing-sunil-trading-company",
      "public": "apps/marketing_site/dist",
      "ignore": [
        "firebase.json",
        "**/.*",
        "**/node_modules/**"
      ],
      "headers": [
        {
          "source": "**/*.@(woff2|woff)",
          "headers": [
            {
              "key": "Cache-Control",
              "value": "public,max-age=31536000,immutable"
            }
          ]
        },
        {
          "source": "**/*.@(jpg|jpeg|png|gif|webp|avif|svg)",
          "headers": [
            {
              "key": "Cache-Control",
              "value": "public,max-age=2592000"
            }
          ]
        }
      ]
    }
  ],
  "emulators": {
    "auth": {
      "port": 9099
    },
    "firestore": {
      "port": 8080
    },
    "functions": {
      "port": 5001
    },
    "storage": {
      "port": 9199
    },
    "hosting": {
      "port": 5000
    },
    "ui": {
      "enabled": true,
      "port": 4000
    },
    "singleProjectMode": true
  }
}

codex
The new Cloud Function starts maintaining an operator-side unread counter, but the existing shopkeeper app never clears it when the thread is opened. That leaves the newly introduced counter permanently stale after customer messages.

Review comment:

- [P2] Reset shopkeeper unread counts on open — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:262-262
  When a customer-authored message is processed, `unreadField` becomes `unreadCountForShopkeeper`, so this new increment starts growing the operator-side unread counter. The existing shopkeeper open path in `ShopkeeperChatController.build()` only starts the listener/fetches messages and never applies `ChatThreadOperatorPatch(unreadCountForShopkeeper: 0)`, while this patch only adds a rules allowance for that write; after any customer message the operator-side counter remains stale and continues increasing across openings. Add the reset in the shopkeeper chat open flow or avoid incrementing until a reset path exists.
2026-05-02T02:55:01.443457Z ERROR codex_core::session: failed to record rollout items: thread 019de696-65a0-7ca3-9e06-6b6781c34c2c not found
2026-05-02T02:55:01.505978Z ERROR codex_core::session: failed to record rollout items: thread 019de696-64fd-7d32-b28d-2d8fb7504117 not found
The new Cloud Function starts maintaining an operator-side unread counter, but the existing shopkeeper app never clears it when the thread is opened. That leaves the newly introduced counter permanently stale after customer messages.

Review comment:

- [P2] Reset shopkeeper unread counts on open — C:\Alok\Business Projects\Almira-Project\functions\src\update_message_preview.ts:262-262
  When a customer-authored message is processed, `unreadField` becomes `unreadCountForShopkeeper`, so this new increment starts growing the operator-side unread counter. The existing shopkeeper open path in `ShopkeeperChatController.build()` only starts the listener/fetches messages and never applies `ChatThreadOperatorPatch(unreadCountForShopkeeper: 0)`, while this patch only adds a rules allowance for that write; after any customer message the operator-side counter remains stale and continues increasing across openings. Add the reset in the shopkeeper chat open flow or avoid incrementing until a reset path exists.
